#!/usr/bin/bash
#ip route
run_monitoring() {

	user="$(whoami)"
	hostname="$(hostname)"
	tty="$(tty)"
	datetime="$(date "+%a %b %d %T %Y")"
	arch="$(uname -a)"
	cpu="$(lscpu | grep "Socket(s)" | awk '{print $2}')"
	cpu_load="$(vmstat -y 1 1 | tail -1 | awk '{print 100-$15}')"
	vcpu="$(cat /proc/cpuinfo | grep processor | wc -l)"
	mem_used="$(free -m | grep Mem | awk '{print $3}')"
	mem_total="$(free -m | grep Mem | awk '{print $2}')"
	mem_percent=$(( mem_used * 1000 / mem_total ))
	disk_used="$(df --total --block-size=1M | grep total | awk '{print $3}')"
	disk_total="$(df --total --block-size=1G | grep total | awk '{print $2}')"
	disk_percent="$(df --total --block-size=1M | grep total | awk '{print $5}')"
	boot="$(uptime --since)"
	is_lvm="$(lsblk | awk '{print $6}' | grep lvm)"
	tcp_conn="$(ss -ta state established --no-header | wc -l)"
	users="$( who | awk '{print $1}' | sort -u | wc -l)"
	ip="$(hostname -I | awk '{print $1}')"
	mac="$(cat /sys/class/net/enp0s8/address)"
	cmd="$(grep -c "COMMAND=" /var/log/sudo/sudo.log)"

	msg="Broadcast message from $user@$hostname ($tty) ($datetime):
#Architecture: $arch
#Physical CPU: $cpu
#vCPU: $vcpu
#Memory Usage: ${mem_used}/${mem_total}MB ($(( mem_percent / 10 )).$(( mem_percent % 10 ))%)
#Disk Usage: ${disk_used}MB/${disk_total}GB (${disk_percent})
#CPU load: ${cpu_load}%
#Last boot: $boot
#LVM use: $( [[ -n $is_lvm ]] && echo YES || echo NO )
#TCP Connections: $tcp_conn ESTABLISHED
#User log: $users
#Network: IP $ip ($mac)
#Sudo: $cmd cmd"

#	wall "$msg"

	for terminal in $(who | grep -oE 'pts/[0-9]+|tty[0-9]+'); do
		printf '%s\r\n' "${msg//$'\n'/$'\r\n'}" > "/dev/$terminal"
	done
}

run_monitoring

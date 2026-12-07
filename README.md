*This project has been created as part of the 42 curriculum by urkamins.*

## # Table of Contents
- [Description](#description)
    - [Debian](#debian)
    - [Partitioning](#partitioning)
    - [Security policies](#security-policies)
    - [User management](#user-management)
    - [Services installed](#services-installed)
    - [Comparisons](#comparisons)
- [Instructions](#instructions)
    - [SSH connection](#ssh-connection)
    - [Monitoring](#monitoring)
- [Resources](#resources)
    - [References](#references)
    - [AI usage](#ai-usage)


## Description
This project consists of setting up a Debian Virtual Machine using LVM.

The setup includes disk encryption, users and groups, password rules, sudo permissions, SSH access and a firewall.
A monitoring script regularly displays system information.

### Debian
Debian is community-driven and free of commercial strings—the "baseline for stability." Its stable branch favors a mature, unchanging setup for long uptimes, and it is the foundation for many distros (including Ubuntu).

Built by one of the largest volunteer communities and one of the oldest distros. Its philosophy is uncompromising: take however long it needs, but do not break.
- Release model: Fixed. A new stable roughly every 2 years (long testing, so included software is somewhat older)
- Support: Stable gets about 3 years, plus LTS for roughly 5 years total
- Packaging: .deb / apt
- Good for: Set-and-forget servers, embedded use, cases that value maturity over newness

Debian stable can ship older software. For desktop use where you want the latest language runtimes or GUI, Ubuntu is often newer and easier. Stability and newness are a trade-off.

#### Advantages

- Debian is stable and works well as a server.
- It receives security updates while the release is supported.
- APT makes it easy to install and update software.
- It can run without a desktop and does not need many system resources.
- It has a large community and plenty of documentation.

#### Disadvantages

- Some programs are older and may be missing newer features.
- Getting the latest software can require additional steps.
- Setting up a server can be difficult for beginners.
- Some new hardware may not work without extra setup.

### Partitioning
Disk Partitioning is the process of dividing a disk into one or more logical areas, often known as partitions, on which the user can work separately. Disk Partitioning is used for:​

- To upgrade the hard Disk (to incorporate a new Hard Disk into the system)​.
- Dual Booting (Multiple Operating Systems on the same system)​.
- Efficient disk management​.
- Ensure backup and security​.

#### LVM
LVM is a tool for logical volume management which includes allocating disks, striping, mirroring and resizing logical volumes.
With LVM, a hard drive or set of hard drives is allocated to one or more physical volumes. LVM physical volumes can be placed on other block devices which might span two or more disks.
The physical volumes are combined into logical volumes, with the exception of the /boot partition. The /boot partition cannot be on a logical volume group because the boot loader cannot read it. If the root (/) partition is on a logical volume, create a separate /boot partition which is not a part of a volume group.  When "partitions" reach their full capacity, free space from the volume group can be added to the logical volume to increase the size of the partition. When a new hard drive is added to the system, it can be added to the volume group, and partitions that are logical volumes can be increased in size. 

A **Physical Volume** is a raw storage device that has been initialized for use by LVM. It can be:

- A whole disk (/dev/sdb)
- A disk partition (/dev/sdb1)
- A LUKS encrypted device (/dev/mapper/encrypted_data)
When you initialize a PV, LVM writes metadata to it that identifies it as an LVM component and records the Volume Group it belongs to

A **Volume Group** is a pool of storage assembled from one or more Physical Volumes. You can think of it as a virtual disk that LVM manages.

Key points about VGs:
- A VG combines the storage from all its member PVs into one contiguous address space
- You can add PVs to a VG at any time to expand the pool

**Logical Volume** is what you actually format with a filesystem and mount. It's carved out of the free space in a Volume Group. This is the equivalent of a traditional partition, but with much more flexibility.

### Security policies

#### Password
There are 2 main ways that you can enforce password policies.

1) Configure the maximum number of days that a password can be used
To achieve this In Debian/Ubuntu, you need to modify the `/etc/login.defs` file.
```text
PASS_MAX_DAYS = 30
PASS_MIN_DAYS = 2
PASS_WARN_AGE = 7
```

2) Configure Password complexity with pam
To enforce password complexity in Debian / Ubuntu systems, you need to install  the libpam-pwquality package:
```bash
sudo apt install libpam-pwquality
```
Once installed, head out to the `/etc/pam.d/common-password`
```text
retry=3     #This option will prompt the user 3 times before exiting and returning an error.
minlen=10   #This specifies that the password cannot be less than 12 characters.
maxrepeat=3 #This allows implies that only a maximum of 3 repeated characters can be included in the password.
ucredit=-1  #The option requires at least one uppercase character in the password.
lcredit=-1  #The option requires at least one lowercase character in the password.
dcredit=-1  #This implies that the password should have at last a numeric character.
difok=7     #This implies that only a  minimum of 7 character changes in the new password should be present in the old password.
reject_username   #The option rejects a password if it consists of the username either in its normal way or in reverse.
enforce_for_root  #This ensures that the password policies are adhered to root.
```
View password aging info
```bash
sudo chage -l username
```

#### Sudoers
The sudoers policy plugin determines a user's sudo privileges. It is the default sudo policy plugin. The policy is driven by the `/etc/sudoers` file

sudoers also supports logging a command's input and output streams. I/O logging is not on by default but can be enabled using the log_input and log_output 

- passwd_tries:
The number of tries a user gets to enter his/her password before sudo logs the failure and exits. The default is 3.

- badpass_message:
Message that is displayed if a user enters an incorrect password. The default is Sorry, try again. unless insults are enabled.

- logfile:
Path to the sudo log file (not the syslog log file). Setting a path turns on logging to a file; negating this option turns it off. By default, sudo logs via syslog.

- secure_path:
Path used for every command run from sudo. If you don't trust the people running sudo to have a sane PATH environment variable you may want to use this. Another use is if you want to have the “root path” be separate from the “user path”. Users in the group specified by the exempt_group option are not affected by secure_path. This option is not set by default.

- requiretty:
If set, sudo will only run when the user is logged in to a real tty. When this flag is set, sudo can only be run from a login session and not via other means such as cron(8) or cgi-bin scripts. This flag is off by default.

```sudoers
Defaults passwd_tries=3
Defaults requiretty
Defaults badpass_message="Not exactly. Try one more time."
Defaults logfile="/var/log/sudo/sudo.log"
Defaults secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
Defaults log_input
Defaults log_output
Defaults iolog_dir="/var/log/sudo"
```

### User Management

A Linux user account is not just a label in a list. It gives a new user a login identity, a home directory, and a separate working context from everyone else on the server. 

```bash
sudo adduser urkamins
sudo passwd username
```
A primary group follows the account by default. Supplementary groups are the extra teams you attach to a user so shared access scales cleanly across multiple people and multiple projects.

```bash
sudo groupadd user42
sudo usermod -aG user42 urkamins
```

Add user to sudo group
```bash
sudo usermod -aG sudo username
```

Root is the name of the most powerful account on a Debian system. Root is sometimes referred to as the system's administrator or supervisor account.
In case one needs to obtain root access for system administration, for example to start or stop services or to make configuration changes, there are ways to obtain root access using various desktop and terminal programs:
- Login to a shell prompt as root
- su allows you change your identity to root from a terminal
```bash
su -
```

However in most cases using root privileges for single command execution is enough:
```bash
sudo <command>
```

A hostname is the label assigned to a system to identifies it. It is the system’s own name and is an identifier that the kernel and user processes use to distinguish the system from others. The hostname is set during installation and stored in one or more configuration files (such as `/etc/hostname`, `/etc/hosts`) so that it persists across reboots.
To change the hostname it is sufficient to change the hostname with hostnamectl - no need to change it manually in any files.

```bash
sudo hostnamectl set-hostname <hostname>
```

### Services installed

#### OpenSSH Server

OpenSSH is the premier connectivity tool for remote login with the SSH protocol.
To configure the default behavior of the OpenSSH server application, sshd, you can modify the main configuration file at `/etc/ssh/sshd_config`

To disable remote root login, enter the following command:
```bash
PermitRootLogin no
```
```bash
Port 4242
```
#### UFW
Uncomplicatd Firewall is well suited for host-based firewall. Provides a command-line interface for manipulating the firewall.

Allow ssh connections:
```bash
ufw allow ssh
```
Deny traffic on specific port:
```bash
ufw deny 4242
```
List all firewallrules:
```bash
ufw status numbered
```
Delete rule by its name eg.:
```bash
ufw delete allow ssh
```

Current configuration:
4242                       ALLOW       Anywhere
4242 (v6)                  ALLOW       Anywhere (v6)

#### Cron
A Cron Job is a Linux program that allows users to schedule the execution of a piece of software, often in the form of a shell script or a compiled executable.

A basic crontab entry looks something like this, with the cron job schedule first, followed by the command to run:

```text
@reboot /usr/local/bin/monitoring.sh - runs monitoring script at system startup.
*/10    *    *    *    *   /usr/local/bin/monitoring.sh - runs monitoring script every 10 mins.
```
The file `/etc/crontab` is a system-generated file containing shortcut commands designed to check for cron table entries in the following directories: /etc/cron.hourly, /etc/cron.daily, /etc/cron.weekly, and /etc/cron.monthly. 

You can create a new crontab entry by using the crontab command. From the terminal, enter edit mode for your user’s crontab using the following command:
```bash
crontab -e
```

#### AppArmor
AppArmor is a Mandatory Access Control framework. When enabled, AppArmor confines programs according to a set of rules that specify what files a given program can access. This proactive approach helps protect the system against both known and unknown vulnerabilities.

```bash
sudo aa-status
systemctl status apparmor
```

#### Suricata
Suricata is an open-source IDS/IPS and network monitoring engine widely used in enterprise security.

```bash
sudo apt install suricata -y
```

```bash
sudo nano /etc/suricata/suricata.yaml
```
Modify the HOME_NET variable to reflect your network range and address family packet. For example:
```bash
vars:
  address-groups:
    HOME_NET: "[192.168.1.0/24]"
...
af-packet:
  - interface: enp0s8
```
Then enable the service:
```bash
sudo systemctl enable --now suricata
```

### Comparisons

#### Debian vs Rocky Linux
Debian and Rocky Linux are free Linux distributions maintained by their communities. Both work well as servers, but they use different tools to install software and manage security.

Debian is an independent distribution used on servers and personal computers. Rocky Linux is designed to work like Red Hat Enterprise Linux (RHEL) and is often used in business server environments.

| Feature | Debian | Rocky Linux |
| --- | --- | --- |
| Installing software | `apt` | `dnf` |
| Package format | `.deb` | `.rpm` |
| Application security | AppArmor | SELinux |
| Firewall tool | UFW | firewalld |
| Group for sudo access | `sudo` | `wheel` |
| Common uses | Servers and personal computers | Business servers and systems that need RHEL compatibility |


#### AppArmor vs SELinux
**AppArmor** is a Linux security module that applies mandatory access controls using path-based rules. It uses profiles to define what individual programs can access, making it easier to configure than SELinux. AppArmor is popular in systems where usability matters, and it’s enabled by default in Ubuntu and some other Debian-based distributions.

AppArmor is more static: well-suited for predefined application behavior but less ideal for dynamic environments.

**SELinux** (Security-Enhanced Linux) is the default one in Red Hat Enterprise Linux, CentOS, Fedora, and their derivatives. It uses a comprehensive security model based on security labels and a rich policy language. SELinux offers granular control, making it preferred in enterprise and high-security environments.

SELinux allows the creation of custom roles, types, and users, making it more flexible for complex environments.

#### UFW vs firewalld
**UFW** (Uncomplicated Firewall) really is uncomplicated. It keeps things simple, uses easy commands that read like normal English and focuses on basic security without giving the user too many options to worry about. UFW comes pre-installed on Ubuntu and many Debian-based distributions. It sits dormant until you enable it

**Firewalld** works in a different way. It organizes firewall around zones, such as trusted networks, public interfaces, and DMZ segments, and it manages rules inside these zones. This fits complex network setups better, but it also makes the tool harder to understand.
Each network interface gets assigned to a zone, and the zone determines what's allowed. The default zones include:
- public: Untrusted networks where you only allow specific services
- home: Trusted networks where you're more permissive
- work: Corporate networks with moderate restrictions
- dmz: Demilitarized zones for public-facing services
- trusted: Completely trusted, everything allowed

Firewalld also thinks in terms of services rather than just ports.

#### VirtualBox vs UTM
**VirtualBox** offers cross-platform support, working across macOS, Windows and Linux
It supports a wide range of Linux distributions
VirtualBox is feature-rich, offering snapshots that allow you to save and restore the state of your VM, which is helpful when experimenting with Linux. Shared Folders let you easily transfer files between your macOS host and the Linux guest OS (which is running inside the VM).
There are a few downsides to using VirtualBox. On Apple silicon Macs (M1 or later), performance can be slower due to virtualization. 

**UTM** is a macOS-specific VM that utilizes Apple’s Hypervisor framework, which allows multiple VMs to run independently while staying isolated from the main OS. This results in better performance on Apple Macs. On top of that, it is lightweight and uses fewer computer resources (think memory and storage) compared to VirtualBox. It lacks graphics virtualization, so GPU-intensive tasks are not supported

#### apt vs aptitude
A primary group follows the account by default. Supplementary groups are the extra teams you attach to a user so shared access scales cleanly across multiple people and multiple projects.

The APT System

APT, or Advanced Package Tool, is the foundation of package management in Debian-based systems. It works with core components such as:
**apt-get / apt** – command-line front-ends for retrieving and managing packages from repositories
Core Features:
- Handles package installation, upgrade, and removal
- Fetches and resolves dependencies automaticall
- Interacts directly with APT repositories

**aptitude** - a higher-level package manager that interacts with APT and dpkg under the hood
Key Features:
- Interactive text-based interface (TUI) with search, browse, and filter options
- Superior dependency conflict resolution
- Tracks whether a package was manually or automatically installed
- Allows users to review and select from multiple solutions when resolving conflicts


## Instructions

### Run the Virtual Machine
Run the hypervisor:
```bash
virtualbox
```
then choose the virtual machine from `machines` tab and click on `start`.

When prompted to provide the disk encryption password, enter the password.
Then login as an existing user: urkamins.

### SSH connection

To connect to a remote server and open a shell session via host terminal, you can use the ssh command.
The simplest form assumes that your username on your local machine is the same as that on the remote server. If this is true, you can connect using:

```bash
ssh remote_host 
```
If your username is different on the remoter server using 4242 ssh port, you need to pass the remote user's name like this:
```bash
ssh -p 4242 username@remote_host
```

### Monitoring
On a system startup and every 10 minutes a monitoring script is execued as a cron job. The script is located in `/usr/local/sbin/monitoring.sh`.
The data displayed in a terminal:

#Architecture: Linux urkamins42 6.12.113+deb13-amd64 #1 SMP PREEMPT_DYNAMIC Debian 6.12.113-1 (2026-10-15) x86_64 GNU/Linux - OS information
#Physical CPU: 1 - sockets
#vCPU: 1 - virtual CPU
#Memory Usage: 235/967MB (24.3%) - RAM usage
#Disk Usage: 1259MB/7GB (22%) - disk usage
#CPU load: 1% - current CPU usage
#Last boot: 2026-12-01 18:14:15 - last boot time
#LVM use: YES - whether partitions were created with LVM
#TCP Connections: 1 ESTABLISHED - number of established tcp connections
#User log: 1 - number of users logged in
#Network: IP 192.168.1.14 (08:00:27:84:9f:c9) - VM's IPv4 and MAC address
#Sudo: 26 - number of commands run with sudo

## Resources
### References
#### Services
- [UFW](https://wiki.debian.org/Uncomplicated%20Firewall%20%28ufw%29)
https://betterstack.com/community/guides/linux/ufw-vs-firewalld/
- [SSHD](https://www.geeksforgeeks.org/linux-unix/linux-ssh-server-sshd-configuration-and-security-options-with-examples/)
- [SSH](https://www.ssh.com/academy/ssh)
- [sshd config file](https://www.ssh.com/academy/ssh/sshd_config)
- [root](https://wiki.debian.org/Root)
- [AppArmor](https://linuxsecurity.com/features/what-is-apparmor)
- [SELinux vs AppArmor](https://tuxcare.com/blog/selinux-vs-apparmor/)
- [apt vs aptitude](https://www.linuxjournal.com/content/debian-package-management-aptitude-vs-apt-get-ubuntu)
- [LVM](https://oneuptime.com/blog/post/2026-03-02-how-to-understand-lvm-concepts-pv-vg-lv-explained-for-ubuntu/view)
- [LVM guide](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/5/html/deployment_guide/ch-lvm)
- [Cron](https://www.geeksforgeeks.org/linux-unix/cron-command-in-linux-with-examples/)
- [IDS setup](https://www.siberoloji.com/how-to-set-up-an-intrusion-detection-system-ids-in-debian-12/)
- [Suricata](https://www.huntress.com/cybersecurity-101/topic/what-is-suricata)

#### Security policies
- [Setting up a password policy](https://www.server-world.info/en/note?os=Debian_13&p=pam&f=1)
- [sudo](https://wiki.debian.org/sudo/)
- [sudo logging](https://linuxconcept.com/tutorials/user-group-management/user-switching/sudo-logging)
- [TTY](https://itsfoss.com/what-is-tty-in-linux/)
- [man sudoers](https://www.sudo.ws/docs/man/1.8.15/sudoers.man/)

### AI usage
AI has not been used in the project.

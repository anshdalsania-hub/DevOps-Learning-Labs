# 02 — Vagrant & Linux servers: required knowledge

## Before you start (you should already know)
- Linux basics: users and `sudo -i`, file permissions, `systemctl start|stop|status`, package install
  (`apt` on Ubuntu, `yum`/`dnf` on CentOS), reading logs with `journalctl`.
- Editing files in the terminal (`nano`/`vim`), and `curl` / `ping`.
- Lab 01 (Git) is not required, but keeping your Vagrantfiles in git is a good habit.

## VM (virtual machine)
A complete computer running as software inside your real one, with its own OS, IP, users, disk and services.
```
Your laptop ── hypervisor (VirtualBox) ──┬── VM 1: CentOS, 1 GB, MySQL
                                         ├── VM 2: Ubuntu, 2 GB, Tomcat
                                         └── VM 3: Ubuntu, 1 GB, Nginx
```
Why DevOps uses VMs: safe practice (break it, rebuild in minutes), copy a multi-server production setup
on one laptop, run a different OS. **A cloud server (AWS EC2) is just a VM** in someone else's data centre.

## VM vs container
| | VM | Container (Docker) |
|---|---|---|
| Contains | full OS + own kernel | app + libraries, **shares the host kernel** |
| Size / start | GBs / ~1 min | MBs / seconds |
| Isolation | stronger | lighter |

## Vagrant
Building VMs by clicking in VirtualBox is slow and not repeatable. Vagrant builds them from a text file,
the `Vagrantfile` — your first taste of **Infrastructure as Code**.

| Term | Meaning |
|---|---|
| **Provider** | the engine that runs the VM (VirtualBox here) |
| **Box** | ready-made OS image, downloaded once, reused (`ubuntu/jammy64`) |
| **Vagrantfile** | Ruby file describing the VM(s) |
| **Provisioning** | script that configures the VM automatically (install packages, copy files) |
| **Synced folder** | a laptop folder shared into the VM (`/vagrant` by default) |

```ruby
Vagrant.configure("2") do |config|
  config.vm.box = "ubuntu/jammy64"
  config.vm.hostname = "web01"
  config.vm.network "private_network", ip: "192.168.56.10"
  config.vm.synced_folder "./code", "/opt/code"
  config.vm.provider "virtualbox" do |vb|
    vb.memory = 1024          # MB, a plain number
    vb.cpus = 2
  end
  config.vm.provision "shell", inline: <<-SHELL
    apt-get update
    apt-get install -y nginx
  SHELL
end
```
Multi-VM: one `config.vm.define "name" do |x| ... end` block per VM; then `vagrant up` starts all,
`vagrant ssh <name>` enters one.

## Lifecycle — which command applies what
| Change | Command |
|---|---|
| First start (also provisions) | `vagrant up` |
| RAM, CPU, IP, synced folders changed | `vagrant reload` |
| Provision script changed | `vagrant provision` (or `vagrant reload --provision`) |
| Stop / delete | `vagrant halt` / `vagrant destroy -f` |
| What is running anywhere? | `vagrant global-status` |

Provisioning runs **only on the first `vagrant up`** — the most common surprise.

## Networking
- **NAT** (always on): VM can reach the internet; laptop reaches it via port forwards (`vagrant ssh` uses this).
- **Private network** (host-only): fixed IP reachable from your laptop and other VMs. VirtualBox 7 allows
  `192.168.56.0/21` by default — other ranges fail.
- **Public network** (bridged): VM joins your office/home LAN like a real machine. Avoid unless you need it.
- Name resolution without DNS: `/etc/hosts` lines like `192.168.56.43  db01`.

## Ubuntu vs CentOS (RHEL family)
| | Ubuntu / Debian | CentOS / RHEL / Rocky |
|---|---|---|
| Packages | `apt` | `yum` / `dnf` |
| Apache service | `apache2` | `httpd` |
| Web root | `/var/www/html` | `/var/www/html` |
| Extra security layer | AppArmor | **SELinux** (wrong file context → 403) |

## systemd and services (Ex 9)
- `systemctl start` = now; `systemctl enable` = at every boot. A production service needs **both**.
- Custom services live in `/etc/systemd/system/<name>.service`, then `systemctl daemon-reload`.
- Unit file sections: `[Unit]` (description, order), `[Service]` (User, Environment, ExecStart, ExecStop, Type),
  `[Install]` (`WantedBy=multi-user.target` so `enable` works).
- Run apps as a dedicated non-root user. Debug with `systemctl status <name>` and `journalctl -u <name> -e`.

## Automation mindset (Ex 6, Ex 7)
- **Manual first, then automate**: write down every command you typed, then turn the list into a provision script.
- Provisioning runs as root with no terminal → no interactive prompts (`-y` flags, `DEBIAN_FRONTEND=noninteractive`).
- **Idempotent** = safe to run twice with the same result (`CREATE DATABASE IF NOT EXISTS`, `mkdir -p`).
- Test automation on a **fresh** VM: `vagrant destroy -f && vagrant up`.

# 02 — Vagrant & Linux servers

**Read [CONCEPTS.md](CONCEPTS.md) first** — required knowledge and short primers for every exercise.

Needs: VirtualBox 7.x, Vagrant 2.4+, an Intel/AMD machine with ~6 GB free RAM.
(Apple Silicon: VirtualBox x86 boxes do not run — use an arm64 box/provider instead.)

## Rules of the lab
- Each folder in `02-vagrant/` = one VM project (create the folders that don't exist yet). Write the `Vagrantfile` **yourself**.
- Check any time, from `02-vagrant/`:  `./check.sh N`
- RAM: you have ~10 GB free. Keep **max 3 VMs running**. After an exercise: `vagrant halt` (stop) or `vagrant destroy -f` (delete).
- `vagrant global-status` lists every VM on the laptop, wherever it was created.
- **No `public_network`** (many tutorials use it). It bridges the VM onto your office/home LAN — anyone on that
  network can reach it, and Vagrant asks which network card to use. Private network is enough for every task here.
- IPs must be in `192.168.56.x` — VirtualBox 7 blocks other host-only ranges by default.
- First `vagrant up` of a box downloads it once (~0.5–1 GB). Boxes used: `ubuntu/jammy64`, `eurolinux-vagrant/centos-stream-9`.
- During `up` you will see *"shared folder errors… guest additions… This is not an error message"*.
  It's a version-mismatch warning between VirtualBox 7.1 and the box — synced folders still work. Ignore it.

## Cheat sheet
```
vagrant init <box>        create a starter Vagrantfile
vagrant up                create/start VM (provisions only on FIRST up)
vagrant ssh               log in            vagrant ssh <name>   (multi-VM)
vagrant status            state of this project's VMs
vagrant reload            restart VM + apply Vagrantfile changes (RAM, CPU, IP, synced folders)
vagrant provision         re-run provisioning on a running VM
vagrant reload --provision  both
vagrant halt / destroy -f stop / delete
```

---

## Ex 1 — IP, RAM, CPU   folder: `vm1/`
1. Create a Vagrantfile: box `ubuntu/jammy64`, hostname `lab-vm1`, private IP `192.168.56.11`, **1024 MB RAM, 2 CPUs**.
2. `vagrant up`, `vagrant ssh`, look around: `hostname`, `ip a`, `free -m`, `nproc`.
3. From your laptop: `ping 192.168.56.11`.
4. Change RAM to **1536 MB**. Make the running VM pick it up (which command?). Prove it with `free -m`.

Check: `check.sh 1`

## Ex 2 — Sync directories   folder: `vm1/` (same VM)
1. Inside the VM, `ls /vagrant`. What is that folder? Where is it on your laptop?
2. Add a **synced folder**: laptop `./code` ⇄ VM `/opt/code`. Apply it.
3. On the laptop create `code/hello.txt` → read it inside the VM at `/opt/code/hello.txt`.
4. Inside the VM create `/opt/code/from-vm.txt` → see it on the laptop.

Think: why is this useful when developing code on your laptop but running it on a server?

Check: `check.sh 2`

## Ex 3 — Provisioning   folder: `vm1/` (same VM)
Add a `shell` provision block that: updates apt, installs **apache2**, creates `/opt/devopsdir`.
Your VM is already running — provisioning does **not** run again on `vagrant up`. Make it run.
Open http://192.168.56.11 in your browser.

Check: `check.sh 3`  → then `vagrant halt` to free RAM.

## Ex 4 — Website setup, by hand   folder: `website-manual/`
CentOS this time (RHEL family: `yum`/`dnf`, service `httpd`, not `apache2`).
1. Vagrantfile: box `eurolinux-vagrant/centos-stream-9`, IP `192.168.56.12`, 1024 MB. **No provisioning.**
2. `vagrant ssh`, `sudo -i`, and by hand:
   - install `httpd wget unzip`
   - start httpd **and enable it at boot**
   - download https://www.tooplate.com/zip-templates/2135_mini_finance.zip into `/tmp`, unzip it
   - copy the site files into `/var/www/html/`
3. Open http://192.168.56.12 → "Mini Finance" site.

Write down every command you typed — you need them in Ex 6.
Bonus: `cp` vs `mv` into /var/www/html on CentOS — look up "SELinux context" and why `mv` can give 403.

Check: `check.sh 4`

## Ex 5 — WordPress, by hand   folder: `wordpress-manual/`
1. Vagrantfile: box `ubuntu/jammy64`, IP `192.168.56.13`, **1600 MB**. No provisioning.
2. Follow Ubuntu's official guide **"Install and configure WordPress"** (ubuntu.com/tutorials) by hand:
   apache2 + PHP + mysql-server, WordPress in `/srv/www/wordpress`, Apache site `wordpress.conf`,
   database `wordpress` + user, `wp-config.php` filled in.
3. Open http://192.168.56.13 → WordPress install screen. Finish the install in the browser.

Write down every command — you need them in Ex 7.

Check: `check.sh 5`  → then `vagrant destroy -f` (Ex 7 rebuilds it automatically).

## Ex 6 — Automate the website (break/fix)   folder: `website-auto/`
A teammate automated Ex 4, but their `Vagrantfile` (already in the folder) is broken.
1. `vagrant up` — read the error, fix, repeat. There are **3 bugs**.
2. When it works, prove the site **survives a reboot**: `vagrant reload`, then check again.

Check: `check.sh 6`  → then `vagrant destroy -f`.

## Ex 7 — Automate WordPress   folder: `wordpress-auto/`
Turn your Ex 5 commands into a Vagrantfile (IP `192.168.56.15`, 1600 MB) so that
`vagrant up` on a **fresh** VM gives a working WordPress with zero manual steps.
- Provisioning runs as root, with no terminal: no interactive prompts allowed.
- **Idempotent**: `vagrant provision` a second time must not print any `ERROR`.
  Hint: what happens when `CREATE DATABASE wordpress` runs twice?

Check: `check.sh 7` (it re-runs provisioning itself, takes a few minutes).

## Ex 8 — Multi-VM   folder: `multivm/`
One Vagrantfile, three VMs:

| name | box | IP | extra |
|---|---|---|---|
| web01 | ubuntu/jammy64 | 192.168.56.41 | 512 MB |
| web02 | ubuntu/jammy64 | 192.168.56.42 | 512 MB |
| db01 | eurolinux-vagrant/centos-stream-9 | 192.168.56.43 | 1024 MB, provision: install + start + enable **mariadb-server** |

Every VM must reach the others **by name** (`ping db01` from web01). No DNS server — how do Linux
servers resolve names locally? (Provision it, don't do it by hand.)

Trap: setting `hostname` makes Vagrant add a line for the VM's **own** name to `/etc/hosts`.
If your script checks "is my entry already there?" (to stay idempotent), check for something Vagrant didn't add.

Think: many old tutorials use the box `centos/7`. Why would it fail today? (Hint: end of life + yum repos.)
Common copy-paste bug: duplicating a VM block and forgetting to change its `hostname` — check yours.

Check: `check.sh 8`  → then `vagrant destroy -f`.

## Ex 9 — systemd + Tomcat 10   folder: `tomcat/`
Run a Java app server as a proper Linux service — this is how most apps run in production.
1. Vagrantfile: `ubuntu/jammy64`, IP `192.168.56.16`, 1600 MB. Do the rest by hand first, then (bonus) provision it.
2. Install Java 17 (`openjdk-17-jdk`).
3. Download Tomcat 10 (find the current 10.1.x `.tar.gz` on dlcdn.apache.org/tomcat/tomcat-10/), extract to `/opt/tomcat`.
4. Create a system user `tomcat` (no login shell, no home needed) and make it own `/opt/tomcat`.
5. Write `/etc/systemd/system/tomcat.service` so systemd starts Tomcat **as user tomcat**.
   You need: `[Unit]`, `[Service]` (Type, User, Environment JAVA_HOME / CATALINA_HOME, ExecStart, ExecStop), `[Install]`.
6. `systemctl daemon-reload`, start, enable. Open http://192.168.56.16:8080.
7. `vagrant reload` → Tomcat must come back by itself.

Useful: `systemctl status tomcat`, `journalctl -u tomcat -e`, `ss -tlnp | grep 8080`.

Check: `check.sh 9`

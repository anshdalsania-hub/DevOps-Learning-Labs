#!/usr/bin/env bash
# Vagrant lab checker:  ./check.sh N  (from 02-vagrant/)
# Runs read-only checks from your laptop and inside the VM (vagrant ssh -c).
set -u -o pipefail
LAB="$(cd "$(dirname "$0")" && pwd)"
N="${1:-}"; FAILED=0
pass() { echo "  PASS  $1"; }
fail() { echo "  FAIL  $1"; FAILED=1; }
ok()   { if eval "$1" >/dev/null 2>&1; then pass "$2"; else fail "$2"; fi; }
# run a command inside a VM:  vm [name] "cmd"
vm()   { local vm=""; [ $# -eq 2 ] && { vm="$1"; shift; }
         vagrant ssh $vm -c "$1" -- -q 2>/dev/null | tr -d '\r'; }
http() { curl -s -o /dev/null -m 10 -w '%{http_code}' "$1"; }
running() { vagrant status ${1:-} 2>/dev/null | grep "running (" >/dev/null; }

dir_for() { case "$1" in 1|2|3) echo vm1;; 4) echo website-manual;; 5) echo wordpress-manual;;
  6) echo website-auto;; 7) echo wordpress-auto;; 8) echo multivm;; 9) echo tomcat;; *) echo "";; esac; }
D="$(dir_for "$N")"; [ -z "$D" ] && { echo "Usage: check.sh 1..9"; exit 1; }
cd "$LAB/$D" || exit 1
[ -f Vagrantfile ] || { echo "  FAIL  no Vagrantfile in $LAB/$D yet"; exit 1; }
[ "$N" != 8 ] && { running || { echo "  FAIL  VM is not running here — run: cd $LAB/$D && vagrant up"; exit 1; }; }
echo "Checking Vagrant exercise $N ($D)"

case "$N" in
1) IP=192.168.56.11
   ok '[ "$(vm "hostname")" = lab-vm1 ]' "hostname is lab-vm1"
   ok 'vm "ip -4 -o addr" | grep "$IP/24"' "private IP $IP"
   ok 'ping -c1 -W2 $IP' "laptop can ping $IP"
   ok '[ "$(vm nproc)" = 2 ]' "2 CPUs"
   ok '[ "$(vm "free -m" | awk "/Mem:/{print \$2}")" -gt 1400 ]' "RAM about 1536 MB (after vagrant reload)"
   ok '! grep -v "^\s*#" Vagrantfile | grep "public_network"' "no public_network (VM not exposed on office LAN)" ;;
2) ok 'grep "synced_folder" Vagrantfile' "Vagrantfile has a synced_folder"
   ok '[ -f code/hello.txt ]' "laptop: code/hello.txt exists"
   ok 'vm "cat /opt/code/hello.txt"' "VM sees it at /opt/code/hello.txt"
   ok '[ -f code/from-vm.txt ]' "laptop sees code/from-vm.txt (created inside VM)"
   ok 'vm "ls /vagrant/Vagrantfile"' "default /vagrant share still works" ;;
3) IP=192.168.56.11
   ok 'grep "provision" Vagrantfile' "Vagrantfile has a provision block"
   ok '[ "$(vm "systemctl is-active apache2")" = active ]' "apache2 running"
   ok '[ "$(vm "systemctl is-enabled apache2")" = enabled ]' "apache2 enabled at boot"
   ok 'vm "test -d /opt/devopsdir"' "/opt/devopsdir exists"
   ok '[ "$(http http://$IP)" = 200 ]' "laptop: http://$IP returns 200" ;;
4) IP=192.168.56.12
   ok 'vm "cat /etc/os-release" | grep -i centos' "VM is CentOS Stream"
   ok '[ "$(vm "systemctl is-enabled httpd")" = enabled ]' "httpd enabled at boot"
   ok '[ "$(vm "systemctl is-active httpd")" = active ]' "httpd running"
   ok 'vm "test -f /var/www/html/index.html"' "site copied to /var/www/html"
   ok 'curl -s -m 10 http://$IP | grep -i "<title>.*finance"' "laptop: http://$IP shows the Mini Finance site" ;;
5|7) IP=192.168.56.13; [ "$N" = 7 ] && IP=192.168.56.15
   [ "$N" = 7 ] && ok 'grep "provision" Vagrantfile' "everything is in the Vagrantfile (provision)"
   ok '[ "$(vm "systemctl is-active apache2")" = active ]' "apache2 running"
   ok '[ "$(vm "systemctl is-active mysql")" = active ]' "mysql running"
   ok 'vm "sudo mysql -Nse \"show databases\"" | grep -x wordpress' "database wordpress exists"
   ok 'vm "sudo test -f /srv/www/wordpress/wp-config.php"' "wp-config.php created"
   ok '! vm "sudo grep database_name_here /srv/www/wordpress/wp-config.php"' "wp-config.php filled in (no placeholders)"
   ok 'curl -sL -m 15 http://$IP | grep -i wordpress' "laptop: http://$IP shows WordPress"
   if [ "$N" = 7 ]; then
     echo "  ....  re-running 'vagrant provision' to test it is safe to run twice (1–3 min)"
     OUT="$(vagrant provision 2>&1)"
     ok '! grep "ERROR" <<<"$OUT"' "provision runs twice with no ERROR (idempotent)"
   fi ;;
6) IP=192.168.56.14
   ok '[ "$(vm "systemctl is-enabled httpd")" = enabled ]' "httpd enabled at boot"
   ok 'curl -s -m 10 http://$IP | grep -i "<title>.*finance"' "laptop: http://$IP shows the site"
   echo "  note  also prove it survives a reboot: vagrant reload, then run this check again" ;;
8) for v in web01 web02 db01; do ok 'running $v' "$v is running"; done
   ok '[ "$(vm web01 hostname)" = web01 ]' "web01 hostname correct"
   ok '[ "$(vm web02 hostname)" = web02 ]' "web02 hostname correct"
   ok '[ "$(vm db01 hostname)" = db01 ]' "db01 hostname correct"
   ok 'vm db01 "cat /etc/os-release" | grep -i centos' "db01 is CentOS Stream"
   ok '[ "$(vm db01 "systemctl is-active mariadb")" = active ]' "db01: mariadb running"
   ok '[ "$(vm db01 "systemctl is-enabled mariadb")" = enabled ]' "db01: mariadb enabled"
   ok 'vm web01 "ping -c1 -W2 db01"' "web01 can ping db01 BY NAME"
   ok 'vm web02 "ping -c1 -W2 web01"' "web02 can ping web01 BY NAME" ;;
9) IP=192.168.56.16
   ok '[ "$(vm "systemctl is-enabled tomcat")" = enabled ]' "tomcat.service enabled"
   ok '[ "$(vm "systemctl is-active tomcat")" = active ]' "tomcat.service running"
   ok '[ "$(vm "ps -o user= -C java | head -1")" = tomcat ]' "java runs as user tomcat (not root)"
   ok 'vm "test -f /etc/systemd/system/tomcat.service"' "unit file in /etc/systemd/system"
   ok '[ "$(http http://$IP:8080)" = 200 ]' "laptop: http://$IP:8080 returns 200"
   echo "  note  prove it starts on boot: vagrant reload, then run this check again" ;;
esac
[ "$FAILED" = 0 ] && echo "RESULT: PASS" || echo "RESULT: not yet — fix the FAIL lines"

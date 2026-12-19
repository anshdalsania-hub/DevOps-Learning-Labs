# DevOps Labs

Hands-on, self-checking labs for learning DevOps — one folder per topic.
Each lab sets up a scenario (often something already broken), you fix it with real commands,
and a checker script tells you **PASS / FAIL per step**. No videos, no slides: you learn by doing.

Everything runs **on your own machine**, in throwaway folders and VMs.
Git "remotes" are local bare repos, so nothing is ever pushed to GitHub.

## Topics

| # | Topic | Required knowledge | Exercises | Needs | Status |
|---|---|---|---|---|---|
| 01 | [Git](01-git/README.md) | [CONCEPTS](01-git/CONCEPTS.md) — basic terminal | 9 — commits, branches, conflicts, remotes, leaked secrets, reflog, rebase, tags, release lines | git 2.28+ | tested |
| 02 | [Vagrant & Linux servers](02-vagrant/README.md) | [CONCEPTS](02-vagrant/CONCEPTS.md) — Linux basics, systemctl, apt/yum | 9 — IP/RAM/CPU, synced folders, provisioning, manual vs automated web + WordPress setup, multi-VM, systemd + Tomcat | VirtualBox 7, Vagrant 2.4+, ~6 GB free RAM | tested (VirtualBox 7.1, Vagrant 2.4.9) |

More topics will be added one by one (networking, bash scripting, AWS, CI/CD, Docker, Kubernetes, Terraform, Ansible, monitoring).
The order loosely follows typical beginner-to-advanced DevOps courses. This repo is independent and contains no course material.

## How to use

```bash
git clone <this repo> devops-labs
cd devops-labs
cp progress-template.md progress.md     # your own notes (git-ignored)
```
Then for each topic: read its `CONCEPTS.md` (required knowledge + short primers), then follow its `README.md`. Every lab works the same way:

| Step | Git lab | Vagrant lab |
|---|---|---|
| Set up a scenario | `./lab.sh setup N` | VM folder + your own `Vagrantfile` |
| Solve it | inside `work/exN` | `vagrant up`, `vagrant ssh`, ... |
| Check | `./lab.sh check N` | `./check.sh N` |
| Start over | `./lab.sh reset N` | `vagrant destroy -f` |

**Rules that make it work**
1. Type the commands yourself. Do not copy solutions.
2. Read the FAIL lines — each one names exactly what is still wrong.
3. Stuck for 10+ minutes? Ask for a **hint**, not the answer.
4. After each exercise, write one line in `progress.md`: what tripped you up.

## Safety
- Checkers only **read** state; they never change your work (except Vagrant Ex 7, which re-runs `vagrant provision` to test idempotency).
- Your practice repos (`01-git/work/`) and VM state (`.vagrant/`) are git-ignored.
- Vagrant labs use private networks (`192.168.56.x`) only — VMs are not exposed on your LAN.
- Clean up VMs when done: `vagrant global-status`, then `vagrant destroy -f <id>`.

## Contributing
New lab = new numbered folder with a `CONCEPTS.md` (required knowledge), a `README.md` (tasks) and a checker script
that prints `PASS`/`FAIL` lines and ends with `RESULT: PASS`. Test it: setup → check fails → solve → check passes.

## License
MIT — see [LICENSE](LICENSE).

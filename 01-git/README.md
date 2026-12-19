# 01 — Git

**Read [CONCEPTS.md](CONCEPTS.md) first** — required knowledge and short primers for every exercise.

How to use:
```
cd 01-git
./lab.sh setup 1      # create the scenario in work/ex1
cd work/ex1           # solve it with git commands
../../lab.sh check 1  # PASS / FAIL per step
cd ../.. && ./lab.sh reset 1   # start over (wipes work/ex1)
```
Try without hints first. Stuck? Ask a mentor (or an AI assistant) for a hint, not the answer.

---

## Ex 1 — First repo (init, config, add, commit, .gitignore)
In `work/ex1` (empty folder):
1. Make it a git repo.
2. Set your name/email **for this repo only** (not global).
3. Make at least 3 commits (any files).
4. Create `app.log` and make git ignore all `*.log` files via `.gitignore` (commit `.gitignore`).
5. End with a clean `git status`.

## Ex 2 — Branch and merge
Repo has `index.html` on `main`.
1. Create branch `feature/about`, add `about.html`, commit.
2. Go back to `main` and merge it **with a merge commit** (no fast-forward).

## Ex 3 — Merge conflict (break/fix)
`main` set `workers=4`, branch `feature/tuning` set `workers=8`.
Merge `feature/tuning` into `main`. Team decided the right value is **workers=6**.
Resolve the conflict and finish the merge.

## Ex 4 — Remote, push, tag
A "server" repo exists at `work/ex4-remote.git` (bare repo = like GitHub).
1. From `work/`, clone it into a folder named `ex4`.
2. Create branch `dev`, add `CHANGELOG.md`, commit.
3. Push `dev` so that local `dev` tracks `origin/dev`.
4. Create an **annotated** tag `v1.0` and push it.

## Ex 5 — Secret committed by mistake (break/fix)
The last commit "Add routes" also committed `config/.env` with a DB password. It is not pushed yet.
Remove `.env` from git history **without deleting the file from disk** and without losing `routes.php`.
Make git ignore it from now on. End with a clean `git status`.

## Ex 6 — Lost commit (break/fix)
Someone ran `git reset --hard` and the commit "Important work - 2 hours" disappeared from `main`.
Find it and create a branch `rescue` pointing at it.

## Ex 7 — Rebase
You are on `feature/report` (2 commits). `main` got a hotfix after you branched.
Update your branch with the latest `main` **using rebase** (no merge commit).

## Ex 8 — Tags in real life (break/fix)
You are in a clone of `work/ex8-remote.git`. History (oldest → newest):
`Initial commit` → `Release 1.0` → `WIP checkout` → `Fix payment bug` → `Add reports`
1. **Wrong release tag:** `v1.0` was put on `WIP checkout` and already pushed. Move it to `Release 1.0`,
   make it **annotated**, and fix it on the server too.
2. **Tag an old commit:** create annotated tag `v1.1` on `Fix payment bug` (not on HEAD) and push it.
3. **Junk tag:** `v1.2-test` was created by mistake (never pushed). Delete it.
4. **Lightweight → annotated:** `beta` is lightweight. Replace it with an annotated tag on the same commit.
   Keep it local only — do not push it.

## Ex 9 — Tags in a team (less guided)
You cloned the server some time ago. Since then a teammate pushed new work and tags,
and deleted a tag on the server. Your clone does not know any of this yet.
1. **Get up to date:** bring the teammate's commits and tag `v2.0` into your clone. Your `main` must match the server.
2. **Patch release:** the latest commit `Fix login typo` is a small fix after `v2.0`.
   Create the right next version tag for it (semantic versioning: MAJOR.MINOR.PATCH) → annotated `v2.0.1`. Push it.
3. **Hotfix an old release:** a customer still runs 1.0 and needs a security fix — without any 2.0 code.
   - Make branch `hotfix/1.0.x` **starting from tag `v1.0`**
   - Add file `security.txt`, commit (exactly 1 commit)
   - Tag that commit annotated `v1.0.1`
   - Push the branch and the tag
4. **Stale tag:** the teammate deleted tag `old-release` on the server, but your clone still has it. Clean it up.

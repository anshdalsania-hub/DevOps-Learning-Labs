# 01 — Git: required knowledge

Read this before the exercises. Each section says which exercise needs it.

## Before you start (you should already know)
- Basic terminal: `cd`, `ls -a`, `pwd`, `cat`, `mkdir`, `echo "x" > file`, `echo "x" >> file`
- One terminal editor: `nano` (`Ctrl+O` save, `Ctrl+X` exit) or `vim` (`i` insert, `Esc`, `:wq` save+quit)
- `pwd` first whenever git says **"not a git repository"** — you are in the wrong folder.

## The three areas (Ex 1)
```
working tree  --git add-->  staging (index)  --git commit-->  repository (.git/)
 your files                  "next commit"                     history
```
`git status` tells you which area each change is in.

## Config levels (Ex 1)
| Level | Applies to | File |
|---|---|---|
| `--system` | every user on the machine | `/etc/gitconfig` |
| `--global` | all your repos | `~/.gitconfig` |
| `--local` | this repo only | `.git/config` |

The nearest level wins: local → global → system. `git config --show-origin user.email` shows where a value comes from.

## .gitignore (Ex 1, Ex 5)
- One pattern per line: `*.log`, `config/.env`, `node_modules/`.
- **Only affects untracked files.** A file already committed stays tracked until `git rm --cached <file>`.

## Branches and merging (Ex 2, Ex 3)
- A branch is just a movable pointer to a commit. `git switch -c <new> [start-point]` creates one.
- **Fast-forward**: the target has no new commits → git just moves the pointer, no merge commit.
- **`--no-ff`**: always creates a merge commit, so history shows a branch existed (common for PRs).
- `git log --oneline --graph --all` — draw history. Use it constantly.

## Merge conflicts (Ex 3)
```
<<<<<<< HEAD          ← your side (branch you are on)
workers=4
=======
workers=8
>>>>>>> feature/x     ← incoming side
```
Flow: `git merge` → CONFLICT → edit file to the final version, delete markers → `git add <file>` → `git commit`.
Panic button before committing: `git merge --abort`.

## Remotes (Ex 4, Ex 9)
- `origin` = the default name of the server you cloned from. `git remote -v` shows it.
- **Bare repo** (`name.git`): history only, no working files — that is what servers (GitHub) store. You cannot `git add` in it.
- `git push -u origin dev` — push and remember `origin/dev` as the upstream.
- **"rejected (non-fast-forward)"**: the server has commits you don't. Integrate first:
  `git pull --rebase` (straight line) or `git pull` (merge commit). **Never `--force` a shared branch.**
- `git fetch` downloads without changing your branches; `git pull` = fetch + merge/rebase.

## Undo tools (Ex 5, Ex 6)
| Command | Effect |
|---|---|
| `git commit --amend` | replace the last commit (only if not pushed) |
| `git reset --soft HEAD~N` | undo N commits, keep changes **staged** |
| `git reset --mixed HEAD~N` (default) | undo N commits, keep changes unstaged |
| `git reset --hard HEAD~N` | undo N commits and **throw changes away** ⚠️ |
| `git rm --cached <file>` | stop tracking a file, keep it on disk |
| `git reflog` | every place HEAD has been — recover "lost" commits |
| `git branch <name> <hash>` | put a name on any commit (rescue it) |

A new commit that deletes a secret does **not** remove it from history — the old commit still has it.
If a secret was pushed: **rotate it first**, then clean history (`git filter-repo`).
The reflog is local only and expires (~90 days). Uncommitted work lost to `reset --hard` is gone.

## Rebase (Ex 7)
Replays your commits on top of another branch → straight history, **new commit hashes**.
Golden rule: **never rebase commits others already pulled.**

| | Merge | Rebase |
|---|---|---|
| History | true record + merge commits | clean line |
| Rewrites commits? | no | yes |
| Safe on shared branches? | yes | no |

## Tags (Ex 4, Ex 8, Ex 9)
A tag is a permanent name for one commit (a branch moves, a tag never does). Used to mark releases;
CI/CD pipelines often deploy when a `v*` tag arrives.

| | Lightweight | Annotated |
|---|---|---|
| Stores | pointer only | pointer + author, date, message |
| Create | `git tag beta` | `git tag -a v1.0 -m "Release 1.0" [hash]` |
| Use for | personal bookmarks | releases |

```
git tag -n                       list with messages
git cat-file -t <tag>            "tag" = annotated, "commit" = lightweight
git push origin v1.0             tags are NOT pushed by plain git push
git tag -d v1.0                  delete locally
git push origin --delete v1.0    delete on the server
git fetch --prune --prune-tags   drop local tags deleted on the server
```
Semantic versioning `MAJOR.MINOR.PATCH`: fix → `2.0.1`, new feature → `2.1.0`, breaking change → `3.0.0`.
Hotfix an old release: `git switch -c hotfix/1.0.x v1.0` (new branch name first, then the start point).

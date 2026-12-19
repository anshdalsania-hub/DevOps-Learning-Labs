#!/usr/bin/env bash
# Git lab: ./lab.sh setup N   -> creates work/exN with the scenario
#          ./lab.sh check N   -> checks your solution
#          ./lab.sh reset N   -> deletes work/exN and sets it up again
# Everything stays inside ./work (next to this script). Remotes are local bare repos.
set -u
LAB="$(cd "$(dirname "$0")" && pwd)"
WORK="$LAB/work"
N="${2:-}"
D="$WORK/ex$N"

# scenario commits use a fixed bot identity (your own config is untouched)
bot() { GIT_AUTHOR_NAME="Lab Bot" GIT_AUTHOR_EMAIL="bot@lab.local" \
        GIT_COMMITTER_NAME="Lab Bot" GIT_COMMITTER_EMAIL="bot@lab.local" git "$@"; }
pass() { echo "  PASS  $1"; }
fail() { echo "  FAIL  $1"; FAILED=1; }
ok()   { if eval "$1" >/dev/null 2>&1; then pass "$2"; else fail "$2"; fi; }

newrepo() { mkdir -p "$1" && git -C "$1" init -q -b main; }

setup() {
  [ -e "$D" ] && { echo "Exercise $N is already set up — no need to run setup again."
                   echo "Next:  cd $D   (then solve it, then: $LAB/lab.sh check $N)"
                   echo "To wipe your work and start over: ./lab.sh reset $N"; exit 0; }
  mkdir -p "$WORK"
  case "$N" in
  1) mkdir -p "$D" ;;
  2) newrepo "$D"; cd "$D"
     echo "<h1>Home</h1>" > index.html; bot add .; bot commit -qm "Add home page" ;;
  3) newrepo "$D"; cd "$D"
     printf 'app_name=shop\nport=8080\nworkers=2\n' > app.conf
     bot add .; bot commit -qm "Add app config"
     bot switch -qc feature/tuning; sed -i 's/workers=2/workers=8/' app.conf
     bot commit -qam "Raise workers to 8"
     bot switch -q main; sed -i 's/workers=2/workers=4/' app.conf
     bot commit -qam "Raise workers to 4" ;;
  4) git init -q --bare -b main "$WORK/ex4-remote.git"
     newrepo "$WORK/ex4-seed"; cd "$WORK/ex4-seed"
     echo "# Shop API" > README.md; bot add .; bot commit -qm "Initial commit"
     bot remote add origin "$WORK/ex4-remote.git"; bot push -q origin main
     cd "$WORK"; rm -rf ex4-seed ;;   # you clone it yourself
  5) newrepo "$D"; cd "$D"
     echo "<?php echo 'hi';" > index.php; bot add .; bot commit -qm "Add index"
     mkdir config; printf 'DB_HOST=localhost\nDB_PASS=SuperSecret123\n' > config/.env
     echo "<?php // routes" > routes.php
     bot add .; bot commit -qm "Add routes" ;;
  6) newrepo "$D"; cd "$D"
     echo "v1" > app.txt; bot add .; bot commit -qm "v1"
     echo "important work" > recovered.txt; bot add .; bot commit -qm "Important work - 2 hours"
     bot reset -q --hard HEAD~1 ;;
  7) newrepo "$D"; cd "$D"
     echo "line1" > main.txt; bot add .; bot commit -qm "Base"
     bot switch -qc feature/report; echo "report" > report.txt; bot add .; bot commit -qm "Add report"
     echo "more" >> report.txt; bot commit -qam "Improve report"
     bot switch -q main; echo "hotfix" > hotfix.txt; bot add .; bot commit -qm "Hotfix on main"
     bot switch -q feature/report ;;
  8) R="$WORK/ex8-remote.git"; git init -q --bare -b main "$R"
     newrepo "$WORK/ex8-seed"; cd "$WORK/ex8-seed"
     echo "shop" > app.txt;            bot add .; bot commit -qm "Initial commit"
     echo "1.0" > VERSION;             bot add .; bot commit -qm "Release 1.0"
     echo "wip" > checkout.txt;        bot add .; bot commit -qm "WIP checkout"
     bot tag v1.0                       # mistake: wrong commit, lightweight
     echo "fixed" > payment.txt;       bot add .; bot commit -qm "Fix payment bug"
     echo "reports" > reports.txt;     bot add .; bot commit -qm "Add reports"
     bot remote add origin "$R"; bot push -q origin main v1.0
     cd "$WORK"; rm -rf ex8-seed
     git clone -q "$R" "$D"; cd "$D"
     bot tag v1.2-test                  # local junk tag, never pushed
     bot tag beta ;;                    # lightweight, should be annotated
  9) R="$WORK/ex9-remote.git"; S="$WORK/ex9-teammate"; git init -q --bare -b main "$R"
     newrepo "$S"; cd "$S"; bot remote add origin "$R"
     echo "shop" > app.txt;        bot add .; bot commit -qm "Initial commit"
     echo "1.0" > VERSION;         bot add .; bot commit -qm "Release 1.0"
     bot tag -a v1.0 -m "Release 1.0"; bot tag old-release
     bot push -q origin main v1.0 old-release
     git clone -q "$R" "$D"              # your clone, taken at this point
     echo "feature x" > x.txt;     bot add .; bot commit -qm "Add feature X"
     echo "2.0" > VERSION;         bot commit -qam "Release 2.0"
     bot tag -a v2.0 -m "Release 2.0"
     echo "login ok" > login.txt;  bot add .; bot commit -qm "Fix login typo"
     bot push -q origin main v2.0; bot push -q origin --delete old-release
     cd "$WORK"; rm -rf "$S" ;;
  *) echo "No exercise $N"; exit 1 ;;
  esac
  echo "Ready: $D"; echo "Task: see README.md, exercise $N"
}

check() {
  [ "$N" = 4 ] && [ ! -d "$D" ] && { echo "FAIL  work/ex4 not found — clone work/ex4-remote.git into work/ex4 first"; exit 1; }
  [ -d "$D" ] || { echo "work/ex$N not found. Run: ./lab.sh setup $N"; exit 1; }
  cd "$D"; FAILED=0; echo "Checking exercise $N"
  case "$N" in
  1) ok '[ -d .git ]' "repo initialised"
     ok '[ "$(git config --local user.name)" ]' "user.name set for this repo (--local)"
     ok '[ "$(git rev-list --count HEAD)" -ge 3 ]' "at least 3 commits"
     ok 'grep -qx "\*.log" .gitignore' ".gitignore has a line *.log"
     ok '! git ls-files | grep -q "\.log$"' "no .log file is tracked"
     ok 'ls *.log' "a .log file exists in the folder (ignored, not committed)"
     ok '[ -z "$(git status --porcelain)" ]' "working tree clean" ;;
  2) ok 'git show-ref -q refs/heads/feature/about' "branch feature/about exists"
     ok 'git cat-file -e main:about.html' "about.html is on main"
     ok '[ "$(git rev-list --merges --count main)" -ge 1 ]' "merged with a merge commit (--no-ff)"
     ok '[ "$(git branch --show-current)" = main ]' "you are back on main" ;;
  3) ok '[ ! -f .git/MERGE_HEAD ]' "merge finished (not in progress)"
     ok '! grep -qE "^(<<<<<<<|=======|>>>>>>>)" app.conf' "no conflict markers left"
     ok 'grep -qx "workers=6" app.conf' "app.conf has workers=6"
     ok '[ "$(git rev-list --parents -n1 main | wc -w)" -eq 3 ]' "last commit on main is a merge" ;;
  4) R="$WORK/ex4-remote.git"
     ok 'git -C "$R" show-ref -q refs/heads/dev' "remote has branch dev"
     ok 'git -C "$R" cat-file -e dev:CHANGELOG.md' "dev on remote has CHANGELOG.md"
     ok 'git -C "$R" show-ref -q refs/tags/v1.0' "remote has tag v1.0"
     ok '[ "$(git -C "$R" cat-file -t v1.0)" = tag ]' "v1.0 is an annotated tag (-a)"
     ok '[ "$(git rev-parse --abbrev-ref dev@{upstream})" = origin/dev ]' "local dev tracks origin/dev (-u)" ;;
  5) ok '! git log --all --format= --name-only | grep -q "config/.env"' "config/.env is in NO commit"
     ok '[ -f config/.env ]' "config/.env still exists on disk"
     ok 'git check-ignore -q config/.env' "config/.env is ignored"
     ok 'git cat-file -e HEAD:routes.php' "routes.php still committed"
     ok '[ -z "$(git status --porcelain)" ]' "working tree clean" ;;
  6) ok 'git show-ref -q refs/heads/rescue' "branch rescue exists"
     ok 'git cat-file -e rescue:recovered.txt' "rescue has recovered.txt"
     ok '[ "$(git log -1 --format=%s rescue)" = "Important work - 2 hours" ]' "rescue points at the lost commit" ;;
  7) ok '[ "$(git merge-base main feature/report)" = "$(git rev-parse main)" ]' "feature/report is based on latest main"
     ok '[ "$(git rev-list --merges --count main..feature/report)" -eq 0 ]' "no merge commits (rebased, not merged)"
     ok '[ "$(git rev-list --count main..feature/report)" -eq 2 ]' "your 2 feature commits kept"
     ok 'git cat-file -e feature/report:hotfix.txt' "feature now has hotfix.txt" ;;
  8) R="$WORK/ex8-remote.git"
     subj() { git -C "$1" log -1 --format=%s "$2^{commit}" 2>/dev/null; }
     ok '[ "$(subj "$R" v1.0)" = "Release 1.0" ]' "server: v1.0 points at 'Release 1.0'"
     ok '[ "$(git -C "$R" cat-file -t v1.0)" = tag ]' "server: v1.0 is annotated"
     ok '[ "$(subj . v1.0)" = "Release 1.0" ]' "local: v1.0 also fixed"
     ok '[ "$(subj "$R" v1.1)" = "Fix payment bug" ]' "server: v1.1 points at 'Fix payment bug'"
     ok '[ "$(git -C "$R" cat-file -t v1.1)" = tag ]' "server: v1.1 is annotated"
     ok '! git show-ref -q refs/tags/v1.2-test' "local: v1.2-test deleted"
     ok '! git -C "$R" show-ref -q refs/tags/v1.2-test' "server: v1.2-test never pushed"
     ok '[ "$(git cat-file -t beta)" = tag ]' "local: beta is now annotated"
     ok '[ "$(subj . beta)" = "Add reports" ]' "local: beta still on 'Add reports'"
     ok '! git -C "$R" show-ref -q refs/tags/beta' "server: beta not pushed (local only)" ;;
  9) R="$WORK/ex9-remote.git"; H="hotfix/1.0.x"
     subj() { git -C "$1" log -1 --format=%s "$2^{commit}" 2>/dev/null; }
     ok 'git show-ref -q refs/tags/v2.0' "local: you have teammate's tag v2.0"
     ok '[ "$(git rev-parse main)" = "$(git -C "$R" rev-parse main)" ]' "local main is up to date with server"
     ok '[ "$(subj "$R" v2.0.1)" = "Fix login typo" ]' "server: v2.0.1 on 'Fix login typo'"
     ok '[ "$(git -C "$R" cat-file -t v2.0.1)" = tag ]' "server: v2.0.1 is annotated"
     ok 'git -C "$R" show-ref -q refs/heads/$H' "server: branch $H exists"
     ok '[ "$(git -C "$R" rev-parse $H~1)" = "$(git -C "$R" rev-parse "v1.0^{commit}")" ]' "server: $H has exactly 1 commit on top of v1.0"
     ok 'git -C "$R" cat-file -e $H:security.txt' "server: $H has security.txt"
     ok '! git -C "$R" cat-file -e $H:login.txt' "server: $H has no 2.0 code (login.txt)"
     ok '[ "$(git -C "$R" rev-parse "v1.0.1^{commit}")" = "$(git -C "$R" rev-parse $H)" ]' "server: v1.0.1 on tip of $H"
     ok '[ "$(git -C "$R" cat-file -t v1.0.1)" = tag ]' "server: v1.0.1 is annotated"
     ok '! git show-ref -q refs/tags/old-release' "local: stale tag old-release removed" ;;
  *) echo "No exercise $N"; exit 1 ;;
  esac
  [ "$FAILED" = 0 ] && echo "RESULT: PASS" || echo "RESULT: not yet — fix the FAIL lines"
}

case "${1:-}" in
  setup) setup ;;
  check) check ;;
  reset) rm -rf "$D" "$WORK/ex$N-remote.git"; setup ;;
  *) sed -n '2,5p' "$0" ;;
esac

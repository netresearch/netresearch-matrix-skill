#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: Lufox Digital GmbH
#
# Checks the hook setup in .envrc: the legacy core.hooksPath is removed only
# when pre-commit is available, another value is kept and the refusal of
# pre-commit install is shown, and a missing pre-commit changes nothing.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
ENVRC="$ROOT/.envrc"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
# The fixtures see neither the caller's Git configuration nor its repository:
# a global core.hooksPath would show once .envrc removes the local one, and an
# inherited GIT_DIR would send the writes of the fixtures to the caller's
# repository.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
while read -r var; do unset "$var"; done < <(git rev-parse --local-env-vars)
fail=0
check() {
  local name=$1 got=$2 want=$3
  if [[ "$got" == "$want" ]]; then
    echo "ok   $name"
  else
    echo "FAIL $name: expected [$want], got [$got]"
    fail=1
  fi
}

stub_dir="$work/bin"
mkdir -p "$stub_dir"
# The stub names this bash by path: the PATH below holds no bash.
printf '#!%s\n' "$BASH" > "$stub_dir/pre-commit"
cat >> "$stub_dir/pre-commit" <<'STUB'
echo "$*" >> "$PRE_COMMIT_LOG"
if [ -n "$(git config --get core.hooksPath)" ]; then
  echo "[ERROR] Cowardly refusing to install hooks with core.hooksPath set."
  exit 1
fi
echo "pre-commit installed at .git/hooks/pre-commit"
STUB
chmod +x "$stub_dir/pre-commit"

repo() { local d="$work/$1"; git init -q "$d"; echo "$d"; }
# .envrc needs only git. A directory with git alone keeps a pre-commit that
# shares a directory with git (/usr/bin after apt install) out of the test.
tools="$work/tools"
mkdir -p "$tools"
ln -s "$(command -v git)" "$tools/git"
path_with_stub="$stub_dir:$tools"
path_without="$tools"

d=$(repo legacy); git -C "$d" config core.hooksPath Build/hooks
err=$(cd "$d" && PATH="$path_with_stub" PRE_COMMIT_LOG="$work/legacy.log" "$BASH" "$ENVRC" 2>&1 >/dev/null) || true
check "legacy Build/hooks is removed" "$(git -C "$d" config --get core.hooksPath || true)" ""
check "pre-commit install runs" "$(cat "$work/legacy.log")" "install"
check "a successful install is quiet" "$err" ""

d=$(repo custom); git -C "$d" config core.hooksPath .husky
err=$(cd "$d" && PATH="$path_with_stub" PRE_COMMIT_LOG="$work/custom.log" "$BASH" "$ENVRC" 2>&1 >/dev/null) || true
check "another core.hooksPath is kept" "$(git -C "$d" config --get core.hooksPath)" ".husky"
case "$err" in *"Cowardly refusing"*) r=shown ;; *) r=hidden ;; esac
check "the refusal of pre-commit install is shown" "$r" "shown"

d=$(repo missing); git -C "$d" config core.hooksPath Build/hooks
err=$(cd "$d" && PATH="$path_without" "$BASH" "$ENVRC" 2>&1 >/dev/null) || true
check "without pre-commit the setting stays" "$(git -C "$d" config --get core.hooksPath)" "Build/hooks"
case "$err" in *"pre-commit is not installed"*) r=shown ;; *) r=hidden ;; esac
check "without pre-commit a notice is shown" "$r" "shown"

exit "$fail"

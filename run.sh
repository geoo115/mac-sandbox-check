#!/usr/bin/env bash
# run.sh ARCH: unpacks the check for this architecture, runs it once, and leaves
# what it says in out/, encrypted. CHECK_KEY is the key. Nothing of it is printed:
# the log of a public repository can be read by anybody.
set -euo pipefail
arch=$1
here=$PWD
mkdir -p out
work=$(mktemp -d)
crypt() { openssl enc "$@" -aes-256-cbc -pbkdf2 -iter 200000 -md sha256 -pass env:CHECK_KEY; }
(cd "$here" && shasum -a 256 -c "check-$arch.sum")
crypt -d -in "check-$arch.enc" -out "$work/check.tar.gz"
tar -C "$work" -xzf "$work/check.tar.gz"
cd "$work"/*-mac-check
code=0
bash ./mac-check.sh >"$work/said" 2>&1 || code=$?
{ echo "exit $code"; cat "$work/said"; echo; echo "=== report"; cat mac-report.txt 2>/dev/null || echo "none"; } >"$work/all"
crypt -salt -in "$work/all" -out "$here/out/report-$arch.enc"
echo "done, exit $code, $(wc -c <"$work/all" | tr -d ' ') bytes"

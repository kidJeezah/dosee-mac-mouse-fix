#!/bin/zsh
set -eu
set -o pipefail
cd "${0:A:h}/.."
tmp=$(mktemp -d)
trap 'rm -f "$tmp/probe"; rmdir "$tmp"' EXIT
clang -arch x86_64 branch.s tests/probe.c -o "$tmp/probe"
"$tmp/probe"
expected=$(sed -n 's/^hex=//p' Install.command)
actual=$(od -An -v -tx1 "$tmp/probe" | tr -d ' \n')
[[ ${#expected} == 138 && "$actual" == *"$expected"* ]] || {
  echo "Assembly differs from Install.command"; exit 1
}
echo 'All 69 replacement bytes match the compiled test harness.'
unzip -p Install.zip Install.command | cmp - Install.command
[[ $(unzip -Z1 Install.zip) == Install.command ]]
echo 'Installer ZIP contains exactly the reviewed script.'

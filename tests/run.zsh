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
prompt=docs/install-with-ai.txt
sed -n '/^```text$/,/^```$/p' README.md | sed '1d;$d' | cmp - "$prompt"
grep -Fxq "$(shasum -a 256 Install.command | cut -d' ' -f1)" "$prompt"
echo 'The README prompt matches the shareable file and installer checksum.'

#!/bin/zsh
set -eu
set -o pipefail
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
root=${0:A:h}
app="${1:-$HOME/Library/Application Support/Steam/steamapps/common/Divinity Original Sin Enhanced Edition/Divinity - Original Sin.app}"
exe="$app/Contents/MacOS/Divinity - Original Sin"
lib="$app/Contents/Frameworks/iggy_mac64.dylib"
hash_file() { shasum -a 256 "$1" | cut -d' ' -f1; }
[[ -f "$exe" && -f "$lib" ]] || { echo "Game not found. See README.md."; exit 1; }
[[ $(hash_file "$exe") == d7dfbb0f3392d11b537eccd7c674716cc1c22dc69fd6d419469fa4ff53b9cd1b &&
   $(hash_file "$lib") == 868903e4d8ee6b65e6a3dd71b857153bb253430316a1cba02605e814e6913bdb ]] ||
   { echo "Unsupported game build. No patch applied."; exit 1; }
out="$root/local"
[[ ! -L "$out" ]] || { echo "Unexpected symlink at $out"; exit 1; }
if [[ ${2:-} == run ]]; then
  [[ -f "$out/sha256" && $(hash_file "$out/iggy_mac64.dylib") == "$(<"$out/sha256")" ]] ||
    { echo "Missing or changed patch. Run setup again."; exit 1; }
  [[ ! -L "$out/iggy_mac64.dylib" ]] || exit 1
  codesign --verify "$out/iggy_mac64.dylib"
  cd "${exe:h}"
  export SteamAppId=373420 SteamGameId=373420
  export DYLD_LIBRARY_PATH="$out${DYLD_LIBRARY_PATH:+:$DYLD_LIBRARY_PATH}"
  exec "$exe"
fi
[[ "$root" != *:* ]] || { echo "Move the script to a folder without a colon."; exit 1; }
mkdir -p "$out"
[[ ! -d "$out/iggy_mac64.dylib" && ! -d "$out/sha256" ]] || exit 1
tmp=$(mktemp -d "$root/.build.XXXXXXXX")
trap 'rm -f "$tmp/iggy_mac64.dylib" "$tmp/sha256"; rmdir "$tmp"' EXIT
file="$tmp/iggy_mac64.dylib"
cat "$lib" > "$file"
# 69-byte x86_64 replacement. See branch.s for the annotated logic.
hex=ffc341833e077530498b4608493b85d029000075304d85ff7419498b8d002a0000e310498d95b02600004839d10f95c2410817e9ef040000498b85d0290000498946089090
[[ ${#hex} == 138 ]]
# printf in zsh supports byte escapes. Write only to the private copy.
for ((i=1;i<=138;i+=2)); do printf '%b' "\\x${hex[i,i+1]}"; done | dd of="$file" bs=1 seek=$((0x261cb)) conv=notrunc 2>/dev/null
[[ $(hash_file "$file") == 521a4a21d0cda32c640a7e9d498184ae27801c5d0f81f770222006c3d76baa62 ]] || { echo "Patch verification failed."; exit 1; }
chmod 700 "$file"
codesign --force --sign - "$file"
codesign --verify "$file"
hash_file "$file" > "$tmp/sha256"
mv -f "$file" "$out/iggy_mac64.dylib"
mv -f "$tmp/sha256" "$out/sha256"
echo "Ready. Use this Steam launch option:"
echo "/bin/zsh \"$root/steam.zsh\" %command%"

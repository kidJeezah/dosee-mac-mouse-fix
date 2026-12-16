#!/bin/bash
# Divinity Original Sin Enhanced Edition, macOS Steam build 9676486.
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
umask 077
steam="$HOME/Library/Application Support/Steam"
home="$HOME/.dosee-mouse-fix"
lib=iggy_mac64.dylib
fail() { echo "$*" >&2; exit 1; }
sha() { shasum -a 256 "$1" | cut -d' ' -f1; }
[[ "$HOME" =~ ^/[a-zA-Z0-9._/-]+$ && ! -L "$home" ]] || fail "Unsupported home folder."
option="/bin/bash $home/Install.command --play %command%"

find_game() {
  local base
  while IFS= read -r base; do
    apps="$base/steamapps"
    app="$apps/common/Divinity Original Sin Enhanced Edition/Divinity - Original Sin.app"
    exe="$app/Contents/MacOS/Divinity - Original Sin"
    src="$app/Contents/Frameworks/$lib"
    if [[ -f "$exe" && -f "$src" && -f "$apps/appmanifest_373420.acf" ]]; then return; fi
  done < <(echo "$steam"; sed -n 's/^[[:space:]]*"path"[[:space:]]*"\([^"]*\)".*/\1/p' "$steam/steamapps/libraryfolders.vdf" 2>/dev/null)
  fail "Game not found. Install the Mac Steam edition and launch it once."
}
verify_game() {
  [[ $(sha "$exe") == d7dfbb0f3392d11b537eccd7c674716cc1c22dc69fd6d419469fa4ff53b9cd1b &&
     $(sha "$src") == 868903e4d8ee6b65e6a3dd71b857153bb253430316a1cba02605e814e6913bdb ]] ||
    fail "Unsupported build. Clear the game's Steam launch options to play without the fix."
}
find_game
if [[ ${1:-} == --play ]]; then
  verify_game
  [[ -f "$home/sha256" && ! -L "$home/$lib" && $(sha "$home/$lib") == "$(<"$home/sha256")" ]] ||
    fail "Patch missing or changed. Run Install.command again."
  codesign --verify "$home/$lib"
  cd "${exe%/*}"
  export SteamAppId=373420 SteamGameId=373420
  export DYLD_LIBRARY_PATH="$home${DYLD_LIBRARY_PATH:+:$DYLD_LIBRARY_PATH}"
  exec "$exe"
fi

require_closed() {
  local client="$steam/Steam.AppBundle/Steam/Contents/MacOS/steam_osx"
  [[ -f "$client" ]] || fail "Steam client not found."
  if lsof -t "$client" "$exe" > /dev/null; then
    fail "Quit the game and Steam (Command-Q), then open Install.command again."
  else
    [[ $? == 1 ]] || fail "Could not check whether Steam is running."
  fi
}
require_closed
owner=$(awk -F'"' '$2=="LastOwner" {print $4}' "$apps/appmanifest_373420.acf")
[[ "$owner" =~ ^[0-9]{17}$ ]] || fail "Launch the game from Steam once first."
cfg="$steam/userdata/$((10#$owner - 76561197960265728))/config/localconfig.vdf"
[[ -f "$cfg" && ! -L "$cfg" ]] || fail "Steam profile not found. Launch the game once first."
tmp=$(mktemp -d "${cfg%/*}/.dosee.XXXXXXXX")
trap 'rm -f "$tmp"/{original,updated,Install.command,sha256,iggy_mac64.dylib}; rmdir "$tmp"' EXIT
cp -p "$cfg" "$tmp/original"
mode=${1:-install}
if [[ $# == 0 ]] && grep -Fq "$option" "$tmp/original"; then
  echo "Already installed. Type REMOVE to uninstall, or press Return to keep it."
  read -r answer || exit 0
  [[ "$answer" == REMOVE ]] || exit 0
  mode=remove
fi
[[ "$mode" == install || "$mode" == remove ]] || fail "Unknown option."
# Preserve every byte outside the game's own launch option. Reject unknown layouts.
perl -0777 -e '
  use strict;
  my ($mode,$opt)=splice @ARGV,0,2;
  my $v=<>;
  my @blocks=($v =~ /^(\t{5}"373420"\r?\n\t{5}\{\r?\n.*?^\t{5}\}\r?$)/msg);
  die "Launch the game once or check the Steam profile.\n" unless @blocks==1;
  my $old=$blocks[0];
  my $new=$old;
  my $nl=($old =~ /\r\n/ ? "\r\n" : "\n");
  my $key="\t"x6 . "\"LaunchOptions\"\t\t";
  my $row=$key."\"$opt\"".$nl;
  if ($old =~ /^\s*"LaunchOptions"/mi) {
    if (index($old,$row)>=0) {
      $new =~ s/\Q$row\E// if $mode eq "remove";
    } elsif ($mode eq "install" && $new =~ s/^\t{6}"LaunchOptions"[ \t]+""\r?\n/$row/m) {
      # Steam may keep an empty option after the user clears it.
    } else { die "Existing launch options preserved. Save and clear them in Steam first.\n"; }
  } elsif ($mode eq "install") {
    $new =~ s/^(\t{5}\{\r?\n)/$1$row/m or die "Unexpected Steam format.\n";
  }
  substr($v,index($v,$old),length($old),$new);
  print $v;
' "$mode" "$option" "$tmp/original" > "$tmp/updated"
if [[ "$mode" == install ]]; then
  verify_game
  mkdir -p "$home"
  file="$tmp/$lib"
  cat "$src" > "$file"
  # Preserve the non-root hit bit on repeated moves without another move callback.
hex=ffc341833e077530498b4608493b85d029000075304d85ff7419498b8d002a0000e310498d95b02600004839d10f95c2410817e9ef040000498b85d0290000498946089090
  printf '%s' "$hex" | perl -ne 'print pack("H*",$_)' | dd of="$file" bs=1 seek=$((0x261cb)) conv=notrunc 2>/dev/null
  [[ $(sha "$file") == 521a4a21d0cda32c640a7e9d498184ae27801c5d0f81f770222006c3d76baa62 ]] || fail "Patch verification failed."
  chmod 700 "$file"
  codesign --force --sign - "$file"
  codesign --verify "$file"
  sha "$file" > "$tmp/sha256"
  cat "$0" > "$tmp/Install.command"
  chmod 700 "$tmp/Install.command"
  for name in "$lib" sha256 Install.command; do
    [[ ! -d "$home/$name" ]] || fail "Unexpected destination folder."
    mv -f "$tmp/$name" "$home/$name"
  done
fi
require_closed
cmp -s "$cfg" "$tmp/original" || fail "Steam settings changed. Close Steam and try again."
if ! cmp -s "$tmp/updated" "$cfg"; then
  chmod "$(stat -f %Lp "$cfg")" "$tmp/updated"
  mv -f "$tmp/updated" "$cfg"
fi
if [[ "$mode" == remove ]]; then
  rm -f "$home/$lib" "$home/Install.command" "$home/sha256"
  rmdir "$home" 2>/dev/null || true
  echo "Mouse fix removed. You can reopen Steam."
else
  echo "Installed. Open Steam and click Play."
fi

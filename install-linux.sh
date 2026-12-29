#!/usr/bin/env bash
# Run as your normal account. Release copies include the source and package hashes.
set -euo pipefail
mode=${1:-auto}
case "$mode" in auto|--source|--check) ;; *) echo "Usage: bash install-linux.sh [--source|--check]"; exit 2;; esac
. /etc/os-release
arch=$(uname -m)
version=${VERSION_ID:-unknown}
printf '%s %s\n' "$PRETTY_NAME" "$arch"
base=https://github.com/jan-210495/vlc-lrec/releases/download/v0.1.0-beta.2
dir=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
admin=()
if (( EUID != 0 )); then admin=(sudo); fi
# RELEASE_PAYLOAD
if [[ $mode == --check ]]; then
  command -v vlc || echo "Native VLC missing"
  pkg-config --modversion vlc-plugin || echo "VLC development files missing"
  exit 0
fi
if pgrep -x vlc >/dev/null 2>&1; then echo 'Close VLC before installing.'; exit 1; fi
if [[ $mode == auto && $ID == ubuntu && $arch == x86_64 && ( $version == 24.04 || $version == 26.04 ) && -f $tmp/debs.sha256 ]]; then
  name=vlc-lrec-ubuntu-$version-amd64.deb
  cd "$tmp"
  if [[ -f $dir/$name ]]; then cp "$dir/$name" .; else
    if ! command -v curl >/dev/null; then "${admin[@]}" apt-get --no-remove install curl; fi
    curl -fsSL --retry 3 "$base/$name" -o "$name"
  fi
  grep -F "  $name" debs.sha256 | sha256sum -c -
  if apt-get -s install "./$name" --no-remove >/dev/null 2>&1; then
    "${admin[@]}" apt-get --no-remove install "./$name"
    echo 'Reopen VLC and load a trusted .lrec file.'
    exit 0
  fi
  echo 'No compatible package dependencies. Trying a local build.'
fi
if [[ -f $tmp/lrec.cpp ]]; then dir=$tmp; fi
[[ -f $dir/lrec.cpp && -f $dir/Makefile ]] || { echo 'Download the standalone installer or run from the source directory.'; exit 1; }
if command -v dpkg-query >/dev/null && [[ $(dpkg-query -W -f='${Status}' vlc-lrec 2>/dev/null || true) == 'install ok installed' ]]; then
  echo 'Remove the managed package first with sudo apt remove vlc-lrec, then rerun.'; exit 1
fi
if ! (command -v g++ && command -v make && command -v vlc && pkg-config --exists vlc-plugin libavutil libavcodec zlib) >/dev/null 2>&1; then
  case " $ID ${ID_LIKE:-} " in
    *" debian "*|*" ubuntu "*) "${admin[@]}" apt-get --no-remove install vlc build-essential pkg-config libvlccore-dev libavcodec-dev libavutil-dev zlib1g-dev ;;
    *) echo 'Install native VLC 3, its plugin SDK, FFmpeg and zlib development headers, g++, pkg-config and make.'; exit 1 ;;
  esac
fi
[[ $(pkg-config --modversion vlc-plugin) == 3.* ]] || { echo 'Requires the VLC 3 plugin SDK'; exit 1; }
target=$(pkg-config --variable=pluginsdir vlc-plugin)/demux
[[ $target == /* && -d $target && $target != /demux ]] || exit 1
mkdir "$tmp/src"
cp "$dir/lrec.cpp" "$dir/Makefile" "$tmp/src/"
make -C "$tmp/src"
"${admin[@]}" install -m755 "$tmp/src/liblrec_plugin.so" "$target/liblrec_plugin.so"
echo "Installed in $target. Reopen VLC."

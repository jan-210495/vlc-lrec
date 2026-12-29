#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
. /etc/os-release
[[ $ID == ubuntu && $VERSION_ID == "$1" ]]
apt-get update -qq
apt-get install -y --no-install-recommends build-essential pkg-config vlc vlc-plugin-base libvlccore-dev libavcodec-dev libavutil-dev zlib1g-dev python3-vlc
make -B
mkdir -p debian pkg/DEBIAN out
make install DESTDIR="$PWD/pkg"
printf 'Source: vlc-lrec\nSection: video\nPriority: optional\nMaintainer: VLC LREC <150586363+jan-210495@users.noreply.github.com>\n\nPackage: vlc-lrec\nArchitecture: any\nDescription: Linktivity demuxer\n' > debian/control
deps=$(dpkg-shlibdeps -O ./liblrec_plugin.so | sed -n 's/^shlibs:Depends=//p')
test -n "$deps"
cat > pkg/DEBIAN/control <<END
Package: vlc-lrec
Version: 0.1.0~beta2+ubuntu$VERSION_ID
Architecture: $(dpkg --print-architecture)
Section: video
Priority: optional
Maintainer: VLC LREC <150586363+jan-210495@users.noreply.github.com>
Depends: vlc (>= 3), vlc (<< 4), $deps
Description: Play Linktivity LREC lecture recordings in VLC 3
END
mkdir -p pkg/usr/share/doc/vlc-lrec
cp README.md pkg/usr/share/doc/vlc-lrec/README.md
cp README.ar.md packaging/NOTICE.txt packaging/COPYING.LGPLv2.1 pkg/usr/share/doc/vlc-lrec/
deb="out/vlc-lrec-ubuntu-$VERSION_ID-amd64.deb"
dpkg-deb --build --root-owner-group pkg "$deb"
dpkg-deb -I "$deb"
apt-get install -y "./$deb"
cp liblrec_plugin.so out/
python3 fixture.py
export HOME=/tmp/lrec-user
mkdir -p "$HOME"
chown nobody "$HOME"
runuser -u nobody -- env HOME="$HOME" /usr/bin/python3 test.py fixture.lrec
apt-get remove -y vlc-lrec
test ! -f "$(pkg-config --variable=pluginsdir vlc-plugin)/demux/liblrec_plugin.so"

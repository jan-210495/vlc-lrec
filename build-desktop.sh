#!/usr/bin/env bash
# Run from the repository root on Linux (MinGW) or macOS (native).
set -euo pipefail
target=${1:?choose windows, macos or macos-arm64}
mkdir -p build
cd build
fetch() {
  test -f "$1" || curl -fLsS --retry 4 --retry-all-errors "$2" -o "$1"
  echo "$3  $1" | shasum -a 256 -c -
}
base=https://download.videolan.org/pub/videolan/vlc/3.0.23
fetch vlc-3.0.23.tar.xz "$base/vlc-3.0.23.tar.xz" e891cae6aa3ccda69bf94173d5105cbc55c7a7d9b1d21b9b21666e69eff3e7e0
fetch ffmpeg-7.1.1.tar.xz https://ffmpeg.org/releases/ffmpeg-7.1.1.tar.xz 733984395e0dbbe5c046abda2dc49a5544e7e0e1e2366bba849222ae9e3a03b1
tar xf vlc-3.0.23.tar.xz vlc-3.0.23/include
tar xf ffmpeg-7.1.1.tar.xz
flags=(-Ivlc-3.0.23/include -idirafter ffmpeg-7.1.1 -D__PLUGIN__ -DMODULE_NAME=lrec '-DMODULE_STRING="lrec"' -D_FILE_OFFSET_BITS=64)
case "$target" in
 windows)
  fetch vlc-3.0.23-win64.zip "$base/win64/vlc-3.0.23-win64.zip" 992d19dbd0b8a7cde9167d2f7780b1ef6f92acc8a71acfa736101a21f35181e1
  unzip -oq vlc-3.0.23-win64.zip vlc-3.0.23/libvlccore.dll
  zsha=9a93b2b7dfdac77ceba5a558a580e74667dd6fede4585b91eefb60f03b72df23
  if ! fetch z.tar.gz https://zlib.net/fossils/zlib-1.3.1.tar.gz "$zsha"; then
    fetch upstream.tar.gz https://github.com/madler/zlib/releases/download/v1.3.1/zlib-1.3.1.tar.gz "$zsha"
    cp upstream.tar.gz z.tar.gz
  fi
  tar xf z.tar.gz
  prefix=x86_64-w64-mingw32-
  make -C zlib-1.3.1 -j4 -f win32/Makefile.gcc PREFIX=$prefix libz.a
  flags+=(-Izlib-1.3.1 -DNOMINMAX -D_WIN32_WINNT=0x0601)
  cxx=${prefix}g++
  conf=(--enable-cross-compile --target-os=mingw32 --arch=x86_64 --cross-prefix=$prefix)
  libs=(-shared -static vlc-3.0.23/libvlccore.dll zlib-1.3.1/libz.a -lbcrypt -lws2_32)
  ext=dll ;;
 macos|macos-arm64)
  cxx=clang++
  conf=(--enable-pic)
  if [[ "$target" == macos-arm64 && "$(uname -m)" != arm64 ]]; then
    flags+=(-arch arm64)
    conf+=(--enable-cross-compile --target-os=darwin --arch=aarch64
           --cc=clang --extra-cflags="-arch arm64" --extra-ldflags="-arch arm64"
           --disable-asm)
  fi
  libs=(-dynamiclib -undefined dynamic_lookup -lz -framework CoreFoundation -framework CoreVideo)
  ext=dylib ;;
 *) exit 2 ;;
esac
(cd ffmpeg-7.1.1
 ./configure "${conf[@]}" --disable-autodetect --disable-programs --disable-doc --disable-network --disable-everything --disable-x86asm --disable-avformat --disable-avdevice --disable-avfilter --disable-swscale --disable-swresample --enable-decoder=truespeech
 make -j4 libavcodec/libavcodec.a libavutil/libavutil.a)
"$cxx" -std=c++17 -O2 "${flags[@]}" ../lrec.cpp ffmpeg-7.1.1/{libavcodec/libavcodec.a,libavutil/libavutil.a} "${libs[@]}" -o liblrec_plugin.$ext

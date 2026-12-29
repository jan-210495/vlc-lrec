# VLC LREC

This native demux module reads local SVU Linktivity recordings directly. Open trusted files only. Tested with Debian 13 x86-64, VLC 3.0.24 and FFmpeg 7.1 on one GHS102 lecture. Use a distribution VLC 3 package with matching headers. Snap, Flatpak and VLC 4 builds are untested.

## Build and run on Debian 13

    sudo apt install vlc libvlccore-dev libavcodec-dev libavutil-dev zlib1g-dev g++ make pkg-config
    make
    ./play "/path/to/lecture.lrec"

The launcher loads plugins from this folder for one VLC instance. Keep the directory private. Drag the seek bar or use Ctrl+T to jump. No Python or MP4 is needed for playback.

## Optional system installation

Close VLC first. Run these commands in the source directory.

    sudo make install
    vlc --reset-plugins-cache "/path/to/lecture.lrec"

After the first run, open recordings normally in VLC. Select All Files in the file chooser if needed. To uninstall the system copy, remove only liblrec_plugin.so from the demux folder printed by make install and restart VLC with --reset-plugins-cache. Rebuild with make -B after major VLC or FFmpeg updates.

## Scope

The module decodes 8 kHz TrueSpeech per speaker at open, mixes to mono and keeps a 32-bit sample buffer (about 115 MB per hour) plus compressed screen updates. Startup takes a few seconds on the test machine. Forward seeks apply remaining rectangles. Backward seeks rebuild the indexed screen from the start. Video renders every 100 ms. Audio gain differs from the MP4 converter. Chat and separate annotations are not decoded. Other recording variants, palette changes and screen resizing may fail. Limits include 4 hours, 256 MiB input, 128 audio sources and 4096 pixels per dimension.

Optional test with python3-vlc installed after building locally

    VLC_PLUGIN_PATH="$PWD" python3 test.py "/path/to/lecture.lrec"

The test checks seekability, percentage jumps and audio callbacks. Silent passages may have zero peak.

## Windows x64 (experimental)

Build from Linux using the POSIX MinGW-w64 compiler. On Ubuntu install
`g++-mingw-w64-x86-64-posix make curl unzip xz-utils perl` and run

    bash build-desktop.sh windows

For testing, extract the official VLC 3.0.23 win64 portable ZIP into a new folder.
Copy only `build/liblrec_plugin.dll` to its `plugins/demux` directory. From
PowerShell in the portable folder run

    .\vlc.exe --no-one-instance --no-plugins-cache "C:\path\to\lecture.lrec"

Remove that DLL to uninstall. Do not mix 32-bit and 64-bit binaries.
Windows playback and seeking passed automated tests with VLC 3.0.23.

## macOS (experimental)

With Xcode command line tools installed, run `bash build-desktop.sh macos`
on the same architecture as VLC 3. Use a clean checkout for each build target.
To test without modifying the signed app, copy only the resulting dylib to a
dedicated directory and run

    mkdir -p "$HOME/.local/lib/vlc-lrec"
    cp build/liblrec_plugin.dylib "$HOME/.local/lib/vlc-lrec/"
    VLC_PLUGIN_PATH="$HOME/.local/lib/vlc-lrec" /Applications/VLC.app/Contents/MacOS/VLC --no-plugins-cache "/path/to/lecture.lrec"

For Apple Silicon cross-compilation on Intel use `bash build-desktop.sh macos-arm64`. The macOS runtime is unverified. macOS signing or library validation
may prevent loading an unsigned plugin. Do not disable system security features.

## Development

The workflow tests the Linux build using synthetic input and builds
macOS and cross-compiled Windows builds. Download artifacts only from trusted
commits. A successful build alone does not establish playback compatibility.
Run the same seek test locally with a trusted recording before reporting results.
Please keep student recordings, screenshots and personal details out of issues.

The port build script pins VLC 3.0.23 headers and FFmpeg 7.1.1 source archives.
It builds static FFmpeg libraries with the TrueSpeech decoder and uses zlib
1.3.1 on Windows. Review upstream licensing and source/relinking requirements
before redistributing builds. This is an independent desktop project.
VLC mobile apps would need a separate app build with integrated modules.

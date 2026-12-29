# VLC LREC · تشغيل محاضرات الجامعة الافتراضية السورية

[Download beta 2 / تحميل النسخة التجريبية الثانية](https://github.com/jan-210495/vlc-lrec/releases/tag/v0.1.0-beta.2) · [دليل التثبيت بالعربية](README.ar.md)

Play supported Linktivity `.lrec` recordings in desktop VLC 3. Open a trusted file with **Ctrl+O** and choose **All Files**, or drag it into VLC. Seek with the timeline. No conversion is needed.

## Windows x64

1. Install [64-bit desktop VLC 3](https://www.videolan.org/vlc/) and close VLC.
2. Run **vlc-lrec-windows-x64-setup.exe**. If asked, confirm the VLC folder containing `vlc.exe`. The installer requests administrator permission and replaces the previous LREC DLL.
3. Reopen VLC. To uninstall, close VLC and remove **VLC LREC** from Windows Settings → Apps.

The installer is unsigned. Only run trusted downloads. Do not disable security protections. For portable VLC, use the Windows ZIP and copy only `liblrec_plugin.dll` into `plugins/demux`. Remove that DLL to undo a manual install.

## Ubuntu 24.04 and 26.04 (amd64)

Use native APT VLC 3. Snap and Flatpak have separate plugin directories. Close VLC. Download **one** package matching Settings → About, then run the matching command from Downloads.

| Ubuntu | Command |
|---|---|
| 24.04 | `sudo apt install ./vlc-lrec-ubuntu-24.04-amd64.deb` |
| 26.04 | `sudo apt install ./vlc-lrec-ubuntu-26.04-amd64.deb` |

Reopen VLC. Run `sudo apt remove vlc-lrec` to uninstall. A package replaces a manually installed copy at the same path.

## Automatic Linux installation

Download **install-linux.sh** from the release. Review it and run as a normal user from Downloads.

    bash install-linux.sh

The standalone script chooses the matching Ubuntu amd64 package, checks SHA-256, then uses APT. It uses curl or the matching DEB alongside it. If no compatible package is available it compiles the embedded source. The repository copy always builds the adjacent source. Run `bash install-linux.sh --source` to force compilation or `--check` for system information. Remove any managed vlc-lrec package before a manual build.

On Debian and Ubuntu the script can install missing build dependencies via APT. On other distributions install native VLC 3 and its plugin headers, FFmpeg development libraries, zlib headers, pkg-config, make and g++ first. Rebuild after major library upgrades.

If playback fails, close VLC completely and run `vlc --reset-plugins-cache` once. For support include your VLC and OS versions and relevant lines from **Tools → Messages → Debug**. Redact personal paths and never post private recordings.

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
Windows playback and seeking have been tested on VLC 3.0.23.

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

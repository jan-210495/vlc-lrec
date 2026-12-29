## Install VLC LREC · تثبيت إضافة المحاضرات

Close VLC before installing. Use **VLC 3 desktop**. Open a trusted lecture with Ctrl+O → All Files, then use the timeline to seek.

أغلق البرنامج أولاً. اختر الملف المناسب لنظامك من الجدول. بعد التثبيت افتح المحاضرة بالسحب إلى نافذة VLC أو بالضغط على Ctrl+O واختيار عرض كل الملفات.

| System / النظام | Download / الملف |
|---|---|
| Windows x64 | `vlc-lrec-windows-x64-setup.exe` |
| Ubuntu 24.04 amd64 | `vlc-lrec-ubuntu-24.04-amd64.deb` |
| Ubuntu 26.04 amd64 | `vlc-lrec-ubuntu-26.04-amd64.deb` |
| Linux automatic / التثبيت التلقائي | `install-linux.sh` |
| macOS | Apple Silicon or Intel ZIP |

**Windows** — Run setup and confirm the VLC folder. Uninstall from Settings → Apps. Portable VLC users can use the Windows ZIP instead. The installer is unsigned.

**Ubuntu** — Use native APT VLC. Select only your OS version. From Downloads run `sudo apt install ./vlc-lrec-ubuntu-26.04-amd64.deb` or substitute 24.04. Remove with `sudo apt remove vlc-lrec`.

**Linux** — Alternatively, download the standalone script, review it and run `bash install-linux.sh`. It verifies the matching package or builds from embedded source. To force a local build run `bash install-linux.sh --source` after removing any packaged copy.

[English guide](https://github.com/jan-210495/vlc-lrec/blob/v0.1.0-beta.2/README.md) · [دليل التثبيت بالعربية](https://github.com/jan-210495/vlc-lrec/blob/v0.1.0-beta.2/README.ar.md)

Windows and Ubuntu underwent automated installation, playback, seeking and removal tests with synthetic input. macOS playback is unverified. ZIPs contain manual builds. SHA256SUMS.txt covers the packaged downloads. For dependency sources and relinking see vlc-lrec-sources.tar.gz.

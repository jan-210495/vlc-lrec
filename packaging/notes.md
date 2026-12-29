Open compatible SVU Linktivity `.lrec` recordings directly in **VLC 3**. Use the timeline to seek forward or backward through the recorded screen and mixed audio. No MP4 conversion required.

### File detection fix

If VLC lists the plugin but ignores a lecture, download the ZIP again, close VLC and replace the old plugin. This update recognizes variable-length Linktivity headers.

The four desktop downloads and `vlc-lrec-sources.tar.gz` use [commit 00c8126](https://github.com/jan-210495/vlc-lrec/tree/00c812633aaa7e348d7572108343d0f5ef7f4e54). GitHub’s automatic source ZIP and tarball still reflect the original beta tag. Use the named sources archive for the fix.

### Choose a download

Close VLC first. Extract the ZIP for your platform and follow the included README.

| Platform | ZIP | Installation |
|---|---|---|
| Windows 64-bit | windows-x64 | Copy the DLL into the portable VLC 3 win64 folder under `plugins/demux`. |
| Mac with M-series chip | macOS-Apple-Silicon | Use the ARM64 version of VLC. Follow the README for VLC_PLUGIN_PATH. |
| Intel Mac | macOS-Intel | Use Intel VLC and follow the README for VLC_PLUGIN_PATH. |
| Ubuntu 24.04 x64 | ubuntu-24.04-x64 | With distribution VLC and FFmpeg installed, run `VLC_PLUGIN_PATH="$PWD" vlc --no-plugins-cache` from the extracted directory. |

**Ubuntu 26.04 and other Linux distributions** should [build from source](https://github.com/jan-210495/vlc-lrec/blob/00c8126/README.md) to match their system libraries.

### Beta status

Linux and Windows passed playback and seeking tests. A Windows tester also confirmed the fix. macOS playback is unverified. The downloads are unsigned. Only open trusted files. Some recording variants may be incompatible. Audio is decoded at startup and uses about 115 MB per hour.

[Report a problem](https://github.com/jan-210495/vlc-lrec/issues) with your OS, VLC version and symptoms. Keep private recordings and student data out of public issues.

[Build results](https://github.com/jan-210495/vlc-lrec/actions/runs/52530192574) · SHA256SUMS.txt covers the packaged downloads. The sources archive includes dependency sources and relinking instructions.

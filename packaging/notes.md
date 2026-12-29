Open compatible SVU Linktivity `.lrec` recordings directly in **VLC 3**. Use the timeline to seek forward or backward through the recorded screen and mixed audio. No MP4 conversion required.

### Choose a download

Close VLC first. Extract the ZIP for your platform and follow the included README.

| Platform | ZIP | Installation |
|---|---|---|
| Windows 64-bit | windows-x64 | Copy the DLL into the portable VLC 3 win64 folder under `plugins/demux`. |
| Mac with M-series chip | macOS-Apple-Silicon | Use the ARM64 version of VLC. Follow the README for VLC_PLUGIN_PATH. |
| Intel Mac | macOS-Intel | Use Intel VLC and follow the README for VLC_PLUGIN_PATH. |
| Ubuntu 24.04 x64 | ubuntu-24.04-x64 | With distribution VLC and FFmpeg installed, run `VLC_PLUGIN_PATH="$PWD" vlc --no-plugins-cache` from the extracted directory. |

**Ubuntu 26.04 and other Linux distributions** should [build from source](https://github.com/jan-210495/vlc-lrec/blob/v0.1.0-beta.1/README.md) to match their system libraries.

### Beta status

Linux playback and seeking have been tested. Windows and macOS compiled successfully but still need playback testing. The downloads are unsigned. Only open trusted files. Some recording variants may be incompatible. Audio is decoded at startup and uses about 115 MB per hour.

[Report a problem](https://github.com/jan-210495/vlc-lrec/issues) with your OS, VLC version and symptoms. Keep private recordings and student data out of public issues.

[Build results](https://github.com/jan-210495/vlc-lrec/actions/runs/52519843374) · SHA256SUMS.txt covers the packaged downloads. The sources archive includes dependency sources and relinking instructions.

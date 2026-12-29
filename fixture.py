"""Generate a two-minute synthetic silent recording with color changes."""
import struct
import zlib
from pathlib import Path

with Path("fixture.lrec").open("wb") as out:
    def write(t, kind, flags, payload):
        body = bytes([kind, 0, flags]) + bytes(8) + payload
        out.write(struct.pack("<QH", t, 1040) + len(body).to_bytes(3, "little") + body)

    write(0, 8, 128, bytes(2) + b"503\x00120000\x00Linktivity" + bytes(5))
    write(0, 3, 140, struct.pack("<BII", 11, 320, 240))
    write(0, 3, 140, bytes([2]) + bytes(range(256)) * 4)
    for i in range(500):
        if i % 50 == 0:
            rect = struct.pack("<B5I", 0, 0, 0, 320, 240, 76800)
            write(i * 240, 3, 142, zlib.compress(rect + bytes([i // 5]) * 76800))
        write(i * 240, 2, 128, bytes(4) + struct.pack("<I", 0x01100410) + bytes(273))

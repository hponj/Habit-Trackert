"""Membuat tiga avatar ilustrasi PNG lokal menggunakan standard library Python."""

from pathlib import Path
import struct
import zlib


def make_avatar(background, shirt, skin, hair):
    """Menggambar potret sederhana dalam buffer RGB berukuran 160 x 160."""
    size = 160
    pixels = bytearray(bytes(background) * size * size)

    def ellipse(cx, cy, rx, ry, color):
        """Mengisi elips; batas koordinat dipotong sesuai ukuran kanvas."""
        for y in range(max(0, cy - ry), min(size, cy + ry + 1)):
            for x in range(max(0, cx - rx), min(size, cx + rx + 1)):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1:
                    start = (y * size + x) * 3
                    pixels[start:start + 3] = bytes(color)

    ellipse(80, 161, 65, 54, shirt)
    ellipse(80, 110, 16, 24, skin)
    ellipse(80, 64, 37, 43, hair)
    ellipse(47, 75, 7, 11, skin)
    ellipse(113, 75, 7, 11, skin)
    ellipse(80, 77, 30, 37, skin)
    ellipse(69, 45, 29, 15, hair)
    ellipse(102, 51, 12, 19, hair)
    ellipse(68, 76, 3, 4, hair)
    ellipse(91, 76, 3, 4, hair)
    ellipse(80, 95, 9, 4, (139, 65, 58))
    ellipse(80, 93, 9, 3, skin)

    def chunk(kind, data):
        """Menyusun chunk PNG dengan checksum CRC yang benar."""
        body = kind + data
        return struct.pack(">I", len(data)) + body + struct.pack(
            ">I", zlib.crc32(body) & 0xFFFFFFFF
        )

    rows = b"".join(
        b"\x00" + pixels[y * size * 3:(y + 1) * size * 3]
        for y in range(size)
    )
    header = struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0)
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", header)
        + chunk(b"IDAT", zlib.compress(rows))
        + chunk(b"IEND", b"")
    )


def main():
    """Menulis aset ke folder project, bukan direktori kerja pemanggil."""
    directory = Path(__file__).resolve().parents[1] / "assets/images/avatars"
    directory.mkdir(parents=True, exist_ok=True)
    palettes = {
        "purple": ((237, 233, 254), (124, 58, 237), (224, 167, 125), (44, 33, 42)),
        "green": ((220, 252, 231), (22, 101, 52), (141, 88, 62), (35, 29, 30)),
        "blue": ((219, 234, 254), (29, 78, 216), (247, 207, 166), (98, 62, 40)),
    }
    for name, colors in palettes.items():
        path = directory / f"avatar_{name}.png"
        path.write_bytes(make_avatar(*colors))
        print(path.relative_to(directory.parent.parent.parent))


if __name__ == "__main__":
    main()

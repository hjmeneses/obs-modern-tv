"""Genera los mapas de bits de lluvia-digital.shader y en/digital-rain.shader.

Dos juegos de caracteres, escritos entre las marcas // @glyphs-begin y // @glyphs-end:
  - glyphRows: 46 katakana de medio ancho y los numeros 0-9, de Noto Sans JP Medium (licencia OFL),
    en 8x12; cada caracter se encaja en la caja.
  - filmRows: los 55 glifos clasicos de la pelicula (1999, Reloaded, Revolutions), de la fuente
    Matrix-Code.ttf de Rezmason/matrix (https://github.com/Rezmason/matrix, MIT), en 12x12; todos
    con la misma escala, para que los signos chicos sigan siendo chicos.

Uso: python tools/rain_glyphs.py --film Matrix-Code.ttf [--noto NotoSansJP-Medium.otf] [--sheet hoja.png]
Matrix-Code.ttf esta en assets/ de Rezmason/matrix. Necesita numpy y Pillow.
"""
import argparse
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

SS = 16                         # sobremuestreo por bit
THRESHOLD = 0.35                # cobertura minima para encender un bit
KATAKANA = "ｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾄﾅﾆﾇﾈﾉﾊﾋﾌﾍﾎﾏﾐﾑﾒﾓﾔﾕﾖﾗﾘﾙﾚﾛﾜｦﾝ" + "0123456789"
# Orden de "glyph order.txt" de Rezmason/matrix (Reloaded/Revolutions), sin repetidos
FILM = "モエヤキオカ7ケサスz152ヨタワ4ネヌナ98ヒ0ホア3ウセ¦:\"꞊ミラリ╌ツテニハソ▪—<>|+*コシマムメ"
root = Path(__file__).resolve().parent.parent
targets = [root / "lluvia-digital.shader", root / "en" / "digital-rain.shader"]


def render(font, ch):
    im = Image.new("L", (700, 700), 0)
    ImageDraw.Draw(im).text((150, 50), ch, font=font, fill=255)
    return np.asarray(im, np.float32) / 255


def to_bits(a, gw, gh):
    """Encaja a (recortada) en gw x gh bits con medio bit de margen y devuelve las filas."""
    h, w = a.shape
    W, H = gw * SS, gh * SS
    s = min((H - SS) / h, (W - SS) / w)
    g = Image.fromarray((a * 255).astype(np.uint8)).resize(
        (max(1, round(w * s)), max(1, round(h * s))), Image.LANCZOS)
    box = Image.new("L", (W, H), 0)
    box.paste(g, ((W - g.width) // 2, (H - g.height) // 2))
    cov = np.asarray(box, np.float32).reshape(gh, SS, gw, SS).mean((1, 3)) / 255
    bits = cov > THRESHOLD
    return [sum(1 << c for c in range(gw) if bits[r, c]) for r in range(gh)]


def crop(a, box=None):
    if box is None:
        ys, xs = np.nonzero(a > 0.5)
        box = (ys.min(), ys.max() + 1, xs.min(), xs.max() + 1)
    return a[box[0]:box[1], box[2]:box[3]]


def katakana_set(path):
    font = ImageFont.truetype(path, 400)
    return [to_bits(crop(render(font, ch)), 8, 12) for ch in KATAKANA]


def film_set(path):
    font = ImageFont.truetype(path, 400)
    ims = [render(font, ch) for ch in FILM]
    ys, xs = np.nonzero(np.maximum.reduce(ims) > 0.5)        # caja comun a todos
    box = (ys.min(), ys.max() + 1, xs.min(), xs.max() + 1)
    return [to_bits(crop(a, box), 12, 12) for a in ims]


def rows_function(name, chars, all_rows):
    # El analizador de efectos de libobs no acepta arreglos con valores iniciales: un arbol de if
    # (6 comparaciones como maximo) devuelve las filas del caracter gi
    def f4(v):
        return "float4(" + ", ".join(f"{x}.0" for x in v) + ")"

    def tree(lo, hi, ind):
        pad = "    " * ind
        if hi - lo == 1:
            r = all_rows[lo]
            return [f"{pad}r0 = {f4(r[0:4])}; r1 = {f4(r[4:8])}; r2 = {f4(r[8:12])};  // {chars[lo]}"]
        mid = (lo + hi) // 2
        return ([f"{pad}if (gi < {mid}.0) {{"] + tree(lo, mid, ind + 1) + [f"{pad}}} else {{"]
                + tree(mid, hi, ind + 1) + [f"{pad}}}"])

    return [f"void {name}(float gi, out float4 r0, out float4 r1, out float4 r2)", "{"] \
        + tree(0, len(chars), 1) + ["}"]


def save_sheet(path, tiles):
    cols = 14
    sheet = np.zeros(((len(tiles) + cols - 1) // cols * 14, cols * 14), np.uint8)
    for i, (rows, gw) in enumerate(tiles):
        bits = np.array([[(v >> c) & 1 for c in range(gw)] for v in rows])
        y, x = (i // cols) * 14 + 1, (i % cols) * 14 + 1
        sheet[y:y + 12, x:x + gw] = bits * 255
    Image.fromarray(sheet).resize((sheet.shape[1] * 6, sheet.shape[0] * 6), Image.NEAREST).save(path)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--noto", default=r"C:\Windows\Fonts\NotoSansJP-Medium.otf")
    ap.add_argument("--film", required=True, help="Matrix-Code.ttf de Rezmason/matrix")
    ap.add_argument("--sheet")
    args = ap.parse_args()
    kata = katakana_set(args.noto)
    film = film_set(args.film)

    block = "\n".join(rows_function("glyphRows", KATAKANA, kata) + [""]
                      + rows_function("filmRows", FILM, film))
    for path in targets:
        text = path.read_text(encoding="utf-8")
        head, rest = text.split("// @glyphs-begin\n", 1)
        _, tail = rest.split("// @glyphs-end", 1)
        path.write_text(head + "// @glyphs-begin\n" + block + "\n// @glyphs-end" + tail,
                        encoding="utf-8", newline="\n")
        print("ok", path.relative_to(root))
    if args.sheet:
        save_sheet(args.sheet, [(r, 8) for r in kata] + [(r, 12) for r in film])


if __name__ == "__main__":
    main()

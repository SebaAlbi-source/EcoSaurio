#!/usr/bin/env python3
"""Recorta cuadros de las hojas de sprites oficiales para la app.

No redibuja ni cambia colores: solo recorta cada cuadro y lo coloca en un
lienzo común, anclado abajo al centro, para que la animación no salte. Los
originales de assets/ no se modifican.

Hay dos fuentes:

- Las hojas oficiales (4 columnas × 8 filas), con las coordenadas de
  frames.json. Cada fila es una animación.
- Las tiras de poses nuevas aprobadas (assets/sprites/<personaje>/ext/), una
  fila de 4 cuadros cada una, mucho más grandes que los cuadros de las hojas.
  Para ellas: se quita el fondo liso que toca los bordes (blanco o
  cuadriculado claro), se separan los 4 cuadros por las columnas vacías y se
  reducen a la altura de los cuadros de las hojas promediando píxeles (BOX),
  con la transparencia binarizada para que el borde siga nítido.

Uso (desde la raíz del repositorio):
    python3 tool/sprites/extract_frames.py          # genera los cuadros
    python3 tool/sprites/extract_frames.py --check  # verifica que coinciden

--check compara píxel a píxel (no bytes), así no depende de la compresión PNG.

Requiere Pillow.
"""
import json
import sys
from collections import deque
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SHEETS = {
    "eco": ROOT / "assets/sprites/eco/eco-sprite-sheet-reference.png",
    "saurio": ROOT / "assets/sprites/saurio/saurio-sprite-sheet-reference.png",
}
# Filas de las hojas oficiales. eco_coins y saurio_calculator se aprobaron el
# 2026-12-08; el resto, con el plan del Sprint 7 (2026-12-10).
ANIMATIONS = {
    "eco_idle": ("eco", 1),
    "eco_walk": ("eco", 2),
    "eco_happy": ("eco", 3),
    "eco_doubt": ("eco", 4),
    "eco_coins": ("eco", 5),
    "eco_sleep": ("eco", 6),
    "eco_apple": ("eco", 7),
    "eco_surprise": ("eco", 8),
    "saurio_idle": ("saurio", 1),
    "saurio_walk": ("saurio", 2),
    "saurio_idea": ("saurio", 3),
    "saurio_calculator": ("saurio", 4),
    "saurio_celebrate": ("saurio", 5),
    "saurio_sleep": ("saurio", 6),
    "saurio_read": ("saurio", 7),
    "saurio_sparkle": ("saurio", 8),
}
# Poses nuevas aprobadas por el propietario el 2026-12-10.
STRIPS = {
    "eco_notebook": ROOT / "assets/sprites/eco/ext/eco-libreta.png",
    "eco_point": ROOT / "assets/sprites/eco/ext/eco-senalando.png",
    "eco_wave": ROOT / "assets/sprites/eco/ext/eco-saludo.png",
    "saurio_magnifier": ROOT / "assets/sprites/saurio/ext/saurio-lupa.png",
    "saurio_chart": ROOT / "assets/sprites/saurio/ext/saurio-grafico.png",
    "saurio_calendar": ROOT / "assets/sprites/saurio/ext/saurio-calendario.png",
    "saurio_piggy_bank": ROOT / "assets/sprites/saurio/ext/saurio-alcancia.png",
}
STRIP_FRAMES = 4
# Altura de un personaje de pie en las hojas oficiales (filas 1, en px).
TARGET_HEIGHT = 160
OUT = ROOT / "app/assets/sprites"


def is_background(pixel) -> bool:
    """Fondo liso: transparente, o casi blanco o gris claro sin color."""
    r, g, b, a = pixel
    if a < 16:
        return True
    return min(r, g, b) >= 200 and max(r, g, b) - min(r, g, b) <= 24


def remove_background(image: Image.Image) -> Image.Image:
    """Vuelve transparente el fondo que se conecta con los bordes.

    El blanco encerrado por el contorno (ojos, libreta, calendario) no toca
    el borde de la imagen y se conserva.
    """
    image = image.convert("RGBA")
    width, height = image.size
    pixels = image.load()
    seen = bytearray(width * height)
    queue = deque()
    for x in range(width):
        queue.append((x, 0))
        queue.append((x, height - 1))
    for y in range(height):
        queue.append((0, y))
        queue.append((width - 1, y))
    while queue:
        x, y = queue.popleft()
        index = y * width + x
        if seen[index]:
            continue
        seen[index] = 1
        if not is_background(pixels[x, y]):
            continue
        pixels[x, y] = (0, 0, 0, 0)
        if x > 0:
            queue.append((x - 1, y))
        if x < width - 1:
            queue.append((x + 1, y))
        if y > 0:
            queue.append((x, y - 1))
        if y < height - 1:
            queue.append((x, y + 1))
    return image


def split_strip(image: Image.Image, count: int) -> list:
    """Separa una tira en [count] cuadros por las columnas vacías.

    Cada corte se busca cerca de la división pareja del ancho, en la columna
    con menos píxeles visibles, para no partir un brazo o un objeto.
    """
    width, height = image.size
    alpha = image.getchannel("A")
    column_ink = [0] * width
    data = alpha.load()
    for x in range(width):
        column_ink[x] = sum(1 for y in range(height) if data[x, y] > 0)
    cuts = [0]
    window = width // (count * 3)
    for i in range(1, count):
        guess = width * i // count
        candidates = range(max(guess - window, 1), min(guess + window, width - 1))
        cuts.append(min(candidates, key=lambda x: (column_ink[x], abs(x - guess))))
    cuts.append(width)
    frames = []
    for left, right in zip(cuts, cuts[1:]):
        cell = image.crop((left, 0, right, height))
        box = cell.getchannel("A").getbbox()
        frames.append(cell.crop(box))
    return frames


def shrink(frame: Image.Image, factor: float) -> Image.Image:
    """Reduce promediando píxeles y deja la transparencia en 0 o 255."""
    size = (max(1, round(frame.width * factor)), max(1, round(frame.height * factor)))
    small = frame.resize(size, Image.Resampling.BOX)
    alpha = small.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    small.putalpha(alpha)
    return small


def sheet_frames(character: str, row: int, frames: dict) -> list:
    sheet = Image.open(SHEETS[character]).convert("RGBA")
    selected = sorted(
        (f for f in frames[character] if f["row"] == row), key=lambda f: f["col"]
    )
    return [
        sheet.crop((f["x"], f["y"], f["x"] + f["w"], f["y"] + f["h"]))
        for f in selected
    ]


def strip_frames(path: Path) -> list:
    image = remove_background(Image.open(path))
    frames = split_strip(image, STRIP_FRAMES)
    # Un solo factor por tira: el cuadro más alto queda de TARGET_HEIGHT.
    factor = TARGET_HEIGHT / max(f.height for f in frames)
    return [shrink(f, factor) for f in frames]


def place(crops: list) -> list:
    """Lienzo común para todos los cuadros, anclados abajo al centro."""
    width = max(c.width for c in crops)
    height = max(c.height for c in crops)
    canvases = []
    for crop in crops:
        canvas = Image.new("RGBA", (width, height), (0, 0, 0, 0))
        canvas.alpha_composite(crop, ((width - crop.width) // 2, height - crop.height))
        canvases.append(canvas)
    return canvases


def main() -> None:
    check = "--check" in sys.argv[1:]
    mismatches = []
    frames = json.loads((Path(__file__).parent / "frames.json").read_text())
    OUT.mkdir(parents=True, exist_ok=True)
    sources = {
        **{a: sheet_frames(c, r, frames) for a, (c, r) in ANIMATIONS.items()},
        **{a: strip_frames(p) for a, p in STRIPS.items()},
    }
    expected = set()
    for anim, crops in sources.items():
        canvases = place(crops)
        for index, canvas in enumerate(canvases):
            target = OUT / f"{anim}_{index}.png"
            expected.add(target.name)
            if check:
                if (
                    not target.exists()
                    or Image.open(target).size != canvas.size
                    or Image.open(target).convert("RGBA").tobytes() != canvas.tobytes()
                ):
                    mismatches.append(target.name)
            else:
                canvas.save(target, optimize=True)
        size = canvases[0].size
        print(f"{anim}: {len(canvases)} cuadros de {size[0]}x{size[1]}")
    extra = sorted(p.name for p in OUT.glob("*.png") if p.name not in expected)
    if extra:
        print("Cuadros sin fuente: " + ", ".join(extra))
        sys.exit(1)
    if mismatches:
        print("Cuadros distintos de los originales: " + ", ".join(mismatches))
        sys.exit(1)


if __name__ == "__main__":
    main()

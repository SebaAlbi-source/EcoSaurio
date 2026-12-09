#!/usr/bin/env python3
"""Recorta cuadros de las hojas de sprites oficiales para la app.

No redibuja ni cambia colores: solo recorta cada cuadro con las coordenadas
de frames.json y lo coloca en un lienzo común, anclado abajo al centro, para
que la animación no salte. Los originales de assets/ no se modifican.

Uso (desde la raíz del repositorio):
    python3 tool/sprites/extract_frames.py          # genera los cuadros
    python3 tool/sprites/extract_frames.py --check  # verifica que coinciden

--check compara píxel a píxel (no bytes), así no depende de la versión de
Pillow ni de la compresión PNG.

Requiere Pillow.
"""
import json
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SHEETS = {
    "eco": ROOT / "assets/sprites/eco/eco-sprite-sheet-reference.png",
    "saurio": ROOT / "assets/sprites/saurio/saurio-sprite-sheet-reference.png",
}
# Animaciones aprobadas por el propietario el 2026-12-08.
ANIMATIONS = {
    "eco_coins": ("eco", 5),
    "saurio_calculator": ("saurio", 4),
}
OUT = ROOT / "app/assets/sprites"


def main() -> None:
    check = "--check" in sys.argv[1:]
    mismatches = []
    frames = json.loads((Path(__file__).parent / "frames.json").read_text())
    OUT.mkdir(parents=True, exist_ok=True)
    for anim, (character, row) in ANIMATIONS.items():
        sheet = Image.open(SHEETS[character]).convert("RGBA")
        selected = [f for f in frames[character] if f["row"] == row]
        width = max(f["w"] for f in selected)
        height = max(f["h"] for f in selected)
        for index, f in enumerate(sorted(selected, key=lambda f: f["col"])):
            crop = sheet.crop((f["x"], f["y"], f["x"] + f["w"], f["y"] + f["h"]))
            canvas = Image.new("RGBA", (width, height), (0, 0, 0, 0))
            canvas.alpha_composite(crop, ((width - f["w"]) // 2, height - f["h"]))
            target = OUT / f"{anim}_{index}.png"
            if check:
                if not target.exists() or (
                    Image.open(target).convert("RGBA").tobytes() != canvas.tobytes()
                    or Image.open(target).size != canvas.size
                ):
                    mismatches.append(target.name)
            else:
                canvas.save(target, optimize=True)
        print(f"{anim}: {len(selected)} cuadros de {width}x{height}")
    if mismatches:
        print("Cuadros distintos de los originales: " + ", ".join(mismatches))
        sys.exit(1)


if __name__ == "__main__":
    main()

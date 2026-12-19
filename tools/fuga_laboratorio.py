"""La fuga de mutágeno del laboratorio de Torre Velaria (19 dic, el dueño): su explosión y su humo, morados, hechos con PixelLab.

Lee lo bajado tal cual en assets/sources/fuga-laboratorio/ (textos-pixellab.txt) y monta las dos hojas del juego, con casillas de
96 × 96 (scripts/peligros/fuga_mutageno.gd):
  assets/sprites/estallido-mutageno.png   13 fotogramas (5 × 3): crece (4) y se deshace (9); sale de (48, 86)
  assets/sprites/humo-mutageno.png        8 fotogramas (4 × 2), en bucle

Uso: py tools/fuga_laboratorio.py
"""
from PIL import Image

CARPETA = "assets/sources/fuga-laboratorio/"
LADO = 96


def hoja(fotos, columnas, sale):
    filas = -(-len(fotos) // columnas)
    im = Image.new("RGBA", (columnas * LADO, filas * LADO), (0, 0, 0, 0))
    for k, (parte, i) in enumerate(fotos):
        f = Image.open(f"{CARPETA}{parte}/frame_{i:03d}.png").convert("RGBA")
        f.putalpha(f.getchannel("A").point(lambda a: 255 if a >= 128 else 0))
        im.paste(f, (k % columnas * LADO, k // columnas * LADO))
    im.save(f"assets/sprites/{sale}.png", optimize=True)


if __name__ == "__main__":
    hoja([("crece", i) for i in range(1, 5)] + [("deshace", i) for i in range(1, 10)], 5, "estallido-mutageno")
    hoja([("humo", i) for i in range(8)], 4, "humo-mutageno")

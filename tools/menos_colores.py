# Menos colores en los dibujos de GPT, para que la web descargue menos (20 dic, lo pidió el dueño; docs/WEB.md, «Lo que pesa la web»).
# Al reducirlos mezclando colores (tools/muebles_gpt.py) salen con decenas de miles de colores casi iguales, que no se distinguen pero
# casi no se comprimen: con 255 como mucho, cada dibujo pesa más o menos la mitad y se ve igual.
#   py tools/menos_colores.py               los que tienen de más, los reduce (los que ya están, ni los toca)
#   py tools/menos_colores.py --mirar       solo dice cuáles y cuánto cambiaría cada uno, sin escribir nada
#   py tools/menos_colores.py zombi-fuego   solo los que lleven eso en el nombre
# Los 255: 225 para lo que más sale y 30 para lo que peor queda con esos (los brillos, los ojos, un botón encendido...).
# No toca los suelos ni las paredes (van mezclados unos con otros, y podría notarse la junta), los dibujos con transparencias
# suaves (la explosión, el humo) ni el menú, que casi no ganan o perderían el degradado. Los originales de antes de pasarla la
# primera vez están en git, en el commit fb35af9f6; los de GPT, en assets/sources.
import glob
import os
import sys

import numpy as np
from PIL import Image

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MUCHOS = 3000      # con menos colores que estos, no se gana nada
COLORES = 225
RAROS = 30
FUERA = ("suelo-", "pared-", "techo-", "menu", "icono", "logo")


def cerca(colores, paleta):
    """De cada color, cuál de la paleta le va mejor y a qué distancia (al cuadrado) se queda."""
    cual = np.empty(len(colores), int)
    lejos = np.empty(len(colores))
    for i in range(0, len(colores), 4096):
        d = ((colores[i:i + 4096, None, :] - paleta[None]) ** 2).sum(2)
        cual[i:i + 4096] = d.argmin(1)
        lejos[i:i + 4096] = d.min(1)
    return cual, lejos


def paleta_de(colores, veces, cuantos):
    """Una paleta de «cuantos» colores para esos colores, cada uno contado las veces que sale."""
    pixeles = np.repeat(colores, np.minimum(veces, 400), 0).astype(np.uint8)
    q = Image.fromarray(pixeles[None]).quantize(cuantos, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    paleta = np.array(q.getpalette()[:cuantos * 3], float).reshape(-1, 3)
    for _ in range(6):   # (k-medias: cada color de la paleta, en medio de los suyos)
        cual, _lejos = cerca(colores, paleta)
        peso = np.bincount(cual, veces, len(paleta))
        for c in range(3):
            suma = np.bincount(cual, veces * colores[:, c], len(paleta))
            paleta[:, c] = np.where(peso > 0, suma / np.maximum(peso, 1), paleta[:, c])
    return paleta


def reducir(a):
    """El dibujo (RGBA) con 255 colores como mucho; None si no le hace falta."""
    a = a.copy()
    a[a[..., 3] == 0] = 0
    visto = a[..., 3] > 0
    if len(np.unique(a[..., 3])) > 8:
        return None
    colores, donde, veces = np.unique(a[visto][:, :3], axis=0, return_inverse=True, return_counts=True)
    if len(colores) < MUCHOS:
        return None
    colores = colores.astype(float)
    paleta = paleta_de(colores, veces, COLORES)
    _cual, lejos = cerca(colores, paleta)
    peores = np.argsort(-lejos * np.sqrt(veces))[:max(RAROS, len(colores) // 25)]
    paleta = np.vstack([paleta, paleta_de(colores[peores], veces[peores], RAROS)]).round()
    cual, lejos = cerca(colores, paleta)
    b = a.copy()
    b[visto, :3] = paleta[cual][donde.ravel()].astype(np.uint8)
    return b, len(colores), float(np.sqrt(np.average(lejos, weights=veces))), float(np.sqrt(lejos.max()))


if __name__ == "__main__":
    mirar = "--mirar" in sys.argv
    solo = [x for x in sys.argv[1:] if not x.startswith("--")]
    n = 0
    for ruta in sorted(glob.glob("assets/sprites/*.png") + glob.glob("assets/ui/*.png")):
        nombre = os.path.basename(ruta)
        if nombre.startswith(FUERA) or nombre.endswith("_n.png") or (solo and not any(x in nombre for x in solo)):
            continue
        im = Image.open(ruta)
        if im.mode == "P":
            continue
        r = reducir(np.array(im.convert("RGBA")))
        if r is None:
            continue
        n += 1
        print("%-44s %6d colores · cambia de media %.1f y como mucho %.0f (de 441)" % (nombre, r[1], r[2], r[3]), flush=True)
        if not mirar:
            Image.fromarray(r[0]).save(ruta, optimize=True)
    print("%d dibujos %s" % (n, "se reducirían" if mirar else "reducidos"))

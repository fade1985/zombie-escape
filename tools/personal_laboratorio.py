"""El personal del laboratorio de Torre Velaria (19 dic, el dueño): prepara el dibujo de GPT antes de las referencias de 160.

Lee assets/sources/personal-laboratorio-gpt/personaje-original.webp (el de GPT, tal cual) y escribe personaje.webp:
  - el fondo, negro puro: la imagen venía comprimida, con motas casi negras alrededor de la figura que se quedaban pegadas
  - la luna de la espalda y la pegatina del pecho, al morado del emblema de Velaria (#8a72c0) con sus luces: GPT las dio
    apagadas, tirando a granate, y reducidas al alto de Johnny casi no se veían (como el logo de las tropas de élite)

Uso: py tools/personal_laboratorio.py
     (luego py tools/superviviente_referencia.py assets/sources/personal-laboratorio-gpt/ 160)
"""
from collections import deque
from PIL import Image

CARPETA = "assets/sources/personal-laboratorio-gpt/"
FONDO = 15                  # hasta aquí es fondo (solo lo que se toca desde el borde de la imagen)
AVIVAR = (122, 82, 205)     # el morado que se pinta: algo más vivo, que al reducir se mezcla con el blanco del traje


def main():
    im = Image.open(CARPETA + "personaje-original.webp").convert("RGB")
    W, H = im.size
    px = im.load()
    cola = deque([(x, y) for x in range(W) for y in (0, H - 1)] + [(x, y) for y in range(H) for x in (0, W - 1)])
    visto = set()
    while cola:
        x, y = cola.popleft()
        if not (0 <= x < W and 0 <= y < H) or (x, y) in visto or max(px[x, y]) > FONDO:
            continue
        visto.add((x, y))
        cola.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
    for q in visto:
        px[q] = (0, 0, 0)
    morados = [(x, y) for y in range(H) for x in range(W)
               if px[x, y][0] > px[x, y][1] + 14 and px[x, y][2] > px[x, y][1] + 18]
    media = sum(sum(px[q]) for q in morados) / max(1, len(morados)) / sum(AVIVAR)
    for q in morados:
        k = sum(px[q]) / sum(AVIVAR) / media
        px[q] = tuple(min(255, round(v * k)) for v in AVIVAR)
    im.save(CARPETA + "personaje.webp", lossless=True)
    print(f"personaje.webp: {W}x{H}, {len(morados)} píxeles morados")


main()

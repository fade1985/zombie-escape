"""El durmiente de fuego de Torre Velaria (19 dic, el dueño): el personal del laboratorio, ya mutado, con el traje ardiendo por dentro.

Lee assets/sources/durmiente-fuego-gpt/personaje-original.webp (el dibujo de GPT, tal cual) y escribe personaje.webp como el de su
personal (tools/personal_laboratorio.py): el fondo, negro puro; la luna de la espalda, al mismo morado; y la figura, un 30 % más
ancha (GPT lo dio más estrecho), para que al mutar el cuerpo siga siendo el mismo, con el logo redondo y no estirado.

Uso: py tools/durmiente_fuego.py
     py tools/superviviente_referencia.py assets/sources/durmiente-fuego-gpt/ 160
     py tools/durmiente_fuego.py borde   (a las referencias de 160: el contorno de 1 píxel, sin las chispas sueltas)
     py tools/durmiente_fuego.py animaciones   (lo bajado de PixelLab, pixellab/, limpio en animaciones/)
"""
import os
import shutil
import sys
from collections import deque
from PIL import Image, ImageDraw

CARPETA = "assets/sources/durmiente-fuego-gpt/"
FONDO = 22                  # (algo más que en el personal: las llamas tienen un halo rojizo casi negro)
AVIVAR = (122, 82, 205)
ANCHO = 1.3
LOGOS = ((541, 106, 15, 20), (719, 106, 20, 20))   # el logo de la espalda en las dos vistas de atrás: centro y radios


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
               if px[x, y][0] > px[x, y][1] + 10 and px[x, y][2] > px[x, y][1] + 18 and px[x, y][2] > px[x, y][0]]
    media = sum(sum(px[q]) for q in morados) / max(1, len(morados)) / sum(AVIVAR)
    for q in morados:
        k = min(1.1, sum(px[q]) / sum(AVIVAR) / media)
        px[q] = tuple(min(255, round(v * k)) for v in AVIVAR)
    ancha = im.resize((round(W * ANCHO), H), Image.LANCZOS)
    for cx, cy, rx, ry in LOGOS:   # (como en personal_laboratorio.py)
        logo = im.crop((cx - rx, cy - ry, cx + rx + 1, cy + ry + 1))
        lado = (round(logo.width * ANCHO), round(logo.height * ANCHO))
        disco = Image.new("L", (lado[0] * 4, lado[1] * 4), 0)
        ImageDraw.Draw(disco).ellipse((0, 0, lado[0] * 4 - 1, lado[1] * 4 - 1), fill=255)
        ancha.paste(logo.resize(lado, Image.LANCZOS), (round((cx + 0.5) * ANCHO - lado[0] / 2), round(cy + 0.5 - lado[1] / 2)),
            disco.resize(lado, Image.LANCZOS))
    im = ancha
    im.save(CARPETA + "personaje.webp", lossless=True)
    print(f"personaje.webp: {im.width}x{H}, {len(morados)} píxeles morados")



VECINOS = ((1, 0), (-1, 0), (0, 1), (0, -1))


def contorno(im):
    """Fuera el halo rojizo casi negro de las llamas (no lo negro a secas: son las botas y la máscara) y las chispas sueltas, y
    un contorno nuevo, entero y de 1 píxel"""
    W, H = im.size
    px = im.load()

    def hay(x, y):
        return 0 <= x < W and 0 <= y < H and px[x, y][3] > 0

    for _ in range(2):
        for q in [(x, y) for y in range(H) for x in range(W) if hay(x, y) and (
                px[x, y][0] < 70 and px[x, y][0] > px[x, y][1] + 8 and px[x, y][1] < 30 and sum(hay(x + i, y + j) for i, j in VECINOS) < 4
                or sum(hay(x + i, y + j) for i, j in VECINOS) < 2)]:
            px[q] = (0, 0, 0, 0)
    for q in [(x, y) for y in range(H) for x in range(W) if not hay(x, y) and any(hay(x + i, y + j) for i, j in VECINOS)]:
        px[q] = (14, 14, 18, 255)
    return im


def borde():
    for vista in ("south", "south-east", "east", "north-east", "north"):
        ruta = CARPETA + f"referencia-160-{vista}.png"
        im = contorno(Image.open(ruta).convert("RGBA"))
        lienzo = Image.new("RGBA", im.size, (0, 0, 0, 0))
        lienzo.paste(im, (0, im.height - 2 - im.getbbox()[3]))
        lienzo.save(ruta)
        print(vista, lienzo.getbbox())


def limpio(im):
    """Un fotograma de PixelLab: fuera lo suelto (chispas que, reducidas, son motas negras) y las puntas grises de las llamas"""
    im = im.convert("RGBA")
    W, H = im.size
    px = im.load()

    def hay(x, y):
        return 0 <= x < W and 0 <= y < H and px[x, y][3] > 0

    # lo gris u oscuro que queda al aire por encima de los hombros (el traje y la máscara no: les rodea el fuego)
    caja = im.getbbox()
    if caja[3] - caja[1] > caja[2] - caja[0]:   # (tumbado, no)
        for _ in range(8):
            fuera = [(x, y) for y in range(caja[1], caja[1] + 62) for x in range(caja[0], caja[2]) if hay(x, y)
                     and max(px[x, y][:3]) < 150 and max(px[x, y][:3]) - min(px[x, y][:3]) < 48
                     and (y < caja[1] + 26 or not W // 2 - 20 < x < W // 2 + 20)
                     and sum(hay(x + i, y + j) for i, j in VECINOS) < 4]
            for q in fuera:
                px[q] = (0, 0, 0, 0)
    # solo el trozo más grande
    visto, mayor = set(), []
    for y in range(H):
        for x in range(W):
            if (x, y) in visto or not hay(x, y):
                continue
            trozo, cola = [], deque([(x, y)])
            visto.add((x, y))
            while cola:
                a, b = cola.popleft()
                trozo.append((a, b))
                for i in (-1, 0, 1):
                    for j in (-1, 0, 1):
                        q = (a + i, b + j)
                        if q not in visto and hay(*q):
                            visto.add(q)
                            cola.append(q)
            mayor = max(mayor, trozo, key=len)
    queda = set(mayor)
    for y in range(H):
        for x in range(W):
            if (x, y) not in queda:
                px[x, y] = (0, 0, 0, 0)
    return im


def animaciones():
    de, a = CARPETA + "pixellab", CARPETA + "animaciones"
    shutil.rmtree(a, ignore_errors=True)
    os.makedirs(a + "/rotaciones")
    for vista in ("south", "south-east", "east", "north-east", "north"):
        shutil.copy(CARPETA + f"referencia-160-{vista}.png", f"{a}/rotaciones/{vista}.png")
    for anim in sorted(os.listdir(de)):
        for d in sorted(os.listdir(f"{de}/{anim}")):
            os.makedirs(f"{a}/{anim}/{d}")
            for n in sorted(os.listdir(f"{de}/{anim}/{d}")):
                limpio(Image.open(f"{de}/{anim}/{d}/{n}")).save(f"{a}/{anim}/{d}/{n}")
            print(anim, d)


if __name__ == "__main__":
    {"borde": borde, "animaciones": animaciones}.get(sys.argv[1] if len(sys.argv) > 1 else "", main)()

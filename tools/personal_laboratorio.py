"""El personal del laboratorio de Torre Velaria (19 dic, el dueño): prepara el dibujo de GPT antes de las referencias de 160.

Lee assets/sources/personal-laboratorio-gpt/personaje-original.webp (el de GPT, tal cual) y escribe personaje.webp:
  - el fondo, negro puro: la imagen venía comprimida, con motas casi negras alrededor de la figura que se quedaban pegadas
  - la luna de la espalda y la pegatina del pecho, al morado del emblema de Velaria (#8a72c0) con sus luces: GPT las dio
    apagadas, tirando a granate, y reducidas al alto de Johnny casi no se veían (como el logo de las tropas de élite)
  - la figura, un 15 % más ancha (el dueño: al lado de Johnny, tan estrechos, parecían pequeños; eligió el tamaño A, 24 de
    ancho y 47 de alto en el juego), con el logo de la espalda redondo y no estirado

Uso: py tools/personal_laboratorio.py
     py tools/superviviente_referencia.py assets/sources/personal-laboratorio-gpt/ 160
     py tools/personal_laboratorio.py borde   (a las referencias de 160: el contorno, entero y de 1 píxel; salía a trozos)
     py tools/personal_laboratorio.py animaciones   (lo bajado de PixelLab, pixellab/, arreglado en animaciones/)
Después, a su tamaño del juego (tamano.json: 47 de alto), como el científico:
     py tools/superviviente_160_montar.py assets/sources/personal-laboratorio-gpt/
     py tools/superviviente.py personal-laboratorio
     py tools/hacer_frames.py assets/sprites/personal-laboratorio
"""
import os, shutil, sys
from collections import deque
from PIL import Image, ImageDraw

CARPETA = "assets/sources/personal-laboratorio-gpt/"
FONDO = 15                  # hasta aquí es fondo (solo lo que se toca desde el borde de la imagen)
AVIVAR = (122, 82, 205)     # el morado que se pinta: algo más vivo, que al reducir se mezcla con el blanco del traje
ANCHO = 1.15                # lo que se ensancha la figura
LOGOS = ((543, 112, 13, 19), (721, 114, 20, 20))   # el logo de la espalda en las dos vistas de atrás: centro y radios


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
        k = min(1.1, sum(px[q]) / sum(AVIVAR) / media)
        px[q] = tuple(min(255, round(v * k)) for v in AVIVAR)
    ancha = im.resize((round(W * ANCHO), H), Image.LANCZOS)
    # el logo, agrandado igual de ancho que de alto y encima del estirado, que queda tapado
    for cx, cy, rx, ry in LOGOS:
        logo = im.crop((cx - rx, cy - ry, cx + rx + 1, cy + ry + 1))
        lado = (round(logo.width * ANCHO), round(logo.height * ANCHO))
        disco = Image.new("L", (lado[0] * 4, lado[1] * 4), 0)
        ImageDraw.Draw(disco).ellipse((0, 0, lado[0] * 4 - 1, lado[1] * 4 - 1), fill=255)
        ancha.paste(logo.resize(lado, Image.LANCZOS), (round((cx + 0.5) * ANCHO - lado[0] / 2), round(cy + 0.5 - lado[1] / 2)),
            disco.resize(lado, Image.LANCZOS))
    im = ancha
    # (al ensanchar, el borde mezcla con el negro: lo casi negro del fondo, otra vez negro puro lo hace superviviente_referencia)
    im.save(CARPETA + "personaje.webp", lossless=True)
    print(f"personaje.webp: {im.width}x{H}, {len(morados)} píxeles morados")


def borde():
    """El contorno de las referencias de 160: fuera los píxeles casi negros sueltos del borde, y uno nuevo, entero"""
    VECINOS = ((1, 0), (-1, 0), (0, 1), (0, -1))
    for vista in ("south", "south-east", "east", "north-east", "north"):
        ruta = CARPETA + f"referencia-160-{vista}.png"
        im = Image.open(ruta).convert("RGBA")
        W, H = im.size
        px = im.load()

        def hay(x, y):
            return 0 <= x < W and 0 <= y < H and px[x, y][3] > 0

        for _ in range(2):
            fuera = [(x, y) for y in range(H) for x in range(W) if hay(x, y) and max(px[x, y][:3]) < 48
                     and sum(hay(x + i, y + j) for i, j in VECINOS) < 4]
            for q in fuera:
                px[q] = (0, 0, 0, 0)
        # lo que se ha quedado suelto o colgando de un solo píxel
        for _ in range(2):
            for q in [(x, y) for y in range(H) for x in range(W) if hay(x, y) and sum(hay(x + i, y + j) for i, j in VECINOS) < 2]:
                px[q] = (0, 0, 0, 0)
        nuevo = [(x, y) for y in range(H - 1) for x in range(W) if not hay(x, y) and any(hay(x + i, y + j) for i, j in VECINOS)]
        for q in nuevo:
            px[q] = (14, 14, 18, 255)
        # los pies, otra vez en la penúltima fila (superviviente_referencia.py: PIES)
        baja = 158 - im.getbbox()[3]
        lienzo = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        lienzo.paste(im, (0, baja))
        lienzo.save(ruta)
        print(vista, lienzo.getbbox())


def animaciones():
    """Lo bajado de PixelLab, arreglado:
      - hablar (de lado): en los tres últimos giraba la cabeza hacia nosotros; se vuelve por los mismos fotogramas
      - quemarse (de frente): la pegatina desaparecía y luego era una mancha amarilla; se pinta la del dibujo quieto,
        a la altura del cuerpo (que se va encogiendo) y por detrás de los guantes"""
    de, a = CARPETA + "pixellab", CARPETA + "animaciones"
    shutil.rmtree(a, ignore_errors=True)
    os.makedirs(a + "/rotaciones")
    for vista in ("south", "south-east", "east", "north-east", "north"):
        shutil.copy(CARPETA + f"referencia-160-{vista}.png", f"{a}/rotaciones/{vista}.png")
    with open(a + "/superviviente.json", "w", encoding="utf-8", newline="\n") as f:
        f.write('{"ojos": [9, 8]}\n')   # (sin parpadeo: tomaba por ojos la capucha blanca)
    for anim, d, orden in (("hablar", "east", (0, 1, 2, 3, 4, 5, 4, 3, 2)), ("quemarse", "east", range(9)), ("quemarse", "south", range(9))):
        os.makedirs(f"{a}/{anim}/{d}")
        fs = [Image.open(f"{de}/{anim}/{d}/frame_{n:03d}.png").convert("RGBA") for n in orden]
        if d == "south":
            pegatina(fs)
        for n, f in enumerate(fs):
            f.save(f"{a}/{anim}/{d}/frame_{n:03d}.png")
        print(anim, d, len(fs), "fotogramas")


def pegatina(fs):
    quieto = fs[0].copy()
    q = quieto.load()
    W, H = quieto.size
    morado = [(x, y) for y in range(H) for x in range(W) if q[x, y][3] and q[x, y][2] > q[x, y][1] + 60 and q[x, y][0] > q[x, y][1] + 20]
    x0, x1 = min(x for x, _ in morado) - 1, max(x for x, _ in morado) + 1
    y0, y1 = min(y for _, y in morado) - 1, max(y for _, y in morado) + 1
    cx, cy, r = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2 + 0.3
    for f in fs[1:]:
        px = f.load()
        for y in range(H):   # (el amarillo, al blanco del traje)
            for x in range(W):
                c = px[x, y]
                if c[3] and c[0] > 150 and c[1] > 140 and c[2] < c[1] - 60:
                    px[x, y] = (222, 222, 226, 255)
        baja = f.getbbox()[1] - quieto.getbbox()[1]
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                if (x - cx) ** 2 + (y - cy) ** 2 > r * r:
                    continue
                c = px[x, y + baja]
                if c[3] and min(c[:3]) > 90 and max(c[:3]) - min(c[:3]) < 40:   # (solo encima del traje)
                    px[x, y + baja] = q[x, y]


if "borde" in sys.argv[1:]:
    borde()
elif "animaciones" in sys.argv[1:]:
    animaciones()
else:
    main()

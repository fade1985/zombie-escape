"""El durmiente de fuego de Torre Velaria (19 dic, el dueño): el personal del laboratorio, ya mutado, con el traje ardiendo por dentro.

Lee assets/sources/durmiente-fuego-gpt/personaje-original.webp (el dibujo de GPT, tal cual) y escribe personaje.webp como el de su
personal (tools/personal_laboratorio.py): el fondo, negro puro; la luna de la espalda, al mismo morado; y la figura, un 30 % más
ancha (GPT lo dio más estrecho), para que al mutar el cuerpo siga siendo el mismo, con el logo redondo y no estirado.

Uso: py tools/durmiente_fuego.py
     py tools/superviviente_referencia.py assets/sources/durmiente-fuego-gpt/ 160
     py tools/durmiente_fuego.py borde   (a las referencias de 160: el contorno de 1 píxel, sin las chispas sueltas)
     py tools/durmiente_fuego.py animaciones   (lo bajado de PixelLab, pixellab/, limpio en animaciones/)
     py tools/hoja_112.py durmiente-fuego-gpt      (la hoja del juego, assets/sprites/zombi-fuego; su ficha, hoja.json)
     py tools/durmiente_fuego.py llamarada     (su llamarada, también de PixelLab: assets/sprites/llamarada-mascara.png)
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



VISTAS = ("south", "south-east", "east", "north-east", "north")
PELAR = 2      # las vueltas de contorno negro que se quitan (como superviviente_160_montar.py)
OSCURO = 60    # lo que se toma por contorno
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
    for vista in VISTAS:
        ruta = CARPETA + f"referencia-160-{vista}.png"
        im = contorno(Image.open(ruta).convert("RGBA"))
        lienzo = Image.new("RGBA", im.size, (0, 0, 0, 0))
        lienzo.paste(im, (0, im.height - 2 - im.getbbox()[3]))
        lienzo.save(ruta)
        print(vista, lienzo.getbbox())


def limpio(im, grises=None):
    """Un fotograma de PixelLab: fuera lo suelto (chispas que, reducidas, son motas negras), el contorno negro que pinta
    (reducir.py pone el suyo: los dos juntos salían muy gruesos) y, al andar, las puntas grises de las llamas ("grises": de
    qué lado de la cabeza las busca; la máscara y su filtro también son grises y no se tocan)"""
    im = im.convert("RGBA")
    W, H = im.size
    px = im.load()

    def hay(x, y):
        return 0 <= x < W and 0 <= y < H and px[x, y][3] > 0

    caja = im.getbbox()
    for _ in range(8 if grises else 0):
        fuera = [(x, y) for y in range(caja[1], caja[1] + 62) for x in range(caja[0], caja[2]) if hay(x, y)
                 and max(px[x, y][:3]) < 150 and max(px[x, y][:3]) - min(px[x, y][:3]) < 48
                 and (y < caja[1] + 22 or x < W // 2 - 20 or grises == "los dos" and x > W // 2 + 20)
                 and sum(hay(x + i, y + j) for i, j in VECINOS) < 4]
        for q in fuera:
            px[q] = (0, 0, 0, 0)
    for _ in range(PELAR):
        fuera = [(x, y) for y in range(H) for x in range(W) if hay(x, y) and max(px[x, y][:3]) < OSCURO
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
    # (sin el contorno, los pies quedaban PELAR píxeles más arriba)
    baja = Image.new("RGBA", im.size, (0, 0, 0, 0))
    baja.paste(im, (0, PELAR))
    return baja


def sin_inventos(im, anim, d, n):
    """Lo que PixelLab pintó de más: el aro blanco de aire y el cinturón negro al soplar de lado, y la sangre al caer en diagonal"""
    im = im.convert("RGBA")
    W, H = im.size
    px = im.load()
    if anim == "lanzar" and d == "east" and n >= 1:
        for y in range(70, 115):
            for x in range(157, W):
                if px[x, y][3] and min(px[x, y][:3]) > 170:
                    px[x, y] = (0, 0, 0, 0)

        def claro(x, y):
            return px[x, y][3] and min(px[x, y][:3]) > 120
        # el cinturón: rayas oscuras de 1 a 4 de alto con traje blanco por encima y por debajo
        for x in range(W):
            y = 104
            while y < 140:
                if px[x, y][3] and not claro(x, y) and claro(x, y - 1):
                    for largo in range(1, 6):
                        if claro(x, y + largo):
                            for q in range(y, y + largo):
                                px[x, q] = px[x, y - 1]
                            break
                y += 1
    if anim == "caer" and d == "south-east" and n >= 9:
        for y in range(H // 2, H):
            for x in range(W):
                r, g, b, a = px[x, y]
                if a and r > 110 and g < 62 and b < 50 and y > im.getbbox()[3] - 14:
                    px[x, y] = (0, 0, 0, 0)
    return im


# Los fotogramas que se usan de los de PixelLab, en orden (el 0, siempre el de pie). Al lanzar fuego, los dos últimos son los que
# se repiten mientras sopla (zombi_fuego.gd). De espaldas abría los brazos en cruz de golpe: se queda en los de antes
ORDEN = {("lanzar", "north-east"): (0, 1, 2, 3, 4, 4, 5, 5, 4), ("lanzar", "north"): (0, 2, 2, 3, 4, 5, 5, 8, 5)}
# Quieto solo se hizo de frente: en las demás, los primeros de coger aire, ida y vuelta (respira y arde). En el 1 de espaldas las
# llamas parecían unos cuernos
# (y de espaldas solo dos: con el tercero movía los pies)
QUIETO = {"south-east": (0, 0, 1, 2, 1, 0, 1, 2, 1), "east": (0, 0, 1, 2, 1, 0, 1, 2, 1),
          "north-east": (0, 0, 0, 1, 1, 0, 0, 1, 1), "north": (0, 0, 0, 2, 2, 0, 0, 2, 2)}


def animaciones():
    de, a = CARPETA + "pixellab", CARPETA + "animaciones"
    shutil.rmtree(a, ignore_errors=True)
    os.makedirs(a + "/rotaciones")
    for vista in VISTAS:
        limpio(Image.open(CARPETA + f"referencia-160-{vista}.png")).save(f"{a}/rotaciones/{vista}.png")
    for anim in ("quieto", "andar", "lanzar", "caer"):
        for d in VISTAS:
            origen = anim if os.path.isdir(f"{de}/{anim}/{d}") else "lanzar"
            n = len(os.listdir(f"{de}/{origen}/{d}"))
            orden = ORDEN.get((anim, d), range(n)) if origen == anim else QUIETO[d]
            os.makedirs(f"{a}/{anim}/{d}")
            hechos = {}
            for i, k in enumerate(orden):
                if k not in hechos:
                    f = sin_inventos(Image.open(f"{de}/{origen}/{d}/frame_{k:03d}.png"), origen, d, k)
                    hechos[k] = limpio(f, None if anim != "andar" else "los dos" if d in ("south", "north") else "atrás")
                hechos[k].save(f"{a}/{anim}/{d}/frame_{i:03d}.png")
            print(anim, d, len(orden))


# La llamarada de la máscara (llamarada/, PixelLab: el dibujo A y sus animaciones, bajadas tal cual): una hoja de 4 × 4 fotogramas
# de 100 × 50, hacia la derecha y con la punta en (0, 25). Tres de nacer, ocho de arder (empalman) y cinco de apagarse. La gira y la
# corta escenas/armas/llamarada_mascara.gdshader
def llamarada():
    fotos = [("nacer", i) for i in (1, 2, 3)] + [("arder-2", i) for i in range(8)] + [("apagar", i) for i in (3, 4, 5, 6, 7)]
    hoja = Image.new("RGBA", (400, 200), (0, 0, 0, 0))
    for k, (parte, i) in enumerate(fotos):
        im = Image.open(f"{CARPETA}llamarada/{parte}/frame_{i:03d}.png").convert("RGBA").crop((16, 7, 116, 57))
        im.putalpha(im.getchannel("A").point(lambda a: 255 if a >= 128 else 0))
        hoja.paste(im, (k % 4 * 100, k // 4 * 50))
    hoja.save("assets/sprites/llamarada-mascara.png", optimize=True)


if __name__ == "__main__":
    {"borde": borde, "animaciones": animaciones, "llamarada": llamarada}.get(sys.argv[1] if len(sys.argv) > 1 else "", main)()

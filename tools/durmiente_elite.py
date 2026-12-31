"""La élite electrocutada de la Sala de servidores (31 dic, idea del dueño): en lo que muta la tropa de élite con el mutágeno y los
rayos de los servidores. Sin uniforme de cintura para arriba, con el casco y los pantalones, y descargas por la piel.

Receta (como tools/durmiente_sujeto.py), sobre assets/sources/durmiente-elite-gpt/:
     py tools/superviviente_referencia.py assets/sources/durmiente-elite-gpt/ 160   (de personaje.webp, de GPT)
     py tools/durmiente_elite.py retocar       (las referencias: sin agujeros en la ropa negra, sin el negro de entre el brazo y
                                               el cuerpo, la ropa algo más clara y el contorno de 1 píxel)
     py tools/durmiente_elite.py animaciones   (lo bajado de PixelLab, pixellab/, limpio en animaciones/)
     py tools/hoja_112.py durmiente-elite-gpt  (la hoja del juego, assets/sprites/zombi-elite; su ficha, hoja.json)
     py tools/durmiente_elite.py brillo        (después: las grietas de luz, que al reducirlas se apagaban, otra vez encendidas)
"""
import os
import shutil
import sys
from PIL import Image
from png import guardar_png

CARPETA = "assets/sources/durmiente-elite-gpt/"
VISTAS = ["south", "south-east", "east", "north-east", "north"]
# Fotogramas que se cambian por otro: (animación, dirección, fotograma) -> el que se pone en su lugar
REPETIR = {
    # La descarga de frente abría los brazos un fotograma antes que las demás
    ("zarpazo", "south", 5): 4, ("zarpazo", "south", 6): 5,
    # El golpe de espaldas se agachaba tanto que parecía una reverencia (como al científico): se queda echado hacia atrás
    ("golpe", "north", 2): 1, ("golpe", "north", 3): 1, ("golpe", "north", 4): 1, ("golpe", "north", 5): 6,
}
# El brazo de atrás, que de perfil salió con manga negra: en qué fotogramas y en qué trozo (x0, y0, x1, y1) se pinta de su piel
MANGAS = {("andar", "east", 4): (122, 80, 150, 108), ("andar", "east", 5): (122, 80, 150, 112),
          ("andar", "east", 6): (122, 80, 150, 112), ("andar", "east", 7): (120, 80, 150, 112),
          ("golpe", "east", 1): (126, 86, 155, 106), ("golpe", "east", 2): (122, 88, 146, 113)}


def trozos(im, vale):
    """Las manchas de píxeles que se tocan (de lado) y cumplen vale(píxel)"""
    px, (W, H) = im.load(), im.size
    quedan = {(x, y) for y in range(H) for x in range(W) if vale(px[x, y])}
    while quedan:
        cola, una = [quedan.pop()], []
        while cola:
            x, y = cola.pop()
            una.append((x, y))
            for v in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if v in quedan:
                    quedan.remove(v)
                    cola.append(v)
        yield una


def retocar(im):
    px = im.load()
    for una in trozos(im, lambda p: p[3] == 0):
        if len(una) <= 14:   # un agujerito en la ropa negra
            for x, y in una:
                px[x, y] = (17, 18, 22, 255)
    for una in trozos(im, lambda p: p[3] and max(p[:3]) < 9):
        if len(una) > 45 and 50 < sum(y for _, y in una) / len(una) < 100:   # el fondo encerrado entre el brazo y el cuerpo
            for x, y in una:
                px[x, y] = (0, 0, 0, 0)
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a and 14 < max(r, g, b) < 130 and max(r, g, b) - min(r, g, b) < 14:   # la ropa y el casco
                px[x, y] = tuple(min(255, round(c * 1.3 + 6 + (3 if i == 2 else 0))) for i, c in enumerate((r, g, b))) + (255,)
    copia = im.copy().load()   # el contorno de 1 píxel, por fuera
    for y in range(im.height):
        for x in range(im.width):
            if copia[x, y][3] == 0 and any(0 <= x + i < im.width and 0 <= y + j < im.height and copia[x + i, y + j][3]
                                          and max(copia[x + i, y + j][:3]) > 14 for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                px[x, y] = (5, 5, 8, 255)
    return im


def negro(p):
    return p[3] and max(p[:3]) < 24


def limpiar(im, manga, resplandor):
    """Un fotograma de PixelLab: sin el resplandor verdoso de las manos, sin las rayas negras del suelo y con el brazo verde"""
    px, (W, H) = im.load(), im.size
    if resplandor:   # un verde azulado apagado y plano alrededor de las manos
        for una in trozos(im, lambda p: p[3] and p[2] > p[0] + 20 and 90 < p[1] < 165 and abs(p[1] - p[2]) < 30 and p[0] < 100):
            if len(una) > 25:
                for x, y in una:
                    px[x, y] = (0, 0, 0, 0)
    copia = im.copy().load()   # las rayas: negro sin nada de color a 2 píxeles y que toca lo transparente
    for y in range(2, H - 2):
        for x in range(2, W - 2):
            if negro(copia[x, y]) and any(copia[x + i, y + j][3] == 0 for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))) \
                    and all(copia[x + i, y + j][3] == 0 or negro(copia[x + i, y + j]) for i in range(-2, 3) for j in range(-2, 3)):
                px[x, y] = (0, 0, 0, 0)
    if manga:
        for y in range(manga[1], manga[3]):
            for x in range(manga[0], manga[2]):
                r, g, b, a = px[x, y]
                if a and max(r, g, b) > 24 and max(r, g, b) - min(r, g, b) < 22:
                    v = min(1.0, 0.42 + max(r, g, b) / 130)
                    px[x, y] = (round(118 * v), round(138 * v), round(78 * v), 255)
    trozos_ = sorted(trozos(im, lambda p: p[3] > 0), key=len)
    for una in trozos_[:-1]:   # lo suelto
        for x, y in una:
            px[x, y] = (0, 0, 0, 0)
    return im


def animaciones():
    os.makedirs(CARPETA + "animaciones/rotaciones", exist_ok=True)
    for d in VISTAS:
        shutil.copy(CARPETA + f"pixellab/rotaciones/{d}.png", CARPETA + f"animaciones/rotaciones/{d}.png")
    for anim in ("andar", "zarpazo", "golpe", "muerte"):
        for d in VISTAS:
            de = CARPETA + f"pixellab/{anim}/{d}/"
            os.makedirs(CARPETA + f"animaciones/{anim}/{d}", exist_ok=True)
            for n in range(len(os.listdir(de))):
                m = REPETIR.get((anim, d, n), n)
                im = limpiar(Image.open(de + f"frame_{m:03d}.png").convert("RGBA"), MANGAS.get((anim, d, m)),
                             (anim, d) == ("zarpazo", "south") and m in (5, 7))
                im.save(CARPETA + f"animaciones/{anim}/{d}/frame_{n:03d}.png")


def brillo():
    """En la hoja del juego, lo que tira a cian (grietas, manos y ojos), con los colores de los rayos (relampago.gd)"""
    f = "assets/sprites/zombi-elite.png"
    im = Image.open(f).convert("RGBA")
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a and b > r + max(4, 0.17 * b) and g > 84 and b > 74:
                luz = min(1.0, max(0.0, (g - 95) / 120))
                fuerza = min(1.0, (b - r + 14) / 48)
                de, a_ = (30, 168, 190), (236, 255, 255)
                px[x, y] = tuple(round(c + (d + (h - d) * luz - c) * fuerza) for c, d, h in zip((r, g, b), de, a_)) + (a,)
    guardar_png(im, f)


if __name__ == "__main__":
    if "brillo" in sys.argv:
        brillo()
    if "animaciones" in sys.argv:
        animaciones()
    if "retocar" in sys.argv:
        for v in VISTAS:
            f = CARPETA + f"referencia-160-{v}.png"
            retocar(Image.open(f).convert("RGBA")).save(f)

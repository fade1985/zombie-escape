"""Las 8 vistas del gordo a 48 px, quieto: el giro «d» de PixelLab, repasado (giros/d → giros/final). Los ojos se quedan en blanco para animarlo;
el morado se pone al montar la hoja. Uso, desde la carpeta del proyecto: py tools/durmiente_gordo_48_vistas.py"""
import os
from PIL import Image

D = 'assets/sources/durmiente-gordo-48/'
DIRS = ['south', 'south-east', 'east', 'north-east', 'north', 'north-west', 'west', 'south-west']
NADA, BLANCO = (0, 0, 0, 0), (246, 250, 246, 255)
PIEL, SOMBRA, MOCO = (107, 153, 76, 255), (66, 104, 48, 255), (116, 246, 50, 255)
CREMA, TELA, MORADO = (196, 180, 140, 255), (214, 210, 172, 255), (122, 40, 205, 255)
RETOQUES = {
    'east': {(39, 11): BLANCO, **{(x, y): 'nada' for x in (17, 18) for y in (27, 28, 37)}, **{(x, 16): MORADO for x in range(23, 28)}},
    'west': {(24, 11): BLANCO, (20, 22): None, (21, 22): None, (20, 23): None, (21, 23): None,
             **{(47, y): 'nada' for y in range(29, 35)}, **{(x, 16): MORADO for x in range(37, 42)}},
    # el hilo de moco, sin cortar
    'south-east': {(34, 11): BLANCO, (40, 11): BLANCO, (47, 35): MOCO, (47, 36): MOCO},
    # los dos ojos, a la misma altura
    'south-west': {(30, 12): SOMBRA, (31, 12): SOMBRA, (30, 11): BLANCO, (31, 11): BLANCO, (24, 11): BLANCO, (23, 11): BLANCO},
    # un hueco negro en la mejilla
    'north-east': {**{(x, y): PIEL for x in (38, 39) for y in (8, 9, 10)}, (37, 8): SOMBRA, (37, 9): SOMBRA, (38, 10): SOMBRA, (39, 10): SOMBRA},
    'north-west': {**{(x, y): PIEL for x in (23, 24) for y in (8, 9, 10)}, (25, 8): SOMBRA, (25, 9): SOMBRA, (23, 10): SOMBRA, (24, 10): SOMBRA,
                   **{(x, y): TELA for x in (39, 40, 41) for y in (19, 20, 21)}},
}


def crema(c):
    return c[3] and c[0] > 130 and c[0] > c[2] + 25 and c[1] > 100 and c[0] > c[1]


def sin_tira(i, d):   # de perfil, una tira de la camiseta asomaba por detrás del brazo, como una raya suelta
    p = i.load()
    for y in range(20, 38):
        xs = list(range(14, 24)) if d == 'east' else list(range(49, 40, -1))
        tira = [k for k, x in enumerate(xs[:7]) if crema(p[x, y])]
        if tira:
            for x in xs[:tira[-1] + 1]:
                p[x, y] = NADA


def main():
    os.makedirs(D + 'giros/final', exist_ok=True)
    for d in DIRS:
        i = Image.open(f'{D}giros/d/{d}.png').convert('RGBA')
        if d in ('east', 'west'):
            sin_tira(i, d)
        for (x, y), c in RETOQUES.get(d, {}).items():
            i.putpixel((x, y), NADA if c == 'nada' else c or CREMA)
        b = i.getbbox()
        o = Image.new('RGBA', (64, 64))
        o.paste(i, (0, 62 - b[3]))   # todos pisan en la misma fila
        o.save(f'{D}giros/final/{d}.png')


def espalda_junta():
    """De espaldas con los pies juntos, para empezar el andar: la pierna apoyada del fotograma 6 del primer andar y su espejo, dos píxeles más corta."""
    i = Image.open(D + 'pixellab/andar/north/frame_006.png').convert('RGBA').crop((10, 11, 74, 75))
    mitad = i.crop((8, 38, 31, 64))
    p = mitad.load()
    otra = mitad.copy()
    q = otra.load()
    for y in range(mitad.height):
        for x in range(mitad.width):
            r, g, b, a = p[x, y]
            if a and b > g + 40 and r > g + 20 and b > 90:   # sus ampollas, solo en la suya
                q[x, y] = PIEL
    i.paste(NADA, (8, 38, 54, 64))
    for m, x in ((mitad, 8), (otra.transpose(Image.FLIP_LEFT_RIGHT), 31)):
        i.alpha_composite(m.crop((0, 0, 23, 15)), (x, 38))
        i.alpha_composite(m.crop((0, 17, 23, 26)), (x, 53))
    o = Image.open(D + 'pixellab/andar/north/frame_006.png').convert('RGBA').crop((10, 11, 74, 75))
    for caja in ((0, 38, 15, 41), (47, 38, 64, 41)):   # las manos, como estaban
        i.paste(o.crop(caja), caja)
    i.save(D + 'giros/north-piernas-juntas.png')


if __name__ == '__main__':
    main()
    espalda_junta()

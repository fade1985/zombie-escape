"""El dinamitero a 48 px: escoge los fotogramas de PixelLab (assets/sources/durmiente-dinamitero-48/pixellab) y les pinta los ojos morados. Es simétrico:
las direcciones de la izquierda son el espejo de las de la derecha (PixelLab le daba pasos más cortos hacia la izquierda)."""
from PIL import Image, ImageOps

P = 'assets/sources/durmiente-dinamitero-48/pixellab/'
DIRS = ['south', 'south-east', 'east', 'north-east', 'north']
ESPEJO = {'south-west': 'south-east', 'west': 'east', 'north-west': 'north-east'}
VIVO, IRIS = (190, 110, 255, 255), (122, 40, 205, 255)
C = 96   # la casilla
TOMAS = {
    # de frente, el primero se quedaba corto: otra toma
    'andar': {**{d: [('andar', k) for k in range(12)] for d in DIRS}, 'south': [('andar_s1', k) for k in range(2, 12)]},
    # abre la gabardina (acaba abierta): cada dirección, desde giros/inicio80 hasta giros/final-abierto; el cuarto se queda quieto, fuera
    'abrir': {d: [('abrir_' + a, k) for k in ks] for d, a, ks in (('south', 's', (1, 2, 4, 5, 6, 7, 8)), ('south-east', 'se', (1, 2, 5, 5, 6, 7, 8)),
              ('east', 'e', (1, 2, 5, 5, 6, 7, 7)), ('north-east', 'ne', (1, 2, 4, 5, 6, 7, 8)), ('north', 'n', (1, 2, 5, 5, 6, 7, 8)))},
    # de espaldas, otra toma: el sombrero cae sobre la espalda (en la primera parecía agacharse hacia delante)
    'golpe': {'south': [('golpe', k) for k in (2, 3, 4, 5, 6, 7, 8, 0)], 'south-east': [('golpe_b', k) for k in range(1, 9)],
              'east': [('golpe', k) for k in (2, 3, 4, 5, 6, 7, 8, 0)], 'north-east': [('golpe_c', k) for k in (2, 3, 4, 5, 6, 7, 8, 0)],
              'north': [('golpe_n3', k) for k in (6, 2, 3, 4, 5, 6, 7, 0)]},
}


def ojos(i, d):   # el blanco, morado vivo, con el iris hacia donde mira
    p = i.load()
    x0, y0, x1, _ = i.getbbox()
    b = {(x, y) for y in range(y0 + 6, y0 + 14) for x in range(x0, x1) if p[x, y][3] and min(p[x, y][:3]) > 185
         and max(p[x, y][:3]) - min(p[x, y][:3]) < 30}
    medio = sum(x for x, _ in b) / len(b) if b else 0
    for x, y in b:
        derecha = d != 'south' or x < medio   # de frente, hacia la nariz
        p[x, y] = IRIS if ((x + 1 if derecha else x - 1), y) not in b and not d.startswith('north') else VIVO
    return i


def aclara(i, k=1.55):   # la luz del juego deja casi negro lo oscuro: la ropa (gris azulado), más clara, para que se le vean los pliegues
    p = i.load()
    for y in range(i.height):
        for x in range(i.width):
            r, g, b, a = p[x, y]
            if a and max(r, g, b) > 24 and max(r, g, b) < 125 and max(r, g, b) - min(r, g, b) < 26:
                p[x, y] = tuple(min(255, round(v * k)) for v in (r, g, b)) + (a,)
    return i


def cuadros(anim, d):
    if d in ESPEJO:
        return [ImageOps.mirror(f) for f in cuadros(anim, ESPEJO[d])]
    s = []
    for toma, k in TOMAS[anim][d]:
        f = Image.open(f'{P}{toma}/{d}/frame_{k:03d}.png').convert('RGBA')
        o = Image.new('RGBA', (C, C))
        y = (C - f.height) // 2 - (6 if anim == 'abrir' else 0)   # los lienzos de abrir dejan los pies 6 píxeles más abajo
        o.paste(f, ((C - f.width) // 2, y))
        o = ojos(o, d)
        if anim == 'golpe':   # un brillo blanco suelto en la hebilla (en el juego luciría como el núcleo)
            o.putdata([(150, 150, 158, 255) if q == (255, 255, 255, 255) else q for q in o.get_flattened_data()])
        s.append(aclara(o))
    return s


if __name__ == '__main__':   # → animaciones/, para tools/hoja_112.py
    import os
    import shutil
    R = 'assets/sources/durmiente-dinamitero-48/'
    L = R + 'animaciones/'
    shutil.rmtree(L, ignore_errors=True)
    os.makedirs(L + 'rotaciones')
    for d in DIRS + list(ESPEJO):
        f = ojos(Image.open(f'{R}giros/final/{ESPEJO.get(d, d)}.png').convert('RGBA'), ESPEJO.get(d, d))
        aclara(f)
        (ImageOps.mirror(f) if d in ESPEJO else f).save(f'{L}rotaciones/{d}.png')
        for anim in TOMAS:
            os.makedirs(f'{L}{anim}/{d}')
            for n, f in enumerate(cuadros(anim, d)):
                f.save(f'{L}{anim}/{d}/frame_{n:03d}.png')
    print('hecho:', L)

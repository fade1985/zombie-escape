"""Prepara el durmiente militar de 48 px, con casco de camuflaje (31 dic), para tools/hoja_112.py.

De assets/sources/durmiente-militar-48/ coge lo que dio PixelLab (casco-camuflaje/, las vistas de pie, y
pixellab-casco/<animación>/) y deja en animaciones/ los fotogramas elegidos:
  - andar: el tramo que encadena de cada dirección;
  - zarpazo, golpe y muerte: sin el fotograma 0 (la pose de pie);
  - de cada dibujo, solo el cuerpo: lo suelto (la estela verde del zarpazo de frente) se quita.
  - los ojos, enteros del morado del mutágeno líquido de los tanques, con el iris más oscuro (lo pidió el dueño). En el
    juego lucen a oscuras: los pinta también scripts/zombis/zombi_militar.gd, que los reconoce por el color.
La versión sin casco (rotaciones2/ y pixellab/), con su receta, está en el commit 5eac72fd4.

Uso (desde la carpeta del proyecto):
  py tools/durmiente_militar_48.py
  py tools/hoja_112.py durmiente-militar-48      → assets/sprites/zombi-militar
"""
import os, shutil
from PIL import Image

RAIZ = 'assets/sources/durmiente-militar-48'
SALIDA = f'{RAIZ}/animaciones'
DIRS = ['south', 'south-east', 'east', 'north-east', 'north']
ANDAR = {'south': range(2, 11), 'south-east': range(1, 11), 'east': range(1, 12),
         'north-east': range(1, 12), 'north': range(2, 12)}


def solo_cuerpo(f, donde):
    """Deja solo la mancha más grande del dibujo (el cuerpo) y dice cuánto ha quitado."""
    px = f.load()
    quedan = {(x, y) for y in range(f.height) for x in range(f.width) if px[x, y][3]}
    grupos = []
    while quedan:
        pila = [quedan.pop()]
        grupo = set(pila)
        while pila:
            x, y = pila.pop()
            for n in ((x + a, y + b) for a in (-1, 0, 1) for b in (-1, 0, 1)):
                if n in quedan:
                    quedan.discard(n)
                    grupo.add(n)
                    pila.append(n)
        grupos.append(grupo)
    grupos.sort(key=len)
    for g in grupos[:-1]:
        print(f'  {donde}: {len(g)} píxeles sueltos, fuera')
        for q in g:
            px[q] = (0, 0, 0, 0)
    return f


VIVO = (190, 110, 255, 255)     # el brillo del mutágeno en los tanques (mueble-tanque*-luz.png)
IRIS = (122, 40, 205, 255)      # y su parte más honda


# la muerte de frente y de espaldas: recto hacia atrás, hasta un cuerpo a su tamaño (cuerpo-a-tamano/; 1 ene: con las de antes encogía).
# La toma, sus fotogramas y lo que se baja cada uno para que no flote
CAIDA = {'south': ('caida_s_talla', [1, 2, 3, 4, 5, 8, 8, 8, 8, 8, 8, 8], {3: 5, 4: 3}),
         'north': ('caida_n_talla_b', [2, 4, 5, 6, 7, 9, 11, 12, 13, 16, 16, 16], {2: 3, 4: 6, 5: 7, 6: 6, 7: 3, 9: 1})}


def caida(d, k):
    toma, orden, baja = CAIDA[d]
    ruta = f'{RAIZ}/pixellab-casco/{toma}/{d}/frame_%03d.png'
    a = Image.open(f'{RAIZ}/casco-camuflaje/{d}.png').convert('RGBA').getbbox()
    b = Image.open(ruta % 0).convert('RGBA').getbbox()   # (él de pie: con eso se cuadra)
    s = Image.new('RGBA', (68, 68))
    s.paste(Image.open(ruta % orden[k]).convert('RGBA'), (10 + a[0] - b[0], 10 + a[1] - b[1] + baja.get(orden[k], 0)))
    return s


def ojos(f, d, de_pie=None):
    """Cada ojo es un píxel claro con otro oscuro (la pupila o el iris) entre él y la piel de la nariz: el claro, del morado vivo, y el otro, del hondo.
    Solo en la cabeza: arriba del dibujo si está de pie, a la izquierda si está tumbado (cae siempre hacia ahí)."""
    if d.startswith('north'):   # (de espaldas no se le ven)
        return f
    p = f.load()
    x0, y0, x1, y1 = f.getbbox()
    if de_pie is None:
        de_pie = y1 - y0 > 34
    ve = lambda x, y: p[x, y] if 0 <= x < f.width and 0 <= y < f.height else (0, 0, 0, 0)
    piel = lambda c: c[3] and c[1] >= 90 and c[1] > c[0] + 15 and c[1] > c[2] + 15
    oscuro = lambda c, tope: c[3] and max(c[:3]) <= tope   # (a los lados, también el iris verde de los perfiles)
    claro = lambda c: c[3] and min(c[:3]) >= 125 and c[1] >= 195 and c[1] >= c[0]
    blancos = [(x, y) for y in range(y0, y1) for x in range(x0, x1) if claro(p[x, y]) and (y <= y0 + 14 if de_pie else x <= x0 + 18)
               and sum(bool(piel(ve(x + a, y + b))) for a in (-2, -1, 0, 1, 2) for b in (-2, -1, 0, 1, 2)) >= 4]
    blancos, morados = set(blancos), set()
    for x, y in sorted(blancos):
        for dx, dy, tope in ((1, 0, 125), (-1, 0, 125), (0, 1, 90), (0, -1, 90)):
            if oscuro(ve(x + dx, y + dy), tope) and piel(ve(x + 2 * dx, y + 2 * dy)):
                morados.add((x + dx, y + dy))
                break
    # el segundo ojo de la diagonal, que salió amarillo como el casco: piel, pupila negra y él, a la derecha del primero
    for x, y in sorted(blancos):
        for sx in range(x + 4, x + 7):
            for sy in (y, y - 1):
                if ve(sx, sy)[:3] in ((239, 220, 167), (206, 220, 137)) and oscuro(ve(sx - 1, sy), 20) and piel(ve(sx - 2, sy)):
                    blancos.add((sx, sy))
                    morados.add((sx - 1, sy))
    for q in blancos:
        p[q] = VIVO
    for q in morados - blancos:
        p[q] = IRIS
    return f


shutil.rmtree(SALIDA, ignore_errors=True)
os.makedirs(f'{SALIDA}/rotaciones')
for d in DIRS:
    ojos(Image.open(f'{RAIZ}/casco-camuflaje/{d}.png').convert('RGBA'), d).save(f'{SALIDA}/rotaciones/{d}.png')
for anim in ('andar', 'zarpazo', 'golpe', 'muerte'):
    for d in DIRS:
        os.makedirs(f'{SALIDA}/{anim}/{d}')
        for k, n in enumerate(ANDAR[d] if anim == 'andar' else range(1, 13 if anim == 'muerte' else 9)):
            if anim == 'muerte' and d in CAIDA:
                ojos(solo_cuerpo(caida(d, k), f'{anim}/{d}/{n}'), d, True).save(f'{SALIDA}/{anim}/{d}/frame_{k:03d}.png')
                continue
            f = Image.open(f'{RAIZ}/pixellab-casco/{anim}/{d}/frame_{n:03d}.png').convert('RGBA')
            if (anim, d, n) == ('zarpazo', 'south', 4):   # la estela verde roza la mano: se borra a mano
                for caja in ((49, 0, 68, 38), (55, 38, 68, 50), (48, 50, 68, 68)):
                    f.paste((0, 0, 0, 0), caja)
            ojos(solo_cuerpo(f, f'{anim}/{d}/{n}'), d).save(f'{SALIDA}/{anim}/{d}/frame_{k:03d}.png')
print('hecho:', SALIDA)

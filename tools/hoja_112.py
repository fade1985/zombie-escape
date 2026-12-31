"""Monta la hoja de un zombi de 112 px de PixelLab (el dibujo detallado, como la dependienta del 18 nov), a partir de
sus animaciones ya elegidas y limpias. Cada zombi tiene su ficha, hoja.json, en su carpeta de assets/sources/.

Lo que tiene que haber en assets/sources/<carpeta>/animaciones/ (la receta entera, en docs/ZOMBIS_112.md):
  rotaciones/<dirección>.png    las poses de pie (112×112; los pies en 56,110): south, south-east, east, north-east y north
                                (las del oeste, si están, no se usan: salen en espejo)
  <animación>/<dirección>/frame_NNN.png
                                cada animación en esas cinco direcciones (lienzo de 152×152, los pies en 76,130), o
                                solo en south si en la ficha va "solo_de_cara" (el grito: se usa en las 8 direcciones)
Las tres direcciones del oeste son el espejo de las del este (la casilla es simétrica: los pies en el centro).

La ficha (hoja.json), por ejemplo la de la dependienta:
  {"sprite": "zombi-dependienta",                      → assets/sprites/zombi-dependienta.png, .json (y .tres)
   "reposo": {"cintura": 58, "baja": 2},              el reposo: de la cintura (fila de la pose de 112) para arriba,
                                                       "baja" píxeles más abajo, y vuelta
   "animaciones": {
     "walk":   {"de": "andar", "fps": 10},              en bucle, a "fps" fotogramas por segundo
     "attack": {"de": "zarpazo", "desde": 1, "duracion": 0.55, "impacto": 3},
     "hurt":   {"de": "golpe", "desde": 1, "duracion": 0.35},
     "death":  {"de": "muerte", "desde": 1, "duracion": 0.9, "alinear": true},
     "roar":   {"de": "grito", "duracion": 1.2, "solo_de_cara": true}},
   "sangre": {"muerte/south/1": [60, 28, 102, 48]}}   lo rojo dentro de ese recuadro (en el lienzo de 152) se quita
  - "ampollas": {"tono": [52, 75], "viveza": [0.5, 1]}: esos colores (las ampollas), del morado del mutágeno (ver ampollas()).
  - "sin_ropa": {...}: la ropa casi sin color (los calzoncillos negros del grande), borrada y repintada con la piel de
    alrededor (ver sin_ropa()).
  - "efectos": {"zarpazo/south": [3, 4, 5]}: en esos fotogramas se quitan el chorro de sangre roja pura y los
    fogonazos y las rayas blancas que PixelLab pinta solo (ver sin_efectos(); el engendro, 7 dic).
  - Los nombres (walk, attack, hurt, death, roar...) son los de hacer_frames.py (roar = «grito» en el juego).
  - "desde": el primer fotograma que se usa (el 0 de zarpazo, golpe y muerte es la pose de pie: ya está en el quieto).
  - "alinear": mueve la animación entera para que su fotograma 0 caiga encima del dibujo quieto (en la muerte de la
    dependienta la pose de pie quedaba 6 píxeles más arriba y al morir pegaba un salto).
  - "piel": {"tono": 80, "sat": 1.0, "sube": 0.28}: aclara la piel verde en todos los dibujos (ver piel()). La de la
    dependienta salió de PixelLab mucho más oscura que la de los zombis de 48; con esto se parece a la del zombi normal.
    Con "sat_max" solo se tocan los verdes más apagados que eso (el explosivo, 20 nov: su piel es gris verdosa y la
    cinta de la dinamita, verde oliva más vivo, se quedaba verde chillón).
  - "piel_verde": {...}: la piel, del verde de la del vecino (tools/piel_verde.py; desde el 20 nov, como los demás
    durmientes normales); --mascara carpeta la deja de rosa en esa carpeta para ver lo que elige.
  - "borde_suave": {...}: la segunda fila del borde y el pantalón, más claros (tools/borde_suave.py; el científico, 22 dic).
  - "lienzo": {"casilla": 220, "pose": 160}: si el personaje no es de 112 (el de las uñas, 23 nov, se hizo a 160 para
    que tuviera más detalle): la pose de pie mide "pose" y las animaciones van en una casilla de "casilla" (las de
    otro tamaño se ponen en su centro). Los pies, en el centro y 2 píxeles por encima de lo de abajo de la pose.
  - "sin_oeste": true: sin las tres direcciones del oeste, para que la hoja pese casi la mitad (la reina de las ratas topo, 20 dic):
    su script da la vuelta al dibujo (flip_h; zombi_reina.gd, mirar_hacia).
  - Si una dirección tiene menos fotogramas que south (el andar north-east de la dependienta, 7 y no 8), cada uno dura
    algo más para que vaya al mismo ritmo.

La hoja va apretada: cada fotograma, recortado a lo que ocupa (con 10 píxeles de aire arriba y abajo, que usan las
llamas y el vómito del shader de los zombis, y 2 a los lados), y los que se repiten, una sola vez. En el .json cada
dirección lleva "rects": [x, y, ancho, alto, x en la casilla, y en la casilla] por fotograma, y hacer_frames.py le
pone a cada uno su "margin" para que en Godot siga midiendo la casilla entera (152×152, los pies en 76,130). Así la
hoja de la dependienta pasa de 50 MB en memoria a unos 10.

En el juego se dibuja a escala 1 (cada píxel del dibujo, 1 unidad; los de 48, a escala 2): en su escena,
scale = Vector2(1, 1) y offset = Vector2(-76, -130).

Uso (desde la carpeta del proyecto; necesita Python con Pillow):
  py tools/hoja_112.py dependienta-96-gpt                 rehace la hoja (y su .tres, con hacer_frames.py)
  py tools/hoja_112.py dependienta-96-gpt --gif carpeta   además guarda GIF de comprobación
"""
import colorsys, glob, json, os, subprocess, sys
from collections import Counter
from PIL import Image, ImageOps
from png import guardar_png
import reducir

CARPETA = sys.argv[1]
SRC = f'assets/sources/{CARPETA}/animaciones'
FICHA = json.load(open(f'assets/sources/{CARPETA}/hoja.json', encoding='utf-8'))
SPRITE = FICHA['sprite']
# Los tamaños, de la ficha ("lienzo": {"casilla": 220, "pose": 160}, el de las uñas, 23 nov, hecho a 160 para que
# tuviera más detalle); sin ella, los de la dependienta. Los fotogramas de otro tamaño (PixelLab hace cada lienzo a la
# medida de lo que se mueve: 212, 216, 224...) se ponen en el centro de la casilla, que es donde PixelLab centra al personaje.
LIENZO = FICHA.get('lienzo', {})
C = LIENZO.get('casilla', 152)  # casilla (el lienzo de las animaciones)
R = LIENZO.get('pose', 112)     # lienzo de las poses de pie
PIES = (C // 2, (C - R) // 2 + R - 2)   # los pies dentro de la casilla (76, 130 con los de la dependienta)
DIRS = ['south', 'south-east', 'east', 'north-east', 'north', 'north-west', 'west', 'south-west']
ESPEJO = {'north-west': 'north-east', 'west': 'east', 'south-west': 'south-east'}
if FICHA.get('oeste_propio'):   # (el vecino: su camisa no es igual por los dos lados, así que las tres del oeste vienen dibujadas)
    ESPEJO = {}
PROPIAS = [d for d in DIRS if d not in ESPEJO]
AIRE_Y, AIRE_X = 10, 2     # aire alrededor de cada fotograma (lo que mira el shader por encima y por debajo)
ANCHO_HOJA = 2048


PIEL = FICHA.get('piel')
_colores = {}


def piel(f):
    """Aclara la piel verde (como la de los zombis de 48): los píxeles de tono verde (60-150 grados) suben "sube" de
    luz y su saturación se multiplica por "sat", y van al tono "tono". Los muy oscuros (el contorno) apenas cambian,
    así el sombreado y el borde quedan igual. El pelo, el polo, la sangre y los ojos no son verdes: no se tocan."""
    if not PIEL:
        return f
    px = f.load()
    for y in range(f.height):
        for x in range(f.width):
            c = px[x, y]
            if not c[3]:
                continue
            if c not in _colores:
                h, s, v = colorsys.rgb_to_hsv(c[0] / 255, c[1] / 255, c[2] / 255)
                h *= 360
                if 60 <= h <= 150 and 0.12 <= s <= PIEL.get('sat_max', 1) and v >= 0.12:
                    peso = min(1, (v - 0.12) / 0.12)
                    v = min(1, v + PIEL['sube'] * peso)
                    s = min(1, s * (1 + (PIEL['sat'] - 1) * peso))
                    h += (PIEL['tono'] - h) * peso
                    r, g, b = colorsys.hsv_to_rgb(h / 360, s, v)
                    _colores[c] = (round(r * 255), round(g * 255), round(b * 255), c[3])
                else:
                    _colores[c] = c
            px[x, y] = _colores[c]
    return f


CABEZA = FICHA.get('cabeza')


def cabeza(f):
    """Agranda la cabeza (lo que queda por encima del cuello) "agranda" veces, desde el centro de su cuello: el cuello
    no se mueve y la cabeza crece hacia arriba y a los lados. "cuello" es la fila de la pose de pie de 112 (en la
    casilla de 152, 20 más abajo). El explosivo (20 nov): un dibujo de proporciones de persona de verdad, con la cabeza
    pequeña; el dueño lo quería con el cuerpo de un tamaño y la cabeza de uno mayor."""
    if not CABEZA:
        return f
    k, ny = CABEZA['agranda'], CABEZA['cuello'] + (C - R) // 2
    a = f.split()[3]
    xs = [x for y in range(ny - 8, ny) for x in range(f.width) if a.getpixel((x, y))]
    if not xs:
        return f
    cx = (min(xs) + max(xs) + 1) / 2
    arriba = f.crop((0, 0, f.width, ny))
    w, h = round(f.width * k), round(ny * k)
    grande = arriba.convert('RGBa').resize((w, h), Image.LANCZOS).convert('RGBA')
    grande.putalpha(grande.split()[3].point(lambda v: 255 if v > 110 else 0))
    out = f.copy()
    out.paste((0, 0, 0, 0), (0, 0, f.width, ny))
    capa = Image.new('RGBA', f.size, (0, 0, 0, 0))
    capa.paste(grande, (round(cx - cx * k), ny - h))
    capa.paste((0, 0, 0, 0), (0, ny, f.width, f.height))
    out.alpha_composite(capa)
    return out


PARCHE = FICHA.get('parche')


def sin_parche(f):
    """Quita lo verde y el caqui de debajo de la fila "desde" (de la pose de 112): los galones de la manga del explosivo
    (20 nov, el dueño no los quería; con "piel" salían verde chillón) y la cinta verde de su dinamita. Se rellenan con el color de al lado,
    como la sangre de sin_sangre()."""
    if not PARCHE:
        return f
    y0 = PARCHE['desde'] + (C - R) // 2
    px = f.load()
    fx = set()
    for y in range(y0, f.height):
        for x in range(f.width):
            c = px[x, y]
            if c[3]:
                h, s, v = colorsys.rgb_to_hsv(c[0] / 255, c[1] / 255, c[2] / 255)
                h *= 360   # (por debajo del cuello no hay piel: todo lo verde sobra, y el caqui de los galones)
                if (60 <= h <= 160 and s >= 0.1 and v >= 0.15) or (40 <= h < 60 and 0.1 <= s <= 0.45 and 0.2 <= v <= 0.75):
                    fx.add((x, y))
    return rellenar(f, fx)


def rellenar(f, fx):
    """Pinta los píxeles de `fx` con el color que más se repite a su alrededor, de fuera hacia dentro."""
    px = f.load()
    for _ in range(12):
        hecho = {}
        for (x, y) in fx:
            solidos = [px[x + i, y + j] for i in (-1, 0, 1) for j in (-1, 0, 1)
                       if (i or j) and (x + i, y + j) not in fx and px[x + i, y + j][3]]
            if len(solidos) >= 3:
                hecho[(x, y)] = Counter(solidos).most_common(1)[0][0]
        for q, c in hecho.items():
            px[q] = c
        fx -= set(hecho)
        if not fx:
            break
    return f


LUZ = FICHA.get('luz')


def luz(f):
    """Aclara lo oscuro y poco saturado (la ropa) con una curva: el valor v pasa a v ** "gamma", así los pliegues de
    una gabardina negra se ven en vez de una mancha negra (el explosivo, 20 nov). Lo de color vivo (la piel ya aclarada,
    la dinamita, la sangre) no se toca. Con "tinte" [r, g, b], la ropa toma ese color ("cuanto": 0 nada, 1 del todo).
    Con "desde" (una fila de la pose de 112: en el explosivo, el cuello), por encima solo se toca lo oscuro (hasta
    "arriba_v" de luz) que no tira a verde ni a amarillo: el sombrero sí, la cara no (sus sombras grises salían azules,
    y los ojos y los dientes no se tocan)."""
    if not LUZ:
        return f
    px = f.load()
    tinte = LUZ.get('tinte')
    desde = LUZ.get('desde', -(C - R) // 2) + (C - R) // 2
    cara = {}   # la cara no se toca: en cada fila hasta un poco por debajo del cuello, de la primera piel a la última
    for y in range(min(desde + 8, f.height)):
        xs = [x for x in range(f.width) if px[x, y][3] and es_piel(px[x, y])]
        if xs:
            cara[y] = (xs[0], xs[-1])
    for y in range(f.height):
        arriba = y < desde
        if arriba and 'arriba_v' not in LUZ:
            continue
        for x in range(f.width):
            c = px[x, y]
            if not c[3] or (y in cara and cara[y][0] <= x <= cara[y][1]):
                continue
            if (c, arriba) not in _luces:
                h, s, v = colorsys.rgb_to_hsv(c[0] / 255, c[1] / 255, c[2] / 255)
                vale = s <= LUZ.get('sat_max', 0.3)
                if arriba:
                    vale = vale and v <= LUZ['arriba_v'] and (s < 0.08 or not 40 <= h * 360 <= 170)
                if vale:
                    v2 = v ** LUZ['gamma']
                    r, g, b = colorsys.hsv_to_rgb(h, s, v2)
                    if tinte:   # (hacia el tinte con la misma luz: su canal más alto, v2)
                        k, tope = LUZ.get('cuanto', 0.15), max(tinte)
                        r, g, b = (q * (1 - k) + t / tope * v2 * k for q, t in zip((r, g, b), tinte))
                    _luces[(c, arriba)] = (round(r * 255), round(g * 255), round(b * 255), c[3])
                else:
                    _luces[(c, arriba)] = c
            px[x, y] = _luces[(c, arriba)]
    return f


_luces = {}


def es_piel(c):
    """La piel ya aclarada por piel(): verde y con color."""
    h, s, v = colorsys.rgb_to_hsv(c[0] / 255, c[1] / 255, c[2] / 255)
    return 50 <= h * 360 <= 150 and s >= 0.3 and v >= 0.3


AMPOLLAS = FICHA.get('ampollas')
_morados = {}


def ampollas(f):
    """Las ampollas, del morado del mutágeno de la barra de Johnny (hud.gd, MORADOS_MUTAGENO: #52267a, unos 273 grados;
    7 dic, lo pidió el dueño para el engendro y el durmiente grande). "ampollas": {"tono": [h0, h1], "viveza": [s0, s1],
    "claridad": [l0, l1]} dice qué colores son ampollas (tono en grados; viveza y claridad de 0 a 1, como en piel_verde.py);
    van al tono del mutágeno, con su viveza como mucho la de la barra (0,55) y la claridad un 15 % más baja, para que no
    salga lila chillón. Se hace antes que la piel (piel_verde no las toca: no son verdes)."""
    if not AMPOLLAS:
        return f
    px = f.load()
    o = AMPOLLAS
    en = lambda v, r: r[0] <= v <= r[1]
    for y in range(f.height):
        for x in range(f.width):
            c = px[x, y]
            if not c[3]:
                continue
            if c not in _morados:
                h, l, s = colorsys.rgb_to_hls(c[0] / 255, c[1] / 255, c[2] / 255)
                if en(h * 360, o['tono']) and en(s, o.get('viveza', [0, 1])) and en(l, o.get('claridad', [0, 1])):
                    r, g, b = colorsys.hls_to_rgb(273 / 360, l * 0.85, min(s, 0.55))
                    _morados[c] = (round(r * 255), round(g * 255), round(b * 255), c[3])
                else:
                    _morados[c] = c
            px[x, y] = _morados[c]
    return f


SIN_ROPA = FICHA.get('sin_ropa')


def sin_ropa(f):
    """Quita la ropa y la repinta con la piel de alrededor (el durmiente grande, 7 dic: el dueño lo quería sin
    calzoncillos, todo verde, liso y sin partes, como el engendro, y sin que se note que llevó nada).
    "sin_ropa": {"viveza": [0, 0.12], "claridad": [0.04, 0.5], "ensancha": 2, "suaviza": 40}:
      - la ropa son los colores casi sin color de dentro del dibujo (los calzoncillos negros); el borde de fuera (lo que
        toca el aire) no, que es el contorno;
      - se ensancha "ensancha" píxeles por lo oscuro de al lado (las sombras que dejaba el borde de la tela en la piel);
      - se borra y se rellena de fuera hacia dentro con la media de la piel que la rodea, y luego se alisa "suaviza"
        veces (cada píxel, la media de sus cuatro vecinos), así no quedan ni el borde, ni la cinturilla, ni las arrugas:
        una cadera lisa con la luz de la piel de alrededor. Luego piel_verde la pasa al verde con el resto."""
    if not SIN_ROPA:
        return f
    import numpy as np
    o = SIN_ROPA
    a = np.asarray(f, dtype=np.float64).copy()
    rgb, op = a[..., :3] / 255, a[..., 3] > 0
    mx, mn = rgb.max(2), rgb.min(2)
    l = (mx + mn) / 2
    s = np.where(mx > mn, (mx - mn) / np.maximum(1e-9, 1 - np.abs(2 * l - 1)), 0)
    dentro = op.copy()
    dentro[0, :] = dentro[-1, :] = dentro[:, 0] = dentro[:, -1] = False
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        dentro &= np.roll(op, (dy, dx), (0, 1))
    v0, v1 = o.get('viveza', [0, 0.12])
    c0, c1 = o.get('claridad', [0.04, 0.5])
    ropa = dentro & (s >= v0) & (s <= v1) & (l >= c0) & (l <= c1)
    if not ropa.any():
        return f
    vecinos8 = [(dy, dx) for dy in (-1, 0, 1) for dx in (-1, 0, 1) if dy or dx]
    for _ in range(o.get('ensancha', 2)):
        junto = np.zeros_like(ropa)
        for dy, dx in vecinos8:
            junto |= np.roll(ropa, (dy, dx), (0, 1))
        ropa |= junto & dentro & (l < 0.3)
    color = a[..., :3].copy()
    # (de dónde se coge el color: solo piel con luz, no el contorno ni las sombras oscuras, que la dejaban como una mancha)
    piel = op & ~ropa & (l >= o.get('piel_luz', 0.28)) & (s >= 0.12)
    sabe = piel.copy()
    falta = ropa.copy()
    while falta.any():
        suma = np.zeros_like(color)
        n = np.zeros(ropa.shape)
        for dy, dx in vecinos8:
            k = np.roll(sabe, (dy, dx), (0, 1))
            suma += np.roll(color, (dy, dx), (0, 1)) * k[..., None]
            n += k
        listos = falta & (n >= 3)
        if not listos.any():
            listos = falta & (n >= 1)
            if not listos.any():
                break
        color[listos] = suma[listos] / n[listos][:, None]
        sabe |= listos
        falta &= ~listos
    vale = (piel | ropa).astype(np.float64)
    cuantos = np.maximum(1, sum(np.roll(vale, (dy, dx), (0, 1)) for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1))))
    for _ in range(o.get('suaviza', 40)):
        media = sum(np.roll(color * vale[..., None], (dy, dx), (0, 1)) for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        media /= cuantos[..., None]
        color[ropa] = media[ropa]
    a[..., :3] = np.where(ropa[..., None], np.round(color), a[..., :3])
    return Image.fromarray(a.astype(np.uint8), 'RGBA')


def preparar(f):
    return cabeza(luz(piel(sin_parche(sin_ropa(ampollas(f))))))


def encajar(f):
    """Un fotograma de otro tamaño, en el centro de la casilla (solo si la ficha trae "lienzo")."""
    if f.size == (C, C) or not LIENZO:
        return f
    m = (C - f.width) // 2
    return f.crop((-m, -m, C - m, C - m))


def cargar(anim, d):
    fs = [preparar(encajar(Image.open(p).convert('RGBA'))) for p in sorted(glob.glob(f'{SRC}/{anim}/{d}/frame_*.png'))]
    assert fs, f'faltan los fotogramas de {anim}/{d}'
    assert fs[0].size == (C, C), f'{anim}/{d}: el lienzo tiene que ser de {C}×{C} (es {fs[0].size})'
    return fs


def mover(f, dx, dy):
    out = Image.new('RGBA', f.size, (0, 0, 0, 0))
    out.paste(f, (dx, dy), f)
    return out


rojo = lambda c: c[0] >= 90 and c[0] > 1.8 * c[1] and c[0] > 1.8 * c[2]


def sin_sangre(f, caja):
    """Quita lo rojo de dentro de `caja`: lo que asoma al aire se borra y lo que tapa el cuerpo se rellena con el color
    de sus vecinos, de fuera hacia dentro (como clean() de tools/zombi.py)."""
    out = f.copy()
    px = out.load()
    x0, y0, x1, y1 = caja
    fx = {(x, y) for y in range(y0, y1) for x in range(x0, x1) if px[x, y][3] and rojo(px[x, y][:3])}
    for _ in range(12):
        hecho = {}
        for (x, y) in fx:
            alrededor = [px[x + i, y + j] for i in (-1, 0, 1) for j in (-1, 0, 1)
                         if (i or j) and (x + i, y + j) not in fx]
            solidos = [c for c in alrededor if c[3]]
            if len(alrededor) >= 3:
                hecho[(x, y)] = Counter(solidos).most_common(1)[0][0] if len(solidos) >= 5 else (0, 0, 0, 0)
        for q, c in hecho.items():
            px[q] = c
        fx -= set(hecho)
        if not fx:
            break
    for q in fx:
        px[q] = (0, 0, 0, 0)
    # y las motas que hayan quedado sueltas dentro del recuadro (grupos de menos de 6 píxeles)
    suelto = {(x, y) for y in range(y0, y1) for x in range(x0, x1) if px[x, y][3]}
    while suelto:
        grupo, pila = set(), [suelto.pop()]
        while pila:
            q = pila.pop()
            grupo.add(q)
            for n in ((q[0] + a, q[1] + b) for a in (-1, 0, 1) for b in (-1, 0, 1)):
                if n in suelto:
                    suelto.discard(n)
                    pila.append(n)
        toca_fuera = any(not (x0 <= q[0] + a < x1 and y0 <= q[1] + b < y1) and px[q[0] + a, q[1] + b][3]
                         for q in grupo for a in (-1, 0, 1) for b in (-1, 0, 1))
        if len(grupo) < 6 and not toca_fuera:
            for q in grupo:
                px[q] = (0, 0, 0, 0)
    return out


EFECTOS = FICHA.get('efectos', {})


def sin_efectos(f):
    """Quita los efectos que PixelLab pinta sin pedírselos (el engendro, 7 dic): el chorro de sangre roja pura de la
    muerte (rojo con casi nada de verde ni de azul: las heridas del cuerpo tiran a granate y no se tocan) y las rayas y
    los fogonazos blancos del golpe (manchas blancas de 10 píxeles o más: los ojos, más pequeños, se quedan). Como con
    la sangre, lo que asoma al aire se borra y lo que tapa el cuerpo se rellena con el color de al lado. Al final se
    borran los trocitos sueltos (menos de 40 píxeles sin tocar el cuerpo): gotas y restos del contorno del efecto."""
    out = f.copy()
    px = out.load()
    W, H = out.size
    roja = lambda c: c[0] >= 90 and c[1] < 30 and c[2] < 30
    blanca = lambda c: min(c[:3]) >= 180 and max(c[:3]) - min(c[:3]) < 50

    def grupos(puntos):
        puntos, res = set(puntos), []
        while puntos:
            grupo, pila = set(), [puntos.pop()]
            while pila:
                q = pila.pop()
                grupo.add(q)
                for n in ((q[0] + a, q[1] + b) for a in (-1, 0, 1) for b in (-1, 0, 1)):
                    if n in puntos:
                        puntos.discard(n)
                        pila.append(n)
            res.append(grupo)
        return res

    todos = [(x, y) for y in range(1, H - 1) for x in range(1, W - 1) if px[x, y][3]]
    fx = {q for q in todos if roja(px[q])}
    for g in grupos(q for q in todos if blanca(px[q])):
        if len(g) >= 10:
            fx |= g
    for _ in range(12):
        hecho = {}
        for (x, y) in fx:
            alrededor = [px[x + i, y + j] for i in (-1, 0, 1) for j in (-1, 0, 1)
                         if (i or j) and (x + i, y + j) not in fx]
            solidos = [c for c in alrededor if c[3]]
            if len(alrededor) >= 3:
                hecho[(x, y)] = Counter(solidos).most_common(1)[0][0] if len(solidos) >= 5 else (0, 0, 0, 0)
        for q, c in hecho.items():
            px[q] = c
        fx -= set(hecho)
        if not fx:
            break
    for q in fx:
        px[q] = (0, 0, 0, 0)
    for g in grupos((x, y) for y in range(1, H - 1) for x in range(1, W - 1) if px[x, y][3]):
        if len(g) < 40:
            for q in g:
                px[q] = (0, 0, 0, 0)
    return out


def con_oeste(por_dir):
    for d, de in ESPEJO.items():
        por_dir[d] = [ImageOps.mirror(f) for f in por_dir[de]]
    return por_dir


# ═════════════ Quieto y reposo ═════════════
m = (C - R) // 2   # (los pies de la pose de 112, de 56,110 a 76,130)
quieto = con_oeste({d: [preparar(Image.open(f'{SRC}/rotaciones/{d}.png').convert('RGBA').crop((-m, -m, C - m, C - m)))]
                    for d in PROPIAS})
REPOSO = FICHA.get('reposo', {})
cintura, baja = REPOSO.get('cintura', 58) + m, REPOSO.get('baja', 2)
reposo = {}
for d in DIRS:
    q = quieto[d][0]
    abajo = Image.new('RGBA', q.size, (0, 0, 0, 0))
    abajo.paste(q.crop((0, 0, C, cintura)), (0, baja))           # de la cintura para arriba, más abajo
    abajo.paste(q.crop((0, cintura + baja, C, C)), (0, cintura + baja))
    reposo[d] = [q, abajo]

# ═════════════ Las animaciones de la ficha ═════════════
SANGRE = FICHA.get('sangre', {})
bloques = [('still', quieto, {'fps': 1, 'loop': True}), ('idle', reposo, {'fps': REPOSO.get('fps', 1.5), 'loop': True})]
if 'idle' in FICHA['animaciones']:   # (con su propio reposo dibujado, no hace falta el de bajar la cintura: el de fuego, 19 dic)
    bloques.pop()
for nombre, a in FICHA['animaciones'].items():
    por_dir = {}
    for d in (['south'] if a.get('solo_de_cara') else PROPIAS):
        fs = cargar(a['de'], d)
        for n in range(len(fs)):
            if f"{a['de']}/{d}/{n}" in SANGRE:
                fs[n] = sin_sangre(fs[n], SANGRE[f"{a['de']}/{d}/{n}"])
            if n in EFECTOS.get(f"{a['de']}/{d}", []):
                fs[n] = sin_efectos(fs[n])
        if a.get('alinear'):
            p, q = fs[0].getbbox(), quieto[d][0].getbbox()
            dx, dy = q[0] - p[0], q[3] - p[3]
            if dx or dy:
                print(f'{a["de"]:8s} {d:11s} movida {dx}, {dy} para que la pose de pie quede encima del dibujo quieto')
                fs = [mover(f, dx, dy) for f in fs]
        por_dir[d] = fs[a.get('desde', 0):]
    por_dir = {d: por_dir['south'] for d in DIRS} if a.get('solo_de_cara') else con_oeste(por_dir)
    n = len(por_dir['south'])
    info = {'fps': a['fps'] if 'fps' in a else round(n / a['duracion'], 1), 'loop': a.get('bucle', nombre == 'walk')}
    if 'impacto' in a:
        info['hit'] = round(a['impacto'] / n, 3)
    bloques.append((nombre, por_dir, info))

# ═════════════ Reducida (si la ficha lo pide) ═════════════
# "reducir": {"casilla": 64, "pies": [32, 55], "borde": "#050202"}: cada dibujo, del lienzo de 152 a uno de "casilla" con los
# pies en "pies" y un borde de 1 píxel de ese color (tools/reducir.py). Así sale del tamaño y con el acabado de los de 48
# (y en el juego, a escala 2). La dependienta, desde el 19 nov (lo pidió el dueño): de la altura de Johnny, con su borde negro.
REDUCIR = FICHA.get('reducir')
CARA = FICHA.get('cara')


def cara_limpia(f):
    """La cara, ya reducida (unos 6 píxeles), limpia: al mezclar colores, los ojos, la boca y la sangre de la cara
    grande salían como puntos sueltos de colores raros (el explosivo al andar, 20 nov; el dueño la veía extraña).
    Por encima de la fila "hasta" (de la casilla reducida), la piel (lo verde) pasa a tres verdes según su luz
    ("tonos", de claro a oscuro, los de la dependienta) y lo que queda en medio de la piel en su fila (los ojos, la
    boca, la sangre y las sombras de la barbilla, que "luz" tiñe de azul), a "hueco" si es oscuro y al de en medio si
    no."""
    if not CARA:
        return f
    claro, medio, oscuro = [tuple(c) for c in CARA['tonos']]
    hueco = tuple(CARA.get('hueco', oscuro))
    px = f.load()
    alto = min(CARA['hasta'], f.height)
    hsv = {}
    piel = set()
    for y in range(alto):
        for x in range(f.width):
            c = px[x, y]
            if c[3]:
                h, s, v = colorsys.rgb_to_hsv(c[0] / 255, c[1] / 255, c[2] / 255)
                hsv[(x, y)] = (h * 360, s, v)
                if 50 <= h * 360 <= 150 and s >= 0.2 and v >= 0.3:
                    piel.add((x, y))
    # dentro: en cada fila, lo que queda entre el primer y el último píxel de piel (menos el negro del contorno)
    dentro = set()
    for y in range(alto):
        xs = [x for x in range(f.width) if (x, y) in piel]
        if len(xs) >= 2:   # (y uno más a cada lado: el borde de la cara, sombreado, salía morado)
            dentro |= {(x, y) for x in range(xs[0] - 1, xs[-1] + 2) if (x, y) in hsv and (x, y) not in piel
                       and hsv[(x, y)][2] >= 0.12}
    for (x, y) in piel:
        v = hsv[(x, y)][2]
        px[x, y] = (claro if v >= 0.75 else medio if v >= 0.5 else oscuro) + (255,)
    for (x, y) in dentro:
        px[x, y] = (hueco if hsv[(x, y)][2] < 0.35 else medio) + (255,)
    return f


if REDUCIR:
    hechas = {}   # (cada dibujo distinto se reduce una vez: los repetidos salen iguales y la hoja los junta)
    for _, b, _ in bloques:
        for d in b:
            nuevos = []
            for f in b[d]:
                k = f.tobytes()
                if k not in hechas:
                    hechas[k] = cara_limpia(reducir.reducida(f, PIES, REDUCIR))
                nuevos.append(hechas[k])
            b[d] = nuevos
    C, PIES = reducir.casilla(REDUCIR)[0], tuple(REDUCIR['pies'])

# ═════════════ Piel verde (si la ficha lo pide) ═════════════
# "piel_verde": {...} (los durmientes normales, desde el 20 nov): la piel, del mismo verde que la del vecino, sobre cada
# dibujo ya terminado (tools/piel_verde.py, que explica las opciones). Para ver qué elige antes de cambiar la hoja:
# --mascara carpeta (lo elegido, de rosa, y la hoja y su .json van a esa carpeta, no a assets/sprites)
MASCARA = sys.argv[sys.argv.index('--mascara') + 1] if '--mascara' in sys.argv else None
if 'piel_verde' in FICHA:
    import piel_verde
    pv = piel_verde.PielVerde(FICHA['piel_verde'])
    verdes = {}   # (los dibujos repetidos, una vez: así la hoja los sigue juntando)
    for _, b, _ in bloques:
        for d in b:
            nuevos = []
            for f in b[d]:
                k = f.tobytes()
                if k not in verdes:
                    verdes[k] = pv.pintar(f.copy(), (255, 0, 255) if MASCARA else None)
                nuevos.append(verdes[k])
            b[d] = nuevos

# ═════════════ Borde suave (si la ficha lo pide) ═════════════
# "borde_suave": {...} (el durmiente científico, 22 dic): aclara la segunda fila del borde y el pantalón (tools/borde_suave.py)
if 'borde_suave' in FICHA and not MASCARA:
    import borde_suave
    suaves = {}   # (los dibujos repetidos, una vez: así la hoja los sigue juntando)
    for _, b, _ in bloques:
        for d in b:
            for i, f in enumerate(b[d]):
                k = f.tobytes()
                if k not in suaves:
                    suaves[k] = borde_suave.pintar(f.copy(), FICHA['borde_suave'])
                b[d][i] = suaves[k]

# ═════════════ Hoja apretada ═════════════
# cada fotograma distinto, recortado con su aire; los repetidos (el grito en las 8 direcciones...), una sola vez
if FICHA.get('sin_oeste'):
    for _, b, _ in bloques:
        for d in ESPEJO:
            b.pop(d, None)
    DIRS = PROPIAS
unicos, trozos = {}, []
for _, b, _ in bloques:
    for fs in b.values():
        for f in fs:
            k = f.tobytes()
            if k not in unicos:
                x0, y0, x1, y1 = f.getbbox() or (PIES[0], PIES[1], PIES[0] + 1, PIES[1] + 1)
                caja = (max(0, x0 - AIRE_X), max(0, y0 - AIRE_Y), min(C, x1 + AIRE_X), min(C, y1 + AIRE_Y))
                unicos[k] = len(trozos)
                trozos.append((f.crop(caja), caja))
# en estantes, de más alto a más bajo, con un hueco entre trozos (para que el shader no lea el de al lado)
orden = sorted(range(len(trozos)), key=lambda i: -trozos[i][0].height)
sitio, x, y, alto_estante = {}, 0, 0, 0
for i in orden:
    w, h = trozos[i][0].size
    if x + w > ANCHO_HOJA:
        x, y, alto_estante = 0, y + alto_estante + AIRE_Y, 0
    sitio[i] = (x, y)
    x += w + AIRE_Y
    alto_estante = max(alto_estante, h)
hoja = Image.new('RGBA', (ANCHO_HOJA, y + alto_estante), (0, 0, 0, 0))
for i, (im, _) in enumerate(trozos):
    hoja.alpha_composite(im, sitio[i])

anims = {}
for nombre, b, info in bloques:
    n_sur = len(b['south'])
    anims[nombre] = dict(info, dirs={})
    for d in DIRS:
        rects = []
        for f in b[d]:
            i = unicos[f.tobytes()]
            (sx, sy), (im, caja) = sitio[i], trozos[i]
            rects.append([sx, sy, im.width, im.height, caja[0], caja[1]])
        dd = {'frames': len(rects), 'rects': rects}
        if len(rects) != n_sur:
            dd['durations'] = [round(n_sur / len(rects), 4)] * len(rects)
        anims[nombre]['dirs'][d] = dd
    print(f'{nombre:7s} {n_sur} fotogramas, {info["fps"]} por segundo')

DESTINO = MASCARA or 'assets/sprites'
guardar_png(hoja, f'{DESTINO}/{SPRITE}.png')
json.dump({'cell': [C, C], 'pivot': list(PIES), 'anims': anims,
           'source': f'Hecha con tools/hoja_112.py a partir de {SRC}/ (ficha: assets/sources/{CARPETA}/hoja.json)'},
          open(f'{DESTINO}/{SPRITE}.json', 'w', encoding='utf-8', newline='\n'), indent=1, ensure_ascii=False)
print(f'hoja: {hoja.size}, {len(trozos)} fotogramas distintos, {hoja.width * hoja.height * 4 / 1e6:.1f} MB en memoria')
if not MASCARA:
    subprocess.run([sys.executable, 'tools/hacer_frames.py', f'assets/sprites/{SPRITE}'], check=True)

if '--gif' in sys.argv:
    carpeta = sys.argv[sys.argv.index('--gif') + 1]
    G = 2
    for nombre, b, info in bloques[1:]:
        n = max(len(fs) for fs in b.values())
        gif = []
        for i in range(n):
            im = Image.new('RGBA', (4 * C * G, 2 * C * G), (70, 74, 82, 255))
            for k, d in enumerate(DIRS):
                f = b[d][i % len(b[d])]
                im.alpha_composite(f.resize((C * G, C * G), Image.NEAREST), ((k % 4) * C * G, (k // 4) * C * G))
            gif.append(im.convert('RGB'))
        gif[0].save(f'{carpeta}/{SPRITE}-{nombre}.gif', save_all=True, append_images=gif[1:],
                    duration=int(1000 / info['fps']), loop=0)
    print('GIF guardados en', carpeta)

"""El hacha del cazador a 48 px, siempre la misma (el dueño: talón gris y cuadrado, blanco solo en el filo), para ponerla en cualquier
fotograma: PixelLab la cambia de tamaño y de forma en cada animación. La usa tools/durmiente_cazador_48.py.

cambia(f, borra, hachas): quita las de PixelLab de los rectángulos `borra` (x0, y0, x1, y1; deja la piel, la camisa y los vaqueros, salvo con un quinto valor: todo) y pone las
nuestras: (mano, hacia dónde va la cabeza, hacia dónde mira el filo, largo del mango, 'detras' o 'delante' del cuerpo, o
'cintura': colgada del cinturón, por delante del pantalón y por detrás de los brazos y la camisa).
`rellena` (x0, y0, x1, y1, 'vaquero' o 'bota') pinta lo que tapaban las quitadas."""
from PIL import Image
N = (0, 0, 0, 0)
TINTA = {'B': (5, 2, 2, 255), 'W': (235, 235, 240, 255), 'g': (72, 72, 68, 255), 'd': (62, 70, 74, 255), 'm': (106, 78, 56, 255)}
TELA = {'vaquero': ((49, 74, 93, 255), (42, 62, 80, 255)), 'bota': ((28, 27, 26, 255), (38, 38, 36, 255))}
RECTA = ["BBB.......",   # mango hacia abajo y filo a la izquierda
         "BWBBBBBBB.",
         "BWWggggdB.",
         "BWWgggggB.",
         "BWWgggggB.",
         "BWBBggBBB.",
         "BBB.BB...."]
DIAGONAL = ["....BBBBBBB",   # mango hacia abajo a la derecha y filo abajo a la izquierda (la de correr)
            "...BBdggggB",
            ".BBBgggggdB",
            "BWgggggggdB",
            "BWWggggggBB",
            ".BWgggBB...",
            ".BWWggB....",
            "..BWWB.....",
            "..BBBB....."]


def hacha(mano, va, filo, largo):
    """Los píxeles del hacha: {(x, y): color}."""
    recta = 0 in va
    dibujo = {}
    if recta:
        for n in range(largo + 1):                          # el mango, de dos de ancho, con su borde
            for x, q in ((3, 'B'), (4, 'm'), (5, 'm'), (6, 'B')):
                dibujo[x, 6 + n] = q
        for x in (4, 5):
            dibujo[x, 7 + largo] = 'B'
        origen = (4, 6 + largo)
    else:
        mango = [(8 + n // 2, 5 + (n + 1) // 2) for n in range(2 * largo + 2)]
        for x, y in mango:
            for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                dibujo.setdefault((x + a, y + b), 'B')
        for q in mango:
            dibujo[q] = 'm'
        origen = mango[-1]
    for y, fila in enumerate(RECTA if recta else DIAGONAL):
        for x, q in enumerate(fila):
            if q != '.':
                dibujo[x, y] = q
    sale = {}
    for (x, y), q in dibujo.items():
        x, y = x - origen[0], y - origen[1]
        if recta:
            a, b = -y, -x
        else:
            a, b = (-x - y) / 2, (y - x) / 2
        sale[mano[0] + int(a * va[0] + b * filo[0]), mano[1] + int(a * va[1] + b * filo[1])] = TINTA[q]
    return sale


def cuerpo_suyo(c):   # piel, camisa y vaqueros: se quedan
    r, v, a, t = c
    return t and (v > r + 8 and v > a + 8 or r > v + 30 and r > 2 * v or a > r + 22)


def brazo(f, x, y):   # piel o camisa, o su borde
    for a, b in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
        r, v, z, t = f.getpixel((min(max(x + a, 0), f.width - 1), min(max(y + b, 0), f.height - 1)))
        if t and (v > r + 8 and v > z + 8 or r > v + 30 and r > 2 * v) and ((a, b) == (0, 0) or max(f.getpixel((x, y))[:3]) < 30):
            return True
    return False


def sin_motas(f):   # los puntos sueltos de hasta cinco píxeles
    vistos = set()
    for y in range(f.height):
        for x in range(f.width):
            if (x, y) in vistos or not f.getpixel((x, y))[3]:
                continue
            grupo, cola = {(x, y)}, [(x, y)]
            while cola:
                u, v = cola.pop()
                for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    q = (u + a, v + b)
                    if 0 <= q[0] < f.width and 0 <= q[1] < f.height and q not in grupo and f.getpixel(q)[3]:
                        grupo.add(q)
                        cola.append(q)
            vistos |= grupo
            if len(grupo) <= 5:
                for q in grupo:
                    f.putpixel(q, N)


def cambia(f, borra, hachas, rellena=()):
    f, quitados = f.copy(), set()
    for x0, y0, x1, y1, *todo in borra:
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                if f.getpixel((x, y))[3] and (todo or not cuerpo_suyo(f.getpixel((x, y)))):
                    f.putpixel((x, y), N)
                    quitados.add((x, y))
    borde = [q for q in quitados if any(cuerpo_suyo(f.getpixel((q[0] + a, q[1] + b))) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
    for q in borde:
        f.putpixel(q, TINTA['B'])
    for x0, y0, x1, y1, que in rellena:                     # la pierna o la bota que tapaba el hacha
        for x, y in quitados:
            if x0 <= x <= x1 and y0 <= y <= y1:
                f.putpixel((x, y), TELA[que][(x // 2 + y // 3) % 2])
    for y in range(f.height):                               # el blanco que quede de las suyas (menos la hebilla del cinturón)
        for x in range(f.width):
            c = f.getpixel((x, y))
            if c[3] and min(c[:3]) > 120 and max(c[:3]) - min(c[:3]) < 30 and not (38 <= x <= 49 and 49 <= y <= 57):
                f.putpixel((x, y), TINTA['B'])
    sin_motas(f)
    sale = Image.new('RGBA', f.size)
    for capa in ('detras', 'cuerpo', 'cintura', 'delante'):
        if capa == 'cuerpo':
            sale.alpha_composite(f)
            continue
        for mano, va, filo, largo, donde in hachas:
            if donde == capa:
                for q, c in hacha(mano, va, filo, largo).items():
                    if 0 <= q[0] < f.width and 0 <= q[1] < f.height and not (capa == 'cintura' and brazo(f, *q)):
                        sale.putpixel(q, c)
    return sale

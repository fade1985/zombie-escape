"""El de los tentáculos a 48 px, de frente (1 ene 2027): el A00 que eligió el dueño, con los tentáculos del morado del mutágeno y los ojos morados.
→ assets/sources/durmiente-tentaculos-48/morado-A00.png

    py tools/durmiente_tentaculos_48_frente.py
"""
from PIL import Image

D = 'assets/sources/durmiente-tentaculos-48/'
# del rosa (su rojo) al morado: la sombra, el tono medio y el brillo
RAMPA = [(40, (44, 20, 62)), (88, (66, 32, 92)), (109, (86, 44, 116)), (132, (106, 54, 142)), (159, (130, 70, 170)), (173, (146, 82, 190)),
         (182, (160, 94, 208)), (188, (178, 112, 228)), (205, (215, 157, 250))]


def morado(r):
    r = max(40, min(205, r))
    for (a, ca), (b, cb) in zip(RAMPA, RAMPA[1:]):
        if r <= b:
            return tuple(round(x + (y - x) * (r - a) / (b - a)) for x, y in zip(ca, cb)) + (255,)


def rosa(c):
    return c[3] > 128 and c[0] > c[1] + 12


def tentaculos(i):
    """Los píxeles rosados que se tocan, en grupos de más de 20 (la sangre del pecho, suelta, no cuenta)."""
    p, visto, todos = i.load(), set(), []
    for y in range(i.height):
        for x in range(i.width):
            if (x, y) in visto or not rosa(p[x, y]):
                continue
            pila, g = [(x, y)], []
            visto.add((x, y))
            while pila:
                a, b = pila.pop()
                g.append((a, b))
                for q in [(a + u, b + v) for u in (-1, 0, 1) for v in (-1, 0, 1)]:
                    if 0 <= q[0] < i.width and 0 <= q[1] < i.height and q not in visto and rosa(p[q]):
                        visto.add(q)
                        pila.append(q)
            if len(g) > 20:
                todos += g
    return todos


if __name__ == '__main__':
    i = Image.open(D + 'tanda1/A00.png').convert('RGBA')
    p = i.load()
    for q in tentaculos(i):
        p[q] = morado(p[q][0])
    p[25, 24] = p[24, 25] = (5, 2, 2, 255)   # unos puntos rosas sueltos junto a la oreja
    for x, dentro in ((29, 30), (34, 33)):
        p[x, 23], p[dentro, 23] = (190, 110, 255, 255), (122, 40, 205, 255)
    i.save(D + 'morado-A00.png')

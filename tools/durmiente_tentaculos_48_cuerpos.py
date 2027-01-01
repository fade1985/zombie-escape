"""Los cuerpos caídos, de frente y de espaldas, del de los tentáculos a 48 px (1 ene 2027): salían con dos tentáculos; se les pone el otro par a mano.
assets/sources/durmiente-tentaculos-48/cuerpo-a-tamano/v1 y v4 → s.png y n.png (lienzo de 96, los pies donde quieto) y pie-south/pie-north.png.

    py tools/durmiente_tentaculos_48_cuerpos.py
"""
from PIL import Image, ImageOps

D = 'assets/sources/durmiente-tentaculos-48/'


def tentaculo(i, caja):   # el morado de esa caja, con su borde
    p, o = i.load(), Image.new('RGBA', i.size)
    q = o.load()
    m = {(x, y) for x in range(caja[0], caja[2]) for y in range(caja[1], caja[3]) if p[x, y][3] and p[x, y][2] > p[x, y][1] + 25}
    for x, y in m:
        for a, b in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
            if p[x + a, y + b][3] and ((x + a, y + b) in m or max(p[x + a, y + b][:3]) < 45):
                q[x + a, y + b] = p[x + a, y + b]
    return o.crop(o.getbbox()), o.getbbox()


def detras(i, t, x, y):
    o = Image.new('RGBA', i.size)
    o.alpha_composite(t, (x, y))
    o.alpha_composite(i)
    return o


def ropa(i):   # salía más oscura que de pie
    p = i.load()
    for y in range(i.height):
        for x in range(i.width):
            c = p[x, y]
            if c[3] and max(c[:3]) > 34 and max(c[:3]) - min(c[:3]) < 20:
                p[x, y] = tuple(round(v * 1.3) for v in c[:3]) + (255,)
    return i


if __name__ == '__main__':
    s = Image.open(D + 'cuerpo-a-tamano/v1.png').convert('RGBA')
    v0 = Image.open(D + 'cuerpo-a-tamano/v0.png').convert('RGBA')
    t, c = tentaculo(v0, (46, 28, 66, 46))   # el que se enrosca hacia arriba
    s = detras(s, t, c[0] - 3, c[1] - 6)
    s = detras(s, ImageOps.mirror(t), 79 - (c[0] - 3) - t.width + 1, c[1] - 6)
    n = Image.open(D + 'cuerpo-a-tamano/v4.png').convert('RGBA')
    t, c = tentaculo(n, (46, 60, 70, 78))
    t = ImageOps.flip(t)
    n = detras(n, t, c[0] - 4, 47)
    n = detras(n, ImageOps.mirror(t), 79 - (c[0] - 4) - t.width + 1, 47)
    for nombre, i in (('s', ropa(s)), ('n', ropa(n))):
        o = Image.new('RGBA', (96, 96))
        b = i.getbbox()
        o.paste(i, (8, 82 - b[3]))
        o.save(f'{D}cuerpo-a-tamano/{nombre}.png')
    for d in ('south', 'north'):
        o = Image.new('RGBA', (96, 96))
        o.paste(Image.open(f'{D}giros/final/{d}.png').convert('RGBA'), (8, 8))
        o.save(f'{D}cuerpo-a-tamano/pie-{d}.png')

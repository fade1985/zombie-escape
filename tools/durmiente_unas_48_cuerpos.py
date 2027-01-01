"""Los cuerpos caídos, de frente y de espaldas, de la de las uñas a 48 px (1 ene 2027), sobre lo que dio transfer_outfit (cuerpo-a-tamano/s1 y n0):
al de frente se le redibujan el vestido y las piernas (salían abiertas) y se le ponen las manos grandes del de espaldas; los dos, con los colores de pie.
Salen s.png y n.png (lienzo de 96, los pies donde quieta) y pie-south/pie-north.png, para la caída.

    py tools/durmiente_unas_48_cuerpos.py
"""
from PIL import Image, ImageOps

D = 'assets/sources/durmiente-unas-48/'
C = D + 'cuerpo-a-tamano/'
COLOR = {'.': (0, 0, 0, 0), 'K': (5, 2, 1, 255), 'T': (206, 200, 168, 255), 'H': (224, 219, 190, 255), 'R': (166, 158, 132, 255), 'S': (104, 96, 78, 255),
         'G': (105, 148, 96, 255), 'L': (120, 172, 106, 255), 'o': (70, 100, 59, 255)}
# la mitad izquierda del vestido y las piernas, desde x=24 y y=43 (la otra, en espejo); el espacio deja lo que hay
MEDIO = ['        KTTTTTTT', '        KTHHTTTR', '        KTHHTTTR', '        KRTTTTRS', '        KKSSSSRT',
         '........KRTTTTTT', '.......KRTTTTTTT', '......KRTTTTRTTT', '.....KRTTTRTTTTT', '.....KRTTTRTTTRT', '....KRTTTRTTTTRT', '....KRTRTTTTRTTT',
         '....KRRKRTRKRTRK', '.....KKKGGGGKKKK', '......KGGGGoK...', '.....KGLGGGoK...', '....KGLLGGGoK...', '....KGLGGGoK....', '....KoGGGooK....',
         '.....KooooK.....', '......KKKK......']


def colores(i):   # la tela y las uñas, como de pie
    p = i.load()
    for y in range(80):
        for x in range(80):
            c = p[x, y]
            if c[3] < 128:
                p[x, y] = (0, 0, 0, 0)
            elif c[0] >= c[1] + 3 and max(c[:3]) > 45:
                luz = sum(c[:3]) / 3
                p[x, y] = (222, 218, 196, 255) if not 22 < x < 57 and luz > 150 else COLOR['T' if luz > 195 else 'R' if luz > 130 else 'S' if luz > 60 else 'K']
            else:
                p[x, y] = (*c[:3], 255)
    return i


def borde(i):   # el contorno negro donde falta
    p, q = i.load(), []
    for y in range(1, 79):
        for x in range(1, 79):
            if not p[x, y][3] and any(p[x + a, y + b][3] and max(p[x + a, y + b][:3]) > 60 for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                q.append((x, y))
    for c in q:
        p[c] = COLOR['K']
    return i


if __name__ == '__main__':
    n = colores(Image.open(C + 'n0.png').convert('RGBA'))
    s = colores(Image.open(C + 's1.png').convert('RGBA'))
    p = s.load()
    for x in range(36, 44):   # la boca, cerrada y sin dientes
        if p[x, 37][0] > p[x, 37][1]:
            p[x, 37] = (16, 33, 15, 255)
    for y in range(80):   # fuera las manos pequeñas, las piernas y la falda de antes
        for x in range(80):
            if y >= 50 or (y >= 43 and not 20 <= x <= 59):
                p[x, y] = (0, 0, 0, 0)
    for b, l in enumerate(MEDIO):
        for a, c in enumerate(l):
            if c != ' ':
                p[24 + a, 43 + b] = p[55 - a, 43 + b] = COLOR[c]
    for q in ((45, 50), (45, 51), (46, 51), (46, 52)):
        p[q] = (92, 16, 10, 255)
    mano = ImageOps.flip(n.crop((4, 47, 21, 60)))
    o = Image.new('RGBA', (80, 80))
    o.alpha_composite(mano, (5, 45))
    o.alpha_composite(ImageOps.mirror(mano), (80 - 5 - mano.width, 45))
    o.alpha_composite(s)
    for nombre, i in (('s', borde(o)), ('n', borde(n))):
        r = Image.new('RGBA', (96, 96))
        r.paste(i, (8, 82 - i.getbbox()[3]))
        r.save(f'{C}{nombre}.png')
        print(nombre, r.getbbox(), sum(v > 0 for v in r.getchannel('A').tobytes()))
    for d in ('south', 'north'):
        r = Image.new('RGBA', (96, 96))
        r.paste(Image.open(f'{D}giros/blancos/{d}.png').convert('RGBA'), (8, 8))
        r.save(f'{C}pie-{d}.png')

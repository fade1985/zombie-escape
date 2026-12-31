"""Repasa el cuerpo caído de espaldas a nosotros (la cabeza delante) del vecino y del militar a 48 px: cuerpo-a-tamano/n0.png → n.png.
Es cada uno de frente, girado y achatado, y limpiado en PixelLab; aquí se le ponen los zapatos con la punta hacia arriba y se
quitan los píxeles verdes sueltos junto a las piernas. Con las caídas de antes, en el suelo se les veía a la mitad de su tamaño."""
from PIL import Image
N = (5, 4, 4, 255)
ZAPATO = ['..nnn..', '.nccmn.', 'nccmmon', 'ncmmoon', 'nmmooon']
for quien, tonos in (('vecino', ((150, 92, 62), (108, 62, 40), (66, 36, 24))), ('militar', ((112, 74, 34), (78, 48, 20), (48, 28, 12)))):
    R = f'assets/sources/durmiente-{quien}-48/cuerpo-a-tamano/'
    o = Image.open(R + 'n0.png').convert('RGBA')
    p = o.load()
    verde = lambda c: c[3] > 127 and c[1] > c[0] + 12 and c[1] >= c[2]
    for y in range(46, 55):
        for x in list(range(22, 29)) + list(range(45, 52)):
            if verde(p[x, y]) or (y < 51 and (x < 25 or x > 48)):
                p[x, y] = (0, 0, 0, 0)
    for y in range(46, 55):   # el contorno donde faltaba
        for x in range(21, 53):
            if p[x, y][3] < 128 and any(p[u, v][3] > 127 and sum(p[u, v][:3]) > 90 for u, v in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))):
                p[x, y] = N
    for y in range(38, 43):
        for x in range(20, 52):
            p[x, y] = (0, 0, 0, 0)
    for x0, espejo in ((26, True), (39, False)):
        for j, fila in enumerate(ZAPATO):
            for k, c in enumerate(reversed(fila) if espejo else fila):
                if c != '.':
                    p[x0 + k, 38 + j] = N if c == 'n' else tonos['cmo'.index(c)] + (255,)
    o.save(R + 'n.png')

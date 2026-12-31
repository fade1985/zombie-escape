"""El cuerpo de la vecina caída de espaldas a nosotros (la cabeza delante), a su tamaño: ver tools/durmiente_vecina_48.py.
Sale de ella de frente, girada y muy achatada (más alta parecía que hacía el pino), y repasada en PixelLab
(tumbada/plana1.png); aquí se le devuelve su cabeza, con los rulos, que PixelLab borraba."""
from PIL import Image
T = 'assets/sources/durmiente-vecina-48/tumbada/'
N = (5, 2, 1, 255)
o = Image.open(T + 'plana1.png').convert('RGBA')
q = Image.open('assets/sources/durmiente-vecina-48/giros/final/north.png').convert('RGBA')
H = Image.new('RGBA', (72, 72))
for y in range(3, 16):
    for x in range(18, 38):
        p = q.getpixel((x, y))
        if p[3] > 127 and not p[1] > p[0] + 12 and not (y > 13 and p[0] > p[1] + 25 and p[2] < p[0] - 10):
            H.putpixel((x + 8, y + 54), p)
dentro = lambda x, y: H.getpixel((x, y))[3] > 127
for y in range(62, 72):      # la cabeza de PixelLab, fuera
    for x in range(26, 47):
        o.putpixel((x, y), (0, 0, 0, 0))
CLARO = lambda p: p[3] > 127 and sum(p[:3]) > 130
for y in range(57, 72):      # su sitio: la cabeza sin su contorno y un contorno nuevo de un píxel
    for x in range(24, 48):
        p = H.getpixel((x, y))
        cerca = [(u, v) for u, v in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)) if v < 72 and CLARO(H.getpixel((u, v)))]
        if CLARO(p):
            o.putpixel((x, y), p)
        elif len(cerca) == 4 or (cerca and dentro(x, y) and dentro(x - 1, y) and dentro(x + 1, y) and y < 66):
            o.putpixel((x, y), p)
        elif cerca:
            o.putpixel((x, y), N)
for x in (24, 25, 26, 45, 46):   # restos de la manga, colgando
    for y in range(63, 72):
        if not CLARO(H.getpixel((x, y))) and not any(CLARO(H.getpixel((u, y))) for u in (x - 1, x + 1)):
            o.putpixel((x, y), (0, 0, 0, 0))
o.save(T + 'n.png')

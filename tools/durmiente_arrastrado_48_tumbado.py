"""El cuerpo tumbado boca abajo del arrastrado, a su tamaño: el de espaldas con la cabeza agachada (zarpazo, fotograma 6) y, de frente, el mismo
cabeza abajo → cuerpo-a-tamano/n.png y s.png, que son el final de las dos muertes que se piden a PixelLab."""
from PIL import Image

D = 'assets/sources/durmiente-arrastrado-48/'
i = Image.open(D + 'pixellab/zarpazo/north/frame_006.png').convert('RGBA')
c = i.crop(i.getbbox())
print('cuerpo', c.size)
n = Image.new('RGBA', (64, 64))
n.paste(c, (32 - c.width // 2, 47 - c.height))
n.putpixel((38, 27), (5, 5, 5, 255))   # (un resto de la oreja)
n.save(D + 'cuerpo-a-tamano/n.png')
v = c.transpose(Image.FLIP_TOP_BOTTOM)   # (cabeza abajo)
t = Image.new('RGBA', (64, 64))
t.paste(v, (32 - c.width // 2, 46 - c.height))
s = Image.open(D + 'pixellab/muerte/south/frame_008.png').convert('RGBA')   # de aquí, la cabeza y los brazos estirados
p, q = s.load(), t.load()
for y in range(64):
    for x in range(64):
        if y < 29 or p[x, y][0] > 90 and p[x, y][1] < 40 and y < 33:
            p[x, y] = (0, 0, 0, 0)
for y in range(0, 33):   # y el torso entero detrás, sin los brazos
    for x in range(24, 41):
        if q[x, y][3] and not p[x, y][3]:
            p[x, y] = q[x, y]
for y in range(19, 33):   # el contorno de los lados, donde estaban los brazos
    for x in (24, 40):
        if p[x, y][3]:
            p[x, y] = (5, 5, 5, 255)
for y in range(27, 33):   # sin la línea negra de la costura
    for x in range(25, 40):
        if p[x, y][3] and max(p[x, y][:3]) < 45:
            p[x, y] = (128, 94, 56, 255) if 26 < x < 38 else (92, 66, 38, 255)
s.save(D + 'cuerpo-a-tamano/s.png')

# de espaldas, el segundo cuerpo (el primero parecía encogido de hombros): el mismo torso, con un brazo estirado hacia delante (el de la muerte de
# frente, cabeza arriba) y el otro caído a un lado (el de la primera muerte de espaldas)
c = s.crop(s.getbbox()).transpose(Image.FLIP_TOP_BOTTOM)
arriba = Image.new('RGBA', (64, 64))
arriba.paste(c, (32 - c.width // 2, 47 - c.height))
lado = Image.open(D + 'pixellab/muerte/north/frame_008.png').convert('RGBA')
m = Image.new('RGBA', (64, 64))
m.alpha_composite(arriba.crop((8, 18, 26, 31)), (8, 20))
m.alpha_composite(lado.crop((38, 37, 56, 47)), (38, 27))
torso, q = n.copy(), n.load()
p = torso.load()
for y in range(28, 40):
    for x in list(range(0, 25)) + list(range(40, 64)):
        p[x, y] = (0, 0, 0, 0)
m.alpha_composite(torso)
p = m.load()
for y in range(33, 40):   # el contorno de los costados
    for x in (24, 40):
        if y > 36 or x == 24 or not p[x, y][3]:
            p[x, y] = (5, 5, 5, 255)
m.save(D + 'cuerpo-a-tamano/n2.png')

"""Los cuerpos caídos, de frente y de espaldas, del científico a 48 px (1 ene 2027), sobre lo que dio transfer_outfit (cuerpo-a-tamano/s1 y n0):
los colores, como de pie, y el de espaldas, sin orejas (el dueño: parecían dos cosas verdes que le salían de la cabeza). Salen s.png y n.png,
en lienzo de 96, que son los fotogramas finales de las caídas."""
from PIL import Image
K = 'assets/sources/durmiente-cientifico-48/cuerpo-a-tamano/'
PELO = {(0x77, 0x45, 0x28): (95, 63, 40), (0x4b, 0x2b, 0x17): (74, 48, 30)}
NADA, NEGRO = (0, 0, 0, 0), (10, 4, 2, 255)
OREJAS = {(43, 78): NADA, (43, 79): NADA, (44, 78): NEGRO, (44, 79): NEGRO, (54, 78): NEGRO, (54, 79): NEGRO, (55, 78): NADA, (55, 79): NADA}

for de, a in (('s1', 's'), ('n0', 'n')):
    i = Image.open(K + de + '.png').convert('RGBA')
    c = i.crop(i.getbbox())
    s = Image.new('RGBA', (96, 96))
    s.paste(c, (48 - c.width // 2, 82 - c.height))
    p = s.load()
    for y in range(96):
        for x in range(96):
            r, v, z, t = p[x, y]
            if t < 128:
                p[x, y] = NADA
                continue
            if v > r + 20 and v > z + 20:
                r, v, z = int(r * 1.02), int(v * .96), int(z * .86)
            elif z > 150 and z > r + 90:
                r, v, z = 38, 94, 134
            elif z > 90 and z > r + 60:
                r, v, z = 20, 62, 97
            p[x, y] = PELO.get((r, v, z), (r, v, z)) + (255,)
    if a == 'n':
        for q, color in OREJAS.items():
            p[q] = color
    s.save(K + a + '.png')

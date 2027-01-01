"""El cazador a 48 px: sus 8 vistas repasadas (1 ene 2027), de rotate_image (giros/1, seed 811) a giros/final (ojos morados) y a
giros/blancos (ojos blancos, para animar en PixelLab), en lienzo de 80. Las de la izquierda, en espejo de las de la derecha.
Se repasan: la altura (en diagonal y de lado salía hasta 3 píxeles más alto), la nuca (salía calva: pelo corto, como la barba), los ojos y
algún píxel gris suelto del borde. py tools/durmiente_cazador_48_vistas.py"""
import os
from PIL import Image
D = 'assets/sources/durmiente-cazador-48/giros/'
CLARO, OSCURO, BLANCO = (190, 110, 255), (122, 40, 205), (235, 235, 240)
NEGRO, PELO, HONDO = (5, 2, 2), (74, 54, 37), (48, 41, 26)
SUELO = 70                                                  # por debajo de los pies, en todas
QUITA = {'south-east': [22, 46], 'east': [22], 'north-east': [22, 46]}   # filas de más (la gorra y la camisa)
# todo lo de abajo, con las coordenadas de giros/1 (antes de quitar filas)
OJOS = {'south': [(36, 30, CLARO), (37, 30, OSCURO), (42, 30, CLARO), (43, 30, OSCURO)],
        'south-east': [(41, 29, CLARO), (42, 29, OSCURO), (45, 29, CLARO), (46, 29, OSCURO)],
        'east': [(43, 30, OSCURO), (44, 30, CLARO)]}
PINTA = {'south-east': [(47, 30, NEGRO)],
         'east': [(34, 35, NEGRO), (35, 30, HONDO), (35, 31, HONDO), (36, 30, PELO), (36, 31, PELO)],
         # (el pelo entero, desde el borde de atrás hasta la oreja, y la patilla hasta la barba: el dueño, «pierde pelo sin ningún sentido»)
         'north-east': [(x, 28, PELO) for x in range(35, 42)] + [(x, 29, HONDO if x in (37, 40) else PELO) for x in range(35, 42)]
         + [(x, 30, HONDO) for x in (36, 37, 39, 40, 41)] + [(38, 30, PELO)] + [(43, y, HONDO) for y in range(28, 32)],
         'north': [(x, 29, PELO) for x in range(35, 45)] + [(x, 30, HONDO if x % 3 == 0 else PELO) for x in range(35, 45)]
         + [(x, 31, HONDO) for x in (35, 37, 38, 40, 41, 43, 44)]}


def main():
    for c in ('final', 'blancos'):
        os.makedirs(D + c, exist_ok=True)
    for d in ('south', 'south-east', 'east', 'north-east', 'north'):
        i = Image.open(f'{D}1/{d}.png').convert('RGBA')
        for y in range(80):                                 # (sin medias tintas en el borde)
            for x in range(80):
                p = i.getpixel((x, y))
                i.putpixel((x, y), p[:3] + (255,) if p[3] > 127 else (0, 0, 0, 0))
        for x, y, color in PINTA.get(d, []):
            i.putpixel((x, y), color + (255,))
        for c in ('final', 'blancos'):
            v = i.copy()
            for x, y, color in OJOS.get(d, []):
                v.putpixel((x, y), (color if c == 'final' else BLANCO) + (255,))
            filas = [y for y in range(80) if y not in QUITA.get(d, [])]
            corto = Image.new('RGBA', (80, 80))
            for n, y in enumerate(filas):
                corto.paste(v.crop((0, y, 80, y + 1)), (0, n))
            sale = Image.new('RGBA', (80, 80))
            sale.paste(corto, (0, SUELO - corto.getbbox()[3]))
            sale.save(f'{D}{c}/{d}.png')
            if d in ('south-east', 'east', 'north-east'):
                sale.transpose(Image.FLIP_LEFT_RIGHT).save(f'{D}{c}/{d.replace("east", "west")}.png')
            if c == 'final':
                b = sale.getbbox()
                print(d, 'alto', b[3] - b[1], 'ancho', b[2] - b[0])


main()

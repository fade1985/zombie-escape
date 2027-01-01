"""Monta las animaciones del cazador a 48 px (las hachas cruzadas al correr).

  py tools/durmiente_cazador_48_vistas.py  las 8 vistas quieto (giros/final)
  py tools/durmiente_cazador_48.py         → assets/sources/durmiente-cazador-48/animaciones/<animación>/<dirección>/ y el GIF de muestra

Coge las tomas buenas de PixelLab (pixellab/), elige los fotogramas que se repiten sin salto y los repasa. Las del oeste, en espejo.
"""
import os
import shutil
from PIL import Image
from ojos_mutageno_48 import ojos

R = 'assets/sources/durmiente-cazador-48/'
P = R + 'pixellab/'
L = R + 'animaciones/'
DIRS = ['south', 'south-east', 'east', 'north-east', 'north']
ORDEN = {('correr', 'south'): range(3, 9), ('correr', 'south-east'): range(4, 12), ('correr', 'east'): range(4, 12),
         ('correr', 'north-east'): range(3, 10), ('correr', 'north'): range(3, 8)}
BAJA, ABRE = 13, 4   # de espaldas en diagonal, las hachas asomaban por encima de la gorra como cuernos: bajan a los hombros (el dueño) y se abren
BAJA_NORTE = 6     # y de espaldas, lo mismo
N = (0, 0, 0, 0)


def limpio(f):   # sin medias tintas en el borde
    f.putdata([p[:3] + (255,) if p[3] > 127 else N for p in f.get_flattened_data()])
    return f


def hachas_abajo(f):   # noreste: las separa del cuerpo y las pone detrás, a los lados de la gorra
    t = f.getbbox()[1]
    izq = min(x for x in range(f.width) for y in range(t, t + 8) if f.getpixel((x, y))[3])   # el filo de la izquierda
    cuerpo, sale = f.copy(), Image.new('RGBA', f.size)
    for y in range(t, t + 11):
        n = y - t
        for x in range(f.width):
            c = f.getpixel((x, y))
            u = x - izq
            lado = -1 if u < 11 and n <= 8 or u <= 5 and n == 9 or u <= 4 and n == 10 else 0
            if u >= 15 and n <= 8 or u >= 16 and n == 9 or u >= 20 and n == 10:
                lado = 1
            if c[3] and lado and not (n == 8 and u == 10):
                cuerpo.putpixel((x, y), N)
                sale.putpixel((x + lado * ABRE, y + BAJA), c)
    for y in range(t, t + 12):   # lo que quede suelto encima de la gorra (una fila de menos de tres píxeles)
        fila = [x for x in range(f.width) if cuerpo.getpixel((x, y))[3]]
        if fila and len(fila) < 3:
            for x in fila:
                cuerpo.putpixel((x, y), N)
    sale.alpha_composite(cuerpo)
    return sale


def cabeza_fija(f, d):   # norte: la gorra y las hachas salían con motas sueltas distintas en cada fotograma: todas, las del 5
    bueno = Image.open(f'{P}correr/{d}/frame_005.png').convert('RGBA')
    alto = lambda i: min(y for y in range(i.height) if sum(1 for x in range(i.width) if i.getpixel((x, y))[3] > 127) >= 4)
    a, b = alto(f), alto(bueno)
    c = bueno.crop((0, b, f.width, b + 15))
    f.paste(Image.new('RGBA', (f.width, a + 15)), (0, 0))
    f.paste(c, (0, a))
    return f


def ojos_de_frente(f):   # de frente, cada ojo son dos píxeles claros seguidos debajo de la visera (ojos() no los reconoce)
    t = f.getbbox()[1]
    for y in range(t + 6, t + 13):
        antes = None
        for x in range(34, 51):
            if min(f.getpixel((x, y))[:3]) > 190:
                f.putpixel((x, y), (122, 40, 205, 255) if antes == x - 1 else (190, 110, 255, 255))
                antes = x
    return f


def hachas_abajo_norte(f):   # norte: iban a la altura de la gorra; bajan, por detrás de los hombros
    t = f.getbbox()[1]
    cuerpo, sale = f.copy(), Image.new('RGBA', f.size)
    for y in range(t + 2, t + 13):
        for x in range(f.width):
            fuera = 1 if y > t + 10 else 0   # (ahí abajo, el borde del cuello es suyo)
            if f.getpixel((x, y))[3] and (x <= 35 - fuera or x >= 50 + fuera):
                cuerpo.putpixel((x, y), N)
                sale.putpixel((x, y + BAJA_NORTE), f.getpixel((x, y)))
    sale.alpha_composite(cuerpo)
    return sale


def abre(anim, d, k):
    f = limpio(Image.open(f'{P}{anim}/{d}/frame_{k:03d}.png').convert('RGBA'))
    if (anim, d) == ('correr', 'north-east'):
        f = hachas_abajo(f)
    if (anim, d) == ('correr', 'north'):
        f = hachas_abajo_norte(limpio(cabeza_fija(f, d)))
    return ojos_de_frente(f) if d == 'south' else ojos(f, d)


def muestra(anim, ruta):   # las cinco direcciones a la vez, para enseñarlas
    tomas = [[Image.open(f'{L}{anim}/{d}/{n}').convert('RGBA') for n in sorted(os.listdir(f'{L}{anim}/{d}'))] for d in DIRS]
    fotos = []
    for t in range(48):   # cada una a su paso: el ciclo entero dura lo mismo en todas
        m = Image.new('RGB', (1250, 310), (92, 82, 76))
        for n, fs in enumerate(tomas):
            b = fs[int(t % 12 / 12 * len(fs))].crop((17, 12, 67, 74)).resize((250, 310), 0)
            m.paste(b, (n * 250, 0), b)
        fotos.append(m)
    fotos[0].save(ruta, save_all=True, append_images=fotos[1:12], duration=55, loop=0)


if __name__ == '__main__':
    for anim in ('correr',):
        shutil.rmtree(L + anim, ignore_errors=True)
        for d in DIRS:
            oeste = d.replace('east', 'west') if 'east' in d else ''
            for q in filter(None, (d, oeste)):
                os.makedirs(f'{L}{anim}/{q}')
            for n, k in enumerate(ORDEN[anim, d]):
                f = abre(anim, d, k)
                f.save(f'{L}{anim}/{d}/frame_{n:03d}.png')
                if oeste:
                    f.transpose(Image.FLIP_LEFT_RIGHT).save(f'{L}{anim}/{oeste}/frame_{n:03d}.png')
        muestra(anim, f'capturas/cazador-{anim}.gif')
    print('hecho:', L)

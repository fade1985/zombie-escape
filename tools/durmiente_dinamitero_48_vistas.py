"""Las 8 vistas del dinamitero a 48 px (1 ene 2027): quieto (giros/b → giros/final, lienzo de 64) y con la gabardina abierta y el núcleo de mutágeno
(giros/ab3 de cara y de lado, giros/ab1 de espaldas → giros/final-abierto, lienzo de 80). Los ojos, en blanco para animarlo.
Uso, desde la carpeta del proyecto: py tools/durmiente_dinamitero_48_vistas.py"""
import colorsys
import os
from PIL import Image
from durmiente_dinamitero_48_frente import TONOS

D = 'assets/sources/durmiente-dinamitero-48/giros/'
DIRS = ['south', 'south-east', 'east', 'north-east', 'north', 'north-west', 'west', 'south-west']
BLANCO, PIEL, SOMBRA = (255, 255, 255, 255), (112, 153, 93, 255), (66, 92, 52, 255)
CERRADO = {'east': {(35, 12): PIEL, (37, 12): BLANCO, (38, 12): BLANCO}, 'west': {(28, 12): PIEL, (25, 12): BLANCO, (26, 12): BLANCO},
           'north-east': {(37, 10): SOMBRA}, 'north-west': {(25, 10): SOMBRA, (25, 11): PIEL, (25, 12): SOMBRA, (26, 12): SOMBRA}}   # (de perfil, un solo ojo; de espaldas, ninguno)
ABIERTO = {'east': {(45, 25): BLANCO, (46, 25): BLANCO, (45, 24): PIEL}, 'west': {(33, 25): BLANCO, (34, 25): BLANCO}}


def tela(i):   # la gabardina abierta salía más azul: los mismos grises que cerrada
    p = i.load()
    rampa = TONOS['carbon']
    for y in range(i.height):
        for x in range(i.width):
            c = p[x, y]
            h, s, v = colorsys.rgb_to_hsv(*(q / 255 for q in c[:3]))
            if c[3] and 0.085 < v < 0.4 and s < 0.4 and (200 < h * 360 < 285 or s < 0.1):
                l = sum(c[:3]) / 3 * 1.1
                p[x, y] = min(rampa, key=lambda r: abs(sum(r) / 3 - l)) + (255,)
    return i


def main():
    for final, toma, retoques in (('final', lambda d: 'b', CERRADO), ('final-abierto', lambda d: 'ab1' if d.startswith('north') else 'ab3', ABIERTO)):
        os.makedirs(D + final, exist_ok=True)
        for d in DIRS:
            i = Image.open(f'{D}{toma(d)}/{d}.png').convert('RGBA')
            if (final, d) == ('final', 'south'):   # de frente, el dibujo de partida, con los ojos en blanco
                i = Image.open(D + '../oscuro-carbon.png').convert('RGBA')
                for x in (29, 30, 33, 34):
                    i.putpixel((x, 12), BLANCO)
            for q, c in retoques.get(d, {}).items():
                i.putpixel(q, c)
            if final == 'final-abierto':
                tela(i)
            o = Image.new('RGBA', i.size)
            o.paste(i, (0, (62 if i.width == 64 else 76) - i.getbbox()[3]))   # todos pisan en la misma fila
            o.save(f'{D}{final}/{d}.png')


if __name__ == '__main__':
    main()

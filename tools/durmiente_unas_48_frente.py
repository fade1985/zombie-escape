# La de las uñas a 48 px, de frente (1 ene, el dueño: la K07, «con más pecho para que se note que es una mujer»): el busto y la cintura, a mano, sobre
# manos-K07.png. Dos versiones: frente-1 (normal) y frente-2 (un píxel más ancho). Receta entera en textos-pixellab.txt
from PIL import Image

D = 'assets/sources/durmiente-unas-48/'
C = {'A': (5, 2, 1), 'B': (25, 26, 24), 'L': (206, 200, 168), 'H': (224, 219, 190), 'M': (192, 183, 152), 'N': (166, 162, 136),
     'R': (141, 131, 107), 'S': (104, 96, 78), 'T': (92, 16, 10), '.': None}
# desde qué x empieza cada fila; un espacio deja lo que hay
FILAS = {
    1: {33: (28, 'MLLLLLLM'), 34: (27, 'NLLLLLLLLN'), 35: (25, 'ANLHHLNLHHLLNA'),
        36: (25, 'ANHHLLNLHHLLNA'), 37: (25, 'ARLLLLRLLLLMRA'), 38: (25, '.ARMLMSRMLMRA.'), 39: (25, '..ARSSNLSSRA..'),
        40: (25, '..ANLLLLLTRA..'), 41: (25, '.ARLLLLLLTTRA.'), 42: (25, 'ARLLLLLLLLTLRA')},
    2: {33: (28, 'MLLLLLLM'), 34: (26, 'ANLLLLLLLLNA'), 35: (24, 'ANLHHLLNLHHLLLNA'),
        36: (24, 'ANHHHLLNLHHHLLNA'), 37: (24, 'ARLLLLLRLLLLLMRA'), 38: (24, 'ARMLLLMSRMLLLMRA'), 39: (24, '.AARMMRSSRMMRAA.'),
        40: (24, '...ARSSNNSSRA...'), 41: (24, '..ARLLLLLLTTRA..'), 42: (24, '.ARLLLLLLLLTLRA.')},
}

if __name__ == '__main__':
    for v, filas in FILAS.items():
        i = Image.open(D + 'manos-K07.png').convert('RGBA')
        for y, (x0, l) in filas.items():
            assert y < 35 or 2 * x0 + len(l) == 64, (v, y, len(l))   # (centrada, como el resto del cuerpo)
            for k, c in enumerate(l):
                i.putpixel((x0 + k, y), (*C[c], 255) if C[c] else (0, 0, 0, 0))
        # el brazo izquierdo tenía una raya negra bajo el hombro que lo partía (el dueño): de la manga al codo, el derecho en espejo
        borde = 24 if v == 1 else 23
        for y in range(33, 40):
            for x in range(17, borde + 1):
                i.putpixel((x, y), i.getpixel((63 - x, y)))
        i.save(f'{D}frente-{v}.png')

"""Las 8 vistas del corredor a 48 px, quieto: escoge de los giros de PixelLab y los repasa (giros/ → giros/final/).
Los perfiles, del giro b (se le ven el pelo y la oreja); lo demás, del c (en el b le asomaba la oreja del lado de allá)."""
import os
from PIL import Image
D = 'assets/sources/durmiente-corredor-48/'
DE = {'south': 'c', 'south-east': 'c', 'east': 'b', 'north-east': 'c', 'north': 'c', 'north-west': 'c', 'west': 'b', 'south-west': 'c'}
PELO, PELO_OSCURO, NADA = (62, 44, 34, 255), (40, 28, 24, 255), (0, 0, 0, 0)
# el pelo que falta bajo la gorra y los píxeles sueltos
RETOQUES = {'south-east': {(26, 12): PELO},
            'south-west': {(29, 12): PELO, (29, 13): PELO, (29, 14): PELO_OSCURO, (33, 12): NADA, (32, 15): NADA}}


def main():
    os.makedirs(D + 'giros/final', exist_ok=True)
    for d, g in DE.items():
        i = Image.open(f'{D}giros/{g}/{d}.png').convert('RGBA')
        if d in ('east', 'west'):   # una fila menos de pantalón: pisaba un píxel más abajo que las demás
            i.paste(i.crop((0, 43, 56, 56)), (0, 42))
            i.paste(NADA, (0, 55, 56, 56))
        for q, c in RETOQUES.get(d, {}).items():
            i.putpixel(q, c)
        i.save(f'{D}giros/final/{d}.png')


if __name__ == '__main__':
    main()

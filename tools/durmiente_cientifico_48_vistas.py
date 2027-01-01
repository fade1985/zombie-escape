"""El científico a 48 px: sus 8 vistas limpias (1 ene 2027), de rotate_image (giros/2, seed 602) a giros/final (ojos morados) y a
giros/blancos (ojos blancos, para animar en PixelLab), en lienzo de 80. Las de la izquierda, en espejo de las de la derecha.
Se repasan el ojo de perfil (salía en forma de aro), los verdes chillones, las manchas marrones del codo y los brillos del pelo."""
import os
from PIL import Image
D = 'assets/sources/durmiente-cientifico-48/'
NEGRO, PIEL, BATA, PELO = (5, 5, 5), (127, 156, 81), (214, 215, 213), (95, 63, 40)
CLARO, OSCURO, BLANCO = (190, 110, 255), (122, 40, 205), (235, 235, 240)
OJOS = {'south': [(37, 31, CLARO), (38, 31, OSCURO), (41, 31, CLARO), (42, 31, OSCURO)],
        'south-east': [(40, 31, CLARO), (41, 31, OSCURO), (44, 31, CLARO), (45, 31, OSCURO)],
        'east': [(43, 31, OSCURO), (44, 31, CLARO)]}
RETOQUES = {'south': [(43, 43, BATA), (43, 44, BATA)],
            'east': [(42, 29, PIEL), (43, 29, PIEL), (42, 30, NEGRO), (43, 30, NEGRO), (44, 30, NEGRO), (45, 30, PIEL),
                     (42, 31, (7, 16, 36)), (45, 31, PIEL), (43, 32, PIEL), (34, 46, NEGRO), (34, 47, NEGRO)],
            'north-east': [(39, 62, NEGRO)]}


def main():
    for c in ('final', 'blancos'):
        os.makedirs(f'{D}giros/{c}', exist_ok=True)
    for d in ('south', 'south-east', 'east', 'north-east', 'north'):
        i = Image.open(f'{D}giros/2/{d}.png').convert('RGBA')
        p = i.load()
        for y in range(80):
            for x in range(80):
                r, v, a, t = p[x, y]
                if t < 128:
                    p[x, y] = (0, 0, 0, 0)
                    continue
                if v > 140 and v - a > 75:             # verdes chillones: a los de la piel de frente
                    r, v, a = (159, 177, 116) if v > 165 else PIEL
                elif y < 30 and r > 115 and r - a > 45 and r > v + 15:   # brillos sueltos del pelo
                    r, v, a = PELO
                elif 42 <= y <= 48 and r >= v and r > a + 18 and d != 'south' and (d != 'south-east' or x < 38):   # manchas del codo
                    r, v, a = BATA
                p[x, y] = (r, v, a, 255)
        for x, y, c in RETOQUES.get(d, ()):
            p[x, y] = c + (255,)
        for carpeta in ('blancos', 'final'):
            for x, y, c in OJOS.get(d, ()):
                p[x, y] = (c if carpeta == 'final' else BLANCO) + (255,)
            i.save(f'{D}giros/{carpeta}/{d}.png')
            if d not in ('south', 'north'):
                i.transpose(Image.Transpose.FLIP_LEFT_RIGHT).save(f'{D}giros/{carpeta}/{d.replace("east", "west")}.png')


if __name__ == '__main__':
    main()

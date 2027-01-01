"""El policía a 48 px, caído de espaldas a nosotros (la cabeza delante): cuerpo-a-tamano/v3.png → n.png. El cuerpo es el del militar
vestido de policía en PixelLab; aquí se le ponen la corbata, la placa en su lado, la hebilla y el brillo de la gorra, y se
quitan los píxeles claros sueltos. El de frente (s.png) es el v2 tal cual."""
from PIL import Image
T = 'assets/sources/durmiente-policia-48/cuerpo-a-tamano/'


def main():
    Image.open(T + 'v2.png').convert('RGBA').save(T + 's.png')
    i = Image.open(T + 'v3.png').convert('RGBA')
    p = i.load()
    for x, y in ((25, 50), (46, 50), (46, 51), (25, 51)):
        p[x, y] = (6, 6, 12, 255)
    for y in range(51, 57):
        p[35, y] = p[36, y] = (28, 28, 28, 255) if y > 51 else (14, 13, 12, 255)
    p[35, 50] = p[36, 50] = (214, 219, 226, 255)
    for x, y, c in ((29, 54, (203, 170, 84)), (30, 54, (232, 184, 72)), (29, 55, (232, 184, 72)), (30, 55, (203, 170, 84))):
        p[x, y] = c + (255,)
    for y in range(60, 66):   # la gorra vista por arriba, con el azul claro que tiene de espaldas
        for x in range(30, 43):
            if p[x, y][:3] in ((34, 46, 73), (37, 49, 77)):
                p[x, y] = (50, 67, 97, 255) if x + 2 * y < 163 else (43, 57, 83, 255)
    i.save(T + 'n.png')


if __name__ == '__main__':
    main()

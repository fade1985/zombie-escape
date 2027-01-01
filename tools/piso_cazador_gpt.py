"""Las paredes y los suelos del piso del cazador (1 ene 2027, el dueño), de GPT (assets/sources/cazador-gpt/), reducidos mezclando
colores, como los muebles (tools/muebles_gpt.py). mapa.gd los usa por ESTILO_FIJO ("<uso>-cazador").
El salón de trofeos, bloques de piedra caliza y tarima de roble envejecido; el dormitorio, piedra oscura y tarima color miel. El
rodapié, en los dos, de nogal.

  py tools/piso_cazador_gpt.py   → assets/sprites/pared-, techo- y suelo-<uso>-cazador.png (y sus .json)
Después, importar en Godot (--headless --path . --import).
"""
import json
from PIL import Image, ImageChops, ImageFilter

FUENTES = 'assets/sources/cazador-gpt/'
CARPETA = 'assets/sprites/'


def guardar(im, nombre):
    im.save(CARPETA + nombre + '.png')
    with open(CARPETA + nombre + '.json', 'w', encoding='utf-8', newline='\n') as f:
        json.dump({"cell": list(im.size), "pivot": [0, 0], "scale": 1,
                   "anims": {"idle": {"fps": 1, "dirs": {"south": {"row": 0, "frames": 1}}}}}, f, indent=2)
        f.write('\n')
    print(nombre, im.size)


def reducir(im, ancho, alto, a_lo_hondo):
    """Con la imagen repetida alrededor antes de reducir, para que no quede costura (a_lo_hondo: también arriba y abajo)"""
    w, h = im.size
    n = 3 if a_lo_hondo else 1
    grande = Image.new('RGB', (w * 3, h * n))
    for i in range(3):
        for j in range(n):
            grande.paste(im, (i * w, j * h))
    y = alto if a_lo_hondo else 0
    return grande.resize((ancho * 3, alto * n), Image.LANCZOS).crop((ancho, y, ancho * 2, y + alto))


def pared(uso, origen, ancho, desde=0, juntas=False):
    """La cara de la pared, 48 de alto. Se repite seguida, sin espejo: las piedras del borde empalman y en espejo se notaba.
    "desde": se quita lo de arriba de la imagen, para que las piedras salgan más grandes; "juntas": las engorda antes de reducir,
    si son más finas que un píxel, para que no se pierdan"""
    im = Image.open(FUENTES + origen).convert('RGB')
    im = im.crop((0, desde, im.width, im.height))
    if juntas:
        im = im.filter(ImageFilter.MinFilter(3))
    tira = reducir(im, ancho, 48, False)
    medio = tira.crop((0, 0, ancho, 42)).resize((1, 1), Image.BOX).getpixel((0, 0))
    for x in range(ancho):   # la última fila, más oscura, donde la pared se junta con el suelo
        tira.putpixel((x, 47), tuple(int(v * 0.72) for v in tira.getpixel((x, 47))))
    guardar(tira, 'pared-%s-cazador' % uso)
    # el borde de arriba: el color medio de la pared (sin el rodapié), algo más claro arriba
    techo = Image.new('RGB', (ancho, 6))
    for y, k in enumerate((1.12, 1.08, 1.04, 1.0, 0.97, 0.9)):
        techo.paste(tuple(min(255, int(v * k)) for v in medio), (0, y, ancho, y + 1))
    guardar(techo, 'techo-%s-cazador' % uso)


def suelo(uso, origen, lado, corrido=0):
    """El trozo que se repite. "corrido": lo que se baja la imagen para que la línea entre tablas caiga en un píxel justo"""
    im = ImageChops.offset(Image.open(FUENTES + origen).convert('RGB'), corrido, corrido)
    guardar(reducir(im, lado, lado, True), 'suelo-%s-cazador' % uso)


if __name__ == '__main__':
    pared('salon', 'salon-pared-gpt.webp', 72)
    suelo('salon', 'salon-suelo-gpt.webp', 128, 4)
    # el dormitorio: piedra oscura de varios tonos y tarima de roble color miel
    pared('dormitorio', 'dormitorio-pared-gpt.webp', 128, 233, True)
    suelo('dormitorio', 'dormitorio-suelo-gpt.webp', 128, 4)

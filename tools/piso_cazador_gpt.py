"""Las paredes y los suelos del piso del cazador (1 ene 2027, el dueño), de GPT (assets/sources/cazador-gpt/), reducidos mezclando
colores, como los muebles (tools/muebles_gpt.py). mapa.gd los usa por ESTILO_FIJO ("<uso>-cazador"); el baño y el pasillo, en su rama.
El salón de trofeos, bloques de piedra caliza y tarima de roble envejecido; el dormitorio, piedra oscura y tarima color miel; la
cocina, tablas de pino y losas de pizarra; el baño, piedra redondeada y losas con la junta clara; el
pasillo, cal blanca y tarima de roble claro. El rodapié, en todos, de nogal.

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


def suelo(uso, origen, lado, corrido=0, junta=None, sigue=(), losas=(), filas=(), ultima=0):
    """El trozo que se repite. "corrido": lo que se baja la imagen para que la línea entre tablas caiga en un píxel justo.
    "junta": si las losas de abajo no siguen en las de arriba, el color de la junta que se dibuja en la última fila, menos en
    "sigue" (de qué columna a cuál), donde la losa es la misma a los dos lados.
    "losas": las que se copian enteras encima del corte de la derecha con la izquierda, donde las dos mitades eran de otro color:
    (x, y) de la que se copia y la fila (y) donde va; miden 200 × 100 en la imagen de GPT (197
    sin la junta de la derecha, que ya está).
    "filas": dónde empieza cada fila de tablas (y dónde acaba la última), si no vinieron todas igual de altas: se dejan iguales;
    "ultima": lo que se corre hacia un lado la última, para que su corte no caiga junto al de la primera"""
    im = Image.open(FUENTES + origen).convert('RGB')
    if filas:
        alta = 6 * lado // (len(filas) - 1)
        iguales = Image.new('RGB', (im.width, 6 * lado))
        for i, (de, a) in enumerate(zip(filas, filas[1:])):
            fila = im.crop((0, de, im.width, a)).resize((im.width, alta), Image.LANCZOS)
            if i == len(filas) - 2:
                fila = ImageChops.offset(fila, ultima, 0)
            iguales.paste(fila, (0, i * alta))
        im = iguales
    copias = [(im.crop((x, y, x + 197, y + 100)), fila) for x, y, fila in losas]
    for losa, fila in copias:
        im.paste(losa, (im.width - 100, fila))
        im.paste(losa, (-100, fila))
    im = ImageChops.offset(im, corrido, corrido)
    im = reducir(im, lado, lado, True)
    if junta:
        for x in range(lado):
            if sigue and sigue[0] <= x < sigue[1]:   # (sin el canto claro de arriba, que partiría la losa)
                for y, de in ((0, 2), (1, 2), (lado - 1, 3)):
                    im.putpixel((x, y), im.getpixel((x, de)))
            else:
                im.putpixel((x, lado - 1), junta)
    guardar(im, 'suelo-%s-cazador' % uso)


if __name__ == '__main__':
    pared('salon', 'salon-pared-gpt.webp', 72)
    suelo('salon', 'salon-suelo-gpt.webp', 128, 4)
    # el dormitorio: piedra oscura de varios tonos y tarima de roble color miel
    pared('dormitorio', 'dormitorio-pared-gpt.webp', 128, 233, True)
    suelo('dormitorio', 'dormitorio-suelo-gpt.webp', 128, 4)
    # la cocina: cinco tablas anchas de pino y losas de pizarra
    pared('cocina', 'cocina-pared-gpt.webp', 72)
    suelo('cocina', 'cocina-suelo-gpt.webp', 128, 0, (72, 60, 46), (57, 85))
    # el baño: piedras redondeadas de río y losas iguales con la junta clara
    pared('bano', 'bano-pared-gpt.webp', 72)
    suelo('bano', 'bano-suelo-gpt.webp', 128, 1, losas=((200, 400, 300), (0, 200, 500)))
    # el pasillo: pared encalada, con el rodapié más alto, y 16 filas de tablas estrechas de roble claro
    pared('pasillopiso', 'pasillo-pared-gpt.webp', 72)
    suelo('pasillopiso', 'pasillo-suelo-gpt.webp', 128, ultima=310,
          filas=(3, 51, 99, 147, 195, 243, 291, 339, 387, 435, 483, 531, 578, 626, 674, 721, 766))

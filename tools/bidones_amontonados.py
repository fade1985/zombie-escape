# Los bidones azules amontonados de la sala de residuos del laboratorio de la torre (16 dic, el dueño: «más bidones, unos
# delante de otros», y luego «de manera uniforme», como en su foto assets/sources/laboratorio-gpt/referencias/residuos-bidones.jpg):
# un solo mueble hecho con el bidón de GPT ya reducido (assets/sprites/mueble-labrbidon.png, de tools/muebles_gpt.py labrbidon),
# en filas iguales, uno al lado del otro, y cada fila un poco más arriba que la de delante y movida medio bidón (al tresbolillo,
# para que asomen las tapas de atrás entre las de delante); las de atrás, algo más oscuras.
# Sale assets/sprites/mueble-labrbidones.png (catalogo.gd: "labrbidones").
#   py tools/bidones_amontonados.py
import os

from PIL import Image

RAIZ = os.path.join(os.path.dirname(__file__), "..")
BIDON = os.path.join(RAIZ, "assets", "sprites", "mueble-labrbidon.png")
SALIDA = os.path.join(RAIZ, "assets", "sprites", "mueble-labrbidones.png")
COLUMNAS = 3         # bidones en cada fila
FILAS = 3            # filas, de atrás adelante
PASO = 16            # de un bidón al de al lado, en píxeles (miden 17: se tocan)
FILA = 9             # lo que sube cada fila sobre la de delante (lo que asoma de su tapa)
MEDIO = 8            # lo que se mueve a un lado cada fila sí y otra no (medio bidón; esas filas, con uno menos)
OSCURO = [0.72, 0.86, 1.0]   # lo oscura que va cada fila, de atrás adelante


def oscurecer(im, k):
    r, g, b, a = im.split()
    return Image.merge("RGBA", [c.point(lambda v: int(v * k)) for c in (r, g, b)] + [a])


def main():
    bidon = Image.open(BIDON).convert("RGBA")
    w, h = bidon.size
    lienzo = Image.new("RGBA", (PASO * (COLUMNAS - 1) + w, h + FILA * (FILAS - 1)), (0, 0, 0, 0))
    for f in range(FILAS):
        uno = oscurecer(bidon, OSCURO[f])
        movida = (FILAS - 1 - f) % 2 == 1   # (las filas movidas, con uno menos: el montón queda igual por los dos lados)
        for c in range(COLUMNAS - 1 if movida else COLUMNAS):
            lienzo.alpha_composite(uno, (PASO * c + (MEDIO if movida else 0), FILA * f))
    lienzo.save(SALIDA)
    print("%s: %dx%d" % (os.path.relpath(SALIDA, RAIZ), *lienzo.size))


if __name__ == "__main__":
    main()

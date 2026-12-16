# Los bidones azules amontonados de la sala de residuos del laboratorio de la torre (16 dic, el dueño: «más bidones, unos
# delante de otros»): un solo mueble hecho con el bidón de GPT ya reducido (assets/sprites/mueble-labrbidon.png, de
# tools/muebles_gpt.py labrbidon), tres atrás, un poco más oscuros, y dos delante, en los huecos de los de atrás.
# Sale assets/sprites/mueble-labrbidones.png (catalogo.gd: "labrbidones").
#   py tools/bidones_amontonados.py
import os

from PIL import Image

RAIZ = os.path.join(os.path.dirname(__file__), "..")
BIDON = os.path.join(RAIZ, "assets", "sprites", "mueble-labrbidon.png")
SALIDA = os.path.join(RAIZ, "assets", "sprites", "mueble-labrbidones.png")
PASO = 15            # de un bidón al de al lado, en píxeles (miden 17: se tocan, montados un poco)
ADELANTE = 10        # lo que bajan los de delante (están más cerca: su pie, más abajo)
OSCURO = 0.8         # los de atrás, algo más oscuros, para que se vea que están detrás


def oscurecer(im, k):
    r, g, b, a = im.split()
    return Image.merge("RGBA", [c.point(lambda v: int(v * k)) for c in (r, g, b)] + [a])


def main():
    bidon = Image.open(BIDON).convert("RGBA")
    w, h = bidon.size
    atras = oscurecer(bidon, OSCURO)
    lienzo = Image.new("RGBA", (PASO * 2 + w, h + ADELANTE), (0, 0, 0, 0))
    for i in range(3):
        lienzo.alpha_composite(atras, (PASO * i, 0))
    for i in range(2):
        lienzo.alpha_composite(bidon, (PASO // 2 + PASO * i, ADELANTE))
    lienzo.save(SALIDA)
    print("%s: %dx%d" % (os.path.relpath(SALIDA, RAIZ), *lienzo.size))


if __name__ == "__main__":
    main()

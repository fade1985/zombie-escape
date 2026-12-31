# Las referencias de un superviviente para PixelLab (1 dic, el técnico): sus 5 vistas de GPT
# (assets/sources/superviviente-<id>-gpt/personaje.webp, en fila sobre negro puro), sin el fondo y reducidas a un
# lienzo cuadrado como el del durmiente de las uñas (tools/unas_referencia.py): los pies en la penúltima fila, en medio,
# y la vista de frente de unos 153 píxeles de alto en el de 160. Las cinco con la MISMA escala (la de la de frente),
# para que PixelLab no lo encoja al girar. Se reducen mezclando colores como los muebles (LANCZOS premultiplicado).
# A PixelLab va la de frente como referencia (south) y las otras cuatro como sus direcciones (direction_images): así
# solo dibuja las tres del oeste, que en el juego salen en espejo.
# Uso: py tools/superviviente_referencia.py tecnico 160
#      py tools/superviviente_referencia.py assets/sources/tropa-elite-gpt/ 160   (otro que no es superviviente: su carpeta)
#      (salen referencia-160-south.png, -south-east, -east, -north-east y -north en la carpeta de GPT)
import sys
from PIL import Image
import numpy as np

sys.argv, args = sys.argv[:1], sys.argv[1:]
import zombi_gpt   # (sin_fondo y separar; su FONDO, el gris hasta el que es fondo)

QUIEN = args[0] if args else "tecnico"
LADO = int(args[1]) if len(args) > 1 else 160
CARPETA = QUIEN if QUIEN.endswith("/") else f"assets/sources/superviviente-{QUIEN}-gpt/"   # (o una carpeta: las tropas de élite)
PIES = LADO - 2                    # la fila de los pies
ALTO = round(LADO * 107 / 112)     # lo que mide de alto la de frente (a 160, 153)
VISTAS = ["south", "south-east", "east", "north-east", "north"]
# (el informático joven, la limpiadora y la secretaria, 31 dic: su imagen vino comprimida, con puntitos casi negros alrededor de la figura)
zombi_gpt.FONDO = 9 if QUIEN in ("programador", "limpiadora", "secretaria") or "durmiente-elite" in QUIEN else 2   # (las botas y los guantes negros, como el militar)


def quitar_motas(p):
    """Fuera lo suelto: solo queda la mancha más grande de píxeles que se tocan (también en diagonal)"""
    H, W = p.shape[:2]
    quedan = {(x, y) for y in range(H) for x in range(W) if p[y, x, 3]}
    manchas = []
    while quedan:
        cola, una = [quedan.pop()], []
        while cola:
            x, y = cola.pop()
            una.append((x, y))
            for v in [(x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)]:
                if v in quedan:
                    quedan.remove(v)
                    cola.append(v)
        manchas.append(una)
    for una in sorted(manchas, key=len)[:-1]:
        for x, y in una:
            p[y, x] = 0


im = zombi_gpt.sin_fondo(Image.open(CARPETA + "personaje.webp"))
dibujos = zombi_gpt.separar(im)
assert len(dibujos) == 5, f"hay {len(dibujos)} dibujos en la fila, no 5"
escala = ALTO / dibujos[0][0].height
for vista, (dibujo, _, _) in zip(VISTAS, dibujos):
    ancho, alto = max(1, round(dibujo.width * escala)), max(1, round(dibujo.height * escala))
    peque = dibujo.convert("RGBa").resize((ancho, alto), Image.LANCZOS).convert("RGBA")
    p = np.array(peque)
    p[..., 3] = np.where(p[..., 3] < 110, 0, 255)   # pixel art: cada píxel o está o no está
    if QUIEN in ("programador", "limpiadora", "secretaria") or "durmiente-elite" in QUIEN:
        if vista == "south-east" and QUIEN == "programador" or vista == "south-east" and "durmiente-elite" in QUIEN:   # (el hueco de entre las piernas, que quedaba encerrado en negro: menos el contorno, de 1 píxel)
            negro = (p[..., 3] > 0) & (p[..., :3].max(axis=2) < 14)
            negro[:round(alto * 0.62)] = False
            dentro = negro.copy()
            dentro[:, 1:] &= negro[:, :-1]
            dentro[:, :-1] &= negro[:, 1:]
            p[dentro] = 0
        quitar_motas(p)
    lienzo = Image.new("RGBA", (LADO, LADO), (0, 0, 0, 0))
    lienzo.alpha_composite(Image.fromarray(p, "RGBA"), (LADO // 2 - ancho // 2, PIES - alto))
    lienzo.save(CARPETA + f"referencia-{LADO}-{vista}.png")
    print(vista, dibujo.size, "->", (ancho, alto), "· caja", lienzo.getbbox())

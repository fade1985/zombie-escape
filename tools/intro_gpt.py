# Las imágenes de inicio de la intro de Kling (el guion, en docs/TRAILER.md → «La intro de Kling»), hechas con GPT
# tomando de modelo el fondo del menú. Se reducen «como los muebles» (LANCZOS, como tools/muebles_gpt.py; aquí no hay
# fondo que quitar ni transparencia) a 480x270, el mismo tamaño de píxel que el fondo del menú (480x320), y se vuelven
# a agrandar ×4 sin filtro a 1920x1080, para que Kling las reciba con los píxeles cuadrados y nítidos.
# Las del vídeo 4 salen del fondo del menú (ver abajo).
# Salen dos de cada: <nombre>-480.png (a tamaño de píxel, para mirarla) y <nombre>-kling.png (la que se sube a Kling).
#   py tools/intro_gpt.py
from PIL import Image

CARPETA = "assets/sources/intro-gpt/"
ANCHO, ALTO = 480, 270
ESCALA = 4

IMAGENES = {
    "1-ciudad": CARPETA + "1-ciudad-gpt.webp",
    "2-conserje": CARPETA + "2-conserje-gpt.webp",
    "3-armas": CARPETA + "3-armas-gpt.webp",
}


def a_16_9(im, arriba=None):
    # recorta lo que sobre (arriba y abajo, o a los lados) para que quede en 16:9; «arriba»: cuánto quitar por
    # arriba (si no se dice, lo mismo que por abajo)
    w, h = im.size
    if w * 9 > h * 16:
        nw = h * 16 // 9
        x = (w - nw) // 2
        return im.crop((x, 0, x + nw, h))
    nh = w * 9 // 16
    y = (h - nh) // 2 if arriba is None else arriba
    return im.crop((0, y, w, y + nh))


def guardar(im, nombre):
    peq = im.resize((ANCHO, ALTO), Image.LANCZOS) if im.size != (ANCHO, ALTO) else im
    peq.save(CARPETA + nombre + "-480.png")
    peq.resize((ANCHO * ESCALA, ALTO * ESCALA), Image.NEAREST).save(CARPETA + nombre + "-kling.png")
    print(nombre, "listo")


for nombre, origen in IMAGENES.items():
    guardar(a_16_9(Image.open(origen).convert("RGB")), nombre)

# el vídeo 4 va de un plano abierto al del menú, acercándose despacio (Kling con imagen de inicio y de final):
# - el principio, 4-menu: el fondo del menú ensanchado a 16:9 por GPT (4-menu-ancho-gpt.webp; GPT lo alejó un poco en vez
#   de solo añadir los lados, y por eso vale como plano abierto)
# - el final, 4-menu-final: el propio fondo del menú (480x320, ya a su tamaño de píxel), solo recortado. No cabe todo:
#   la luna empieza en y=13 y los pies de Johnny acaban en y≈295 (284 de alto; en 16:9 caben 270). Se quitan 10 por
#   arriba para que se vea la luna entera; por abajo se cortan las suelas.
guardar(a_16_9(Image.open(CARPETA + "4-menu-ancho-gpt.webp").convert("RGB")), "4-menu")
guardar(a_16_9(Image.open("assets/ui/menu-fondo.png").convert("RGB"), arriba=10), "4-menu-final")

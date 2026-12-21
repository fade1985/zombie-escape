# Las raíces del suelo de la planta madre del invernadero de la torre (peligros/raiz_suelo.gd): púas de raíz, como los
# neumatóforos de los manglares (la foto del dueño: assets/sources/planta-madre-gpt/referencias/raices-suelo.png), que revientan
# el suelo debajo de Johnny. (22 dic, el dueño) rehechas con GPT, como las válvulas, y animadas en PixelLab; nada pintado con código:
#   - los dibujos, de GPT (textos en assets/sources/planta-madre-gpt/texto-gpt.txt): las raíces fuera (raices-suelo-gpt.webp) y el
#     suelo de antes de salir, solo agrietado (raices-suelo-grietas-gpt.webp), reducidos con tools/muebles_gpt.py (raices_suelo y
#     raices_suelo_grietas, el mismo recorte) a 44 × 56 en un lienzo de 64 × 64
#   - la salida (pixellab/raices-suelo-gpt/salir-f): animate_image del suelo agrietado a las raíces fuera (el último, fijado), «las
#     púas revientan el suelo mientras suben y empujan los trozos hacia fuera»: así el suelo se rompe a la vez que salen (el dueño:
#     nada de abrirse el suelo y luego salir) y las piedras solo se abren, nunca vuelven hacia la raíz
#   - el hundimiento (pixellab/raices-suelo-gpt/hundirse-d): animate_image desde las raíces fuera, «solo se mueven las púas, que se
#     hunden; los trozos de suelo no se mueven», hasta el agujero
#   (Otros intentos, en la misma carpeta: hundirse-a/b/c, salir-e. Las primeras raíces, enteras de PixelLab, en pixellab/raices-suelo)
# Sale una hoja de 64 × 64 con 33 fotogramas en fila: la salida (0, el suelo agrietado, a 16, las raíces fuera) y el hundimiento
# (17 a 32, el agujero): assets/sprites/planta-madre-raices-suelo.png
#   py tools/raices_suelo.py   (y luego Godot --headless --path . --import)
from PIL import Image

CARPETA = "assets/sources/planta-madre-gpt/pixellab/raices-suelo-gpt/"
ORIGEN = [CARPETA + "salir-f/%d.png" % i for i in range(17)] + [CARPETA + "hundirse-d/%d.png" % i for i in range(1, 17)]
HOJA = "assets/sprites/planta-madre-raices-suelo.png"
LADO = 64

hoja = Image.new("RGBA", (LADO * len(ORIGEN), LADO), (0, 0, 0, 0))
for i, ruta in enumerate(ORIGEN):
    im = Image.open(ruta).convert("RGBA")
    assert im.size == (LADO, LADO), (ruta, im.size)
    hoja.paste(im, (i * LADO, 0))
hoja.save(HOJA)
print("Hecha", HOJA, hoja.size, len(ORIGEN), "fotogramas")

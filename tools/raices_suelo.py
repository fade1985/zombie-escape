# Las raíces del suelo de la planta madre del invernadero de la torre (21 dic, el dueño; peligros/raiz_suelo.gd): púas de raíz, como
# los neumatóforos de los manglares (la foto del dueño: assets/sources/planta-madre-gpt/referencias/raices-suelo.png), que revientan
# el suelo debajo de Johnny. Enteras de PixelLab, nada pintado con código:
#   - el dibujo: create_image_pro de 64 × 64 con la foto de referencia y el estilo de la planta madre; de los 16 que salieron, el
#     dueño eligió el 4 (pixellab/raices-suelo/candidatos/4.png)
#   - la animación: animate_image sobre él, «las púas se hunden en el suelo hasta desaparecer» (pixellab/raices-suelo/hundirse-1,
#     0.png...8.png; el 0 es el dibujo). Hacia delante, se hunden; hacia atrás, salen; y el último (solo el suelo reventado) es el
#     aviso. (Se probó también que, al salir, las piedras saltaran lejos —salir-1, piedras-1 y hundirse-2, en lienzos de 96—, pero
#     el dueño se quedó con esta, la primera.)
# Sale una hoja con los 9 fotogramas en fila, de 64 × 64: assets/sprites/planta-madre-raices-suelo.png
#   py tools/raices_suelo.py   (y luego Godot --headless --path . --import)
from PIL import Image

ORIGEN = "assets/sources/planta-madre-gpt/pixellab/raices-suelo/hundirse-1/%d.png"
HOJA = "assets/sprites/planta-madre-raices-suelo.png"
FOTOGRAMAS = 9
LADO = 64

hoja = Image.new("RGBA", (LADO * FOTOGRAMAS, LADO), (0, 0, 0, 0))
for i in range(FOTOGRAMAS):
    im = Image.open(ORIGEN % i).convert("RGBA")
    assert im.size == (LADO, LADO), (i, im.size)
    hoja.paste(im, (i * LADO, 0))
hoja.save(HOJA)
print("Hecha", HOJA, hoja.size)

# El cartel de la puerta de la zona de residuos de Torre Velaria (31 dic): la chapa del cartel del matraz (cartel-matraz.png, de GPT) en rojo,
# con el símbolo de biopeligro, como en la imagen del dueño (assets/sources/residuos-gpt/referencias/8-cartel.png; sin la palabra). En rojo,
# para que no se confunda con el de los especímenes, que es el mismo símbolo sobre amarillo y de donde se copia. Lo cuelga puerta.gd (CARTELES_SALA)
#   py tools/cartel_residuos.py   → assets/sprites/cartel-residuos.png
from PIL import Image

S = "assets/sprites/cartel-"
im = Image.open(S + "biopeligro.png").convert("RGBA")
for y in range(im.height):
    for x in range(im.width):
        r, g, b, a = im.getpixel((x, y))
        k = r / 255   # (lo claro de la chapa pasa a rojo; lo negro se queda)
        if a:
            im.putpixel((x, y), (int(18 + 222 * k), int(14 + 30 * k), int(18 + 42 * k), a))
im.save(S + "residuos.png")
print("cartel-residuos.png", im.size)

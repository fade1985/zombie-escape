# La rueda de combinación de la cámara acorazada de la joyería (1 dic, el dueño; ui/rueda_caja.gd): de GPT, desde una foto suya
# de la rueda de una caja fuerte (assets/sources/rueda-caja-gpt.png, sobre negro puro). Se parte en dos, por el círculo negro
# que rodea las rayitas del dial:
#   - el aro de fuera, con la flechita, que se queda quieto: assets/ui/rueda-aro.png
#   - el dial de dentro (rayitas, números y pomo), que gira: assets/ui/rueda-dial.png
# Las dos, del mismo tamaño y con el mismo centro (el del círculo), para dibujarlas una encima de otra. Se reduce «como los
# muebles» (LANCZOS con el alfa premultiplicado y el borde sin medias tintas, tools/muebles_gpt.py) a LADO píxeles y luego cada
# píxel se hace un cuadrado de PIXEL × PIXEL (como el resto del juego: 2 unidades por píxel), para que el juego la gire suave
# sin perder los cuadrados.
#   py tools/rueda_caja_gpt.py   (y luego Godot --headless --path . --import)
import math
import sys
from collections import deque
from PIL import Image, ImageDraw

ORIGEN = "assets/sources/rueda-caja-gpt.png"
ARO = "assets/ui/rueda-aro.png"
DIAL = "assets/ui/rueda-dial.png"
LADO = 118     # el aro de lado a lado, en píxeles del dibujo (RuedaCaja.RADIO = 118 unidades de radio: 236 unidades, a 2 por píxel)
PIXEL = 2


def quitar_fondo(im):
    """El negro puro que se llega desde el borde, transparente."""
    px = im.load()
    w, h = im.size
    hecho = bytearray(w * h)
    cola = deque([(x, y) for x in range(w) for y in (0, h - 1)] + [(x, y) for y in range(h) for x in (0, w - 1)])
    while cola:
        x, y = cola.popleft()
        if x < 0 or y < 0 or x >= w or y >= h or hecho[y * w + x] or max(px[x, y][:3]) >= 8:
            continue
        hecho[y * w + x] = 1
        px[x, y] = (0, 0, 0, 0)
        cola.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))


def luz(px, x, y):
    r, g, b, a = px[int(x), int(y)]
    return (r + g + b) / 3 if a else 255


def main():
    im = Image.open(ORIGEN).convert("RGBA")
    quitar_fondo(im)
    x0, y0, x1, y1 = im.getbbox()
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    radio = max(x1 - x0, y1 - y0) / 2
    px = im.load()
    # el círculo negro del borde del dial: lo más oscuro, de media en todas las direcciones, entre el 65 % y el 95 % del radio
    # (se salta la parte de arriba, donde está la flechita)
    angulos = [a for a in range(0, 360, 3) if not 240 <= a <= 300]
    def media(r):
        return sum(luz(px, cx + r * math.cos(math.radians(a)), cy + r * math.sin(math.radians(a))) for a in angulos) / len(angulos)
    perfil = {r: media(r) for r in range(int(radio * 0.65), int(radio * 0.95))}
    r_linea = min(perfil, key=perfil.get)
    fuera = media(radio * 0.92)
    corte = r_linea
    while corte < radio * 0.95 and perfil.get(corte, 255) < (perfil[r_linea] + fuera) / 2:
        corte += 1
    corte += 1
    print(f"centro ({cx:.0f}, {cy:.0f}), radio {radio:.0f}, el círculo del dial a {r_linea} (corte a {corte}: {corte / radio:.3f} del radio)")
    caja = (round(cx - radio), round(cy - radio), round(cx + radio), round(cy + radio))
    cuadro = im.crop(caja)
    lado = cuadro.size[0]
    # las dos máscaras, la una justo lo que le falta a la otra (al girar el dial no queda ningún hueco)
    escala = 4
    grande = Image.new("L", (lado * escala, lado * escala), 0)
    c = lado * escala / 2
    ImageDraw.Draw(grande).ellipse((c - corte * escala, c - corte * escala, c + corte * escala, c + corte * escala), fill=255)
    dentro = grande.resize((lado, lado), Image.LANCZOS)
    for destino, mascara in ((DIAL, dentro), (ARO, dentro.point(lambda v: 255 - v))):
        pieza = cuadro.copy()
        # el alfa: la máscara donde hay dibujo (lo que era fondo sigue transparente)
        pieza.putalpha(Image.composite(mascara, Image.new("L", pieza.size, 0), pieza.split()[3]))
        salida = pieza.convert("RGBa").resize((LADO, LADO), Image.LANCZOS).convert("RGBA")
        salida.putalpha(salida.split()[3].point(lambda v: 255 if v > 110 else 0))
        salida = salida.resize((LADO * PIXEL, LADO * PIXEL), Image.NEAREST)
        salida.save(destino)
        print(f"{destino}: {salida.size[0]}x{salida.size[1]}")


if __name__ == "__main__":
    main()

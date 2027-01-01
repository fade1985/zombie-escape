"""La niebla del cazador invisible: difumina el dibujo de PixelLab (que lo da con colores sólidos). Los bordes de las cintas y las puntas,
más transparentes, en ocho pasos. Lo tenue que se ve en total se pone en el juego. Textos, en textos-pixellab.txt de su carpeta.
  py tools/niebla_cazador.py  ->  assets/sprites/niebla-cazador.png (4 × 2 casillas de 96: se repite cada 8 fotogramas)"""
from PIL import Image
D = 'assets/sources/durmiente-cazador-48/niebla/'
BORDE = {1: 0.35, 2: 0.65, 3: 0.85, 4: 1.0}   # lo opaco, según los píxeles que haya hasta el borde de la cinta


def suave(n, caja):
    """caja: la del dibujo quieto, para que las puntas se difuminen igual en todos los fotogramas."""
    (w, h), a, s = n.size, n.getchannel('A').load(), n.copy()

    def borde(x, y):
        for r in (1, 2, 3):
            if any(not (0 <= x + i < w and 0 <= y + j < h and a[x + i, y + j])
                   for i in range(-r, r + 1) for j in range(-r, r + 1) if abs(i) + abs(j) <= r):
                return r
        return 4
    for y in range(h):
        for x in range(w):
            if a[x, y]:
                t = min(1.0, max(0.0, (y - caja[1]) / (caja[3] - caja[1])))   # 0 arriba, 1 abajo
                k = BORDE[borde(x, y)] * min(1, 0.15 + t / 0.45) * min(1, 0.3 + (1 - t) / 0.2)
                s.putpixel((x, y), n.getpixel((x, y))[:3] + (round(k * 8) * 255 // 8,))
    return s


if __name__ == '__main__':
    quieta = Image.open(D + 'niebla.png').convert('RGBA')
    hoja = Image.new('RGBA', (4 * 96, 2 * 96))
    for k in range(8):   # (PixelLab dio 16, pero el octavo ya es igual que el primero)
        hoja.paste(suave(Image.open(f'{D}mueve/frame_{k:03d}.png').convert('RGBA'), quieta.getbbox()), (k % 4 * 96, k // 4 * 96))
    hoja.save('assets/sprites/niebla-cazador.png', optimize=True)

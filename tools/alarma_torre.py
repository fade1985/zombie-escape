# La sirena de la alarma de Torre Velaria (19 dic, el dueño; antes, dos pitidos hechos en sonido.gd). Se hace aquí, con numpy: una
# bocina eléctrica con el eco de un edificio grande. Cada toque dura lo que está encendida la luz roja de la pared
# (neon_torre.gd, ALARMA_CICLO: 1,2 s, la mitad encendida), y el bucle son dos toques, con el eco dando la vuelta: no se nota el corte.
#   py tools/alarma_torre.py            → assets/sonidos/alarma-torre.ogg (la elegida) y las tres en capturas/alarmas/ para oírlas
# Necesita ffmpeg. Se oye con Sonido.alarma_torre (sonido.gd). Las cuatro tomas que se pidieron a PixelLab están en su web
# (assets/pixellab.json, «alarma-torre»): ese día su servidor de descargas no respondía
import os
import subprocess
import wave
import numpy as np

R = 44100
CICLO = 1.2
TOQUES = 2
ELEGIDA = "bocina"
N = int(R * CICLO * TOQUES)
t = np.arange(N) / R
dado = np.random.default_rng(14)


def sierra(fase, armonicos=24):
    return sum(np.sin(2 * np.pi * fase * k) / k for k in range(1, armonicos + 1)) * 0.6


def toque(dura, sube=0.02, baja=0.05):   # el volumen de cada toque, dentro de su ciclo
    u = t % CICLO
    return np.clip(u / sube, 0, 1) * np.clip((dura - u) / baja, 0, 1)


def filtro(x, bajo, alto):   # (circular: el bucle sigue cerrando)
    f = np.fft.rfftfreq(N, 1 / R)
    g = 1 / np.sqrt(1 + (f / alto) ** 4) * (f / bajo) ** 2 / np.sqrt(1 + (f / bajo) ** 4)
    return np.fft.irfft(np.fft.rfft(x) * g, N)


def eco(x, cuanto, largo=1.3):   # un pasillo largo: un primer rebote y una cola que se apaga; distinta en cada oído
    salen = []
    for lado in range(2):
        cola = dado.normal(size=N) * np.exp(-t * 6.9 / largo) * np.clip(t / 0.02, 0, 1)
        cola = filtro(cola, 200, 2600)
        cola /= np.sqrt((cola ** 2).sum())
        for cuando, fuerza in ((0.071 + 0.009 * lado, 0.35), (0.143 - 0.011 * lado, 0.22)):
            cola[int(cuando * R)] += fuerza
        salen.append(x + cuanto * np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(cola), N))
    return np.stack(salen, 1)


def bocina():   # grave y áspera, de instalación secreta: tres notas a la vez, algo desafinadas
    u = t % CICLO
    cae = 1 - 0.05 * np.clip((u - 0.5) / 0.12, 0, 1)     # al soltarla, se desinfla un poco
    x = 0
    for hz, v in ((220.0, 1.0), (221.7, 0.7), (277.5, 0.8), (110.0, 0.6)):
        x = x + v * sierra(np.cumsum(hz * cae) / R)
    x = np.tanh(x * 0.9) * (1 + 0.25 * np.sin(2 * np.pi * 27.5 * t))   # el rugido del aparato
    return eco(filtro(x * toque(0.62), 130, 2400), 0.55)


def dos_tonos():   # la de un edificio moderno: un tono alto y otro bajo, limpios
    u = t % CICLO
    hz = np.where(u < CICLO / 2, 784.0, 587.3)
    x = sierra(np.cumsum(hz) / R, 7) + 0.5 * np.sin(2 * np.pi * np.cumsum(hz / 2) / R)
    corte = np.clip(np.minimum(u % 0.6, 0.6 - u % 0.6) / 0.012, 0, 1)
    return eco(filtro(x * corte, 250, 2600), 0.45)


def barrido():   # evacuación: sube una y otra vez
    u = t % CICLO
    hz = 330 * (900 / 330) ** np.clip(u / 1.0, 0, 1)
    x = sierra(np.cumsum(hz) / R, 12) + 0.6 * sierra(np.cumsum(hz * 1.008) / R, 12)
    return eco(filtro(np.tanh(x) * toque(1.05, 0.04, 0.1), 220, 2800), 0.5)


os.makedirs("capturas/alarmas", exist_ok=True)
for hacer in (bocina, dos_tonos, barrido):
    x = hacer()
    x = np.tanh(x / np.sqrt((x ** 2).mean()) * 0.17) * 0.95   # (las tres, igual de fuertes)
    ruta = f"capturas/alarmas/{hacer.__name__}.wav"
    with wave.open(ruta, "wb") as f:
        f.setnchannels(2)
        f.setsampwidth(2)
        f.setframerate(R)
        f.writeframes((x * 32767).astype("<i2").tobytes())
    print(hacer.__name__, "salto del bucle:", round(float(np.abs(x[0] - x[-1]).max()), 4), "el mayor de dentro:",
          round(float(np.abs(np.diff(x, axis=0)).max()), 4))
    if hacer.__name__ == ELEGIDA:
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", ruta, "-c:a", "libvorbis", "-q:a", "5", "assets/sonidos/alarma-torre.ogg"], check=True)

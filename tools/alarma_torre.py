# La alarma de Torre Velaria (19 dic, el dueño): de cuatro tomas de PixelLab (assets/pixellab.json, «alarma-torre») eligió la 4, un
# zumbador con eco de pasillo. Trae seis toques, uno por segundo más o menos: aquí se ponen a un segundo justo, al compás de la luz
# roja de las paredes (neon_torre.gd, ALARMA_CICLO), y así el bucle cierra sin que se note. La oye Sonido.alarma_torre (sonido.gd).
#   py tools/alarma_torre.py     (tools/efectos/pixellab/alarma-torre-4.wav, fuera de git → assets/sonidos/alarma-torre.ogg)
# Necesita ffmpeg. Después, importar
import os
import subprocess
import wave
import numpy as np

ORIGEN = "tools/efectos/pixellab/alarma-torre-4.wav"
SALIDA = "assets/sonidos/alarma-torre.ogg"
CICLO = 1.0      # segundos: lo mismo que ALARMA_CICLO
TOQUES = 6
ANTES = 0.004    # lo que se coge de antes de cada toque
CALLA = 0.03     # el final del eco, hasta cero
FUERZA = 0.11    # lo fuerte que queda (media): como suena agudo, se oye mucho con menos

with wave.open(ORIGEN) as f:
    r = f.getframerate()
    x = np.frombuffer(f.readframes(f.getnframes()), "<i2").reshape(-1, f.getnchannels()) / 32768.0
n = int(r * CICLO)
fuerte = np.abs(x).max(1)
tramos = []
for k in range(TOQUES):
    desde = max(0, int((k * 1.004 - 0.06) * r))
    empieza = desde + int(np.argmax(fuerte[desde:] > 0.12)) - int(ANTES * r)
    empieza = max(0, empieza)
    trozo = x[empieza:empieza + n].copy()
    print(f"toque {k + 1}: empieza en {empieza / r:.3f} s")
    cae = int(CALLA * r)
    trozo[-cae:] *= np.linspace(1, 0, cae)[:, None]
    sube = int(0.002 * r)
    trozo[:sube] *= np.linspace(0, 1, sube)[:, None]
    tramos.append(np.pad(trozo, ((0, n - len(trozo)), (0, 0))))
x = np.concatenate(tramos)
x = np.clip(x * FUERZA / np.sqrt((x ** 2).mean()), -0.98, 0.98)
tmp = SALIDA.replace(".ogg", ".tmp.wav")
with wave.open(tmp, "wb") as f:
    f.setnchannels(x.shape[1])
    f.setsampwidth(2)
    f.setframerate(r)
    f.writeframes((x * 32767).astype("<i2").tobytes())
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp, "-c:a", "libvorbis", "-q:a", "5", SALIDA], check=True)
os.remove(tmp)
print(f"{SALIDA}: {len(x) / r:.3f} s")

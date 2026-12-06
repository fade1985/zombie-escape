# Graba un vídeo del bot intentando pasarse la Sala de especímenes de Torre Velaria (6 dic), con la puerta abajo y con la
# puerta arriba, listo para mandar por WhatsApp (mp4 de menos de 16 MB). Desde la carpeta del juego:
#   py tools/video_sala.py                 graba (--write-movie, unos minutos) y monta exportar/video-sala/sala-bot.mp4
#   py tools/video_sala.py --montar        solo el montaje, con la última grabación
# El bot es el de las pruebas (docs/BOT.md); la prueba es --captura --edificio torre --sala-bot (prueba_bot.gd) y avisa en la
# terminal de los fotogramas en que empieza y acaba cada sala.
import os
import re
import subprocess
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SALIDA = os.path.join(RAIZ, "exportar", "video-sala")
AVI = os.path.join(SALIDA, "sala.avi")
GODOTS = [r"C:\Godot\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe",
	r"C:\Program Files\Godot\Godot_v4.7.2-stable_win64_console.exe"]
FPS = 60


def grabar() -> tuple:
	godot = next((g for g in GODOTS if os.path.exists(g)), None)
	if not godot:
		sys.exit("No encuentro Godot (ver CLAUDE.md)")
	os.makedirs(SALIDA, exist_ok=True)
	salida = subprocess.run([godot, "--path", RAIZ, "--fixed-fps", str(FPS), "--write-movie", AVI, "--", "--captura",
		"--edificio", "torre", "--sala-bot", "--semilla", "3", "--limite", "900"], capture_output=True, text=True, encoding="utf-8",
		errors="replace").stdout
	for linea in salida.splitlines():
		if "SALA-BOT" in linea or "ERROR DE LA PRUEBA" in linea:
			print(linea)
	desde = re.findall(r"SALA-BOT-EMPIEZA (\d+) (\w+)", salida)
	hasta = re.findall(r"SALA-BOT-ACABA (\d+) (\w+)", salida)
	if not desde or not hasta:
		sys.exit("La prueba no ha dicho cuándo empieza y acaba cada sala")
	return [(int(a), int(b)) for (a, _), (b, _) in zip(desde, hasta)]


def montar(tramos: list) -> None:
	# cada sala, de su fotograma de empezar al de acabar; las dos, una detrás de otra
	partes, filtros = [], []
	for i, (a, b) in enumerate(tramos):
		filtros.append(f"[0:v]trim=start_frame={a}:end_frame={b},setpts=PTS-STARTPTS,scale=1280:-2[v{i}]")
		filtros.append(f"[0:a]atrim=start={a / FPS:.3f}:end={b / FPS:.3f},asetpts=PTS-STARTPTS[a{i}]")
		partes.append(f"[v{i}][a{i}]")
	mezcla = ";".join(filtros) + ";" + "".join(partes) + f"concat=n={len(tramos)}:v=1:a=1[v][a]"
	video = os.path.join(SALIDA, "sala-bot.mp4")
	subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", AVI, "-filter_complex", mezcla, "-map", "[v]", "-map", "[a]",
		"-c:v", "libx264", "-preset", "slow", "-crf", "28", "-pix_fmt", "yuv420p", "-r", "30", "-c:a", "aac", "-b:a", "96k",
		"-movflags", "+faststart", video], check=True)
	print(f"Hecho: {video} ({os.path.getsize(video) / 1e6:.1f} MB)")


if __name__ == "__main__":
	if "--montar" in sys.argv:
		tramos = [tuple(map(int, l.split())) for l in open(os.path.join(SALIDA, "tramos.txt"))]
	else:
		tramos = grabar()
		with open(os.path.join(SALIDA, "tramos.txt"), "w") as f:
			f.write("\n".join(f"{a} {b}" for a, b in tramos))
	montar(tramos)

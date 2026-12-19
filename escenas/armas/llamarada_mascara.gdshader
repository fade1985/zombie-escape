// La llamarada que echa por la máscara el durmiente de fuego (llamarada_mascara.gd): su hoja, de PixelLab, está dibujada hacia
// la derecha y aquí se gira hacia donde sopla, píxel a píxel y siempre en la cuadrícula del dibujo (girando el nodo, los
// píxeles saldrían torcidos). Se corta en la pared o en el mueble ("cortes": hasta dónde llega cada trozo del cono). Sin luz
// ("unshaded"): brilla a oscuras
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D hoja : filter_nearest, repeat_disable;
uniform int fotograma = 0;
uniform float angulo = 0.0;
uniform float abre = 0.25;        // medio cono, en radianes
uniform float cortes[7];          // en píxeles del dibujo, de un borde del cono al otro
const ivec2 CASILLA = ivec2(100, 50);

varying vec2 sitio;

void vertex() {
	sitio = VERTEX;
}

void fragment() {
	vec2 p = floor(sitio / 2.0) + 0.5;
	float c = cos(angulo);
	float s = sin(angulo);
	vec2 q = vec2(p.x * c + p.y * s, -p.x * s + p.y * c);
	ivec2 t = ivec2(floor(q + vec2(0.0, 25.0)));
	if (t.x < 0 || t.y < 0 || t.x >= CASILLA.x || t.y >= CASILLA.y) {
		discard;
	}
	float e = clamp(atan(q.y, q.x) / abre * 0.5 + 0.5, 0.0, 1.0) * 6.0;
	int i = min(int(e), 5);
	if (q.x > mix(cortes[i], cortes[i + 1], e - float(i))) {
		discard;
	}
	COLOR = texelFetch(hoja, t + ivec2(fotograma % 4, fotograma / 4) * CASILLA, 0);
}

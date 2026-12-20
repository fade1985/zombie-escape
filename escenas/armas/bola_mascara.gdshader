// La bola de fuego que lanza por la máscara el durmiente de fuego (bola_mascara.gd): su hoja, de PixelLab, está dibujada hacia
// la derecha y aquí se gira hacia donde vuela, píxel a píxel y siempre en la cuadrícula del dibujo (girando el nodo, los
// píxeles saldrían torcidos). Sin luz ("unshaded"): brilla a oscuras
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D hoja : filter_nearest, repeat_disable;
uniform int fotograma = 0;        // del 0 al 7, la bola; del 8 al 15, el estallido
uniform float angulo = 0.0;
uniform vec2 eje = vec2(42.0, 30.0);   // el punto de la casilla sobre el que gira (el centro de la bola)
const ivec2 CASILLA = ivec2(64, 64);

varying vec2 sitio;

void vertex() {
	sitio = VERTEX;
}

void fragment() {
	vec2 p = floor(sitio / 2.0) + 0.5;
	float c = cos(angulo);
	float s = sin(angulo);
	ivec2 t = ivec2(floor(vec2(p.x * c + p.y * s, -p.x * s + p.y * c) + eje));
	if (t.x < 0 || t.y < 0 || t.x >= CASILLA.x || t.y >= CASILLA.y) {
		discard;
	}
	COLOR = texelFetch(hoja, t + ivec2(fotograma % 8, fotograma / 8) * CASILLA, 0);
}

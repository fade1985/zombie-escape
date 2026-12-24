// El haz de un golpe: una media luna de píxeles gordos que barre el abanico y se apaga por la cola
shader_type canvas_item;
render_mode unshaded;

uniform vec4 tono : source_color = vec4(1.0);
uniform float radio = 100.0;      // hasta dónde llega, en unidades
uniform float medio_lado = 120.0; // la mitad del lado del cuadrado donde se pinta
uniform float centro = 0.0;       // hacia dónde va el golpe
uniform float arco = 2.0;         // lo ancho que es, en radianes
uniform float sentido = 1.0;      // hacia qué lado barre
uniform float t = 0.0;            // de 0 a 1
uniform float grueso = 0.45;

void fragment() {
	vec2 p = (floor(UV * medio_lado) + 0.5) / medio_lado;   // píxeles de 2 unidades
	p = (p * 2.0 - 1.0) * medio_lado;
	p.y /= 0.86;   // un poco aplastado: el suelo se ve inclinado
	float r = length(p) / radio;
	float a = mod(atan(p.y, p.x) - centro + PI, TAU) - PI;
	float k = (a * sentido + arco * 0.5) / arco;            // 0 donde empieza, 1 donde acaba
	float punta = 1.0 - pow(1.0 - min(t / 0.45, 1.0), 2.0);
	float cola = pow(clamp((t - 0.12) / 0.88, 0.0, 1.0), 1.4);
	float alfa = 0.0;
	vec3 col = tono.rgb;
	if (k > cola && k < punta && r < 1.0) {
		float f = (k - cola) / max(punta - cola, 0.001);    // 1 en la punta
		float ancho = grueso * sin(clamp(f, 0.0, 1.0) * 2.2) * (1.0 - t * 0.6);
		if (r > 1.0 - ancho) {
			float borde = (1.0 - r) / max(ancho, 0.001);
			alfa = borde < 0.4 ? 1.0 : (borde < 0.75 ? 0.75 : 0.4);
			col = borde < 0.4 ? vec3(1.0) : tono.rgb;
			alfa *= 1.0 - t * t;
		}
	}
	COLOR = vec4(col, alfa * tono.a);
}

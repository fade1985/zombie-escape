// El aviso de un ataque en el suelo: un abanico, un círculo o una franja que se va llenando; cuando se llena, llega el golpe
shader_type canvas_item;
render_mode unshaded;

uniform vec4 tono : source_color = vec4(1.0, 0.8, 0.2, 1.0);
uniform float radio = 100.0;
uniform float medio_lado = 104.0;
uniform float centro = 0.0;
uniform float arco = 2.0;
uniform float franja = 0.0;     // si es más de 0, una franja de este ancho hacia "centro"
uniform float lleno = 0.0;
uniform float fuerza = 1.0;

void fragment() {
	vec2 p = (floor(UV * medio_lado) + 0.5) / medio_lado;
	p = (p * 2.0 - 1.0) * medio_lado;
	float r = length(p);
	float borde;    // distancia al borde, en unidades (positiva por dentro)
	float hondo;    // de 0 a 1, para llenarse
	if (franja > 0.0) {
		vec2 d = vec2(cos(centro), sin(centro));
		float largo = dot(p, d);
		float lado = abs(dot(p, vec2(-d.y, d.x)));
		borde = min(min(largo, radio - largo), franja * 0.5 - lado);
		hondo = largo / radio;
	} else {
		borde = radio - r;
		if (arco < 6.2) {
			float a = abs(mod(atan(p.y, p.x) - centro + PI, TAU) - PI);
			borde = min(borde, (arco * 0.5 - a) * r);
		}
		hondo = r / radio;
	}
	float alfa = 0.0;
	if (borde > 0.0) {
		alfa = 0.13;
		if (hondo < lleno) alfa = 0.34;
		if (borde < 3.0) alfa = 0.85;
	}
	COLOR = vec4(tono.rgb, alfa * fuerza);
}

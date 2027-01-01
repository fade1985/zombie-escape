// El campo de fuerza del zombi de los tentáculos (campo_fuerza.gd): de cada golpe sale una onda que corre por la burbuja y
// enseña su borde y sus celdas mientras pasa. En píxeles del tamaño de los dibujos (2 unidades) y sin penumbra
shader_type canvas_item;
render_mode unshaded;

uniform vec3 golpes[6];   // dónde (desde el centro, en unidades) y cuánto lleva, de 0 a 1 (1: nada)
uniform float radio = 54.0;
uniform float zona = 0.0;   // 0: la onda recorre la burbuja entera; si no, solo se ve hasta esta distancia del golpe
const vec3 OSCURO = vec3(0.35, 0.12, 0.68);
const vec3 MORADO = vec3(0.68, 0.38, 1.0);
const vec3 CLARO = vec3(0.93, 0.84, 1.0);
varying vec2 sitio;

void vertex() {
	sitio = VERTEX;
}

// lo cerca que está del borde de su celda (un panal): 0 en el borde, 0,5 en el centro
float celda(vec2 p) {
	vec2 s = vec2(1.0, 1.7320508);
	vec2 a = mod(p, s) - s * 0.5;
	vec2 b = mod(p - s * 0.5, s) - s * 0.5;
	vec2 q = abs(dot(a, a) < dot(b, b) ? a : b);
	return 0.5 - max(dot(q, vec2(0.5, 0.8660254)), q.x);
}

void fragment() {
	vec2 p = floor(sitio / 2.0) * 2.0 + 1.0;
	float r = length(p);
	if (r > radio) {
		discard;
	}
	float borde = smoothstep(radio - 15.0, radio, r);
	float fino = step(radio - 3.0, r);
	// el panal, abombado: hacia el borde, las celdas se aprietan
	float hondo = r / radio;
	float raya = 1.0 - step(0.1, celda(p * (1.0 + 0.45 * hondo * hondo) / 17.0));
	float luz = 0.0;
	float chispa = 0.0;
	for (int i = 0; i < 6; i++) {
		float t = golpes[i].z;
		if (t >= 1.0) {
			continue;
		}
		float d = distance(p, golpes[i].xy);
		float queda = (1.0 - t) * (1.0 - t);
		if (zona > 0.0) {
			// solo el trozo de escudo donde da: la onda se abre hasta "zona" y se borra antes de llegar
			float dentro = 1.0 - smoothstep(zona * 0.55, zona, d);
			float aro = exp(-abs(d - t * zona * 1.1) / 4.0);
			luz += queda * dentro * (exp(-d / (zona * 0.5)) * 1.7 + aro * 1.1);
			chispa += step(d, 9.0 * (1.0 - t * 2.2)) + queda * dentro * aro * step(0.7, aro) * 0.7;
			continue;
		}
		float frente = t * radio * 2.6;
		float onda = exp(-abs(d - frente) / 7.0);
		float cerca = exp(-d / (radio * 0.55));
		luz += queda * (cerca * 1.5 + onda * 0.9 + 0.18);
		chispa += step(d, 11.0 * (1.0 - t * 2.2)) + queda * onda * step(0.75, onda) * 0.6;
	}
	float fuerza = luz * (0.14 + 0.55 * raya + 0.5 * borde + 0.9 * fino) + chispa;
	if (fuerza < 0.05) {
		discard;
	}
	// en escalones, como el pixel art
	float k = floor(min(fuerza, 1.4) * 6.0 + 0.5) / 6.0;
	vec3 color = k < 0.5 ? mix(OSCURO, MORADO, k * 2.0) : mix(MORADO, CLARO, min(1.0, (k - 0.5) * 1.6));
	COLOR = vec4(color, min(0.92, 0.12 + k * 0.85));
}

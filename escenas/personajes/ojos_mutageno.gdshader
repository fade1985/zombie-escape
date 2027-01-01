// Los ojos de los durmientes de 48 px (zombi_ojos.gd), que lucen como el mutágeno de los tanques (31 dic, el dueño): una copia de su dibujo,
// encima, que solo pinta lo morado (los ojos) y un halo muy suave, de un píxel, a su alrededor, y a la que no le afecta la penumbra. Tiembla como la luz
// de los tanques (luz_mueble.gd); cada uno a su ritmo: su desfase llega en el rojo de self_modulate
shader_type canvas_item;
render_mode unshaded;

uniform vec3 luz : source_color = vec3(0.64, 0.36, 1.0);   // #a35cff, la de los tanques (catalogo.gd)
uniform bool ampollas = false;   // el gordo: le lucen también las ampollas, algo menos que los ojos (que son los dos morados justos, #be6eff y #7a28cd)
uniform bool nucleo = false;   // el inestable: le luce también el núcleo del pecho, al abrir la gabardina, con su centro casi blanco
uniform bool tentaculos = false;   // el de los tentáculos: le lucen según lo cargados que estén (de 0 a 1), que llega en el verde de self_modulate
varying float fase;
varying float carga;

void vertex() {
	fase = COLOR.r * 30.0;
	carga = COLOR.g;
	COLOR.rgb = vec3(1.0);
}

float ojo(vec4 c) {
	if (ampollas || tentaculos) {
		return c.a > 0.5 && min(distance(c.rgb, vec3(190.0, 110.0, 255.0) / 255.0), distance(c.rgb, vec3(122.0, 40.0, 205.0) / 255.0)) < 0.02 ? 1.0 : 0.0;
	}
	if (nucleo && c.a > 0.5 && c.b > 0.9 && (c.b > c.g + 0.1 || c.g > 0.98)) {
		return 1.0;
	}
	return (c.a > 0.5 && c.b > 0.6 && c.b > c.g * 1.6 && c.r > c.g + 0.08 && c.b > c.r + 0.08) ?   // (más azul que rojo: los rulos rosas de la vecina no)
		 1.0 : 0.0;
}

float ampolla(vec4 c) {   // (con sus sombras, menos las más oscuras)
	return (ampollas && c.a > 0.5 && c.b > 0.42 && c.b > c.g * 1.3 && c.r > c.g + 0.08 && c.b > c.r * 1.08) ? 1.0 : 0.0;
}

float tentaculo(vec4 c) {   // (todo lo morado, con sus sombras)
	return (tentaculos && c.a > 0.5 && c.b > 0.38 && c.b > c.g * 1.4 && c.r > c.g + 0.06 && c.b > c.r * 1.08) ? 1.0 : 0.0;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float t = TIME + fase;
	float late = 0.85 + 0.15 * sin(t * 2.6) * (0.7 + 0.3 * sin(t * 23.0));
	if (ojo(c) > 0.5) {
		COLOR = vec4(c.rgb * (0.9 + 0.2 * late), COLOR.a);
	} else if (tentaculo(c) > 0.5) {
		float k = clamp(carga * (0.88 + 0.12 * sin(t * 9.0) * carga), 0.0, 1.0);
		// al principio, su morado; a tope, el morado vivo de la luz, con lo más claro del dibujo solo un poco más claro (que no se vea blanco)
		COLOR = vec4(mix(c.rgb, mix(luz, vec3(1.0), smoothstep(0.2, 0.55, c.g) * 0.28), k * k * 0.8) * (0.75 + 0.25 * c.b + 0.06 * k), min(1.0, k * 1.6) * COLOR.a);
	} else if (ampolla(c) > 0.5) {
		COLOR = vec4(c.rgb, (0.3 + 0.15 * late) * COLOR.a);   // (a medias: a plena luz se queda como el dibujo)
	} else {
		float cerca = 0.0;
		for (int x = -1; x <= 1; x++) {
			for (int y = -1; y <= 1; y++) {
				float fuerza = (x == 0 || y == 0) ? 0.22 : 0.1;   // (en las esquinas, la mitad)
				vec4 v = texture(TEXTURE, UV + vec2(float(x), float(y)) * TEXTURE_PIXEL_SIZE);
				cerca = max(cerca, max(ojo(v), max(ampolla(v) * 0.25, tentaculo(v) * carga * 2.6)) * fuerza);
			}
		}
		if (cerca <= 0.0) {
			discard;
		}
		COLOR = vec4(luz, cerca * late * COLOR.a);
	}
}

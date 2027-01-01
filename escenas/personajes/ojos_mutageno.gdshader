// Los ojos de los durmientes de 48 px (zombi_ojos.gd), que lucen como el mutágeno de los tanques (31 dic, el dueño): una copia de su dibujo,
// encima, que solo pinta lo morado (los ojos) y un halo muy suave, de un píxel, a su alrededor, y a la que no le afecta la penumbra. Tiembla como la luz
// de los tanques (luz_mueble.gd); cada uno a su ritmo: su desfase llega en el rojo de self_modulate
shader_type canvas_item;
render_mode unshaded;

uniform vec3 luz : source_color = vec3(0.64, 0.36, 1.0);   // #a35cff, la de los tanques (catalogo.gd)
varying float fase;

void vertex() {
	fase = COLOR.r * 30.0;
	COLOR.rgb = vec3(1.0);
}

float ojo(vec4 c) {
	return (c.a > 0.5 && c.b > 0.6 && c.b > c.g * 1.6 && c.r > c.g + 0.08 && c.b > c.r + 0.08) ?   // (más azul que rojo: los rulos rosas de la vecina no)
		 1.0 : 0.0;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float t = TIME + fase;
	float late = 0.85 + 0.15 * sin(t * 2.6) * (0.7 + 0.3 * sin(t * 23.0));
	if (ojo(c) > 0.5) {
		COLOR = vec4(c.rgb * (0.9 + 0.2 * late), COLOR.a);
	} else {
		float cerca = 0.0;
		for (int x = -1; x <= 1; x++) {
			for (int y = -1; y <= 1; y++) {
				float fuerza = (x == 0 || y == 0) ? 0.22 : 0.1;   // (en las esquinas, la mitad)
				cerca = max(cerca, ojo(texture(TEXTURE, UV + vec2(float(x), float(y)) * TEXTURE_PIXEL_SIZE)) * fuerza);
			}
		}
		if (cerca <= 0.0) {
			discard;
		}
		COLOR = vec4(luz, cerca * late * COLOR.a);
	}
}

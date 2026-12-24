// Los personajes: destello blanco al recibir un golpe, tinte y contorno de color (el de los que están a punto de caer)
shader_type canvas_item;

uniform float destello : hint_range(0.0, 1.0) = 0.0;
uniform vec4 color_destello : source_color = vec4(1.0);
uniform vec4 contorno : source_color = vec4(0.0);

// (en fragment, COLOR ya viene multiplicado por el dibujo: el color del nodo hay que guardarlo aquí)
varying vec4 tinte;

void vertex() {
	tinte = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.1 && contorno.a > 0.0) {
		vec2 p = TEXTURE_PIXEL_SIZE;
		float a = max(max(texture(TEXTURE, UV + vec2(p.x, 0.0)).a, texture(TEXTURE, UV - vec2(p.x, 0.0)).a),
			max(texture(TEXTURE, UV + vec2(0.0, p.y)).a, texture(TEXTURE, UV - vec2(0.0, p.y)).a));
		if (a > 0.5) {
			c = contorno;
		}
	}
	c.rgb = mix(c.rgb, color_destello.rgb, destello * step(0.1, c.a));
	COLOR = c * tinte;
}

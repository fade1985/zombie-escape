// Lo que luce a oscuras del dibujo de la élite electrocutada (zombi_elite.gd): una copia suya, encima, a la que no le afecta la
// penumbra. Las grietas, las manos y los ojos (celestes), enteros; la piel, a medias, como alumbrada por sus rayos
shader_type canvas_item;
render_mode unshaded;

uniform float piel = 0.5;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	bool celeste = c.b > c.r + 0.12 && c.g > 0.35;
	bool verde = c.g > c.b + 0.08 && c.g > 0.2;
	if (c.a < 0.5 || !(celeste || verde)) {
		discard;
	}
	COLOR = vec4(c.rgb, celeste ? 1.0 : piel);
}

// Lo que arde en el dibujo del durmiente de fuego, para que brille a oscuras (zombi_fuego.gd): una copia suya, encima, que solo
// pinta los píxeles de fuego (amarillos, naranjas y rojos) y a la que no le afecta la penumbra
shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.5 || c.r < 0.55 || c.r - c.b < 0.3 || c.g < 0.12) {
		discard;
	}
	COLOR = vec4(c.rgb, COLOR.a);
}

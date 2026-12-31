// Una copia encima del cuerpo a la que no le afecta la penumbra: los dientes y los brillos se ven más; lo demás, apenas
shader_type canvas_item;
render_mode unshaded;
#include "res://escenas/personajes/masa.gdshaderinc"

void fragment() {
	vec4 c = masa(TEXTURE, UV);
	bool claro = min(c.r, c.g) > 0.45;
	COLOR = vec4(c.rgb * tinte.rgb, c.a * tinte.a * (claro ? 0.6 : 0.28));
}

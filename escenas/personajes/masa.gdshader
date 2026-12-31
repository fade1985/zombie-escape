shader_type canvas_item;
#include "res://escenas/personajes/masa.gdshaderinc"

void fragment() {
	vec4 c = masa(TEXTURE, UV);
	COLOR = vec4(c.rgb * tinte.rgb, c.a * tinte.a);
}

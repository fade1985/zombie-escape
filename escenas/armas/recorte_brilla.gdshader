// Como recorte.gdshader, para lo que brilla por sí mismo: no le afecta la penumbra (las grietas de la rata topo, grietas_topo.gd)
shader_type canvas_item;
render_mode unshaded;

#include "res://escenas/armas/recorte.gdshaderinc"

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	pie = MODEL_MATRIX[3].xy;
}

void fragment() {
	COLOR.a *= visible();
}

// El dibujo de la masa de mutágeno (zombi_masa.gd): enseña una casilla de su hoja (tools/masa_hoja.py) y, si la masa no cabe (una puerta,
// una pared al lado), la estrecha, siempre a píxeles enteros. Lo usan masa.gdshader (el cuerpo) y masa_lumbre.gdshader (a oscuras)
uniform vec2 celda = vec2(192.0, 145.0);
uniform vec2 casilla = vec2(0.0);         // columna (fotograma) y fila (animación)
uniform float espejo = 1.0;               // -1, mirando al otro lado
uniform float ancho = 1.0;                // lo ancha que queda, sobre lo suyo
uniform float corre = 0.0;                // y lo que se corre de lado, en píxeles
uniform vec4 tinte : source_color = vec4(1.0);

vec4 masa(sampler2D hoja, vec2 uv) {
	vec2 p = floor(uv * vec2(textureSize(hoja, 0)));   // (el Sprite2D enseña siempre el hueco de la primera casilla)
	float x = (p.x + 0.5 - celda.x * 0.5 - corre) / ancho * espejo;
	p.x = floor(x + celda.x * 0.5);
	if (p.x < 0.0 || p.x >= celda.x) {
		return vec4(0.0);
	}
	return texelFetch(hoja, ivec2(p + casilla * celda), 0);
}

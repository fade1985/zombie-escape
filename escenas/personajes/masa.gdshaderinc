// El cuerpo de la masa de mutágeno (zombi_masa.gd): estira, inclina y hace ondular su dibujo como una gelatina, siempre a píxeles
// enteros. Lo usan masa.gdshader (el cuerpo) y masa_lumbre.gdshader (lo que se ve de ella a oscuras)
uniform float cual = 0.0;                 // qué tamaño (la casilla de la hoja)
uniform vec2 talla = vec2(1.0);           // lo ancho y lo alto, sobre lo suyo
uniform vec2 ladea = vec2(0.0);           // x: cuánto se corre entera de lado; y: cuánto se inclina por arriba (en píxeles)
uniform float fase = 0.0;
uniform vec4 tinte : source_color = vec4(1.0);
const vec2 CELDA = vec2(152.0, 104.0);

vec4 masa(sampler2D hoja, vec2 uv) {
	vec2 p = floor(uv * vec2(textureSize(hoja, 0)));
	p.x -= cual * CELDA.x;
	float alto = CELDA.y - 0.5 - p.y;     // desde el suelo
	float x = p.x + 0.5 - CELDA.x * 0.5 - ladea.x;
	x -= floor(ladea.y * alto / 80.0 + sin(fase + alto * 0.16) * min(alto * 0.05, 1.6) + 0.5);
	vec2 q = vec2(floor(x / talla.x + CELDA.x * 0.5), floor(CELDA.y - alto / talla.y));
	if (q.x < 0.0 || q.y < 0.0 || q.x >= CELDA.x || q.y >= CELDA.y) {
		return vec4(0.0);
	}
	return texelFetch(hoja, ivec2(int(q.x + cual * CELDA.x), int(q.y)), 0);
}

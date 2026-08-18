shader_type canvas_item;

uniform vec4 cor_clara : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 cor_media : source_color = vec4(0.84, 0.84, 0.84, 1.0);
uniform vec4 cor_escura : source_color = vec4(0.54, 0.54, 0.54, 1.0);

void fragment() {
	vec4 pixel = texture(TEXTURE, UV);

	float maior = max(pixel.r, max(pixel.g, pixel.b));
	float menor = min(pixel.r, min(pixel.g, pixel.b));
	float saturacao = maior - menor;
	float brilho = dot(pixel.rgb, vec3(0.299, 0.587, 0.114));

	if (pixel.a > 0.01 && saturacao < 0.15 && brilho > 0.20) {
		vec3 nova_cor;

		if (brilho < 0.55) {
			float fator = smoothstep(0.20, 0.55, brilho);
			nova_cor = mix(cor_escura.rgb, cor_media.rgb, fator);
		} else {
			float fator = smoothstep(0.55, 1.0, brilho);
			nova_cor = mix(cor_media.rgb, cor_clara.rgb, fator);
		}

		COLOR = vec4(nova_cor, pixel.a);
	} else {
		COLOR = pixel;
	}
}
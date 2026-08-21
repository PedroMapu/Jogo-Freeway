shader_type canvas_item;

uniform vec4 cor_clara : source_color = vec4(1.0, 0.60, 0.30, 1.0);
uniform vec4 cor_media : source_color = vec4(0.91, 0.35, 0.14, 1.0);
uniform vec4 cor_escura : source_color = vec4(0.56, 0.18, 0.07, 1.0);

void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	float brilho = dot(pixel.rgb, vec3(0.299, 0.587, 0.114));

	bool pelo_laranja = (
		pixel.a > 0.01
		&& pixel.r > 0.48
		&& pixel.g < 0.72
		&& pixel.r > pixel.g * 1.18
		&& pixel.g > pixel.b * 1.08
	);

	if (pelo_laranja) {
		vec3 nova_cor;

		if (brilho < 0.48) {
			float fator = smoothstep(0.12, 0.48, brilho);
			nova_cor = mix(cor_escura.rgb, cor_media.rgb, fator);
		} else {
			float fator = smoothstep(0.48, 0.82, brilho);
			nova_cor = mix(cor_media.rgb, cor_clara.rgb, fator);
		}

		COLOR = vec4(nova_cor, pixel.a);
	} else {
		COLOR = pixel;
	}
}

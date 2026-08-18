extends Node

const SHADER_PENAS: Shader = preload(
	"res://shaders/recolorir_penas.gdshader"
)

const PALETAS: Dictionary = {
	&"branca": {
		"clara": Color("#FFFFFF"),
		"media": Color("#D6D6D6"),
		"escura": Color("#8B8B8B")
	},
	&"verde": {
		"clara": Color("#8EF58A"),
		"media": Color("#43B047"),
		"escura": Color("#1F6B2A")
	},
	&"rosa": {
		"clara": Color("#FF9FC8"),
		"media": Color("#DF6598"),
		"escura": Color("#94395F")
	},
	&"azul": {
		"clara": Color("#8ED8FF"),
		"media": Color("#459FD2"),
		"escura": Color("#285A8C")
	}
}

var cor_galinha: StringName = &"branca"


func definir_cor(cor_id: StringName) -> void:
	if PALETAS.has(cor_id):
		cor_galinha = cor_id
	else:
		push_warning("Cor de galinha desconhecida: " + str(cor_id))
		cor_galinha = &"branca"


func criar_material(cor_id: StringName) -> ShaderMaterial:
	var paleta: Dictionary = PALETAS.get(
		cor_id,
		PALETAS[&"branca"]
	)

	var material := ShaderMaterial.new()
	material.shader = SHADER_PENAS
	material.set_shader_parameter("cor_clara", paleta["clara"])
	material.set_shader_parameter("cor_media", paleta["media"])
	material.set_shader_parameter("cor_escura", paleta["escura"])

	return material

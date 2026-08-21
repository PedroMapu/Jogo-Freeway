extends Node

enum ModoJogo {
	SINGLE_PLAYER,
	MULTIPLAYER
}

enum Personagem {
	GALINHA = 1,
	RAPOSA = 2
}

const SHADER_GALINHA: Shader = preload(
	"res://shaders/recolorir_penas.gdshader"
)

const SHADER_RAPOSA: Shader = preload(
	"res://shaders/recolorir_raposa.gdshader"
)

const PALETAS_GALINHA: Dictionary = {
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

const PALETAS_RAPOSA: Dictionary = {
	&"laranja": {
		"clara": Color("#FF9A4D"),
		"media": Color("#E85A24"),
		"escura": Color("#8F2D12")
	},
	&"vermelha": {
		"clara": Color("#FF7A6E"),
		"media": Color("#D9363E"),
		"escura": Color("#761D2A")
	},
	&"azul": {
		"clara": Color("#76D7FF"),
		"media": Color("#288AC7"),
		"escura": Color("#184A78")
	},
	&"roxa": {
		"clara": Color("#D89BFF"),
		"media": Color("#8E4CC7"),
		"escura": Color("#4D267A")
	}
}

var modo_jogo: int = ModoJogo.SINGLE_PLAYER
var personagem_single: int = Personagem.GALINHA
var cor_galinha: StringName = &"branca"
var cor_raposa: StringName = &"laranja"


func configurar_partida(
	novo_modo: int,
	novo_personagem_single: int,
	nova_cor_galinha: StringName,
	nova_cor_raposa: StringName
) -> void:
	definir_modo(novo_modo)
	definir_personagem_single(novo_personagem_single)
	definir_cor_galinha(nova_cor_galinha)
	definir_cor_raposa(nova_cor_raposa)


func definir_modo(novo_modo: int) -> void:
	if novo_modo in [ModoJogo.SINGLE_PLAYER, ModoJogo.MULTIPLAYER]:
		modo_jogo = novo_modo
	else:
		push_warning("Modo de jogo desconhecido: " + str(novo_modo))
		modo_jogo = ModoJogo.SINGLE_PLAYER


func definir_personagem_single(novo_personagem: int) -> void:
	if novo_personagem in [Personagem.GALINHA, Personagem.RAPOSA]:
		personagem_single = novo_personagem
	else:
		push_warning("Personagem desconhecido: " + str(novo_personagem))
		personagem_single = Personagem.GALINHA


func definir_cor_galinha(cor_id: StringName) -> void:
	if PALETAS_GALINHA.has(cor_id):
		cor_galinha = cor_id
	else:
		push_warning("Cor de galinha desconhecida: " + str(cor_id))
		cor_galinha = &"branca"


func definir_cor_raposa(cor_id: StringName) -> void:
	if PALETAS_RAPOSA.has(cor_id):
		cor_raposa = cor_id
	else:
		push_warning("Cor de raposa desconhecida: " + str(cor_id))
		cor_raposa = &"laranja"


func eh_multiplayer() -> bool:
	return modo_jogo == ModoJogo.MULTIPLAYER


func jogador_esta_ativo(player_id: int) -> bool:
	return eh_multiplayer() or personagem_single == player_id


func nome_personagem(player_id: int) -> String:
	if player_id == Personagem.RAPOSA:
		return "RAPOSA"
	return "GALINHA"


func criar_material_galinha(cor_id: StringName) -> ShaderMaterial:
	return _criar_material(
		SHADER_GALINHA,
		PALETAS_GALINHA.get(cor_id, PALETAS_GALINHA[&"branca"])
	)


func criar_material_raposa(cor_id: StringName) -> ShaderMaterial:
	return _criar_material(
		SHADER_RAPOSA,
		PALETAS_RAPOSA.get(cor_id, PALETAS_RAPOSA[&"laranja"])
	)


# Mantém compatibilidade com chamadas antigas da galinha.
func criar_material(cor_id: StringName) -> ShaderMaterial:
	return criar_material_galinha(cor_id)


func _criar_material(
	shader: Shader,
	paleta: Dictionary
) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("cor_clara", paleta["clara"])
	material.set_shader_parameter("cor_media", paleta["media"])
	material.set_shader_parameter("cor_escura", paleta["escura"])
	return material

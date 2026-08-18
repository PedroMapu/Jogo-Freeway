extends Control

signal cor_confirmada(cor_id: StringName)

const CENA_JOGO := "res://scenes/main.tscn"

const NOMES: Dictionary = {
	&"branca": "BRANCA",
	&"verde": "VERDE",
	&"rosa": "ROSA",
	&"azul": "AZUL"
}

@onready var botoes: Dictionary = {
	&"branca": %BotaoBranca,
	&"verde": %BotaoVerde,
	&"rosa": %BotaoRosa,
	&"azul": %BotaoAzul
}

@onready var previews: Dictionary = {
	&"branca": %PreviewBranca,
	&"verde": %PreviewVerde,
	&"rosa": %PreviewRosa,
	&"azul": %PreviewAzul
}

@onready var selecao_atual: Label = %SelecaoAtual
@onready var audio_menu: AudioStreamPlayer = %AudioMenu

var cor_temporaria: StringName = &"branca"


func _ready() -> void:
	audio_menu.finished.connect(_reiniciar_musica_menu)

	for cor_id in botoes:
		var botao: Button = botoes[cor_id]
		botao.toggle_mode = true
		botao.pressed.connect(_selecionar_cor.bind(cor_id))

		var preview: TextureRect = previews[cor_id]
		preview.material = ConfiguracaoJogo.criar_material(cor_id)

	%BotaoJogar.pressed.connect(_jogar)

	_selecionar_cor(ConfiguracaoJogo.cor_galinha)
	botoes[ConfiguracaoJogo.cor_galinha].grab_focus()


func _reiniciar_musica_menu() -> void:
	audio_menu.play()


func _selecionar_cor(cor_id: StringName) -> void:
	cor_temporaria = cor_id
	selecao_atual.text = "SELECIONADA: " + str(NOMES[cor_id])

	for id in botoes:
		var botao: Button = botoes[id]
		var selecionado: bool = id == cor_id

		botao.button_pressed = selecionado

		var prefixo := "> " if selecionado else "  "
		botao.text = prefixo + str(NOMES[id])


func _jogar() -> void:
	ConfiguracaoJogo.definir_cor(cor_temporaria)
	cor_confirmada.emit(cor_temporaria)

	var erro := get_tree().change_scene_to_file(CENA_JOGO)

	if erro != OK:
		push_error(
			"Não foi possível abrir: " + CENA_JOGO
		)

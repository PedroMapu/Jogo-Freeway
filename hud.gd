extends CanvasLayer

signal reinicia

const META := 5

@onready var placar_galinha: Label = %PlacarGalinha
@onready var placar_raposa: Label = %PlacarRaposa
@onready var fundo_vitoria: ColorRect = %FundoVitoria
@onready var mensagem: Label = %Mensagem
@onready var botao_reiniciar: Button = %BotaoReiniciar

var modo_multiplayer := false
var personagem_single := 1


func _ready() -> void:
	botao_reiniciar.pressed.connect(_on_button_pressed)
	ocultar_vitoria()


func configurar(modo: int, personagem: int) -> void:
	modo_multiplayer = modo == ConfiguracaoJogo.ModoJogo.MULTIPLAYER
	personagem_single = personagem

	if modo_multiplayer:
		placar_galinha.visible = true
		placar_raposa.visible = true
		_aplicar_posicoes_multiplayer()
	else:
		placar_galinha.visible = personagem_single == ConfiguracaoJogo.Personagem.GALINHA
		placar_raposa.visible = personagem_single == ConfiguracaoJogo.Personagem.RAPOSA
		_aplicar_posicao_single()


func atualizar_placares(pontos_galinha: int, pontos_raposa: int) -> void:
	placar_galinha.text = "GALINHA %d/%d" % [pontos_galinha, META]
	placar_raposa.text = "RAPOSA %d/%d" % [pontos_raposa, META]


func mostrar_vitoria(vencedor: String) -> void:
	fundo_vitoria.show()
	mensagem.text = vencedor + " VENCEU!"
	mensagem.show()
	botao_reiniciar.show()
	botao_reiniciar.grab_focus()


func ocultar_vitoria() -> void:
	fundo_vitoria.hide()
	mensagem.hide()
	botao_reiniciar.hide()


func _aplicar_posicoes_multiplayer() -> void:
	placar_galinha.anchor_left = 0.0
	placar_galinha.anchor_right = 0.0
	placar_galinha.offset_left = 28.0
	placar_galinha.offset_right = 520.0

	placar_raposa.anchor_left = 1.0
	placar_raposa.anchor_right = 1.0
	placar_raposa.offset_left = -520.0
	placar_raposa.offset_right = -28.0


func _aplicar_posicao_single() -> void:
	var placar_ativo: Label = (
		placar_galinha
		if personagem_single == ConfiguracaoJogo.Personagem.GALINHA
		else placar_raposa
	)
	placar_ativo.anchor_left = 0.5
	placar_ativo.anchor_right = 0.5
	placar_ativo.offset_left = -280.0
	placar_ativo.offset_right = 280.0


func _on_button_pressed() -> void:
	reinicia.emit()

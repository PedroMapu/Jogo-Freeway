extends CanvasLayer

signal reinicia

const META := 5

@onready var placar_galinha: Label = %PlacarGalinha
@onready var placar_raposa: Label = %PlacarRaposa
@onready var vidas_galinha: Label = %VidasGalinha
@onready var vidas_raposa: Label = %VidasRaposa
@onready var fundo_vitoria: ColorRect = %FundoVitoria
@onready var mensagem: Label = %Mensagem
@onready var botao_reiniciar: Button = %BotaoReiniciar
@onready var diagnostico_fps: Label = %DiagnosticoFPS

var modo_multiplayer := false
var personagem_single := 1
var inicio_amostra_fps := 0
var quadros_amostra_fps := 0
var foco_amostra_fps := false


func _ready() -> void:
	botao_reiniciar.pressed.connect(_on_button_pressed)
	ocultar_vitoria()
	diagnostico_fps.hide()
	set_process(false)


func _unhandled_key_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_F3:
			diagnostico_fps.visible = not diagnostico_fps.visible
			diagnostico_fps.text = "MEDINDO FPS..."
			inicio_amostra_fps = Time.get_ticks_usec()
			quadros_amostra_fps = 0
			foco_amostra_fps = get_window().has_focus()
			set_process(diagnostico_fps.visible)
			get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	var agora := Time.get_ticks_usec()
	var janela_ativa := get_window().has_focus()
	if janela_ativa != foco_amostra_fps:
		inicio_amostra_fps = agora
		quadros_amostra_fps = 0
		foco_amostra_fps = janela_ativa
		return
	quadros_amostra_fps += 1
	var segundos := float(agora - inicio_amostra_fps) / 1000000.0
	if segundos < 0.5:
		return

	var fps := float(quadros_amostra_fps) / segundos
	var fisica_ms := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	var vsync_ligado := DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED
	diagnostico_fps.text = (
		"FPS: %.1f | QUADRO: %.1f ms\nFISICA: %.2f ms | CARROS: %d\n%s | VSYNC %s"
		% [fps, 1000.0 / fps, fisica_ms, get_tree().get_nodes_in_group("carros").size(),
		"JANELA ATIVA" if janela_ativa else "SEM FOCO",
		"LIGADO" if vsync_ligado else "DESLIGADO"]
	)
	inicio_amostra_fps = agora
	quadros_amostra_fps = 0


func configurar(modo: int, personagem: int) -> void:
	modo_multiplayer = modo == ConfiguracaoJogo.ModoJogo.MULTIPLAYER
	personagem_single = personagem
	vidas_galinha.visible = modo_multiplayer
	vidas_raposa.visible = modo_multiplayer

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


func atualizar_vidas(player_id: int, vidas: int, segundos_para_voltar: int) -> void:
	var indicador: Label = (
		vidas_galinha
		if player_id == ConfiguracaoJogo.Personagem.GALINHA
		else vidas_raposa
	)
	if segundos_para_voltar > 0:
		indicador.text = "SEM VIDAS | VOLTA EM %ds" % segundos_para_voltar
	else:
		indicador.text = "VIDAS: %d" % vidas

	var cor := Color(0.45, 1.0, 0.7)
	if vidas == 0:
		cor = Color(1.0, 0.4, 0.4)
	elif vidas == 1:
		cor = Color(1.0, 0.85, 0.3)
	indicador.add_theme_color_override("font_color", cor)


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

extends Node2D

const CENA_CARROS: PackedScene = preload("res://scenes/carros.tscn")
const CENA_MENU := "res://scenes/menu_cor.tscn"
const META_PONTOS := 5

const POSICAO_SINGLE := Vector2(640.0, 690.0)
const POSICAO_GALINHA_MULTI := Vector2(560.0, 690.0)
const POSICAO_RAPOSA_MULTI := Vector2(720.0, 690.0)

var pistas_rapidas: Array[int] = [104, 272, 488]
var pistas_lentas: Array[int] = [160, 216, 324, 384, 438, 544, 600]

var pontos_galinha := 0
var pontos_raposa := 0
var partida_encerrada := false
var jogadores: Dictionary = {}
var camada_menu: CanvasLayer

@onready var galinha = $Player
@onready var raposa = $Player2
@onready var hud = $HUD
@onready var timer_rapido: Timer = $TimerCarrosRapido
@onready var timer_lento: Timer = $TimerCarrosLento
@onready var audio_tema: AudioStreamPlayer = $AudioTema
@onready var audio_ponto: AudioStreamPlayer = $AudioPonto
@onready var audio_vitoria: AudioStreamPlayer = $AudioVitoria


func _ready() -> void:
	randomize()
	_configurar_jogadores()

	hud.configurar(
		ConfiguracaoJogo.modo_jogo,
		ConfiguracaoJogo.personagem_single
	)
	hud.atualizar_placares(pontos_galinha, pontos_raposa)

	if not audio_tema.finished.is_connected(_reiniciar_musica_jogo):
		audio_tema.finished.connect(_reiniciar_musica_jogo)
	audio_tema.play()


func _configurar_jogadores() -> void:
	if ConfiguracaoJogo.eh_multiplayer():
		galinha.definir_posicao_inicial(POSICAO_GALINHA_MULTI)
		raposa.definir_posicao_inicial(POSICAO_RAPOSA_MULTI)
		_registrar_jogador(galinha)
		_registrar_jogador(raposa)
		return

	if ConfiguracaoJogo.personagem_single == ConfiguracaoJogo.Personagem.GALINHA:
		galinha.definir_posicao_inicial(POSICAO_SINGLE)
		_registrar_jogador(galinha)
		raposa.queue_free()
	else:
		raposa.input_up = &"p1_up"
		raposa.input_down = &"p1_down"
		raposa.input_left = &"p1_left"
		raposa.input_right = &"p1_right"
		raposa.input_shoot = &"p1_shoot"
		raposa.definir_posicao_inicial(POSICAO_SINGLE)
		_registrar_jogador(raposa)
		galinha.queue_free()


func _registrar_jogador(jogador) -> void:
	jogadores[jogador.player_id] = jogador
	if not jogador.pontuou.is_connected(_on_jogador_pontuou):
		jogador.pontuou.connect(_on_jogador_pontuou)
	if not jogador.vidas_alteradas.is_connected(hud.atualizar_vidas):
		jogador.vidas_alteradas.connect(hud.atualizar_vidas)
	hud.atualizar_vidas(jogador.player_id, jogador.vidas, 0)


func _reiniciar_musica_jogo() -> void:
	if not partida_encerrada:
		audio_tema.play()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_M:
			_abrir_menu()
			get_viewport().set_input_as_handled()


func _abrir_menu() -> void:
	if is_instance_valid(camada_menu):
		return

	var menu = load(CENA_MENU).instantiate()
	menu.aberto_durante_partida = true
	menu.voltar_partida.connect(_retomar_partida)

	camada_menu = CanvasLayer.new()
	camada_menu.layer = hud.layer + 1
	camada_menu.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	get_tree().paused = true
	add_child(camada_menu)
	camada_menu.add_child(menu)


func _retomar_partida() -> void:
	camada_menu.queue_free()
	camada_menu = null
	get_tree().paused = false
	if partida_encerrada:
		hud.botao_reiniciar.grab_focus()


func _on_timer_carros_rapido_timeout() -> void:
	_criar_carro(pistas_rapidas, randf_range(700.0, 710.0))


func _on_timer_carros_lento_timeout() -> void:
	_criar_carro(pistas_lentas, randf_range(300.0, 310.0))


func _criar_carro(
	pistas: Array[int],
	velocidade: float
) -> void:
	if partida_encerrada:
		return

	var novo_carro = CENA_CARROS.instantiate()
	add_child(novo_carro)

	var pista: int = pistas.pick_random()
	novo_carro.position = Vector2(-80.0, pista)
	novo_carro.configurar(velocidade)


func _on_jogador_pontuou(player_id: int) -> void:
	if partida_encerrada or not jogadores.has(player_id):
		return

	if player_id == ConfiguracaoJogo.Personagem.GALINHA:
		pontos_galinha += 1
	else:
		pontos_raposa += 1

	audio_ponto.play()
	hud.atualizar_placares(pontos_galinha, pontos_raposa)

	var pontos_do_jogador: int = (
		pontos_galinha
		if player_id == ConfiguracaoJogo.Personagem.GALINHA
		else pontos_raposa
	)
	if pontos_do_jogador >= META_PONTOS:
		_encerrar_partida(player_id)


func _encerrar_partida(vencedor_id: int) -> void:
	if partida_encerrada:
		return

	partida_encerrada = true
	timer_rapido.stop()
	timer_lento.stop()
	audio_tema.stop()
	audio_vitoria.play()

	for jogador in jogadores.values():
		if is_instance_valid(jogador):
			jogador.encerrar_partida()

	for carro: Node in get_tree().get_nodes_in_group("carros"):
		carro.set_physics_process(false)

	for projetil: Node in get_tree().get_nodes_in_group("projeteis"):
		projetil.queue_free()

	hud.mostrar_vitoria(ConfiguracaoJogo.nome_personagem(vencedor_id))


func _on_hud_reinicia() -> void:
	get_tree().reload_current_scene()

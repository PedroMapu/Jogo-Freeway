extends RigidBody2D

const CENA_PROJETIL: PackedScene = preload(
	"res://scenes/projetil.tscn"
)
const VIDAS_MAXIMAS := 3
const TEMPO_RENASCIMENTO := 3.0

signal pontua
signal perdeu_ponto
signal pontuou(id_jogador: int)
signal atropelado(id_jogador: int)
signal vidas_alteradas(id_jogador: int, vidas: int, segundos_para_voltar: int)

@export_category("Jogador")
@export_range(1, 2) var player_id: int = 1
@export var speed: float = 400.0
@export var usar_cor_galinha: bool = true

@export_category("Controles")
@export var input_up: StringName = &"p1_up"
@export var input_down: StringName = &"p1_down"
@export var input_left: StringName = &"p1_left"
@export var input_right: StringName = &"p1_right"
@export var input_shoot: StringName = &"p1_shoot"

@export_category("Ataque")
@export var textura_projetil: Texture2D
@export var intervalo_disparo: float = 0.35
@export var velocidade_projetil: float = 650.0
@export var forca_impacto: float = 800.0

@onready var animacao: AnimatedSprite2D = $Animacao
@onready var audio_colisao: AudioStreamPlayer = $AudioColisao
@onready var audio_acerto: AudioStreamPlayer = $AudioAcerto

var screen_size: Vector2
var posicao_inicial: Vector2
var ultima_direcao := Vector2.UP

var controle_ativo := true
var reinicio_pendente := false
var tempo_bloqueio := 0.0
var impulso_pendente := Vector2.ZERO
var pode_atirar := true
var vidas := VIDAS_MAXIMAS
var morto := false
var tempo_para_renascer := 0.0
var partida_encerrada := false
var camada_colisao_original: int
var mascara_colisao_original: int


func _ready() -> void:
	add_to_group("jogadores")
	screen_size = get_viewport_rect().size
	posicao_inicial = global_position
	camada_colisao_original = collision_layer
	mascara_colisao_original = collision_mask

	if usar_cor_galinha:
		animacao.material = ConfiguracaoJogo.criar_material_galinha(
			ConfiguracaoJogo.cor_galinha
		)
	else:
		animacao.material = ConfiguracaoJogo.criar_material_raposa(
			ConfiguracaoJogo.cor_raposa
		)

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if not morto or partida_encerrada:
		return

	var segundos_anteriores := ceili(tempo_para_renascer)
	tempo_para_renascer = maxf(tempo_para_renascer - delta, 0.0)
	if tempo_para_renascer <= 0.0:
		_renascer.call_deferred()
	elif ceili(tempo_para_renascer) != segundos_anteriores:
		_notificar_vidas()


func _integrate_forces(
	state: PhysicsDirectBodyState2D
) -> void:
	if reinicio_pendente:
		var novo_transform := state.transform
		novo_transform.origin = posicao_inicial

		state.transform = novo_transform
		state.linear_velocity = Vector2.ZERO
		state.angular_velocity = 0.0

		reinicio_pendente = false
		return

	_limitar_na_tela(state)

	if impulso_pendente != Vector2.ZERO:
		state.apply_central_impulse(impulso_pendente)
		impulso_pendente = Vector2.ZERO

	if not controle_ativo:
		state.linear_velocity = Vector2.ZERO
		animacao.stop()
		return

	if tempo_bloqueio > 0.0:
		tempo_bloqueio = max(
			tempo_bloqueio - state.step,
			0.0
		)
		return

	var direcao := Input.get_vector(
		input_left,
		input_right,
		input_up,
		input_down
	)

	if direcao != Vector2.ZERO:
		ultima_direcao = direcao.normalized()
		_atualizar_animacao(direcao)
		animacao.play()
	else:
		animacao.stop()

	if Input.is_action_just_pressed(input_shoot):
		call_deferred("_atirar")

	state.linear_velocity = direcao * speed


func _atualizar_animacao(
	direcao: Vector2
) -> void:
	if direcao.y > 0.0:
		animacao.animation = &"baixo"

	elif direcao.y < 0.0:
		animacao.animation = &"cima"


func _limitar_na_tela(
	state: PhysicsDirectBodyState2D
) -> void:
	var posicao := state.transform.origin

	posicao.x = clamp(
		posicao.x,
		20.0,
		screen_size.x - 20.0
	)

	posicao.y = clamp(
		posicao.y,
		20.0,
		screen_size.y - 20.0
	)

	var novo_transform := state.transform
	novo_transform.origin = posicao
	state.transform = novo_transform


func _atirar() -> void:
	if not controle_ativo:
		return

	if not pode_atirar:
		return

	if textura_projetil == null:
		push_warning(
			"Jogador sem textura de projétil."
		)
		return

	pode_atirar = false

	var projetil = CENA_PROJETIL.instantiate()
	get_tree().current_scene.add_child(projetil)

	projetil.global_position = global_position

	var id_alvo := 2 if player_id == 1 else 1

	projetil.configurar(
		ultima_direcao,
		player_id,
		id_alvo,
		textura_projetil,
		velocidade_projetil,
		forca_impacto
	)
	projetil.global_position += projetil.direcao * 30.0

	get_tree().create_timer(
		intervalo_disparo
	).timeout.connect(_liberar_disparo)


func _liberar_disparo() -> void:
	pode_atirar = true


func _on_body_entered(
	body: Node
) -> void:
	if not controle_ativo:
		return
	if body.name == "LinhaChegada":
		pontuou.emit(player_id)
		if controle_ativo:
			reiniciar_posicao()


func reiniciar_posicao() -> void:
	if not controle_ativo:
		return
	reinicio_pendente = true
	sleeping = false


func definir_posicao_inicial(nova_posicao: Vector2) -> void:
	posicao_inicial = nova_posicao
	global_position = nova_posicao
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0


func receber_impacto(
	direcao: Vector2,
	forca: float
) -> void:
	if not controle_ativo:
		return

	audio_acerto.play()
	if ConfiguracaoJogo.eh_multiplayer():
		vidas -= 1
		if vidas == 0:
			_morrer()
			return
		_notificar_vidas()

	impulso_pendente = (
		direcao.normalized()
		* forca
	)

	tempo_bloqueio = 0.3
	sleeping = false


func _morrer() -> void:
	morto = true
	controle_ativo = false
	pode_atirar = false
	reinicio_pendente = false
	impulso_pendente = Vector2.ZERO
	tempo_bloqueio = 0.0
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	animacao.stop()
	hide()
	set_deferred("freeze", true)
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	tempo_para_renascer = TEMPO_RENASCIMENTO
	_notificar_vidas()


func _renascer() -> void:
	if not morto or partida_encerrada:
		return
	global_position = posicao_inicial
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	impulso_pendente = Vector2.ZERO
	tempo_bloqueio = 0.0
	tempo_para_renascer = 0.0
	vidas = VIDAS_MAXIMAS
	morto = false
	controle_ativo = true
	pode_atirar = true
	collision_layer = camada_colisao_original
	collision_mask = mascara_colisao_original
	freeze = false
	sleeping = false
	show()
	_notificar_vidas()


func _notificar_vidas() -> void:
	vidas_alteradas.emit(player_id, vidas, ceili(tempo_para_renascer))


func encerrar_partida() -> void:
	partida_encerrada = true
	tempo_para_renascer = 0.0
	controle_ativo = false
	linear_velocity = Vector2.ZERO
	animacao.stop()
	freeze = true
	_notificar_vidas()


func aplicar_cor(
	cor_id: StringName
) -> void:
	if usar_cor_galinha:
		animacao.material = ConfiguracaoJogo.criar_material_galinha(cor_id)
	else:
		animacao.material = ConfiguracaoJogo.criar_material_raposa(cor_id)
	
func ser_atropelado() -> void:
	if reinicio_pendente or not controle_ativo:
		return

	audio_colisao.play()
	atropelado.emit(player_id)
	reiniciar_posicao()
	

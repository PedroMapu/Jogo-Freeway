extends Area2D

@export_category("Teleguiado")
@export_range(0.0, 360.0, 5.0) var velocidade_curva: float = 45.0
@export_range(0.0, 300.0, 10.0) var distancia_sem_correcao: float = 120.0

@onready var sprite: Sprite2D = $Sprite
@onready var tempo_vida: Timer = $TempoVida
@onready var notificador: VisibleOnScreenNotifier2D = $Notificador

var direcao := Vector2.UP
var velocidade := 650.0
var forca_impacto := 500.0
var alvo_id := 0
var alvo: Node2D
var seguindo_alvo := false
var atingiu := false


func _ready() -> void:
	add_to_group("projeteis")

	body_entered.connect(_on_body_entered)
	tempo_vida.timeout.connect(queue_free)
	notificador.screen_exited.connect(queue_free)


func configurar(
	nova_direcao: Vector2,
	dono_id: int,
	novo_alvo_id: int,
	textura: Texture2D,
	nova_velocidade: float,
	nova_forca: float
) -> void:
	if nova_direcao == Vector2.ZERO:
		direcao = Vector2.UP
	else:
		direcao = nova_direcao.normalized()

	alvo_id = novo_alvo_id
	velocidade = nova_velocidade
	forca_impacto = nova_forca
	sprite.texture = textura
	alvo = _encontrar_alvo()
	seguindo_alvo = is_instance_valid(alvo)
	if seguindo_alvo:
		var deslocamento := alvo.global_position - global_position
		if not deslocamento.is_zero_approx():
			direcao = deslocamento.normalized()

	collision_layer = 0
	collision_mask = 0

	if dono_id == 1:
		# Ovo: camada 5, detecta somente a raposa.
		set_collision_layer_value(5, true)
		set_collision_mask_value(4, true)
	else:
		# Uva: camada 6, detecta somente a galinha.
		set_collision_layer_value(6, true)
		set_collision_mask_value(1, true)

	rotation = direcao.angle() + PI / 2.0


func _physics_process(delta: float) -> void:
	_atualizar_direcao(delta)
	global_position += direcao * velocidade * delta
	rotation = direcao.angle() + PI / 2.0


func _encontrar_alvo() -> Node2D:
	for jogador: Node in get_tree().get_nodes_in_group("jogadores"):
		if (
			jogador.get("player_id") == alvo_id
			and not jogador.is_queued_for_deletion()
			and jogador.get("controle_ativo")
		):
			return jogador as Node2D
	return null


func _atualizar_direcao(delta: float) -> void:
	if not seguindo_alvo:
		return
	if (
		not is_instance_valid(alvo)
		or not alvo.is_inside_tree()
		or alvo.is_queued_for_deletion()
		or not alvo.get("controle_ativo")
	):
		seguindo_alvo = false
		return

	var deslocamento := alvo.global_position - global_position
	# Perto do alvo ou depois de passar por ele, o tiro segue reto ate sumir.
	if deslocamento.length() <= distancia_sem_correcao or direcao.dot(deslocamento) <= 0.0:
		seguindo_alvo = false
		return

	var angulo := direcao.angle_to(deslocamento)
	var curva_maxima := deg_to_rad(velocidade_curva) * delta
	direcao = direcao.rotated(clampf(angulo, -curva_maxima, curva_maxima)).normalized()


func _on_body_entered(body: Node) -> void:
	if atingiu or is_queued_for_deletion():
		return
	if not body.has_method("receber_impacto"):
		return

	if body.get("player_id") != alvo_id:
		return
	if not body.get("controle_ativo"):
		return

	# Impede um segundo contato enquanto o projétil aguarda ser removido.
	atingiu = true
	set_deferred("monitoring", false)

	body.receber_impacto(
		direcao,
		forca_impacto
	)

	queue_free()

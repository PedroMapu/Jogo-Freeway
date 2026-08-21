extends Area2D

@onready var sprite: Sprite2D = $Sprite
@onready var tempo_vida: Timer = $TempoVida
@onready var notificador: VisibleOnScreenNotifier2D = $Notificador

var direcao := Vector2.UP
var velocidade := 650.0
var forca_impacto := 500.0
var alvo_id := 0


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
	global_position += direcao * velocidade * delta


func _on_body_entered(body: Node) -> void:
	if not body.has_method("receber_impacto"):
		return

	if body.get("player_id") != alvo_id:
		return

	# Impede um segundo contato enquanto o projétil aguarda ser removido.
	set_deferred("monitoring", false)

	body.receber_impacto(
		direcao,
		forca_impacto
	)

	queue_free()

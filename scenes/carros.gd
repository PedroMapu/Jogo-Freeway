extends Area2D

@onready var animacao: AnimatedSprite2D = $Animacao

var velocidade: float = 0.0


func _ready() -> void:
	add_to_group("carros")

	var tipos_carros: PackedStringArray = (
		animacao.sprite_frames.get_animation_names()
	)

	if tipos_carros.is_empty():
		push_error("Nenhuma animação de carro encontrada.")
		return

	var indice: int = randi() % tipos_carros.size()
	var carro: StringName = tipos_carros[indice]

	animacao.animation = carro

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func configurar(nova_velocidade: float) -> void:
	velocidade = nova_velocidade


func _physics_process(delta: float) -> void:
	position.x += velocidade * delta


func _on_body_entered(body: Node) -> void:
	if body.has_method("ser_atropelado"):
		body.ser_atropelado()


func _on_notificador_screen_exited() -> void:
	queue_free()

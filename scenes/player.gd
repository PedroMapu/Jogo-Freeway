extends Area2D

@export var speed: float = 400.0

var screen_size: Vector2
var posicao_inicial: Vector2

signal pontua
signal perdeu_ponto

func _ready() -> void:
	screen_size = get_viewport_rect().size
	posicao_inicial = position
	aplicar_cor(ConfiguracaoJogo.cor_galinha)

func _process(delta: float) -> void:
	var velocity := Input.get_vector("move_left", "move_right", "move_up", "move_down") * speed

	if velocity.length() > 0:
		$Animacao.play()
	else:
		$Animacao.stop()

	if velocity.y > 0:
		$Animacao.animation = "baixo"

	elif velocity.y < 0:
		$Animacao.animation = "cima"

	position += velocity * delta

	position.x = clamp(position.x, 0, screen_size.x)
	position.y = clamp(position.y, 0, screen_size.y)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "LinhaChegada":
		pontua.emit()
	else:
		$AudioColisao.play()
		perdeu_ponto.emit()

	position = posicao_inicial

func aplicar_cor(cor_id: StringName) -> void:
	$Animacao.material = ConfiguracaoJogo.criar_material(cor_id)

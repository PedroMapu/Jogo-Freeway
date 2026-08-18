extends RigidBody2D

func _ready() -> void:
	var tipos_carros = $Animacao.sprite_frames.get_animation_names()
	var carro = tipos_carros[randi() % tipos_carros.size()]
	$Animacao.animation = carro


func _on_notificador_screen_exited() -> void:
	queue_free()

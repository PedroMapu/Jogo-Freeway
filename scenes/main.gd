extends Node2D

const CENA_CARROS = preload("res://scenes/carros.tscn")
const CENA_MENU := "res://scenes/menu_cor.tscn"

var pistas_rapidas = [104, 272, 488]
var pistas_lentas = [160, 216, 324, 384, 438, 544, 600]

var score = 0


func _ready() -> void:
	$AudioTema.play()
	$AudioTema.finished.connect(_reiniciar_musica_jogo)
	$HUD/Mensagem.text = ""
	$HUD/Button.hide()
	randomize()


func _reiniciar_musica_jogo() -> void:
	$AudioTema.play()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_M:
			get_tree().change_scene_to_file(CENA_MENU)


func _on_timer_carros_rapido_timeout() -> void:
	_criar_carro(pistas_rapidas, randf_range(700.0, 710.0))


func _on_timer_carros_lento_timeout() -> void:
	_criar_carro(pistas_lentas, randf_range(300.0, 310.0))


func _criar_carro(pistas: Array, velocidade: float) -> void:
	var novo_carro: RigidBody2D = CENA_CARROS.instantiate()
	add_child(novo_carro)
	var pista: int = pistas.pick_random()
	novo_carro.position = Vector2(-80.0, pista)
	novo_carro.linear_velocity = Vector2(velocidade, 0.0)


func _on_player_pontua() -> void:
	score += 1
	$HUD/Placar.text = str(score)
	$AudioPonto.play()
	
	if score >= 5:
		$AudioTema.stop()
		$AudioVitoria.play()
		$TimerCarrosRapido.stop()
		$TimerCarrosLento.stop()
		$HUD/Mensagem.text = "Player Ganhou!"
		$HUD/Button.show()

func _on_player_perdeu_pontos() -> void:
	if score > 0:
		score = max(score-2,0)
		$HUD/Placar.text = str(score)
		
func _on_hud_reinicia() -> void:
	get_tree().reload_current_scene()


func _on_player_perdeu_ponto() -> void:
	if score > 0:
		score = max(score - 2, 0)
		$HUD/Placar.text = str(score)

extends Control

signal voltar_partida

const CENA_JOGO := "res://scenes/main.tscn"
const TEXTURA_GALINHA: Texture2D = preload(
	"res://galinha/baixo/sprite_0.png"
)
const TEXTURA_RAPOSA: Texture2D = preload(
	"res://fox/baixo/sprite_0.png"
)

const NOMES_GALINHA: Dictionary = {
	&"branca": "BRANCA",
	&"verde": "VERDE",
	&"rosa": "ROSA",
	&"azul": "AZUL"
}

const NOMES_RAPOSA: Dictionary = {
	&"laranja": "LARANJA",
	&"vermelha": "VERMELHA",
	&"azul": "AZUL",
	&"roxa": "ROXA"
}

enum Etapa {
	MODO,
	PERSONAGEM,
	COR_GALINHA,
	COR_RAPOSA
}

@onready var titulo: Label = %Titulo
@onready var subtitulo: Label = %Subtitulo
@onready var conteudo: HBoxContainer = %Conteudo
@onready var selecao_atual: Label = %SelecaoAtual
@onready var botao_voltar: Button = %BotaoVoltar
@onready var botao_creditos: Button = %BotaoCreditos
@onready var botao_confirmar: Button = %BotaoConfirmar
@onready var botao_sair: Button = %BotaoSair
@onready var dica: Label = %Dica
@onready var audio_menu: AudioStreamPlayer = %AudioMenu
@onready var painel_creditos: Control = %PainelCreditos
@onready var botao_fechar_creditos: Button = %BotaoFecharCreditos

var etapa: int = Etapa.MODO
var aberto_durante_partida := false
var modo_temporario: int = ConfiguracaoJogo.ModoJogo.SINGLE_PLAYER
var personagem_temporario: int = ConfiguracaoJogo.Personagem.GALINHA
var cor_galinha_temporaria: StringName = &"branca"
var cor_raposa_temporaria: StringName = &"laranja"

var opcao_atual: Variant
var botoes: Dictionary = {}
var nomes_opcoes: Dictionary = {}


func _ready() -> void:
	modo_temporario = ConfiguracaoJogo.modo_jogo
	personagem_temporario = ConfiguracaoJogo.personagem_single
	cor_galinha_temporaria = ConfiguracaoJogo.cor_galinha
	cor_raposa_temporaria = ConfiguracaoJogo.cor_raposa

	if not audio_menu.finished.is_connected(_reiniciar_musica_menu):
		audio_menu.finished.connect(_reiniciar_musica_menu)

	botao_voltar.pressed.connect(_voltar)
	botao_creditos.pressed.connect(_abrir_creditos)
	botao_confirmar.pressed.connect(_confirmar)
	botao_sair.pressed.connect(_sair_do_jogo)
	botao_fechar_creditos.pressed.connect(_fechar_creditos)
	painel_creditos.hide()
	_mostrar_etapa(Etapa.MODO)


func _reiniciar_musica_menu() -> void:
	audio_menu.play()


func _mostrar_etapa(nova_etapa: int) -> void:
	etapa = nova_etapa
	_limpar_conteudo()
	botao_voltar.visible = etapa != Etapa.MODO or aberto_durante_partida
	botao_voltar.text = (
		"VOLTAR AO JOGO" if etapa == Etapa.MODO and aberto_durante_partida
		else "VOLTAR"
	)

	match etapa:
		Etapa.MODO:
			_mostrar_modos()
		Etapa.PERSONAGEM:
			_mostrar_personagens()
		Etapa.COR_GALINHA:
			_mostrar_cores_galinha()
		Etapa.COR_RAPOSA:
			_mostrar_cores_raposa()

	_atualizar_selecao()
	call_deferred("_focar_opcao_atual")


func _mostrar_modos() -> void:
	titulo.text = "ESCOLHA O MODO DE JOGO"
	subtitulo.text = "UMA CORRIDA SOLO OU UM DUELO LOCAL?"
	dica.text = "NO MULTIPLAYER: GALINHA = WASD/F  |  RAPOSA = SETAS/ENTER"
	botao_confirmar.text = "CONTINUAR"

	_criar_botao_grande(
		ConfiguracaoJogo.ModoJogo.SINGLE_PLAYER,
		"1 JOGADOR\nESCOLHA GALINHA OU RAPOSA"
	)
	_criar_botao_grande(
		ConfiguracaoJogo.ModoJogo.MULTIPLAYER,
		"2 JOGADORES\nGALINHA VS RAPOSA"
	)
	_selecionar_opcao(modo_temporario)


func _mostrar_personagens() -> void:
	titulo.text = "ESCOLHA SEU PERSONAGEM"
	subtitulo.text = "QUEM VAI ATRAVESSAR A ESTRADA?"
	dica.text = "CONTROLES: WASD PARA MOVER  |  F PARA ATIRAR"
	botao_confirmar.text = "CONTINUAR"

	_criar_cartao(
		ConfiguracaoJogo.Personagem.GALINHA,
		"GALINHA",
		TEXTURA_GALINHA,
		ConfiguracaoJogo.criar_material_galinha(cor_galinha_temporaria)
	)
	_criar_cartao(
		ConfiguracaoJogo.Personagem.RAPOSA,
		"RAPOSA",
		TEXTURA_RAPOSA,
		ConfiguracaoJogo.criar_material_raposa(cor_raposa_temporaria)
	)
	_selecionar_opcao(personagem_temporario)


func _mostrar_cores_galinha() -> void:
	titulo.text = "ESCOLHA A COR DA GALINHA"
	subtitulo.text = "JOGADOR 1"
	dica.text = "GALINHA: WASD PARA MOVER  |  F PARA LANÇAR OVO"
	botao_confirmar.text = (
		"CONTINUAR" if modo_temporario == ConfiguracaoJogo.ModoJogo.MULTIPLAYER
		else "JOGAR"
	)

	for cor_id: StringName in NOMES_GALINHA:
		_criar_cartao(
			cor_id,
			NOMES_GALINHA[cor_id],
			TEXTURA_GALINHA,
			ConfiguracaoJogo.criar_material_galinha(cor_id)
		)
	_selecionar_opcao(cor_galinha_temporaria)


func _mostrar_cores_raposa() -> void:
	titulo.text = "ESCOLHA A COR DA RAPOSA"
	subtitulo.text = (
		"JOGADOR 2" if modo_temporario == ConfiguracaoJogo.ModoJogo.MULTIPLAYER
		else "SEU PERSONAGEM"
	)
	dica.text = (
		"RAPOSA: SETAS PARA MOVER  |  ENTER PARA LANÇAR UVA"
		if modo_temporario == ConfiguracaoJogo.ModoJogo.MULTIPLAYER
		else "RAPOSA: WASD PARA MOVER  |  F PARA LANÇAR UVA"
	)
	botao_confirmar.text = "JOGAR"

	for cor_id: StringName in NOMES_RAPOSA:
		_criar_cartao(
			cor_id,
			NOMES_RAPOSA[cor_id],
			TEXTURA_RAPOSA,
			ConfiguracaoJogo.criar_material_raposa(cor_id)
		)
	_selecionar_opcao(cor_raposa_temporaria)


func _criar_botao_grande(id: Variant, texto: String) -> void:
	var botao := Button.new()
	botao.custom_minimum_size = Vector2(440.0, 220.0)
	botao.toggle_mode = true
	botao.text = texto
	botao.add_theme_font_size_override("font_size", 18)
	botao.pressed.connect(_selecionar_opcao.bind(id))
	conteudo.add_child(botao)
	botoes[id] = botao
	nomes_opcoes[id] = texto


func _criar_cartao(
	id: Variant,
	nome: String,
	textura: Texture2D,
	material_preview: Material
) -> void:
	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(245.0, 300.0)

	var coluna := VBoxContainer.new()
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 8)
	painel.add_child(coluna)

	var preview := TextureRect.new()
	preview.custom_minimum_size = Vector2(220.0, 220.0)
	preview.texture = textura
	preview.material = material_preview
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(preview)

	var botao := Button.new()
	botao.custom_minimum_size = Vector2(220.0, 54.0)
	botao.toggle_mode = true
	botao.text = nome
	botao.pressed.connect(_selecionar_opcao.bind(id))
	coluna.add_child(botao)

	conteudo.add_child(painel)
	botoes[id] = botao
	nomes_opcoes[id] = nome


func _selecionar_opcao(id: Variant) -> void:
	opcao_atual = id
	_atualizar_selecao()


func _atualizar_selecao() -> void:
	if not nomes_opcoes.has(opcao_atual):
		return

	var nome_selecionado: String = str(nomes_opcoes[opcao_atual])
	selecao_atual.text = (
		"SELECIONADO: " + nome_selecionado.get_slice("\n", 0)
	)

	for id: Variant in botoes:
		var botao: Button = botoes[id]
		var selecionado: bool = id == opcao_atual
		botao.button_pressed = selecionado
		var prefixo := "> " if selecionado else "  "
		botao.text = prefixo + str(nomes_opcoes[id])


func _confirmar() -> void:
	match etapa:
		Etapa.MODO:
			modo_temporario = int(opcao_atual)
			if modo_temporario == ConfiguracaoJogo.ModoJogo.MULTIPLAYER:
				_mostrar_etapa(Etapa.COR_GALINHA)
			else:
				_mostrar_etapa(Etapa.PERSONAGEM)

		Etapa.PERSONAGEM:
			personagem_temporario = int(opcao_atual)
			if personagem_temporario == ConfiguracaoJogo.Personagem.GALINHA:
				_mostrar_etapa(Etapa.COR_GALINHA)
			else:
				_mostrar_etapa(Etapa.COR_RAPOSA)

		Etapa.COR_GALINHA:
			cor_galinha_temporaria = StringName(opcao_atual)
			if modo_temporario == ConfiguracaoJogo.ModoJogo.MULTIPLAYER:
				_mostrar_etapa(Etapa.COR_RAPOSA)
			else:
				_iniciar_jogo()

		Etapa.COR_RAPOSA:
			cor_raposa_temporaria = StringName(opcao_atual)
			_iniciar_jogo()


func _voltar() -> void:
	match etapa:
		Etapa.MODO:
			if aberto_durante_partida:
				voltar_partida.emit()
		Etapa.PERSONAGEM:
			_mostrar_etapa(Etapa.MODO)
		Etapa.COR_GALINHA:
			if modo_temporario == ConfiguracaoJogo.ModoJogo.MULTIPLAYER:
				_mostrar_etapa(Etapa.MODO)
			else:
				_mostrar_etapa(Etapa.PERSONAGEM)
		Etapa.COR_RAPOSA:
			if modo_temporario == ConfiguracaoJogo.ModoJogo.MULTIPLAYER:
				_mostrar_etapa(Etapa.COR_GALINHA)
			else:
				_mostrar_etapa(Etapa.PERSONAGEM)


func _abrir_creditos() -> void:
	painel_creditos.show()
	botao_fechar_creditos.grab_focus()


func _fechar_creditos() -> void:
	painel_creditos.hide()
	_focar_opcao_atual()


func _sair_do_jogo() -> void:
	get_tree().quit()


func _iniciar_jogo() -> void:
	ConfiguracaoJogo.configurar_partida(
		modo_temporario,
		personagem_temporario,
		cor_galinha_temporaria,
		cor_raposa_temporaria
	)

	var arvore := get_tree()
	var erro := arvore.change_scene_to_file(CENA_JOGO)
	if erro != OK:
		push_error("Não foi possível abrir: " + CENA_JOGO)
	else:
		arvore.paused = false


func _limpar_conteudo() -> void:
	for child: Node in conteudo.get_children():
		conteudo.remove_child(child)
		child.queue_free()
	botoes.clear()
	nomes_opcoes.clear()
	opcao_atual = null


func _focar_opcao_atual() -> void:
	if not is_inside_tree() or not can_process():
		return
	if botoes.has(opcao_atual):
		var botao: Button = botoes[opcao_atual]
		botao.grab_focus()

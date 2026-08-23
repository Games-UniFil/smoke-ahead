extends Node2D

const FogoScene = preload("res://Fogo.tscn")

# Margens de segurança para o spawn (pixels desde a borda)
const SPAWN_MARGIN := 48

@onready var spawn_timer: Timer = $SpawnTimer
@onready var label_pontos: Label = $HUD/MarginContainer/HBoxContainer/LabelPontos
@onready var label_vidas: Label = $HUD/MarginContainer/HBoxContainer/LabelVidas

# Referência ao autoload — acessado via get_node para evitar erro de análise estática
var _global: Node


func _ready() -> void:
	_global = get_node("/root/Global")

	# Reseta stats para cada partida
	_global.pontos = 0
	_global.vidas = 3
	_atualizar_hud()

	# Configura o timer de spawn conforme a dificuldade
	spawn_timer.wait_time = _global.get_spawn_interval()
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	spawn_timer.start()


func _on_spawn_timer_timeout() -> void:
	# Spawna a quantidade de fogos configurada pela dificuldade
	for _i in range(_global.fogos_por_spawn):
		_spawnar_fogo()


func _spawnar_fogo() -> void:
	var fogo = FogoScene.instantiate()

	# Define o tempo de vida ANTES de add_child()
	fogo.life_time = _global.get_fire_lifetime()

	# Posição aleatória dentro da área visível (usa o tamanho real da viewport)
	var vp_rect: Rect2 = get_viewport_rect()
	fogo.position = Vector2(
		randf_range(vp_rect.position.x + SPAWN_MARGIN, vp_rect.end.x - SPAWN_MARGIN),
		randf_range(vp_rect.position.y + SPAWN_MARGIN, vp_rect.end.y - SPAWN_MARGIN)
	)

	# Conecta os sinais
	fogo.fogo_apagado.connect(_on_fogo_apagado)
	fogo.fogo_nao_apagado.connect(_on_fogo_nao_apagado)

	add_child(fogo)


func _on_fogo_apagado() -> void:
	_global.pontos += 1
	_atualizar_hud()


func _on_fogo_nao_apagado() -> void:
	_global.vidas -= 1
	_atualizar_hud()
	if _global.vidas <= 0:
		_game_over()


func _atualizar_hud() -> void:
	label_pontos.text = "Pontos: %d" % _global.pontos
	var coracao_str := ""
	for i in range(_global.vidas):
		coracao_str += "♥ "
	label_vidas.text = coracao_str.strip_edges() if coracao_str != "" else "Sem vidas"


func _game_over() -> void:
	spawn_timer.stop()
	# Remove todos os fogos restantes
	for child in get_children():
		if child is Area2D:
			child.queue_free()
	# Vai para a tela de Game Over
	get_tree().change_scene_to_file("res://GameOver.tscn")

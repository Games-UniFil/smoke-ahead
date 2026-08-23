extends Area2D

## Emitido quando o jogador apaga o fogo com um clique
signal fogo_apagado
## Emitido quando o tempo esgota e o fogo não foi apagado
signal fogo_nao_apagado

## Tempo de vida em segundos — definido externamente pelo spawner antes de add_child()
var life_time: float = 5.0

func _ready() -> void:
	# Conecta e inicia o timer de vida
	var life_timer: Timer = $LifeTimer
	life_timer.wait_time = life_time
	life_timer.one_shot = true
	life_timer.timeout.connect(_on_life_timer_timeout)
	life_timer.start()
	input_pickable = true
	# Inicia a animação de fogo
	$AnimatedSprite2D.play("queimando")


func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_apagar_fogo()


func _apagar_fogo() -> void:
	emit_signal("fogo_apagado")
	queue_free()


func _on_life_timer_timeout() -> void:
	emit_signal("fogo_nao_apagado")
	queue_free()

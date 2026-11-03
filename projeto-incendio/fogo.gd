extends Area2D

## Emitido quando o jogador apaga o fogo com um clique
signal fogo_apagado
## Emitido quando o tempo esgota e o fogo não foi apagado
signal fogo_nao_apagado

## Tempo de vida em segundos — definido externamente pelo spawner antes de add_child()
var life_time: float = 5.0

## Controla se o fogo já está sendo apagado (evita duplo disparo)
var _apagando: bool = false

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
	# Partículas começam desligadas
	$Particulas.emitting = false


func _process(_delta: float) -> void:
	if _apagando:
		return
	var life_timer: Timer = $LifeTimer
	if life_timer.is_stopped():
		return

	var elapsed: float = life_time - life_timer.time_left
	var t: float = elapsed / life_time  # 0.0 → 1.0

	# Piscar começa na segunda metade do tempo de vida
	if t > 0.5:
		# Frequência cresce de 2Hz até 10Hz conforme o tempo passa
		var prog: float = (t - 0.5) / 0.5  # 0.0 → 1.0 na segunda metade
		var freq: float = lerp(2.0, 10.0, prog)
		var alpha: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.001 * freq * TAU)
		$AnimatedSprite2D.modulate.a = clamp(alpha, 0.15, 1.0)
	else:
		$AnimatedSprite2D.modulate.a = 1.0


func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_apagar_fogo()


func _apagar_fogo() -> void:
	if _apagando:
		return
	_apagando = true
	input_pickable = false

	# Dispara as partículas antes de sumir
	$AnimatedSprite2D.visible = false
	$Particulas.emitting = true

	# Emite o sinal de apagado
	emit_signal("fogo_apagado")

	# Aguarda as partículas terminarem antes de destruir o nó
	await $Particulas.finished
	queue_free()


func _on_life_timer_timeout() -> void:
	if _apagando:
		return
	emit_signal("fogo_nao_apagado")
	queue_free()

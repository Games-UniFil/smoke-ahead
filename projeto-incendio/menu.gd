extends Node2D

# Referência aos autoloads
var _global: Node
var _audio: Node

# Volume atual (0 a 10)
var _vol_musica: int = 10
var _vol_sfx: int = 10

# Referências aos nós de UI
@onready var btn_jogar = $UI/Center/PainelPrincipal/Margin/VBox/BtnJogar
@onready var painel_dificuldade = $UI/Center/PainelPrincipal/Margin/VBox/PainelDificuldade
@onready var label_vol_musica = $UI/Center/PainelPrincipal/Margin/VBox/PainelAudio/MarginAudio/VBoxAudio/LinhaMusica/LabelVolMusica
@onready var label_vol_sfx = $UI/Center/PainelPrincipal/Margin/VBox/PainelAudio/MarginAudio/VBoxAudio/LinhaSFX/LabelVolSFX


func _ready() -> void:
	_global = get_node("/root/Global")
	_audio = get_node("/root/AudioManager")

	# Carrega configurações salvas de volume
	if _global.has_meta("vol_musica"):
		_vol_musica = _global.get_meta("vol_musica")
	if _global.has_meta("vol_sfx"):
		_vol_sfx = _global.get_meta("vol_sfx")

	_atualizar_labels_volume()
	_aplicar_volumes()


# ─── Fluxo Jogar -> Dificuldades ──────────────────────────────────────────────

func _on_btn_jogar_pressed() -> void:
	painel_dificuldade.visible = not painel_dificuldade.visible
	if painel_dificuldade.visible:
		btn_jogar.text = "v DIFICULDADE v"
	else:
		btn_jogar.text = "> JOGAR <"


func _on_btn_facil_pressed() -> void:
	_global.aplicar_dificuldade("facil")
	get_tree().change_scene_to_file("res://Jogo.tscn")


func _on_btn_medio_pressed() -> void:
	_global.aplicar_dificuldade("medio")
	get_tree().change_scene_to_file("res://Jogo.tscn")


func _on_btn_dificil_pressed() -> void:
	_global.aplicar_dificuldade("dificil")
	get_tree().change_scene_to_file("res://Jogo.tscn")


func _on_btn_insano_pressed() -> void:
	_global.aplicar_dificuldade("insano")
	get_tree().change_scene_to_file("res://Jogo.tscn")


# ─── Controles de Volume ──────────────────────────────────────────────────────

func _on_btn_musica_menos() -> void:
	_vol_musica = max(0, _vol_musica - 1)
	_atualizar_labels_volume()
	_aplicar_volumes()


func _on_btn_musica_mais() -> void:
	_vol_musica = min(10, _vol_musica + 1)
	_atualizar_labels_volume()
	_aplicar_volumes()


func _on_btn_sfx_menos() -> void:
	_vol_sfx = max(0, _vol_sfx - 1)
	_atualizar_labels_volume()
	_aplicar_volumes()
	_audio.play_sfx_ponto()


func _on_btn_sfx_mais() -> void:
	_vol_sfx = min(10, _vol_sfx + 1)
	_atualizar_labels_volume()
	_aplicar_volumes()
	_audio.play_sfx_ponto()


func _atualizar_labels_volume() -> void:
	label_vol_musica.text = str(_vol_musica)
	label_vol_sfx.text = str(_vol_sfx)


func _aplicar_volumes() -> void:
	_global.set_meta("vol_musica", _vol_musica)
	_global.set_meta("vol_sfx", _vol_sfx)

	var db_musica: float = linear_to_db(float(_vol_musica) / 10.0) if _vol_musica > 0 else -80.0
	var db_sfx: float = linear_to_db(float(_vol_sfx) / 10.0) if _vol_sfx > 0 else -80.0

	_audio.set_music_volume(db_musica)
	_audio.set_sfx_volume(db_sfx)

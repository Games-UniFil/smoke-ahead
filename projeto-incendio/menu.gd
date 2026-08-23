extends Node2D

# Referência ao autoload Global
var _global: Node


func _ready() -> void:
	_global = get_node("/root/Global")


func _on_btn_facil_pressed() -> void:
	_global.aplicar_dificuldade("facil")
	get_tree().change_scene_to_file("res://Jogo.tscn")


func _on_btn_medio_pressed() -> void:
	_global.aplicar_dificuldade("medio")
	get_tree().change_scene_to_file("res://Jogo.tscn")


func _on_btn_dificil_pressed() -> void:
	_global.aplicar_dificuldade("dificil")
	get_tree().change_scene_to_file("res://Jogo.tscn")

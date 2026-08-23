extends Node2D

# Referência ao autoload Global
var _global: Node

# Frases de conscientização exibidas aleatoriamente no game over
const FRASES_CONSCIENTIZACAO: Array[String] = [
	'"Se as pessoas não jogassem cigarros na mata,\najudaria muito no meu trabalho."\n— Bombeiro Florestal',
	'"Um cigarro jogado fora pode destruir\nmilhares de hectares de floresta."\n— Bombeiro Florestal',
	'"A maioria dos incêndios florestais\nnão começa por acidente — começa por descuido."\n— Bombeiro Florestal',
	'"Cada árvore que arde levou décadas\npara crescer. Respeite a natureza."\n— Bombeiro Florestal',
	'"Prevenir um incêndio é sempre\nmais fácil do que apagá-lo."\n— Bombeiro Florestal',
]


func _ready() -> void:
	_global = get_node("/root/Global")

	# Atualiza o recorde antes de exibir
	_global.atualizar_recorde()

	# Preenche os textos na UI
	$UI/VBox/LabelRecorde.text    = "🏆  Recorde: %d pontos" % _global.recorde
	$UI/VBox/LabelPontuacao.text  = "Sua pontuação: %d" % _global.pontos
	$UI/VBox/LabelFrase.text      = FRASES_CONSCIENTIZACAO[randi() % FRASES_CONSCIENTIZACAO.size()]


func _on_btn_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Menu.tscn")

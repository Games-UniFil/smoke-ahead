@tool
extends EditorScript

## Execute via: Script Editor > File > Run  (ou Ctrl+Shift+X)
## Configura o TileSet da floresta e pinta o mapa de tiles na cena Jogo.tscn

func _run() -> void:
	print("=== Configurando TileSet da Floresta ===")
	
	# 1. Cria o TileSet
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	
	# 2. Cria a fonte de atlas com o spritesheet da floresta
	var source := TileSetAtlasSource.new()
	var texture: Texture2D = load("res://FlorestaAssets/forest-palette01-day.png")
	source.texture = texture
	source.texture_region_size = Vector2i(16, 16)
	
	# Adiciona tiles da regio de grama/chão
	# A imagem tem ~16 colunas x 16 linhas de tiles 16x16
	# Baseado na imagem: grama verde está na coluna 12-15, linhas 5-7
	for col in range(16):
		for row in range(16):
			var pos := Vector2i(col, row)
			if source.has_tile(pos):
				continue
			# Só cria tiles onde há conteúdo (evita espaços vazios)
			source.create_tile(pos)
	
	var source_id := ts.add_source(source)
	print("TileSet criado com source_id=%d" % source_id)
	
	# 3. Salva o TileSet como recurso
	ResourceSaver.save(ts, "res://floresta_tileset.tres")
	print("TileSet salvo!")
	
	# 4. Abre a cena do Jogo e aplica o tileset
	var packed := load("res://Jogo.tscn") as PackedScene
	var scene := packed.instantiate()
	
	var chao := scene.get_node("Chao") as TileMapLayer
	var deco := scene.get_node("Decoracao") as TileMapLayer
	
	chao.tile_set = ts
	deco.tile_set = ts
	
	# 5. Pinta o chão de grama
	# Tile de grama clara: col=12, row=7 (canto inf-direito da imagem)
	var GRAMA_COL := 14
	var GRAMA_ROW := 7
	for x in range(0, 82):
		for y in range(0, 46):
			chao.set_cell(Vector2i(x, y), source_id, Vector2i(GRAMA_COL, GRAMA_ROW))
	
	# 6. Adiciona árvores na camada de decoração
	# Copa da árvore: col=0, row=0
	# Tronco da árvore: col=0, row=1
	var arvore_pos := [
		Vector2i(1,1), Vector2i(4,1), Vector2i(7,2), Vector2i(10,1), Vector2i(13,2),
		Vector2i(16,1), Vector2i(20,2), Vector2i(24,1), Vector2i(28,2),
		Vector2i(32,1), Vector2i(36,2), Vector2i(40,1), Vector2i(44,2),
		Vector2i(48,1), Vector2i(52,2), Vector2i(56,1), Vector2i(60,2),
		Vector2i(64,1), Vector2i(68,2), Vector2i(72,1), Vector2i(76,2),
		# Laterais
		Vector2i(0,5), Vector2i(0,10), Vector2i(0,15), Vector2i(0,20),
		Vector2i(0,25), Vector2i(0,30), Vector2i(0,35),
		Vector2i(80,5), Vector2i(80,10), Vector2i(80,15), Vector2i(80,20),
	]
	for pos in arvore_pos:
		deco.set_cell(pos, source_id, Vector2i(0, 0))  # Copa
		deco.set_cell(pos + Vector2i(0,1), source_id, Vector2i(0, 2))  # Tronco
	
	# 7. Salva a cena modificada
	var packed2 := PackedScene.new()
	packed2.pack(scene)
	ResourceSaver.save(packed2, "res://Jogo.tscn")
	scene.free()
	print("Cena Jogo.tscn salva com TileMap configurado!")
	print("=== Concluido! ===")

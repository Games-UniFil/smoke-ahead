extends SceneTree

func _init():
	var img = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var trans = Color(0, 0, 0, 0)
	var red = Color(0.85, 0.15, 0.15, 1.0)
	var dark_red = Color(0.4, 0.05, 0.05, 1.0)
	var white = Color(1.0, 1.0, 1.0, 1.0)
	
	img.fill(trans)
	
	var pattern = [
		" ..XXXX..XXXX.. ",
		" .XXXXXX.XXXXX. ",
		" .XXXXXXXXXXXX. ",
		" .XXXXXXXXXXXX. ",
		" ..XXXXXXXXXX.. ",
		" ...XXXXXXXX... ",
		" ....XXXXXX.... ",
		" .....XXXX..... ",
		" ......XX...... ",
		" .......X...... "
	]
	
	var offset_y = 3
	for y in range(pattern.size()):
		for x in range(pattern[y].length()):
			var c = pattern[y][x]
			if c == 'X':
				img.set_pixel(x, y + offset_y, red)
			elif c == '.':
				# Adding outline if we wanted, but let's just make X the heart
				pass
	
	# Outline
	var outline_pixels = [
		Vector2(2,2), Vector2(3,2), Vector2(4,2), Vector2(5,2), Vector2(10,2), Vector2(11,2), Vector2(12,2), Vector2(13,2),
		Vector2(1,3), Vector2(6,3), Vector2(9,3), Vector2(14,3),
		Vector2(0,4), Vector2(7,4), Vector2(8,4), Vector2(15,4),
		Vector2(0,5), Vector2(15,5),
		Vector2(0,6), Vector2(15,6),
		Vector2(1,7), Vector2(14,7),
		Vector2(2,8), Vector2(13,8),
		Vector2(3,9), Vector2(12,9),
		Vector2(4,10), Vector2(11,10),
		Vector2(5,11), Vector2(10,11),
		Vector2(6,12), Vector2(9,12),
		Vector2(7,13), Vector2(8,13)
	]
	
	for p in outline_pixels:
		if p.x >= 0 and p.x < 16 and p.y >= 0 and p.y < 16:
			img.set_pixel(p.x, p.y, dark_red)
	
	# Highlights
	img.set_pixel(3, 4, white)
	img.set_pixel(4, 4, white)
	
	var err = img.save_png("res://HUDAssets/heart.png")
	if err == OK:
		print("Heart PNG saved successfully!")
	else:
		print("Failed to save Heart PNG, error code: ", err)
	
	quit()

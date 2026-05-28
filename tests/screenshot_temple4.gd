extends SceneTree

# Capture Temple IV (mode couleur actif) après quelques pas du serpent.

func _init() -> void:
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	var packed: PackedScene = load("res://scenes/Main.tscn")
	var inst: Node = packed.instantiate()
	root.add_child(inst)
	await process_frame
	var intro: Control = inst.get_node("Overlays/Intro")
	intro.hide()
	inst.call_deferred("_start_level", 4)
	var tries := 0
	while inst.state.level_data.is_empty() and tries < 600:
		await process_frame
		tries += 1
	# Joue 6 pas en suivant la solution canonique pour avoir un serpent visible
	# et exercer les écailles.
	var sol: Array = inst.state.level_data.solution
	for i in range(1, min(7, sol.size())):
		var prev: Vector2i = sol[i - 1]
		var cur: Vector2i = sol[i]
		var dir: Vector2i = cur - prev
		inst.state.try_move(dir)
		await process_frame
		await process_frame
	for i in 10:
		await process_frame
	var img: Image = root.get_texture().get_image()
	img.save_png("res://temple4_screenshot.png")
	print("Screenshot Temple IV saved, snake size=%d" % inst.state.snake.size())
	quit(0)

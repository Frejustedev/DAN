extends SceneTree

# Charge Main.tscn et enregistre un PNG après 3 frames pour vérification visuelle.

func _init() -> void:
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	var packed: PackedScene = load("res://scenes/Main.tscn")
	if packed == null:
		print("KO: Main.tscn introuvable")
		quit(1)
		return
	var inst: Node = packed.instantiate()
	root.add_child(inst)
	# Attend quelques frames pour le layout
	await process_frame
	await process_frame
	await process_frame
	await process_frame
	var img: Image = root.get_texture().get_image()
	if img == null:
		print("KO: image vide")
		quit(1)
		return
	var ok: int = img.save_png("res://intro_screenshot.png")
	print("Screenshot saved: ok=%s size=%s" % [str(ok), str(img.get_size())])
	quit(0)

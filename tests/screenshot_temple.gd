extends SceneTree

# Charge Main.tscn, déclenche directement le démarrage du Temple I,
# puis enregistre un PNG après quelques frames pour validation visuelle.

func _init() -> void:
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	var packed: PackedScene = load("res://scenes/Main.tscn")
	if packed == null:
		print("KO: Main.tscn introuvable")
		quit(1)
		return
	var inst: Node = packed.instantiate()
	root.add_child(inst)
	# Laisse _ready arriver
	await process_frame
	# Force le démarrage : cache l'intro et lance le Temple I
	var intro: Control = inst.get_node("Overlays/Intro")
	intro.hide()
	# Démarre la coroutine de génération
	inst.call_deferred("_start_level", 1)
	# Attend que la génération finisse (Thread). On poll has_won + level_data.
	var tries := 0
	while inst.state.level_data.is_empty() and tries < 600:
		await process_frame
		tries += 1
	# Quelques frames pour le rendu après chargement
	for i in 8:
		await process_frame
	var img: Image = root.get_texture().get_image()
	if img == null:
		print("KO: image vide")
		quit(1)
		return
	img.save_png("res://temple_screenshot.png")
	print("Screenshot saved (Temple I) : size=%s" % str(img.get_size()))
	quit(0)

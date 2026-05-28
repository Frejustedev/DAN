extends Node

# Force la fenêtre à 720x1280 (mobile portrait) et capture l'intro + un temple.

func _ready() -> void:
	# Force la taille fenêtre
	get_window().size = Vector2i(720, 1280)
	get_window().position = Vector2i(100, 50)
	await get_tree().process_frame
	await get_tree().process_frame
	Store.wipe_save()
	Store.set_setting("tutorial_done", true)
	Store.add_score(1, 8421, 18, 0, false, 24)
	Store.record_victory(1)

	var packed: PackedScene = load("res://scenes/Main.tscn")
	var inst: Node = packed.instantiate()
	get_tree().root.add_child(inst)
	await get_tree().process_frame
	await get_tree().process_frame

	# 1) Capture intro
	get_viewport().get_texture().get_image().save_png("res://mobile_intro.png")
	print("mobile_intro.png ok")

	# 2) Démarre Temple I et capture en jeu
	var intro: Control = inst.get_node("Overlays/Intro")
	intro.hide()
	inst.call_deferred("_start_level", 1)
	var tries := 0
	while inst.state.level_data.is_empty() and tries < 600:
		await get_tree().process_frame
		tries += 1
	for i in 8:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://mobile_temple1.png")
	print("mobile_temple1.png ok")

	# 3) Joue 4 pas et capture
	var sol: Array = inst.state.level_data.solution
	for i in range(1, min(5, sol.size())):
		var d: Vector2i = sol[i] - sol[i - 1]
		inst.state.try_move(d)
		await get_tree().process_frame
		await get_tree().process_frame
	for i in 6:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://mobile_temple1_play.png")
	print("mobile_temple1_play.png ok")

	# 4) Temple IV (color mode)
	Store.wipe_save()
	Store.set_setting("tutorial_done", true)
	inst.queue_free()
	await get_tree().process_frame
	var inst2: Node = packed.instantiate()
	get_tree().root.add_child(inst2)
	await get_tree().process_frame
	inst2.get_node("Overlays/Intro").hide()
	inst2.call_deferred("_start_level", 4)
	tries = 0
	while inst2.state.level_data.is_empty() and tries < 600:
		await get_tree().process_frame
		tries += 1
	for i in 8:
		await get_tree().process_frame
	# Joue 6 pas
	sol = inst2.state.level_data.solution
	for i in range(1, min(7, sol.size())):
		var d: Vector2i = sol[i] - sol[i - 1]
		inst2.state.try_move(d)
		await get_tree().process_frame
		await get_tree().process_frame
	for i in 6:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://mobile_temple4.png")
	print("mobile_temple4.png ok")

	Store.wipe_save()
	await get_tree().process_frame
	get_tree().quit(0)

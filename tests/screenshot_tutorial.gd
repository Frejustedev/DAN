extends Node

func _ready() -> void:
	get_window().size = Vector2i(720, 1280)
	get_window().position = Vector2i(100, 50)
	await get_tree().process_frame
	await get_tree().process_frame
	Store.wipe_save()

	var packed: PackedScene = load("res://scenes/Main.tscn")
	var inst: Node = packed.instantiate()
	get_tree().root.add_child(inst)
	await get_tree().process_frame
	await get_tree().process_frame

	# Capture intro avec polices grosses
	get_viewport().get_texture().get_image().save_png("res://shot_intro.png")
	print("shot_intro.png ok")

	# Lance le tutoriel
	inst.get_node("Overlays/Intro").hide()
	inst.call_deferred("_start_tutorial")
	await get_tree().process_frame
	for i in 12:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://shot_tutorial_1.png")
	print("shot_tutorial_1.png ok (etape 1)")

	# Avance dans le tutoriel : 1 pas vers la droite
	if inst.state != null:
		inst.state.try_move(Vector2i(1, 0))
	await get_tree().process_frame
	for i in 12:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://shot_tutorial_2.png")
	print("shot_tutorial_2.png ok (apres 1er pas)")

	# Temple I en jeu pour voir le HUD complet
	Store.wipe_save()
	Store.set_setting("tutorial_done", true)
	inst.queue_free()
	await get_tree().process_frame
	var inst2: Node = packed.instantiate()
	get_tree().root.add_child(inst2)
	await get_tree().process_frame
	inst2.get_node("Overlays/Intro").hide()
	inst2.call_deferred("_start_level", 4)
	var tries := 0
	while inst2.state.level_data.is_empty() and tries < 600:
		await get_tree().process_frame
		tries += 1
	for i in 10:
		await get_tree().process_frame
	# Joue 5 pas
	var sol: Array = inst2.state.level_data.solution
	for i in range(1, min(6, sol.size())):
		var d: Vector2i = sol[i] - sol[i - 1]
		inst2.state.try_move(d)
		await get_tree().process_frame
		await get_tree().process_frame
	for i in 8:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://shot_temple4.png")
	print("shot_temple4.png ok")

	Store.wipe_save()
	await get_tree().process_frame
	get_tree().quit(0)

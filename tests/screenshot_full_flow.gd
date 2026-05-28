extends Node

# Lance via : godot --path . res://tests/screenshot_full_flow.tscn
# Le script attend que les autoloads soient chargés (il vit dans une scène
# instanciée par le runtime classique), prépare des scores fictifs et capture
# plusieurs overlays.

func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	# Store autoload est dispo ici
	Store.wipe_save()
	Store.add_score(1, 8421, 18, 0, false, 24)
	Store.add_score(1, 9999, 22, 1, true, 24)
	Store.add_score(1, 15500, 28, 2, true, 24)
	Store.record_victory(1)

	# Instancie Main.tscn
	var packed: PackedScene = load("res://scenes/Main.tscn")
	var inst: Node = packed.instantiate()
	get_tree().root.add_child(inst)
	await get_tree().process_frame
	await get_tree().process_frame

	# Capture intro avec "Reprendre Temple 2"
	get_viewport().get_texture().get_image().save_png("res://intro2_screenshot.png")
	print("intro2_screenshot.png ok")

	# Ouvre Scores
	var scores: Control = inst.get_node("Overlays/Scores")
	scores.refresh_tabs()
	scores.show()
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://scores_screenshot.png")
	print("scores_screenshot.png ok")
	scores.hide()

	# Ouvre Trophées
	var trophies: Control = inst.get_node("Overlays/Trophies")
	trophies.refresh()
	trophies.show()
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://trophies_screenshot.png")
	print("trophies_screenshot.png ok")
	trophies.hide()

	# Ouvre Settings
	var settings: Control = inst.get_node("Overlays/Settings")
	settings.show()
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://settings_screenshot.png")
	print("settings_screenshot.png ok")
	settings.hide()

	# Nettoie et quitte
	Store.wipe_save()
	await get_tree().process_frame
	get_tree().quit(0)

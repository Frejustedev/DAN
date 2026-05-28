extends Node

# Captures pour valider V3 : intro avec Tutoriel/Codex, prologue d'acte,
# bulle tutoriel, Codex, et un temple avec timer altars.

func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	Store.wipe_save()
	# Simule un peu de progression
	Store.add_score(1, 8421, 18, 0, false, 24)
	Store.record_victory(1)
	Store.unlock_fragment(1)

	var packed: PackedScene = load("res://scenes/Main.tscn")
	var inst: Node = packed.instantiate()
	get_tree().root.add_child(inst)
	await get_tree().process_frame
	await get_tree().process_frame

	# 1) Intro avec Tutoriel + Codex visible
	get_viewport().get_texture().get_image().save_png("res://v3_intro.png")
	print("v3_intro.png ok")

	# 2) Prologue d'acte (Acte I) — déclenché via _request_start_level
	var story: Control = inst.get_node("Overlays/Story")
	const StoryArcs = preload("res://scripts/StoryArcs.gd")
	story.show_prologue(1, StoryArcs.act_title(1), StoryArcs.act_prologue(1), "Temple 1 — " + StoryArcs.temple_name(1))
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://v3_story.png")
	print("v3_story.png ok")
	story.hide()

	# 3) Tutoriel
	var tutorial: Control = inst.get_node("Overlays/Tutorial")
	tutorial.show()
	tutorial._show_step(0)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://v3_tutorial.png")
	print("v3_tutorial.png ok")
	tutorial.hide()

	# 4) Codex
	var codex: Control = inst.get_node("Overlays/Codex")
	codex.refresh()
	codex.show()
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://v3_codex.png")
	print("v3_codex.png ok")
	codex.hide()

	# 5) Trophées (avec quelques nouveaux trophées)
	var trophies: Control = inst.get_node("Overlays/Trophies")
	trophies.refresh()
	trophies.show()
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("res://v3_trophies.png")
	print("v3_trophies.png ok")
	trophies.hide()

	Store.wipe_save()
	await get_tree().process_frame
	get_tree().quit(0)

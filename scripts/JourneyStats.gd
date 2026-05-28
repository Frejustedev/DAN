extends Control

# Bilan global après la cinématique finale.
# Affiche les statistiques cumulées du voyage de Dan à travers les 100 Temples.

signal closed()

@onready var stats_label: RichTextLabel = $Panel/Stats
@onready var close_btn: Button = $Panel/Close

const StoreScript = preload("res://scripts/Store.gd")


func _ready() -> void:
	hide()
	close_btn.pressed.connect(_on_close)


func present() -> void:
	_refresh()
	modulate = Color(1, 1, 1, 0)
	show()
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.8)


func _refresh() -> void:
	var lines: PackedStringArray = []
	# Calculs
	var total_steps: int = 0
	var total_time_ms: int = 0
	var perfect_count: int = 0
	var pure_count: int = 0
	var played_count: int = 0
	var without_hint: int = 0
	var without_offrande: int = 0
	for k in Store.scores.keys():
		var lst: Array = Store.scores[k] as Array
		if lst.is_empty():
			continue
		played_count += 1
		var best: Dictionary = lst[0]
		total_steps += int(best.moves)
		total_time_ms += int(best.time_ms)
		var off: int = int(best.used_offrandes)
		var used_hint: bool = bool(best.used_hint)
		if off == 0:
			without_offrande += 1
		if not used_hint:
			without_hint += 1
		if off == 0 and not used_hint:
			pure_count += 1
		# "Parfait" : pas <= solution_length + 2 (équivalent au trophée Vif)
		if k in Store.solutions:
			var sol: Array = Store.solutions[k]
			if int(best.moves) <= sol.size() + 1:
				perfect_count += 1
	# Codex + trophées + temples cachés
	var codex_count: int = (Store.stats.get("fragments_unlocked", {}) as Dictionary).size()
	var hidden_count: int = (Store.stats.get("hidden_levels_unlocked", {}) as Dictionary).size()
	var trophies_count: int = 0
	for tr_state in Store.all_trophies():
		if bool(tr_state.unlocked):
			trophies_count += 1

	# Composition du texte
	lines.append("[center][color=#cbb9e8][i]Ce que tu as tracé en marchant le cycle.[/i][/color][/center]\n")
	lines.append("[b]Voyage[/b]")
	lines.append("Temples gagnés : [color=#e9c46a]%d / 100[/color]" % played_count)
	lines.append("Pas du serpent au total : [color=#e9c46a]%d[/color]" % total_steps)
	lines.append("Temps cumulé : [color=#e9c46a]%s[/color]" % StoreScript.format_time(total_time_ms))
	lines.append("")
	lines.append("[b]Discipline[/b]")
	lines.append("Temples sans offrande : [color=#46d8c0]%d[/color]" % without_offrande)
	lines.append("Temples sans indice : [color=#46d8c0]%d[/color]" % without_hint)
	lines.append("Victoires pures (les deux) : [color=#ff6ea9]%d[/color]" % pure_count)
	lines.append("Temples \"vifs\" (≤ solution + 2 pas) : [color=#f4c54f]%d[/color]" % perfect_count)
	lines.append("")
	lines.append("[b]Mémoire[/b]")
	lines.append("Fragments du Codex : [color=#e9c46a]%d / 5[/color]" % codex_count)
	lines.append("Temples cachés découverts : [color=#9b6bff]%d / 4[/color]" % hidden_count)
	lines.append("Trophées débloqués : [color=#e9c46a]%d / 15[/color]" % trophies_count)
	lines.append("")
	# Mot de fin contextuel
	var pure_ratio: float = float(pure_count) / float(max(1, played_count))
	var final_word: String = ""
	if pure_ratio >= 0.7:
		final_word = "[i]Dan ne marche plus en toi. Il [b]est[/b] toi.[/i]"
	elif pure_ratio >= 0.4:
		final_word = "[i]Le serpent te reconnaît. La voie a été belle.[/i]"
	elif played_count >= 100:
		final_word = "[i]Tu as refermé le cycle. Le serpent dort plus profond maintenant.[/i]"
	else:
		final_word = "[i]La spirale ne se ferme jamais vraiment. Reviens.[/i]"
	lines.append("[center][color=#e9c46a]%s[/color][/center]" % final_word)

	stats_label.text = "\n".join(lines)


func _on_close() -> void:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func():
		hide()
		closed.emit())

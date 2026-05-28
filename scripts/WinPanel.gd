extends Control

# Panneau de victoire enrichi : rang dans le podium, temps écoulé,
# liste du top 5 du temple, déclencheurs visuels.

const StoreScript = preload("res://scripts/Store.gd")

@onready var temple_label: Label = $Panel/Title
@onready var stats_label: Label = $Panel/Stats
@onready var badge_label: Label = $Panel/Badge
@onready var podium_label: RichTextLabel = $Panel/Podium
@onready var trophies_label: Label = $Panel/Trophies


func show_stats(level: int, steps: int, used_offrandes: int, pal_count: int,
		elapsed_ms: int = 0, rank: int = -1, top_list: Array = []) -> void:
	badge_label.text = "ᛜ  OUROBOROS  ᛜ"
	if rank == 1:
		temple_label.text = "Record battu !"
	elif rank > 0 and rank <= 5:
		temple_label.text = "Ouroboros refermé  (#%d au podium)" % rank
	else:
		temple_label.text = "Ouroboros refermé"

	var parts: PackedStringArray = []
	parts.append("Temple %d" % level)
	parts.append("Pas : %d" % steps)
	parts.append("Temps : %s" % StoreScript.format_time(elapsed_ms))
	parts.append("Offrandes : %d/3" % used_offrandes)
	if pal_count > 0:
		parts.append("Cycles d'écailles : %d" % pal_count)
	stats_label.text = "\n".join(parts)

	# Podium du temple
	var lines: PackedStringArray = []
	lines.append("[center][b]Podium du temple[/b][/center]")
	if top_list.is_empty():
		lines.append("[center][i]aucun score enregistré[/i][/center]")
	else:
		for i in top_list.size():
			var e: Dictionary = top_list[i]
			var marker: String = "★" if i + 1 == rank else "  "
			lines.append("[code]%s #%d  %3d pas   %s   %d off.[/code]" % [
				marker,
				i + 1,
				int(e.moves),
				StoreScript.format_time(int(e.time_ms)),
				int(e.used_offrandes),
			])
	podium_label.text = "\n".join(lines)

	# Badges spéciaux pour cette manche
	var badges: PackedStringArray = []
	if used_offrandes == 0:
		badges.append("◈ Sans offrande")
	var ran_clean: bool = false
	if rank > 0 and rank <= top_list.size():
		ran_clean = not bool(top_list[rank - 1].used_hint)
	if ran_clean:
		badges.append("◈ Sans indice")
	if badges.is_empty():
		trophies_label.text = ""
		trophies_label.visible = false
	else:
		trophies_label.text = "  ·  ".join(badges)
		trophies_label.visible = true

	show()

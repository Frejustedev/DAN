extends Control

# Table des scores accessible depuis l'intro.
# Onglets : Temple I .. Temple N (limité au max_temple_reached).
# Affiche le top 5 (pas, temps, offrandes, indice ?, date) pour le temple sélectionné.

const StoreScript = preload("res://scripts/Store.gd")

@onready var tabs: TabBar = $Panel/Tabs
@onready var table: RichTextLabel = $Panel/Table
@onready var close_btn: Button = $Panel/Close

const TEMPLE_NAMES := [
	"", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X",
	"XI", "XII", "XIII", "XIV", "XV", "XVI", "XVII", "XVIII", "XIX", "XX",
]


func _ready() -> void:
	tabs.tab_changed.connect(_on_tab_changed)
	close_btn.pressed.connect(func(): hide())
	refresh_tabs()


func refresh_tabs() -> void:
	tabs.clear_tabs()
	# Ajoute un onglet pour chaque temple débloqué ; au moins le Temple I.
	var max_seen: int = max(1, Store.max_temple_reached)
	for level in range(1, max_seen + 1):
		tabs.add_tab("Temple " + TEMPLE_NAMES[level])
	if tabs.tab_count > 0:
		tabs.current_tab = 0
		_refresh_table(1)


func _on_tab_changed(idx: int) -> void:
	_refresh_table(idx + 1)


func _refresh_table(level: int) -> void:
	var lst: Array = Store.get_scores_for(level)
	if lst.is_empty():
		table.text = "[center][i]Aucun score enregistré pour ce temple.[/i][/center]"
		return
	var lines: PackedStringArray = []
	lines.append("[center][b]Podium — Temple %s[/b][/center]" % TEMPLE_NAMES[level])
	lines.append("[code]Rang  Pas    Temps      Offr.  Indice  Date[/code]")
	for i in lst.size():
		var e: Dictionary = lst[i]
		lines.append("[code] #%d  %4d   %s   %d/3   %s   %s[/code]" % [
			i + 1,
			int(e.moves),
			StoreScript.format_time(int(e.time_ms)),
			int(e.used_offrandes),
			"oui" if bool(e.used_hint) else "non",
			str(e.date),
		])
	table.text = "\n".join(lines)

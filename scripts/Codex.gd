extends Control

# Codex Dangbé : affiche les fragments narratifs débloqués.
# Accessible depuis le bouton "Codex" de l'intro.

const MysteriesScript = preload("res://scripts/Mysteries.gd")

@onready var list: RichTextLabel = $Panel/List
@onready var close_btn: Button = $Panel/Close


func _ready() -> void:
	close_btn.pressed.connect(func(): hide())
	refresh()


func refresh() -> void:
	var lines: PackedStringArray = []
	lines.append("[center][b]Codex Dangbé[/b][/center]\n")
	lines.append("[center][i]Cinq fragments à découvrir le long du voyage.[/i][/center]\n")
	var fragments: Array = MysteriesScript.CODEX_FRAGMENTS
	for f in fragments:
		var id: int = int(f.id)
		var title: String = f.title
		var body: String = f.text
		var unlocked: bool = Store.is_fragment_unlocked(id)
		if unlocked:
			lines.append("[color=#e9c46a][b]%s[/b][/color]" % title)
			lines.append("[color=#cbb9e8]%s[/color]\n" % body)
		else:
			lines.append("[color=#5b4f73][b]· Fragment %d — verrouillé[/b][/color]" % id)
			lines.append("[color=#5b4f73][i]Débloqué au Temple %d.[/i][/color]\n" % int(f.unlock_level))
	list.text = "\n".join(lines)

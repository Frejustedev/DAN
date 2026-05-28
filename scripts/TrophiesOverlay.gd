extends Control

# Liste les trophées du joueur. Chaque ligne montre le nom + état (verrouillé/débloqué).

@onready var list: RichTextLabel = $Panel/List
@onready var close_btn: Button = $Panel/Close

const TROPHY_LABELS := {
	"premiere_victoire": ["Premier Ouroboros", "Refermer un cycle pour la première fois."],
	"sans_offrande": ["Discipline du serpent", "Gagner un temple sans annuler."],
	"sans_indice": ["Œil clair", "Gagner un temple sans utiliser l'Indice."],
	"vif": ["Rapide comme Dan", "Gagner en moins de pas que la solution + 2."],
	"temple_x": ["Le passage du seuil", "Atteindre le Temple X."],
	"acte_2": ["L'Éveil des Écailles", "Achever l'Acte I (vingt premiers temples)."],
	"acte_3": ["Les Vents Mouvants", "Achever l'Acte II."],
	"acte_4": ["Le Pacte du Temps", "Achever l'Acte III."],
	"acte_5": ["Le Cycle Total", "Achever l'Acte IV."],
	"tous_les_temples": ["Maître de Dangbé", "Vaincre les 100 Temples."],
	"miroir": ["Le Reflet sur l'Eau", "Découvrir le temple caché du Miroir."],
	"tisserand": ["Le Chant du Tisserand", "Découvrir le temple caché du Tisserand."],
	"anneau_brule": ["L'Anneau Ardent", "Découvrir le temple caché de l'Anneau Brûlé."],
	"ombre": ["L'Ombre derrière la Spirale", "Découvrir le temple caché de l'Ombre."],
	"codex_complet": ["Le Codex Complet", "Réunir les cinq fragments du Codex Dangbé."],
}


func _ready() -> void:
	close_btn.pressed.connect(func(): hide())
	refresh()


func refresh() -> void:
	var lines: PackedStringArray = []
	lines.append("[center][b]Trophées[/b][/center]\n")
	for t in Store.all_trophies():
		var name: String = t.name
		var ok: bool = t.unlocked
		var label_pair = TROPHY_LABELS.get(name, [name, ""])
		var marker: String = "✓" if ok else "·"
		var col: String = "[color=#e9c46a]" if ok else "[color=#5b4f73]"
		lines.append("%s%s  [b]%s[/b][/color]" % [col, marker, label_pair[0]])
		var desc_col: String = "[color=#cbb9e8]" if ok else "[color=#5b4f73]"
		lines.append("    %s%s[/color]\n" % [desc_col, label_pair[1]])
	list.text = "\n".join(lines)

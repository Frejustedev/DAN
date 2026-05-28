class_name DailyMode
extends RefCounted

# Mode Daily : un Temple par jour, identique pour tous les joueurs du monde.
#
# Aucun serveur n'est nécessaire — le seed RNG est dérivé déterministiquement
# de la date UTC, donc deux joueurs qui lancent le Daily le même jour obtiennent
# exactement le même temple (mêmes murs, mêmes autels, même solution canonique).
#
# Le partage social se fait à la Wordle : après une victoire, on copie une
# chaîne stylée dans le presse-papier que le joueur peut envoyer dans WhatsApp,
# Discord, Twitter etc. Personne ne triche parce que la grille est la même
# pour tous, et la difficulté évolue dans la semaine.

# Niveau-cible par jour de la semaine (lundi=1 ... dimanche=7).
# Cycle pensé pour varier les mécanismes :
#   - Lundi (T20) : fin d'Acte I, écailles fraîches
#   - Mardi (T40) : fin d'Acte II, couverture max
#   - Mercredi (T55) : Acte III, Source mobile
#   - Jeudi (T70) : Acte IV, chronos
#   - Vendredi (T85) : Acte V, sol écaillé léger
#   - Samedi (T95) : Acte V, tout combiné
#   - Dimanche (T100) : Ouroboros Suprême
const LEVEL_BY_WEEKDAY := {
	1: 20,   # lun
	2: 40,   # mar
	3: 55,   # mer
	4: 70,   # jeu
	5: 85,   # ven
	6: 95,   # sam
	7: 100,  # dim
}


# Seed RNG dérivé de la date UTC. Identique pour tous les joueurs du même jour.
static func today_seed() -> int:
	var d: Dictionary = Time.get_date_dict_from_system(true)  # UTC
	return int(d.year) * 10000 + int(d.month) * 100 + int(d.day)


# Date du jour au format ISO (UTC).
static func today_str() -> String:
	var d: Dictionary = Time.get_date_dict_from_system(true)
	return "%04d-%02d-%02d" % [int(d.year), int(d.month), int(d.day)]


# Numéro de temple du jour, qui varie selon le jour de la semaine.
static func today_level() -> int:
	var d: Dictionary = Time.get_date_dict_from_system(true)
	# Time.get_date_dict_from_system retourne weekday 0..6 (dim..sam)
	# On convertit en 1..7 (lun..dim).
	var w0: int = int(d.weekday)            # 0 = dimanche, 1 = lundi, ..., 6 = samedi
	var w: int = 7 if w0 == 0 else w0       # 7 = dimanche, 1..6 = lun..sam
	return int(LEVEL_BY_WEEKDAY.get(w, 50))


# Nom français du jour de la semaine.
static func today_weekday_name() -> String:
	var d: Dictionary = Time.get_date_dict_from_system(true)
	var w0: int = int(d.weekday)
	var names := ["dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi"]
	return names[w0]


# Identifiant unique pour ce Daily précis (clé pour le stockage local).
static func today_key() -> String:
	return "daily_" + today_str()


# Génère la chaîne de partage Wordle-like.
# Retourne du texte multi-lignes prêt à coller dans WhatsApp / Discord / Twitter.
static func build_share_string(moves: int, time_ms: int, used_offrandes: int,
		used_hint: bool, mechs_active: Array) -> String:
	var lines: Array = []
	lines.append("🐍 Dan Daily — " + today_str())
	lines.append("Temple %d • %s" % [today_level(), today_weekday_name()])
	lines.append("")
	# Stats principales
	lines.append("🦶 %d pas  ⏱ %s" % [moves, _format_time_short(time_ms)])
	# Offrandes : perles pleines = utilisées, perles vides = préservées
	var perles: String = ""
	for i in 3:
		perles += "🟡" if i < used_offrandes else "⚪"
	lines.append("💎 " + perles + ("  · 𓂀 indice utilisé" if used_hint else "  · œil clair 🌟"))
	# Mécanismes du jour (pictogrammes)
	if not mechs_active.is_empty():
		lines.append("Mécanismes : " + " ".join(mechs_active))
	lines.append("")
	lines.append("https://frejustedev.itch.io/dan")
	return "\n".join(lines)


static func _format_time_short(time_ms: int) -> String:
	var total_s: int = time_ms / 1000
	var m: int = total_s / 60
	var s: int = total_s % 60
	return "%d:%02d" % [m, s]


# Pictogrammes pour la partage selon les mécanismes actifs
static func mechs_for_level(level: int) -> Array:
	var out: Array = []
	if level >= 4:
		out.append("🎨")
	if level >= 41:
		out.append("📍")
	if level >= 61:
		out.append("⏳")
	if level >= 81:
		out.append("🌈")
	return out

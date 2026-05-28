class_name Mysteries
extends RefCounted

# Système de mystères et de temples cachés.
#
# Quêtes latentes (le joueur ne connaît pas les déclencheurs au début) :
#
#   1) "Le Serpent dans le Miroir" — temple caché 101 (M1)
#      Débloqué si : 3 temples consécutifs gagnés Sans Indice ET Sans Offrande.
#
#   2) "Le Tisserand d'Avant" — temple caché 102 (M2)
#      Débloqué si : on tape la séquence ↑↑↓↓←→←→ sur l'écran d'intro
#      (le code Konami du serpent — clin d'œil).
#
#   3) "L'Anneau Brûlé" — temple caché 103 (M3)
#      Débloqué si : on a allumé au moins 20 autels chronomètres au total
#      sans qu'aucun ne meure.
#
#   4) "Le Cycle de l'Ombre" — temple caché 104 (M4)
#      Débloqué si : Temple C terminé.
#
# Chacun débloque un trophée propre + ajoute un fragment au "Codex Dangbé"
# (cinq fragments à découvrir).

const HIDDEN_LEVELS := {
	101: {
		"name": "Le Serpent dans le Miroir",
		"prologue": "Un reflet doré flotte sur l'eau du puits. Pour un instant, "
			+ "ce n'est plus toi qui tiens Dan : c'est Dan qui te tient.",
		"trophy": "miroir",
		"trigger": "perfect_streak_3",
	},
	102: {
		"name": "Le Tisserand d'Avant",
		"prologue": "Dans la nuit des palais d'Abomey, un tisserand chante "
			+ "le serpent avant qu'il ne soit né. Tu marches dans sa berceuse.",
		"trophy": "tisserand",
		"trigger": "konami_code",
	},
	103: {
		"name": "L'Anneau Brûlé",
		"prologue": "Les autels de cendre se souviennent. Ils murmurent : "
			+ "« Tu n'as laissé mourir aucune flamme. Voici la nôtre, ardente. »",
		"trophy": "anneau_brule",
		"trigger": "twenty_timer_perfect",
	},
	104: {
		"name": "Le Cycle de l'Ombre",
		"prologue": "Quand Dangbé s'endort, sa silhouette dessine une seconde "
			+ "spirale, à l'envers, dans le noir. Marche-la — sans la voir.",
		"trophy": "ombre",
		"trigger": "all_100_completed",
	},
}

const CODEX_FRAGMENTS := [
	{
		"id": 1,
		"title": "Fragment 1 — Du Sentier des Cendres",
		"text": "Dan dort. Pour le réveiller, marche le cycle. "
			+ "Tout temple qui ne se ferme pas est un mensonge.",
		"unlock_level": 5,
	},
	{
		"id": 2,
		"title": "Fragment 2 — Du Tisserin",
		"text": "Trois écailles tissent le serpent : rose, or, turquoise. "
			+ "L'aube, le midi, le puits. Suis le rythme — c'est la première loi.",
		"unlock_level": 25,
	},
	{
		"id": 3,
		"title": "Fragment 3 — De la Boussole",
		"text": "La Source ne reste pas où on l'attend. Sens-la dans le silence "
			+ "du temple ; elle est toujours quelque part au seuil.",
		"unlock_level": 45,
	},
	{
		"id": 4,
		"title": "Fragment 4 — Du Sablier",
		"text": "Le temps est un autel. Quand il s'éteint, plus rien ne s'allume. "
			+ "Le serpent doit avoir la hâte de la pluie qui tombe.",
		"unlock_level": 65,
	},
	{
		"id": 5,
		"title": "Fragment 5 — De l'Ouroboros",
		"text": "Dan n'est pas un sentier. Dan est ce qu'on devient quand on "
			+ "marche le cycle. Au bout, ce n'est pas la fin — c'est le commencement.",
		"unlock_level": 100,
	},
]


static func hidden_keys() -> Array:
	return HIDDEN_LEVELS.keys()


static func is_hidden_level(level: int) -> bool:
	return HIDDEN_LEVELS.has(level)


static func hidden_data(level: int) -> Dictionary:
	return HIDDEN_LEVELS.get(level, {})


# --- Détection des déclencheurs ---
# Appelées par Main.gd après chaque victoire pour mettre à jour le Store.

static func check_unlocks_after_victory(level: int, ctx: Dictionary) -> Array:
	# Retourne la liste des niveaux cachés à débloquer.
	# ctx contient : used_offrandes, used_hint, perfect_streak, timer_perfect_count, total_completed.
	var unlocks: Array = []
	if int(ctx.get("perfect_streak", 0)) >= 3:
		unlocks.append(101)
	if int(ctx.get("timer_perfect_count", 0)) >= 20:
		unlocks.append(103)
	if int(ctx.get("total_completed", 0)) >= 100:
		unlocks.append(104)
	return unlocks


# Codex : retourne tous les fragments accessibles selon la progression.
static func unlocked_codex(max_temple: int) -> Array:
	var out: Array = []
	for f in CODEX_FRAGMENTS:
		if max_temple >= int(f.unlock_level):
			out.append(f)
	return out

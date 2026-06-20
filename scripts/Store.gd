extends Node

# Singleton (autoload) de persistance.
# Stocke : progression, scores (top 5 par temple), trophées, paramètres,
# stats utiles aux mystères. Fichier : user://dan_save.cfg.

const SAVE_PATH := "user://dan_save.cfg"
const MAX_SCORES_PER_TEMPLE := 5

const TROPHIES := [
	"premiere_victoire",
	"sans_offrande",
	"sans_indice",
	"vif",
	"temple_x",
	"acte_2",
	"acte_3",
	"acte_4",
	"acte_5",
	"tous_les_temples",
	# Trophées mystères
	"miroir",          # Temple caché 101 gagné
	"tisserand",       # Temple caché 102 gagné
	"anneau_brule",    # Temple caché 103 gagné
	"ombre",           # Temple caché 104 gagné
	"codex_complet",   # 5 fragments du Codex Dangbé débloqués
]

signal high_score(temple: int, rank: int)
signal trophy_unlocked(name: String)
signal hidden_level_unlocked(level: int)
signal fragment_unlocked(fragment_id: int)

var max_temple_reached: int = 1
var scores: Dictionary = {}
var trophies: Dictionary = {}
var solutions: Dictionary = {}   # int(level) -> Array de Vector2i (la solution canonique de la dernière victoire)
var daily_results: Dictionary = {}   # "daily_YYYY-MM-DD" -> {moves, time_ms, used_offrandes, used_hint, level, completed, attempts}
var settings: Dictionary = {
	"sfx": true,
	"music": true,    # ON par défaut si un fichier music existe dans audio/
	"accessibility_symbols": false,
	"tutorial_done": false,
}

# Stats agrégées
var stats: Dictionary = {
	"total_completed": 0,        # nb total de victoires (toutes confondues)
	"perfect_streak": 0,         # nb consécutif Sans Indice + Sans Offrande
	"timer_perfect_count": 0,    # nb d'autels chrono allumés sans expiration
	"konami_unlocked": false,    # code triché entré sur l'intro
	"hidden_levels_unlocked": {},# level -> true
	"fragments_unlocked": {},    # id -> true
	"acts_seen": {},             # act -> true (prologue déjà lu)
}


func _ready() -> void:
	load_data()


# ------------------- I/O -------------------

func load_data() -> void:
	var cfg := ConfigFile.new()
	var err: int = cfg.load(SAVE_PATH)
	if err != OK:
		return
	max_temple_reached = int(cfg.get_value("progress", "max_temple", 1))
	var raw_scores = cfg.get_value("scores", "data", {})
	if typeof(raw_scores) == TYPE_DICTIONARY:
		scores = raw_scores
	var raw_trophies = cfg.get_value("trophies", "data", {})
	if typeof(raw_trophies) == TYPE_DICTIONARY:
		trophies = raw_trophies
	var raw_settings = cfg.get_value("settings", "data", {})
	if typeof(raw_settings) == TYPE_DICTIONARY:
		for k in raw_settings.keys():
			settings[k] = raw_settings[k]
	var raw_stats = cfg.get_value("stats", "data", {})
	if typeof(raw_stats) == TYPE_DICTIONARY:
		for k in raw_stats.keys():
			stats[k] = raw_stats[k]
	# Solutions canoniques (palimpseste + cinématique finale)
	var raw_sol = cfg.get_value("solutions", "data", {})
	if typeof(raw_sol) == TYPE_DICTIONARY:
		# Reconstruit les Vector2i depuis les Arrays sérialisées
		for k in raw_sol.keys():
			var lst = raw_sol[k]
			if typeof(lst) == TYPE_ARRAY:
				var rebuilt: Array = []
				for v in lst:
					if v is Vector2i:
						rebuilt.append(v)
					elif typeof(v) == TYPE_ARRAY and v.size() == 2:
						rebuilt.append(Vector2i(int(v[0]), int(v[1])))
				solutions[int(k)] = rebuilt
	# Historique du mode Daily
	var raw_daily = cfg.get_value("daily", "results", {})
	if typeof(raw_daily) == TYPE_DICTIONARY:
		daily_results = raw_daily


func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "max_temple", max_temple_reached)
	cfg.set_value("scores", "data", scores)
	cfg.set_value("trophies", "data", trophies)
	cfg.set_value("settings", "data", settings)
	cfg.set_value("stats", "data", stats)
	cfg.set_value("solutions", "data", solutions)
	cfg.set_value("daily", "results", daily_results)
	cfg.save(SAVE_PATH)


# Enregistre le résultat d'un Daily (clé = "daily_YYYY-MM-DD")
func record_daily_result(key: String, level: int, moves: int, time_ms: int,
		used_offrandes: int, used_hint: bool, completed: bool) -> void:
	var entry: Dictionary = daily_results.get(key, {
		"attempts": 0, "best_moves": 999999, "best_time_ms": 9999999,
		"completed": false, "level": level
	})
	entry["attempts"] = int(entry.get("attempts", 0)) + 1
	entry["level"] = level
	if completed:
		entry["completed"] = true
		# Garde le meilleur score
		if moves < int(entry.get("best_moves", 999999)):
			entry["best_moves"] = moves
			entry["best_time_ms"] = time_ms
			entry["best_used_offrandes"] = used_offrandes
			entry["best_used_hint"] = used_hint
		elif moves == int(entry.get("best_moves", 999999)) and time_ms < int(entry.get("best_time_ms", 9999999)):
			entry["best_time_ms"] = time_ms
			entry["best_used_offrandes"] = used_offrandes
			entry["best_used_hint"] = used_hint
	daily_results[key] = entry
	save_data()


func get_daily_result(key: String) -> Dictionary:
	return daily_results.get(key, {})


func has_completed_daily(key: String) -> bool:
	var r: Dictionary = daily_results.get(key, {})
	return bool(r.get("completed", false))


# Compte le streak (jours consécutifs avec daily complété).
# Si aujourd'hui pas joué : on regarde hier, avant-hier, etc.
# Le streak se brise au premier jour manqué (sauf aujourd'hui s'il n'est pas encore joué).
func daily_streak() -> int:
	var now: Dictionary = Time.get_date_dict_from_system(true)
	var t: int = Time.get_unix_time_from_datetime_dict(now)
	# Démarre par hier si aujourd'hui pas fini, sinon aujourd'hui
	var today_key: String = "daily_%04d-%02d-%02d" % [int(now.year), int(now.month), int(now.day)]
	var start_offset: int = 0
	if not has_completed_daily(today_key):
		start_offset = 86400   # commence à hier
	var streak: int = 0
	for i in range(0, 365):
		var when: int = t - (start_offset + i * 86400)
		var d: Dictionary = Time.get_date_dict_from_unix_time(when)
		var k: String = "daily_%04d-%02d-%02d" % [int(d.year), int(d.month), int(d.day)]
		if has_completed_daily(k):
			streak += 1
		else:
			break
	return streak


# Indique si on a fait le daily HIER (utile pour message "tu as gardé ton streak")
func did_daily_yesterday() -> bool:
	var now: Dictionary = Time.get_date_dict_from_system(true)
	var t: int = Time.get_unix_time_from_datetime_dict(now)
	var yt: int = t - 86400
	var y: Dictionary = Time.get_date_dict_from_unix_time(yt)
	var k: String = "daily_%04d-%02d-%02d" % [int(y.year), int(y.month), int(y.day)]
	return has_completed_daily(k)


# Enregistre la solution canonique du temple à la victoire
func record_solution(level: int, solution: Array) -> void:
	solutions[level] = solution.duplicate()
	# Note : save_data() est appelé par record_victory juste après



# ------------------- Progression / actes -------------------

func record_victory(temple: int) -> void:
	stats["total_completed"] = int(stats.get("total_completed", 0)) + 1
	# Avancement linéaire
	if temple + 1 > max_temple_reached:
		max_temple_reached = temple + 1
	# Trophées de palier
	if temple >= 1:
		unlock_trophy("premiere_victoire")
	if temple >= 10:
		unlock_trophy("temple_x")
	if temple >= 20:
		unlock_trophy("acte_2")
	if temple >= 40:
		unlock_trophy("acte_3")
	if temple >= 60:
		unlock_trophy("acte_4")
	if temple >= 80:
		unlock_trophy("acte_5")
	if temple >= 100:
		unlock_trophy("tous_les_temples")
	save_data()


func mark_act_seen(act: int) -> void:
	var seen: Dictionary = stats.get("acts_seen", {})
	seen[str(act)] = true
	stats["acts_seen"] = seen
	save_data()


func has_seen_act(act: int) -> bool:
	var seen: Dictionary = stats.get("acts_seen", {})
	return seen.has(str(act))


# ------------------- Scores -------------------

func add_score(temple: int, time_ms: int, moves: int, used_offrandes: int,
		used_hint: bool, solution_length: int) -> Dictionary:
	var entry: Dictionary = {
		"time_ms": time_ms,
		"moves": moves,
		"used_offrandes": used_offrandes,
		"used_hint": used_hint,
		"date": Time.get_datetime_string_from_system(true),
	}
	var key: int = temple
	var list: Array = scores.get(key, []) as Array
	list.append(entry)
	list.sort_custom(func(a, b):
		if int(a.moves) != int(b.moves):
			return int(a.moves) < int(b.moves)
		return int(a.time_ms) < int(b.time_ms))
	while list.size() > MAX_SCORES_PER_TEMPLE:
		list.pop_back()
	scores[key] = list

	# Trophées de manche
	if used_offrandes == 0:
		unlock_trophy("sans_offrande")
	if not used_hint:
		unlock_trophy("sans_indice")
	if moves <= solution_length + 2:
		unlock_trophy("vif")

	# Mise à jour streak parfait
	if used_offrandes == 0 and not used_hint:
		stats["perfect_streak"] = int(stats.get("perfect_streak", 0)) + 1
	else:
		stats["perfect_streak"] = 0

	var rank: int = -1
	for i in list.size():
		if list[i] == entry:
			rank = i
			break
	if rank >= 0 and rank < MAX_SCORES_PER_TEMPLE:
		high_score.emit(temple, rank + 1)

	save_data()
	return {"rank": rank + 1 if rank >= 0 else -1, "list": list.duplicate()}


func get_scores_for(temple: int) -> Array:
	return (scores.get(temple, []) as Array).duplicate()


# ------------------- Stats spécifiques aux mystères -------------------

func record_timer_altar_lit(safe_lit: bool) -> void:
	# safe_lit = true si on a allumé un autel chronomètre AVANT qu'il ne meure.
	if safe_lit:
		stats["timer_perfect_count"] = int(stats.get("timer_perfect_count", 0)) + 1
	else:
		stats["timer_perfect_count"] = 0    # reset si on en perd un
	save_data()


func record_konami() -> void:
	stats["konami_unlocked"] = true
	save_data()


func unlock_hidden_level(level: int) -> void:
	var hl: Dictionary = stats.get("hidden_levels_unlocked", {})
	if not hl.has(str(level)):
		hl[str(level)] = true
		stats["hidden_levels_unlocked"] = hl
		hidden_level_unlocked.emit(level)
		save_data()


func is_hidden_unlocked(level: int) -> bool:
	var hl: Dictionary = stats.get("hidden_levels_unlocked", {})
	return hl.has(str(level))


func unlock_fragment(fragment_id: int) -> void:
	var fl: Dictionary = stats.get("fragments_unlocked", {})
	if not fl.has(str(fragment_id)):
		fl[str(fragment_id)] = true
		stats["fragments_unlocked"] = fl
		fragment_unlocked.emit(fragment_id)
		# Codex complet ?
		if fl.size() >= 5:
			unlock_trophy("codex_complet")
		save_data()


func is_fragment_unlocked(fragment_id: int) -> bool:
	var fl: Dictionary = stats.get("fragments_unlocked", {})
	return fl.has(str(fragment_id))


# ------------------- Trophées -------------------

func unlock_trophy(name: String) -> void:
	if trophies.has(name):
		return
	trophies[name] = true
	trophy_unlocked.emit(name)
	save_data()


func has_trophy(name: String) -> bool:
	return trophies.has(name)


func all_trophies() -> Array:
	var out: Array = []
	for t in TROPHIES:
		out.append({"name": t, "unlocked": trophies.has(t)})
	return out


# ------------------- Paramètres -------------------

func set_setting(key: String, value) -> void:
	settings[key] = value
	save_data()


func get_setting(key: String, default = null):
	return settings.get(key, default)


# ------------------- Reset -------------------

func wipe_save() -> void:
	max_temple_reached = 1
	scores = {}
	trophies = {}
	solutions = {}
	daily_results = {}
	settings = {"sfx": true, "music": true, "accessibility_symbols": false, "tutorial_done": false}
	stats = {
		"total_completed": 0,
		"perfect_streak": 0,
		"timer_perfect_count": 0,
		"konami_unlocked": false,
		"hidden_levels_unlocked": {},
		"fragments_unlocked": {},
		"acts_seen": {},
	}
	save_data()


# ------------------- Helpers -------------------

static func format_time(time_ms: int) -> String:
	var total_s: int = time_ms / 1000
	var m: int = total_s / 60
	var s: int = total_s % 60
	var ms: int = time_ms % 1000
	return "%02d:%02d.%03d" % [m, s, ms]

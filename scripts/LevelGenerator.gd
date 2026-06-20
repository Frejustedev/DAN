class_name LevelGenerator
extends RefCounted

# Génère un temple jouable garanti pour "Dan, le Serpent qui se Mord la Queue".
#
# V3 : 100 temples organisés en 5 actes, avec mécanismes additionnels progressifs :
#   - Acte I  (T 1-20)  : base + mode couleur dès T4
#   - Acte II (T21-40)  : couverture renforcée, plus d'autels
#   - Acte III(T41-60)  : Source mobile (départ ailleurs que (0,0))
#   - Acte IV (T61-80)  : autels chronomètres (s'éteignent après N pas)
#   - Acte V  (T81-100) : couleur exigée sur les cases neutres de la solution
#
# Tous les mécanismes sont compatibles avec la solution canonique stockée :
# rejouer "solution" déclenche victoire dans 100 % des cas (vérifié par
# tests/test_solvability_v2.gd).

const DIRS := [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]

const PAL := [Color("ff6ea9"), Color("f4c54f"), Color("46d8c0")]
const PAL_NAMES := ["rose", "or", "turquoise"]

const MAX_LEVEL := 100

var rng := RandomNumberGenerator.new()
# Réglages lus côté main thread avant l'appel à build_level (depuis Main.gd).
# Le générateur tourne dans un Thread auxiliaire, qui ne peut pas appeler
# Store.get_setting() directement.
var meditation_mode: bool = false
var meditation_factor: float = 1.0   # 1.0 (off) → 3.0 (très détendu)

# --- état de recherche (réinitialisé à chaque essai) ---
var _cols: int
var _rows: int
var _start: Vector2i
var _target: int
var _minlen: int
var _budget: int
var _nodes: int
var _stop: bool
var _best: Array          # Array de Vector2i
var _vis: Dictionary      # Vector2i -> true
var _path: Array          # Array de Vector2i


# ============================================================
# API publique : description de la difficulté par niveau
# ============================================================

static func act_for(level: int) -> int:
	# 1..5
	if level <= 0:
		return 0
	if level <= 20:
		return 1
	if level <= 40:
		return 2
	if level <= 60:
		return 3
	if level <= 80:
		return 4
	return 5


static func has_color_mode(level: int) -> bool:
	return level >= 4


static func has_moving_source(level: int) -> bool:
	return level >= 41


static func has_timer_altars(level: int) -> bool:
	return level >= 61


static func has_neutral_cell_colors(level: int) -> bool:
	return level >= 81


# ============================================================
# Algorithme générateur (Warnsdorff DFS pour la boucle Ouroboros)
# ============================================================

func _adj(a: Vector2i, b: Vector2i) -> bool:
	return absi(a.x - b.x) + absi(a.y - b.y) == 1


func _in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.x < _cols and p.y >= 0 and p.y < _rows


func _in_bounds_at(p: Vector2i, cols: int, rows: int) -> bool:
	return p.x >= 0 and p.x < cols and p.y >= 0 and p.y < rows


func _onward(p: Vector2i) -> int:
	var n := 0
	for d in DIRS:
		var q: Vector2i = p + d
		if _in_bounds(q) and not _vis.has(q):
			n += 1
	return n


# DFS : cherche le plus LONG chemin auto-évitant depuis _start
# qui se termine ADJACENT à _start (la boucle Ouroboros).
func _dfs() -> void:
	if _stop:
		return
	_nodes += 1
	if _nodes > _budget:
		return
	var cur: Vector2i = _path[_path.size() - 1]
	if _path.size() >= _minlen and _adj(cur, _start):
		if _best.is_empty() or _path.size() > _best.size():
			_best = _path.duplicate()
		if _best.size() >= _target:
			_stop = true
			return

	# Tri à clé (onward, bruit) — ordre strict-faible respecté.
	var keyed: Array = []
	for d in DIRS:
		var q: Vector2i = cur + d
		if _in_bounds(q) and not _vis.has(q):
			keyed.append([_onward(q), rng.randf(), q])
	keyed.sort_custom(func(a, b):
		if a[0] != b[0]:
			return a[0] < b[0]
		return a[1] < b[1])
	var opts: Array = []
	for k in keyed:
		opts.append(k[2])
	if rng.randf() < 0.25:
		opts.reverse()
	for nb in opts:
		_vis[nb] = true
		_path.append(nb)
		_dfs()
		if _stop:
			return
		_path.remove_at(_path.size() - 1)
		_vis.erase(nb)


func gen_loop(cols: int, rows: int, start: Vector2i, target: int, minlen: int, budget: int, tries: int) -> Array:
	_cols = cols
	_rows = rows
	_start = start
	_target = target
	_minlen = minlen
	_budget = budget
	_best = []
	for t in tries:
		_nodes = 0
		_stop = false
		_vis = {start: true}
		_path = [start]
		_dfs()
		if not _best.is_empty() and _best.size() >= _target:
			break
	return _best


# ============================================================
# Construction d'un niveau complet
# ============================================================

func build_level(level: int) -> Dictionary:
	# --- 1. Dimensions et paramètres dérivés du niveau ---
	var size: int = min(5 + (level + 1) / 2, 9)
	if level >= 20:
		size = 9
	var cols := size
	var rows := size
	var total := cols * rows

	# Source : (0,0) jusqu'à T40, sinon position aléatoire (mais pas en mur)
	var start: Vector2i = Vector2i(0, 0)
	if has_moving_source(level):
		# Choisit une position aléatoire avec un peu de marge des coins pour varier le jeu.
		start = Vector2i(rng.randi() % cols, rng.randi() % rows)

	# --- 2. Boucle Ouroboros ---
	var loop: Array = []
	var a := 0
	while a < 6 and loop.is_empty():
		# Couverture cible : pousse plus fort sur les actes IV/V
		var base_cov: float = min(0.40 + (level - 1) * 0.018, 0.75)
		var frac: float = base_cov * (1.0 - 0.05 * a)
		var target: int = max(12, int(round(frac * total)))
		var minlen: int = max(10, int(round(target * 0.6)))
		loop = gen_loop(cols, rows, start, target, minlen, 80000, 8)
		a += 1
	if loop.is_empty():
		loop = gen_loop(cols, rows, start, 8, 4, 80000, 10)

	# --- 3. Cellules ouvertes = boucle + épines ---
	var open_set := {}
	for c in loop:
		open_set[c] = true

	# Épines / pièges (créent des jonctions / impasses)
	var num_spurs := 0
	if level >= 3:
		num_spurs = min(2 + (level - 3) / 3, 8)
	elif level == 2:
		num_spurs = 1
	# Acte V : encore +2 épines pour la finale
	if level >= 81:
		num_spurs += 2

	var added := 0
	var guard := 0
	while added < num_spurs and guard < 400:
		guard += 1
		var base: Vector2i = loop[1 + rng.randi() % (loop.size() - 1)]
		var dirs := DIRS.duplicate()
		for i in range(dirs.size() - 1, 0, -1):
			var j := rng.randi() % (i + 1)
			var tmp = dirs[i]
			dirs[i] = dirs[j]
			dirs[j] = tmp
		for d in dirs:
			var q: Vector2i = base + d
			if _in_bounds_at(q, cols, rows) and not open_set.has(q):
				open_set[q] = true
				added += 1
				if rng.randf() < 0.5:
					var d2: Vector2i = DIRS[rng.randi() % 4]
					var q2: Vector2i = q + d2
					if _in_bounds_at(q2, cols, rows) and not open_set.has(q2):
						open_set[q2] = true
				break

	# --- 4. Autels ---
	var num_altars: int = min(3 + level / 8, 8)
	# Renforcement pour les actes 4-5
	if level >= 61:
		num_altars = min(num_altars + 1, 8)

	var color_mode := has_color_mode(level)
	var altars: Array = []      # Array de {cell, color, max_step}
	var amap := {}              # Vector2i -> {color, max_step}  (uniformisé)

	var altar_indices: Array = []
	for i in range(1, num_altars + 1):
		var idx := int(round(float(i) * (loop.size() - 1) / float(num_altars + 1)))
		altar_indices.append(idx)

	# Timer altars : à partir T61, certains autels expirent.
	var timer_density: float = 0.0
	if level >= 81:
		timer_density = 1.0   # tous chronomètres
	elif level >= 61:
		# de 30 % (T61) à 80 % (T80)
		timer_density = 0.30 + 0.50 * float(level - 61) / float(80 - 61)

	# Slack du timer : nombre de pas que le joueur peut "perdre" vis-à-vis du canonique
	# avant que l'autel ne meure. Décroît avec la difficulté.
	var slack: int = max(4, int(round(loop.size() * 0.20 - (level - 60) * 0.1)))
	# Mode Méditation : double le slack pour adoucir la pression du temps.
	# Valeur lue depuis Main avant le démarrage du thread (cf. meditation_mode).
	if meditation_mode:
		slack *= 2
	if meditation_factor > 1.0:
		slack = int(round(float(slack) * meditation_factor))

	for idx in altar_indices:
		var cell: Vector2i = loop[idx]
		if amap.has(cell):
			continue
		var color: int = (idx % 3) if color_mode else -1
		var max_step: int = -1   # -1 = pas de chrono
		if has_timer_altars(level) and rng.randf() < timer_density:
			# La solution canonique atteint l'autel à snake.size() = idx (avant append).
			# On veut max_step >= idx pour que le canonique passe.
			max_step = idx + slack
		var entry: Dictionary = {"cell": cell, "color": color, "max_step": max_step}
		altars.append(entry)
		amap[cell] = {"color": color, "max_step": max_step}

	# --- 5. Couleurs sur cases neutres (Acte V) ---
	# Pour chaque cellule de la solution qui N'EST PAS un autel, on peut lui
	# imposer une couleur égale à son index % 3. Le canonique satisfait par construction.
	var cell_colors: Dictionary = {}   # Vector2i -> int(0..2)
	if has_neutral_cell_colors(level):
		# Densité progressive : T81 = 25 %, T100 = 100 % des cases neutres de la solution.
		var density: float = 0.25 + 0.75 * float(level - 81) / float(100 - 81)
		density = clampf(density, 0.0, 1.0)
		for i in range(1, loop.size()):
			var cell: Vector2i = loop[i]
			if amap.has(cell):
				continue   # autel
			if rng.randf() < density:
				cell_colors[cell] = i % 3

	# --- 6. Métadonnées ---
	var act: int = act_for(level)

	return {
		"level": level,
		"act": act,
		"cols": cols,
		"rows": rows,
		"start": start,
		"open_set": open_set,
		"altars": altars,
		"amap": amap,
		"color_mode": color_mode,
		"cell_colors": cell_colors,
		"has_timer_altars": has_timer_altars(level),
		"has_moving_source": has_moving_source(level),
		"has_neutral_cell_colors": has_neutral_cell_colors(level),
		"solution": loop.duplicate(),
	}

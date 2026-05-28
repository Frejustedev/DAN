extends SceneTree

# Jalon 2 — Preuve de résolubilité BLOQUANTE — V3 (100 niveaux).
#
# Pour chaque temple level=1..100, on génère NB_PER_LEVEL niveaux,
# puis on REJOUE leur "solution" canonique sous le règlement complet :
#   - bornes de grille
#   - open_set
#   - non-croisement
#   - portes de couleur (mode actif si level>=4)
#   - autels chronomètres (level>=61) : interdit d'entrer après max_step
#   - couleurs sur cases neutres (level>=81)
# Et vérifie la victoire :
#   - tous les autels allumés
#   - tête adjacente à la Source
#   - longueur >= 4
#
# Critère d'acceptation :
#   Solvable: 200/200 | fails: 0
#
# Lancement :
#   godot --headless --path . --script res://tests/test_solvability.gd

const NB_PER_LEVEL := 2
const MAX_LEVEL := 100
const DIRS := [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]
const LevelGenScript = preload("res://scripts/LevelGenerator.gd")


func _init() -> void:
	var t0 := Time.get_ticks_msec()
	var gen = LevelGenScript.new()
	gen.rng.seed = 0xDA72E

	var total := 0
	var ok := 0
	var fails := 0
	var fail_details: Array = []
	var slowest_level := 0
	var slowest_ms := 0

	for level in range(1, MAX_LEVEL + 1):
		var lvl_ok := 0
		var lvl_total := 0
		var lvl_t0 := Time.get_ticks_msec()
		for k in NB_PER_LEVEL:
			total += 1
			lvl_total += 1
			var b0 := Time.get_ticks_msec()
			var data: Dictionary = gen.build_level(level)
			var build_ms := Time.get_ticks_msec() - b0
			if build_ms > slowest_ms:
				slowest_ms = build_ms
				slowest_level = level
			var result := _replay_and_verify(data)
			if result.ok:
				ok += 1
				lvl_ok += 1
			else:
				fails += 1
				if fail_details.size() < 10:
					fail_details.append({"level": level, "iter": k, "reason": result.reason})
		var lvl_dt := Time.get_ticks_msec() - lvl_t0
		if level % 5 == 0 or level == 1 or level == MAX_LEVEL:
			print("[temple %3d] %d/%d en %5d ms (acte %d)" % [
				level, lvl_ok, lvl_total, lvl_dt, LevelGenScript.act_for(level)])

	var dt := Time.get_ticks_msec() - t0
	print("---- Dan / Test de résolubilité V3 ----")
	print("Niveaux 1..%d, %d générations par temple, total = %d" % [MAX_LEVEL, NB_PER_LEVEL, total])
	print("Durée totale : %d ms" % dt)
	print("Plus lent observé : Temple %d en %d ms" % [slowest_level, slowest_ms])
	if fails > 0:
		print("--- Échecs (max 10 affichés) ---")
		for fd in fail_details:
			print("  Temple %d, iter %d : %s" % [fd.level, fd.iter, fd.reason])
	print("Solvable: %d/%d | fails: %d" % [ok, total, fails])

	if fails == 0:
		quit(0)
	else:
		quit(1)


func _replay_and_verify(data: Dictionary) -> Dictionary:
	var open_set: Dictionary = data.open_set
	var amap: Dictionary = data.amap
	var color_mode: bool = data.color_mode
	var has_timer_altars: bool = bool(data.get("has_timer_altars", false))
	var has_neutral_colors: bool = bool(data.get("has_neutral_cell_colors", false))
	var cell_colors: Dictionary = data.get("cell_colors", {})
	var start: Vector2i = data.start
	var altars: Array = data.altars
	var solution: Array = data.solution

	if solution.is_empty():
		return {"ok": false, "reason": "solution vide"}
	if solution[0] != start:
		return {"ok": false, "reason": "solution[0] != start"}

	var visited: Dictionary = {start: true}
	var snake: Array = [start]

	for i in range(1, solution.size()):
		var prev: Vector2i = solution[i - 1]
		var cell: Vector2i = solution[i]

		if not open_set.has(cell):
			return {"ok": false, "reason": "hors open_set a i=%d" % i}
		var manh := absi(cell.x - prev.x) + absi(cell.y - prev.y)
		if manh != 1:
			return {"ok": false, "reason": "pas non orthogonal i=%d" % i}
		if visited.has(cell):
			return {"ok": false, "reason": "case deja visitee i=%d" % i}

		# Autel : couleur + chrono
		if amap.has(cell):
			var entry = amap[cell]
			var c: int = -1
			var ms: int = -1
			if typeof(entry) == TYPE_DICTIONARY:
				c = int(entry.get("color", -1))
				ms = int(entry.get("max_step", -1))
			if color_mode and c >= 0:
				var need_c := snake.size() % 3
				if c != need_c:
					return {"ok": false, "reason": "porte couleur autel i=%d (c=%d, need=%d)" % [i, c, need_c]}
			if has_timer_altars and ms >= 0:
				if snake.size() > ms:
					return {"ok": false, "reason": "autel chrono mort i=%d (snake=%d, max=%d)" % [i, snake.size(), ms]}
		# Couleur sur case neutre
		if has_neutral_colors and cell_colors.has(cell):
			var req: int = int(cell_colors[cell])
			var nc := snake.size() % 3
			if req != nc:
				return {"ok": false, "reason": "case neutre couleur i=%d (req=%d, nc=%d)" % [i, req, nc]}

		visited[cell] = true
		snake.append(cell)

	# Tous les autels ?
	for al in altars:
		if not visited.has(al.cell):
			return {"ok": false, "reason": "autel %s eteint" % str(al.cell)}

	var head: Vector2i = snake[snake.size() - 1]
	if absi(head.x - start.x) + absi(head.y - start.y) != 1:
		return {"ok": false, "reason": "tete pas adjacente a la source"}

	if snake.size() < 4:
		return {"ok": false, "reason": "serpent trop court (%d)" % snake.size()}

	return {"ok": true, "reason": ""}

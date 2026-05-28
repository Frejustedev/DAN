class_name DanSolver
extends RefCounted

# Solveur d'indice à la demande (§6) :
#   - solve_from(state, budget) cherche par DFS borné un prochain pas qui
#     permet une continuation gagnante depuis l'état courant.
#   - state est un snapshot émis par GameState.snapshot_for_solver() :
#       { snake, visited, open_set, amap, color_mode, altars, start }
#   - Retourne Vector2i(-99,-99) si rien trouvé sous le budget.

const DIRS := [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]


func solve_from(state: Dictionary, budget: int) -> Vector2i:
	var altar_keys: Array = []
	for al in state.altars:
		altar_keys.append(al.cell)

	var amap: Dictionary = state.amap
	var open_set: Dictionary = state.open_set

	var base_vis: Dictionary = state.visited.duplicate()
	var base_len: int = state.snake.size()
	var cur0: Vector2i = state.snake[state.snake.size() - 1]

	var opts0: Array = []
	for d in DIRS:
		var q: Vector2i = cur0 + d
		if open_set.has(q) and not base_vis.has(q) and _color_ok(amap, q, base_len):
			opts0.append(q)
	opts0.shuffle()

	var nodes := [0]
	for first in opts0:
		var vis: Dictionary = base_vis.duplicate()
		vis[first] = true
		if _search_win(state, first, vis, base_len + 1, altar_keys, open_set, amap, budget, nodes):
			return first
	return Vector2i(-99, -99)


func _color_ok(amap: Dictionary, cell: Vector2i, length: int) -> bool:
	var c = amap.get(cell, "plain")
	if typeof(c) != TYPE_INT:
		return true
	if c < 0:
		return true
	return c == (length % 3)


func _search_win(state: Dictionary, cur: Vector2i, vis: Dictionary, length: int,
		altar_keys: Array, open_set: Dictionary, amap: Dictionary,
		budget: int, nodes: Array) -> bool:
	nodes[0] += 1
	if nodes[0] > budget:
		return false

	# tous les autels allumés ?
	var all_lit := true
	for k in altar_keys:
		if not vis.has(k):
			all_lit = false
			break

	# victoire ?
	var s: Vector2i = state.start
	if all_lit and (absi(cur.x - s.x) + absi(cur.y - s.y)) == 1 and length >= 4:
		return true

	# Construire et trier les options : autels avant le reste (rejoindre les "dettes").
	var keyed: Array = []
	for d in DIRS:
		var q: Vector2i = cur + d
		if open_set.has(q) and not vis.has(q) and _color_ok(amap, q, length):
			var priority := 0
			if altar_keys.has(q):
				priority = -1   # autels d'abord
			keyed.append([priority, randf(), q])
	keyed.sort_custom(func(a, b):
		if a[0] != b[0]:
			return a[0] < b[0]
		return a[1] < b[1])

	for kk in keyed:
		var nb: Vector2i = kk[2]
		vis[nb] = true
		if _search_win(state, nb, vis, length + 1, altar_keys, open_set, amap, budget, nodes):
			return true
		vis.erase(nb)
	return false

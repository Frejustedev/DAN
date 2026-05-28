extends SceneTree

# Version rapide : 1 niveau par temple (100 au total).
# Sert à re-confirmer que rien n'a régressé après des modifs UI/threading.

const MAX_LEVEL := 100
const DIRS := [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]
const LevelGenScript = preload("res://scripts/LevelGenerator.gd")


func _init() -> void:
	var gen = LevelGenScript.new()
	gen.rng.seed = 0xDA72E

	var ok: int = 0
	var fails: int = 0
	for level in range(1, MAX_LEVEL + 1):
		var data: Dictionary = gen.build_level(level)
		var r := _replay(data)
		if r.ok:
			ok += 1
		else:
			fails += 1
			print("[KO] Temple %d : %s" % [level, r.reason])
	print("Solvable: %d/%d | fails: %d" % [ok, MAX_LEVEL, fails])
	quit(0 if fails == 0 else 1)


func _replay(data: Dictionary) -> Dictionary:
	var open_set: Dictionary = data.open_set
	var amap: Dictionary = data.amap
	var color_mode: bool = data.color_mode
	var has_timer_altars: bool = bool(data.get("has_timer_altars", false))
	var has_neutral_colors: bool = bool(data.get("has_neutral_cell_colors", false))
	var cell_colors: Dictionary = data.get("cell_colors", {})
	var start: Vector2i = data.start
	var altars: Array = data.altars
	var solution: Array = data.solution
	var visited: Dictionary = {start: true}
	var snake: Array = [start]
	for i in range(1, solution.size()):
		var cell: Vector2i = solution[i]
		if not open_set.has(cell):
			return {"ok": false, "reason": "hors open_set"}
		if visited.has(cell):
			return {"ok": false, "reason": "deja visite"}
		if amap.has(cell):
			var entry = amap[cell]
			var c: int = -1
			var ms: int = -1
			if typeof(entry) == TYPE_DICTIONARY:
				c = int(entry.get("color", -1))
				ms = int(entry.get("max_step", -1))
			if color_mode and c >= 0 and c != (snake.size() % 3):
				return {"ok": false, "reason": "porte couleur"}
			if has_timer_altars and ms >= 0 and snake.size() > ms:
				return {"ok": false, "reason": "chrono mort"}
		if has_neutral_colors and cell_colors.has(cell):
			if int(cell_colors[cell]) != (snake.size() % 3):
				return {"ok": false, "reason": "case neutre couleur"}
		visited[cell] = true
		snake.append(cell)
	for al in altars:
		if not visited.has(al.cell):
			return {"ok": false, "reason": "autel eteint"}
	var head: Vector2i = snake[snake.size() - 1]
	if absi(head.x - start.x) + absi(head.y - start.y) != 1:
		return {"ok": false, "reason": "pas Ouroboros"}
	if snake.size() < 4:
		return {"ok": false, "reason": "trop court"}
	return {"ok": true, "reason": ""}

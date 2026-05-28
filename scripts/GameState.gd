class_name GameState
extends RefCounted

# État de jeu pour un temple : serpent, légalité des coups, undo, victoire.
# V3 — gère les nouveaux mécanismes : autels chronomètres, source mobile,
# couleurs sur cases neutres.

signal moved(prev_head: Vector2i, new_head: Vector2i)
signal altar_lit(cell: Vector2i)
signal undone(cell_removed: Vector2i)
signal reset_done()
signal won()
signal blocked(reason: String)
signal altar_extinguished(cell: Vector2i)   # animation visuelle

const DIRS := [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]
const MAX_OFFRANDES := 3

var level_data: Dictionary = {}
var snake: Array = []          # Array de Vector2i (queue -> ... -> tête)
var visited: Dictionary = {}   # Vector2i -> true
var offrandes: int = MAX_OFFRANDES
var has_won: bool = false


func load_level(data: Dictionary) -> void:
	level_data = data
	snake = [data.start]
	visited = {data.start: true}
	offrandes = MAX_OFFRANDES
	has_won = false


func reset() -> void:
	if level_data.is_empty():
		return
	snake = [level_data.start]
	visited = {level_data.start: true}
	offrandes = MAX_OFFRANDES
	has_won = false
	reset_done.emit()


func head() -> Vector2i:
	return snake[snake.size() - 1]


func cols() -> int:
	return level_data.get("cols", 0)


func rows() -> int:
	return level_data.get("rows", 0)


func altars() -> Array:
	return level_data.get("altars", [])


func color_mode() -> bool:
	return level_data.get("color_mode", false)


func has_timer_altars() -> bool:
	return level_data.get("has_timer_altars", false)


func has_moving_source() -> bool:
	return level_data.get("has_moving_source", false)


func has_neutral_cell_colors() -> bool:
	return level_data.get("has_neutral_cell_colors", false)


# Couleur du PROCHAIN pas.
func next_color_index() -> int:
	return snake.size() % 3


func lit_count() -> int:
	var n := 0
	for al in altars():
		if visited.has(al.cell):
			n += 1
	return n


# Un autel chronomètre est-il déjà éteint (au moment courant) ?
func is_altar_extinguished(altar_entry: Dictionary) -> bool:
	var max_step: int = int(altar_entry.get("max_step", -1))
	if max_step < 0:
		return false
	if visited.has(altar_entry.cell):
		return false   # déjà allumé, ne peut plus mourir
	# Le seuil : si on tente d'entrer au-delà de max_step, c'est bloqué.
	return snake.size() > max_step


# Liste les autels éteints actuellement (pour rendu UI).
func extinguished_altars() -> Array:
	var out: Array = []
	for al in altars():
		if is_altar_extinguished(al):
			out.append(al)
	return out


# Y a-t-il au moins un autel non encore allumé qui est déjà éteint ?
# Dans ce cas, victoire impossible → le joueur doit reset ou undo.
func has_dead_altar() -> bool:
	for al in altars():
		if int(al.get("max_step", -1)) >= 0 and not visited.has(al.cell):
			if snake.size() > int(al.max_step):
				return true
	return false


func can_enter(cell: Vector2i) -> bool:
	if level_data.is_empty():
		return false
	if cell.x < 0 or cell.x >= cols() or cell.y < 0 or cell.y >= rows():
		return false
	var open_set: Dictionary = level_data.open_set
	if not open_set.has(cell):
		return false
	if visited.has(cell):
		return false

	var amap: Dictionary = level_data.amap
	# Autel coloré non allumé : porte de couleur
	if color_mode() and amap.has(cell):
		var entry = amap[cell]
		# Compatibilité : entry peut être int (ancien format), string "plain",
		# ou Dictionary {color, max_step} (nouveau format).
		var c: int = -1
		var ms: int = -1
		if typeof(entry) == TYPE_DICTIONARY:
			c = int(entry.get("color", -1))
			ms = int(entry.get("max_step", -1))
		elif typeof(entry) == TYPE_INT:
			c = int(entry)
		if c >= 0 and c != next_color_index():
			return false
		# Autel chronomètre éteint = bloqué
		if ms >= 0 and snake.size() > ms:
			return false
	elif amap.has(cell):
		# Autel non coloré mais peut être chrono
		var entry = amap[cell]
		if typeof(entry) == TYPE_DICTIONARY:
			var ms: int = int(entry.get("max_step", -1))
			if ms >= 0 and snake.size() > ms:
				return false

	# Couleur sur cellule neutre (acte V)
	if has_neutral_cell_colors():
		var cell_colors: Dictionary = level_data.get("cell_colors", {})
		if cell_colors.has(cell):
			var required: int = int(cell_colors[cell])
			if required != next_color_index():
				return false

	return true


func legal_dirs() -> Array:
	var out: Array = []
	var h := head()
	for d in DIRS:
		if can_enter(h + d):
			out.append(d)
	return out


func is_trapped() -> bool:
	# Piégé : pas en victoire, plus aucun coup légal, OU autel éteint sans recours.
	if has_won:
		return false
	if has_dead_altar():
		return true
	return legal_dirs().is_empty()


func try_move(dir: Vector2i) -> bool:
	if has_won:
		return false
	if absi(dir.x) + absi(dir.y) != 1:
		return false
	var prev_head := head()
	var new_head: Vector2i = prev_head + dir
	if not can_enter(new_head):
		blocked.emit("coup illegal")
		return false

	var amap: Dictionary = level_data.amap
	var becomes_altar: bool = amap.has(new_head)

	snake.append(new_head)
	visited[new_head] = true
	moved.emit(prev_head, new_head)
	if becomes_altar:
		altar_lit.emit(new_head)

	# Notifier les éventuels autels qui viennent de s'éteindre maintenant.
	for al in altars():
		if not visited.has(al.cell) and is_altar_extinguished(al):
			altar_extinguished.emit(al.cell)

	_check_win()
	return true


func undo() -> bool:
	if has_won:
		return false
	if snake.size() <= 1:
		return false
	if offrandes <= 0:
		blocked.emit("plus d'offrande")
		return false
	var removed: Vector2i = snake[snake.size() - 1]
	snake.remove_at(snake.size() - 1)
	visited.erase(removed)
	offrandes -= 1
	undone.emit(removed)
	return true


func _check_win() -> void:
	if has_won:
		return
	if lit_count() < altars().size():
		return
	var h := head()
	var s: Vector2i = level_data.start
	if absi(h.x - s.x) + absi(h.y - s.y) != 1:
		return
	if snake.size() < 4:
		return
	has_won = true
	won.emit()


func snapshot_for_solver() -> Dictionary:
	return {
		"snake": snake.duplicate(),
		"visited": visited.duplicate(),
		"open_set": level_data.open_set,
		"amap": level_data.amap,
		"color_mode": color_mode(),
		"altars": altars(),
		"start": level_data.start,
		"cell_colors": level_data.get("cell_colors", {}),
		"has_neutral_cell_colors": has_neutral_cell_colors(),
		"has_timer_altars": has_timer_altars(),
	}

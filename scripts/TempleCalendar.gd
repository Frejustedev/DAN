extends Control

# Calendrier visuel des 100 temples en grille 5 actes × 20 temples.
# Chaque cellule prend une couleur selon l'état :
#   - sombre : non atteint
#   - violet pâle : atteint (max_temple_reached > level)
#   - or : gagné une fois
#   - rose : gagné en victoire pure (offrandes==0 et sans indice)
#   - turquoise contour : fragment Codex de cet acte capturé
#   - violet contour : temple caché de cet acte découvert

const ACT_COLORS := [
	Color("ff6ea9"),    # Acte I — rose
	Color("f4c54f"),    # Acte II — or
	Color("46d8c0"),    # Acte III — turquoise
	Color("e07746"),    # Acte IV — terre cuite ardente
	Color("9b6bff"),    # Acte V — violet
]
const ACT_NAMES := ["I", "II", "III", "IV", "V"]
const ACT_LABEL := ["Souffle", "Écailles", "Vents", "Pacte", "Cycle"]


func _ready() -> void:
	set_process(true)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w <= 0 or h <= 0:
		return
	# Marge intérieure
	var pad_x: float = 14.0
	var pad_y: float = 24.0
	var grid_w: float = w - pad_x * 2.0 - 60.0   # 60px à gauche pour les labels d'acte
	var grid_h: float = h - pad_y * 2.0
	var cell_w: float = grid_w / 20.0
	var cell_h: float = grid_h / 5.0
	var origin: Vector2 = Vector2(pad_x + 60.0, pad_y)

	# Labels des actes à gauche
	for act in 5:
		var y: float = origin.y + cell_h * float(act) + cell_h * 0.5
		# Cercle avec couleur de l'acte
		var c: Color = ACT_COLORS[act]
		c.a = 0.65
		draw_circle(Vector2(pad_x + 22, y), 10.0, c)
		# Numéro romain
		draw_string(get_theme_default_font(), Vector2(pad_x + 16, y + 5),
			ACT_NAMES[act], HORIZONTAL_ALIGNMENT_CENTER, -1, 14,
			Color(0.039, 0.024, 0.075, 0.95))

	# Cellules des temples
	var max_t: int = int(Store.max_temple_reached)
	for act in 5:
		for col in 20:
			var level: int = act * 20 + col + 1
			var r := Rect2(origin + Vector2(col * cell_w + 1.0, act * cell_h + 1.0),
				Vector2(cell_w - 2.0, cell_h - 2.0))
			var bg := Color(0.063, 0.039, 0.122, 0.55)
			if level < max_t:
				# Temple atteint
				bg = Color(0.10, 0.07, 0.18, 0.85)
			elif level == max_t:
				# Temple courant — surligné
				bg = Color(0.18, 0.10, 0.32, 0.95)
			draw_rect(r, bg, true)
			# Score state : si on a un score, c'est gagné
			var scores: Array = Store.get_scores_for(level)
			if not scores.is_empty():
				var best: Dictionary = scores[0]
				var pure: bool = int(best.get("used_offrandes", 99)) == 0 and not bool(best.get("used_hint", true))
				var c: Color = ACT_COLORS[act]
				c.a = 0.95 if pure else 0.55
				# Cercle plein au centre de la case
				var center: Vector2 = r.position + r.size * 0.5
				var rad: float = minf(r.size.x, r.size.y) * (0.40 if pure else 0.32)
				draw_circle(center, rad, c)
				if pure:
					# Cœur blanc pour les victoires pures
					draw_circle(center, rad * 0.30, Color(1, 1, 1, 0.85))
			# Bordure fine
			draw_rect(r, Color(0.45, 0.36, 0.6, 0.20), false, 0.8)


func _get_minimum_size() -> Vector2:
	return Vector2(620, 220)

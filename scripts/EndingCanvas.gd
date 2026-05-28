extends Control

# Dessine la superposition des solutions canoniques, à l'envers, en accéléré.
# Chaque solution est tracée comme une spirale qui se déploie depuis sa Source.

const OR := Color("e9c46a")
const ROSE := Color("ff6ea9")
const TURQUOISE := Color("46d8c0")
const VIOLET := Color("9b6bff")

var parent_ref


func _ready() -> void:
	parent_ref = get_parent()


func _draw() -> void:
	if parent_ref == null:
		return
	var sols: Array = parent_ref.solutions_to_play
	if sols.is_empty():
		return
	var index_f: float = parent_ref.current_phase_index()
	var nb_active: int = mini(int(floor(index_f)) + 1, sols.size())
	var center: Vector2 = size * 0.5
	var board_extent: float = minf(size.x, size.y) * 0.42

	# Pour chaque solution, on trouve la grille (taille) et on dessine
	# en projetant ses cellules dans le carré centré [-1, 1].
	# Plusieurs temples sont superposés ; chaque temple a sa propre couleur.
	for i in nb_active:
		var sol: Array = sols[i]
		if sol.is_empty():
			continue
		# Couleur : cycle entre rose / or / turquoise selon l'index du temple
		var hue := fposmod(0.10 + float(i) * 0.04, 1.0)
		var col := Color.from_hsv(hue, 0.65, 1.0)
		# Opacité décroissante pour les anciens, plus marquée pour le plus récent
		var alpha_base: float = 0.10 + 0.15 * (float(i + 1) / nb_active)
		col.a = alpha_base
		# Trouve les bornes de la grille (taille = max coord + 1)
		var max_x: int = 0
		var max_y: int = 0
		for c in sol:
			if c.x > max_x:
				max_x = c.x
			if c.y > max_y:
				max_y = c.y
		var grid_size: int = max(max_x + 1, max_y + 1)
		var cell: float = (board_extent * 2.0) / float(grid_size)
		var origin: Vector2 = center - Vector2(board_extent, board_extent) + Vector2(cell, cell) * 0.5
		# Phase de redessin "à l'envers" : si i est le temple en cours d'animation,
		# on ne montre que la portion (1 - frac) inversée
		var frac_in_temple: float = clampf(index_f - float(i), 0.0, 1.0)
		# Combien de segments dessiner (à l'envers) ?
		var total_segs: int = sol.size() - 1
		var to_draw: int = int(round(total_segs * frac_in_temple))
		if to_draw <= 0:
			continue
		# Dessine du dernier vers le premier (effet "rembobinage")
		var width: float = maxf(1.4, cell * 0.18)
		for j in range(total_segs, total_segs - to_draw, -1):
			if j <= 0:
				break
			var a: Vector2i = sol[j - 1]
			var b: Vector2i = sol[j]
			var pa: Vector2 = origin + Vector2(a.x, a.y) * cell
			var pb: Vector2 = origin + Vector2(b.x, b.y) * cell
			draw_line(pa, pb, col, width, true)

	# Marqueur central : Ouroboros stylisé qui apparaît à mesure que la
	# phase avance
	var progress: float = clampf(float(nb_active) / float(max(1, sols.size())), 0.0, 1.0)
	var r := minf(size.x, size.y) * 0.04 * (0.5 + progress * 0.5)
	var alpha_or: float = 0.30 + 0.70 * progress
	draw_arc(center, r, 0, TAU, 48, Color(OR.r, OR.g, OR.b, alpha_or), 2.0, true)
	draw_circle(center, r * 0.4, Color(OR.r, OR.g, OR.b, alpha_or))

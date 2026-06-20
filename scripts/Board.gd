extends Node2D

# Rendu et entrées tactiles du plateau du temple.
# Reçoit l'instance GameState via le parent (Main.gd) et redessine chaque frame.

const PaletteScript = preload("res://scripts/Palette.gd")
const ParticlesFx = preload("res://scripts/ParticlesFx.gd")

# La couleur définie dans le projet ne charge pas Palette comme const directement,
# alors on copie les valeurs ici pour rendre Board autonome côté outils.
const PAL := [Color("ff6ea9"), Color("f4c54f"), Color("46d8c0")]
const OR := Color("e9c46a")
const VIOLET := Color("9b6bff")
const ENCRE := Color("cbb9e8")
const WALL := Color(0.06, 0.04, 0.11, 1.0)
const FLOOR := Color(0.12, 0.07, 0.22, 1.0)
const FLOOR_GLOW := Color(0.18, 0.11, 0.32, 0.5)
const GRID := Color(0.45, 0.36, 0.6, 0.18)
const HALO_VIOLET := Color(0.608, 0.42, 1.0, 0.35)

# state est une instance GameState ; typé Variant pour éviter une dépendance
# de parsing avec le class_name au démarrage.
var state = null
var hint_provider: Callable        # () -> Vector2i ; injecté par Main
var board_size: Vector2 = Vector2(720, 720)
var board_origin: Vector2 = Vector2.ZERO
var cell_size: float = 56.0

# Animations / effets
var step_anim_t: float = 1.0   # 0..1, 1=fin (pas d'anim)
var step_anim_from: Vector2 = Vector2.ZERO
var step_anim_to: Vector2 = Vector2.ZERO
var step_anim_duration: float = 0.10
var altar_bursts: Array = []   # [{cell, t}]
var hint_pulse_t: float = 0.0
var hint_pulse_cell: Vector2i = Vector2i(-1, -1)
var intro_pulse_t: float = 0.0
var blocked_flash_t: float = 0.0
var ouroboros_t: float = 0.0
var ouroboros_active: bool = false
var revealed_solution: Array = []   # Array de Vector2i si "Voir la solution" activé

# Entrées tactiles
var _touch_start: Vector2 = Vector2.ZERO
var _touch_active: bool = false
const SWIPE_THRESH := 14.0

signal step_requested(dir: Vector2i)
signal undo_requested()


func _ready() -> void:
	set_process(true)
	set_process_input(true)
	get_viewport().size_changed.connect(_compute_layout)
	_compute_layout()


func _process(delta: float) -> void:
	if step_anim_t < 1.0:
		step_anim_t = minf(1.0, step_anim_t + delta / step_anim_duration)
	for b in altar_bursts:
		b.t = minf(1.0, float(b.t) + delta / 0.55)
	# nettoie les rafales terminées
	altar_bursts = altar_bursts.filter(func(b): return float(b.t) < 1.0)
	if hint_pulse_t > 0.0:
		hint_pulse_t = maxf(0.0, hint_pulse_t - delta / 1.3)
	if intro_pulse_t > 0.0:
		intro_pulse_t = maxf(0.0, intro_pulse_t - delta / 0.9)
	if blocked_flash_t > 0.0:
		blocked_flash_t = maxf(0.0, blocked_flash_t - delta / 0.25)
	if ouroboros_active:
		ouroboros_t = minf(1.0, ouroboros_t + delta / 1.5)
	queue_redraw()


func refresh_from_level() -> void:
	_compute_layout()
	step_anim_t = 1.0
	altar_bursts.clear()
	hint_pulse_t = 0.0
	hint_pulse_cell = Vector2i(-1, -1)
	intro_pulse_t = 0.0
	blocked_flash_t = 0.0
	ouroboros_active = false
	ouroboros_t = 0.0
	revealed_solution = []
	queue_redraw()


func show_full_solution(sol: Array) -> void:
	revealed_solution = sol.duplicate()
	queue_redraw()


func _compute_layout() -> void:
	if state == null:
		return
	var data: Dictionary = state.level_data
	if data.is_empty():
		return
	var vp: Vector2 = get_viewport_rect().size
	var c: int = int(state.cols())
	var r: int = int(state.rows())
	if c <= 0 or r <= 0:
		return
	# Réserve : ~190px en haut (HUD + chuchotement + statusrow), ~250px en bas (DPad + boutons).
	var top_reserved: float = 200.0
	var bottom_reserved: float = 240.0
	var avail_w: float = vp.x * 0.94
	var avail_h: float = maxf(200.0, vp.y - top_reserved - bottom_reserved)
	var max_cs: float = minf(avail_w / float(c), avail_h / float(r))
	cell_size = floor(max_cs)
	if cell_size < 18.0:
		cell_size = 18.0
	board_size = Vector2(c, r) * cell_size
	# Centre horizontal ET vertical (dans l'aire disponible) — surtout utile en
	# portrait quand le plateau est carré et avail_h > board_size.y.
	var vertical_extra: float = maxf(0.0, avail_h - board_size.y)
	board_origin = Vector2(
		(vp.x - board_size.x) * 0.5,
		top_reserved + vertical_extra * 0.5
	)


func cell_to_pos(cell: Vector2i) -> Vector2:
	return board_origin + Vector2(cell.x + 0.5, cell.y + 0.5) * cell_size


# ---------- Callbacks publics ----------

func animate_head_step() -> void:
	if state == null or int(state.snake.size()) < 2:
		return
	var n: int = int(state.snake.size())
	step_anim_from = cell_to_pos(state.snake[n - 2])
	step_anim_to = cell_to_pos(state.snake[n - 1])
	step_anim_t = 0.0


func play_altar_burst(cell: Vector2i) -> void:
	altar_bursts.append({"cell": cell, "t": 0.0})
	# particules : couleur de l'autel si coloré, sinon or
	var pos: Vector2 = cell_to_pos(cell)
	var col: Color = OR
	if state != null and state.level_data.has("amap"):
		var amap: Dictionary = state.level_data.amap
		if amap.has(cell):
			var c = amap[cell]
			if typeof(c) == TYPE_INT and c >= 0 and c < 3:
				col = PAL[c]
	ParticlesFx.make_altar_burst(self, pos, col)


func play_hint_pulse(cell: Vector2i) -> void:
	hint_pulse_cell = cell
	hint_pulse_t = 1.0


func play_intro_pulse() -> void:
	intro_pulse_t = 1.0


func flash_blocked() -> void:
	blocked_flash_t = 1.0
	if state != null and not state.snake.is_empty():
		ParticlesFx.make_blocked_puff(self, cell_to_pos(state.head()))


func play_ouroboros_close() -> void:
	ouroboros_active = true
	ouroboros_t = 0.0
	if state != null and not state.snake.is_empty():
		ParticlesFx.make_ouroboros_burst(self, cell_to_pos(state.level_data.start))


func play_altar_death(cell: Vector2i) -> void:
	# Animation : croisillon rouge qui s'efface, particules grises.
	altar_bursts.append({"cell": cell, "t": 0.0, "death": true})
	ParticlesFx.make_blocked_puff(self, cell_to_pos(cell))


# ---------- Entrées tactiles / souris ----------

func _input(event: InputEvent) -> void:
	if state == null or bool(state.has_won):
		return
	if event is InputEventScreenTouch:
		var et: InputEventScreenTouch = event
		if et.pressed:
			_touch_start = et.position
			_touch_active = true
		else:
			if _touch_active:
				_touch_active = false
				var delta: Vector2 = et.position - _touch_start
				_resolve_swipe_or_tap(et.position, delta)
	elif event is InputEventScreenDrag:
		var ed: InputEventScreenDrag = event
		if _touch_active:
			var delta: Vector2 = ed.position - _touch_start
			if delta.length() >= SWIPE_THRESH:
				_emit_step_from_vec(delta)
				_touch_active = false
	elif event is InputEventMouseButton:
		var em: InputEventMouseButton = event
		if em.button_index == MOUSE_BUTTON_LEFT:
			if em.pressed:
				_touch_start = em.position
				_touch_active = true
			else:
				if _touch_active:
					_touch_active = false
					var delta: Vector2 = em.position - _touch_start
					_resolve_swipe_or_tap(em.position, delta)


func _resolve_swipe_or_tap(pos: Vector2, delta: Vector2) -> void:
	if delta.length() >= SWIPE_THRESH:
		_emit_step_from_vec(delta)
		return
	# Tap : déduit la direction depuis la tête
	var head_cell: Vector2i = state.head()
	var head_pos: Vector2 = cell_to_pos(head_cell)
	var diff: Vector2 = pos - head_pos
	if absf(diff.x) > absf(diff.y):
		var sx: int = 1 if diff.x > 0 else -1
		step_requested.emit(Vector2i(sx, 0))
	else:
		var sy: int = 1 if diff.y > 0 else -1
		step_requested.emit(Vector2i(0, sy))


func _emit_step_from_vec(v: Vector2) -> void:
	if absf(v.x) > absf(v.y):
		var sx: int = 1 if v.x > 0 else -1
		step_requested.emit(Vector2i(sx, 0))
	else:
		var sy: int = 1 if v.y > 0 else -1
		step_requested.emit(Vector2i(0, sy))


# ---------- Dessin ----------

func _draw() -> void:
	if state == null:
		return
	var data: Dictionary = state.level_data
	if data.is_empty():
		return

	var cs: float = cell_size
	var c: int = int(state.cols())
	var r: int = int(state.rows())
	var open_set: Dictionary = data.open_set
	var amap: Dictionary = data.amap
	var start: Vector2i = data.start

	var cell_colors: Dictionary = state.level_data.get("cell_colors", {})

	# ----- Ornements latéraux (motifs serpentins) -----
	_draw_side_ornaments()

	# ----- Palimpseste : traces très pâles des solutions canoniques précédentes -----
	_draw_palimpsest()

	# Cellules : murs vs sol vs cases neutres colorées
	for y in r:
		for x in c:
			var cell := Vector2i(x, y)
			var p := board_origin + Vector2(x, y) * cs
			var rect := Rect2(p, Vector2(cs, cs))
			if open_set.has(cell):
				draw_rect(rect.grow(-1.5), FLOOR, true)
				draw_rect(rect.grow(-1.5), FLOOR_GLOW, false, 1.0)
				# Couleur sur case neutre (Acte V)
				if cell_colors.has(cell):
					var ci: int = int(cell_colors[cell])
					if ci >= 0 and ci < 3:
						var pc: Color = PAL[ci]
						# Triangle/marque de couleur dans le coin
						var corner := p + Vector2(cs * 0.50, cs * 0.50)
						# Cercle indicatif au centre, semi-transparent
						draw_circle(corner, cs * 0.13, Color(pc.r, pc.g, pc.b, 0.40))
						# Bord coloré subtil
						draw_rect(rect.grow(-3.5), Color(pc.r, pc.g, pc.b, 0.35), false, 1.4)
			else:
				draw_rect(rect.grow(-2.0), WALL, true)
				draw_circle(p + Vector2(cs, cs) * 0.5, maxf(1.0, cs * 0.03), Color(0.3, 0.22, 0.45, 0.35))
			draw_rect(rect, GRID, false, 0.8)

	# Source : spirale d'Archimède tournante
	_draw_source(start)

	# Autels (octogrammes)
	for al in state.altars():
		_draw_altar(al)

	# "Voir la solution" : trace dorée pointillée sur tout le chemin canonique
	if not revealed_solution.is_empty():
		var dash_t: float = Time.get_ticks_msec() * 0.0025
		var dash_alpha: float = 0.55 + 0.20 * sin(dash_t * 2.0)
		var seg_color: Color = Color(OR.r, OR.g, OR.b, dash_alpha)
		for i in range(1, revealed_solution.size()):
			var a: Vector2i = revealed_solution[i - 1]
			var b: Vector2i = revealed_solution[i]
			# Pointillé : on dessine un segment court entre les deux centres
			var pa: Vector2 = cell_to_pos(a)
			var pb: Vector2 = cell_to_pos(b)
			var mid: Vector2 = (pa + pb) * 0.5
			draw_line(pa.lerp(mid, 0.15), pa.lerp(mid, 0.85), seg_color, cs * 0.06, true)
			draw_line(mid.lerp(pb, 0.15), mid.lerp(pb, 0.85), seg_color, cs * 0.06, true)
		# Marqueur d'arrivée
		if revealed_solution.size() > 1:
			var last: Vector2 = cell_to_pos(revealed_solution[revealed_solution.size() - 1])
			draw_arc(last, cs * 0.35, 0, TAU, 48, seg_color, 1.6, true)

	# Indice : anneau turquoise pulsant
	if hint_pulse_t > 0.0 and hint_pulse_cell.x >= 0:
		var hpos: Vector2 = cell_to_pos(hint_pulse_cell)
		var rad: float = cs * (0.46 + 0.08 * sin(Time.get_ticks_msec() * 0.008))
		var a: float = 0.45 + 0.35 * hint_pulse_t
		draw_arc(hpos, rad, 0, TAU, 64, Color(PAL[2].r, PAL[2].g, PAL[2].b, a), 3.0, true)
		draw_arc(hpos, rad * 0.7, 0, TAU, 64, Color(PAL[2].r, PAL[2].g, PAL[2].b, a * 0.6), 1.5, true)

	# Serpent
	_draw_snake()

	# Flash de coup illégal (anneau rouge violet)
	if blocked_flash_t > 0.0:
		var bpos: Vector2 = cell_to_pos(state.head())
		var ba: float = 0.4 * blocked_flash_t
		draw_arc(bpos, cs * 0.52, 0, TAU, 48, Color(1, 0.4, 0.5, ba), 3.0, true)

	# Intro pulse autour de la Source
	if intro_pulse_t > 0.0:
		var sp: Vector2 = cell_to_pos(start)
		var ra: float = cs * (0.5 + (1.0 - intro_pulse_t) * 0.5)
		var pa: float = intro_pulse_t * 0.7
		draw_arc(sp, ra, 0, TAU, 64, Color(VIOLET.r, VIOLET.g, VIOLET.b, pa), 2.5, true)


func _draw_source(start_cell: Vector2i) -> void:
	var center: Vector2 = cell_to_pos(start_cell)
	var cs: float = cell_size
	var mobile_source: bool = false
	if state != null:
		mobile_source = bool(state.has_moving_source())
	# halo
	var halo_r: float = cs * 0.46
	for i in 6:
		var k: float = float(i) / 6.0
		var halo_alpha: float = 0.07 * (1.0 - k)
		# Source mobile : halo plus marqué pour qu'on la repère vite
		if mobile_source:
			halo_alpha *= 1.8
		draw_arc(center, halo_r * (0.4 + k * 0.6), 0, TAU, 48,
			Color(VIOLET.r, VIOLET.g, VIOLET.b, halo_alpha),
			cs * 0.06, true)

	# Anneau or pulsant supplémentaire pour la Source mobile
	if mobile_source:
		var pulse: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.003)
		var pr: float = cs * (0.55 + 0.10 * pulse)
		draw_arc(center, pr, 0, TAU, 48,
			Color(OR.r, OR.g, OR.b, 0.25 + 0.20 * pulse), 1.6, true)
		# Quatre traits cardinaux fins pour ancrer visuellement la position
		var tip: float = cs * 0.75
		var inner: float = cs * 0.62
		var col := Color(OR.r, OR.g, OR.b, 0.40 + 0.25 * pulse)
		draw_line(center + Vector2(inner, 0), center + Vector2(tip, 0), col, 1.4, true)
		draw_line(center + Vector2(-inner, 0), center + Vector2(-tip, 0), col, 1.4, true)
		draw_line(center + Vector2(0, inner), center + Vector2(0, tip), col, 1.4, true)
		draw_line(center + Vector2(0, -inner), center + Vector2(0, -tip), col, 1.4, true)
	# spirale (Archimède)
	var t_now: float = Time.get_ticks_msec() * 0.0015
	var pts: PackedVector2Array = []
	var n: int = 64
	for i in n + 1:
		var k: float = float(i) / n
		var ang: float = k * TAU * 2.0 + t_now
		var rad: float = cs * 0.07 + k * cs * 0.32
		pts.append(center + Vector2(cos(ang), sin(ang)) * rad)
	for i in pts.size() - 1:
		draw_line(pts[i], pts[i + 1], Color(OR.r, OR.g, OR.b, 0.85), 2.4, true)
	draw_circle(center, cs * 0.06, OR)


func _draw_altar(al: Dictionary) -> void:
	var cell: Vector2i = al.cell
	var color_idx: int = int(al.color)
	var max_step: int = int(al.get("max_step", -1))
	var pos: Vector2 = cell_to_pos(cell)
	var cs: float = cell_size
	var lit: bool = state.visited.has(cell)
	var dead: bool = (max_step >= 0) and not lit and int(state.snake.size()) > max_step
	var base_color: Color = OR
	if color_idx >= 0 and color_idx < 3:
		base_color = PAL[color_idx]
	if dead:
		base_color = Color(0.5, 0.45, 0.55, 1)
	# Accessibilité : superpose un symbole distinctif pour chaque écaille
	# (utile pour les joueurs daltoniens). Lecture via Store.
	var use_symbols: bool = bool(Store.get_setting("accessibility_symbols", false))
	var pulse: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005 + float(cell.x + cell.y) * 0.7)

	var scintille: float = 1.0
	if not lit and color_idx >= 0 and bool(state.color_mode()):
		if color_idx == int(state.next_color_index()):
			scintille = 1.5

	var halo_r: float = cs * 0.42
	for i in 3:
		var k: float = float(i) / 3.0
		var a: float
		if lit:
			a = 1.0 * (1.0 - k) * 0.6
		else:
			a = (0.35 + 0.20 * pulse) * (1.0 - k) * 0.6
		draw_circle(pos, halo_r * (0.6 + k * 0.5), Color(base_color.r, base_color.g, base_color.b, a))

	var s: float = cs * 0.30 * (1.0 + 0.05 * pulse * scintille)
	var pts1: PackedVector2Array = []
	var pts2: PackedVector2Array = []
	for i in 4:
		var ang1: float = PI * 0.25 + i * TAU / 4.0
		pts1.append(pos + Vector2(cos(ang1), sin(ang1)) * s)
		var ang2: float = i * TAU / 4.0
		pts2.append(pos + Vector2(cos(ang2), sin(ang2)) * s)
	var inner_alpha: float = 0.45 + 0.3 * pulse * scintille
	if lit:
		inner_alpha = 0.9
	draw_polygon(pts1, [Color(base_color.r, base_color.g, base_color.b, inner_alpha)])
	draw_polygon(pts2, [Color(base_color.r, base_color.g, base_color.b, inner_alpha)])
	var line_col: Color = base_color
	line_col.a = 0.9
	_draw_polyline_closed(pts1, line_col, 1.6)
	_draw_polyline_closed(pts2, line_col, 1.6)
	# Symbole accessibilité par-dessus l'octogramme (avant le cœur)
	if use_symbols and color_idx >= 0 and color_idx <= 2 and not lit:
		_draw_scale_symbol(pos, cs * 0.18, color_idx, Color(1, 1, 1, 0.85))

	if lit:
		draw_circle(pos, cs * 0.10, Color(1, 1, 1, 0.95))
	elif dead:
		var d := cs * 0.18
		draw_line(pos + Vector2(-d, -d), pos + Vector2(d, d), Color(1, 0.4, 0.5, 0.9), 2.6, true)
		draw_line(pos + Vector2(-d, d), pos + Vector2(d, -d), Color(1, 0.4, 0.5, 0.9), 2.6, true)
	else:
		draw_circle(pos, cs * 0.06 * (1.0 + 0.4 * pulse * scintille),
			Color(1, 1, 1, 0.6 + 0.4 * pulse * scintille))

	# Chronometre : anneau de progression autour de l'autel
	if max_step >= 0 and not lit and not dead:
		var snake_sz: int = int(state.snake.size())
		var remaining: int = max(0, max_step - snake_sz)
		var ratio: float = clampf(float(remaining) / float(max(1, max_step)), 0.0, 1.0)
		var ring_r: float = cs * 0.34
		var arc_col: Color
		if ratio < 0.33:
			arc_col = Color(1, 0.45, 0.55, 0.90)
		elif ratio < 0.6:
			arc_col = Color(1, 0.85, 0.45, 0.80)
		else:
			arc_col = Color(0.91, 0.77, 0.41, 0.65)
		draw_arc(pos, ring_r, -PI / 2.0, -PI / 2.0 + TAU * ratio, 32, arc_col, 2.2, true)

	for b in altar_bursts:
		if b.cell == cell:
			var t: float = float(b.t)
			var rad: float = cs * (0.4 + t * 0.6)
			var alpha: float = (1.0 - t) * 0.7
			draw_arc(pos, rad, 0, TAU, 48, Color(1, 1, 1, alpha), 2.2, true)
			draw_arc(pos, rad * 0.7, 0, TAU, 48,
				Color(base_color.r, base_color.g, base_color.b, alpha * 0.8),
				2.0, true)


# Symboles d'accessibilité distinctifs par couleur d'écaille :
# - 0 (rose)      → triangle pointant vers le haut
# - 1 (or)        → carré
# - 2 (turquoise) → cercle
func _draw_scale_symbol(center: Vector2, r: float, color_idx: int, col: Color) -> void:
	match color_idx:
		0:
			# Triangle pointant en haut
			var p1 := center + Vector2(0, -r)
			var p2 := center + Vector2(-r * 0.866, r * 0.5)
			var p3 := center + Vector2(r * 0.866, r * 0.5)
			draw_polygon(PackedVector2Array([p1, p2, p3]), [col])
		1:
			# Carré
			var s := r * 0.85
			draw_rect(Rect2(center - Vector2(s, s), Vector2(s, s) * 2.0), col, true)
		2:
			# Cercle
			draw_circle(center, r * 0.85, col)
		_:
			pass


func _draw_polyline_closed(pts: PackedVector2Array, col: Color, w: float) -> void:
	for i in pts.size():
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % pts.size()]
		draw_line(a, b, col, w, true)


func _draw_snake() -> void:
	if state == null or int(state.snake.size()) == 0:
		return
	var cs: float = cell_size
	var body_width: float = cs * 0.46

	var n: int = int(state.snake.size())
	var head_idx: int = n - 1
	var positions: PackedVector2Array = []
	for i in n:
		positions.append(cell_to_pos(state.snake[i]))
	if step_anim_t < 1.0 and n >= 2:
		var u: float = ease(step_anim_t, -2.0)   # out-cubic
		positions[head_idx] = step_anim_from.lerp(step_anim_to, u)

	# Halo (passe large)
	for i in n:
		var col: Color = _segment_color(i)
		var halo: Color = Color(col.r, col.g, col.b, 0.20)
		if i + 1 < n:
			draw_line(positions[i], positions[i + 1], halo, body_width * 1.55, true)
		draw_circle(positions[i], body_width * 0.85, halo)
	# Corps principal
	for i in n:
		var col: Color = _segment_color(i)
		if i + 1 < n:
			draw_line(positions[i], positions[i + 1], col, body_width, true)
		draw_circle(positions[i], body_width * 0.52, col)
	# Brillance fine
	for i in n:
		var col: Color = _segment_color(i).lerp(Color(1, 1, 1, 1), 0.45)
		col.a = 0.55
		if i + 1 < n:
			draw_line(positions[i] + Vector2(-1.2, -1.2),
				positions[i + 1] + Vector2(-1.2, -1.2),
				col, body_width * 0.30, true)

	# Tête (rond + yeux)
	var head_pos: Vector2 = positions[head_idx]
	var head_col: Color = _segment_color(head_idx)
	draw_circle(head_pos, body_width * 0.62, head_col)
	var look: Vector2 = Vector2.RIGHT
	if n >= 2:
		look = (positions[head_idx] - positions[head_idx - 1]).normalized()
	if look.length() < 0.1:
		look = Vector2.RIGHT
	var ortho: Vector2 = Vector2(-look.y, look.x)
	var eye_off: float = body_width * 0.28
	var eye_r: float = body_width * 0.13
	var eye_l: Vector2 = head_pos + look * eye_off * 0.55 + ortho * eye_off
	var eye_r_pos: Vector2 = head_pos + look * eye_off * 0.55 - ortho * eye_off
	draw_circle(eye_l, eye_r, Color(1, 1, 1, 0.95))
	draw_circle(eye_r_pos, eye_r, Color(1, 1, 1, 0.95))
	draw_circle(eye_l + look * eye_r * 0.4, eye_r * 0.5, Color(0.1, 0.05, 0.18, 1))
	draw_circle(eye_r_pos + look * eye_r * 0.4, eye_r * 0.5, Color(0.1, 0.05, 0.18, 1))

	# Animation "fermeture du cycle" : ligne or entre la tête et la Source
	if ouroboros_active and bool(state.has_won):
		var sp: Vector2 = cell_to_pos(state.level_data.start)
		var t: float = ouroboros_t
		var u: Vector2 = sp.lerp(head_pos, t)
		draw_line(head_pos, u, Color(OR.r, OR.g, OR.b, 0.6 + 0.4 * t), body_width * 0.7, true)
		for i in 5:
			var rr: float = body_width * (0.4 + i * 0.2) * (1.0 + t)
			draw_arc(sp, rr, 0, TAU, 48, Color(OR.r, OR.g, OR.b, (1.0 - t) * 0.3), 1.5, true)


func _draw_side_ornaments() -> void:
	# Décorations dans les marges horizontales : spirales serpentines très pâles
	# qui pulsent doucement, plus quelques glyphes adinkra stylisés. N'apparaît
	# que si l'espace latéral est suffisant (> ~180 px de chaque côté).
	var vp: Vector2 = get_viewport_rect().size
	var left_w: float = board_origin.x
	var right_w: float = vp.x - (board_origin.x + board_size.x)
	var margin_threshold: float = 180.0

	var t_now: float = Time.get_ticks_msec() * 0.0008
	var pulse: float = 0.5 + 0.5 * sin(t_now * 2.4)

	if left_w >= margin_threshold:
		_draw_ornament_panel(Vector2(left_w * 0.5, vp.y * 0.5), left_w * 0.85, pulse, true)
	if right_w >= margin_threshold:
		_draw_ornament_panel(Vector2(board_origin.x + board_size.x + right_w * 0.5, vp.y * 0.5),
			right_w * 0.85, pulse, false)


func _draw_ornament_panel(center: Vector2, width: float, pulse: float, mirror: bool) -> void:
	# Spirale serpentine verticale lente
	var w := minf(width, 220.0)
	var height: float = board_size.y * 0.85
	var n := 80
	var pts: PackedVector2Array = []
	for i in n + 1:
		var k: float = float(i) / n
		var y: float = -height * 0.5 + k * height
		# Onde sinusoïdale, miroir si à droite
		var dir: float = -1.0 if mirror else 1.0
		var x: float = dir * sin(k * TAU * 2.2 + Time.get_ticks_msec() * 0.0012) * w * 0.18
		pts.append(center + Vector2(x, y))
	# Plusieurs couches dégradées pour effet ondulant
	for layer in 3:
		var alpha: float = 0.05 + 0.04 * (1 - layer / 3.0) * (0.5 + 0.5 * pulse)
		var col := Color(OR.r, OR.g, OR.b, alpha)
		var width_line: float = 1.4 + layer * 0.8
		for i in pts.size() - 1:
			var p1 := pts[i] + Vector2(0, layer * 0.6)
			var p2 := pts[i + 1] + Vector2(0, layer * 0.6)
			draw_line(p1, p2, col, width_line, true)

	# Glyphes adinkra stylisés (spirales) répartis le long de la ligne
	var num_glyphs := 4
	for i in num_glyphs:
		var k := (float(i) + 0.5) / num_glyphs
		var y := center.y - height * 0.5 + k * height
		var dir: float = -1.0 if mirror else 1.0
		var x := center.x + dir * sin(k * TAU * 2.2 + Time.get_ticks_msec() * 0.0012) * w * 0.18
		_draw_glyph_spiral(Vector2(x, y), 14.0, 0.08 + 0.04 * pulse, OR)


func _draw_glyph_spiral(pos: Vector2, radius: float, alpha: float, base: Color) -> void:
	var n := 32
	var pts: PackedVector2Array = []
	for i in n + 1:
		var k: float = float(i) / n
		var ang: float = k * TAU * 1.5 + Time.get_ticks_msec() * 0.0008
		var rad: float = radius * (0.2 + k * 0.8)
		pts.append(pos + Vector2(cos(ang), sin(ang)) * rad)
	for i in pts.size() - 1:
		draw_line(pts[i], pts[i + 1], Color(base.r, base.g, base.b, alpha), 1.2, true)


func _draw_palimpsest() -> void:
	# Trace en très, très pâle les solutions canoniques des temples précédents,
	# uniquement sur les cases ouvertes du temple courant. Effet de mémoire :
	# le serpent marche dans ses propres pas anciens.
	if state == null:
		return
	var level: int = int(state.level_data.get("level", 0))
	if level < 8:
		return   # Pas avant le Temple VIII : laisse l'espace respirer au début
	var open_set: Dictionary = state.level_data.open_set
	var solutions: Dictionary = Store.solutions
	if solutions.is_empty():
		return
	# Densité : on prend jusqu'à 6 anciennes solutions (modulo pour varier)
	var keys: Array = solutions.keys()
	keys.sort()
	var pick: Array = []
	# Garde toujours la solution précédente, puis quelques rétrospectives
	for i in range(keys.size() - 1, max(-1, keys.size() - 6), -1):
		if int(keys[i]) < level:
			pick.append(keys[i])
	# Le rendu : un trait pâle qui suit chaque ancienne solution dans la mesure
	# où ses cellules tombent dans open_set du temple courant
	var cs: float = cell_size
	for k in pick:
		var sol: Array = solutions[k]
		# Teinte légèrement variable (or pâle → encre violette)
		var hue := fposmod(0.12 + float(int(k)) * 0.06, 1.0)
		var col := Color.from_hsv(hue, 0.45, 0.85)
		col.a = 0.05 + 0.04 * (1.0 - float(pick.find(k)) / float(max(1, pick.size())))
		# Dessine les segments dont les deux cellules sont dans open_set
		for i in range(1, sol.size()):
			var a: Vector2i = sol[i - 1]
			var b: Vector2i = sol[i]
			if not open_set.has(a) or not open_set.has(b):
				continue
			var pa: Vector2 = cell_to_pos(a)
			var pb: Vector2 = cell_to_pos(b)
			draw_line(pa, pb, col, cs * 0.18, true)


func _segment_color(seg_index: int) -> Color:
	if state != null and bool(state.color_mode()):
		return PAL[seg_index % 3]
	# Temples I–III : arc-en-ciel fluide qui défile
	var hue: float = fposmod(float(seg_index) * 0.07 + Time.get_ticks_msec() * 0.0003, 1.0)
	return Color.from_hsv(hue, 0.55, 1.0)

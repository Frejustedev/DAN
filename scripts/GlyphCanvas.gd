extends Control

# Dessine la glyphe spirale dorée pulsante au centre du Canvas.
# Le _process du parent (GlyphCapture) appelle queue_redraw().

const OR := Color("e9c46a")
const VIOLET := Color("9b6bff")
const ROSE := Color("ff6ea9")

# parent (GlyphCapture)
var parent_ref


func _ready() -> void:
	parent_ref = get_parent()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var rmax: float = minf(size.x, size.y) * 0.18
	var t_now: float = Time.get_ticks_msec() * 0.0025
	# Phase de capture : t écoulé / DURATION
	var elapsed: float = 0.0
	if parent_ref != null and "t" in parent_ref:
		elapsed = float(parent_ref.t)
	var duration: float = 3.5
	if parent_ref != null and "DURATION" in parent_ref:
		duration = float(parent_ref.DURATION)
	var k: float = clampf(elapsed / duration, 0.0, 1.0)

	# Halo violet qui s'estompe à mesure que la glyphe meurt
	for i in 8:
		var kk: float = float(i) / 8.0
		var alpha: float = (1.0 - kk) * 0.10 * (1.0 - k * 0.7)
		draw_arc(center, rmax * (0.55 + kk * 1.0), 0, TAU, 48,
			Color(VIOLET.r, VIOLET.g, VIOLET.b, alpha),
			rmax * 0.08, true)

	# Spirale de Dangbé : double tour qui rétrécit
	var pts: PackedVector2Array = []
	var n := 120
	for i in n + 1:
		var u: float = float(i) / n
		var ang: float = u * TAU * 3.0 + t_now
		var rad: float = rmax * (0.15 + u * (1.0 - k * 0.4))
		pts.append(center + Vector2(cos(ang), sin(ang)) * rad)
	# Couleur : or → rose à mesure qu'elle meurt
	var col := OR.lerp(ROSE, k * 0.6)
	col.a = (1.0 - k * 0.5)
	for i in pts.size() - 1:
		draw_line(pts[i], pts[i + 1], col, 2.6 * (1.0 - k * 0.4), true)

	# Cercle central pulsant
	var pulse: float = 0.5 + 0.5 * sin(t_now * 4.0)
	draw_circle(center, rmax * (0.10 + 0.05 * pulse), Color(1, 1, 1, 1.0 - k * 0.6))
	draw_circle(center, rmax * 0.06, OR)

	# Anneau de cible (zone cliquable)
	draw_arc(center, rmax * 1.2, 0, TAU, 64, Color(1, 1, 1, 0.10 + 0.05 * pulse), 1.2, true)

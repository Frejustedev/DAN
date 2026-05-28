extends Control

# Dessine une spirale dorée tournante au centre, qui prouve que la main
# thread est vivante pendant que le générateur tourne sur un thread.

const OR := Color("e9c46a")
const VIOLET := Color("9b6bff")


func _draw() -> void:
	var sz: Vector2 = size
	var center: Vector2 = sz * 0.5
	var rmax: float = minf(sz.x, sz.y) * 0.18
	var t: float = Time.get_ticks_msec() * 0.0014

	# Halos doux
	for i in 5:
		var k: float = float(i) / 5.0
		draw_arc(center, rmax * (0.4 + k * 1.2), 0, TAU, 48,
			Color(VIOLET.r, VIOLET.g, VIOLET.b, 0.08 * (1.0 - k)),
			3.0, true)

	# Spirale tournante
	var pts: PackedVector2Array = []
	var n: int = 96
	for i in n + 1:
		var k: float = float(i) / n
		var ang: float = k * TAU * 2.0 + t
		var rad: float = rmax * 0.15 + k * rmax * 0.85
		pts.append(center + Vector2(cos(ang), sin(ang)) * rad)
	for i in pts.size() - 1:
		draw_line(pts[i], pts[i + 1], Color(OR.r, OR.g, OR.b, 0.85), 2.6, true)
	draw_circle(center, rmax * 0.10 * (1.0 + 0.15 * sin(t * 3.0)), OR)

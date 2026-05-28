class_name DanParticles
extends Node2D

# Petite usine à particules pour Dan. Les ParticlesFx sont créés à la demande
# par Board.gd quand un événement visuel doit éclater.

static func make_altar_burst(parent: Node2D, pos: Vector2, color: Color) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.amount = 28
	p.lifetime = 0.7
	p.one_shot = true
	p.explosiveness = 0.9
	p.spread = 180.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 160.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.5
	p.color = color
	p.gravity = Vector2.ZERO
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	grad.colors = PackedColorArray([Color(color.r, color.g, color.b, 1.0), Color(color.r, color.g, color.b, 0.0)])
	p.color_ramp = grad
	parent.add_child(p)
	p.emitting = true
	# Auto-destruction au bout de la vie
	var tw := parent.create_tween()
	tw.tween_interval(p.lifetime + 0.2)
	tw.tween_callback(func():
		if is_instance_valid(p):
			p.queue_free())


static func make_blocked_puff(parent: Node2D, pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.amount = 14
	p.lifetime = 0.4
	p.one_shot = true
	p.explosiveness = 0.7
	p.spread = 120.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 100.0
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.8
	p.color = Color(1, 0.4, 0.55, 1)
	p.gravity = Vector2.ZERO
	parent.add_child(p)
	p.emitting = true
	var tw := parent.create_tween()
	tw.tween_interval(p.lifetime + 0.1)
	tw.tween_callback(func():
		if is_instance_valid(p):
			p.queue_free())


static func make_ouroboros_burst(parent: Node2D, pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.amount = 64
	p.lifetime = 1.6
	p.one_shot = true
	p.explosiveness = 0.8
	p.spread = 180.0
	p.initial_velocity_min = 80.0
	p.initial_velocity_max = 220.0
	p.scale_amount_min = 1.4
	p.scale_amount_max = 3.5
	p.color = Color("e9c46a")
	p.gravity = Vector2.ZERO
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	grad.colors = PackedColorArray([
		Color("ffd97a"),
		Color("e9c46a"),
		Color(0.913, 0.768, 0.412, 0.0),
	])
	p.color_ramp = grad
	parent.add_child(p)
	p.emitting = true
	var tw := parent.create_tween()
	tw.tween_interval(p.lifetime + 0.3)
	tw.tween_callback(func():
		if is_instance_valid(p):
			p.queue_free())

extends Control

# Glyphe sacrée à capturer : apparaît brièvement après une victoire pure,
# le joueur doit cliquer la spirale dorée avant qu'elle ne s'éteigne
# pour ajouter un fragment au Codex.

signal captured(fragment_id: int)
signal missed(fragment_id: int)

const StoreScript = preload("res://scripts/Store.gd")

@onready var canvas: Control = $Canvas
@onready var label: RichTextLabel = $Bottom/Hint
@onready var skip_btn: Button = $Bottom/Skip

const DURATION := 3.5     # secondes avant disparition
const FADE_OUT := 0.6     # fondu final

var fragment_id: int = 0
var fragment_title: String = ""
var t: float = 0.0          # temps écoulé depuis l'apparition
var captured_flag: bool = false


func _ready() -> void:
	hide()
	set_process(false)
	if canvas:
		canvas.set_process(true)
	skip_btn.pressed.connect(_on_skip)
	# Click sur la glyphe via _gui_input du canvas
	if canvas != null:
		canvas.gui_input.connect(_on_canvas_input)


func present(frag_id: int, title: String) -> void:
	fragment_id = frag_id
	fragment_title = title
	t = 0.0
	captured_flag = false
	label.text = "[center]Une glyphe dorée s'écrit dans l'air…\n[i]Touche-la avant qu'elle ne s'éteigne.[/i][/center]"
	modulate = Color(1, 1, 1, 0)
	show()
	set_process(true)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.4)


func _process(delta: float) -> void:
	t += delta
	if canvas:
		canvas.queue_redraw()
	# Décroissance d'opacité sur la fin
	if t > DURATION - FADE_OUT:
		var k: float = clampf((t - (DURATION - FADE_OUT)) / FADE_OUT, 0.0, 1.0)
		canvas.modulate.a = 1.0 - k
	if t >= DURATION and not captured_flag:
		_finish_miss()


func _on_canvas_input(event: InputEvent) -> void:
	if captured_flag:
		return
	if event is InputEventMouseButton:
		var em: InputEventMouseButton = event
		if em.pressed and em.button_index == MOUSE_BUTTON_LEFT:
			# Vérifie si le clic est dans le cercle de la glyphe
			if _is_inside_glyph(em.position):
				_finish_capture()
	elif event is InputEventScreenTouch:
		var et: InputEventScreenTouch = event
		if et.pressed and _is_inside_glyph(et.position):
			_finish_capture()


func _is_inside_glyph(pos: Vector2) -> bool:
	var center: Vector2 = canvas.size * 0.5
	var r: float = minf(canvas.size.x, canvas.size.y) * 0.18
	return (pos - center).length() <= r * 1.2


func _on_skip() -> void:
	# Le joueur abandonne explicitement
	if not captured_flag:
		_finish_miss()


func _finish_capture() -> void:
	captured_flag = true
	set_process(false)
	label.text = "[center][color=#e9c46a][b]Fragment du Codex saisi.[/b][/color][/center]"
	# Petite anim de réussite
	canvas.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.1)
	tw.tween_interval(1.0)
	tw.tween_property(self, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func():
		hide()
		captured.emit(fragment_id))


func _finish_miss() -> void:
	captured_flag = true   # garde l'invariant
	set_process(false)
	label.text = "[center][color=#7a6e96][i]La glyphe s'est éteinte. Elle reviendra à la prochaine victoire pure.[/i][/color][/center]"
	var tw := create_tween()
	tw.tween_interval(1.2)
	tw.tween_property(self, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func():
		hide()
		missed.emit(fragment_id))

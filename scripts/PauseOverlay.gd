extends Control

# Overlay de pause : suspend visuellement le jeu et le chrono.
# Le HUD reste visible derrière le voile pour conserver le contexte.

signal resumed()
signal abandoned()

@onready var resume_btn: Button = $Panel/Resume
@onready var abandon_btn: Button = $Panel/Abandon


func _ready() -> void:
	hide()
	resume_btn.pressed.connect(func(): emit_signal("resumed"))
	abandon_btn.pressed.connect(func(): emit_signal("abandoned"))


func open() -> void:
	modulate = Color(1, 1, 1, 0)
	show()
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)


func close() -> void:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.20)
	tw.tween_callback(func(): hide())

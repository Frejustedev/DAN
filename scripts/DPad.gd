extends Control

# Pavé directionnel tactile. Émet step_requested(Vector2i) lors d'un appui.

signal step_requested(dir: Vector2i)

@onready var up: Button = $Grid/Up
@onready var down: Button = $Grid/Down
@onready var left: Button = $Grid/Left
@onready var right: Button = $Grid/Right


func _ready() -> void:
	up.pressed.connect(func(): step_requested.emit(Vector2i(0, -1)))
	down.pressed.connect(func(): step_requested.emit(Vector2i(0, 1)))
	left.pressed.connect(func(): step_requested.emit(Vector2i(-1, 0)))
	right.pressed.connect(func(): step_requested.emit(Vector2i(1, 0)))

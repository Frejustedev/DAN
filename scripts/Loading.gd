extends Control

# Petite animation de spirale pulsante derrière le texte "Le temple se forme…".
# Confirme visuellement que la main thread répond pendant la génération en arrière-plan.

@onready var canvas: Control = $Canvas


func _ready() -> void:
	# Le canvas a son propre _draw via process redraw
	if canvas:
		canvas.set_process(true)


func _process(_delta: float) -> void:
	if canvas:
		canvas.queue_redraw()

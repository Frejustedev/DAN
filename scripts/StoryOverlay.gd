extends Control

# Overlay narratif : affiche un prologue (ou épilogue) d'acte avec fondu
# typographique. Émet "continue_pressed" quand le joueur valide.

signal continued()

@onready var title_label: Label = $Panel/Title
@onready var body_label: RichTextLabel = $Panel/Body
@onready var continue_btn: Button = $Panel/Continue
@onready var subtitle_label: Label = $Panel/Subtitle


func _ready() -> void:
	continue_btn.pressed.connect(_on_continue)
	hide()


func show_prologue(act: int, title: String, body: String, subtitle: String = "") -> void:
	title_label.text = title
	body_label.text = body
	subtitle_label.text = subtitle
	subtitle_label.visible = subtitle != ""
	continue_btn.text = "Entrer dans l'acte"
	# Animation d'entrée : fondu + remontée du panneau
	modulate = Color(1, 1, 1, 0)
	show()
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.6)
	# Petit zoom du titre
	title_label.scale = Vector2(0.85, 0.85)
	tw.parallel().tween_property(title_label, "scale", Vector2(1, 1), 0.6)


func show_epilogue(act: int, title: String, body: String) -> void:
	title_label.text = title
	body_label.text = body
	subtitle_label.text = ""
	subtitle_label.visible = false
	continue_btn.text = "Continuer"
	modulate = Color(1, 1, 1, 0)
	show()
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.6)


func _on_continue() -> void:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func():
		hide()
		continued.emit())

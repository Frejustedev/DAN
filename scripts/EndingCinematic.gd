extends Control

# Cinématique finale, déclenchée après la victoire au Temple C.
# Trois actes :
#   1. La spirale du voyage : les 100 solutions canoniques se redessinent
#      à l'envers, en accéléré, superposées.
#   2. Le mot final : texte qui s'écrit lentement.
#   3. L'invitation : bouton pour aller au bilan "Ton Voyage".
#
# Toutes les solutions sont récupérées depuis Store.solutions.

signal finished()

@onready var canvas: Control = $Canvas
@onready var final_text: RichTextLabel = $Bottom/FinalText
@onready var continue_btn: Button = $Bottom/Continue

const PHASE_DURATION_PER_TEMPLE := 0.10   # 10s pour 100 temples (rapide)
const FINAL_TEXT_DELAY := 1.5
const FINAL_TEXT = "[center]Le cycle est entier.\n\n" \
	+ "Tu as marché cent fois la spirale du serpent.\n" \
	+ "Tu as cru tracer cent chemins — il n'y en avait qu'un, " \
	+ "qui te dessinait à mesure que tu le dessinais.\n\n" \
	+ "[i]Ce n'est pas la fin.[/i]\n" \
	+ "[b][color=#e9c46a]C'est le commencement.[/color][/b][/center]"

var t: float = 0.0
var animating: bool = false
var solutions_to_play: Array = []     # Array de Array de Vector2i
var max_grid: int = 9


func _ready() -> void:
	hide()
	continue_btn.visible = false
	continue_btn.pressed.connect(func(): emit_signal("finished"))
	set_process(false)


func start() -> void:
	# Prépare la liste : toutes les solutions stockées de T1 à T100
	solutions_to_play = []
	var keys: Array = Store.solutions.keys()
	keys.sort()
	for k in keys:
		var lvl: int = int(k)
		if lvl >= 1 and lvl <= 100:
			solutions_to_play.append(Store.solutions[k])
	# Si on a moins de 100 solutions (test ou abandon), c'est OK — joue ce qu'on a.
	t = 0.0
	animating = true
	show()
	modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 1.0)
	final_text.text = ""
	continue_btn.visible = false
	set_process(true)
	# Lance le mot final après la phase 1
	get_tree().create_timer(solutions_to_play.size() * PHASE_DURATION_PER_TEMPLE + FINAL_TEXT_DELAY).timeout.connect(_show_final_text)


func _show_final_text() -> void:
	final_text.text = FINAL_TEXT
	# Bouton apparaît un peu plus tard
	var tw := create_tween()
	tw.tween_interval(4.5)
	tw.tween_callback(func():
		continue_btn.visible = true
		continue_btn.modulate.a = 0.0
		var tw2 := create_tween()
		tw2.tween_property(continue_btn, "modulate:a", 1.0, 0.6))


func _process(delta: float) -> void:
	t += delta
	if canvas:
		canvas.queue_redraw()


func current_phase_index() -> float:
	# Index "fluide" sur les temples à afficher, basé sur t.
	return t / PHASE_DURATION_PER_TEMPLE

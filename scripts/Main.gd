extends Control

# Orchestration globale : génère le niveau, alimente Board + HUD,
# pilote les overlays (Intro / Win / Loading / Story / Tutorial / etc.).

const LevelGenScript = preload("res://scripts/LevelGenerator.gd")
const GameStateScript = preload("res://scripts/GameState.gd")
const SolverScript = preload("res://scripts/Solver.gd")
const StoryArcsScript = preload("res://scripts/StoryArcs.gd")
const MysteriesScript = preload("res://scripts/Mysteries.gd")
const TutorialScript = preload("res://scripts/Tutorial.gd")
const TempleWhispersScript = preload("res://scripts/TempleWhispers.gd")
const DailyModeScript = preload("res://scripts/DailyMode.gd")

@onready var board = $Board
@onready var hud = $HUD
@onready var overlays = $Overlays
@onready var intro_overlay = $Overlays/Intro
@onready var win_overlay = $Overlays/Win
@onready var loading_overlay = $Overlays/Loading
@onready var trap_overlay = $Overlays/Trap
@onready var story_overlay = $Overlays/Story
@onready var tutorial_overlay = $Overlays/Tutorial
@onready var codex_overlay = $Overlays/Codex
@onready var scores_overlay = $Overlays/Scores
@onready var trophies_overlay = $Overlays/Trophies
@onready var settings_overlay = $Overlays/Settings
@onready var glyph_overlay = $Overlays/GlyphCapture
@onready var ending_overlay = $Overlays/Ending
@onready var journey_overlay = $Overlays/Journey
@onready var pause_overlay = $Overlays/Pause
@onready var hint_button: Button = $HUD/Top/Stack/Header/HintButton
@onready var undo_button: Button = $HUD/Bottom/ButtonsRow/UndoButton
@onready var reset_button: Button = $HUD/Bottom/ButtonsRow/ResetButton
@onready var abandon_button: Button = $HUD/Bottom/ButtonsRow/AbandonButton
@onready var auto_solve_button: Button = $HUD/Bottom/ButtonsRow/AutoSolveButton   # DEV — à retirer avant le lancement
@onready var dpad_up: Button = $HUD/DPad/Grid/Up
@onready var dpad_down: Button = $HUD/DPad/Grid/Down
@onready var dpad_left: Button = $HUD/DPad/Grid/Left
@onready var dpad_right: Button = $HUD/DPad/Grid/Right
@onready var win_continue: Button = $Overlays/Win/Panel/Continue
@onready var intro_play: Button = $Overlays/Intro/Panel/Play
@onready var intro_resume: Button = $Overlays/Intro/Panel/Resume
@onready var intro_tutorial_btn: Button = $Overlays/Intro/Panel/Tutorial
@onready var intro_infinite_btn: Button = $Overlays/Intro/Panel/Infinite
@onready var intro_daily_btn: Button = $Overlays/Intro/Panel/Daily
@onready var intro_scores_btn: Button = $Overlays/Intro/Panel/SecondaryRow/ScoresBtn
@onready var intro_trophies_btn: Button = $Overlays/Intro/Panel/SecondaryRow/TrophiesBtn
@onready var intro_codex_btn: Button = $Overlays/Intro/Panel/SecondaryRow/CodexBtn
@onready var intro_settings_btn: Button = $Overlays/Intro/Panel/SecondaryRow/SettingsBtn
@onready var intro_voyage_btn: Button = $Overlays/Intro/Panel/SecondaryRow/VoyageBtn
@onready var trap_undo: Button = $Overlays/Trap/Panel/Buttons/UndoBtn
@onready var trap_reset: Button = $Overlays/Trap/Panel/Buttons/ResetBtn
@onready var trap_abandon: Button = $Overlays/Trap/Panel/Buttons/AbandonBtn
@onready var trap_show_sol: Button = $Overlays/Trap/Panel/Buttons/ShowSolBtn

var generator
var state
var current_level: int = 1
var hint_cell: Vector2i = Vector2i(-1, -1)
var step_count: int = 0
var hint_used_this_temple: bool = false
var temple_start_ms: int = 0

# Génération asynchrone
var _gen_thread: Thread = null
var _gen_result: Dictionary = {}
var _gen_done: bool = false

# Pour la suite : niveau à lancer après prologue
var _pending_level: int = 0

# Code Konami sur l'intro : suite ↑↑↓↓←→←→
const KONAMI := [
	Vector2i(0, -1), Vector2i(0, -1),
	Vector2i(0, 1), Vector2i(0, 1),
	Vector2i(-1, 0), Vector2i(1, 0),
	Vector2i(-1, 0), Vector2i(1, 0),
]
var _konami_idx: int = 0


func _ready() -> void:
	generator = LevelGenScript.new()
	generator.rng.randomize()
	state = GameStateScript.new()

	board.state = state
	hud.state = state
	board.hint_provider = func(): return hint_cell

	# Signaux d'état
	state.moved.connect(_on_moved)
	state.altar_lit.connect(_on_altar_lit)
	state.altar_extinguished.connect(_on_altar_extinguished)
	state.undone.connect(_on_undone)
	state.reset_done.connect(_on_reset_done)
	state.won.connect(_on_won)

	# Boutons
	hint_button.pressed.connect(_on_hint_pressed)
	undo_button.pressed.connect(_on_undo_pressed)
	reset_button.pressed.connect(_on_reset_pressed)
	abandon_button.pressed.connect(_on_abandon_pressed)
	auto_solve_button.pressed.connect(_on_auto_solve_pressed)   # DEV — à retirer
	win_continue.pressed.connect(_on_win_continue)
	intro_play.pressed.connect(_on_intro_play)
	intro_resume.pressed.connect(_on_intro_resume)
	intro_tutorial_btn.pressed.connect(_on_intro_tutorial)
	intro_infinite_btn.pressed.connect(_on_intro_infinite)
	intro_daily_btn.pressed.connect(_on_intro_daily)
	intro_scores_btn.pressed.connect(_on_intro_scores)
	intro_trophies_btn.pressed.connect(_on_intro_trophies)
	intro_codex_btn.pressed.connect(_on_intro_codex)
	intro_settings_btn.pressed.connect(_on_intro_settings)
	intro_voyage_btn.pressed.connect(_on_intro_voyage)
	trap_undo.pressed.connect(_on_undo_pressed)
	trap_reset.pressed.connect(_on_reset_pressed)
	trap_abandon.pressed.connect(_on_abandon_pressed)
	trap_show_sol.pressed.connect(_on_trap_show_solution)
	dpad_up.pressed.connect(func(): _try_step(Vector2i(0, -1)))
	dpad_down.pressed.connect(func(): _try_step(Vector2i(0, 1)))
	dpad_left.pressed.connect(func(): _try_step(Vector2i(-1, 0)))
	dpad_right.pressed.connect(func(): _try_step(Vector2i(1, 0)))
	board.step_requested.connect(_try_step)

	# Story overlay
	story_overlay.continued.connect(_on_story_continued)
	tutorial_overlay.finished.connect(_on_tutorial_finished)
	# Glyphe Codex
	glyph_overlay.captured.connect(_on_glyph_captured)
	glyph_overlay.missed.connect(_on_glyph_missed)
	# Cinématique finale + bilan
	ending_overlay.finished.connect(_on_ending_finished)
	journey_overlay.closed.connect(_on_journey_closed)
	# Pause
	pause_overlay.resumed.connect(_on_pause_resumed)
	pause_overlay.abandoned.connect(_on_pause_abandoned)

	intro_overlay.show()
	win_overlay.hide()
	loading_overlay.hide()
	trap_overlay.hide()
	story_overlay.hide()
	tutorial_overlay.hide()
	hud.set_temple(0)

	_refresh_intro_resume()
	# Si le tuto n'a jamais été vu, on suggère discrètement
	if not bool(Store.get_setting("tutorial_done", false)):
		intro_tutorial_btn.text = "▶ Tutoriel (recommandé pour découvrir)"
	else:
		intro_tutorial_btn.text = "Revoir le tutoriel"

	# Mode dev caché : check URL ?dev=1 + applique l'état actuel
	_check_dev_url_param()
	_apply_dev_mode_visibility()
	# Long-press sur le titre "Dan" pour activer/désactiver
	var title_label: Label = $Overlays/Intro/Panel/Title
	if title_label != null:
		title_label.gui_input.connect(_on_title_input)
		title_label.mouse_filter = Control.MOUSE_FILTER_STOP


# ============================================================
# Intro
# ============================================================

func _refresh_intro_resume() -> void:
	var max_t: int = int(Store.max_temple_reached)
	if max_t > 1 and max_t <= 100:
		intro_resume.visible = true
		intro_resume.text = "Reprendre — Temple %d (%s)" % [max_t, StoryArcsScript.temple_name(max_t)]
		intro_play.text = "Recommencer au Temple I"
	elif max_t > 100:
		intro_resume.visible = true
		intro_resume.text = "Continuer (rejouer un temple)"
		intro_play.text = "Recommencer au Temple I"
	else:
		intro_resume.visible = false
		intro_play.text = "Entrer dans le temple"
	# Mode Infini : disponible une fois T100 vaincu
	intro_infinite_btn.visible = max_t > 100
	# Daily : label change si déjà fait aujourd'hui + streak
	var dkey: String = DailyModeScript.today_key()
	var streak: int = Store.daily_streak()
	var streak_suffix: String = ""
	if streak >= 3:
		streak_suffix = "  🔥%d" % streak
	elif streak >= 1:
		streak_suffix = "  ★%d" % streak
	if Store.has_completed_daily(dkey):
		var r: Dictionary = Store.get_daily_result(dkey)
		intro_daily_btn.text = "🌞 Daily ✓ — %d pas%s" % [int(r.get("best_moves", 0)), streak_suffix]
	else:
		var teaser: String = "🌞 Daily — %s" % DailyModeScript.today_weekday_name()
		if streak >= 1 and Store.did_daily_yesterday():
			teaser += "  · garde ton streak%s" % streak_suffix
		else:
			teaser += streak_suffix
		intro_daily_btn.text = teaser


func _on_intro_play() -> void:
	if _gen_thread != null:
		return
	intro_overlay.hide()
	_request_start_level(1)


func _on_intro_resume() -> void:
	if _gen_thread != null:
		return
	var target: int = max(1, int(Store.max_temple_reached))
	target = min(target, 100)
	intro_overlay.hide()
	_request_start_level(target)


func _on_intro_tutorial() -> void:
	intro_overlay.hide()
	_start_tutorial()


func _on_intro_scores() -> void:
	scores_overlay.refresh_tabs()
	scores_overlay.show()


func _on_intro_trophies() -> void:
	trophies_overlay.refresh()
	trophies_overlay.show()


func _on_intro_codex() -> void:
	codex_overlay.refresh()
	codex_overlay.show()


func _on_intro_settings() -> void:
	settings_overlay.show()


func _on_intro_voyage() -> void:
	journey_overlay.present()


# Mode Infini : on enchaîne des temples de difficulté maximale (= Temple C)
# avec un compteur interne (current_level = 200 + counter pour ne pas heurter
# 1..100 ni les niveaux cachés 101..104).
var _infinite_counter: int = 0


func _on_intro_infinite() -> void:
	if _gen_thread != null:
		return
	_infinite_counter = 0
	intro_overlay.hide()
	_request_start_level(200 + _infinite_counter)


# ------------------------------------------------------------
# Mode Daily — un temple par jour, identique pour tous
# ------------------------------------------------------------
var _is_daily: bool = false


func _on_intro_daily() -> void:
	if _gen_thread != null:
		return
	intro_overlay.hide()
	_is_daily = true
	# On utilise un niveau "marqueur" 300 pour signaler le Daily à _start_level
	current_level = 300
	hint_cell = Vector2i(-1, -1)
	step_count = 0
	hint_used_this_temple = false
	_glimpse_used_this_temple = false
	loading_overlay.show()
	_gen_done = false
	_gen_result = {}
	# Configure le seed AVANT de démarrer le thread
	generator.rng.seed = DailyModeScript.today_seed()
	generator.meditation_mode = bool(Store.get_setting("meditation_mode", false))
	generator.meditation_factor = float(Store.get_setting("meditation_factor", 1.0))
	_gen_thread = Thread.new()
	_gen_thread.start(_gen_worker.bind(DailyModeScript.today_level()))
	while not _gen_done:
		await get_tree().process_frame
	_gen_thread.wait_to_finish()
	_gen_thread = null
	var data: Dictionary = _gen_result
	data["is_daily"] = true
	data["daily_key"] = DailyModeScript.today_key()
	state.load_level(data)
	board.refresh_from_level()
	hud.set_temple(DailyModeScript.today_level())
	hud.set_altars_progress(0, data.altars.size())
	hud.set_offrandes(state.offrandes)
	hud.set_color_mode(state.color_mode())
	hud.set_next_color(state.next_color_index())
	hud.set_step_count(0)
	hud.set_mechanisms(
		bool(data.get("has_moving_source", false)),
		bool(data.get("has_timer_altars", false)),
		bool(data.get("has_neutral_cell_colors", false)))
	hud.start_temple_timer()
	loading_overlay.hide()
	board.play_intro_pulse()
	Audio.exit_hidden_silence()
	Audio.set_act(int(state.level_data.get("act", 0)))
	hud.show_whisper(
		"« Aujourd'hui, %s. Tu marches le même temple que tous les autres. »" % DailyModeScript.today_str(),
		7.0)
	temple_start_ms = Time.get_ticks_msec()
	# IMPORTANT : on rétablit un seed aléatoire pour ne pas affecter
	# les niveaux normaux lancés ensuite.
	generator.rng.randomize()


# ============================================================
# Story prologues
# ============================================================

func _request_start_level(level: int) -> void:
	# Pour les ouvertures d'acte, montre le prologue d'abord (si pas déjà vu).
	var act: int = LevelGenScript.act_for(level)
	if StoryArcsScript.is_act_starter(level) and not Store.has_seen_act(act):
		_pending_level = level
		Store.mark_act_seen(act)
		Audio.start_prologue()
		story_overlay.show_prologue(
			act,
			StoryArcsScript.act_title(act),
			StoryArcsScript.act_prologue(act),
			"Temple %d — %s" % [level, StoryArcsScript.temple_name(level)])
	else:
		_start_level(level)


func _on_story_continued() -> void:
	Audio.stop_prologue()
	if _pending_level > 0:
		var lvl: int = _pending_level
		_pending_level = 0
		_start_level(lvl)


# ============================================================
# Tutoriel
# ============================================================

func _start_tutorial() -> void:
	hint_cell = Vector2i(-1, -1)
	step_count = 0
	hint_used_this_temple = false
	_glimpse_used_this_temple = false
	current_level = 0
	# Masque le HUD pendant le tutoriel — la bulle prend tout l'espace en haut,
	# le joueur contrôle Dan au clavier ou par swipe/tap.
	hud.visible = false
	# Construit le niveau tuto et le charge
	var data: Dictionary = TutorialScript.build_tutorial_data()
	state.load_level(data)
	tutorial_overlay.state = state
	board.refresh_from_level()
	hud.set_temple(0)
	hud.set_altars_progress(0, 1)
	hud.set_offrandes(state.offrandes)
	hud.set_color_mode(false)
	tutorial_overlay.show()
	tutorial_overlay._show_step(0)
	board.play_intro_pulse()
	temple_start_ms = Time.get_ticks_msec()


func _on_tutorial_finished() -> void:
	Store.set_setting("tutorial_done", true)
	tutorial_overlay.hide()
	hud.visible = true
	intro_overlay.show()
	_refresh_intro_resume()


# ============================================================
# Niveau standard
# ============================================================

func _start_level(level: int) -> void:
	current_level = level
	hint_cell = Vector2i(-1, -1)
	step_count = 0
	hint_used_this_temple = false
	_glimpse_used_this_temple = false
	loading_overlay.show()
	_gen_result = {}
	_gen_done = false
	# Lit les paramètres sur le main thread avant de lancer le worker
	generator.meditation_mode = bool(Store.get_setting("meditation_mode", false))
	generator.meditation_factor = float(Store.get_setting("meditation_factor", 1.0))
	# Configure Méditation pour tous les modes (normal/caché/infini)
	generator.meditation_mode = bool(Store.get_setting("meditation_mode", false))
	generator.meditation_factor = float(Store.get_setting("meditation_factor", 1.0))
	# Cas spéciaux : temple caché ou mode infini
	if MysteriesScript.is_hidden_level(level):
		_gen_thread = Thread.new()
		_gen_thread.start(_gen_worker.bind(100))
	elif level >= 200:
		# Mode Infini : génère un Temple C-équivalent
		_gen_thread = Thread.new()
		_gen_thread.start(_gen_worker.bind(100))
	else:
		_gen_thread = Thread.new()
		_gen_thread.start(_gen_worker.bind(level))
	while not _gen_done:
		await get_tree().process_frame
	_gen_thread.wait_to_finish()
	_gen_thread = null
	var data: Dictionary = _gen_result
	# Étiquetage temple caché
	if MysteriesScript.is_hidden_level(level):
		var info: Dictionary = MysteriesScript.hidden_data(level)
		data["hidden_id"] = level
		data["hidden_name"] = info.get("name", "")
	state.load_level(data)
	board.refresh_from_level()
	hud.set_temple(level)
	hud.set_altars_progress(0, data.altars.size())
	hud.set_offrandes(state.offrandes)
	hud.set_color_mode(state.color_mode())
	hud.set_next_color(state.next_color_index())
	hud.set_step_count(0)
	hud.set_mechanisms(
		bool(data.get("has_moving_source", false)),
		bool(data.get("has_timer_altars", false)),
		bool(data.get("has_neutral_cell_colors", false)))
	hud.start_temple_timer()
	loading_overlay.hide()
	board.play_intro_pulse()
	# Chuchotement de Dangbé pour ce temple
	if level >= 1 and level <= 100:
		hud.show_whisper(TempleWhispersScript.get_for(level), 6.0)
	elif MysteriesScript.is_hidden_level(level):
		var info: Dictionary = MysteriesScript.hidden_data(level)
		hud.show_whisper(str(info.get("prologue", "")), 8.0)
	elif level >= 200:
		hud.show_whisper("Le cycle se prolonge. Manche %d." % (level - 199), 4.0)

	# Toast contextuel à l'apparition d'une nouvelle mécanique
	# (seul le PREMIER temple d'un acte qui introduit une mécanique).
	_show_mechanic_hint(level)


# Pédagogie : explique la nouvelle mécanique au premier temple qui l'introduit.
# Lance un message HUD persistant ~5 sec après le chuchotement Dangbé.
const MECHANIC_HINTS := {
	4: "🎨  Les écailles s'éveillent — chaque pas porte une couleur (rose · or · turquoise).",
	41: "📍  La Source voyage — repère son halo violet pulsant, c'est là que tu retournes.",
	61: "⏳  Certains autels ont un anneau qui rétrécit — vas-y AVANT qu'il disparaisse.",
	81: "🌈  Le sol porte tes écailles maintenant — chaque case respire sa couleur.",
}


func _show_mechanic_hint(level: int) -> void:
	if not MECHANIC_HINTS.has(level):
		return
	# On affiche le toast après que le chuchotement initial soit visible (6s)
	# puis on laisse le toast 5s en plus.
	await get_tree().create_timer(6.5).timeout
	if state == null or state.has_won:
		return
	hud.flash_message(str(MECHANIC_HINTS[level]), 6.0)
	# Bascule musicale : silence dans les temples cachés, sinon piste de l'acte
	if MysteriesScript.is_hidden_level(level):
		Audio.enter_hidden_silence()
	else:
		Audio.exit_hidden_silence()
		Audio.set_act(int(state.level_data.get("act", 0)))
	temple_start_ms = Time.get_ticks_msec()


func _gen_worker(level: int) -> void:
	_gen_result = generator.build_level(level)
	_gen_done = true


# ============================================================
# Boucle de jeu
# ============================================================

func _unhandled_input(event: InputEvent) -> void:
	# F2 partout : toggle le mode dev (révèle/cache le bouton Auto)
	if event is InputEventKey and event.pressed and not event.echo:
		var ek: InputEventKey = event
		if ek.physical_keycode == KEY_F2:
			_toggle_dev_mode()
			return
	# Code Konami sur l'intro
	if intro_overlay.visible and event is InputEventKey and event.pressed and not event.echo:
		_konami_check(event)
		return
	if state == null:
		return
	if state.has_won:
		return
	if intro_overlay.visible or loading_overlay.visible or trap_overlay.visible \
			or story_overlay.visible or scores_overlay.visible \
			or trophies_overlay.visible or settings_overlay.visible \
			or codex_overlay.visible or pause_overlay.visible:
		return
	if event.is_action_pressed("move_up"):
		_try_step(Vector2i(0, -1))
	elif event.is_action_pressed("move_down"):
		_try_step(Vector2i(0, 1))
	elif event.is_action_pressed("move_left"):
		_try_step(Vector2i(-1, 0))
	elif event.is_action_pressed("move_right"):
		_try_step(Vector2i(1, 0))
	elif event.is_action_pressed("ui_undo"):
		_on_undo_pressed()
	elif event.is_action_pressed("ui_reset"):
		_on_reset_pressed()
	elif event.is_action_pressed("ui_hint"):
		_on_hint_pressed()
	elif event.is_action_pressed("ui_pause"):
		_open_pause()


func _konami_check(event: InputEventKey) -> void:
	var key := event.physical_keycode
	var dir: Vector2i = Vector2i(0, 0)
	if key == KEY_UP:
		dir = Vector2i(0, -1)
	elif key == KEY_DOWN:
		dir = Vector2i(0, 1)
	elif key == KEY_LEFT:
		dir = Vector2i(-1, 0)
	elif key == KEY_RIGHT:
		dir = Vector2i(1, 0)
	else:
		_konami_idx = 0
		return
	if dir == KONAMI[_konami_idx]:
		_konami_idx += 1
		if _konami_idx >= KONAMI.size():
			_konami_idx = 0
			Store.record_konami()
			Store.unlock_hidden_level(102)
	else:
		_konami_idx = 0


func _try_step(dir: Vector2i) -> void:
	if state.try_move(dir):
		step_count += 1
		hud.set_step_count(step_count)
		hint_cell = Vector2i(-1, -1)
		hud.set_next_color(state.next_color_index())
		_update_intro_lookalike_signals()
		if not state.has_won and state.is_trapped():
			trap_overlay.show()
			Audio.play_trapped()
	else:
		board.flash_blocked()
		Audio.play_blocked()


func _update_intro_lookalike_signals() -> void:
	# Mise à jour optionnelle d'indicateurs HUD (chrono autels etc.).
	if hud.has_method("set_altars_overview"):
		hud.set_altars_overview(state)


func _on_moved(_prev_head: Vector2i, _new_head: Vector2i) -> void:
	board.animate_head_step()
	# Couleur du pas qu'on vient de poser : (snake.size() - 1) % 3
	var color_for_step: int = -1
	if bool(state.color_mode()):
		color_for_step = (int(state.snake.size()) - 1) % 3
	Audio.play_step(color_for_step)
	# Tic-tac d'urgence si un autel chrono entre dans le rouge
	_check_timer_tick_urgency()


func _check_timer_tick_urgency() -> void:
	# Murmure fon si l'un des autels chrono va expirer dans <= 3 pas.
	# "houn" à 3, "kpo" à 2, "vìví" à 1.
	if not state.has_timer_altars():
		return
	var min_remaining: int = 999
	for al in state.altars():
		var ms: int = int(al.get("max_step", -1))
		if ms < 0:
			continue
		if state.visited.has(al.cell):
			continue
		var remaining: int = ms - int(state.snake.size())
		if remaining > 0 and remaining < min_remaining:
			min_remaining = remaining
	if min_remaining == 3 or min_remaining == 2 or min_remaining == 1:
		Audio.play_timer_tick(min_remaining)


func _on_altar_lit(cell: Vector2i) -> void:
	hud.set_altars_progress(state.lit_count(), state.altars().size())
	board.play_altar_burst(cell)
	Audio.play_altar()
	# Pour les autels chronomètres : compter "safe lit" si le timer existait.
	for al in state.altars():
		if Vector2i(al.cell) == cell:
			if int(al.get("max_step", -1)) >= 0:
				Store.record_timer_altar_lit(true)
			break


func _on_altar_extinguished(cell: Vector2i) -> void:
	board.play_altar_death(cell)
	Audio.play_altar_death()
	Store.record_timer_altar_lit(false)
	if state.is_trapped() and not state.has_won:
		trap_overlay.show()
		Audio.play_trapped()


func _on_undone(_removed: Vector2i) -> void:
	hud.set_offrandes(state.offrandes)
	hud.set_altars_progress(state.lit_count(), state.altars().size())
	hud.set_next_color(state.next_color_index())
	step_count = max(0, step_count - 1)
	hud.set_step_count(step_count)
	hint_cell = Vector2i(-1, -1)
	board.queue_redraw()
	if trap_overlay.visible and not state.is_trapped():
		trap_overlay.hide()


func _on_reset_done() -> void:
	hud.set_offrandes(state.offrandes)
	hud.set_altars_progress(state.lit_count(), state.altars().size())
	hud.set_next_color(state.next_color_index())
	hint_cell = Vector2i(-1, -1)
	step_count = 0
	hud.set_step_count(0)
	hint_used_this_temple = false
	_glimpse_used_this_temple = false
	temple_start_ms = Time.get_ticks_msec()
	hud.start_temple_timer()
	board.queue_redraw()
	trap_overlay.hide()


func _on_won() -> void:
	board.play_ouroboros_close()
	hud.stop_temple_timer()
	var elapsed_ms: int = Time.get_ticks_msec() - temple_start_ms
	# Cas spécial : Daily
	if _is_daily:
		var used_off_d: int = GameStateScript.MAX_OFFRANDES - int(state.offrandes)
		Store.record_daily_result(
			DailyModeScript.today_key(),
			DailyModeScript.today_level(),
			step_count, elapsed_ms, used_off_d, hint_used_this_temple, true)
		# Construit la chaîne de partage et la met dans le presse-papier
		var mechs: Array = DailyModeScript.mechs_for_level(DailyModeScript.today_level())
		var share: String = DailyModeScript.build_share_string(
			step_count, elapsed_ms, used_off_d, hint_used_this_temple, mechs)
		DisplayServer.clipboard_set(share)
		# Sur le Web mobile, tente la Web Share API (ouvre la share sheet native)
		_try_web_share(share)
		# Affiche un panneau win simplifié + message
		var pal_count_d: int = 0
		if bool(state.color_mode()):
			pal_count_d = int(state.snake.size()) / 3
		win_overlay.show_stats(DailyModeScript.today_level(),
			step_count, used_off_d, pal_count_d,
			elapsed_ms, 1, [])
		hud.flash_message("🐍 Résultat Daily copié — partage-le où tu veux !", 6.0)
		Audio.play_victory()
		return
	# Cas normal (non-Daily)
	_on_won_standard(elapsed_ms)


# Sur le Web, essaie d'ouvrir la share sheet native du système.
# Sur desktop, fallback silencieux : le presse-papier contient déjà le texte.
func _try_web_share(text: String) -> void:
	if not OS.has_feature("web"):
		return
	if JavaScriptBridge == null:
		return
	# Vérifie si la Web Share API est dispo (Chrome mobile, Safari iOS, etc.)
	var has_share = JavaScriptBridge.eval("typeof navigator.share === 'function'", true)
	if not bool(has_share):
		return
	# Échappe les retours à la ligne et guillemets pour le JS
	var safe: String = text.replace("\\", "\\\\").replace("`", "\\`").replace("\n", "\\n")
	var js: String = "navigator.share({title:'Dan Daily',text:`%s`}).catch(()=>{});" % safe
	JavaScriptBridge.eval(js, true)


# Logique de victoire pour les temples standards (non-Daily)
func _on_won_standard(elapsed_ms: int) -> void:
	var pal_count: int = 0
	if bool(state.color_mode()):
		pal_count = int(state.snake.size()) / 3
	var used: int = GameStateScript.MAX_OFFRANDES - int(state.offrandes)
	var sol_len: int = (state.level_data.solution as Array).size()
	# Persistance + trophées (sauf en tuto)
	if current_level >= 1:
		# Sauve la solution canonique pour le palimpseste et la cinématique finale
		Store.record_solution(current_level, state.level_data.solution)
		Store.record_victory(current_level)
		# Les fragments du Codex ne sont PLUS débloqués automatiquement.
		# Ils apparaissent en glyphe à capturer après une victoire pure
		# (voir _on_win_continue).
		var result: Dictionary = Store.add_score(current_level, elapsed_ms, step_count, used,
			hint_used_this_temple, sol_len)
		# Mystères : déclencheurs après-victoire
		var ctx: Dictionary = {
			"perfect_streak": int(Store.stats.get("perfect_streak", 0)),
			"timer_perfect_count": int(Store.stats.get("timer_perfect_count", 0)),
			"total_completed": int(Store.stats.get("total_completed", 0)),
		}
		for hidden_lvl in MysteriesScript.check_unlocks_after_victory(current_level, ctx):
			Store.unlock_hidden_level(hidden_lvl)
		# Trophée si on a vaincu un temple caché
		if state.level_data.has("hidden_id"):
			var hinfo: Dictionary = MysteriesScript.hidden_data(int(state.level_data.hidden_id))
			Store.unlock_trophy(hinfo.get("trophy", ""))
		win_overlay.show_stats(current_level, step_count, used, pal_count,
			elapsed_ms, int(result.rank), result.list)
	else:
		# Tuto : pas de score, juste l'overlay
		win_overlay.show_stats(0, step_count, used, pal_count, elapsed_ms, -1, [])
	Audio.play_victory()


# Indice à 3 niveaux :
# - 1er clic du temple : COUP D'ŒIL — révèle seulement la COULEUR du prochain pas (gratuit, ne casse pas Œil clair)
# - 2e clic : SOUFFLE — révèle la CELLULE du prochain pas (coûte 1 offrande, casse Œil clair)
# - depuis Trap : Voir la solution (toutes offrandes) — voie complète
var _glimpse_used_this_temple: bool = false


func _on_hint_pressed() -> void:
	if state.has_won:
		return
	# Niveau 1 : "Coup d'œil" — couleur du prochain pas seulement
	if not _glimpse_used_this_temple:
		_glimpse_used_this_temple = true
		var nc: int = int(state.next_color_index())
		var col_names := ["rose", "or", "turquoise"]
		if state.color_mode():
			hud.flash_message("👁  Coup d'œil : la prochaine écaille est [b]%s[/b]" % col_names[nc], 4.0)
		else:
			hud.flash_message("👁  Coup d'œil : avance vers un autel et reviens à la Source", 4.0)
		Audio.play_hint()
		return
	# Niveau 2 : "Souffle" — cellule précise, coûte 1 offrande, casse Œil clair
	if int(state.offrandes) <= 0:
		hud.flash_message("Plus d'offrande pour un indice plus profond — offre, recommence, ou voie complète depuis Piégé")
		return
	hint_used_this_temple = true
	state.offrandes = int(state.offrandes) - 1
	hud.set_offrandes(state.offrandes)
	var snap: Dictionary = state.snapshot_for_solver()
	var solver = SolverScript.new()
	var solution: Array = state.level_data.solution
	var on_prefix := true
	if state.snake.size() <= solution.size():
		for i in state.snake.size():
			if state.snake[i] != solution[i]:
				on_prefix = false
				break
	else:
		on_prefix = false
	if on_prefix and state.snake.size() < solution.size():
		hint_cell = solution[state.snake.size()]
		board.play_hint_pulse(hint_cell)
		Audio.play_hint()
		return
	var next: Vector2i = solver.solve_from(snap, 220000)
	if next == Vector2i(-99, -99):
		hud.flash_message("Le flux est perdu d'ici — offre une offrande ou recommence")
	else:
		hint_cell = next
		board.play_hint_pulse(next)
		Audio.play_hint()


func _on_undo_pressed() -> void:
	if state.has_won:
		return
	state.undo()
	hud.set_offrandes(state.offrandes)


func _on_reset_pressed() -> void:
	state.reset()
	hud.set_offrandes(state.offrandes)


# DEV — Auto-résolution : rejoue la solution canonique pas à pas.
# À retirer avant le lancement final (cherche les marqueurs "DEV —" pour tout
# débrancher proprement : le bouton dans HUD.tscn + @onready + .connect ci-dessus
# + cette fonction).
var _auto_solving: bool = false

func _on_auto_solve_pressed() -> void:
	if state == null or state.has_won:
		return
	if _auto_solving:
		return
	if state.level_data.is_empty():
		return
	_auto_solving = true
	# Reset d'abord pour partir d'un état propre, sans consommer d'offrande.
	state.reset()
	hud.set_offrandes(state.offrandes)
	hud.set_altars_progress(state.lit_count(), state.altars().size())
	hud.set_next_color(state.next_color_index())
	step_count = 0
	hint_used_this_temple = false
	_glimpse_used_this_temple = false
	trap_overlay.hide()
	board.queue_redraw()
	await get_tree().process_frame
	var solution: Array = state.level_data.solution
	# Marque comme "indice utilisé" pour ne pas fausser les stats Sans Indice
	hint_used_this_temple = true
	for i in range(1, solution.size()):
		if state == null or state.has_won:
			break
		var prev: Vector2i = solution[i - 1]
		var cur: Vector2i = solution[i]
		var dir: Vector2i = cur - prev
		_try_step(dir)
		# Pause visible mais rapide
		await get_tree().create_timer(0.06).timeout
	_auto_solving = false


func _on_trap_show_solution() -> void:
	# Consomme toutes les offrandes restantes pour révéler la solution canonique
	if state == null or state.has_won:
		return
	if int(state.offrandes) <= 0:
		hud.flash_message("Plus d'offrande à donner.")
		return
	state.offrandes = 0
	hud.set_offrandes(0)
	hint_used_this_temple = true
	# Le board affiche la solution complète en pointillés dorés
	board.show_full_solution(state.level_data.solution)
	hud.flash_message("La voie t'est révélée. Marche-la.")
	trap_overlay.hide()


# ============================================================
# Mode dev caché — révèle/cache le bouton Auto
# Accès : F2 (clavier), long-press 3s sur le titre "Dan" (tactile),
# ou ?dev=1 dans l'URL (Web export).
# ============================================================

var _title_press_t: float = -1.0
const TITLE_LONGPRESS_SECS := 3.0


func _check_dev_url_param() -> void:
	# Sur Web uniquement : lit ?dev=1 dans l'URL pour activer le mode dev
	if OS.has_feature("web"):
		if JavaScriptBridge != null:
			var loc = JavaScriptBridge.eval("window.location.search", true)
			if typeof(loc) == TYPE_STRING and "dev=1" in str(loc):
				Store.set_setting("dev_mode", true)


func _apply_dev_mode_visibility() -> void:
	var on: bool = bool(Store.get_setting("dev_mode", false))
	if auto_solve_button != null:
		auto_solve_button.visible = on


func _toggle_dev_mode() -> void:
	var current: bool = bool(Store.get_setting("dev_mode", false))
	Store.set_setting("dev_mode", not current)
	_apply_dev_mode_visibility()
	if not current:
		hud.flash_message("🪄 Mode dev activé — bouton Auto disponible", 3.0)
	else:
		hud.flash_message("Mode dev désactivé", 2.0)


func _on_title_input(event: InputEvent) -> void:
	# Détecte un long-press sur le titre "Dan" de l'intro
	if event is InputEventMouseButton:
		var em: InputEventMouseButton = event
		if em.button_index == MOUSE_BUTTON_LEFT:
			if em.pressed:
				_title_press_t = Time.get_ticks_msec() / 1000.0
			else:
				_title_press_t = -1.0
	elif event is InputEventScreenTouch:
		var et: InputEventScreenTouch = event
		if et.pressed:
			_title_press_t = Time.get_ticks_msec() / 1000.0
		else:
			_title_press_t = -1.0


func _process(_delta: float) -> void:
	# Détection du long-press en cours
	if _title_press_t > 0.0:
		var held: float = Time.get_ticks_msec() / 1000.0 - _title_press_t
		if held >= TITLE_LONGPRESS_SECS:
			_title_press_t = -1.0
			_toggle_dev_mode()


# ============================================================
# Pause (touche P) — suspend chrono, montre overlay
# ============================================================
var _paused_at_ms: int = -1


func _open_pause() -> void:
	if state == null or state.has_won:
		return
	if intro_overlay.visible or loading_overlay.visible or pause_overlay.visible:
		return
	_paused_at_ms = Time.get_ticks_msec()
	hud.stop_temple_timer()
	pause_overlay.open()


func _on_pause_resumed() -> void:
	if _paused_at_ms > 0:
		var paused_duration: int = Time.get_ticks_msec() - _paused_at_ms
		temple_start_ms += paused_duration
		hud.temple_start_ms += paused_duration
		hud.temple_timer_running = true
	_paused_at_ms = -1
	pause_overlay.close()


func _on_pause_abandoned() -> void:
	_paused_at_ms = -1
	pause_overlay.close()
	_on_abandon_pressed()


func _on_abandon_pressed() -> void:
	# Retour à l'intro, sans enregistrer de score.
	trap_overlay.hide()
	win_overlay.hide()
	tutorial_overlay.hide()
	if state != null:
		state.reset()
	_is_daily = false
	intro_overlay.show()
	_refresh_intro_resume()


var _pending_next_level: int = 0


func _on_win_continue() -> void:
	if _gen_thread != null:
		return
	win_overlay.hide()
	# Cas spécial : Daily → retour à l'intro après la victoire
	if _is_daily:
		_is_daily = false
		_pending_next_level = -1
		_proceed_to_next_level()
		return
	# Détermine le prochain niveau
	if MysteriesScript.is_hidden_level(current_level):
		_pending_next_level = -1   # retour à l'intro
	elif current_level >= 200:
		# Mode infini : continue
		_infinite_counter += 1
		_pending_next_level = 200 + _infinite_counter
	elif current_level >= 100:
		_pending_next_level = -2   # déclenche la cinématique finale
	else:
		_pending_next_level = current_level + 1

	# Si la victoire est "pure" (0 offrande, sans indice), on tente une glyphe
	# du Codex pour les fragments dont unlock_level est atteint mais qui ne
	# sont pas encore débloqués.
	var used_off: int = GameStateScript.MAX_OFFRANDES - int(state.offrandes)
	var pure: bool = used_off == 0 and not hint_used_this_temple
	if pure and current_level >= 1:
		var next_frag = _next_unlockable_fragment()
		if not next_frag.is_empty():
			glyph_overlay.present(int(next_frag.id), str(next_frag.title))
			return
	_proceed_to_next_level()


func _next_unlockable_fragment() -> Dictionary:
	for f in MysteriesScript.CODEX_FRAGMENTS:
		var fid: int = int(f.id)
		if Store.is_fragment_unlocked(fid):
			continue
		if current_level >= int(f.unlock_level):
			return f
	return {}


func _on_glyph_captured(fragment_id: int) -> void:
	Store.unlock_fragment(fragment_id)
	_proceed_to_next_level()


func _on_glyph_missed(_fragment_id: int) -> void:
	# Pas de pénalité : le fragment réapparaîtra à la prochaine victoire pure.
	_proceed_to_next_level()


func _proceed_to_next_level() -> void:
	if _pending_next_level == -1:
		intro_overlay.show()
		_refresh_intro_resume()
	elif _pending_next_level == -2:
		# Cinématique finale après Temple C
		ending_overlay.start()
	else:
		_request_start_level(_pending_next_level)
	_pending_next_level = 0


func _on_ending_finished() -> void:
	ending_overlay.hide()
	journey_overlay.present()


func _on_journey_closed() -> void:
	intro_overlay.show()
	_refresh_intro_resume()

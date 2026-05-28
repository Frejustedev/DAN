extends Node

# Singleton audio (autoload).
# Stratégie :
#   - SFX courts synthétisés (procédural) via AudioStreamGenerator
#     pour les interactions de jeu (pas, blocage, hint, etc.).
#   - Fichiers audio (.ogg ou .mp3) du dossier audio/ pour la musique
#     et les stingers narratifs (victory, prologue, hidden, trophy...).
# Les fichiers manquants sont automatiquement ignorés.

signal sound_state_changed(enabled: bool)
signal music_state_changed(enabled: bool)

var enabled: bool = true
var music_enabled: bool = false
var sample_rate: float = 22050.0

# Procédural — SFX d'interaction
var player_step: AudioStreamPlayer
var player_altar: AudioStreamPlayer
var player_blocked: AudioStreamPlayer
var player_hint: AudioStreamPlayer
var player_altar_death: AudioStreamPlayer
var player_timer_tick: AudioStreamPlayer

# Musiques et stingers (fichiers)
var music_player: AudioStreamPlayer        # boucle d'ambiance principale
var prologue_player: AudioStreamPlayer     # narration d'acte
var stinger_victory: AudioStreamPlayer
var stinger_hidden: AudioStreamPlayer
var stinger_trapped: AudioStreamPlayer
var stinger_trophy: AudioStreamPlayer
var stinger_fragment: AudioStreamPlayer

# Variations de musique par acte (si fichiers présents)
var music_act_players: Array = []   # [AudioStreamPlayer or null] indexed 1..5

var _music_target_db: float = -16.0
var _prologue_target_db: float = -10.0
var _stinger_db: float = -6.0


func _ready() -> void:
	_make_procedural_players()
	_load_music_and_stingers()
	# Restaure préférences
	enabled = bool(Store.get_setting("sfx", true))
	# Migration : si un fichier de musique vient d'apparaître et que l'utilisateur
	# n'a jamais vu cette option, on l'active automatiquement.
	if music_player != null and music_player.stream != null \
			and not bool(Store.get_setting("music_introduced", false)):
		Store.set_setting("music", true)
		Store.set_setting("music_introduced", true)
	music_enabled = bool(Store.get_setting("music", true))
	# Diagnostic : très utile en web export pour voir ce qui se charge.
	print("[Audio] _ready : sfx=", enabled, " music=", music_enabled,
		" music_stream=", music_player.stream,
		" victory=", stinger_victory.stream)
	set_music(music_enabled)
	# Web : l'AudioContext est suspendu jusqu'au premier input utilisateur.
	# On force un essai différé au cas où il faut "ranimer" la lecture.
	get_tree().create_timer(0.5).timeout.connect(_resume_after_first_input)


# Connecte un listener pour relancer la musique sur le premier input (Web autoplay).
var _autoplay_unlocked: bool = false


func _resume_after_first_input() -> void:
	if _autoplay_unlocked:
		return
	get_viewport().connect("gui_focus_changed", _on_first_focus)
	# Et on hooke aussi tout input
	get_tree().root.set_process_input(true)


func _on_first_focus(_node) -> void:
	_unlock_audio()


func _unlock_audio() -> void:
	if _autoplay_unlocked:
		return
	_autoplay_unlocked = true
	print("[Audio] _unlock_audio : reprise musicale")
	if music_enabled:
		_start_music_for_act(_current_act)


func _input(event: InputEvent) -> void:
	if not _autoplay_unlocked:
		if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch:
			_unlock_audio()


# ============================================================
# Setup
# ============================================================

func _make_procedural_players() -> void:
	for name in ["step", "altar", "blocked", "hint", "altar_death", "timer_tick"]:
		var p := AudioStreamPlayer.new()
		add_child(p)
		var gen := AudioStreamGenerator.new()
		gen.mix_rate = sample_rate
		gen.buffer_length = 0.6
		p.stream = gen
		p.volume_db = -10.0
		set("player_" + name, p)


func _load_music_and_stingers() -> void:
	# Joueur de musique principal
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	music_player.volume_db = _music_target_db
	var ms := _load_first(["res://audio/music.ogg", "res://audio/music.mp3", "res://audio/music.wav"])
	if ms != null:
		_set_loop(ms, true)
		music_player.stream = ms

	# Variations par acte : music_act1.* à music_act5.*
	music_act_players.append(null)  # index 0 inutilisé
	for act in range(1, 6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		p.volume_db = _music_target_db
		var s := _load_first([
			"res://audio/music_act%d.ogg" % act,
			"res://audio/music_act%d.mp3" % act,
		])
		if s != null:
			_set_loop(s, true)
			p.stream = s
		music_act_players.append(p)

	# Prologue (narration d'acte)
	prologue_player = AudioStreamPlayer.new()
	add_child(prologue_player)
	prologue_player.volume_db = _prologue_target_db
	var ps := _load_first(["res://audio/prologue.ogg", "res://audio/prologue.mp3"])
	if ps != null:
		_set_loop(ps, true)   # par sécurité si l'utilisateur prend son temps
		prologue_player.stream = ps

	# Stingers (one-shot)
	stinger_victory = _make_stinger(["res://audio/victory.ogg", "res://audio/victory.mp3"])
	stinger_hidden = _make_stinger([
		"res://audio/hidden_reveal.ogg", "res://audio/hidden_reveal.mp3",
		"res://audio/hidden-reveal.ogg", "res://audio/hidden-reveal.mp3",
	])
	stinger_trapped = _make_stinger(["res://audio/trapped.ogg", "res://audio/trapped.mp3"])
	stinger_trophy = _make_stinger(["res://audio/trophy.ogg", "res://audio/trophy.mp3"])
	stinger_fragment = _make_stinger([
		"res://audio/fragment_unlock.ogg", "res://audio/fragment_unlock.mp3",
		"res://audio/unlock.ogg", "res://audio/unlock.mp3",
	])


func _make_stinger(paths: Array) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	add_child(p)
	p.volume_db = _stinger_db
	var s := _load_first(paths)
	if s != null:
		_set_loop(s, false)
		p.stream = s
	return p


func _load_first(paths: Array) -> AudioStream:
	# Essai 1 : ResourceLoader (fonctionne pour les fichiers importés via l'éditeur)
	for path in paths:
		if ResourceLoader.exists(path):
			var r = load(path)
			if r is AudioStream:
				return r
	# Essai 2 : chargement direct depuis le disque, sans .import requis
	for path in paths:
		if FileAccess.file_exists(path):
			var s := _load_audio_direct(path)
			if s != null:
				return s
	return null


func _load_audio_direct(path: String) -> AudioStream:
	# Charge un fichier audio sans dépendre du système d'import de Godot.
	# Supporte .mp3 et .ogg (les deux formats Suno).
	var lower := path.to_lower()
	var data := FileAccess.get_file_as_bytes(path)
	if data.is_empty():
		push_warning("Audio : impossible de lire " + path)
		return null
	if lower.ends_with(".mp3"):
		var s := AudioStreamMP3.new()
		s.data = data
		return s
	if lower.ends_with(".ogg"):
		var s := AudioStreamOggVorbis.new()
		# Godot 4.6 : AudioStreamOggVorbis utilise packet_sequence + loaded buffer
		# via load_from_buffer
		if s.has_method("load_from_buffer"):
			s = AudioStreamOggVorbis.load_from_buffer(data)
		else:
			# fallback générique
			s = null
		return s
	if lower.ends_with(".wav"):
		var s := AudioStreamWAV.new()
		s.data = data
		return s
	return null


func _set_loop(s: AudioStream, on: bool) -> void:
	if s is AudioStreamMP3:
		(s as AudioStreamMP3).loop = on
	elif s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = on
	# wav non géré ici, on suppose pas de wav longs


# ============================================================
# API publique — interrupteurs
# ============================================================

func set_enabled(on: bool) -> void:
	enabled = on
	sound_state_changed.emit(on)


func set_music(on: bool) -> void:
	music_enabled = on
	if on:
		_start_music_for_act(_current_act)
	else:
		_stop_all_music()
	music_state_changed.emit(on)


func has_music_file() -> bool:
	return music_player != null and music_player.stream != null


# ============================================================
# Musique par acte
# ============================================================

var _current_act: int = 0
var _hidden_silence: bool = false


func set_act(act: int) -> void:
	if act == _current_act and not _hidden_silence:
		return
	_current_act = act
	_hidden_silence = false
	if music_enabled:
		_start_music_for_act(act)


# Coupe toute la musique pour les temples cachés : on n'entend que les pas.
func enter_hidden_silence() -> void:
	_hidden_silence = true
	_stop_all_music()


func exit_hidden_silence() -> void:
	_hidden_silence = false
	if music_enabled:
		_start_music_for_act(_current_act)


func _start_music_for_act(act: int) -> void:
	# Choisit la piste : music_act{N} si fichier présent, sinon music par défaut.
	var target: AudioStreamPlayer = music_player
	if act >= 1 and act <= 5:
		var p = music_act_players[act]
		if p != null and p.stream != null:
			target = p
	# Stop les autres
	for p in music_act_players:
		if p != null and p != target:
			p.stop()
	if music_player != target:
		music_player.stop()
	if target.stream == null:
		return
	if not target.playing:
		target.volume_db = -60.0
		target.play()
		var tw := create_tween()
		tw.tween_property(target, "volume_db", _music_target_db, 1.5)


func _stop_all_music() -> void:
	music_player.stop()
	for p in music_act_players:
		if p != null:
			p.stop()
	prologue_player.stop()


# ============================================================
# Prologue (musique narrative pendant un Story screen)
# ============================================================

func start_prologue() -> void:
	if prologue_player.stream == null:
		return
	# Baisse la musique courante
	var current_music: AudioStreamPlayer = _current_music_player()
	if current_music != null and current_music.playing:
		var tw := create_tween()
		tw.tween_property(current_music, "volume_db", -48.0, 0.4)
	prologue_player.volume_db = -60.0
	prologue_player.play()
	var tw2 := create_tween()
	tw2.tween_property(prologue_player, "volume_db", _prologue_target_db, 0.6)


func stop_prologue() -> void:
	if not prologue_player.playing and prologue_player.stream == null:
		return
	var tw := create_tween()
	tw.tween_property(prologue_player, "volume_db", -60.0, 0.5)
	tw.tween_callback(func(): prologue_player.stop())
	# Rétablit la musique courante
	var current_music: AudioStreamPlayer = _current_music_player()
	if current_music != null and music_enabled:
		if not current_music.playing:
			current_music.volume_db = -60.0
			current_music.play()
		var tw2 := create_tween()
		tw2.tween_property(current_music, "volume_db", _music_target_db, 0.6)


func _current_music_player() -> AudioStreamPlayer:
	if _current_act >= 1 and _current_act <= 5:
		var p = music_act_players[_current_act]
		if p != null and p.stream != null:
			return p
	return music_player


# ============================================================
# Stingers
# ============================================================

func play_victory() -> void:
	if stinger_victory.stream != null:
		_play_capped(stinger_victory, 4.0, 0.8)
	else:
		_chord(player_altar, [220.0, 330.0, 440.0, 660.0, 880.0], 0.55, 0.40)


func play_hidden_reveal() -> void:
	if stinger_hidden.stream != null:
		_play_capped(stinger_hidden, 5.0, 1.0)


func play_trapped() -> void:
	if stinger_trapped.stream != null:
		_play_capped(stinger_trapped, 2.5, 0.6)


func play_trophy() -> void:
	if stinger_trophy.stream != null:
		_play_capped(stinger_trophy, 3.0, 0.6)


func play_fragment_unlock() -> void:
	if stinger_fragment.stream != null:
		_play_capped(stinger_fragment, 4.0, 0.8)


# Joue un stinger avec un cap de durée et un fondu de sortie.
# total_secs = durée maximale audible.
# fade_secs = portion finale en fondu vers -60 dB.
func _play_capped(player: AudioStreamPlayer, total_secs: float, fade_secs: float) -> void:
	if not enabled and not music_enabled:
		# Si tout est coupé côté utilisateur, ne fait rien.
		return
	# Stop tout fondu en cours
	player.volume_db = _stinger_db
	player.play()
	var pre: float = maxf(0.0, total_secs - fade_secs)
	var tw := create_tween()
	tw.tween_interval(pre)
	tw.tween_property(player, "volume_db", -60.0, fade_secs)
	tw.tween_callback(func():
		player.stop()
		player.volume_db = _stinger_db)


# ============================================================
# SFX courts (procéduraux)
# ============================================================

# Pas : timbre dépend de la couleur d'écaille (en mode couleur)
func play_step(color_idx: int = -1) -> void:
	var freq: float = 280.0
	if color_idx == 0:
		freq = 320.0    # rose, aigu doux
	elif color_idx == 1:
		freq = 230.0    # or, médian-grave
	elif color_idx == 2:
		freq = 380.0    # turquoise, aigu clair
	_burst(player_step, freq, 0.07, 0.22)


func play_altar() -> void:
	# Accord majeur élargi (do-mi-sol-do octave)
	_chord(player_altar, [392.0, 494.0, 587.0, 784.0], 0.22, 0.32)


func play_blocked() -> void:
	# Grave + soufflement (deux ondes)
	_chord(player_blocked, [110.0, 165.0], 0.10, 0.40)


func play_hint() -> void:
	# Double note ascendante claire
	_chord(player_hint, [660.0, 990.0], 0.15, 0.28)


func play_altar_death() -> void:
	# Descendante triste : note grave qui décroche
	_chord(player_altar_death, [220.0, 175.0], 0.30, 0.32)


func play_timer_tick(remaining: int = 0) -> void:
	# Murmure fon court à 3/2/1 pas restant.
	# Synthèse "voix" : formants + petit vibrato + bruit léger,
	# évoque "houn" (3), "kpo" (2), "vìví" (1) sans être de la vraie voix.
	_play_whisper(player_timer_tick, remaining)


func _play_whisper(player: AudioStreamPlayer, remaining: int) -> void:
	if not enabled:
		return
	# Paramètres par syllabe
	# remaining 3 → "houn" : sombre, voyelle ronde
	# remaining 2 → "kpo"  : abrupt, plus court
	# remaining 1 → "vìví" : nasal aigu, urgent
	var f1: float = 200.0
	var f2: float = 600.0
	var duration: float = 0.30
	var vol: float = 0.30
	var noise_amt: float = 0.20
	if remaining >= 3:
		f1 = 180.0     # "houn" : voix grave ronde
		f2 = 540.0
		duration = 0.35
		vol = 0.26
	elif remaining == 2:
		f1 = 220.0     # "kpo" : claque brève
		f2 = 800.0
		duration = 0.22
		vol = 0.30
		noise_amt = 0.35
	else:
		f1 = 320.0     # "vìví" : aigu nasal urgent
		f2 = 1100.0
		duration = 0.28
		vol = 0.34
		noise_amt = 0.18

	player.play()
	var pb: AudioStreamGeneratorPlayback = player.get_stream_playback()
	if pb == null:
		return
	var n: int = int(duration * sample_rate)
	var avail: int = pb.get_frames_available()
	n = min(n, avail)
	for i in n:
		var t: float = float(i) / sample_rate
		# Enveloppe : montée rapide, plateau, descente lente (forme de souffle)
		var env: float = 1.0
		var attack: float = 0.03
		var release: float = duration * 0.55
		if t < attack:
			env = t / attack
		elif t > duration - release:
			env = 1.0 - (t - (duration - release)) / release
		env = clampf(env, 0.0, 1.0)
		# Vibrato léger (4-6 Hz)
		var vibrato: float = 1.0 + 0.015 * sin(t * 5.0 * TAU)
		# Deux formants additionnés
		var s1: float = sin(t * f1 * vibrato * TAU) * 0.65
		var s2: float = sin(t * f2 * vibrato * TAU) * 0.35
		# Bruit pour la qualité "souffle"
		var noise: float = (randf() * 2.0 - 1.0) * noise_amt
		var v: float = (s1 + s2 + noise * 0.4) * env * vol
		pb.push_frame(Vector2(v, v))


# ============================================================
# Synthétiseurs élémentaires
# ============================================================

func _burst(player: AudioStreamPlayer, freq: float, duration: float, vol: float) -> void:
	if not enabled:
		return
	player.play()
	var pb: AudioStreamGeneratorPlayback = player.get_stream_playback()
	if pb == null:
		return
	var n: int = int(duration * sample_rate)
	var avail: int = pb.get_frames_available()
	n = min(n, avail)
	for i in n:
		var t: float = float(i) / sample_rate
		var envelope: float = exp(-t * 18.0)
		var v: float = sin(t * freq * TAU) * envelope * vol
		pb.push_frame(Vector2(v, v))


func _chord(player: AudioStreamPlayer, freqs: Array, duration: float, vol: float) -> void:
	if not enabled:
		return
	player.play()
	var pb: AudioStreamGeneratorPlayback = player.get_stream_playback()
	if pb == null:
		return
	var n: int = int(duration * sample_rate)
	var avail: int = pb.get_frames_available()
	n = min(n, avail)
	for i in n:
		var t: float = float(i) / sample_rate
		var envelope: float = exp(-t * 4.0)
		var sum: float = 0.0
		for f in freqs:
			sum += sin(t * float(f) * TAU)
		sum /= float(max(1, freqs.size()))
		var v: float = sum * envelope * vol
		pb.push_frame(Vector2(v, v))

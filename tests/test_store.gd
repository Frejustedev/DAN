extends SceneTree

# Test du Store : persistance, scores, trophées.
# Important : il écrit dans user://dan_save.cfg, donc on commence par wipe.

func _init() -> void:
	var s = root.get_node_or_null("Store")
	if s == null:
		# en --script direct, l'autoload n'est pas chargé ; on instancie à la main
		var Klass = load("res://scripts/Store.gd")
		s = Klass.new()
		root.add_child(s)
		await process_frame

	var failures: int = 0

	s.wipe_save()
	if s.max_temple_reached != 1:
		print("[KO] max_temple par défaut != 1")
		failures += 1

	# Enregistre un score, sans offrande, sans indice
	var r1: Dictionary = s.add_score(1, 12345, 24, 0, false, 24)
	if r1.rank != 1:
		print("[KO] premier score doit être rang 1, reçu %d" % int(r1.rank))
		failures += 1
	if not s.has_trophy("sans_offrande"):
		print("[KO] trophée sans_offrande pas débloqué")
		failures += 1
	if not s.has_trophy("sans_indice"):
		print("[KO] trophée sans_indice pas débloqué")
		failures += 1
	if not s.has_trophy("vif"):
		print("[KO] trophée vif pas débloqué")
		failures += 1

	# Score plus mauvais (plus de pas) — doit être rang 2
	var r2: Dictionary = s.add_score(1, 9999, 30, 1, true, 24)
	if r2.rank != 2:
		print("[KO] second score (pire) doit être rang 2, reçu %d" % int(r2.rank))
		failures += 1

	# Score meilleur (moins de pas) — doit prendre rang 1
	var r3: Dictionary = s.add_score(1, 10000, 22, 0, false, 24)
	if r3.rank != 1:
		print("[KO] nouveau meilleur score doit être rang 1, reçu %d" % int(r3.rank))
		failures += 1

	# Top doit avoir au plus 5 entrées
	var top: Array = s.get_scores_for(1)
	if top.size() > 5:
		print("[KO] top devrait être tronqué à 5")
		failures += 1

	# Victoire Temple 1 → max_temple = 2
	s.record_victory(1)
	if s.max_temple_reached != 2:
		print("[KO] après victoire Temple 1, max_temple devrait être 2, est %d" % s.max_temple_reached)
		failures += 1
	if not s.has_trophy("premiere_victoire"):
		print("[KO] trophée premiere_victoire pas débloqué")
		failures += 1

	# Récharge depuis disque
	var s2_klass = load("res://scripts/Store.gd")
	var s2 = s2_klass.new()
	root.add_child(s2)
	await process_frame
	s2.load_data()
	if s2.max_temple_reached != 2:
		print("[KO] persistance cassée, max_temple = %d" % s2.max_temple_reached)
		failures += 1
	if not s2.has_trophy("premiere_victoire"):
		print("[KO] persistance cassée, premiere_victoire absent")
		failures += 1
	if s2.get_scores_for(1).is_empty():
		print("[KO] persistance cassée, scores vidés")
		failures += 1

	# Format de temps
	var formatted: String = s.format_time(123456)
	if formatted != "02:03.456":
		print("[KO] format_time bug, attendu '02:03.456', reçu '%s'" % formatted)
		failures += 1

	# Wipe pour ne pas polluer les essais ultérieurs
	s.wipe_save()

	if failures == 0:
		print("Smoke-test Store : OK")
		quit(0)
	else:
		print("Smoke-test Store : %d échecs" % failures)
		quit(1)

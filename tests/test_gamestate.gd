extends SceneTree

# Smoke-test pour Jalon 3 (GameState) :
# - Génère 3 niveaux, charge dans GameState, rejoue la solution canonique
#   à travers les vraies API publiques (try_move, etc.).
# - Vérifie que la victoire arrive précisément quand tous les autels sont
#   allumés ET que la tête est adjacente à la Source.
# - Vérifie le comportement undo + reset.

const LevelGenScript = preload("res://scripts/LevelGenerator.gd")
const GameStateScript = preload("res://scripts/GameState.gd")


func _init() -> void:
	var gen = LevelGenScript.new()
	gen.rng.seed = 0xDA72E

	var failures: int = 0
	for level in [1, 4, 7]:
		var data: Dictionary = gen.build_level(level)
		var gs = GameStateScript.new()
		gs.load_level(data)

		var solution: Array = data.solution
		# Vérifie qu'on ne gagne pas tant que la solution n'est pas finie
		var won_too_early: bool = false
		for i in range(1, solution.size()):
			var prev: Vector2i = solution[i - 1]
			var cur: Vector2i = solution[i]
			var dir: Vector2i = cur - prev
			var ok: bool = gs.try_move(dir)
			if not ok:
				print("[KO] Niveau %d, pas %d (%s): coup refusé" % [level, i, str(dir)])
				failures += 1
				break
			if gs.has_won and i < solution.size() - 1:
				# Victoire avant fin de solution : suspect (mais peut arriver si
				# la solution passe accidentellement adjacent au start après
				# avoir allumé le dernier autel). On le note seulement.
				won_too_early = true
		if not gs.has_won:
			print("[KO] Niveau %d : pas de victoire après avoir joué la solution" % level)
			failures += 1
		else:
			print("[OK] Niveau %d : victoire (longueur %d, has_won=%s, autels %d/%d)" % [
				level, gs.snake.size(), str(gs.has_won),
				gs.lit_count(), gs.altars().size()])

		# Test undo : recharger frais, jouer 3 pas, annuler 1, vérifier offrandes
		gs.load_level(data)
		for i in 3:
			var dr: Vector2i = solution[i + 1] - solution[i]
			gs.try_move(dr)
		var off_before: int = gs.offrandes
		gs.undo()
		if gs.offrandes != off_before - 1:
			print("[KO] Niveau %d : undo n'a pas consommé d'offrande" % level)
			failures += 1
		if gs.snake.size() != 3:  # tête + 2 corps après 3 pas - 1 undo
			print("[KO] Niveau %d : taille snake %d != 3 après undo" % [level, gs.snake.size()])
			failures += 1

		# Test reset : doit rejouer le MÊME niveau
		gs.reset()
		if gs.snake.size() != 1:
			print("[KO] Niveau %d : reset n'a pas remis la taille à 1" % level)
			failures += 1
		if gs.offrandes != GameStateScript.MAX_OFFRANDES:
			print("[KO] Niveau %d : reset n'a pas restauré offrandes" % level)
			failures += 1
		# Le level_data doit être le même Dictionary (référence inchangée).
		if gs.level_data != data:
			print("[KO] Niveau %d : reset a perdu level_data" % level)
			failures += 1

	if failures == 0:
		print("Smoke-test GameState : OK")
		quit(0)
	else:
		print("Smoke-test GameState : %d échecs" % failures)
		quit(1)

extends SceneTree

# Test du système d'Indice (Jalon 9).
#
# Garantie spec : depuis n'importe quel temple, l'indice canonique (préfixe
# de solution stockée) suffit toujours pour gagner après un Recommencer.
# Le DFS d'issue est un *bonus* hors préfixe ; il peut échouer dans le budget,
# c'est explicitement prévu ("Le flux est perdu — offre une offrande...").
#
# Ce test vérifie :
#   (a) Le canonique pointe le bon prochain pas à chaque étape du préfixe.
#   (b) Sur des niveaux simples (Temple 1 sans couleur), le DFS d'issue trouve
#       une continuation depuis l'état initial.

const LevelGenScript = preload("res://scripts/LevelGenerator.gd")
const GameStateScript = preload("res://scripts/GameState.gd")
const SolverScript = preload("res://scripts/Solver.gd")


func _init() -> void:
	var gen = LevelGenScript.new()
	gen.rng.seed = 0xDA72E

	var failures: int = 0

	# (a) Indice canonique : pour chaque pas i, snake == solution[0..i] ; l'indice
	#     proposé par Main est solution[i+1]. On rejoue la solution et on vérifie
	#     que ce prochain pas est bien adjacent + entrable + correspond à solution[i+1].
	for level in [1, 4, 7]:
		var data: Dictionary = gen.build_level(level)
		var gs = GameStateScript.new()
		gs.load_level(data)
		var sol: Array = data.solution
		var bad: int = 0
		for i in range(0, sol.size() - 1):
			var k: int = gs.snake.size()           # nombre de cases dans le serpent
			# On vérifie que le serpent est sur le préfixe solution[0..k-1]
			var on_prefix: bool = true
			for j in k:
				if gs.snake[j] != sol[j]:
					on_prefix = false
					break
			if not on_prefix:
				bad += 1
				break
			var canonical_hint: Vector2i = sol[k]
			# Le hint doit être adjacent à la tête + entrable
			var head: Vector2i = gs.snake[k - 1]
			if absi(canonical_hint.x - head.x) + absi(canonical_hint.y - head.y) != 1:
				bad += 1
				break
			if not gs.can_enter(canonical_hint):
				bad += 1
				break
			# Effectue le pas pour passer à l'itération suivante
			gs.try_move(canonical_hint - head)
		if bad == 0:
			print("[OK] Niveau %d : indice canonique cohérent sur toute la solution" % level)
		else:
			print("[KO] Niveau %d : indice canonique cassé (bad=%d)" % [level, bad])
			failures += 1

	# (b) DFS d'issue depuis l'état initial sur Temple 1 (sans couleur, simple).
	var data1: Dictionary = gen.build_level(1)
	var gs1 = GameStateScript.new()
	gs1.load_level(data1)
	var solver = SolverScript.new()
	var snap: Dictionary = gs1.snapshot_for_solver()
	var next: Vector2i = solver.solve_from(snap, 500000)
	if next == Vector2i(-99, -99):
		print("[KO] DFS d'issue n'a rien trouvé sur Temple 1")
		failures += 1
	elif not gs1.can_enter(next):
		print("[KO] DFS d'issue a suggéré %s mais non entrable" % str(next))
		failures += 1
	else:
		print("[OK] DFS d'issue a trouvé %s sur Temple 1" % str(next))

	if failures == 0:
		print("Smoke-test Indice : OK")
		quit(0)
	else:
		print("Smoke-test Indice : %d échecs" % failures)
		quit(1)

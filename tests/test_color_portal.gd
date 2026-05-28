extends SceneTree

# Vérifie qu'au Temple IV+ une porte de couleur bloque l'entrée si la couleur
# du pas ne correspond pas. Pour ça :
#   - Construit un niveau Temple 4
#   - Trouve un autel coloré
#   - Vérifie can_enter() retourne true uniquement quand snake.size() % 3
#     == couleur de l'autel

const LevelGenScript = preload("res://scripts/LevelGenerator.gd")
const GameStateScript = preload("res://scripts/GameState.gd")


func _init() -> void:
	var gen = LevelGenScript.new()
	gen.rng.seed = 0xDA72E
	var data: Dictionary = gen.build_level(4)
	if not bool(data.color_mode):
		print("[KO] Temple 4 devrait avoir color_mode=true")
		quit(1)
		return

	var altars: Array = data.altars
	var sample: Dictionary = altars[0]
	var altar_cell: Vector2i = sample.cell
	var altar_color: int = int(sample.color)

	# On simule un état où la tête est adjacente à l'autel mais snake.size() % 3
	# ne correspond pas. Comme la grille est complexe, on construit l'état à la main :
	# on rejoue la solution jusqu'à juste avant l'autel, puis on vérifie le filtrage.
	var sol: Array = data.solution
	var idx_altar: int = -1
	for i in sol.size():
		if sol[i] == altar_cell:
			idx_altar = i
			break
	if idx_altar < 1:
		print("[KO] autel introuvable dans la solution")
		quit(1)
		return

	var gs = GameStateScript.new()
	gs.load_level(data)
	# Joue jusqu'à idx_altar - 1 (la tête est juste avant l'autel)
	for i in range(1, idx_altar):
		var d: Vector2i = sol[i] - sol[i - 1]
		gs.try_move(d)

	# Le prochain pas serait sol[idx_altar] = autel coloré.
	# snake.size() % 3 doit valoir altar_color.
	var nc: int = int(gs.next_color_index())
	if nc != altar_color:
		print("[KO] divergence : next_color=%d altar_color=%d" % [nc, altar_color])
		quit(1)
		return
	if not gs.can_enter(altar_cell):
		print("[KO] can_enter false alors que les couleurs collent")
		quit(1)
		return

	# Maintenant simulons un état frais où on essaie d'entrer dans cet autel
	# avec la mauvaise couleur. On charge un état artificiel : snake.size() != idx_altar.
	# Plus simple : on regarde si pour un autel coloré, can_enter le rejette
	# quand snake.size() % 3 != altar_color. On force ça via la triche : on
	# modifie le snake interne (snake et visited sont publics dans GameState).
	gs.load_level(data)
	# Construit la séquence pour avoir snake.size() % 3 != altar_color tout en
	# étant adjacent à l'autel — un cas de test artificiel mais légitime.
	# Approche simple : on calcule un mauvais next_color attendu et on triche
	# en posant snake.size() à idx_altar + 1 ou +2 (modulo 3 différent).
	var bad_len: int = idx_altar + 1   # snake.size() % 3 != altar_color = idx_altar % 3
	while bad_len % 3 == altar_color:
		bad_len += 1
	# Construit visited factice contenant idx_altar voisins, pour que can_enter
	# voit la cellule comme libre. On simule juste la longueur.
	gs.snake = []
	gs.visited = {}
	for i in bad_len:
		gs.snake.append(Vector2i(-100 - i, -100))  # cases inexistantes, peu importe
		gs.visited[Vector2i(-100 - i, -100)] = true
	# La tête est en (-100-bad_len+1, -100) ; l'autel a sa propre case dans open_set.
	# can_enter doit refuser à cause de la porte de couleur (et NON pas pour
	# adjacency : can_enter ne vérifie pas l'adjacence !).
	if gs.can_enter(altar_cell):
		print("[KO] can_enter accepté alors que la couleur ne colle pas")
		quit(1)
		return

	print("[OK] Porte de couleur fonctionne : accepte quand couleurs collent, refuse sinon")
	print("Smoke-test Porte de couleur : OK")
	quit(0)

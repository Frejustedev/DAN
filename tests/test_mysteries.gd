extends SceneTree

# Smoke-test des mystères : déclencheurs, structure des temples cachés,
# cohérence du Codex.

const MysteriesScript = preload("res://scripts/Mysteries.gd")


func _init() -> void:
	var failures: int = 0

	# 1) Les 4 temples cachés sont bien définis
	var keys: Array = MysteriesScript.hidden_keys()
	if keys.size() != 4:
		print("[KO] nombre de temples cachés != 4 : %d" % keys.size())
		failures += 1
	for expected in [101, 102, 103, 104]:
		if not (expected in keys):
			print("[KO] temple caché %d manquant" % expected)
			failures += 1
	if failures == 0:
		print("[OK] 4 temples cachés présents : %s" % str(keys))

	# 2) Chaque temple caché a un nom, un prologue, un trophée, un trigger
	for lvl in keys:
		var info: Dictionary = MysteriesScript.hidden_data(lvl)
		for field in ["name", "prologue", "trophy", "trigger"]:
			if not (field in info) or str(info[field]) == "":
				print("[KO] temple %d : champ '%s' manquant ou vide" % [lvl, field])
				failures += 1

	# 3) is_hidden_level cohérent
	for lvl in [101, 102, 103, 104]:
		if not MysteriesScript.is_hidden_level(lvl):
			print("[KO] is_hidden_level(%d) = false" % lvl)
			failures += 1
	for lvl in [1, 50, 100, 200, 300]:
		if MysteriesScript.is_hidden_level(lvl):
			print("[KO] is_hidden_level(%d) = true (faux positif)" % lvl)
			failures += 1

	# 4) check_unlocks_after_victory : streak parfait déverrouille T101
	var ctx_streak: Dictionary = {"perfect_streak": 3, "timer_perfect_count": 0, "total_completed": 5}
	var unlocked: Array = MysteriesScript.check_unlocks_after_victory(5, ctx_streak)
	if not (101 in unlocked):
		print("[KO] perfect_streak=3 ne déclenche pas T101 : %s" % str(unlocked))
		failures += 1
	else:
		print("[OK] streak=3 → T101 déverrouillé")

	# 5) timer_perfect_count=20 déverrouille T103
	var ctx_timer: Dictionary = {"perfect_streak": 0, "timer_perfect_count": 20, "total_completed": 5}
	var unlocked2: Array = MysteriesScript.check_unlocks_after_victory(70, ctx_timer)
	if not (103 in unlocked2):
		print("[KO] timer_perfect=20 ne déclenche pas T103 : %s" % str(unlocked2))
		failures += 1
	else:
		print("[OK] timer_perfect=20 → T103 déverrouillé")

	# 6) total_completed=100 déverrouille T104
	var ctx_full: Dictionary = {"perfect_streak": 0, "timer_perfect_count": 0, "total_completed": 100}
	var unlocked3: Array = MysteriesScript.check_unlocks_after_victory(100, ctx_full)
	if not (104 in unlocked3):
		print("[KO] total_completed=100 ne déclenche pas T104 : %s" % str(unlocked3))
		failures += 1
	else:
		print("[OK] total=100 → T104 déverrouillé")

	# 7) Codex : 5 fragments avec unlock_level croissant
	var frags: Array = MysteriesScript.CODEX_FRAGMENTS
	if frags.size() != 5:
		print("[KO] nombre de fragments Codex != 5 : %d" % frags.size())
		failures += 1
	var last_lvl: int = 0
	for f in frags:
		var ul: int = int(f.unlock_level)
		if ul <= last_lvl:
			print("[KO] fragment %d a unlock_level non strictement croissant : %d <= %d" % [int(f.id), ul, last_lvl])
			failures += 1
		last_lvl = ul
		for field in ["id", "title", "text"]:
			if not (field in f) or str(f[field]) == "":
				print("[KO] fragment %d : champ '%s' manquant" % [int(f.id), field])
				failures += 1
	if failures == 0:
		var levels: Array = []
		for f in frags:
			levels.append(int(f.unlock_level))
		print("[OK] Codex : 5 fragments cohérents, déblocages au %s" % str(levels))

	# 8) unlocked_codex retourne tous les fragments ≤ max_temple
	var available: Array = MysteriesScript.unlocked_codex(50)
	# Au T50 : fragments avec unlock_level 5, 25, 45 sont accessibles → 3
	if available.size() != 3:
		print("[KO] unlocked_codex(50) attend 3, reçu %d" % available.size())
		failures += 1
	else:
		print("[OK] unlocked_codex(50) → 3 fragments")

	if failures == 0:
		print("Smoke-test Mysteries : OK")
		quit(0)
	else:
		print("Smoke-test Mysteries : %d échecs" % failures)
		quit(1)

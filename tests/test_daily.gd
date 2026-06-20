extends SceneTree

# Smoke-test du mode Daily : déterminisme du seed, validité du level,
# format de la chaîne de partage.

const DailyModeScript = preload("res://scripts/DailyMode.gd")
const LevelGenScript = preload("res://scripts/LevelGenerator.gd")


func _init() -> void:
	var failures: int = 0

	# 1) Le seed est stable dans la même exécution
	var s1: int = DailyModeScript.today_seed()
	var s2: int = DailyModeScript.today_seed()
	if s1 != s2:
		print("[KO] today_seed change entre 2 appels successifs (%d != %d)" % [s1, s2])
		failures += 1
	else:
		print("[OK] seed stable : %d" % s1)

	# 2) Le seed est dans la plage attendue (AAAAMMJJ)
	if s1 < 20240101 or s1 > 21000101:
		print("[KO] seed hors plage : %d" % s1)
		failures += 1

	# 3) Le level retourné est dans la liste autorisée
	var lvl: int = DailyModeScript.today_level()
	if not (lvl in [20, 40, 55, 70, 85, 95, 100]):
		print("[KO] today_level inattendu : %d" % lvl)
		failures += 1
	else:
		print("[OK] today_level : %d (%s)" % [lvl, DailyModeScript.today_weekday_name()])

	# 4) Le date_str est au format ISO
	var ds: String = DailyModeScript.today_str()
	if ds.length() != 10 or ds[4] != "-" or ds[7] != "-":
		print("[KO] today_str format invalide : %s" % ds)
		failures += 1
	else:
		print("[OK] today_str : %s" % ds)

	# 5) Le today_key est cohérent
	var k: String = DailyModeScript.today_key()
	if not k.begins_with("daily_"):
		print("[KO] today_key invalide : %s" % k)
		failures += 1

	# 6) build_share_string contient les éléments clés
	var share: String = DailyModeScript.build_share_string(42, 83000, 0, false, ["🎨", "📍"])
	for token in ["Dan Daily", ds, "42 pas", "Temple"]:
		if not (token in share):
			print("[KO] share string ne contient pas '%s'" % token)
			failures += 1
	if failures == 0:
		print("[OK] share string complète")

	# 7) Le générateur produit le même temple pour le même seed
	var g1 = LevelGenScript.new()
	g1.rng.seed = s1
	var d1: Dictionary = g1.build_level(lvl)
	var g2 = LevelGenScript.new()
	g2.rng.seed = s1
	var d2: Dictionary = g2.build_level(lvl)
	if d1.start != d2.start:
		print("[KO] générateur non déterministe : start diffère")
		failures += 1
	if d1.solution.size() != d2.solution.size():
		print("[KO] générateur non déterministe : solution diffère en taille")
		failures += 1
	else:
		print("[OK] générateur déterministe : solution %d cases" % d1.solution.size())

	if failures == 0:
		print("Smoke-test Daily : OK")
		quit(0)
	else:
		print("Smoke-test Daily : %d échecs" % failures)
		quit(1)

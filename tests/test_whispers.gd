extends SceneTree

# Smoke-test des chuchotements de Dangbé : 100 phrases présentes,
# chacune non vide, format raisonnable.

const TempleWhispersScript = preload("res://scripts/TempleWhispers.gd")


func _init() -> void:
	var failures: int = 0

	# 1) Niveau 0 et hors plage retournent vide
	if TempleWhispersScript.get_for(0) != "":
		print("[KO] whisper niveau 0 non vide")
		failures += 1
	if TempleWhispersScript.get_for(150) != "":
		print("[KO] whisper niveau 150 non vide (hors plage)")
		failures += 1

	# 2) Niveaux 1 à 100 retournent une phrase non vide
	var min_len: int = 9999
	var max_len: int = 0
	for level in range(1, 101):
		var w: String = TempleWhispersScript.get_for(level)
		if w.is_empty():
			print("[KO] whisper niveau %d vide" % level)
			failures += 1
			continue
		if w.length() < 15:
			print("[KO] whisper niveau %d trop court (%d caractères) : %s" % [level, w.length(), w])
			failures += 1
		if w.length() > 200:
			print("[KO] whisper niveau %d trop long (%d caractères)" % [level, w.length()])
			failures += 1
		min_len = min(min_len, w.length())
		max_len = max(max_len, w.length())

	if failures == 0:
		print("[OK] 100 chuchotements présents, longueur %d..%d" % [min_len, max_len])

	# 3) Murmurs aléatoires de Dangbé
	if TempleWhispersScript.DANGBE_MURMURS.is_empty():
		print("[KO] DANGBE_MURMURS vide")
		failures += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var m: String = TempleWhispersScript.random_murmur(rng)
	if m.is_empty():
		print("[KO] random_murmur retourne vide")
		failures += 1
	else:
		print("[OK] random_murmur exemple : « %s »" % m)

	if failures == 0:
		print("Smoke-test Whispers : OK")
		quit(0)
	else:
		print("Smoke-test Whispers : %d échecs" % failures)
		quit(1)

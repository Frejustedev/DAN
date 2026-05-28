class_name Palette
extends RefCounted

# Couleurs maîtresses du temple
const BG_TOP := Color("0a0613")
const BG_MID := Color("150a26")
const BG_BOT := Color("1d0f33")
const OR := Color("e9c46a")
const ENCRE := Color("cbb9e8")
const VIOLET := Color("9b6bff")

# Les 3 écailles sacrées de Dan, dans l'ordre du cycle
const PAL := [
	Color("ff6ea9"), # 0 — rose
	Color("f4c54f"), # 1 — or
	Color("46d8c0"), # 2 — turquoise
]

const PAL_NAMES := ["rose", "or", "turquoise"]

# Variations utilitaires (pas une mécanique, juste pour le rendu)
const HALO_VIOLET := Color(0.608, 0.42, 1.0, 0.35)
const WALL := Color(0.06, 0.04, 0.11, 1.0)
const FLOOR := Color(0.12, 0.07, 0.22, 1.0)
const FLOOR_GLOW := Color(0.18, 0.11, 0.32, 0.5)
const GRID := Color(0.45, 0.36, 0.6, 0.18)

static func altar_color(idx_color: int) -> Color:
	if idx_color < 0 or idx_color > 2:
		return OR
	return PAL[idx_color]

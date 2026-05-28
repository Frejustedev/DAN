class_name StoryArcs
extends RefCounted

# Données narratives : 5 actes, 100 temples nommés, prologues d'acte,
# voix de Dangbé (le serpent arc-en-ciel) qui ponctue le voyage.

# Indices : 0..99 → Temple I..C (un par temple). Les indices 100+ sont réservés
# aux temples mystères (voir Mysteries.gd).
const TEMPLE_NAMES := [
	# ----------- Acte I : Le Souffle de la Source (1-20) -----------
	"Le Premier Souffle",
	"L'Œil qui s'ouvre",
	"Le Sentier des Cendres",
	"La Goutte de Ciel",
	"La Spirale Naissante",
	"L'Aube des Cailloux",
	"Le Calice du Vent",
	"La Voix du Bois",
	"Le Pas du Pèlerin",
	"L'Anneau de Lune",
	"La Pierre qui Chante",
	"Le Souffle Refermé",
	"Le Cœur de Termitière",
	"Les Sept Pas",
	"L'Antichambre Dorée",
	"Le Sceau de Ouidah",
	"Le Cri du Tisserin",
	"La Fontaine Aveugle",
	"Le Vœu du Forgeron",
	"L'Antre du Prélude",

	# ----------- Acte II : L'Éveil des Écailles (21-40) -----------
	"La Mue Rose",
	"L'Or sur la Langue",
	"La Turquoise Profonde",
	"Les Trois Sœurs",
	"Le Rythme Caché",
	"La Danse de Mahi",
	"L'Œil de Dangbé",
	"Le Tisserand des Vagues",
	"La Couleur du Silence",
	"Le Compteur d'Écailles",
	"Les Trois Chemins",
	"La Cithare Ardente",
	"Le Souffle Bigarré",
	"L'Étoile de Lègba",
	"Le Tisserand Solaire",
	"Les Bouches de Ciel",
	"La Mémoire des Couleurs",
	"Le Tambour des Quatre Vents",
	"L'Aile du Caméléon",
	"Le Sanctuaire Iridescent",

	# ----------- Acte III : Les Vents Mouvants (41-60) -----------
	"La Source Voyageuse",
	"Le Souffle Errant",
	"Les Pas du Marabout",
	"La Boussole de Sable",
	"L'Œil qui se Déplace",
	"Le Sentier Inversé",
	"La Lune Itinérante",
	"Le Vent du Sud",
	"Les Quatre Cardinales",
	"Le Miroir Mobile",
	"Le Pèlerin Ailé",
	"L'Étoile sans Pôle",
	"Les Sentiers Tournants",
	"Le Vœu Vagabond",
	"La Pierre Voyageuse",
	"La Cour Mouvante",
	"L'Ancre Brisée",
	"Le Cycle Voyageur",
	"Les Routes du Sel",
	"Le Sanctuaire Errant",

	# ----------- Acte IV : Le Pacte du Temps (61-80) -----------
	"Le Sablier de Cendre",
	"Le Premier Pacte",
	"L'Autel Crépusculaire",
	"La Hâte du Forgeron",
	"Le Tambour Pressé",
	"Les Promesses de Sable",
	"Le Souffle Court",
	"Le Feu Vacillant",
	"L'Heure Brève",
	"La Flamme Murmurée",
	"Le Pas Compté",
	"La Course Sacrée",
	"L'Écho de l'Aurore",
	"Le Sablier Renversé",
	"La Garde Brûlante",
	"Les Étincelles Mourantes",
	"Le Pacte Foudroyant",
	"L'Aubépine du Temps",
	"La Marche Ardente",
	"Le Crépuscule des Autels",

	# ----------- Acte V : Le Cycle Total (81-100) -----------
	"Les Écailles du Sol",
	"L'Onde Tricolore",
	"Le Tissage Universel",
	"La Danse des Pierres",
	"Le Pavé d'Iris",
	"La Cadence du Temple",
	"Le Cycle Étoilé",
	"La Mosaïque Sacrée",
	"Le Souffle Polyphonique",
	"La Mémoire du Cycle",
	"L'Anneau d'Iris",
	"Le Pacte de Verre",
	"La Spirale Totale",
	"Le Tambour des Aurores",
	"La Quête du Caméléon",
	"L'Ultime Mue",
	"Le Pas du Dieu Endormi",
	"Le Cycle de l'Ombre",
	"La Chambre du Mystère",
	"L'Ouroboros Suprême",
]

const ACT_TITLES := [
	"",                                # 0 = aucun
	"Acte I — Le Souffle de la Source",
	"Acte II — L'Éveil des Écailles",
	"Acte III — Les Vents Mouvants",
	"Acte IV — Le Pacte du Temps",
	"Acte V — Le Cycle Total",
]

const ACT_PROLOGUES := [
	"",
	"Au commencement, Dan dort. Lové en boucle dans le temple de Ouidah, il "
		+ "attend qu'une main trace son premier souffle. Tu es cet éclat. "
		+ "Apprends-lui à parcourir le sol, à allumer les autels, à se mordre "
		+ "la queue. Le cycle naissant lui rendra la mémoire de Dangbé.",
	"Trois écailles sacrées battent au cœur du python : la rose comme "
		+ "l'aube, l'or comme le midi, la turquoise comme l'eau du puits. "
		+ "Désormais elles s'éveillent dans Dan. Les autels colorés "
		+ "n'accueillent que l'écaille du pas en cours. Suis le rythme.",
	"La Source quitte son seuil. Elle erre dans le temple, comme la "
		+ "rumeur des vents lègba. Dan doit apprendre à la sentir où qu'elle "
		+ "se cache, et à refermer le cycle dans des sanctuaires inconnus.",
	"Certaines flammes sont des promesses fragiles. Si Dan tarde, le feu "
		+ "s'éteint pour toujours et la chambre demeure obscure. Le serpent "
		+ "apprend la hâte. Le temps lui-même est devenu pacte.",
	"Maintenant le sol même porte les écailles. Chaque pas est une "
		+ "écaille, chaque case un battement. Dan a appris à danser sa "
		+ "couleur sur le temple entier. C'est l'épreuve du cycle total. "
		+ "Refermer l'Ouroboros, c'est devenir Dangbé.",
]

const ACT_EPILOGUE_HOOKS := [
	"",
	"Un autel ardent murmure : « Tu as appris le pas. Bientôt, tu apprendras la couleur. »",
	"Une voix tisse l'air : « Les écailles dansent. Pourras-tu suivre la Source quand elle voyagera ? »",
	"Le sable chante sous le serpent : « Tu sais te retrouver. Mais le temps, lui, peut s'enfuir. »",
	"Le tambour s'éteint, lent : « Hâte-toi vers le sol même qui s'éveille. La fin approche. »",
	"Un silence d'or descend. Dan se mord la queue, total. Le cycle est entier. "
		+ "Quelque part, un dernier temple s'ouvre dans le miroir…",
]


static func temple_name(level: int) -> String:
	if level <= 0 or level > TEMPLE_NAMES.size():
		return ""
	return TEMPLE_NAMES[level - 1]


static func act_title(act: int) -> String:
	if act <= 0 or act >= ACT_TITLES.size():
		return ""
	return ACT_TITLES[act]


static func act_prologue(act: int) -> String:
	if act <= 0 or act >= ACT_PROLOGUES.size():
		return ""
	return ACT_PROLOGUES[act]


static func act_epilogue_hook(act: int) -> String:
	if act <= 0 or act >= ACT_EPILOGUE_HOOKS.size():
		return ""
	return ACT_EPILOGUE_HOOKS[act]


static func is_act_starter(level: int) -> bool:
	# Vrai si ce niveau ouvre un nouvel acte (montre une narration).
	return level == 1 or level == 21 or level == 41 or level == 61 or level == 81


static func is_act_finale(level: int) -> bool:
	# Vrai si ce niveau termine un acte (montre une narration de fin d'acte).
	return level == 20 or level == 40 or level == 60 or level == 80 or level == 100

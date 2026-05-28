class_name TempleWhispers
extends RefCounted

# Cent chuchotements de Dangbé, un par temple.
# Affichés en italique discret au-dessus du plateau au démarrage du niveau,
# pour donner une couleur narrative à chaque temple sans interrompre le jeu.
#
# Chaque ligne est conçue comme une respiration courte : une à deux phrases,
# évocatrices, parfois cryptiques. Elles s'effacent en quelques secondes.

const WHISPERS := [
	"",   # index 0 inutilisé
	# ===== Acte I — Le Souffle de la Source (1-20) =====
	"À l'origine du serpent, il y a un seul souffle. Tu apprends à le tracer.",
	"Quelque chose, dans le mur, regarde Dan se réveiller.",
	"Mille serpents ont marché ici avant lui. Leurs traces fument encore.",
	"Une goutte de ciel est tombée dans le puits. Le serpent la cherche.",
	"Sa première spirale n'est qu'un demi-cercle. Elle suffit.",
	"Les pierres se rappellent leur nom à l'aube. Écoute-les.",
	"Le vent boit aux autels. Quand il a soif, il chante.",
	"Le bois murmure le nom de Dangbé. Pas encore le tien.",
	"Chaque pas est un pèlerinage vers lui-même.",
	"La lune dessine un anneau. Imite-la.",
	"Une pierre chante au milieu. Touche-la sans la briser.",
	"Refermer le souffle, c'est se mordre la queue pour la première fois.",
	"La termitière a un cœur. Il bat lentement.",
	"Sept pas suffisaient aux anciens. Compte les tiens.",
	"Avant la chambre sacrée, il y a l'antichambre. L'or y attend.",
	"Le sceau de Ouidah est un serpent. Le sceau est toi.",
	"Le tisserin crie le jour, tisse la nuit. Ici, c'est la nuit.",
	"La fontaine ne voit pas. Elle entend tes pas.",
	"Un forgeron a juré au fer de ne jamais briser un serpent.",
	"L'acte commence vraiment maintenant. Tu n'étais qu'au seuil.",
	# ===== Acte II — L'Éveil des Écailles (21-40) =====
	"La première écaille est rose comme l'aube. Elle bat.",
	"L'or sur la langue de Dan est un goût qui se mérite.",
	"Au fond du puits, la couleur turquoise patiente.",
	"Rose, or, turquoise : trois sœurs qui dansent ensemble.",
	"Il y a un rythme dans tes pas. Tu commences à le sentir.",
	"Mahi danse à l'envers. Imite-le si tu peux.",
	"L'œil de Dangbé voit ce qui n'est pas encore.",
	"Le tisserand des vagues coud le matin et la mer.",
	"Le silence a une couleur. Tu apprends laquelle.",
	"Chaque écaille compte une chose. Ne demande pas quoi.",
	"Trois chemins partent du centre. Aucun ne ment.",
	"Sept cordes brûlent doucement. Le serpent les accorde.",
	"Le souffle a plusieurs couleurs maintenant. Il sait.",
	"L'étoile de Lègba ouvre les portes. Frappe trois fois.",
	"Le soleil tisse aussi. Sa trame est plus longue.",
	"Quatre bouches s'ouvrent au ciel. Une seule parle vrai.",
	"Les couleurs se souviennent l'une de l'autre.",
	"Quatre vents, quatre peaux, un seul tambour.",
	"Le caméléon a des ailes. Il les cache.",
	"La couleur a atteint son apogée. Maintenant, elle voyagera.",
	# ===== Acte III — Les Vents Mouvants (41-60) =====
	"La Source quitte son seuil. Suis-la sans la suivre.",
	"Le souffle erre. C'est sa nature, maintenant.",
	"Le marabout marchait sans regarder ses pieds.",
	"Le sable indique le nord. Il faut savoir le lire.",
	"L'œil qui te regarde se déplace. Trouve-le.",
	"Va à reculons sans reculer.",
	"La lune ne reste jamais. Le serpent non plus.",
	"Le vent du sud porte une nouvelle. Elle est pour toi.",
	"Quatre directions, une seule vérité.",
	"Le miroir bouge avec celui qui s'y regarde.",
	"Le pèlerin pousse des ailes. Il ne s'envole pas.",
	"L'étoile n'a plus de pôle. Elle est libre.",
	"Les sentiers tournent autour de toi.",
	"Un vœu sans foyer. Il cherche encore.",
	"La pierre marche. Très lentement, mais elle marche.",
	"Le tribunal s'est levé. Il se déplace.",
	"L'ancre est brisée. Maintenant tu sais voyager.",
	"Le cycle a appris à se déplacer avec toi.",
	"Les routes du sel mènent toutes au cœur.",
	"Le sanctuaire t'attend où tu n'iras pas.",
	# ===== Acte IV — Le Pacte du Temps (61-80) =====
	"Le premier sablier tombe doucement. Le second pas.",
	"Le temps fait son premier pacte. Tu signes en marchant.",
	"L'autel est entre deux jours. Il faut vite y être.",
	"Le forgeron bat à la cadence du fer chaud.",
	"Le tambour s'est mis à courir. Suis-le.",
	"Sable + serment : courte mémoire, longue patience.",
	"Dan respire plus vite. Pas par peur.",
	"Le feu vacille avant de mourir. Soutiens-le.",
	"Une heure ne dure jamais une heure. Ici moins encore.",
	"La flamme murmure son nom. Si tu l'écoutes, elle vit.",
	"Chaque pas est compté maintenant. Il y a un compteur.",
	"La course n'est pas profane. C'est une prière rapide.",
	"L'aurore se répète encore. Cette fois-ci, plus vite.",
	"Le sablier s'est renversé. Le temps a doublé.",
	"La garde brûle. Reste devant.",
	"Les étincelles meurent en chantant.",
	"Le pacte est tonnerre. Il signe pour toi.",
	"L'aubépine ne pique que ceux qui tardent.",
	"La marche est ardente. Pas seulement chaude — ardente.",
	"Les autels se couchent. C'est la fin de l'acte.",
	# ===== Acte V — Le Cycle Total (81-100) =====
	"Maintenant le sol porte sa couleur. Chaque case respire.",
	"Une onde traverse le temple. Rose, or, turquoise.",
	"Tout est tissé maintenant. Toi compris.",
	"Les pierres dansent quand on les regarde sans les voir.",
	"Chaque pavé est une iris. Marche dans les yeux.",
	"Le temple a une cadence. Trouve-la dans tes pieds.",
	"Le cycle est constellé de petits cycles.",
	"La mosaïque te dessine. Tu la dessines.",
	"Le souffle a trois voix. Toutes chantent ensemble.",
	"Le cycle se souvient. De toi, et d'avant toi.",
	"L'anneau autour des autels est un œil. Il te connaît.",
	"Le verre est fragile. Le pacte est solide.",
	"Toute la spirale est là. Il ne te reste qu'à la marcher.",
	"Le tambour bat plusieurs aurores à la fois.",
	"Le caméléon t'attend. Il a changé de couleur sept fois.",
	"Dan mue une dernière fois. La peau ancienne s'envole.",
	"Tu marches dans la jambe d'un dieu qui rêve.",
	"Il y a un cycle dans le sien. Le sens contraire.",
	"La chambre est ouverte. Le mystère ne l'est pas.",
	"Tu es Dan. Tu es Dangbé. Marche le dernier cercle.",
]


static func get_for(level: int) -> String:
	if level <= 0 or level >= WHISPERS.size():
		return ""
	return WHISPERS[level]


# Chuchotements occasionnels de Dangbé (non liés à un temple précis)
# pour des moments rares pendant le jeu (1 chance sur ~50 mouvements).
const DANGBE_MURMURS := [
	"Tu hésites. C'est bien.",
	"Ce pas, je l'ai fait avant toi.",
	"L'autel attend ce qu'il doit attendre.",
	"Sens la spirale dans tes coudes.",
	"Le serpent ne se trompe pas. Il apprend.",
	"Une case oubliée n'est jamais perdue.",
	"L'or ne ment qu'aux pressés.",
	"Marche un peu plus lentement.",
	"La queue sait où va la tête.",
	"Le cycle te précède.",
]


static func random_murmur(rng: RandomNumberGenerator) -> String:
	if DANGBE_MURMURS.is_empty():
		return ""
	return DANGBE_MURMURS[rng.randi() % DANGBE_MURMURS.size()]

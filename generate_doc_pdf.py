# -*- coding: utf-8 -*-
"""
Génère Dan_documentation_complete.pdf : un PDF exhaustif de A à Z
décrivant le jeu Dan, le Serpent qui se Mord la Queue.

Esthétique : indigo profond + or, polices Cinzel (titres) et Cormorant Garamond (corps).
"""
import os
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import cm, mm
from reportlab.lib.colors import HexColor, Color
from reportlab.lib.enums import TA_CENTER, TA_LEFT, TA_JUSTIFY, TA_RIGHT
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, PageBreak, Table, TableStyle,
    KeepTogether, Image, HRFlowable, ListFlowable, ListItem,
)
from reportlab.lib import colors

ROOT = r"C:\Users\agbot\Desktop\JEU"
OUTPUT = os.path.join(ROOT, "Dan_documentation_complete.pdf")

# Couleurs du jeu
INDIGO_DEEP = HexColor("#0a0613")
INDIGO_MID = HexColor("#150a26")
INDIGO_LIGHT = HexColor("#1d0f33")
GOLD = HexColor("#e9c46a")
GOLD_BRIGHT = HexColor("#f4c54f")
INK = HexColor("#cbb9e8")
INK_FAINT = HexColor("#7a6e96")
VIOLET = HexColor("#9b6bff")
ROSE = HexColor("#ff6ea9")
TURQUOISE = HexColor("#46d8c0")
BG_PAGE = HexColor("#0e0719")
TABLE_HEADER_BG = HexColor("#1a0e2e")
TABLE_ROW_ALT = HexColor("#13091f")

# Polices
FONT_DIR = os.path.join(ROOT, "fonts")
pdfmetrics.registerFont(TTFont("Cinzel", os.path.join(FONT_DIR, "Cinzel.ttf")))
pdfmetrics.registerFont(TTFont("Cormorant", os.path.join(FONT_DIR, "CormorantGaramond.ttf")))
pdfmetrics.registerFont(TTFont("Cormorant-Italic", os.path.join(FONT_DIR, "CormorantGaramond-Italic.ttf")))

# Styles
def make_styles():
    base = getSampleStyleSheet()
    styles = {}
    styles["Title"] = ParagraphStyle(
        "TitleMystic", parent=base["Title"],
        fontName="Cinzel", fontSize=42, textColor=GOLD,
        alignment=TA_CENTER, spaceAfter=18, leading=50)
    styles["Subtitle"] = ParagraphStyle(
        "SubtitleMystic", parent=base["Normal"],
        fontName="Cormorant-Italic", fontSize=18, textColor=INK,
        alignment=TA_CENTER, spaceAfter=8, leading=22)
    styles["H1"] = ParagraphStyle(
        "H1Mystic", parent=base["Heading1"],
        fontName="Cinzel", fontSize=24, textColor=GOLD,
        spaceBefore=14, spaceAfter=10, leading=28)
    styles["H2"] = ParagraphStyle(
        "H2Mystic", parent=base["Heading2"],
        fontName="Cinzel", fontSize=17, textColor=GOLD_BRIGHT,
        spaceBefore=10, spaceAfter=6, leading=22)
    styles["H3"] = ParagraphStyle(
        "H3Mystic", parent=base["Heading3"],
        fontName="Cinzel", fontSize=13, textColor=INK,
        spaceBefore=6, spaceAfter=4, leading=18)
    styles["Body"] = ParagraphStyle(
        "BodyMystic", parent=base["Normal"],
        fontName="Cormorant", fontSize=11, textColor=INK,
        alignment=TA_JUSTIFY, leading=15, spaceAfter=6)
    styles["BodyCenter"] = ParagraphStyle(
        "BodyMysticCenter", parent=styles["Body"],
        alignment=TA_CENTER)
    styles["Italic"] = ParagraphStyle(
        "ItalicMystic", parent=base["Normal"],
        fontName="Cormorant-Italic", fontSize=11, textColor=INK,
        alignment=TA_JUSTIFY, leading=15, spaceAfter=6)
    styles["ItalicCenter"] = ParagraphStyle(
        "ItalicMysticCenter", parent=styles["Italic"],
        alignment=TA_CENTER)
    styles["Quote"] = ParagraphStyle(
        "QuoteMystic", parent=base["Normal"],
        fontName="Cormorant-Italic", fontSize=12, textColor=GOLD_BRIGHT,
        alignment=TA_CENTER, leading=18, leftIndent=20, rightIndent=20,
        spaceBefore=10, spaceAfter=10)
    styles["Mono"] = ParagraphStyle(
        "MonoMystic", parent=base["Code"],
        fontName="Courier", fontSize=9, textColor=INK,
        leading=12, leftIndent=10, rightIndent=10, spaceAfter=6,
        backColor=INDIGO_MID, borderPadding=4, borderColor=INDIGO_LIGHT, borderWidth=0.5)
    styles["Caption"] = ParagraphStyle(
        "CaptionMystic", parent=base["Normal"],
        fontName="Cormorant-Italic", fontSize=9, textColor=INK_FAINT,
        alignment=TA_CENTER, leading=12, spaceAfter=8)
    styles["Tagline"] = ParagraphStyle(
        "TaglineMystic", parent=base["Normal"],
        fontName="Cormorant-Italic", fontSize=14, textColor=GOLD,
        alignment=TA_CENTER, leading=20, spaceBefore=20, spaceAfter=20)
    return styles


S = make_styles()


def hr(thickness=0.8, color=GOLD):
    return HRFlowable(width="100%", thickness=thickness, color=color,
                      spaceBefore=6, spaceAfter=6)


def thin_hr():
    return HRFlowable(width="60%", thickness=0.4, color=INK_FAINT,
                      spaceBefore=4, spaceAfter=4, hAlign="CENTER")


def small_spacer(h=6):
    return Spacer(1, h)


def medium_spacer():
    return Spacer(1, 14)


def big_spacer():
    return Spacer(1, 26)


# ------------------- Content -------------------

TEMPLE_NAMES = [
    # Acte I (1-20)
    "Le Premier Souffle", "L'Œil qui s'ouvre", "Le Sentier des Cendres",
    "La Goutte de Ciel", "La Spirale Naissante", "L'Aube des Cailloux",
    "Le Calice du Vent", "La Voix du Bois", "Le Pas du Pèlerin",
    "L'Anneau de Lune", "La Pierre qui Chante", "Le Souffle Refermé",
    "Le Cœur de Termitière", "Les Sept Pas", "L'Antichambre Dorée",
    "Le Sceau de Ouidah", "Le Cri du Tisserin", "La Fontaine Aveugle",
    "Le Vœu du Forgeron", "L'Antre du Prélude",
    # Acte II (21-40)
    "La Mue Rose", "L'Or sur la Langue", "La Turquoise Profonde",
    "Les Trois Sœurs", "Le Rythme Caché", "La Danse de Mahi",
    "L'Œil de Dangbé", "Le Tisserand des Vagues", "La Couleur du Silence",
    "Le Compteur d'Écailles", "Les Trois Chemins", "La Cithare Ardente",
    "Le Souffle Bigarré", "L'Étoile de Lègba", "Le Tisserand Solaire",
    "Les Bouches de Ciel", "La Mémoire des Couleurs", "Le Tambour des Quatre Vents",
    "L'Aile du Caméléon", "Le Sanctuaire Iridescent",
    # Acte III (41-60)
    "La Source Voyageuse", "Le Souffle Errant", "Les Pas du Marabout",
    "La Boussole de Sable", "L'Œil qui se Déplace", "Le Sentier Inversé",
    "La Lune Itinérante", "Le Vent du Sud", "Les Quatre Cardinales",
    "Le Miroir Mobile", "Le Pèlerin Ailé", "L'Étoile sans Pôle",
    "Les Sentiers Tournants", "Le Vœu Vagabond", "La Pierre Voyageuse",
    "La Cour Mouvante", "L'Ancre Brisée", "Le Cycle Voyageur",
    "Les Routes du Sel", "Le Sanctuaire Errant",
    # Acte IV (61-80)
    "Le Sablier de Cendre", "Le Premier Pacte", "L'Autel Crépusculaire",
    "La Hâte du Forgeron", "Le Tambour Pressé", "Les Promesses de Sable",
    "Le Souffle Court", "Le Feu Vacillant", "L'Heure Brève",
    "La Flamme Murmurée", "Le Pas Compté", "La Course Sacrée",
    "L'Écho de l'Aurore", "Le Sablier Renversé", "La Garde Brûlante",
    "Les Étincelles Mourantes", "Le Pacte Foudroyant", "L'Aubépine du Temps",
    "La Marche Ardente", "Le Crépuscule des Autels",
    # Acte V (81-100)
    "Les Écailles du Sol", "L'Onde Tricolore", "Le Tissage Universel",
    "La Danse des Pierres", "Le Pavé d'Iris", "La Cadence du Temple",
    "Le Cycle Étoilé", "La Mosaïque Sacrée", "Le Souffle Polyphonique",
    "La Mémoire du Cycle", "L'Anneau d'Iris", "Le Pacte de Verre",
    "La Spirale Totale", "Le Tambour des Aurores", "La Quête du Caméléon",
    "L'Ultime Mue", "Le Pas du Dieu Endormi", "Le Cycle de l'Ombre",
    "La Chambre du Mystère", "L'Ouroboros Suprême",
]

def roman(n: int) -> str:
    vals = [(1000,'M'),(900,'CM'),(500,'D'),(400,'CD'),(100,'C'),(90,'XC'),
            (50,'L'),(40,'XL'),(10,'X'),(9,'IX'),(5,'V'),(4,'IV'),(1,'I')]
    out = ""
    for v, s in vals:
        while n >= v:
            out += s; n -= v
    return out


def compute_grid_size(level: int) -> int:
    s = min(5 + (level + 1) // 2, 9)
    if level >= 20:
        s = 9
    return s


def compute_coverage(level: int) -> float:
    return min(0.40 + (level - 1) * 0.018, 0.75)


def compute_altars(level: int) -> int:
    a = min(3 + level // 8, 8)
    if level >= 61:
        a = min(a + 1, 8)
    return a


def compute_spurs(level: int) -> int:
    if level >= 3:
        n = min(2 + (level - 3) // 3, 8)
    elif level == 2:
        n = 1
    else:
        n = 0
    if level >= 81:
        n += 2
    return n


def mecanisms(level: int) -> str:
    parts = []
    if level >= 4:
        parts.append("Écailles")
    if level >= 41:
        parts.append("Source mobile")
    if level >= 61:
        parts.append("Chrono autels")
    if level >= 81:
        parts.append("Sol écaillé")
    if not parts:
        return "—"
    return " · ".join(parts)


def timer_density(level: int) -> str:
    if level < 61:
        return "—"
    if level >= 81:
        return "100 %"
    pct = 30 + 50 * (level - 61) / (80 - 61)
    return f"{int(round(pct))} %"


def cell_color_density(level: int) -> str:
    if level < 81:
        return "—"
    if level == 100:
        return "100 %"
    pct = 25 + 75 * (level - 81) / (100 - 81)
    return f"{int(round(pct))} %"


# ============= Page decorator =============
def draw_page_decoration(canvas, doc):
    canvas.saveState()
    # Background gradient (faux gradient via rectangles)
    w, h = A4
    # Fond sombre
    canvas.setFillColor(BG_PAGE)
    canvas.rect(0, 0, w, h, fill=1, stroke=0)
    # Liseré or au pied de page
    canvas.setStrokeColor(GOLD)
    canvas.setLineWidth(0.6)
    canvas.line(2 * cm, 1.4 * cm, w - 2 * cm, 1.4 * cm)
    # Numéro de page et titre
    canvas.setFont("Cinzel", 8)
    canvas.setFillColor(GOLD)
    canvas.drawCentredString(w / 2, 0.8 * cm, f"— {doc.page} —")
    canvas.setFont("Cormorant-Italic", 8)
    canvas.setFillColor(INK_FAINT)
    canvas.drawString(2 * cm, 0.8 * cm, "Dan — Le Serpent qui se Mord la Queue")
    canvas.drawRightString(w - 2 * cm, 0.8 * cm, "Documentation complète")
    # En-tête
    canvas.setStrokeColor(INK_FAINT)
    canvas.setLineWidth(0.3)
    canvas.line(2 * cm, h - 1.4 * cm, w - 2 * cm, h - 1.4 * cm)
    canvas.restoreState()


def draw_cover(canvas, doc):
    canvas.saveState()
    w, h = A4
    canvas.setFillColor(BG_PAGE)
    canvas.rect(0, 0, w, h, fill=1, stroke=0)
    # Cercle ouroboros stylisé au centre
    cx, cy = w / 2, h / 2 + 4 * cm
    r = 4 * cm
    # Anneaux concentriques violets (halo)
    for i in range(6):
        canvas.setStrokeColor(Color(0.61, 0.42, 1, 0.08 * (1 - i / 6)))
        canvas.setLineWidth(8 - i)
        canvas.circle(cx, cy, r + i * 4, stroke=1, fill=0)
    # Anneau or principal
    canvas.setStrokeColor(GOLD)
    canvas.setLineWidth(5)
    canvas.circle(cx, cy, r, stroke=1, fill=0)
    # Tête (rond rose) qui touche le côté
    canvas.setFillColor(ROSE)
    canvas.circle(cx + r, cy, 0.45 * cm, fill=1, stroke=0)
    # Yeux
    canvas.setFillColor(colors.white)
    canvas.circle(cx + r + 0.1 * cm, cy + 0.13 * cm, 0.08 * cm, fill=1, stroke=0)
    canvas.circle(cx + r + 0.1 * cm, cy - 0.13 * cm, 0.08 * cm, fill=1, stroke=0)
    canvas.setFillColor(INDIGO_DEEP)
    canvas.circle(cx + r + 0.13 * cm, cy + 0.13 * cm, 0.03 * cm, fill=1, stroke=0)
    canvas.circle(cx + r + 0.13 * cm, cy - 0.13 * cm, 0.03 * cm, fill=1, stroke=0)
    # Spirale source (au centre du cercle)
    canvas.setStrokeColor(GOLD)
    canvas.setLineWidth(1.4)
    import math
    last = (cx, cy)
    for j in range(120):
        k = j / 120.0
        ang = k * 6.28 * 2
        rad = 0.12 + k * 0.6
        x = cx + math.cos(ang) * rad * cm
        y = cy + math.sin(ang) * rad * cm
        canvas.line(last[0], last[1], x, y)
        last = (x, y)
    # Pied
    canvas.setStrokeColor(GOLD)
    canvas.setLineWidth(0.5)
    canvas.line(3 * cm, 2 * cm, w - 3 * cm, 2 * cm)
    canvas.setFont("Cormorant-Italic", 10)
    canvas.setFillColor(INK_FAINT)
    canvas.drawCentredString(w / 2, 1.4 * cm, "Hommage au python sacré de Ouidah et à Dangbé, le serpent arc-en-ciel")
    canvas.restoreState()


# ============= Cover page =============
def build_cover(story):
    # Cover is drawn by canvas; just add spacers + title text
    story.append(Spacer(1, 4 * cm))
    story.append(Paragraph("DAN", S["Title"]))
    story.append(Paragraph("Le Serpent qui se Mord la Queue", S["Subtitle"]))
    story.append(Spacer(1, 13 * cm))
    story.append(Paragraph("Documentation complète du jeu", S["Tagline"]))
    story.append(Spacer(1, 6))
    story.append(Paragraph("Version V3 — Édition des 100 Temples", S["BodyCenter"]))
    story.append(PageBreak())


# ============= Table of contents =============
def build_toc(story):
    story.append(Paragraph("Table des matières", S["H1"]))
    story.append(hr())
    toc = [
        ("I.", "Le jeu en une phrase"),
        ("II.", "L'histoire racontée"),
        ("III.", "Les cinq actes"),
        ("IV.", "Règles du jeu"),
        ("V.", "Les six mécanismes de difficulté"),
        ("VI.", "Les 100 temples — table détaillée"),
        ("VII.", "Contrôles"),
        ("VIII.", "Interface utilisateur (HUD et overlays)"),
        ("IX.", "Les 15 trophées"),
        ("X.", "Les temples cachés (4 mystères)"),
        ("XI.", "Le Codex Dangbé"),
        ("XII.", "Système audio"),
        ("XIII.", "Sauvegarde et persistance"),
        ("XIV.", "Architecture technique"),
        ("XV.", "Tests et garanties"),
        ("XVI.", "Export et déploiement"),
        ("XVII.", "Crédits et licences"),
    ]
    data = [[Paragraph(f'<font color="#e9c46a">{n}</font>', S["Body"]),
             Paragraph(t, S["Body"])] for n, t in toc]
    t = Table(data, colWidths=[1.5 * cm, 14 * cm])
    t.setStyle(TableStyle([
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("LEFTPADDING", (0, 0), (-1, -1), 4),
        ("RIGHTPADDING", (0, 0), (-1, -1), 4),
        ("TOPPADDING", (0, 0), (-1, -1), 4),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
        ("LINEBELOW", (0, 0), (-1, -1), 0.2, INK_FAINT),
    ]))
    story.append(t)
    story.append(PageBreak())


# ============= I — Le jeu en une phrase =============
def build_section_1(story):
    story.append(Paragraph("I. Le jeu en une phrase", S["H1"]))
    story.append(hr())
    story.append(Paragraph(
        "Un serpent d'énergie parcourt un temple en s'allongeant, ne croise "
        "<i>jamais</i> son propre corps, doit <b>allumer tous les autels</b>, puis "
        "<b>refermer la boucle près de sa Source</b> — se mordre la queue — pour "
        "vaincre. Avec trois offrandes pour annuler, des écailles colorées dès "
        "le quatrième temple, une Source qui voyage, des autels qui s'éteignent "
        "avec le temps, et un sol qui finit par danser sa propre couleur.",
        S["Body"]))
    story.append(small_spacer())
    story.append(Paragraph(
        "Le but : devenir Dangbé.",
        S["Quote"]))
    story.append(PageBreak())


# ============= II — Histoire racontée =============
def build_section_2(story):
    story.append(Paragraph("II. L'histoire racontée", S["H1"]))
    story.append(hr())
    story.append(Paragraph(
        "Le jeu rend hommage au <b>python sacré de Ouidah</b> (Bénin) et à "
        "<b>Dan/Dangbé</b>, le serpent arc-en-ciel du Vodun qui, dans la "
        "mythologie ouest-africaine, relie le ciel et la terre par son mouvement "
        "perpétuel et finit toujours par se mordre la queue — l'Ouroboros.",
        S["Body"]))
    story.append(Paragraph("Le pitch narratif", S["H2"]))
    story.append(Paragraph(
        "Tu n'es pas Dan. Dan est le python sacré qui dort lové dans son temple. "
        "Tu es l'<b>éclat</b> qui le réveille — la conscience qui guide son corps "
        "à travers les sanctuaires pour qu'il retrouve la mémoire de son propre "
        "cycle. Le but n'est pas seulement de gagner : c'est de lui apprendre à "
        "<i>se mordre la queue</i>. À chaque temple il s'enroule un peu plus sur "
        "lui-même. Quand le centième temple se referme, Dan <b>devient</b> Dangbé.",
        S["Body"]))
    story.append(Paragraph("Le voyage", S["H2"]))
    story.append(Paragraph(
        "Le voyage se déroule en cinq actes, chacun introduisant un nouveau "
        "mécanisme qui transforme la nature même du puzzle. Chaque acte est "
        "annoncé par un prologue mystique où la voix de Dangbé ponctue le "
        "voyage.",
        S["Body"]))
    story.append(Paragraph("Les quêtes latentes", S["H2"]))
    story.append(Paragraph(
        "Au-delà des cent temples, <b>quatre temples cachés</b> attendent ceux "
        "qui sauront déclencher des conditions secrètes. Cinq <b>fragments du "
        "Codex Dangbé</b> dévoilent peu à peu la mythologie du serpent, débloqués "
        "aux moments-clés du voyage.",
        S["Body"]))
    story.append(PageBreak())


# ============= III — Les cinq actes =============
ACTS = [
    {
        "num": 1, "title": "Le Souffle de la Source", "range": "I → XX",
        "mecanic": "Base (avancer, ne pas se croiser, allumer, refermer) + écailles dès le Temple IV",
        "prologue": (
            "Au commencement, Dan dort. Lové en boucle dans le temple de Ouidah, "
            "il attend qu'une main trace son premier souffle. Tu es cet éclat. "
            "Apprends-lui à parcourir le sol, à allumer les autels, à se mordre "
            "la queue. Le cycle naissant lui rendra la mémoire de Dangbé."
        ),
        "lesson": "Avancer, ne pas se croiser, allumer les autels, refermer l'Ouroboros. Dès le 4ᵉ temple, les trois écailles apparaissent.",
    },
    {
        "num": 2, "title": "L'Éveil des Écailles", "range": "XXI → XL",
        "mecanic": "Couverture renforcée (75 % du plateau) + plus d'autels",
        "prologue": (
            "Trois écailles sacrées battent au cœur du python : la rose comme "
            "l'aube, l'or comme le midi, la turquoise comme l'eau du puits. "
            "Désormais elles s'éveillent dans Dan. Les autels colorés "
            "n'accueillent que l'écaille du pas en cours. Suis le rythme."
        ),
        "lesson": "Le rythme des couleurs devient mécanique : un autel rose n'accepte que le 1ᵉʳ, 4ᵉ, 7ᵉ pas (modulo 3).",
    },
    {
        "num": 3, "title": "Les Vents Mouvants", "range": "XLI → LX",
        "mecanic": "Source mobile (point de départ aléatoire dans la grille)",
        "prologue": (
            "La Source quitte son seuil. Elle erre dans le temple, comme la "
            "rumeur des vents lègba. Dan doit apprendre à la sentir où qu'elle "
            "se cache, et à refermer le cycle dans des sanctuaires inconnus."
        ),
        "lesson": "La Source n'est plus toujours en (0,0) : ton orientation mentale du plateau doit s'adapter.",
    },
    {
        "num": 4, "title": "Le Pacte du Temps", "range": "LXI → LXXX",
        "mecanic": "Autels chronomètres (s'éteignent si on tarde)",
        "prologue": (
            "Certaines flammes sont des promesses fragiles. Si Dan tarde, le "
            "feu s'éteint pour toujours et la chambre demeure obscure. Le "
            "serpent apprend la hâte. Le temps lui-même est devenu pacte."
        ),
        "lesson": "Densité d'autels chrono : 30 % au T61, 100 % au T80. Slack : ~16 → 12 pas.",
    },
    {
        "num": 5, "title": "Le Cycle Total", "range": "LXXXI → C",
        "mecanic": "Sol écaillé (cases neutres exigent leur couleur)",
        "prologue": (
            "Maintenant le sol même porte les écailles. Chaque pas est une "
            "écaille, chaque case un battement. Dan a appris à danser sa "
            "couleur sur le temple entier. C'est l'épreuve du cycle total. "
            "Refermer l'Ouroboros, c'est devenir Dangbé."
        ),
        "lesson": "Densité de sol écaillé : 25 % au T81, 100 % au T100. Tous les autels chrono.",
    },
]


def build_section_3(story):
    story.append(Paragraph("III. Les cinq actes", S["H1"]))
    story.append(hr())
    for a in ACTS:
        story.append(Paragraph(
            f"Acte {roman(a['num'])} — {a['title']}", S["H2"]))
        story.append(Paragraph(f"Temples {a['range']}", S["Caption"]))
        story.append(Paragraph(a["prologue"], S["Quote"]))
        story.append(Paragraph(f"<b>Mécanisme phare</b> : {a['mecanic']}", S["Body"]))
        story.append(Paragraph(f"<b>Ce qu'on apprend</b> : {a['lesson']}", S["Body"]))
        story.append(small_spacer(10))
        story.append(thin_hr())
    story.append(PageBreak())


# ============= IV — Règles =============
def build_section_4(story):
    story.append(Paragraph("IV. Règles du jeu", S["H1"]))
    story.append(hr())
    rules = [
        ("Avancer", "À chaque pas, la tête de Dan avance d'une case orthogonale (haut, bas, gauche, droite). La case devient son corps : le serpent s'<b>allonge</b> à chaque pas. Il ne <i>se déplace</i> pas comme un Snake classique."),
        ("Ne pas se croiser", "Interdit d'entrer dans une case déjà occupée par le corps, dans un mur, ou hors de la grille."),
        ("Allumer", "Il faut allumer <b>tous les autels</b> du temple. Un autel s'allume quand la tête entre sur sa case (sous réserve de la couleur, voir Mécanismes)."),
        ("Ouroboros", "La victoire = <b>tous les autels allumés</b> ET <b>la tête est orthogonalement adjacente à la Source</b> ET <b>la longueur du serpent ≥ 4</b>. Allumer tous les autels ne suffit pas : il faut revenir refermer le cycle."),
        ("Offrandes", "<b>3 offrandes</b> par temple. Chaque « Annuler » retire la dernière case et consomme une offrande. À 0, le bouton est désactivé."),
        ("Recommencer", "Illimité, et <b>rejoue le même temple</b> (même disposition exacte — pas de regénération)."),
        ("Abandonner", "Retour à l'écran d'intro, sans enregistrer le score."),
        ("Piégé", "Si Dan n'a aucun coup légal et n'a pas gagné, ou si un autel chronomètre est mort sans pouvoir être ranimé, le panneau « Dan est piégé » apparaît. Offrir, recommencer ou abandonner."),
    ]
    for name, txt in rules:
        story.append(Paragraph(f"<b>{name}.</b> {txt}", S["Body"]))
        story.append(small_spacer(4))
    story.append(PageBreak())


# ============= V — Les six mécanismes =============
MECANISMES = [
    {
        "name": "1. Non-croisement et Ouroboros",
        "since": "Temple I",
        "desc": "La règle fondamentale. Le serpent s'allonge et ne peut pas marcher sur lui-même. Il doit allumer tous les autels et terminer son trajet adjacent à la Source — la longueur minimale est de 4 cases."
    },
    {
        "name": "2. Les écailles (mode couleur)",
        "since": "Temple IV",
        "desc": "Le corps de Dan défile en trois écailles dans l'ordre : <font color='#ff6ea9'>rose</font> · <font color='#f4c54f'>or</font> · <font color='#46d8c0'>turquoise</font>. La couleur du prochain pas est PAL[snake.size() % 3]. Un autel coloré n'accepte l'entrée que si la couleur du pas correspond à la sienne. Sinon, le pas est <i>bloqué</i> (jamais perdu — c'est du routage)."
    },
    {
        "name": "3. Les épines / jonctions",
        "since": "Temple II (et croissant)",
        "desc": "Cellules supplémentaires hors de la boucle-solution canonique, qui créent des bifurcations et impasses. Sans elles, le plateau serait un couloir trivial. Le nombre croît du Temple III (2 épines) au Temple XX (8 épines), puis +2 pour les Actes V."
    },
    {
        "name": "4. La Source mobile",
        "since": "Temple XLI",
        "desc": "Dès l'Acte III, la Source ne se trouve plus systématiquement en (0,0). Elle peut être n'importe où dans la grille. Tu dois orienter ton plan mental et déterminer comment refermer la boucle vers ce point variable."
    },
    {
        "name": "5. Les autels chronomètres",
        "since": "Temple LXI",
        "desc": "Dès l'Acte IV, certains autels s'éteignent si on tarde. Chaque autel chrono a un max_step : si snake.size() dépasse ce seuil avant que l'autel soit allumé, il <b>meurt définitivement</b> — la victoire devient impossible, tu dois reset ou offrir. Densité : 30 % (T61) → 100 % (T80). Le slack (marge de pas) décroît de ~16 à ~12 au fil de l'acte."
    },
    {
        "name": "6. Le sol écaillé",
        "since": "Temple LXXXI",
        "desc": "Dès l'Acte V, les cases neutres de la solution canonique se mettent elles aussi à exiger leur écaille. Densité : 25 % (T81) → 100 % (T100). À ce stade, chaque case est un battement de couleur, et Dan doit danser sa propre cadence sur tout le temple, en respectant simultanément les portes d'autels, les chronos et les chemins libres."
    },
]


def build_section_5(story):
    story.append(Paragraph("V. Les six mécanismes de difficulté", S["H1"]))
    story.append(hr())
    for m in MECANISMES:
        story.append(Paragraph(m["name"], S["H2"]))
        story.append(Paragraph(f"<i>Apparaît dès</i> : <b>{m['since']}</b>", S["Caption"]))
        story.append(Paragraph(m["desc"], S["Body"]))
        story.append(small_spacer(8))
        story.append(thin_hr())
    story.append(PageBreak())


# ============= VI — Les 100 temples =============
def build_section_6(story):
    story.append(Paragraph("VI. Les 100 temples — table détaillée", S["H1"]))
    story.append(hr())
    story.append(Paragraph(
        "Pour chaque temple : nom, taille de grille, couverture (%) — densité "
        "de la solution canonique sur le plateau, nombre d'autels, nombre "
        "d'épines (cellules hors solution), densité d'autels chrono, densité "
        "de sol écaillé, et mécanismes actifs.",
        S["Italic"]))
    story.append(small_spacer())

    headers = ["#", "Nom du Temple", "Grille", "Couv.", "Aut.", "Ép.", "Chrono", "Sol", "Mécanismes"]
    rows = [[Paragraph(h, ParagraphStyle("H", parent=S["Body"],
            textColor=GOLD, fontName="Cinzel", fontSize=8, alignment=TA_CENTER)) for h in headers]]
    for i, name in enumerate(TEMPLE_NAMES, start=1):
        r = compute_grid_size(i)
        cov = f"{int(round(compute_coverage(i) * 100))} %"
        alt = str(compute_altars(i))
        sp = str(compute_spurs(i))
        tdens = timer_density(i)
        ccdens = cell_color_density(i)
        meca = mecanisms(i)
        # Couleur de la ligne selon l'acte
        rows.append([
            Paragraph(f"<b>{roman(i)}</b>", ParagraphStyle("R", parent=S["Body"], fontSize=8, alignment=TA_CENTER, textColor=GOLD_BRIGHT)),
            Paragraph(name, ParagraphStyle("N", parent=S["Body"], fontSize=8, alignment=TA_LEFT)),
            Paragraph(f"{r}×{r}", ParagraphStyle("G", parent=S["Body"], fontSize=8, alignment=TA_CENTER)),
            Paragraph(cov, ParagraphStyle("C", parent=S["Body"], fontSize=8, alignment=TA_CENTER)),
            Paragraph(alt, ParagraphStyle("A", parent=S["Body"], fontSize=8, alignment=TA_CENTER)),
            Paragraph(sp, ParagraphStyle("S", parent=S["Body"], fontSize=8, alignment=TA_CENTER)),
            Paragraph(tdens, ParagraphStyle("T", parent=S["Body"], fontSize=8, alignment=TA_CENTER)),
            Paragraph(ccdens, ParagraphStyle("CC", parent=S["Body"], fontSize=8, alignment=TA_CENTER)),
            Paragraph(meca, ParagraphStyle("M", parent=S["Body"], fontSize=7, alignment=TA_LEFT)),
        ])
    t = Table(rows, colWidths=[1.0 * cm, 5.6 * cm, 1.3 * cm, 1.2 * cm, 0.9 * cm, 0.9 * cm, 1.4 * cm, 1.2 * cm, 3.4 * cm], repeatRows=1)
    style = TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), TABLE_HEADER_BG),
        ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
        ("LEFTPADDING", (0, 0), (-1, -1), 2),
        ("RIGHTPADDING", (0, 0), (-1, -1), 2),
        ("TOPPADDING", (0, 0), (-1, -1), 2),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 2),
        ("LINEBELOW", (0, 0), (-1, -1), 0.2, INK_FAINT),
        ("LINEABOVE", (0, 0), (-1, 0), 0.6, GOLD),
        ("LINEBELOW", (0, 0), (-1, 0), 0.6, GOLD),
    ])
    # Lignes alternées (par acte)
    for i in range(1, 101):
        if (i - 1) % 2 == 1:
            style.add("BACKGROUND", (0, i), (-1, i), TABLE_ROW_ALT)
        # Marqueur de début d'acte
        if i in (1, 21, 41, 61, 81):
            style.add("LINEABOVE", (0, i), (-1, i), 0.8, GOLD)
    t.setStyle(style)
    story.append(t)
    story.append(PageBreak())


# ============= VII — Contrôles =============
def build_section_7(story):
    story.append(Paragraph("VII. Contrôles", S["H1"]))
    story.append(hr())
    story.append(Paragraph("Clavier (bureau)", S["H2"]))
    table = [
        ["Action", "Touches"],
        ["Avancer haut", "Z / W / ↑"],
        ["Avancer bas", "S / ↓"],
        ["Avancer gauche", "Q / A / ←"],
        ["Avancer droite", "D / →"],
        ["Offrir (annuler)", "Ctrl + Z"],
        ["Recommencer", "R"],
        ["Indice", "H"],
    ]
    t = Table(table, colWidths=[6 * cm, 8 * cm], repeatRows=1)
    t.setStyle(table_style())
    story.append(t)
    story.append(medium_spacer())
    story.append(Paragraph("Souris (bureau)", S["H2"]))
    story.append(Paragraph(
        "<b>Tap</b> (court clic gauche) sur une case : déduit la direction "
        "depuis la tête courante. <b>Glissement</b> (drag) : émet un pas dans "
        "le sens du mouvement (seuil 14 px).",
        S["Body"]))
    story.append(medium_spacer())
    story.append(Paragraph("Tactile (mobile)", S["H2"]))
    story.append(Paragraph(
        "Mêmes interactions que la souris : tap depuis la tête, glissement, "
        "ou utilisation du <b>pavé directionnel</b> tactile à l'écran (4 "
        "boutons fléchés ▲▼◀▶).",
        S["Body"]))
    story.append(medium_spacer())
    story.append(Paragraph("Boutons d'écran", S["H2"]))
    story.append(Paragraph(
        "Trois boutons toujours accessibles dans le HUD bas : <b>Offrir</b> "
        "(annuler le dernier pas), <b>Recommencer</b> (rejouer le temple), "
        "<b>Abandonner</b> (retour à l'intro). Le bouton <b>𓂀 Indice</b> en "
        "haut à droite révèle le prochain pas correct (toujours juste).",
        S["Body"]))
    story.append(medium_spacer())
    story.append(Paragraph("Code secret", S["H2"]))
    story.append(Paragraph(
        "Sur l'écran d'intro, tape <b>↑ ↑ ↓ ↓ ← → ← →</b> pour débloquer un "
        "temple caché. Le code peut être entré au clavier seulement.",
        S["Body"]))
    story.append(PageBreak())


def table_style():
    return TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), TABLE_HEADER_BG),
        ("TEXTCOLOR", (0, 0), (-1, 0), GOLD),
        ("FONTNAME", (0, 0), (-1, 0), "Cinzel"),
        ("FONTSIZE", (0, 0), (-1, 0), 10),
        ("FONTNAME", (0, 1), (-1, -1), "Cormorant"),
        ("FONTSIZE", (0, 1), (-1, -1), 10),
        ("TEXTCOLOR", (0, 1), (-1, -1), INK),
        ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
        ("LEFTPADDING", (0, 0), (-1, -1), 6),
        ("RIGHTPADDING", (0, 0), (-1, -1), 6),
        ("TOPPADDING", (0, 0), (-1, -1), 5),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 5),
        ("LINEBELOW", (0, 0), (-1, -1), 0.2, INK_FAINT),
        ("LINEABOVE", (0, 0), (-1, 0), 0.5, GOLD),
        ("LINEBELOW", (0, 0), (-1, 0), 0.5, GOLD),
    ])


# ============= VIII — UI / HUD =============
def build_section_8(story):
    story.append(Paragraph("VIII. Interface utilisateur (HUD et overlays)", S["H1"]))
    story.append(hr())
    story.append(Paragraph("HUD permanent", S["H2"]))
    story.append(Paragraph(
        "Le HUD reste affiché pendant tout le jeu, sauf pendant les overlays "
        "à plein écran. Il contient :",
        S["Body"]))
    hud_lines = [
        ("En haut à gauche", "Nom du temple courant en chiffres romains, dans la police Cinzel."),
        ("En haut au centre", "Compteur d'autels « Autels  X / Y »."),
        ("En haut à droite — perles", "Trois perles ● dorées (offrandes disponibles) ou ○ pâles (consommées)."),
        ("En haut à droite — bouton", "Bouton <b>𓂀 Indice</b> qui révèle le prochain pas."),
        ("Pastille « Écaille »", "Visible seulement en mode couleur. Pastille colorée + nom (rose / or / turquoise) indiquant la couleur du prochain pas."),
        ("En bas au centre", "Pavé directionnel tactile à 4 boutons ▲▼◀▶."),
        ("En bas au pied", "Boutons <b>Offrir</b>, <b>Recommencer</b>, <b>Abandonner</b>, et un label de message éphémère pour les notifications."),
    ]
    for k, v in hud_lines:
        story.append(Paragraph(f"<b>{k}.</b> {v}", S["Body"]))
        story.append(small_spacer(2))
    story.append(medium_spacer())
    story.append(Paragraph("Overlays plein écran", S["H2"]))
    overlays = [
        ("Intro", "Écran d'accueil. Affiche le titre <i>Dan</i>, le sous-titre, les 5 règles, et propose : Recommencer au Temple I, Reprendre — Temple N (si progression), Tutoriel, et quatre boutons secondaires (Scores · Trophées · Codex · Paramètres)."),
        ("Story (prologue d'acte)", "Apparaît à l'ouverture de chaque acte (T1, T21, T41, T61, T81). Affiche le titre de l'acte en grande Cinzel, le prologue narratif de Dangbé, le nom du temple sur le point d'être joué, et un bouton « Entrer dans l'acte ». La musique d'ambiance baisse, le morceau prologue.mp3 monte."),
        ("Tutoriel", "Bulle d'aide pas-à-pas au bas de l'écran sur un Temple 0 scripté (grille 4×4 avec un autel). Cinq étapes contextuelles guidées par les signaux du jeu (avancer, allumer, refermer). Bouton « Passer » en haut à droite."),
        ("Loading", "« Le temple se forme… » avec une spirale dorée animée tournante. Apparaît pendant la génération du niveau (sur Thread)."),
        ("Win", "Apparaît à la victoire. Affiche le badge <b>ᛜ OUROBOROS ᛜ</b>, le titre « Ouroboros refermé », les stats (pas, temps, offrandes utilisées, cycles d'écailles), les badges spéciaux (Sans offrande / Sans indice), et le <b>podium</b> du temple (top 5 trié par pas puis temps). Joue victory.mp3."),
        ("Trap", "« Dan est piégé ». Trois boutons : Offrir, Recommencer, Abandonner. Joue trapped.mp3."),
        ("Scores", "Onglets par temple débloqué. Pour chacun, table du top 5 (rang, pas, temps, offrandes, indice oui/non, date)."),
        ("Trophées", "Liste des 15 trophées avec leur description. ✓ doré pour débloqués, · gris pour verrouillés."),
        ("Codex", "Liste des 5 fragments du Codex Dangbé. Texte révélé si débloqué, ou message « Verrouillé — débloqué au Temple N » sinon."),
        ("Paramètres", "Trois toggles (Effets sonores, Musique d'ambiance, Accessibilité par symboles) et un bouton « Effacer toute la sauvegarde » (double-clic pour confirmer)."),
        ("Toast", "Bandeau central éphémère pour les annonces : « 🏆 Trophée débloqué », « ✶ Temple caché révélé », « ✶ Nouveau fragment du Codex »."),
    ]
    for k, v in overlays:
        story.append(Paragraph(f"<b>{k}.</b> {v}", S["Body"]))
        story.append(small_spacer(3))
    story.append(PageBreak())


# ============= IX — Trophées =============
TROPHIES = [
    ("Premier Ouroboros", "Refermer un cycle pour la première fois.", "Standard"),
    ("Discipline du serpent", "Gagner un temple sans annuler (0 offrande).", "Standard"),
    ("Œil clair", "Gagner un temple sans utiliser l'Indice.", "Standard"),
    ("Rapide comme Dan", "Gagner en moins de pas que la solution canonique + 2.", "Standard"),
    ("Le passage du seuil", "Atteindre le Temple X.", "Palier"),
    ("L'Éveil des Écailles", "Achever l'Acte I (Temple XX).", "Palier"),
    ("Les Vents Mouvants", "Achever l'Acte II (Temple XL).", "Palier"),
    ("Le Pacte du Temps", "Achever l'Acte III (Temple LX).", "Palier"),
    ("Le Cycle Total", "Achever l'Acte IV (Temple LXXX).", "Palier"),
    ("Maître de Dangbé", "Vaincre les 100 Temples.", "Palier"),
    ("Le Reflet sur l'Eau", "Découvrir le temple caché du Miroir (T101).", "Mystère"),
    ("Le Chant du Tisserand", "Découvrir le temple caché du Tisserand (T102).", "Mystère"),
    ("L'Anneau Ardent", "Découvrir le temple caché de l'Anneau Brûlé (T103).", "Mystère"),
    ("L'Ombre derrière la Spirale", "Découvrir le temple caché de l'Ombre (T104).", "Mystère"),
    ("Le Codex Complet", "Réunir les cinq fragments du Codex Dangbé.", "Codex"),
]

def build_section_9(story):
    story.append(Paragraph("IX. Les 15 trophées", S["H1"]))
    story.append(hr())
    story.append(Paragraph(
        "Les trophées sont enregistrés à vie dans <i>user://dan_save.cfg</i>. "
        "Une fois débloqués, ils restent acquis. Quatre catégories :",
        S["Body"]))
    story.append(small_spacer())
    headers = ["#", "Nom", "Condition", "Catégorie"]
    rows = [[Paragraph(h, ParagraphStyle("H", parent=S["Body"],
            textColor=GOLD, fontName="Cinzel", fontSize=10, alignment=TA_CENTER)) for h in headers]]
    for i, (name, cond, cat) in enumerate(TROPHIES, start=1):
        rows.append([
            Paragraph(f"<b>{i}</b>", ParagraphStyle("N", parent=S["Body"], alignment=TA_CENTER, textColor=GOLD_BRIGHT)),
            Paragraph(name, ParagraphStyle("Nm", parent=S["Body"])),
            Paragraph(cond, ParagraphStyle("C", parent=S["Body"], fontSize=10)),
            Paragraph(cat, ParagraphStyle("Cat", parent=S["Body"], alignment=TA_CENTER, fontSize=9, textColor=INK_FAINT)),
        ])
    t = Table(rows, colWidths=[1 * cm, 5 * cm, 8 * cm, 2.5 * cm], repeatRows=1)
    t.setStyle(table_style())
    story.append(t)
    story.append(PageBreak())


# ============= X — Temples cachés =============
HIDDEN = [
    {
        "id": 101,
        "name": "Le Serpent dans le Miroir",
        "trigger": "Gagner 3 temples d'affilée <b>sans offrande</b> et <b>sans indice</b>.",
        "prologue": "Un reflet doré flotte sur l'eau du puits. Pour un instant, ce n'est plus toi qui tiens Dan : c'est Dan qui te tient."
    },
    {
        "id": 102,
        "name": "Le Tisserand d'Avant",
        "trigger": "Tape la séquence <b>↑ ↑ ↓ ↓ ← → ← →</b> sur l'écran d'intro (le code Konami du serpent).",
        "prologue": "Dans la nuit des palais d'Abomey, un tisserand chante le serpent avant qu'il ne soit né. Tu marches dans sa berceuse."
    },
    {
        "id": 103,
        "name": "L'Anneau Brûlé",
        "trigger": "Allumer <b>20 autels chronomètres</b> consécutifs sans qu'aucun ne meure.",
        "prologue": "Les autels de cendre se souviennent. Ils murmurent : « Tu n'as laissé mourir aucune flamme. Voici la nôtre, ardente. »"
    },
    {
        "id": 104,
        "name": "Le Cycle de l'Ombre",
        "trigger": "Terminer les <b>100 Temples</b>.",
        "prologue": "Quand Dangbé s'endort, sa silhouette dessine une seconde spirale, à l'envers, dans le noir. Marche-la — sans la voir."
    },
]


def build_section_10(story):
    story.append(Paragraph("X. Les temples cachés (4 mystères)", S["H1"]))
    story.append(hr())
    story.append(Paragraph(
        "Quatre temples additionnels au-delà des 100 du voyage principal, "
        "débloqués par des conditions cachées. Aucune indication n'est donnée "
        "au joueur — c'est en jouant qu'on les découvre.",
        S["Italic"]))
    story.append(medium_spacer())
    for h in HIDDEN:
        story.append(Paragraph(f"Temple {h['id']} — {h['name']}", S["H2"]))
        story.append(Paragraph(h["prologue"], S["Quote"]))
        story.append(Paragraph(f"<b>Déclencheur</b> : {h['trigger']}", S["Body"]))
        story.append(small_spacer(8))
        story.append(thin_hr())
    story.append(PageBreak())


# ============= XI — Codex Dangbé =============
CODEX = [
    (1, 5, "Du Sentier des Cendres",
     "Dan dort. Pour le réveiller, marche le cycle. Tout temple qui ne se ferme pas est un mensonge."),
    (2, 25, "Du Tisserin",
     "Trois écailles tissent le serpent : rose, or, turquoise. L'aube, le midi, le puits. Suis le rythme — c'est la première loi."),
    (3, 45, "De la Boussole",
     "La Source ne reste pas où on l'attend. Sens-la dans le silence du temple ; elle est toujours quelque part au seuil."),
    (4, 65, "Du Sablier",
     "Le temps est un autel. Quand il s'éteint, plus rien ne s'allume. Le serpent doit avoir la hâte de la pluie qui tombe."),
    (5, 100, "De l'Ouroboros",
     "Dan n'est pas un sentier. Dan est ce qu'on devient quand on marche le cycle. Au bout, ce n'est pas la fin — c'est le commencement."),
]


def build_section_11(story):
    story.append(Paragraph("XI. Le Codex Dangbé", S["H1"]))
    story.append(hr())
    story.append(Paragraph(
        "Cinq fragments narratifs courts, débloqués à des temples-clés. "
        "Lisibles à tout moment depuis l'écran d'intro → Codex.",
        S["Italic"]))
    story.append(medium_spacer())
    for n, lvl, title, txt in CODEX:
        story.append(Paragraph(f"Fragment {n} — {title}", S["H2"]))
        story.append(Paragraph(f"<i>Débloqué au Temple {lvl}.</i>", S["Caption"]))
        story.append(Paragraph(txt, S["Quote"]))
        story.append(thin_hr())
    story.append(PageBreak())


# ============= XII — Audio =============
def build_section_12(story):
    story.append(Paragraph("XII. Système audio", S["H1"]))
    story.append(hr())
    story.append(Paragraph("Architecture", S["H2"]))
    story.append(Paragraph(
        "Le système audio combine deux approches : fichiers (musique et stingers "
        "narratifs générés via Suno IA) et synthèse procédurale (SFX d'interaction "
        "courts générés en GDScript via AudioStreamGenerator). Le tout est "
        "centralisé dans le singleton Audio (autoload).",
        S["Body"]))
    story.append(medium_spacer())
    story.append(Paragraph("Fichiers audio (dossier audio/)", S["H2"]))
    files = [
        ("music.mp3", "Boucle d'ambiance principale (~4-5 min)", "Joue en fond pendant tout le jeu, en boucle infinie."),
        ("prologue.mp3", "Musique narrative (~3-4 min)", "Joue pendant les écrans Story d'ouverture d'acte. Crossfade avec la musique principale."),
        ("victory.mp3", "Fanfare Ouroboros (10-15 s)", "Joue à chaque victoire."),
        ("trapped.mp3", "Sting d'urgence (~3 s)", "Joue à chaque apparition du panneau « Dan est piégé »."),
        ("hidden-reveal.mp3", "Sting mystique (~5 s)", "Joue quand un temple caché est révélé."),
        ("trophy.mp3", "Sting joyeux (~2 s)", "Joue à chaque trophée débloqué."),
        ("unlock.mp3", "Sting parchemin (~3 s)", "Joue à chaque fragment du Codex débloqué."),
    ]
    headers = ["Fichier", "Description", "Quand ça joue"]
    rows = [[Paragraph(h, ParagraphStyle("H", parent=S["Body"], textColor=GOLD, fontName="Cinzel", fontSize=10)) for h in headers]]
    for name, desc, when in files:
        rows.append([
            Paragraph(f"<font color='#46d8c0'><b>{name}</b></font>", S["Body"]),
            Paragraph(desc, S["Body"]),
            Paragraph(when, S["Body"]),
        ])
    t = Table(rows, colWidths=[4 * cm, 4 * cm, 8.5 * cm], repeatRows=1)
    t.setStyle(table_style())
    story.append(t)
    story.append(medium_spacer())
    story.append(Paragraph("SFX procéduraux", S["H2"]))
    story.append(Paragraph(
        "Tous les sons d'interaction courts sont synthétisés à la volée par "
        "AudioStreamGenerator, sans fichier externe :",
        S["Body"]))
    sfx = [
        ("Pas (rose)", "Sinusoïde 320 Hz, ~70 ms, déclin exponentiel", "Quand le serpent avance d'une case en couleur rose"),
        ("Pas (or)", "Sinusoïde 230 Hz", "Pas en couleur or"),
        ("Pas (turquoise)", "Sinusoïde 380 Hz", "Pas en couleur turquoise"),
        ("Pas (neutre)", "Sinusoïde 280 Hz", "Hors mode couleur (T1-T3)"),
        ("Autel allumé", "Accord do-mi-sol-do élargi", "Solennel, ample"),
        ("Autel éteint", "Note descendante 220 → 175 Hz", "Triste — autel chrono mort"),
        ("Tic-tac d'urgence", "Sinusoïde grave 90 Hz très brève", "À 3, 2 et 1 pas restant avant la mort d'un autel chrono"),
        ("Coup illégal", "Deux ondes graves 110 + 165 Hz", "Frottement-soufflement"),
        ("Indice", "Double note 660 + 990 Hz", "Carillon ascendant"),
    ]
    headers = ["Son", "Synthèse", "Déclenchement"]
    rows = [[Paragraph(h, ParagraphStyle("H", parent=S["Body"], textColor=GOLD, fontName="Cinzel", fontSize=10)) for h in headers]]
    for n, s, t_ in sfx:
        rows.append([
            Paragraph(f"<b>{n}</b>", S["Body"]),
            Paragraph(s, S["Body"]),
            Paragraph(t_, S["Body"]),
        ])
    t2 = Table(rows, colWidths=[4 * cm, 6 * cm, 6.5 * cm], repeatRows=1)
    t2.setStyle(table_style())
    story.append(t2)
    story.append(medium_spacer())
    story.append(Paragraph("Mixage", S["H2"]))
    story.append(Paragraph(
        "Niveaux par défaut : musique à -16 dB, prologue à -10 dB, stingers à "
        "-6 dB, SFX procéduraux à -10 dB. Les SFX peuvent être coupés via le "
        "toggle <i>Effets sonores</i>, et la musique (+ stingers) via "
        "<i>Musique d'ambiance</i> dans les Paramètres.",
        S["Body"]))
    story.append(PageBreak())


# ============= XIII — Sauvegarde =============
def build_section_13(story):
    story.append(Paragraph("XIII. Sauvegarde et persistance", S["H1"]))
    story.append(hr())
    story.append(Paragraph(
        "Toute la progression est sauvegardée automatiquement dans "
        "<i>user://dan_save.cfg</i> à chaque événement notable (victoire, "
        "trophée, paramètre modifié). Le fichier est au format ConfigFile de "
        "Godot (INI-like) et contient cinq sections.",
        S["Body"]))
    story.append(medium_spacer())
    sections = [
        ("[progress]", "max_temple = N — numéro du dernier temple atteint."),
        ("[scores]", "Dictionnaire <i>data</i> : pour chaque temple, top 5 (pas, temps, offrandes, indice oui/non, date)."),
        ("[trophies]", "Dictionnaire <i>data</i> : nom de trophée → true si débloqué."),
        ("[settings]", "Préférences : sfx, music, accessibility_symbols, tutorial_done, music_introduced."),
        ("[stats]", "Statistiques utiles aux mystères : total_completed, perfect_streak, timer_perfect_count, konami_unlocked, hidden_levels_unlocked, fragments_unlocked, acts_seen."),
    ]
    for k, v in sections:
        story.append(Paragraph(f"<font name='Courier'><b>{k}</b></font>  &mdash;  {v}", S["Body"]))
        story.append(small_spacer(3))
    story.append(medium_spacer())
    story.append(Paragraph("Réinitialisation", S["H2"]))
    story.append(Paragraph(
        "Le joueur peut effacer toute la sauvegarde depuis Paramètres → "
        "« Effacer toute la sauvegarde » (double-clic pour confirmer).",
        S["Body"]))
    story.append(PageBreak())


# ============= XIV — Architecture =============
ARCH_TREE = """res://
  project.godot              ← config Godot 4.6+
  icon.svg                   ← icône du jeu
  theme.tres                 ← thème global (polices, couleurs)
  export_presets.cfg         ← presets Windows/Linux/macOS/Android
  BUILD_ANDROID.md           ← doc déploiement Android
  README.md

  audio/                     ← musiques + stingers Suno
    music.mp3
    prologue.mp3
    victory.mp3
    trapped.mp3
    hidden-reveal.mp3
    trophy.mp3
    unlock.mp3

  fonts/                     ← Cinzel + Cormorant Garamond (OFL)
    Cinzel.ttf
    CormorantGaramond.ttf
    CormorantGaramond-Italic.ttf
    OFL.txt

  scenes/
    Main.tscn                ← scène racine
    Board.tscn               ← rendu du plateau
    HUD.tscn                 ← UI permanente
    Overlays.tscn            ← tous les overlays
    DPad.tscn                ← pavé tactile

  scripts/
    LevelGenerator.gd        ← DFS Warnsdorff + 100 niveaux + 3 mécanismes V3
    GameState.gd             ← logique de jeu : try_move, undo, victoire
    Solver.gd                ← DFS d'issue pour l'indice hors préfixe
    Board.gd                 ← rendu vectoriel (_draw, particules, anims)
    HUD.gd                   ← perles, pastille écaille, temple
    Main.gd                  ← orchestration globale
    Overlays.gd              ← routage des panneaux
    WinPanel.gd, ScoresOverlay.gd, TrophiesOverlay.gd
    Codex.gd, SettingsOverlay.gd, StoryOverlay.gd
    Tutorial.gd              ← Temple 0 scripté
    Loading.gd, LoadingCanvas.gd
    Store.gd                 ← autoload : progression, scores, trophées
    Audio.gd                 ← autoload : musique + SFX
    StoryArcs.gd             ← 5 actes + 100 noms + prologues
    Mysteries.gd             ← temples cachés + déclencheurs
    Palette.gd               ← constantes de couleur
    ParticlesFx.gd           ← usine de particules
    DPad.gd

  tests/
    test_solvability.gd        ← BLOQUANT : 200/200 sur 100 temples
    test_solvability_quick.gd  ← 100 temples × 1 (~2 min)
    test_gamestate.gd          ← smoke test du moteur
    test_hint.gd               ← smoke test du solveur
    test_color_portal.gd       ← smoke test des écailles
    test_store.gd              ← smoke test persistance
    screenshot_*.gd            ← captures PNG pour validation visuelle"""


def build_section_14(story):
    story.append(Paragraph("XIV. Architecture technique", S["H1"]))
    story.append(hr())
    story.append(Paragraph("Pile technologique", S["H2"]))
    story.append(Paragraph(
        "<b>Moteur</b> : Godot 4.3+ (testé sur 4.6.3 stable).<br/>"
        "<b>Langage</b> : GDScript exclusivement, typé strict.<br/>"
        "<b>Rendu</b> : Compatibility (GL ES 3.0) pour mobile.<br/>"
        "<b>Plateformes</b> : Windows / Linux / macOS / Android (preset configurés).<br/>"
        "<b>Polices</b> : Cinzel + Cormorant Garamond (Google Fonts, licence SIL OFL).<br/>"
        "<b>Aucune dépendance tierce</b> : tout l'art est généré par code, "
        "aucune ressource sous copyright.",
        S["Body"]))
    story.append(medium_spacer())
    story.append(Paragraph("Arborescence du projet", S["H2"]))
    story.append(Paragraph(ARCH_TREE.replace("\n", "<br/>").replace("  ", "&nbsp;&nbsp;"), S["Mono"]))
    story.append(PageBreak())
    story.append(Paragraph("Algorithme du générateur", S["H1"]))
    story.append(hr())
    story.append(Paragraph(
        "La résolubilité est garantie <b>par construction</b> :",
        S["Body"]))
    story.append(Paragraph(
        "1. Un DFS auto-évitant à heuristique de <b>Warnsdorff</b> "
        "(préférer les voisins au moins d'options) cherche la plus longue "
        "boucle Ouroboros possible depuis la Source — un chemin qui finit "
        "adjacent à son point de départ, avec une longueur ≥ minlen et une "
        "couverture cible.",
        S["Body"]))
    story.append(Paragraph(
        "2. Cette boucle <b>est la solution canonique</b> du temple, conservée "
        "dans <font name='Courier'>data.solution</font>. Elle sert de preuve "
        "de résolubilité ET d'indice infaillible.",
        S["Body"]))
    story.append(Paragraph(
        "3. Des cellules supplémentaires (épines) sont ajoutées hors de la "
        "boucle pour créer des jonctions piégeuses.",
        S["Body"]))
    story.append(Paragraph(
        "4. Les autels sont placés sur la solution à des intervalles "
        "réguliers. Leur couleur (si mode couleur actif) est "
        "<font name='Courier'>solution_index % 3</font>, ce qui garantit que "
        "Dan arrive sur eux pile avec la bonne écaille en suivant le canonique.",
        S["Body"]))
    story.append(Paragraph(
        "5. Les mécanismes additionnels (Source mobile, autels chronomètres, "
        "sol écaillé) sont tous calibrés sur la solution canonique :",
        S["Body"]))
    story.append(Paragraph(
        "&nbsp;&nbsp;&bull; Source mobile = <font name='Courier'>start</font> "
        "aléatoire (le DFS fonctionne depuis n'importe quel point).<br/>"
        "&nbsp;&nbsp;&bull; max_step d'un autel chrono = "
        "<font name='Courier'>solution_index + slack</font> → canonique "
        "passe pile à temps.<br/>"
        "&nbsp;&nbsp;&bull; couleur d'une case neutre = "
        "<font name='Courier'>solution_index % 3</font> → canonique a la "
        "bonne couleur à chaque pas.",
        S["Body"]))
    story.append(Paragraph(
        "Conséquence : <b>rejouer data.solution sous le règlement complet "
        "déclenche la victoire dans 100 % des cas</b>. C'est ce que vérifie "
        "le test bloquant sur 200 générations.",
        S["Body"]))
    story.append(PageBreak())


# ============= XV — Tests =============
def build_section_15(story):
    story.append(Paragraph("XV. Tests et garanties", S["H1"]))
    story.append(hr())
    story.append(Paragraph("Test bloquant de résolubilité", S["H2"]))
    story.append(Paragraph(
        "Le cœur de la promesse du jeu : <b>aucun temple n'est jamais un "
        "cul-de-sac</b>. Le test bloquant génère deux temples par niveau "
        "(100 × 2 = 200 générations) et rejoue leur solution canonique sous "
        "le règlement complet, en vérifiant les portes de couleur, les "
        "chronomètres, le sol écaillé, l'Ouroboros, et la longueur minimale.",
        S["Body"]))
    story.append(Paragraph("Critère d'acceptation", S["H3"]))
    story.append(Paragraph("Solvable: 200/200 | fails: 0", S["Mono"]))
    story.append(small_spacer(4))
    story.append(Paragraph("Commande", S["H3"]))
    story.append(Paragraph(
        "godot --headless --path . --script res://tests/test_solvability.gd",
        S["Mono"]))
    story.append(medium_spacer())
    story.append(Paragraph("Tests secondaires (smoke tests)", S["H2"]))
    tests = [
        ("test_solvability_quick.gd", "Variante : 1 niveau par temple (100 au total), ~2 min."),
        ("test_gamestate.gd", "Vérifie try_move, undo, reset, victoire sur 3 niveaux."),
        ("test_hint.gd", "Vérifie que l'indice canonique reste cohérent à chaque pas + que le DFS d'issue trouve une continuation depuis l'état initial."),
        ("test_color_portal.gd", "Construit un état où la couleur ne correspond pas, vérifie que can_enter() refuse."),
        ("test_store.gd", "Vérifie la persistance disque (max_temple, scores, trophées, stats)."),
    ]
    for n, d in tests:
        story.append(Paragraph(f"<b>{n}</b> &mdash; {d}", S["Body"]))
        story.append(small_spacer(3))
    story.append(medium_spacer())
    story.append(Paragraph("Captures visuelles", S["H2"]))
    story.append(Paragraph(
        "Quatre scripts génèrent des PNG pour validation visuelle : "
        "screenshot_intro.gd (écran d'accueil), screenshot_temple.gd (Temple I "
        "en jeu), screenshot_temple4.gd (mode couleur), screenshot_full_flow.tscn "
        "(intro avec scores fictifs + scores + trophées + paramètres). Ces "
        "scripts ouvrent une fenêtre Godot et enregistrent le résultat dans "
        "res://*.png.",
        S["Body"]))
    story.append(PageBreak())


# ============= XVI — Export =============
def build_section_16(story):
    story.append(Paragraph("XVI. Export et déploiement", S["H1"]))
    story.append(hr())
    story.append(Paragraph(
        "Le fichier <i>export_presets.cfg</i> configure quatre cibles :",
        S["Body"]))
    targets = [
        ("Windows Desktop", "binary_format/architecture=x86_64. Génère un .exe natif.", "dist/Dan-Windows.exe"),
        ("Linux", "Architecture x86_64.", "dist/Dan-Linux.x86_64"),
        ("macOS", "bundle_identifier = org.dan.serpent. Génère un .zip avec .app.", "dist/Dan-macOS.zip"),
        ("Android", "Orientation portrait, immersive_mode = true, architectures armeabi-v7a + arm64-v8a.", "dist/Dan.apk"),
    ]
    headers = ["Cible", "Configuration", "Sortie"]
    rows = [[Paragraph(h, ParagraphStyle("H", parent=S["Body"], textColor=GOLD, fontName="Cinzel", fontSize=10)) for h in headers]]
    for n, d, o in targets:
        rows.append([
            Paragraph(f"<b>{n}</b>", S["Body"]),
            Paragraph(d, S["Body"]),
            Paragraph(o, ParagraphStyle("O", parent=S["Body"], fontName="Courier", fontSize=9)),
        ])
    t = Table(rows, colWidths=[4 * cm, 8 * cm, 4.5 * cm], repeatRows=1)
    t.setStyle(table_style())
    story.append(t)
    story.append(medium_spacer())
    story.append(Paragraph("Build Android pas-à-pas", S["H2"]))
    story.append(Paragraph(
        "La marche complète est documentée dans <i>BUILD_ANDROID.md</i> : "
        "installation du JDK 17, du Android SDK Command Line Tools, "
        "acceptation des licences, génération d'une clé de signature avec "
        "keytool, et lancement de l'export. La commande ligne de commande est :",
        S["Body"]))
    story.append(Paragraph(
        'godot --headless --path . --export-release "Android" dist/Dan.apk',
        S["Mono"]))
    story.append(PageBreak())


# ============= XVII — Crédits =============
def build_section_17(story):
    story.append(Paragraph("XVII. Crédits et licences", S["H1"]))
    story.append(hr())
    story.append(Paragraph("Réalisation", S["H2"]))
    story.append(Paragraph(
        "Conception et code : Frejustedev, avec l'assistance technique de Claude (Anthropic). "
        "Musique générée via Suno IA d'après les prompts inclus dans le README.",
        S["Body"]))
    story.append(medium_spacer())
    story.append(Paragraph("Hommage culturel", S["H2"]))
    story.append(Paragraph(
        "Le jeu rend un hommage respectueux au <b>python sacré de Ouidah</b> "
        "(Bénin) et à <b>Dan/Dangbé</b>, le serpent arc-en-ciel du Vodun. "
        "Aucune image, aucun logo, aucun symbole religieux protégé n'est "
        "repris. Tout l'art est généré par code (formes vectorielles "
        "géométriques, particules, glow HDR).",
        S["Body"]))
    story.append(medium_spacer())
    story.append(Paragraph("Licences", S["H2"]))
    story.append(Paragraph(
        "Polices <b>Cinzel</b> (Natanael Gama) et <b>Cormorant Garamond</b> "
        "(Christian Thalmann), distribuées sous <i>SIL Open Font License 1.1</i>. "
        "Le fichier OFL.txt est inclus dans <i>fonts/</i> conformément aux "
        "obligations de redistribution.",
        S["Body"]))
    story.append(medium_spacer())
    story.append(Paragraph("Technologies", S["H2"]))
    story.append(Paragraph(
        "<b>Godot Engine</b> 4.3+ (MIT) — moteur de jeu open source.<br/>"
        "<b>GDScript</b> — langage de script intégré.<br/>"
        "<b>Suno IA</b> — génération musicale.",
        S["Body"]))
    story.append(big_spacer())
    story.append(thin_hr())
    story.append(Paragraph(
        "« Dan n'est pas un sentier. Dan est ce qu'on devient quand on marche le cycle.<br/>"
        "Au bout, ce n'est pas la fin — c'est le commencement. »",
        S["Quote"]))
    story.append(small_spacer())
    story.append(Paragraph("— Codex Dangbé, Fragment V", S["Caption"]))


# ============= Build =============
def build():
    doc = SimpleDocTemplate(
        OUTPUT, pagesize=A4,
        leftMargin=2 * cm, rightMargin=2 * cm,
        topMargin=2.2 * cm, bottomMargin=2 * cm,
        title="Dan — Le Serpent qui se Mord la Queue — Documentation complète",
        author="Frejustedev",
    )
    story = []

    build_cover(story)
    build_toc(story)
    build_section_1(story)
    build_section_2(story)
    build_section_3(story)
    build_section_4(story)
    build_section_5(story)
    build_section_6(story)
    build_section_7(story)
    build_section_8(story)
    build_section_9(story)
    build_section_10(story)
    build_section_11(story)
    build_section_12(story)
    build_section_13(story)
    build_section_14(story)
    build_section_15(story)
    build_section_16(story)
    build_section_17(story)

    # Décoration : cover différente
    class StatefulDocTemplate(SimpleDocTemplate):
        def handle_pageBegin(self):
            self._handle_pageBegin()

    def on_first_page(canvas, doc):
        draw_cover(canvas, doc)

    def on_later_page(canvas, doc):
        draw_page_decoration(canvas, doc)

    doc.build(story, onFirstPage=on_first_page, onLaterPages=on_later_page)
    print(f"OK : {OUTPUT}")


if __name__ == "__main__":
    build()

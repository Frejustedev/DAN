<div align="center">

# 🐍 Dan — Le Serpent qui se Mord la Queue

**Un casse-tête Ouroboros, hommage au python sacré de Ouidah et à Dangbé, le serpent arc-en-ciel du Vodun.**

[![Godot 4.6](https://img.shields.io/badge/Godot-4.6.3-478CBF?logo=godot-engine&logoColor=white)](https://godotengine.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Status: V3](https://img.shields.io/badge/Status-V3%20Édition%20des%20100%20Temples-9b6bff)]()

*« Au bout, ce n'est pas la fin — c'est le commencement. »*

</div>

---

## Le jeu en une phrase

Un serpent d'énergie parcourt un temple en s'allongeant, ne croise **jamais** son corps, doit **allumer tous les autels**, puis **refermer la boucle près de sa Source** — se mordre la queue — pour vaincre.

## L'histoire

Tu n'es pas Dan. Dan est **le python sacré de Ouidah**, **Dangbé**, le serpent arc-en-ciel qui dort lové dans son temple. Tu es **l'éclat** qui le réveille — la conscience qui guide son corps à travers les sanctuaires pour qu'il retrouve la mémoire de son propre cycle.

À chaque temple il s'enroule un peu plus. Au centième, Dan **devient** Dangbé.

## Le voyage en 5 actes

| Acte | Temples | Mécanisme phare |
|---|---|---|
| **I — Le Souffle de la Source** | I → XX | Base + écailles dès le Temple IV |
| **II — L'Éveil des Écailles** | XXI → XL | Rythme à 3 couleurs strict |
| **III — Les Vents Mouvants** | XLI → LX | Source mobile |
| **IV — Le Pacte du Temps** | LXI → LXXX | Autels chronomètres |
| **V — Le Cycle Total** | LXXXI → C | Sol écaillé (chaque case respire sa couleur) |

Plus **4 temples cachés** (101–104) débloqués par des conditions secrètes.

## Fonctionnalités

- **100 temples + 4 mystères**, tous garantis résolubles (preuve : 200/200 en test)
- **5 actes narratifs** avec prologues mystiques
- **100 chuchotements de Dangbé** uniques (un par temple)
- **Codex Dangbé** : 5 fragments à capturer en victoire pure
- **15 trophées** (palier, mystère, codex)
- **Cinématique finale T100** : les 100 chemins canoniques redessinés à l'envers, révélant la spirale globale
- **Le temple qui se souvient** : palimpseste des solutions précédentes
- **Mode Méditation** (chronos relâchés) et **Mode Infini** (post-T100)
- **Bilan « Ton voyage »** après le cycle complet
- **6 mécanismes de difficulté** progressifs (non-croisement, écailles, épines, Source mobile, chronos, sol écaillé)
- **Musique Suno + SFX procéduraux + mots fon chuchotés à l'urgence**
- **Sauvegarde automatique** (`user://dan_save.cfg`)
- **Multi-plateforme** : Windows / Linux / macOS / Android / **Web (HTML5)**

## Captures

*À ajouter — screenshots de l'intro, d'un temple, du Codex, du HUD coloré, etc.*

## Lancer le jeu

### Depuis le code source

```sh
# Requiert Godot 4.3+ (testé sur 4.6.3 stable)
godot --path .
```

Ou ouvrir `project.godot` dans l'éditeur Godot puis F5.

### Build Web (HTML5)

Voir [BUILD_MOBILE.md](BUILD_MOBILE.md) — section *Option A — Build Web*.

### Build Android (APK)

Voir [BUILD_MOBILE.md](BUILD_MOBILE.md) — section *Option B — Build APK*.

## Tester la résolubilité (test bloquant)

```sh
godot --headless --path . --script res://tests/test_solvability.gd
```

Critère d'acceptation : `Solvable: 200/200 | fails: 0`. ✓ vérifié.

Le test rejoue la solution canonique stockée par chaque niveau sous le règlement complet (Ouroboros, portes de couleur, chronomètres, sol écaillé), et vérifie la victoire. C'est la preuve qu'**aucun temple n'est jamais un cul-de-sac**.

### Smoke tests

```sh
godot --headless --path . --script res://tests/test_gamestate.gd
godot --headless --path . --script res://tests/test_hint.gd
godot --headless --path . --script res://tests/test_color_portal.gd
godot --headless --path . --script res://tests/test_store.gd
godot --headless --path . --script res://tests/test_solvability_quick.gd
```

## Contrôles

- **Clavier** : ZQSD, WASD ou flèches
- **Souris** : tap (déduit la direction depuis la tête), glissement
- **Tactile** : tap, swipe, ou pavé directionnel à l'écran
- **𓂀 Indice** : révèle le prochain pas correct (toujours juste)
- **Z** (Ctrl) ou **Offrir** : annuler le dernier pas (3 offrandes par temple)
- **R** ou **Recommencer** : rejouer le même temple
- **↑↑↓↓←→←→** sur l'écran d'intro : débloque un temple caché

## Architecture technique

| | |
|---|---|
| **Moteur** | Godot 4.6.3 stable |
| **Langage** | GDScript |
| **Rendu** | GL Compatibility (mobile-friendly) |
| **Polices** | Cinzel + Cormorant Garamond (SIL OFL) |
| **Art** | 100 % généré par code (formes vectorielles + particules + glow HDR) |
| **Tests** | 200/200 sur 100 niveaux × 2 générations |

Voir la **documentation complète** : [Dan_documentation_complete.pdf](Dan_documentation_complete.pdf) (28 pages, A4).

## Structure

```
res://
  project.godot          # config Godot 4.6+
  icon.svg, theme.tres
  scenes/                # Main, Board, HUD, Overlays, DPad (.tscn)
  scripts/               # ~25 scripts GDScript
  fonts/                 # Cinzel + Cormorant Garamond (SIL OFL)
  audio/                 # music.mp3, prologue.mp3, victory.mp3, etc.
  tests/                 # 5+ scripts de test, dont le bloquant
  BUILD_MOBILE.md        # guide build Web/APK
  Dan_documentation_complete.pdf
```

## Hommage culturel

Le jeu est un hommage **respectueux** au python sacré de Ouidah (Bénin) et à **Dan/Dangbé**, le serpent arc-en-ciel du Vodun. Aucune image, aucun logo, aucun symbole religieux protégé n'est repris. Tout l'art est généré par code (formes géométriques vectorielles, particules, glow HDR).

## Crédits

- **Conception, écriture, code** : [Frejustedev](https://github.com/Frejustedev)
- **Assistance technique** : Claude (Anthropic)
- **Musique** : générée via [Suno IA](https://suno.com) sur prompts inclus dans la documentation
- **Polices** : [Cinzel](https://fonts.google.com/specimen/Cinzel) (Natanael Gama) et [Cormorant Garamond](https://fonts.google.com/specimen/Cormorant+Garamond) (Christian Thalmann), sous SIL Open Font License 1.1

## Licence

Code distribué sous [MIT License](LICENSE).

Les polices sont sous SIL Open Font License — voir [fonts/OFL.txt](fonts/OFL.txt) et [fonts/README_FONTS.md](fonts/README_FONTS.md).

Les fichiers audio générés via Suno IA suivent les conditions d'utilisation de Suno pour le compte ayant servi à la génération.

---

<div align="center">

*« Tu es Dan. Tu es Dangbé. Marche le dernier cercle. »*

</div>

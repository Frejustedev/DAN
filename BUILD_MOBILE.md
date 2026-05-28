# Build Mobile — Dan, le Serpent qui se Mord la Queue

Trois options classées par **facilité** :

| Option | Difficulté | Temps | Plateforme | Distribution |
|---|---|---|---|---|
| **A. Web (HTML5)** | ⭐ facile | 30 min | Android + iOS + desktop | itch.io, web |
| **B. APK Android** | ⭐⭐⭐ moyen | 2-3 h (1ère fois) | Android | direct + Play Store |
| **C. iOS** | ⭐⭐⭐⭐⭐ hard | nécessite Mac | iPhone | App Store |

**Recommandation pour démarrer rapidement : Option A (Web).** Tu obtiens un jeu jouable sur n'importe quel téléphone via navigateur, sans signature ni store.

---

## OPTION A — Build Web (recommandé pour mobile rapide)

### Prérequis
- Godot 4.6.3 (déjà installé)
- Les **templates d'export Godot** (à télécharger via l'éditeur)

### Étapes

#### 1. Installer les templates d'export

Lance Godot :

```
"C:\Users\agbot\Desktop\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64.exe"
```

Ouvre le projet `JEU`. Puis dans la barre menu :

**Éditeur → Gérer les modèles d'exportation → Télécharger et installer**

(Si tu vois plusieurs URLs proposées, choisis « **GitHub Mirror** » ou « **Official** ».)

Le téléchargement fait ~700 Mo et prend 5-10 min selon ta connexion.

#### 2. Exporter en Web

**Projet → Exporter…**

Tu devrais voir le preset **« Web »** déjà configuré. Sinon, ajoute-le manuellement.

Clique **« Exporter le projet »**. Choisis le dossier `dist/web/`. Fichier `index.html`.

#### 3. Tester localement

Web export interdit l'ouverture directe par `file://`. Il faut un serveur HTTP :

```cmd
cd dist\web
python -m http.server 8000
```

Puis ouvre `http://localhost:8000` dans Chrome ou Firefox.

#### 4. Publier sur itch.io (gratuit, 3 min)

1. Compresse `dist/web/` en un fichier ZIP
2. Va sur https://itch.io/game/new
3. Crée une page "HTML"
4. Upload le ZIP, coche « *This file will be played in the browser* »
5. Définis le viewport : **720 × 1280** (portrait mobile)
6. Publier

→ Tout joueur (mobile/desktop) peut jouer via un simple lien navigateur.

#### Limitations Web
- Audio MP3 légèrement compressé par les navigateurs
- iOS Safari : la première interaction utilisateur (un tap) est requise pour démarrer l'audio (déjà géré par Godot)
- Performance : la génération du Temple 80+ peut prendre 1-2 s de plus en navigateur

---

## OPTION B — Build APK Android natif

### Prérequis machine (Windows)

#### B.1 — Installer Java JDK 17

- Télécharge l'installateur Temurin JDK 17 : https://adoptium.net/temurin/releases/?version=17
- Choisis « .msi » Windows x64
- Installe avec l'option « Set JAVA_HOME » cochée
- Vérifie dans **nouveau** PowerShell : `java -version` doit afficher `openjdk version "17.x"`

#### B.2 — Installer Android Command Line Tools

- Télécharge ici : https://developer.android.com/studio#command-tools
- Choisis « Command line tools only » → Windows
- Décompresse dans `C:\Android\cmdline-tools\latest\` (la sous-dossier `latest` est **important** : Godot cherche cette structure)

Ajoute au PATH (variables d'environnement) :
- `C:\Android\cmdline-tools\latest\bin`
- `C:\Android\platform-tools`

Définis aussi :
- `ANDROID_HOME` = `C:\Android`

Vérifie : `sdkmanager --version` doit fonctionner.

#### B.3 — Installer les plateformes Android

```cmd
sdkmanager --install "platform-tools" "build-tools;34.0.0" "platforms;android-34"
sdkmanager --licenses
```

Accepte toutes les licences (`y` à chaque prompt).

#### B.4 — Installer les templates d'export Godot

Comme pour l'option A : Godot → **Éditeur → Gérer les modèles d'exportation → Télécharger**.

### Configurer Godot pour Android

1. Lance Godot, ouvre le projet
2. **Éditeur → Paramètres de l'éditeur → Export → Android** :
   - **Java SDK Path** : `C:\Program Files\Eclipse Adoptium\jdk-17.0.x.x-hotspot`
   - **Android SDK Path** : `C:\Android`
3. **Projet → Exporter…** → vérifie que le preset Android n'a pas d'erreur

### Générer une clé de signature (une seule fois)

Dans PowerShell, dans le dossier `JEU` :

```cmd
keytool -keystore dan.keystore -alias dan -genkey -keyalg RSA -validity 36500
```

Réponds aux questions (le nom complet est obligatoire ; le reste peut être vide).

Note ton mot de passe — tu en auras besoin à chaque build.

Place `dan.keystore` à la racine du projet (ne le commit PAS dans git).

Configure dans l'éditeur Godot **Exporter → Android → preset → Release** :
- **Keystore Release** : `res://dan.keystore` (ou chemin absolu)
- **Release User** : `dan`
- **Release Password** : ton mot de passe

### Lancer l'export APK

**Via l'éditeur :**
- Projet → Exporter
- Coche « **Export pour la release** »
- Clique « **Exporter le projet** »
- Cible : `dist/Dan.apk`

**Via la ligne de commande :**

```cmd
"C:\Users\agbot\Desktop\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64.exe" ^
  --headless --path . --export-release "Android" dist/Dan.apk
```

### Installer sur ton téléphone

**Via USB (mode développeur activé sur ton téléphone) :**

```cmd
adb install dist/Dan.apk
```

**Via fichier transféré :**
- Copie `Dan.apk` sur ton téléphone (USB, Drive, mail)
- Ouvre-le via le gestionnaire de fichiers
- Autorise « sources inconnues » si demandé

### Dépannage Android

| Symptôme | Cause | Solution |
|---|---|---|
| « Java not found » | JAVA_HOME absent | `setx JAVA_HOME "C:\Program Files\...\jdk-17"` + nouvelle fenêtre |
| « SDK Platform-tools missing » | `sdkmanager` non lancé | Refaire `sdkmanager --install ...` |
| « keystore not found » | Chemin erroné | Utiliser un chemin absolu Windows |
| Écran noir au démarrage | Pilote graphique | Vérifier `gl_compatibility` dans `project.godot` |
| INSTALL_FAILED_VERSION | Version déjà installée | `adb uninstall org.frejustedev.dan` |
| Ne s'installe pas (signature) | Self-signed | Activer « sources inconnues » dans paramètres Android |

---

## OPTION C — iOS (réservé aux utilisateurs Mac)

iOS exige un Mac + Xcode + compte développeur Apple (99 $/an pour App Store, ou TestFlight pour distribuer en bêta).

Procédure complète sur la doc Godot officielle :
https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html

**Conseil : commence par Web (Option A) pour avoir une présence mobile rapide. APK et iOS viendront ensuite si la version Web a du succès.**

---

## Optimisations spécifiques mobile déjà en place

Le projet est déjà configuré pour mobile :

- **Orientation portrait** verrouillée (`window/handheld/orientation=1`)
- **Stretch mode** `canvas_items` + `aspect=expand` : adapte l'écran 720×1280 à toute taille
- **Renderer** `gl_compatibility` (compatible avec téléphones bas de gamme)
- **Touch input** : tap + balayage déjà gérés dans `Board.gd`
- **DPad tactile** : 4 gros boutons ▲▼◀▶ accessibles aux pouces
- **Tailles de boutons** : ≥ 44px (norme tactile Apple/Google)
- **Plateau centré** verticalement quand l'espace est large
- **Ornements latéraux** automatiquement masqués sur écran étroit
- **Mode immersif** activé (cache la barre de navigation Android)
- **Permissions minimales** : seulement `vibrate` (pour le futur)

---

## Le minimum vital avant la 1ère release publique

Avant de distribuer publiquement, fais ceci dans cet ordre :

1. ✅ **Tester le build Web sur 2-3 téléphones différents** (Android + iPhone)
2. ✅ **Retirer le bouton DEV « 🪄 Auto »** (cf. instructions dans le README)
3. ⬜ **Faire la version anglaise** (l'audience anglophone est × 10)
4. ⬜ **Faire un trailer de 30-60 s** (Davinci Resolve gratuit, OBS pour capturer)
5. ⬜ **Préparer 4-5 screenshots polish** pour la page itch.io / Play Store
6. ⬜ **Soumettre à itch.io** en mode "Released" gratuit pour démarrer
7. ⬜ Optionnel : soumettre à des festivals (A MAZE Berlin, IndieGameFest)

Une fois que tu as la base Web qui marche partout, attaque l'APK Android pour publier sur le Play Store.

Bon courage. 🐍

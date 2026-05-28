# 🚀 Auto-déploiement à chaque push

À chaque `git push` sur la branche `main`, GitHub Actions :
1. Lance un build Web Godot dans un container Docker (Godot 4.6.3 + templates)
2. Pousse le build sur itch.io via butler

URL mise à jour automatiquement : <https://frejustedev.itch.io/dan>

## ⚙️ Configuration initiale (3 minutes, une seule fois)

### 1. Récupérer ta clé butler

Va sur <https://itch.io/user/settings/api-keys> et clique **« Generate new API key »**.

Copie la clé (elle ressemble à `4ab37fcab17f87cd80a85b4d57d9a3e7`).

### 2. L'ajouter en secret du repo GitHub

Va sur <https://github.com/Frejustedev/DAN/settings/secrets/actions> :

- Clique **« New repository secret »**
- **Name** : `BUTLER_API_KEY`
- **Value** : ta clé copiée
- **Add secret**

### 3. Vérifier

Pousse n'importe quel commit sur `main` :

```cmd
git commit --allow-empty -m "test: déclencher l'autodeploy"
git push
```

Va sur <https://github.com/Frejustedev/DAN/actions>. Tu dois voir un workflow **« Build & Deploy to itch.io »** en cours.

Après 3-5 minutes (premier build : ~5 min, suivants : ~3 min) :
- Statut **✓ vert** → ton jeu sur <https://frejustedev.itch.io/dan> est mis à jour.
- Statut ❌ rouge → clique dessus pour voir les logs et me les envoyer.

## 🎯 Désormais, ton workflow

```cmd
# Tu modifies un script, une scène, une musique…
cd C:\Users\agbot\Desktop\JEU
git add -A
git commit -m "tweak: équilibrage du Temple 50"
git push
# Et c'est tout. itch.io est à jour ~3 min plus tard.
```

## 🛠️ Détails techniques

### Image Docker
[`barichello/godot-ci:4.6.3`](https://github.com/aBARICHELLO/godot-ci) — moteur Godot + templates d'export pré-installés.

### Cible itch.io
Channel `html5` (différent d'éventuels `windows`, `linux`, `android` plus tard).

### Versioning
Chaque déploiement reçoit une version `YYYYMMDD-HHMM-<sha7>`. Visible dans l'historique itch.io.

### Déclencheurs
- `push` sur `main` (automatique)
- Onglet **Actions** → **« Build & Deploy to itch.io »** → **Run workflow** (manuel)

## 🌐 Alternative : GitHub Pages (gratuit, sans butler)

⚠️ Limitation : GitHub Pages ne supporte pas les headers `Cross-Origin-Embedder-Policy`,
donc l'audio (qui dépend de SharedArrayBuffer en mode threadé) ne marchera pas.

Pour rendre le jeu jouable sur GitHub Pages, il faut désactiver les threads dans
`export_presets.cfg` :

```
[preset.4.options]
variant/thread_support=false
```

Mais ça **fige l'écran** pendant la génération des temples 80+ (peut prendre 10-20 s).

Recommandation : reste sur itch.io pour la prod, garde GitHub Pages éventuellement
pour des previews dev.

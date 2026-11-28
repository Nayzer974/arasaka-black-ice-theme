# ARASAKA // BLACK ICE : thème

Un thème rouge néon, coins coupés, « terminal corporate détourné par un netrunner » : une palette, des icônes, un fond d'écran, des libellés, les couleurs de kitty et la police Oxanium. C'est un **dossier de données** (`theme.json` + `assets/`) : il ne contient aucun programme.

![fond d'écran du thème](assets/wallpaper/black-ice-1920x1080.png)

## Installer (avec ou sans GNOMAC)

```bash
git clone https://github.com/Nayzer974/arasaka-black-ice-theme.git
cd arasaka-black-ice-theme
./install.sh
```

Le script copie le thème dans le dossier de chaque hôte qui existe chez vous, et **n'a pas besoin de GNOMAC** (voir *Compatibilité* : un hôte doit lire ce dossier pour que le thème ait un effet) :

| Dossier | Lu par |
|---|---|
| `~/.config/blackice/themes/arasaka-black-ice/` | l'extension BLACK ICE |
| `~/.config/gnomac/themes/arasaka-black-ice/` | GNOMAC |

Si aucun des deux n'existe, il crée celui de BLACK ICE : le thème est prêt le jour où l'hôte arrive. Rien n'est écrit hors de votre dossier personnel, pas de sudo, pas de réseau.

| Option | Effet |
|---|---|
| `--blackice`, `--gnomac` | un seul hôte |
| `--wallpaper` | met le fond d'écran du thème (l'ancien est noté pour `--remove`) |
| `--font` | installe la police Oxanium pour votre utilisateur |
| `--replace` | remplace une copie déjà installée (l'ancienne reste à côté, `…old-DATE`) |
| `--remove` | reprend ce que le script a posé : dossiers mis de côté (pas supprimés), ancien fond d'écran, police |
| `--dry-run` | dit ce qui serait fait, ne fait rien |

Un thème déjà présent n'est jamais écrasé sans `--replace`. Test du script : `tests/install-test.sh` (dans un dossier personnel jetable, `gsettings` simulé).

## Ce qui n'est pas dans ce dépôt

- **La vidéo de démarrage** : elle reprenait le son d'une séquence du jeu *Cyberpunk 2077*, dont je ne détiens pas les droits. Le thème n'a donc pas de champ `boot` : c'est facultatif, le démarrage de l'hôte reste le sien.
- **Le logo** : le thème n'en fournit pas, le nom « BLACK ICE » est affiché en texte.

## Compatibilité

Le fichier `theme.json` est au format de thème n° 2 de BLACK ICE et passe son validateur sans erreur ni avertissement (version, auteur et licence sont lus et affichés dans ses préférences).

**GNOMAC** : la version publiée de GNOMAC n'a pas (encore) de moteur de thèmes. Le dossier `~/.config/gnomac/themes/` que `install.sh` remplit n'est donc lu par rien aujourd'hui ; il est prêt pour le jour où un moteur de thèmes existera. Sans BLACK ICE ni moteur de thèmes, ce dépôt ne change que ce que `--wallpaper` et `--font` font eux-mêmes (le fond d'écran et la police).

## Licences et mentions

- Fichiers de ce dépôt : GPL-3.0 (`LICENSE`), sauf la police Oxanium, sous licence OFL 1.1 (`assets/fonts/OFL.txt`).
- Hommage de fan : « Arasaka », « Black ICE » et l'univers viennent de *Cyberpunk 2077* (CD Projekt). Ce dépôt n'est ni affilié à ses auteurs ni approuvé par eux.

*English: a data-only theme (palette, icons, wallpaper, labels, terminal colours) for BLACK ICE / GNOMAC. `./install.sh` copies it where a host reads it and works without GNOMAC. Fan tribute, no affiliation with CD Projekt; the original boot video is deliberately not included.*

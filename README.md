## **MedalOfHonorUndergroudRemakeByRefcode**

## 1. Tools

**For developpement :**
- Use Visual Code with extension MOHAA morpheus script
- Prefix .maps & .scr files with "test_" for activate enemy AI

**Required for testing :**
Put "sound" directly in the "MOHAA/main/sound" directory

## 2. Workflow Git

**Schéma**
```mermaid
flowchart TD
  A[Develop]
  B{Test?}
  C[fix_release_1.X.Y]
  D{Test?}
  E[master]
  F{Critical bug?}
  A --> B
  B -->|OK| C
  B -->|KO : fix | A
  C --> D
  D -->|Deploy| E
  D -->|KO : fix_release_1.X.Y | C
  E --> F
  F -->|KO : hotfix_felease_1.X.Y++ | C
```

**Structure des branches**

**`master`** : Version stable publique. Chaque commit sur cette branche correspond à une release taguée (`v1.0.0`, `v1.1.0`, etc.).

**`develop`** : Branche d'intégration principale. Contient les dernières fonctionnalités validées pour la prochaine version.

**`feat/<nom>`** : Nouvelles fonctionnalités, nouvelles maps ou nouveaux scripts (créée depuis `develop`, mergée dans `develop`).

**`fix/<nom>`** : Correction de bugs non critiques en cours de développement (créée depuis `develop`, mergée dans `develop`).

**`release_1.X.Y`** : Branche de stabilisation avant mise en production (créée depuis `develop`). On n'y fait que des tests finaux, de la traduction et des corrections mineures. Mergée dans `master` ET `develop`.

**`hotfix/<nom>`** : Correction critique sur une version déjà publiée (créée depuis `master`, mergée dans `master` ET `develop`).

**Cycle de développement standard**
1. **Développer une fonctionnalité ou corriger un bug :**

```Bash
git checkout develop
git pull origin develop
git checkout -b feat/m1l1-intro-script
# ... modification de templates/, loc/, src_core/ ...
git add .
git commit -m "feat(m1l1): ajout de la cinématique d'introduction"
git push -u origin feat/m1l1-intro-script
# Ouvrir une Pull Request vers develop
```

2. **Préparer une Release (release_1.X.Y) :**
```Bash
git checkout develop
git checkout -b release_1.0.0
# Exécuter .\build.ps1 -Version "1.0.0" et tester les .pk3 en jeu
# Si ajustements nécessaires (ex: typo dans fr-FR/strings.txt) :
git commit -am "chore(release): ajustement traduction fr-FR"
```
3. **Publier la Release :**
```Bash
# Merge dans master et création du tag
git checkout master
git merge --no-ff release_1.0.0
git tag -a v1.0.0 -m "Release 1.0.0"
git push origin master --tags

# Rapatrier les derniers correctifs de la release dans develop
git checkout develop
git merge --no-ff release_1.0.0
git push origin develop

# Supprimer la branche de release
git branch -d release_1.0.0
```

4. **Appliquer un Hotfix en urgence :**
```Bash
git checkout master
git checkout -b hotfix/crash-m1l1-spawn
# ... correction ...
git commit -am "fix(m1l1): correction crash au spawn allié"
git checkout master
git merge --no-ff hotfix/crash-m1l1-spawn
git tag -a v1.0.1 -m "Hotfix 1.0.1"
git push origin master --tags

git checkout develop
git merge --no-ff hotfix/crash-m1l1-spawn
git push origin develop
git branch -d hotfix/crash-m1l1-spawn
```
## 3. Format des fichiers de localisation et templates
### `loc/fr-FR/strings.txt` (et `en-US/strings.txt`)

Format `clé=valeur` simple, encodé en **UTF-8 (sans BOM)** ou **ANSI/Windows-1252** selon la gestion des accents de ton moteur/patch MOHAA :

```txt
obj_reach_bunker=Rejoignez le bunker nord avant l'aube.
obj_destroy_radio=Détruisez la station radio ennemie.
hud_welcome=Bienvenue dans MOHU Remake
```
### `templates/maps/m1l1.scr`

Utilisation des variables `[cle]` qui seront remplacées à la volée lors du build :
```scr
main:
    level waittill prespawn
    
    // Affichage localisé
    iprintlnbold "[hud_welcome]"
    
    // Mise à jour d'objectif
    $player addobjective 1 1 "[obj_reach_bunker]"
    
    level waittill spawn
end
```
## 4. Script de Build automatisé (`build.ps1`)

Ce script génère automatiquement un `.pk3` par langue trouvée dans `loc/` (ex: `zz_mohu-remake_en-US_v1.0.0.pk3` et `zz_mohu-remake_fr-FR_v1.0.0.pk3`), en injectant `src_core/`, les doublages spécifiques de la langue, et les scripts compilés depuis `templates/`.
Attention, cela ne génère que les pk3, pour générer les .bsp, il faut passer par l'outil MOHAA builder.

Chaque PK3 utilise le format ZIP avec compression Deflate et des chemins internes séparés par `/`. Il est inclus avec les assets dans le ZIP de distribution correspondant, dans `dist/`.

### Utilisation du script

- **En développement rapide :** `.\build.ps1` (génère un ZIP de distribution par langue).

- **Pour une release :** `.\build.ps1 -Version "v1.0.0"`

Sur certains PC, la stratégie d'exécution PowerShell bloque les scripts `.ps1` par défaut. Si c'est le cas, utilisez cette commande depuis le dossier du projet pour autoriser l'exécution uniquement pendant ce lancement :

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

Pour une release, ajoutez `-Version "v1.0.0"` à la commande. N'utilisez cette option que pour un script dont vous avez vérifié le contenu ; une stratégie de groupe peut aussi empêcher son exécution.

## 5. Fichier .gitignore recommandé
````
# Generated build
dist/

# Temporary files and MOHRadiant's backup / q3map
map_sources/*.bak
map_sources/*.lin
map_sources/*.prt
map_sources/*.srf
map_sources/*autosave*
.DS_Store
Thumbs.db

# Excel
*Releases.xlsx
````

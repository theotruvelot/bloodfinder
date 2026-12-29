# bloodfinder

Un gestionnaire de fichiers au clavier pour macOS, avec un graphe de tes fichiers et un serveur MCP. Tout est écrit en [Blood](https://github.com/anomalyco/blood), sans Swift ni Objective-C.

```sh
./install.sh             # compile, installe dans ~/Applications et ouvre
./install.sh --uninstall # retire l'app ; tes réglages restent
```

Il faut Blood 0.0.25 et un Mac Apple Silicon. Sur un Mac où le projet n'a jamais été compilé, lance d'abord `blood pkg fetch`.

L'app ressemble à une petite machine : des touches en bas, qui se cliquent aussi, un écran noir pour ce que tu regardes, un compteur pour ce qui se passe. Les quatre boutons ronds indiquent la ligne, le tri, la part de fichiers marqués et ce que tu peux annuler ; ils ne se tournent pas. Chaque couleur est un type de fichier.

Au premier lancement, six cartes montrent l'essentiel. macOS demande ensuite l'accès à Documents, Bureau ou Téléchargements la première fois que tu y vas.

**Rien n'est écrasé ni effacé pour de bon.** Un nom déjà pris reste à son fichier, « supprimer » veut dire « mettre à la corbeille », et `u` annule.

## Raccourcis

`?` les montre tous, `:` lance n'importe quelle action par son nom. Après une première touche comme `g`, une aide montre la suite.

| Touches | Effet |
|---|---|
| `h j k l` ou flèches | Dossier parent, bas, haut, entrer |
| `↩` / `Espace` | Ouvrir / voir en grand |
| `g h` `g d` `g t` `g p` | Maison, Documents, Téléchargements, un chemin tapé (Tab complète) |
| `H` `L` | Dossier précédent, suivant |
| `v` / `J K` / `⌘A` | Marquer / étendre / tout marquer |
| `y` `x` `p` | Copier, couper, coller (aussi `⌘C ⌘X ⌘V`, y compris avec le Finder) |
| `d d` / `r` / `n` `N` / `D` | Corbeille / renommer / nouveau fichier, dossier / dupliquer |
| `u` / `⌃R` | Annuler / refaire |
| `f` / `F` / `/` | Chercher un fichier / dans les textes / filtrer le dossier |
| `Tab` | Graphe, et retour à la liste sur le fichier choisi |
| `t` `w` `⌘1…9` | Onglets |
| `a` | Ouvrir avec l'app de ton choix |
| `e` `o` `O` `c` | Éditeur, terminal ici, montrer dans le Finder, copier le chemin |
| `⌘Y` | Voir ce que l'agent propose |

`5j` descend de cinq lignes : les chiffres à gauche de la liste donnent la distance au curseur. En bas de la liste, `j` ou `↓` revient en haut, et l'inverse. La souris marche aussi, mais rien n'en a besoin.

## Ouvrir avec une app

`a` ouvre le fichier, le dossier ou tout ce qui est marqué avec l'app que tu choisis. Celle par défaut et celles qui se disent capables viennent en premier, puis toutes les autres ; tape quelques lettres de son nom. `Tab` vise le dossier où tu es plutôt que ce qui est choisi : pratique pour ouvrir un projet entier dans un éditeur.

`⌘↩` dans cette liste ouvre le fichier et garde l'app pour tous ceux du même type : ensuite, `↩` l'utilise. Refais `⌘↩` sur cette app pour l'oublier. Le choix s'écrit dans les réglages (`app = csv, /Applications/Numbers.app`) et ne vaut que dans bloodfinder : le Finder garde les siens.

Pour une app dont tu te sers souvent, donne-lui sa touche dans les réglages : `bind = P, open_with, PyCharm`.

## Graphe

`Tab` montre le dossier où tu es : un point par fichier, un trait clair entre deux fichiers dont l'un cite l'autre, un carré par dossier. Sont compris les liens Markdown, les `[[notes]]` et les imports relatifs ou par nom de module des langages courants. Les flèches vont au point voisin, `m` suit les liens, `T` cache les traits des dossiers, `+ - 0` zooment. Au-delà de 260 points, le graphe s'arrête et le dit : ouvre un sous-dossier.

## Agent (MCP)

```sh
claude mcp add bloodfinder -- ~/Applications/Bloodfinder.app/Contents/MacOS/bloodfinder mcp
```

| Outil | Effet |
|---|---|
| `list_folder` `find_files` `search_text` `read_file` `graph` | Lire, même quand l'app est fermée |
| `context` | Où tu es, et ce que tu as marqué |
| `show` | Te montrer un fichier dans un nouvel onglet |
| `propose` | Proposer de déplacer, renommer, copier, créer ou mettre à la corbeille |

`propose` ne change rien. L'app affiche un bandeau ; `⌘Y` ouvre la liste des étapes, `Espace` en décoche, `↩` accepte, `Échap` refuse. Après, `u` annule le tout. Sans réponse, la proposition disparaît au bout de quatre minutes.

L'agent reste sous `mcp_root` (ta maison par défaut), même à travers les liens. Les fichiers cachés et la Bibliothèque lui sont interdits. **Ce qu'il lit part chez son fournisseur** : pour limiter ça, mets par exemple `mcp_root = ~/Documents/projets`, ou `mcp = false` pour tout couper.

## Réglages

Dans `~/.config/bloodfinder/bloodfinder.conf`, que `⌘,` ouvre et que `⇧⌘R` recharge. Chaque raccourci y est une ligne `bind = touches, action`. `bind = b, exec, commande` lance une commande dans le dossier, avec les fichiers choisis dans `"$@"`. `bloodfinder check` signale les erreurs ; une ligne fausse n'empêche pas les autres de marcher.

## À savoir

- **`u` n'annule pas** ce que font tes commandes `exec`, ni ce que tu changes dans d'autres apps. L'historique repart de zéro à chaque lancement.
- **Entre deux disques**, déplacer devient copier, puis mettre l'original à la corbeille.
- **Un seul changement à la fois.** `Échap` arrête une copie, dont il ne reste alors rien. L'app refuse de quitter avant la fin.
- **iCloud** : parcourir un dossier ne télécharge rien, donc un fichier resté en ligne n'a pas d'aperçu.
- **Pas de glisser-déposer**, pas d'aperçu des vidéos, pas de saisie en japonais ou en chinois dans les champs.
- **Après une recompilation**, macOS peut redemander l'accès aux dossiers, sauf avec un certificat : `BLOODFINDER_SIGN="…" ./install.sh`.

## Code

| Fichier | Rôle |
|---|---|
| `app.blood` | Ce que fait chaque touche |
| `kit.blood`, `view.blood` | Couleurs, touches, boutons, écrans ; ce qui s'affiche |
| `scene.blood`, `paint.blood` | Description d'une image, son dessin |
| `programs.blood` | Les apps du Mac |
| `ops.blood`, `disk.blood` | Étapes, annulation ; leur exécution sur le disque |
| `tab.blood`, `field.blood`, `names.blood` | Liste, champ de texte, noms et chemins |
| `walk.blood`, `search.blood`, `fuzzy.blood` | Parcours et recherches |
| `links.blood`, `graph.blood`, `atlas.blood` | Liens entre fichiers, placement, lecture |
| `agent.blood`, `tools.blood`, `door.blood` | Ce que l'agent peut demander, serveur MCP, prise vers l'app |
| `config.blood`, `tour.blood` | Réglages, cartes du début |
| `mac.blood`, `window.blood`, `desk.blood`, `main.blood` | Appels à macOS, fenêtre, presse-papiers, boucle |

```sh
blood test
```

L'idée de piloter AppKit depuis Blood, sans code natif, vient de [BloodKit](https://rastreus.com/bloodkit/). Blood est en pré-alpha : `package.blood` fixe la version 0.0.25.

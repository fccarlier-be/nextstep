# Guide d'utilisation de NextStep

NextStep regroupe dans un seul addon tout ce qu'il faut pour monter un personnage sur **WoW Forever** : guide de leveling, équipement, métiers et améliorations de l'interface. Chaque module se coupe dans les options, et rien n'est jamais envoyé hors de ton PC.

## Pour commencer

1. Installe NextStep (tous les dossiers de l'archive : `NextStep`, `NextStep_Alliance`, `NextStep_Horde` et les trois `NextStep_Nav` des chemins à pied) dans `_forever_\Interface\AddOns\`, puis connecte-toi.
2. La **fenêtre du guide** s'ouvre : choisis un guide de départ, ou suis les quêtes proposées près de toi.
3. Le **bouton NextStep** de la minimap ouvre le menu : journal, donjons, équipement, métiers, zones, sacs et banque, horloge, radar, options.
4. Tape **`/ns`** pour la liste des commandes.

## Le guide

| Élément | Ce qu'il fait |
|---|---|
| **Fenêtre du guide** | L'étape en cours, son numéro (« Étape 14 sur 52 », parmi les étapes de ton personnage) et ses objectifs. **Prévision de niveau** : l'étape vers laquelle tu passeras au niveau suivant, d'après l'expérience des quêtes que le guide fait rendre, et le temps qu'il reste à ton rythme de la session ; avant une étape « atteindre le niveau X », NextStep dit si tu es en bonne voie ou combien de barres il te manquera. Les monstres tués en chemin n'y sont pas comptés : tu arrives en général un peu plus haut. Niveau des quêtes en couleur (gris, vert, jaune, orange, rouge), quêtes **élites**, de groupe, de donjon ou de raid signalées, récompense qui améliore ton équipement (« récompense +12 % »). Survol d'une quête : son texte ; clic : le journal de quêtes, ou, si la quête n'est pas encore prise, la flèche et un repère sur la carte vers son donneur. |
| **Modes** | *Strict* (une étape à la fois) ou *Libre* (les objectifs du même endroit, dans n'importe quel ordre ; conseillé en groupe). Bouton en bas de la fenêtre. |
| **Flèche** | En haut de l'écran, vers l'objectif le plus proche, avec la distance. Objectif sur l'autre continent : elle mène au quai du bateau ou du zeppelin à prendre, nommé dans la fenêtre du guide. Un clic dans le journal la tourne vers un donneur de quête ; **clic droit dessus** (ou la ligne « Flèche : … », ou `/ns arrow`) pour la rendre au guide. |
| **Pause** | Bouton pause de la barre de titre du guide (ou `/ns pause`, le menu du bouton NextStep, un raccourci clavier) : plus de flèche, de tracé ni de repères sur les cartes, mais le guide suit toujours ta progression. Même bouton pour reprendre. Un clic sur un donneur de quête montre quand même le chemin jusqu'à lui. |
| **Voyage** | **Bouton des voyages** au bord de la minimap (icône de maître de vol) : la liste des destinations, Kalimdor et les Royaumes de l'Est à part, rangées par zone (villes, points de vol connus ou à découvrir, quais, centre de la zone) ; clic droit dessus pour annuler, glisser pour le déplacer. Ou **Ctrl+clic** sur la carte du monde (ou `/ns voyage`, ou le menu du bouton NextStep) : NextStep calcule le trajet le plus rapide (marche, vols, bateaux, zeppelins, tram, portails) et t'y guide étape par étape, avec la flèche, le tracé sur les cartes (vols en bleu) et la liste des étapes dans la fenêtre du guide. Le guide attend ton arrivée, puis reprend. Un vol n'arrive qu'à un point de vol que tu connais ; un point inconnu peut servir de départ (il suffit de parler au maître de vol), et ceux à découvrir en chemin sont signalés. Ouvre une fois la carte d'un maître de vol pour que NextStep apprenne tes points connus. Clic sur le titre du voyage (ou clic droit sur la flèche, `/ns voyage stop`) pour l'annuler. |
| **Vol** | Pendant un vol, le temps restant s'affiche en haut de l'écran ; NextStep retient la vraie durée de chaque vol pour les suivants. |
| **Carte et minimap** | Tous les points de l'étape ; la cible en doré. Un trait doré montre le **chemin à pied** jusqu'à la cible (par les routes, les cols et les portes des villes). La flèche, elle, vise l'objectif tout droit ; une option la fait suivre le chemin. |
| **Sur ta route** | Les quêtes que le guide prévoit plus loin et que tu peux prendre ou rendre tout de suite : PNJ tout proche, ou sur ton chemin vers l'objectif en cours (30 secondes de marche en plus au plus, réglable dans les options du guide). Chacune dit l'étape où le guide la prévoit et le détour. |
| **Ignorer** | Clic droit sur une ligne : ignorer cet objectif, ignorer toute la quête (dans tous les guides), ou la marquer faite. « N quêtes ignorées » en bas de la fenêtre pour les reprendre. **Passer l'étape** laisse de côté toute l'étape ; **Étape faite** coche ce que le guide ne voit pas (parler à, visiter) et passe à la suite. Un clic de trop ? La flèche **←** de la barre de titre (**Étape précédente**) annule le dernier « Passer l'étape » ou « Étape faite » et vous ramène à cette étape (jusqu'à cinq retours). |
| **Détours** | Tu peux faire les quêtes dans un autre ordre : le guide se recale tout seul. Une quête abandonnée est signalée (clic pour la reprendre). |
| **Guides annexes** | Quêtes de classe, guides de métier, de réputation ou de collection : ton guide de leveling est gardé, « Reprendre : … » y revient d'un clic. |
| **Sorts à apprendre** | Les sorts de ton maître de classe et leur coût ; en ville, près de ton maître, un clic t'y mène. La liste lue chez le maître est retenue. |
| **Célébration** | À chaque niveau : nouveaux sorts, quête de classe qui s'ouvre, suite conseillée. |
| **Sans guide suivi** | Les 5 quêtes à prendre les plus proches, pour ta faction, ta race, ta classe et ton niveau. |

## Le journal (`/ns journal`)

| Onglet | Contenu |
|---|---|
| **Routes** | Tous les guides de ton personnage par catégorie, « Choisis ton chemin » en tête, avancement, détail, bouton pour suivre. **Recommencer** remet le guide à zéro pour revoir toutes ses étapes (les quêtes déjà rendues restent faites) ; **Abandonner** arrête de le suivre en gardant l'avancement. Les deux demandent un second clic pour confirmer. |
| **Sorts de classe** | Ce que ton maître a maintenant et à chaque niveau à venir, avec le prix. |
| **Zones** | Les zones de ton niveau en tête, avec leurs quêtes à prendre (clic : flèche vers le donneur), leurs guides et leurs donjons. |
| **Donjons** (`/ns dungeons`) | Pour chaque donjon : les quêtes à prendre avant d'y aller, les étapes de leur suite de quêtes avec le donneur et sa zone, le butin des boss avec le gain pour ta spécialisation. |
| **Équipement** | Prochains jalons (sorts, quêtes de classe, sacs, monture) et équipement à ne pas rater d'ici cinq niveaux, avec sa provenance. |
| **Métiers** | Tes métiers et leur rang, la maîtrise suivante, les routes de métier à suivre, et un conseiller de paires de métiers (objectif leveling, or ou fin de jeu). |

## Équipement

- **Infobulles** : « NextStep (Armes) : +12 % » face à ce que tu portes, ou la raison si l'objet ne te convient pas.
- **Récompenses de quête** : la récompense conseillée est encadrée, avec la raison (amélioration, sinon celle qui se vend le mieux). Jamais choisie à ta place.
- **Alerte** : quand une amélioration arrive dans tes sacs, un encart s'affiche (jamais en combat) ; clic pour l'équiper, clic droit pour fermer.
- **Bateaux, zeppelins et tram** : près d'un quai, un encart en haut de l'écran dit dans combien de temps part le prochain bateau, zeppelin ou tram de Forgefer. NextStep connaît le trajet de chaque transport et apprend où il en est en te voyant à bord : une traversée suffit pour connaître ses départs à toutes ses escales (le bateau de Menethil passe par Austrivage avant Auberdine), et partage ces horaires avec ton groupe et ta guilde s'ils ont l'addon. Horaire « inconnu » tant que personne ne l'a pris depuis un jour. `/ns transports` montre ce que la détection a vu.
- **Munitions (chasseur)** : quand tes flèches ou tes balles passent sous 200 (réglable), une alerte au milieu de l'écran indique le vendeur le plus proche et la munition à acheter ; clic pour y pointer la flèche. NextStep apprend ce que vend chaque marchand que tu ouvres : un vendeur pas encore vu est marqué « à confirmer ».
- **Spécialisation** : déduite de tes talents, ou choisie dans les options. `/ns gear` la montre, `/ns gear <lien>` compare un objet.

## Interface

| Module | Ce qu'il fait |
|---|---|
| **Minimap** | Carrée, zoom à la molette, icône jour / nuit dans le coin. |
| **Bouton NextStep** | Un seul bouton pour tout NextStep et les paramètres de chaque addon ; les boutons des autres addons sont masqués. Clic droit : options ; clic milieu : radar. |
| **Radar de récolte** | La minimap en grand et en transparence autour de toi (`/ns radar`, Échap ou la croix pour fermer). |
| **Points de récolte** | Chaque herbe, filon et coffre récoltés sont retenus et affichés sur la minimap et la carte. |
| **Carte sans brouillard** | Les zones inexplorées de la carte du monde, plus sombres. |
| **Niveau des zones** | La tranche de niveaux des zones sur la carte du monde. |
| **Carte des donjons** | En donjon, la carte du monde (M) s'ouvre sur la carte du donjon : boss (grisés une fois tués), boss rares, PNJ de quêtes, entrée et passages d'un étage à l'autre. Les membres du groupe n'y apparaissent pas : en donjon, le jeu ne donne leur position à aucun addon. Clic sur un boss : le donjon dans le journal. Bouton en haut à droite pour revenir à la carte du monde. Les cartes des donjons de Forever viennent de DungeonJournal, qui doit être installé (sa propre carte sur la carte du monde est à couper). |
| **Valeurs de vie** | Vie et ressources en chiffres sur les cadres d'unité, vie sous les barres de nom. |
| **Sacs et banque** | Améliorations et camelote marquées dans les sacs, places libres ; sacs et banque de tous tes personnages dans les infobulles et consultables de partout (`/ns bank`). |
| **Rachats à l'hôtel des ventes** | À l'hôtel des ventes, une fenêtre repère les objets habituellement chers dont le prix vient d'être cassé, et dit combien coûte le rachat et ce qu'il rapporte (voir plus bas). |
| **Camelote** | Les objets gris sont vendus à l'ouverture d'un marchand (Maj pour ne rien vendre ; `/ns keep <objet>` pour une exception). |
| **Objets de quête** | Marqués dans les sacs, avec la quête dans leur infobulle. |
| **Annonces au groupe** | En groupe, « NextStep : [Quête] est prête à rendre » dans le chat du groupe dès que vous terminez les objectifs d'une quête, et « NextStep : [Quête] - Guerrier tué : 8/8 » à chaque objectif terminé (désactivable dans les options). |
| **Fenêtres déplaçables** | Les fenêtres de Blizzard se déplacent en les faisant glisser ; Alt + clic droit les remet en place. |
| **Horloge** | Clic droit sur l'horloge de la minimap (ou `/ns clock`) : alarmes, minuteurs, chronomètre. |

## Hôtel des ventes : rachats

Il faut **Auctionator**, et un scan de l'hôtel des ventes avec lui (le prix habituel de chaque objet vient de son historique). À l'ouverture de l'hôtel des ventes, la fenêtre **Rachats à l'hôtel des ventes** s'affiche à droite.

1. Cliquez sur **Analyser** : NextStep prend les objets dont le dernier prix est tombé bien en dessous du prix habituel, puis vérifie les annonces de chacun (une quarantaine de recherches, quelques secondes chacune). Sous le bouton, le bilan dit combien d'objets n'avaient plus rien sous le prix cible (souvent déjà rachetés depuis le dernier scan d'Auctionator), plus aucune annonce, ou n'ont pas répondu ; `/ns hv` en donne le détail dans le chat. L'analyse se met en pause quand vous ouvrez un objet (achat ou vente) et reprend quand vous revenez à la liste.
2. La liste montre les meilleures occasions : unités sous le **prix cible**, coût du rachat, **prix de revente conseillé**, nombre d'annonces, **liquidité** et **bénéfice** (après la commission de 5 % et le dépôt de 24 h). En vert : vous pouvez vous le payer ; en orange : pas assez d'argent.
3. Survolez une ligne : chaque annonce sous le prix cible (l'hôtel des ventes de Forever ne donne pas le nom des vendeurs : de gros lots au même prix signalent un vendeur de masse), le dépôt, le détail de la liquidité, et si le rachat est total ou partiel avec l'argent que vous avez sur vous.
4. Cliquez sur une ligne : l'objet s'ouvre dans l'hôtel des ventes et le chat rappelle combien en acheter et à quel prix au plus. **C'est vous qui achetez** : NextStep n'achète jamais rien. Vérifiez les prix avant de valider.

Options : prix habituel minimum (50 pa), baisse minimale (35 %), marge minimale par unité (15 %), or à toujours garder sur vous.

À savoir : la liquidité est une estimation (présence de l'objet en vente et volume habituel ; Auctionator ne relève pas les ventes). Un autre vendeur peut casser le prix après votre rachat, et sur un serveur peu peuplé la revente peut prendre du temps.

## Commandes

| Commande | Effet |
|---|---|
| `/ns` | Liste des commandes |
| `/ns guide` | Affiche ou cache le guide ; `list`, `start`, `stop`, `reset`, `skip`, `done`, `back` (étape précédente), `mode` |
| `/ns journal`, `/ns spells`, `/ns dungeons` | Journal, sorts de classe, donjons |
| `/ns arrow` | Affiche ou cache la flèche (ou la rend au guide) |
| `/ns voyage` (ou `/ns trip`) | Choisir une destination sur la carte du monde (Ctrl+clic) ; `/ns voyage stop` annule le voyage |
| `/ns pause` | Met le guide en pause (ni flèche, ni tracé, ni repères) ou le reprend |
| `/ns gear [lien]` | Spécialisation et poids utilisés, ou comparaison d'un objet |
| `/ns bank` | Sacs et banque de tous tes personnages |
| `/ns ammo` | Munitions restantes et vendeur le plus proche (chasseur) |
| `/ns errors` | Erreurs Lua de NextStep relevées (`/ns errors clear` les efface) : utile pour signaler un problème |
| `/ns transports` | État de la détection des bateaux et du tram (diagnostic) |
| `/ns clock`, `/ns timer <minutes> [nom]`, `/ns alarm <hh:mm> [nom]` | Horloge, minuteur, alarme |
| `/ns radar` | Radar de récolte |
| `/ns keep <objet>` | Objet gris à ne jamais vendre |
| `/ns hv` | Détail de la dernière analyse des rachats à l'hôtel des ventes |
| `/ns options`, `/ns modules`, `/ns enable <module>`, `/ns disable <module>` | Options et modules |
| `/ns debug` | Informations pour signaler un problème |

## Signaler un problème

Tape `/ns debug` à l'endroit du problème et envoie le résultat (avec une capture d'écran si possible) dans un ticket sur [GitHub](https://github.com/fccarlier-be/nextstep/issues) ou en commentaire sur CurseForge.

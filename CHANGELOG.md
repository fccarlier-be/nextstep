# Changelog

Toutes les modifications notables de NextStep sont consignées ici.

Le format suit [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/), et le projet respecte le [versionnage sémantique](https://semver.org/lang/fr/).

## [Non publié]

### Ajouté
- **Rachats à l'hôtel des ventes** (nouveau module, activé par défaut) : à l'hôtel des ventes, une fenêtre repère les objets habituellement chers dont le prix vient d'être cassé par quelques vendeurs, d'après l'historique de prix d'Auctionator, puis vérifie leurs annonces en direct. Pour chacun : annonces (Forever ne nomme pas les vendeurs), coût du rachat de tout ce qui est sous le prix cible, prix de revente conseillé, bénéfice après la commission de 5 % et le dépôt, indice de liquidité. L'argent sur vous (moins une réserve réglable) décide d'un rachat total ou partiel et du classement. Un clic ouvre l'objet dans l'hôtel des ventes : c'est vous qui achetez, l'addon n'achète jamais. Bilan de chaque objet vérifié sous le bouton Analyser, détail par `/ns hv`. L'analyse se met en pause tant que l'hôtel des ventes affiche les annonces d'un objet : ses recherches vidaient la liste du jeu, d'où une erreur Lua au survol (« rowData (a nil value) »). Il faut Auctionator et relancer le jeu (nouveaux fichiers, `/reload` ne suffit pas).

## [0.7.2] - 2026-12-05

### Corrigé
- **Objectifs visés avant d'avoir pris la quête** : la flèche et les repères pouvaient envoyer vers les monstres ou les objets d'une quête pas encore acceptée, surtout en mode libre, qui regarde aussi les étapes suivantes au même endroit (Mont Hyjal). Ils attendent maintenant que la quête soit dans le journal : la flèche mène d'abord au donneur.
- **Maître de vol** : le guide constate maintenant le vol pris vers le point de vol prévu dès qu'on le choisit sur la carte des vols, sans attendre l'arrivée. L'arrivée n'était reconnue qu'au nom de la région, absent des guides pour Hurlevent, si bien que les étapes « Prendre le vol pour Hurlevent » restaient ouvertes. Un point de vol appris (avec identifiant) est aussi constaté dès l'ouverture de la carte des vols, au lieu d'attendre le prochain événement du jeu.
- **Diagnostic** (`/nsdiag`) : relevé automatique chez le maître de vol (carte des vols, états des points, vol choisi, message « nouveau trajet », noms de zone à l'atterrissage), rapport « Maître de vol » de `Tools/diagnostic/report.ps1`.

## [0.7.1] - 2026-12-03

### Ajouté
- **Guide sur mesure « Ilhron : du 57 au 60, en solo »** (Montée de niveau › Sur mesure, chasseur de l'Alliance) : le même trajet que le guide du 56 au 60, sans les quêtes de groupe. Sont retirées la suite du Héros déchu, les quêtes où il faut tuer un élite, celles que Polestar réserve aux groupes, et les quêtes ignorées en jeu. L'outil `Tools/custom/compose.lua` gagne pour cela les options `solo` et `honorIgnored`. Il faut relancer le jeu (un nouveau fichier de données, `/reload` ne suffit pas).

## [0.7.0] - 2026-12-03

### Ajouté
- **Guide sur mesure « Ilhron : du 56 au 60, sans butin incertain »** (Montée de niveau › Sur mesure, chasseur de l'Alliance) : Steppes ardentes, Maleterres de l'Ouest, Berceau-de-l'Hiver, Mont Hyjal et Silithus, enchaînés par vols et bateaux, sans aucune quête dont un objectif dépend d'un butin à taux inférieur à 100 % ou inconnu. Généré par `Tools/custom/compose.lua` depuis une recette ; le rapport `docs/reports/guide-ilhron-56-60.md` détaille les quêtes retirées et le bilan d'expérience. Il faut relancer le jeu (un nouveau fichier de données, `/reload` ne suffit pas).
- **Numéro de l'étape** dans la fenêtre du guide : « Étape 14 sur 52 », compté parmi les étapes de ton personnage (faction, race, classe), sans les étapes en chemin.
- **Prévision de niveau** dans la fenêtre du guide : « Niveau 34 vers l'étape 18 · environ 25 min à ton rythme », d'après l'expérience des quêtes que le guide fait rendre (forever-db, réduite comme dans le jeu pour les quêtes trop basses) et l'expérience par heure de la session. Avant une étape « atteindre le niveau X » : en bonne voie, ou le nombre de barres qui manqueront.

### Modifié
- **Guides de Polestar 0.4.3.1** (26 novembre) : corrections des guides (Riverglades, Mont Hyjal, Shen'dralas, Ashenvale, Silverpine, Alterac, Strangleronce…), 7 217 étapes. Le guide de la Cité engloutie (Alliance) n'existe plus chez Polestar. Les guides hors montée de niveau arrivent maintenant avec leurs étapes en texte de code, que l'import lit à part.
- **Traits raciaux de l'équipement** : valeurs de Forever, lues par Polestar dans les sorts du client (Esprit humain +10 %, Endurance des taurens +5 % d'Endurance, Esprit vif des gnomes +5 % d'Intelligence pour les mages, prêtres et démonistes) au lieu de celles de ForeverLevelingBiS.
- **Provenance de l'équipement** : quêtes et objets d'après le Codex de Polestar. Polestar ne livre plus le butin des boss ni les objets fabriqués de ForeverLevelingBiS : NextStep les garde, repris de Polestar 0.4.2.2.
- **« Ici aussi » devient « Sur ta route »** : en plus des PNJ tout proches, les quêtes que le guide prévoit plus loin et dont le PNJ est sur le chemin de l'objectif en cours (au plus 30 secondes de marche en plus, réglable de 0 à 120 dans les options du guide). Chacune dit l'étape où le guide la prévoit et le détour. Aussi les monstres à tuer (ou à qui prendre un objet) pour une quête déjà dans ton journal, quand le guide les prévoit plus loin et que leur zone est tout près (80 mètres) ou sur ton chemin.
- **Carte des donjons** : en donjon, la carte du monde s'ouvre sur la carte du donjon, avec les boss (grisés une fois tués, reconnus par leur numéro de rencontre dans toutes les langues), les boss rares, les PNJ de quêtes, l'entrée et les passages d'un étage à l'autre. Un clic sur un boss ouvre le donjon dans le journal ; un bouton ramène à la carte du monde. Les donjons propres à Forever, et les étages dont le jeu n'a pas la carte, s'affichent sur un panneau avec les cartes de DungeonJournal (installé), en créditant leurs auteurs. Trois options : ouverture automatique, boss rares, PNJ de quêtes.
- Données de la carte des donjons, reprises de DungeonJournal 2.1.7 (Exehn) : 34 ailes de donjon, leurs étages, entrées, passages, 251 positions de boss, dont les boss rares, et leurs numéros de rencontre. Les cartes des donjons de Forever restent dans le dossier de DungeonJournal, lues s'il est installé ; celles de Blackmaw Hold et d'Atal'Byzal sont de Santiago Reyes.
- Addon de diagnostic : `/nsdiag donjon` relève, en groupe dans un donjon, les cartes du client, les positions du joueur et du groupe et les membres dessinés sur la carte du monde ; chaque combat de boss est noté avec son numéro de rencontre et la position du joueur. Il relève aussi les indices qui pourraient placer le groupe à peu près (sous-zone, direction, vitesse, distance et cible de chaque membre) et note chaque changement de sous-zone.

### Corrigé
- **Vendeur de munitions de l'autre faction** : l'alerte des munitions pouvait envoyer un chasseur de l'Alliance chez Netali Proudwind, à Thunder Bluff. forever-db ne donne pas sa faction ; l'import la déduit maintenant des PNJ qui l'entourent (que de la Horde, ou que de l'Alliance), au lieu de la croire neutre.
- **Erreur « GetAuraDataByIndex() […] tainted by 'NextStep_Alliance' »** au chargement : les données de faction ne sont plus chargées par l'addon (`LoadAddOn`), ce qui souillait le mode Édition et le suivi d'objectifs de Blizzard. Le client charge maintenant NextStep_Alliance et NextStep_Horde au démarrage, et celui de l'autre faction s'arrête aussitôt. Autre cause de la même erreur, revenue à un passage de niveau : la taille de la minimap passait par la méthode `SetScale` de `MinimapCluster`, que le mode Édition remplace par son propre code (qui relance le suivi d'objectifs). NextStep règle maintenant l'échelle par la méthode d'origine du client, et ne touche plus à la taille à 100 %, ce qui laisse celle réglée dans le mode Édition.
- **Ouverture de la carte du monde sans souillure** : le clic sur un donneur de quête et le choix d'une destination de voyage ouvraient la carte par `OpenWorldMap` et `ToggleWorldMap`, qui souillent la carte et, par elle, le mode Édition et le suivi d'objectifs (même erreur sur les auras). NextStep passe maintenant par `C_Map.OpenWorldMap`, comme Polestar, et n'ouvre jamais la carte en combat.

### Documentation
- Conception de la **carte des donjons** : en donjon, la carte du monde montre la carte du donjon avec les boss, les quêtes et les boss rares. Le diagnostic en donjon (Zul'Farrak) a montré que le jeu ne donne aucune position en instance, même pas celle du joueur : les membres du groupe ne peuvent y figurer, ni par le jeu ni par un addon.

## [0.6.1] - 2026-11-25

### Ajouté
- **Bouton des voyages** au bord de la minimap : la liste des destinations, Kalimdor et les Royaumes de l'Est à part, rangées par zone (villes, points de vol connus ou à découvrir, quais, centre de la zone). Clic droit pour annuler le voyage, glisser pour déplacer le bouton ; une option le masque.

## [0.6.0] - 2026-11-25

### Ajouté
- **Voyages** : Ctrl+clic sur la carte du monde (ou `/ns voyage`, ou le menu du bouton NextStep) pour choisir une destination. NextStep calcule le trajet le plus rapide (marche, vols, bateaux, zeppelins, tram, portails) et y guide étape par étape : flèche, tracé sur les cartes (vols en bleu), étapes dans la fenêtre du guide. Le guide attend l'arrivée, puis reprend. Les vols n'arrivent qu'aux points de vol connus du personnage ; un point inconnu peut servir de départ, et ceux à découvrir en chemin sont signalés.
- **Durée des vols** : pendant un vol, le temps restant s'affiche en haut de l'écran. La vraie durée de chaque vol est retenue pour les suivants.

## [0.5.2] - 2026-11-25

### Modifié
- La flèche vise de nouveau l'objectif tout droit, au lieu de suivre le tracé du chemin à pied (qui reste sur les cartes). Option « La flèche suit le chemin à pied » pour retrouver l'ancien comportement.

## [0.5.1] - 2026-11-25

### Ajouté
- **Pause du guide** : bouton pause dans la barre de titre du guide, `/ns pause`, entrée du menu du bouton NextStep et raccourci clavier. Plus de flèche, de tracé ni de repères sur les cartes tant que la pause dure ; le guide suit toujours ta progression. Un clic sur un donneur de quête montre quand même le chemin jusqu'à lui.

### Corrigé
- Les repères des cartes suivent aussitôt un lieu choisi (clic sur un donneur) et le retour au guide.

## [0.5.0] - 2026-11-25

### Ajouté
- **Chemins à pied** : un trait doré sur la minimap et la carte du monde montre le vrai chemin jusqu'à la cible (routes, cols, portes des villes), et la flèche le suit, avec la distance à parcourir. Calculateur et cartes de marche de Polestar, issus de Shortest Path Forever de Cillian Berragan. Option « Tracer le chemin à pied sur les cartes ».
- Trois addons chargés à la demande : NextStep - Nav et ses cartes des Royaumes de l'Est et de Kalimdor. L'archive passe d'environ 14 à 85 Mo.

## [0.4.5] - 2026-11-24

### Corrigé
- Annonces au groupe : plus d'erreur Lua « SendChatMessage(): Invalid escape code in chat message ». Le texte des objectifs est nettoyé des codes de couleur et d'accord que le serveur refuse ; un lien de quête mal formé est remplacé par le titre entre guillemets ; une ligne refusée par le jeu n'affiche plus jamais d'erreur.

## [0.4.4] - 2026-11-24

### Modifié
- Ombre autour des fenêtres encore affinée (2 pixels, un peu plus légère).

## [0.4.3] - 2026-11-24

### Modifié
- Ombre autour des fenêtres deux fois plus fine (3 pixels au lieu de 6).

## [0.4.2] - 2026-11-24

### Modifié
- Fenêtre du guide allégée : bordure deux fois plus fine ; la note de l'étape tient sur deux lignes (le texte entier au survol, dépliée d'un clic) ; « Ensuite », détours, sorts à apprendre, métier, récolte et quêtes ignorées deviennent une rangée de petites icônes avec leur nombre (le détail au survol, le clic garde son action).

## [0.4.1] - 2026-11-24

### Corrigé
- Journal : les illustrations des cartes s'affichent (elles restaient vertes : le jeu ne lisait pas leur format, elles passent en TGA). Une image introuvable laisse un fond sombre au lieu d'un carré vert.
- Titres dans la police dorée habituelle du jeu, en plus grand (la police décorative de la v0.4.0 rendait mal et le titre du journal passait sous les onglets).
- La dernière carte de la liste ne déborde plus sous la fenêtre.

## [0.4.0] - 2026-11-24

### Modifié
- **Nouvel habillage** des fenêtres, dans l'esprit du Journal des donjons : fond de pierre sombre, bordure dorée ornée avec des coins à rivet, titres dans la police des titres de quête, bouton de fermeture rond, boutons plus en relief.
- **Journal des guides illustré** : chaque guide est une carte avec une peinture de sa zone (ou de sa catégorie), son titre, ses niveaux, une coche verte quand il est fini et sa barre d'avancement. Le détail du guide choisi s'ouvre sur un grand bandeau illustré. 60 illustrations peintes pour l'addon.

> Relancez complètement le jeu après la mise à jour : un `/reload` ne charge pas les nouvelles images.

## [0.3.3] - 2026-11-23

### Ajouté
- Annonce au groupe : chaque objectif terminé d'une quête est annoncé aussi (« NextStep : [Quête] - Guerrier tué : 8/8 »). Le dernier objectif ne donne que « prête à rendre ». Désactivable dans les options du module.

## [0.3.2] - 2026-11-23

### Ajouté
- **Annonce au groupe** : en groupe, quand vous terminez les objectifs d'une quête, « NextStep : [Quête] est prête à rendre » part dans le chat du groupe (ou du raid), avec le lien de la quête. Rien à la connexion ni au `/reload`. Module désactivable dans les options.

### Modifié
- Guides mis à jour vers **Polestar 0.4.2.2** (Hinterlands et Teldrassil côté Alliance, Strangleronce, Féralas et Tanaris côté Horde). Les nouvelles notes Alliance sont traduites.

### Corrigé
- Fenêtre du guide : la ligne « Accepter » d'une quête est maintenant cliquable aussi : la flèche se tourne vers le donneur et un repère apparaît sur la carte (avant, rien ne se passait).

## [0.3.1] - 2026-11-22

### Ajouté
- Fenêtre du guide : un clic sur un objectif dont la quête **n'est pas encore prise** (« Ramasser Clé primitive » avant d'avoir accepté « Où est la clé ? ») tourne la flèche vers son donneur, pose un repère sur la carte du monde et l'ouvre sur sa zone. L'infobulle le signale. Le donneur vient de l'étape du guide qui accepte la quête, sinon des données de quêtes (forever-db). Clic droit sur la flèche pour revenir au guide.

## [0.3.0] - 2026-11-22

### Modifié
- **Guides mis à jour vers Polestar 0.4.2.1** (au lieu de 0.3.7.2) : routes de 1 à 60 revues zone par zone pour les deux factions (moins d'allers-retours, quêtes rendues là où la route passe, entraînement de classe sur des arrêts déjà prévus), Riverglades et Shen'dralas dans la route vers 60, Mont Hyjal dans la route de 50-60. 266 guides. Toutes les nouvelles notes Alliance et communes sont traduites (920 paragraphes).
- Le guide comprend le **format 11** de Polestar : étapes « en vol » ou « à pied » selon que vous connaissez le point de vol, objectifs au choix (une quête parmi deux), réputation avec un nombre de points, objectifs à moitié, achats à l'hôtel des ventes dans les guides de métiers.

### Corrigé
- Relevé des erreurs : les erreurs d'autres addons (DropAtlas, Auctionator…) n'y sont plus notées. Le relevé figurait lui-même dans leur pile d'appels, ce qui les faisait passer pour des erreurs de NextStep.

## [0.2.4] - 2026-11-15

### Ajouté
- **Relevé des erreurs Lua** : chaque erreur venue de NextStep (et chaque action bloquée « Interface action failed because of an AddOn ») est notée dans le fichier de sauvegarde, avec sa pile d'appels, son nombre d'occurrences et la version. `/ns errors` les liste, `/ns errors clear` les efface. L'affichage des erreurs par le jeu ne change pas ; les erreurs des autres addons ne sont pas notées.

## [0.2.3] - 2026-11-15

### Modifié
- **Guides mis à jour vers Polestar 0.3.7.2** : Loch Modan (le défi du chasseur revient voir Daryl avant les crocilisques, le minuteur ne s'épuise plus), Orneval (le tome de Mel'Thandris lu à la visite suivante), sac de couchage douillet (entrée dans les Serres-Rocheuses par le nord), quêtes de classe des druides célestes sur la route de leveling, Un'Goro pour les mages, Bois de la Pénombre : le tube en bronze s'achète à l'hôtel des ventes de Hurlevent ou chez Gearcutter Cogspinner à Forgefer (la correction propre à NextStep vers Neal Allen est retirée).

## [0.2.2] - 2026-11-11

### Corrigé
- Horaires des transports : un trajet en **tram** (ou en bateau) n'était pas appris quand on descendait en marchant dès l'arrêt. Le départ est maintenant retenu après 8 secondes à bord, sans attendre l'arrivée. Chaque escale a son propre point d'accostage : les deux bateaux de Menethil (Auberdine et Theramore) et les plateformes des tours de zeppelins ne peuvent plus être confondus.

## [0.2.1] - 2026-11-11

### Ajouté
- Journal des guides : boutons **Recommencer** et **Abandonner** dans le détail d'un guide, confirmés d'un second clic. Recommencer efface l'avancement retenu par NextStep (étapes passées, cochées, guide terminé) pour revoir tout le guide, y compris les quêtes ajoutées par une mise à jour ; les quêtes déjà rendues, lues dans le jeu, restent faites et leurs étapes se revalident d'elles-mêmes. Abandonner arrête de suivre le guide en gardant son avancement ; un guide annexe rend la main au guide de leveling interrompu.

### Modifié
- Traduction française des dernières notes Alliance et communes restées en anglais (guides de classe, de réputation et de leveling : 61 paragraphes). Seuls les guides propres à la Horde gardent de l'anglais.

## [0.2.0] - 2026-11-11

### Corrigé
- Guide : une étape qui dépend de plusieurs quêtes de groupe pose bien la question pour chacune, l'une après l'autre (elle redemandait sans fin la première, par exemple dans le guide de Strangleronce 40-50).
- Guide : une quête dont les objectifs ne sont pas remplis n'est plus proposée au rendu comme si elle était finie. La ligne dit ce qui manque (« Rendre Feu interdit (terminez d'abord : Silex brut : 0/9) »), par exemple quand le ramassage prévu lors d'un passage précédent a été oublié.
- **Horaires des bateaux faux** : ils reposaient sur des durées de Classic. Sur Forever, le bateau de Menethil fait escale à Austrivage avant Auberdine (tour de 8 min, pas 5). Les horaires suivent désormais le tour réel de chaque transport, relevé par NauticusClassicResurrected : durée, ordre des escales, heure d'arrivée et de départ à chaque quai. Un seul départ vu donne l'heure exacte à toutes les escales, et l'encart dit quand le bateau est déjà à quai (« Bateau pour Austrivage puis Auberdine : à quai, départ dans 0:20 »). Les quais sont placés là où le bateau accoste (celui du port de Hurlevent était à plus de 300 m, d'où une traversée non reconnue). Les horaires partagés suivent un nouveau format, que les versions précédentes ignorent.

### Ajouté
- Horaires des transports : **tram de Forgefer**, **partage** des horaires avec le groupe et la guilde, durée exacte du tour de chaque liaison classique (reprise de NauticusClassic) : une seule traversée suffit pour une heure exacte. Nouvelles liaisons Rut'theran–Auberdine, Pennelune, Fossoyeuse–Grom'gol. `/ns transports` pour voir ce que la détection a vu.
- Module **Horaires des bateaux et zeppelins** : près d'un quai, un encart dit dans combien de temps part le prochain bateau ou zeppelin (« Bateau pour Theramore : départ dans 2:40 »). Les horaires s'apprennent en prenant ces transports (traversée, escale, tour complet), par royaume et pour tous vos personnages ; le port de Hurlevent est compris. Pas encore le tram de Forgefer.
- Traduction française de tous les guides Alliance et communs restés en anglais : réputations, classes, exploration, métiers, objets à collectionner, héritage (884 notes). Seuls les guides propres à la Horde gardent de l'anglais.
- Traduction française des 33 notes des guides « Divers » (Sac de couchage douillet, livres de Mages…), restées en anglais.
- Guide : **trajet vers l'autre continent**. Quand l'objectif est sur l'autre continent, la fenêtre du guide indique le bateau ou le zeppelin à prendre (« Autre continent : prenez le bateau de Menethil pour Theramore. »), choisi pour marcher le moins possible, et la flèche mène au quai de départ. Loin du quai, elle dit de le rejoindre d'abord (« rejoignez Menethil (en vol si vous connaissez le trajet), puis… ») ; le bateau du port de Hurlevent pour Auberdine, ajouté par Forever, est pris en compte.
- Guide : **retour à l'étape précédente** après un clic de trop. La flèche ← de la barre de titre (ou `/ns guide back`) annule le dernier « Passer l'étape » ou « Étape faite », jusqu'à cinq fois, et rouvre aussi les étapes qui avaient été passées à sa suite.
- **Guides mis à jour vers Polestar 0.3.6** : tous les parcours de leveling revus de bout en bout, 40-60 retravaillé pour les deux factions (plus de quêtes sur la route, moins de montée de niveau à faire), corrections des Paluns (« Cette terre était la leur » après Nek'rosh, plans d'attaque, druides fous facultatifs). Les 290 nouvelles notes des guides de leveling Alliance sont traduites ; quelques notes des guides de classe et de réputation restent en anglais.
- **Guides mis à jour vers Polestar 0.3.5** (au lieu de 0.3.0) : 260 guides, parcours de leveling revus d'après les retours des joueurs. Le guide d'Orneval s'arrête désormais avant les Paluns, qui ont leur propre guide (niveaux 27-30) ; « Les lingots de sancteforge », que Glorin Steelbrow ne propose pas, ne sont plus demandés ; « Proche de la famille » suit « Rapporter la statuette ». Les 752 nouvelles notes des guides de leveling Alliance sont traduites en français.
- Module **Munitions du chasseur** : alerte au milieu de l'écran quand les flèches ou les balles passent sous un seuil (200 par défaut), avec le **vendeur le plus proche** (zone, distance) et la munition à acheter pour votre niveau ; un clic pointe la flèche du guide vers lui. Vendeurs repérés dans forever-db puis appris à chaque ouverture d'un marchand. `/ns ammo`.
- Fenêtre du guide retravaillée : chaque objectif dans sa **carte** avec un liseré coloré (doré à faire, vert fait, orange bloqué) et une **barre d'avancement** pour les objectifs chiffrés (« 10/12 tués ») ; la note de l'étape dans un encadré parchemin ; « En chemin » souligné ; les trois boutons du bas de même largeur et alignés.
- **Interface plus soignée** : fenêtres avec relief (reflet, ombre portée, coins dorés), liseré doré qui s'estompe sous les barres de titre, boutons qui s'allument au survol et s'enfoncent au clic. Fenêtre du guide : titre de l'étape sur un bandeau doré, une icône par type d'objectif (accepter, rendre, tuer, ramasser, parler, acheter, aller…), coche quand c'est fait, surlignage des lignes cliquables.
- Fonctions complétées : **bonus « Équipé : »** comptés dans le score d'équipement ; **donneurs du mode conseil** sur la carte et la minimap ; **où farmer** selon votre compétence (onglet Métiers), ressources de chaque zone (onglet Zones) et « Ici, à récolter » dans le guide ; **taille de la minimap** et retour automatique au zoom large ; menu du bouton NextStep rangé par lettres au-delà de 15 addons, boutons à garder visibles, option pour cacher le bouton NextStep et le compartiment d'addons de Blizzard, respect des addons qui regroupent déjà les boutons.
- Fenêtre du guide : **clic droit sur une ligne** pour ignorer cet objectif, ignorer toute la quête (toutes ses lignes, dans tous les guides) ou la marquer faite ; une ligne « N quêtes ignorées » permet de les reprendre. Les boutons s'appellent désormais **« Passer l'étape »** et **« Étape faite »**, et expliquent leur effet au survol.
- **Nouvelle flèche** du guide, dorée au contour sombre, teintée selon la direction. Réglages ajoutés : objectif du conseiller de métiers, ouverture de l'horloge, remise à zéro des exceptions de la camelote. **Guide d'utilisation** en français (`docs/USER_GUIDE.md`).
- **Mode conseil** : sans guide suivi, la fenêtre du guide propose les 5 quêtes à prendre les plus proches (pour votre faction, race, classe et niveau, prérequis faits), un clic pointe la flèche vers le donneur. Nouvel onglet **Zones** du journal : les zones de votre niveau en tête, avec leurs quêtes disponibles, leurs guides de leveling et leurs donjons.
- Module **Métiers** : vos métiers et leur rang (suivis malgré l'absence de l'ancienne API sur Forever), la maîtrise suivante, les routes de métier à suivre d'un clic et un conseiller de paires de métiers selon votre race, votre classe et votre objectif, dans un onglet **Métiers** du journal ; le guide rappelle d'aller voir le maître quand un métier est au plafond.
- Module **Points de récolte** : chaque herbe, filon et coffre récoltés sont retenus et affichés sur la minimap et la carte du monde, filtrables par type ; partagés entre vos personnages, rien n'est envoyé.
- Module **Sacs et banque** : flèche verte sur les améliorations et pièce grise sur la camelote dans vos sacs, niveau d'objet en option, places libres ; sacs et banque de tous vos personnages retenus, comptés dans les infobulles, et consultables de n'importe où (`/ns bank`, avec une recherche).
- Guide : les quêtes **élites**, de groupe, de donjon ou de raid sont signalées sur toutes leurs lignes, même quand le guide ne le dit pas (d'après le type de la quête et le rang des monstres visés, forever-db) : plus de longue marche pour une quête qu'on ne fera pas seul.
- Module **Valeurs de vie et de ressources** : valeurs sur les cadres d'unité (texte de statut de Blizzard : valeur et pourcentage, valeur, ou pourcentage) et vie sous les barres de nom (court, complet ou pourcentage) ; vos réglages d'origine sont rendus si vous le désactivez.
- Fenêtres déplaçables : un clic sur une fenêtre la passe devant les autres (fenêtres de Blizzard prises en charge et fenêtres de NextStep).
- Module **Horloge** : clic droit sur l'horloge de la minimap (ou `/ns clock`) pour des **alarmes** (heure locale ou du serveur), des **minuteurs** nommés et un **chronomètre** ; alerte au centre de l'écran avec un son, même en combat (en petit) ; les minuteurs survivent à la déconnexion, et ceux finis hors ligne sont signalés à la connexion. `/ns timer <minutes> [nom]`, `/ns alarm <hh:mm> [nom]`.
- Sorts à apprendre : la **liste lue chez le maître** est retenue à chaque visite et l'emporte sur les tables tant que vous n'avez pas changé de niveau ; **en ville**, près de votre maître de classe avec des sorts à apprendre, la fenêtre du guide le signale (distance, sorts, coût) et un clic y pointe la flèche.
- Module **Niveau des zones** : sur la carte du monde, la tranche de niveaux s'affiche à côté du nom de la zone survolée et en haut de la carte d'une zone, colorée selon votre niveau ; tranches de Forever tirées des guides.
- **Célébration de niveau** : à chaque niveau, un bandeau doré et un son du jeu, avec les nouveaux sorts chez le maître (et leur coût), la quête de classe qui s'ouvre, et la suite conseillée quand le guide suivi est dépassé ; jamais en combat ; options pour la couper ou couper son son.
- Fenêtre du guide : en suivant un guide annexe depuis le journal (collection, réputation, métier, classe), le guide de leveling est gardé ; une ligne **« Reprendre : … »** en tête de la fenêtre y revient d'un clic, à tout moment.
- Module **Améliorations d'équipement** (`Items`, phase 6) : chaque pièce est notée pour la classe et la spécialisation (détectée par les talents, ou choisie dans les options), avec les poids de stats de Polestar par tranche de niveaux. **Infobulle** : gain ou perte par rapport à l'équipement porté, ou la raison si l'objet n'est pas utilisable. **Récompenses de quête** : la récompense conseillée est encadrée, avec la raison (amélioration et gain, sinon celle qui se vend le mieux), jamais choisie à votre place. **Alerte** quand une amélioration arrive dans les sacs : un peu au-dessus du centre de l'écran, jamais en combat, regroupée, clic pour équiper, clic droit pour fermer, déplaçable. Commande `/ns gear [lien]`.
- Journal, onglet **Donjons** (`/ns dungeons`, menu du bouton NextStep) : pour chaque donjon, les **quêtes à prendre avant d'y aller**, et si elles terminent une **suite de quêtes**, les étapes encore à faire dans l'ordre, avec le donneur et sa zone ; un clic tourne la flèche vers le donneur ; pour la rendre au guide : clic droit sur la flèche, la ligne « Flèche : … » de la fenêtre du guide, un second clic, ou `/ns arrow`. Butin des boss avec le gain pour votre spécialisation, complété par le butin vu en jeu.
- Journal, onglet **Équipement** : prochains jalons (sorts, quêtes de classe, sacs, monture) et **équipement à ne pas rater** d'ici cinq niveaux, avec sa provenance (quête, boss, artisanat). Les lignes du guide signalent les récompenses qui améliorent l'équipement.
- Fenêtre du guide : **« Ici aussi »**, quand un PNJ est tout proche (40 mètres), les quêtes que le guide prévoit plus loin chez lui et qu'on peut faire tout de suite : accepter une quête désormais disponible, rendre une quête terminée. Évite les allers-retours quand on ne suit pas le guide à la lettre. Avertissement quand les sacs sont presque pleins (4 places ou moins).
- Module **Camelote** (`Junk`, phase 5) : les objets gris sont vendus à l'ouverture d'un marchand, douze au plus pour rester rachetables, avec un résumé dans le chat ; exceptions avec `/ns keep <objet>` ; Maj enfoncée à l'ouverture pour ne rien vendre.
- Module **Fenêtres déplaçables** (`Windows`, phase 5) : les fenêtres de Blizzard se déplacent en les faisant glisser, leur position est retenue et rendue à chaque ouverture ; Alt + clic droit pour la remettre à sa place ; bouton de réinitialisation dans les options. Sans souillure de l'interface (ni Show/Hide, ni table UIPanelWindows).

### Corrigé
- Guide : rendre une quête ne fait plus sauter les étapes suivantes. Le jeu retire la quête du journal un instant avant d'annoncer son rendu ; le guide la croyait abandonnée et retenait les étapes suivantes comme hors sujet (Sac de couchage douillet : le barrage de Loch Modan était sauté). Une étape retenue hors sujet est maintenant réévaluée tant qu'une de ses quêtes est dans le journal.
- Guide : l'escorte de Kerlonian Evershade ne bloque plus sur « aller le voir » là où il dormait : une fois sa quête prise, le guide passe à la suite et la flèche vise Poste de Maestra, en Orneval.
- Guide : « Proche de la famille » (capitaine Stoutfist) n'est demandée qu'une fois « Rapporter la statuette » rendue, et sa suite chez Bolvar Fordragon qu'une fois elle-même rendue : Stoutfist ne la propose pas avant.
- Guide : une quête que le PNJ **ne propose pas** sur Forever est mise de côté dès que vous lui parlez (le guide lit sa liste de quêtes), avec son rendu : « Rapporter la statuette » au port de Menethil, « Proche de la famille » chez le capitaine Stoutfist… Elle revient si le PNJ la propose plus tard ; une quête rendue ou un niveau gagné font revérifier. Les quêtes grises, que le jeu peut cacher, ne sont pas concernées. Vaut aussi quand le PNJ ouvre directement la fenêtre d'une quête, sans liste (« ? » gris du prospecteur Whelgar) : il n'a alors rien d'autre à proposer.
- Guide : une quête prise dans un autre guide (« Voyage vers Ashenvale », prise à Auberdine) n'est plus à rendre si elle n'est pas dans le journal ; l'étape revient si on la prend.
- Guide : il ne demande plus de rendre une quête que vous avez abandonnée (« Les plaies à huit pattes ») ; elle reste proposée à la reprise, et si vous la reprenez, l'étape de son rendu revient.
- Guide du Bois de la Pénombre : le tube en bronze s'achète chez Neal Allen, à Port de Menethil ; Herble Baubbletump, à Sombre-Comté, n'en vend pas sur Forever. Première correction du nouveau dossier `Data/Overrides/` (corrections de guides propres à NextStep, conservées aux réimports).
- Erreur Lua « attempt to index a secret string value » du module Métiers : sur Forever, le texte des messages de compétence du chat est secret ; il est ignoré (le rang vient de la fenêtre du métier). Récolte, barres de nom et sorts lancés protégés de la même façon.
- Flèche et repères : le rendu d'une quête pas encore acceptée n'est plus visé. Dans une étape « rendre A, accepter B, rendre B », la flèche montrait déjà le destinataire de B, s'il était plus près, avant même que A soit rendue.

## [0.1.1] - 2026-11-08

### Ajouté
- Fenêtre du guide : **en groupe et en mode Strict**, un rappel propose le mode Libre (un clic), qui suit les quêtes faites ensemble dans n'importe quel ordre ; `/ns debug` détaille les objectifs de l'étape en cours et leur état.
- **Notes des guides de l'Alliance traduites en français** : les 1 038 textes des guides de leveling (585) et de classe (453) que Polestar ne traduit pas (conseils d'étape, « Attention : … », positions des PNJ, familier du chasseur, poisons, totems…), par NextStep (`Locales/GuideNotes_frFR.lua`, outils `Tools/translate/`, noms vérifiés à l'assemblage). Restent les guides de réputation, de métiers, de collection et de la Horde.
- Minimap carrée : l'icône jour / nuit est posée sur le coin en haut à droite, un peu plus petite ; sa place d'origine est rendue en rond.
- Journal, onglet Sorts de classe : **infobulle du sort** au survol, avec son prix chez le maître.
- **Formules des guides traduites** : environ 120 formules récurrentes que les traductions de Polestar ne couvrent pas (« à tuer en chemin », « Maître de vol de… », « à l'intérieur », « Vol vers… »…), traduites par modèle (`Locales/GuideTexts_frFR.lua`) ; la traduction de Polestar reste prioritaire.
- Objets à ramasser : la fenêtre du guide dit **sur quels monstres** les trouver (ou dans quel objet).
- Fenêtre du guide : au **survol d'un objectif de quête**, son texte (niveau, objectifs du client, objectifs et description du journal) ; un **clic l'ouvre dans le journal de quêtes** du jeu, sur la bonne quête.
- **Journal du guide** (phase 4b) : grande fenêtre à onglets, ouverte par le menu du bouton NextStep, `/ns journal` ou un raccourci clavier. **Routes** : tous les guides du personnage par catégorie, « Choisis ton chemin » en tête du leveling, niveau coloré selon le personnage, avancement, détail du guide et bouton pour le suivre. **Sorts de classe** : la fenêtre des sorts devient un onglet du journal. Style sombre et doré (`Core/Style.lua`) : catégories avec icônes, cartes de guides avec barre d'avancement, détail avec les récompenses et leurs icônes, sorts avec leur icône. La fenêtre du guide adopte le même style, avec un bouton pour ouvrir le journal.
- **Sorts à apprendre** (phase 4b) : les sorts que le maître de classe a pour le personnage, d'après les tables de What's Training pour Forever (MIT, importées par `Tools/trainer/`), selon la classe, la race, la faction, les talents et les compétences, avec leur coût. Affichés sur l'étape « maître de classe » et en rappel sous l'étape (orange si l'argent manque), détail dans l'infobulle, prochain niveau à nouveaux sorts.
- **Fenêtre des sorts de classe** (menu du bouton NextStep, ou `/ns spells`) : ce que le maître a maintenant, puis chaque niveau à venir jusqu'au 60 avec ses nouveaux sorts, le prix de chacun et le total du niveau ; vert si l'argent suffit, orange sinon ; Échap pour fermer. `/ns spells list` donne la liste dans le chat.
- Radar de récolte : il se ferme aussi par **Échap** ou par la **croix** en haut à droite de l'anneau.

### Modifié
- L'étape « maître de classe » est validée d'office quand il n'y a rien de nouveau à apprendre (règle des niveaux pairs en secours si la classe n'a pas de données).

### Corrigé
- **Erreurs « tainted » du suivi de quêtes et du mode Édition** (`GetAuraDataByIndex() … tainted by NextStep_Alliance`) : NextStep cachait le suivi de quêtes de Blizzard avec `Hide`/`Show`, ce qui lançait ses scripts depuis le code de l'addon et le souillait. Le suivi est maintenant rendu transparent et ne prend plus la souris, sans jamais appeler ses scripts ; de même pour les boutons de la minimap pendant le radar.
- **Options** : le panneau débordait (pas de défilement) et chaque module était décalé un peu plus à droite. Les options sont maintenant une fenêtre NextStep au style sombre et doré, avec défilement, sections alignées et réglages au même style ; la page des options du jeu ouvre cette fenêtre.
- **Radar de récolte** : la carte disparaissait parfois (changement de zone, chargement) et ne revenait qu'en touchant à l'opacité. Le radar réapplique ses réglages après ces événements, dès qu'un autre code change la minimap, et vérifie chaque seconde qu'il l'a toujours. Anneau plus fin et plus net (texture de 512 pixels).

## [0.1.0] - 2026-11-05

### Ajouté
- **Guide en jeu** (phase 4, v0.1) : le guide suit le personnage pour de vrai. Vérifié en jeu sur un personnage du niveau 1 à 11.
  - **État du joueur** lu dans l'API du jeu (journal de quêtes, objectifs, sacs, compétences, sorts, réputations, zone, foyer, points de vol, argent), avec un cache vidé selon les événements ; recalcul regroupé sur les événements du jeu.
  - **Validations automatiques** : dialogue avec le bon PNJ, marchand, maître de classe proposé par le guide, carte des vols, sort lancé ; arrivée aux points de passage d'après la position.
  - **Fenêtre du guide** : étape courante et objectifs (texte du client pour les objectifs de quête, avec la progression), conseil, objectifs en chemin, quêtes abandonnées à reprendre, étape suivante, détours ; boutons Ignorer, Valider, Strict / Libre ; guides proposés au personnage, guides suivants en fin de guide, quêtes de groupe. Déplaçable, réductible, verrouillable.
  - **Flèche** (version simple) vers la cible de l'étape : objectif le plus proche de l'étape, ou de tout le guide en mode libre, avec la zone de mobs ou le maître de classe le plus proche ; couleur selon la direction, distance, coche à l'arrivée. Calculs en coordonnées monde, sans conversion par la carte du client.
  - Suivi de quêtes Blizzard **masqué** pendant un guide (option).
  - Commandes `/ns guide` (fenêtre ; `list`, `start`, `stop`, `reset`, `skip`, `done`, `mode`), `/ns arrow` et `/ns debug` (état du guide et de sa fenêtre, événements refusés par le client) ; raccourcis clavier : fenêtre, flèche, valider l'étape.
  - Tests : simulation du personnage dans l'API simulée, 10 scénarios du guide en jeu, et un test qui vérifie que chaque texte de l'addon a sa traduction française.
- Conception du **bouton NextStep et du menu des addons** (phase 5) : un seul bouton sur la minimap donne accès aux paramètres de chaque addon installé, et les boutons des autres addons sont masqués, de façon réversible ([docs/DESIGN.md](docs/DESIGN.md#bouton-nextstep-et-menu-des-addons)). L'addon de diagnostic relève le compartiment d'addons, les catégories d'options, les enfants de la minimap, LibDBIcon et LibDataBroker.
- Conception des **fenêtres ouvertes ensemble** (phase 5) : les fenêtres Blizzard non protégées sortent du gestionnaire de Blizzard pour rester ouvertes côte à côte ; clic pour passer au premier plan, Échap qui ferme la fenêtre au premier plan, ouverture en cascade ([docs/DESIGN.md](docs/DESIGN.md#fenêtres-déplaçables)). L'addon de diagnostic relève la strate, le premier plan et la fermeture par Échap de chaque fenêtre.
- **Empaquetage automatique** (BigWigs packager, `.pkgmeta`, workflow « Empaquetage ») : un tag `v*` crée une release GitHub avec l'archive des trois addons, et l'envoie sur CurseForge une fois le projet configuré ; outils, tests et documentation exclus. Les pull requests qui touchent l'empaquetage construisent l'archive sans l'envoyer. Procédure : [docs/RELEASE.md](docs/RELEASE.md).
- Module **Radar de récolte** (`Radar`) : la minimap, en grand et en transparence, au centre de l'écran autour du personnage, pour repérer herbes, filons et poissons ; s'ouvre avec `/ns radar` ou un raccourci clavier. Terrain caché par défaut, rotation avec la caméra et points cardinaux, taille et opacité réglables ; la minimap est rendue exactement dans son état d'origine. Actif par défaut, désactivable, mis de côté si FarmHud est chargé. Textures générées par `Tools/radar/textures.py`. À vérifier en jeu.
- Module **Carte sans brouillard** (`MapReveal`) : les zones inexplorées de la carte du monde sont affichées, plus sombres (luminosité réglable dans les options, 60 % par défaut) ; actif par défaut, désactivable, mis de côté si Leatrix Maps ou Mapster est chargé. À vérifier en jeu.
- **Données de la carte sans brouillard** : superpositions de la carte du monde, explorées ou non, extraites des tables du client Forever (`WorldMapOverlay`, `WorldMapOverlayTile`) dans `Data/Imported/Client/MapOverlays.lua` ; accès par `DB.mapOverlays[mapArtID]`. Script d'extraction reproductible et vérifié (`Tools/worldmap/`, TACTSharp et DBCD, versions figées), rapport `Tools/worldmap/last-import.md`.
- **Nouvelles fonctionnalités prévues**, inspirées d'addons existants, avec reprise des sources libres (What's Training, MIT ; GatherMate2, GPL-2.0-or-later) et licences des autres vérifiées ([docs/DATA_SOURCES.md](docs/DATA_SOURCES.md)) : sorts à apprendre et célébration de niveau (phase 4), niveau des zones sur la carte (phase 4), fenêtres déplaçables et carte sans brouillard (phase 5), points de récolte (phase 9), butin des donjons (phase 10) ; prix de l'hôtel des ventes à l'étude après la v1.0. Idées écartées consignées ([docs/DESIGN.md](docs/DESIGN.md#10-idées-à-létude)).
- Addon de diagnostic : vérifications de l'exploration de la carte, des fenêtres Blizzard et du journal des donjons ; captures automatiques de la liste d'un maître et des derniers butins et récoltes, avec leur source.
- **Licences livrées avec l'addon** : texte de la GPL dans `NextStep/LICENSE.txt` ; à côté des données importées, un `LICENSE-DATA.txt` qui reproduit les notices de Polestar (dont la licence MIT de pfQuest et les crédits de DingDB) ; copyright de Polestar en tête de chaque fichier généré. L'import s'arrête si un pack de Polestar change de licence. Crédits de pfQuest, Ding/DingDB et CMaNGOS classic-db ajoutés ; licence précisée : GPL-3.0-only.
- Texte de la page CurseForge, en anglais et en français, et règles de modération de CurseForge appliquées à NextStep ([docs/CURSEFORGE.md](docs/CURSEFORGE.md)).
- **Logo** : une arche de pierre, une étoile dorée et des marches vers la lumière. Icônes en jeu (`Media/Icon.tga`, `Media/IconSmall.tga`, `## IconTexture` dans le TOC), icône CurseForge, script de préparation `Tools/logo/prepare.py`.
- Addon de développement **NextStep - Diagnostic** (`Tools/diagnostic/`, commande `/nsdiag`) : vérifie en jeu les API, les valeurs, les options natives, la conversion des coordonnées et le comportement des *secret values* en combat ; `Tools/diagnostic/report.ps1` convertit le résultat en rapport Markdown dans `docs/reports/`. Jamais livré aux joueurs.
- **Moteur du guide** (`Modules/Guide/`) : conditions (`only`, `when`), état des 26 types d'objectifs, étape courante calculée, étapes dépassées mémorisées par clé stable, sauts (`skipto`), objectifs en chemin (`along`), quêtes de groupe, modes strict et libre, détours, quêtes abandonnées signalées, conseils (personnage en avance, quêtes grises), guides suivants.
- **Module Guide** : guide actif et progression par personnage, ignorer et réactiver une étape, validations manuelles, réponses aux quêtes de groupe, suggestion du guide de départ selon la race, la classe et le niveau.
- Joueur simulé et joueur automatique pour les tests : chaque guide importé est parcouru jusqu'au bout.
- Module **Noms appris** : retient le nom des PNJ croisés dans la langue du client (cible, survol, nameplates, dialogue) et interroge l'infobulle du client pour les autres, afin de traduire les guides là où Polestar n'a pas de traduction. Actif par défaut sur les clients non anglais, jamais en combat, rien n'est envoyé ; désactivable, avec un bouton pour oublier les noms appris.
- Panneau d'options : une case à cocher par module, avec sa description et ses réglages.
- Import des guides de Polestar 0.3.0 : 256 guides (leveling des deux factions et de chaque race, classes, métiers, réputations, collection), noms anglais et français, traductions françaises des textes ; script d'import isolé, vérifié et reproductible (`Tools/import/`), rapport `Tools/import/last-import.md`.
- Couche d'accès aux données `ns.DB` : guides, noms dans la langue du client (traduction importée, puis noms fournis par le client, puis anglais), rendu des textes de guide.
- Documentation du format de données ([docs/DATA_FORMAT.md](docs/DATA_FORMAT.md)).
- Cœur de l'addon : espace de noms, répartition des événements et messages internes, sauvegardes avec schéma et migrations, registre de modules activables avec détection des addons concurrents, traductions (anglais par défaut, français), panneau d'options, commandes `/ns` et `/nextstep`.
- Addons de données `NextStep_Alliance` et `NextStep_Horde`, chargés à la demande selon la faction du personnage.
- Tests hors jeu avec simulation de l'API du jeu (92 tests), configuration luacheck et intégration continue GitHub.
- Scripts de développement : installation des outils (`Tools/setup.ps1`), vérifications (`Tools/check.ps1`), liaison au dossier AddOns du jeu (`Tools/deploy.ps1`).
- Documentation de conception : architecture, moteur du guide, modules Items, Métiers et UI ([docs/DESIGN.md](docs/DESIGN.md)).
- Feuille de route en 12 phases jusqu'à la v1.0 ([docs/ROADMAP.md](docs/ROADMAP.md)).
- Recensement des sources de données et de leurs licences ([docs/DATA_SOURCES.md](docs/DATA_SOURCES.md)).
- README, licence GPL-3.0, crédits, guide de contribution.
- Configuration du dépôt : modèles de tickets et de pull request, fichiers `.gitignore`, `.gitattributes` et `.editorconfig`.

- **Repères de l'étape sur la minimap et la carte du monde** (phase 4b) : tous les points des objectifs ouverts (lieux, maîtres, zones de mobs), la cible de la flèche en doré ; sur la minimap, la cible reste au bord quand elle est loin ; sur la carte, infobulle avec l'objectif. Deux options, actives par défaut. Code propre à NextStep, sans HereBeDragons. À vérifier en jeu.

- Module **Minimap** (phase 5) : minimap carrée par défaut (ronde en option), forme déclarée aux autres addons, zoom à la molette ; tout est rétabli à la désactivation. À vérifier en jeu.
- Module **Bouton NextStep** (`AddonsMenu`, phase 5) : un bouton sur la minimap ; clic gauche : menu avec le radar de récolte, les options de NextStep et les paramètres de chaque addon chargé ; clic droit : options ; clic milieu : radar ; déplaçable autour de la minimap. Les boutons LibDBIcon des autres addons sont masqués (option). Commande `/ns addons`. À vérifier en jeu.
- Repères de la minimap : une cible hors de vue devient une **flèche dorée** au bord de la minimap, tournée vers elle (carrée ou ronde).

- **Quêtes de classe** proposées dans la fenêtre du guide quand le personnage a le niveau (par exemple la quête du familier du chasseur au niveau 10) ; à la fin, le guide de leveling interrompu est proposé pour reprendre la route.

- Fenêtre du guide : **niveau des quêtes coloré** devant chaque objectif, comme dans le jeu : gris (plus d'expérience), vert, jaune (de 2 niveaux en dessous à 2 au-dessus), orange (3 ou 4 au-dessus), rouge (5 ou plus au-dessus).

- Module **Objets de quête** (`QuestItems`) : les objets des sacs utiles à une quête du journal portent une marque dorée, et leur infobulle nomme la quête. Selon le client, ou d'après les objets à ramasser du guide suivi. À vérifier en jeu.

### Corrigé
- Flèche et carte : un déplacement dit maintenant pourquoi on y va, d'après l'objectif suivant de l'étape encore à faire (« Aller à Comté-de-l'Or, pour : Aller voir votre maître de classe »).
- Étape « maître de classe » : le guide renvoyait chez le maître même sans rien de nouveau à apprendre (et après chaque rechargement). Le niveau de la dernière visite à un maître de classe est retenu : l'étape est validée si le personnage y est passé à ce niveau, ou au niveau pair précédent quand son niveau est impair (les nouveaux sorts arrivent aux niveaux pairs).
- Libellés « Accepter » et « Rendre » : ils nomment maintenant qui donne ou reprend la quête, PNJ (« auprès de… », « à… »), objet du monde (un alambic, une affiche) ou objet du sac ; le PNJ n'est pas répété si la note de l'objectif le cite déjà.
- Quêtes abandonnées : le guide signalait aussi des quêtes que le personnage n'avait jamais pu prendre (réservées à une autre race ou classe, fermées, sans leur prérequis) ou facultatives, et le clic « reprendre » ne changeait rien ; seules les quêtes réellement à reprendre sont signalées.
- Minimap carrée : le client remettait son masque rond (connexion, changement de zone) ; le masque carré est remis aussitôt après, sauf pendant le radar.
- Flèche : en mode strict, elle visait le premier objectif ouvert de l'étape, même loin (la hache d'« En aval » n'était jamais montrée tant que les rôdeurs restaient à tuer) ; elle vise maintenant l'objectif le plus proche de l'étape.
- Fenêtre du guide : les quêtes d'élite, de groupe (avec la taille conseillée), de donjon et de raid sont signalées sur chacun de leurs objectifs, dès l'acceptation.
- Fenêtre du guide vide sur Forever : le corps de la fenêtre n'avait pas de hauteur (0 × 0) et le client n'affichait pas ses lignes ; il occupe maintenant tout l'espace entre la barre de titre et les boutons.
- Guide de départ : la race n'exclut plus aucun guide. Le guide de la zone où se trouve le joueur est proposé en premier (un elfe de la nuit à Comté-de-l'Or se voit proposer la forêt d'Elwynn), puis ceux de sa race.
- Guide inactif sur Forever : l'événement `LEARNED_SPELL_IN_TAB`, inconnu du client, interrompait l'activation du module. Les événements inconnus du client sont désormais ignorés sans erreur.
- Carte sans brouillard : erreur Lua à la connexion (`MapCanvas_ScrollContainerMixin`) ; le module ne dessine plus tant que la carte du monde est fermée.

### Modifié
- **Feuille de route** : la v0.1 devient le plus petit guide jouable (état du joueur, fenêtre, flèche simple, `/ns`) ; ses compléments (carte et minimap, sorts à apprendre, célébration de niveau, niveau des zones, journal) forment la phase 4b, publiés un par un en v0.1.x dès qu'ils sont prêts.
- Version des addons : les TOC portent `@project-version@`, remplacé par le tag à l'empaquetage ; `dev` s'affiche quand l'addon tourne depuis le dépôt.

[Non publié]: https://github.com/fccarlier-be/nextstep/compare/v0.7.2...HEAD
[0.7.2]: https://github.com/fccarlier-be/nextstep/compare/v0.7.1...v0.7.2
[0.7.1]: https://github.com/fccarlier-be/nextstep/compare/v0.7.0...v0.7.1
[0.7.0]: https://github.com/fccarlier-be/nextstep/compare/v0.6.1...v0.7.0
[0.6.1]: https://github.com/fccarlier-be/nextstep/compare/v0.6.0...v0.6.1
[0.6.0]: https://github.com/fccarlier-be/nextstep/compare/v0.5.2...v0.6.0
[0.5.2]: https://github.com/fccarlier-be/nextstep/compare/v0.5.1...v0.5.2
[0.5.1]: https://github.com/fccarlier-be/nextstep/compare/v0.5.0...v0.5.1
[0.5.0]: https://github.com/fccarlier-be/nextstep/compare/v0.4.5...v0.5.0
[0.4.5]: https://github.com/fccarlier-be/nextstep/compare/v0.4.4...v0.4.5
[0.4.4]: https://github.com/fccarlier-be/nextstep/compare/v0.4.3...v0.4.4
[0.4.3]: https://github.com/fccarlier-be/nextstep/compare/v0.4.2...v0.4.3
[0.4.2]: https://github.com/fccarlier-be/nextstep/compare/v0.4.1...v0.4.2
[0.4.1]: https://github.com/fccarlier-be/nextstep/compare/v0.4.0...v0.4.1
[0.4.0]: https://github.com/fccarlier-be/nextstep/compare/v0.3.3...v0.4.0
[0.3.3]: https://github.com/fccarlier-be/nextstep/compare/v0.3.2...v0.3.3
[0.3.2]: https://github.com/fccarlier-be/nextstep/compare/v0.3.1...v0.3.2
[0.3.1]: https://github.com/fccarlier-be/nextstep/compare/v0.3.0...v0.3.1
[0.3.0]: https://github.com/fccarlier-be/nextstep/compare/v0.2.4...v0.3.0
[0.2.4]: https://github.com/fccarlier-be/nextstep/compare/v0.2.3...v0.2.4
[0.2.3]: https://github.com/fccarlier-be/nextstep/compare/v0.2.2...v0.2.3
[0.2.2]: https://github.com/fccarlier-be/nextstep/compare/v0.2.1...v0.2.2
[0.2.1]: https://github.com/fccarlier-be/nextstep/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/fccarlier-be/nextstep/compare/v0.1.1...v0.2.0
[0.1.1]: https://github.com/fccarlier-be/nextstep/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/fccarlier-be/nextstep/releases/tag/v0.1.0

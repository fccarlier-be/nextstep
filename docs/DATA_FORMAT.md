# Format des données

Ce document décrit les fichiers de données de NextStep et la couche d'accès qui les lit (`Core/DB.lua`). Le moteur du guide (phase 3) s'appuie sur ce format : toute modification doit être reportée ici et dans le [CHANGELOG](../CHANGELOG.md).

## Fichiers

| Fichier | Contenu | Chargé |
|---|---|---|
| `addon/NextStep/Data/Imported/Polestar/Meta.lua` | Source importée, guides retirés, repères de cartes « era » | Toujours |
| `addon/NextStep/Data/Imported/Polestar/Guides.lua` | Guides communs aux deux factions (classes, métiers, réputations, collection…) | Toujours |
| `addon/NextStep/Data/Imported/Polestar/Names_enUS.lua` | Noms anglais de toutes les entités citées par les guides | Toujours (repli) |
| `addon/NextStep/Data/Imported/Polestar/Names_frFR.lua` | Noms français | Client frFR uniquement |
| `addon/NextStep/Data/Imported/Polestar/Texts_frFR.lua` | Traductions des textes des guides | Client frFR uniquement |
| `addon/NextStep_Alliance/Data/Guides.lua` | Guides Alliance | Personnage Alliance |
| `addon/NextStep_Horde/Data/Guides.lua` | Guides Horde | Personnage Horde |
| `addon/NextStep/Data/Imported/Client/MapOverlays.lua` | Superpositions de la carte du monde, explorées ou non (carte sans brouillard) | Toujours |
| `addon/NextStep/Data/Imported/Polestar/Gear.lua` | Poids de stats, aptitudes d'équipement et traits raciaux (module Items) | Toujours |
| `addon/NextStep/Data/Imported/Polestar/QuestGroups.lua` | Quêtes élites ou de groupe (`DB.questGroups[quête] = "e"` élite, `"g"` groupe, `"d"` donjon, `"r"` raid), d'après le type de la quête dans forever-db, sinon le rang des monstres visés ; affichées sur les lignes du guide quand il ne le dit pas | Toujours |
| `addon/NextStep/Data/Imported/Polestar/AdviceQuests.lua` | Mode conseil : quêtes prises hors instance (`DB.adviceQuests[quête] = "niveau min faction races classes zone carte x y|tous|l'un|titre|n donneur"`, prérequis sans les quêtes d'introduction) et noms anglais des donneurs (`DB.adviceGivers`, objets en négatif) | Toujours |
| `addon/NextStep/Data/Imported/Polestar/Dungeons.lua` | Donjons, leurs quêtes et suites de quêtes, butin des boss, provenance et caractéristiques des objets de leveling | Toujours |
| `addon/NextStep/Data/Imported/DungeonJournal/Maps.lua` | [Cartes des donjons](#cartes-des-donjons) : étages, entrées, passages, PNJ de quêtes, boss et boss rares (positions de DungeonJournal) | Toujours |

Tous sont **générés** et ne doivent jamais être modifiés à la main : ceux de Polestar par `Tools/import/import.lua` (voir [l'import](#import)), celui de la carte par `Tools/worldmap/generate.lua` (voir [l'extraction de la carte](#extraction-de-la-carte)). Les corrections iront dans `Data/Overrides/`.

## Couche d'accès : `ns.DB`

| Fonction | Rôle |
|---|---|
| `DB:GetGuide(id)` | Un guide par identifiant |
| `DB:IterateGuides(filter)` | Parcours dans l'ordre de chargement, filtre facultatif `filter(guide)` |
| `DB:GetName(kind, id, guide)` | Nom d'une entité dans la langue du client |
| `DB:Translate(text, guide)` | Traduction d'un texte de guide (anglais si absente) |
| `DB:Render(text, guide)` | Texte prêt à afficher : traduit, puis `{genre:id}` remplacés par les noms (`?` si introuvable) |
| `DB.mapFrames.era[uiMapID]` | Cadre « era » d'une carte (conversion des coordonnées) |
| `DB.mapOverlays[mapArtID]` | Superpositions d'une carte (`C_Map.GetMapArtID`) : liste de `{ largeur, hauteur, décalage X, décalage Y, FileDataID… }`, tuiles de 256 pixels rangée par rangée, comme `C_MapExplorationInfo.GetExploredMapTextures` |
| `DB.retired[id]` | Ancien identifiant de guide, remplacé dans Polestar |
| `DB.sources` | Sources importées (nom, version, commit, date, format) |

Fonctions de remplissage, appelées par les fichiers générés : `DB.AddGuide(build)`, `DB:AddNames(locale, kind, build)`, `DB:AddTexts(locale, guideID, build)`, `DB:AddMapFrames(frame, build)`, `DB:AddMapOverlays(mapArtID, build)`, `DB:RetireGuides(list)`, `DB:SetSource(source)`. Chaque `build` est une fonction qui renvoie une table : en Lua 5.1, le nombre de constantes est limité **par fonction**, d'où un constructeur par guide et des tables de noms découpées par blocs de 2 000.

### Résolution des noms

Les textes des guides contiennent des emplacements `{genre:id}`, par exemple `{npc:197}`. Genres rencontrés : `area`, `faction`, `item`, `npc`, `object`, `quest`, `skill`, `spell`, `zone` (`zone` = `uiMapID`).

Ordre de recherche d'un nom :

| Client | Ordre |
|---|---|
| Anglais | variante du guide → nom anglais importé → nom fourni par le client |
| Autre langue | nom appris en jeu → nom traduit importé → nom fourni par le client → infobulle du client (PNJ) → variante du guide → nom anglais importé |

- **Nom appris en jeu** : noms de PNJ retenus par le module Noms appris (voir [DESIGN.md](DESIGN.md#noms-appris)), fournis par `DB:SetLearnedNames`. Le dernier recours avant l'anglais est un résolveur par genre (`DB:SetResolver`), utilisé pour interroger l'infobulle d'un PNJ.
- **Variante du guide** : un guide peut employer un nom anglais adapté à ses phrases, souvent sans article (« Slaughtered Lamb » pour pouvoir écrire « the {object:2164}'s cellar »). Elles sont dans `guide.names`.
- **Nom fourni par le client** : `C_Map.GetAreaInfo` (area), `C_Map.GetMapInfo` (zone), `C_Spell.GetSpellName` (spell), `C_Item.GetItemNameByID` (item), `C_QuestLog.GetTitleForQuestID` (quest). **[À vérifier]** sur Forever. Les régions, zones, sorts et compétences n'ont pas de traduction importée : le client est leur seule source en français.

La couverture des noms est publiée à chaque import dans [`Tools/import/last-import.md`](../Tools/import/last-import.md). Au premier import, la moitié des PNJ cités n'ont pas de nom français dans Polestar : ils s'affichent en anglais jusqu'à ce que le module Noms appris les rencontre.

## Guide

```lua
G(function() return {
    id = "forever/alliance/human/01-elwynn-forest",
    title = "{area:12}",
    category = "Leveling",
    faction = "Alliance",
    races = { "HUMAN" },
    minLevel = 1,
    maxLevel = 11,
    zone = 1429,
    next = { "forever/alliance/02-westfall" },
    pool = { { npc = 911, map = 1429, x = 50.24, y = 42.29, z = 82.3, f = "e", faction = "A", classes = { "WARRIOR" } } },
    steps = { ... },
} end)
```

| Champ | Type | Signification |
|---|---|---|
| `id` | texte | Identifiant unique et stable (celui de Polestar) |
| `title` | texte | Titre (gabarit) |
| `category` | texte | `Leveling`, `Class`, `Professions`, `Reputation`, `Collectibles`, `Exploration`, `Legacy`, `Miscellaneous` |
| `folder` | texte | Sous-dossier d'affichage (ex. `Druid`) |
| `faction` | texte | `Alliance`, `Horde`, ou absent (deux factions) |
| `races` | liste | Jetons de race ; absent = toutes |
| `classes` | liste | Jetons de classe (`WARRIOR`, `DRUID`…) ; absent = toutes |
| `minLevel`, `maxLevel` | nombres | Tranche de niveaux |
| `zone` | nombre | `uiMapID` de la zone principale |
| `next` | liste | Guides suivants ; plusieurs = choix (« Choisis ton chemin »), le premier par défaut |
| `names` | table | Variantes anglaises propres au guide (`["genre:id"] = nom`) |
| `textsFrom` | liste | Guides dont celui-ci reprend les traductions (guides sur mesure) : `DB:Translate` cherche dans le guide, puis dans ceux-là, puis dans les textes communs |
| `pool` | liste | Fiches de maîtres (PNJ, position, faction `A`/`H`/`AH`, classes), référencées par `candidates` |
| `steps` | liste | Étapes, dans l'ordre |
| `keywords`, `collects`, `reward`, `why`, `group`, `version` | divers | Repris de Polestar : mots-clés de recherche, objets collectés, récompense du guide, argument, contenu de groupe, version |

### Jetons de race

Ceux de `UnitRace` (champ `raceFile`, qui est en casse mixte : `Human`, `NightElf`, `Scourge`), mis en majuscules : `HUMAN`, `DWARF`, `GNOME`, `NIGHTELF`, `ORC`, `TROLL`, `TAUREN`, `SCOURGE` (mort-vivant), `SKYBORNE`. **[À vérifier]** le `raceFile` exact de Skyborne. Jamais de masques de bits : les ID raciaux de Skyborne dépassent 32 bits.

## Étape

```lua
{
    title = "The kobold camp",
    note = "{npc:6} dig in the vineyards north-east of the Abbey.",
    only = { classes = { "WARLOCK" } },
    when = { { k = "level", op = "<", n = 6 } },
    goals = { ... },
}
```

| Champ | Signification |
|---|---|
| `title`, `note` | Titre et conseil (gabarits) |
| `only` | Pour qui : `races`, `classes`, `factions`. Les listes d'un même champ sont des OU, les champs entre eux des ET |
| `when` | Conditions d'état, toutes requises (voir ci-dessous) |
| `label` | Nom de l'étape, cible de `skipto` et de `when done` |
| `along` | Objectifs faisables en chemin vers l'étape `label` indiquée, sans arrêter la route |
| `skipto` | Saut vers une étape nommée |

### Conditions (`when`)

Chaque condition est une table `{ k = genre, ... }`, `neg = true` l'inverse. Genres prévus par Polestar : `level` (`op`, `n`, `frac` : fraction du niveau), `onquest` (`q` : liste), `turnedin`, `complete`, `available`, `group` (quête de groupe, le joueur choisit), `done` (`label`), `money` (`op`, `n` en cuivre), `skill` (`n`, `skillLine`, `name`), `knows` (`spell`), `zone` (`area`, `name`), `has`, `dungeon`, `bound`, `cooldown`, `subzone`, `upgrade`, `rep`.

Sémantique héritée de Polestar : **une fois l'étape passée, son résultat est conservé**, même si la condition change ensuite. Le moteur les interprète tous ; un genre inconnu est considéré comme vrai (l'étape s'affiche, le joueur décide). Voir [DESIGN.md](DESIGN.md#conditions-et-sauts).

## Objectif

Une ligne par objectif ; `t` donne le type.

```lua
{ t = "accept", quest = 7, npc = 197, map = 1429, x = 48.92, y = 41.61, z = 82, f = "e", minLevel = 1, qlvl = 2, pre = { 783 } }
```

| Type `t` | Nombre | Accompli quand… |
|---|---|---|
| `accept` | 4 038 | quête dans le journal ou rendue |
| `turnin` | 4 186 | quête rendue |
| `collect` | 2 376 | avec `quest` : objectif de quête rempli, quête terminée ou rendue ; sinon objets dans les sacs (`count`) |
| `goto` | 1 725 | joueur dans le rayon `r` (8 yards par défaut), ou signalé par l'interface |
| `kill` | 1 125 | avec `quest` : objectif rempli ; sinon validation manuelle |
| `explore` | 825 | région découverte ou joueur dedans (région tirée de `text`), sinon comme `goto` |
| `level` | 461 | niveau atteint (avec la fraction `frac`) |
| `train` | 358 | rang de métier atteint (`profLine`, `rankMax`) ; maître de classe ou PNJ : validation manuelle |
| `buy` | 328 | objets dans les sacs |
| `note` | 285 | jamais bloquant |
| `fly` | 235 | vol pris vers le point `node`, ou joueur dans la région d'arrivée (`area`) |
| `complete` | 234 | quête terminée ou rendue |
| `skill` | 173 | rang de compétence atteint (`skillLine`, `level`) |
| `rep` | 162 | réputation atteinte (`standing`) |
| `craft` | 139 | `untilSkill` atteint ; sinon validation manuelle |
| `talk` | 129 | validation manuelle |
| `use` | 124 | avec `quest` : objectif rempli ; sinon validation manuelle |
| `learn` | 116 | sort ou recette connu |
| `getfp` | 95 | point de vol connu (`node`) ; sans `node`, validation manuelle |
| `vendor` | 95 | validation manuelle |
| `interact` | 75 | avec `quest` : objectif rempli ; sinon validation manuelle |
| `sethome` | 74 | foyer lié à la région (`area`) |
| `hearth` | 66 | joueur dans la région d'arrivée |
| `money` | 13 | argent possédé |
| `task` | 9 | validation manuelle |
| `die` | 4 | jamais : raccourci par la mort désactivé, objectif hors sujet |

Les déplacements (`goto`, `fly`, `hearth`, `enter`, `explore`) sont aussi accomplis dès qu'un objectif suivant de leur étape l'est. Les validations manuelles pourront être faites automatiquement par des événements du jeu (phase 4 : dialogue ouvert, marchand visité…). Un type inconnu est traité en validation manuelle.

*(Nombres au premier import, Polestar 0.3.0.)*

### Champs des objectifs

| Champ | Signification |
|---|---|
| `quest`, `npc`, `object`, `item`, `spell` | Identifiants des entités concernées |
| `count`, `oi` | Quantité, index de l'objectif de quête |
| `map`, `x`, `y`, `z` | `uiMapID`, coordonnées en pourcentage (0-100), hauteur |
| `f` | Repère des coordonnées : `"e"` = repère **era** (Classic) ; absent = repère du client |
| `r` | Rayon d'arrivée (yards) |
| `spotsPacked` | Zones d'apparition : `x,y,z,densité,nombre;…` (décodées à la demande) |
| `optional` | Ne bloque jamais l'étape |
| `only` | Restriction propre à l'objectif (même forme que pour l'étape) |
| `minLevel`, `qlvl` | Niveau requis et niveau de la quête |
| `pre`, `preAll`, `closedBy` | Prérequis (un parmi, tous) et quêtes exclusives |
| `candidates` | Indices dans `guide.pool` (maîtres possibles ; le plus proche est choisi en jeu) |
| `note`, `text` | Conseil et libellé (gabarits) |
| `from*`, `fromNpcs` | Provenance d'un objet (PNJ ou objet du monde) |
| `rewards`, `choose`, `direct`, `xp`, `money` | Récompenses, choix, rendu direct, expérience, argent |
| `skillLine`, `untilSkill`, `rank`, `rankMax`, `reagents`, `profLine`, `profName`, `profRank` | Métiers |
| `standing`, `faction` | Réputation |
| `escort`, `group` | Escorte ; contenu de groupe (`kind` : `elite`, `group`, `dungeon`, `raid`) |

Les autres champs sont repris tels quels de Polestar et documentés au fur et à mesure de leur prise en charge par le moteur.

### Coordonnées

Les coordonnées marquées `f = "e"` sont exprimées dans le repère **era** des cartes du Classic. Quand Forever a modifié une carte, il faut les convertir **en jeu** : passage en coordonnées monde avec `DB.mapFrames.era[map]`, puis retour en pourcentage de la carte du client avec `C_Map.GetMapPosFromWorldPos`. Cette conversion ne peut pas se faire à l'import, car les repères du client ne sont connus qu'en jeu. La distance et la flèche n'en ont pas besoin : elles travaillent directement en coordonnées monde (`Modules/Guide/Navigation.lua`). Seuls les points sur la carte (complément v0.1.x) feront le retour vers la carte du client.

## Sorts des maîtres de classe

`Data/Imported/WhatsTraining/Spells.lua`, généré par `Tools/trainer/import.lua` depuis les tables `Classes/Camelot` de What's Training (MIT) :

```lua
DB:AddTrainerSpells("HUNTER", function() return {
	[10] = {
		{ id = 13549, cost = 400, req = { 1978 } },
	},
} end)
```

Par classe (jeton de `UnitClass`), puis par niveau requis, chaque sort : `id` (identifiant du sort), `cost` (prix en pièces de cuivre), et si besoin `req` (sorts à connaître avant : rang précédent), `talent` (talent requis), `races` (jetons de race), `faction` (`"Alliance"` ou `"Horde"`), `skill` (`{ ligne de compétence, rang }`, comme les poisons du voleur). L'import refuse tout autre champ.

## Poids de stats

`Data/Imported/Polestar/Gear.lua`, généré par `Tools/import/gear.lua` depuis `Gear/Weights.lua` et `Gear/SpecData.lua` de Polestar, définit `DB.gear` :

```lua
DB.gear = {
	classes = { WARRIOR = { bit = 1, default = "arms", specs = { { key = "arms", names = { "arms" } }, ... } } },
	weights = { WARRIOR = { arms = { str = 1, agi = 0.6, crit = 10, dps = 7, ... } } },
	bands = { WARRIOR = { arms = { { upTo = 39, source = "polestar", weights = { ... } }, ... } } },
	proficiency = { WARRIOR = { armor = 3, armorAt40 = 4, shield = true, dualWield = 20, weapons = { [0] = true, ... } } },
	racials = { [1] = { { statMult = { spi = 1.1 } } }, [7] = { { classes = { MAGE = true, ... }, statMult = { int = 1.05 } } } },
}
```

- `specs` : dans l'ordre des arbres de talents ; `default` : la spécialisation habituelle avant le premier point.
- Clés de stats : `str agi sta int spi armor health mana ap rap sp spArcane spFire spFrost spHoly spNature spShadow heal crit hit spellCrit spellHit mp5 hp5 defense dodge parry block blockValue dps rdps` ; les pourcentages (crit, toucher, esquive…) valent pour 1 % ; `dps` est la DPS de l'arme de mêlée, `rdps` celle de l'arme à distance.
- `bands` : une tranche s'applique jusqu'au niveau `upTo` inclus (la dernière au-delà) ; `source` vaut `polestar` ou `wowsims` (mélange des deux). Sans tranche, `weights` sert à tous les niveaux.
- `proficiency` : sous-types d'armure (1 tissu, 2 cuir, 3 mailles, 4 plaques ; `armorAt40` : armure plus lourde apprise au niveau 40), `relic` (7 libram, 8 idole, 9 totem), sous-types d'armes autorisés, niveau de l'ambidextrie.
- `racials` : par identifiant de race du client, la liste de ses traits : `statMult` (multiplicateur de caractéristique), `weaponCrit` (critique en plus avec certains sous-types d'armes), `classes` (seules ces classes en profitent ; sans elle, toutes). Valeurs de Forever, lues par Polestar dans les sorts raciaux du client.

## Donjons

`Data/Imported/Polestar/Dungeons.lua`, généré par `Tools/import/dungeons.py` :

```lua
DB.dungeons = {
	{ key = "deadmines", area = 1581, min = 17, max = 26, zone = 40, instance = 36, quests = { 214, 168, 166 },
		bosses = { { npc = 639, name = "Edwin VanCleef", loot = { { 5202, 235 } } } } },
}
DB.dungeonQuests = {
	[166] = { t = "The Defias Brotherhood", l = 22, m = 14, s = 1, r = 4294967373, z = 1581,
		st = { k = "n", id = 234, name = "Gryan Stoutmantle", map = 1436, x = 56.3, y = 47.5 },
		en = { ... }, any = { 155 }, ch = { 2041, 2042, 6087 } },
}
DB.itemStats = { [5202] = "16 25 20 3 4 1 sta5 ..." }
DB.itemSources = { [2302] = "c2149p5s1", [5202] = "d639x235z1581" }
DB.itemQuests = { [166] = { "The Defias Brotherhood", 22, 1, 40 } }
DB.itemZones = { [1581] = "The Deadmines" }
```

- `dungeons` : `area` (zone du donjon, nom traduit par le client), niveaux conseillés, `zone` de l'entrée, `instance` (identifiant de `GetInstanceInfo`), `side` (`"A"` ou `"H"` si réservé), `forever` (donjon propre à Forever), quêtes rattachées, boss et butin (`{ objet, taux pour mille }`, objets verts ou mieux).
- Une quête est rattachée à un donjon si forever-db la range dans la zone du donjon, si un objectif tue l'un de ses boss ou demande un objet de quête que seuls ses boss laissent tomber, ou par son titre (liste écrite dans l'outil, pour les donjons que forever-db range dans la zone du donneur).
- `dungeonQuests` : les quêtes des donjons, toute la chaîne de leurs prérequis et quatre niveaux de suites. `t` titre anglais, `l`/`m` niveau et niveau minimal, `s` faction (1 Alliance, 2 Horde), `r`/`c` masques de races et de classes du client, `z` zone ; `st`/`en` donneur et destinataire (`k` : `n` PNJ, `o` objet, `i` objet de l'inventaire ; position sur la carte du client, en pour cent) ; `all` (tous requis), `any` (l'un d'eux), `bc` (quête d'introduction) ; `ch` récompenses au choix, `it` objets donnés.
- `itemStats` : format de `Polestar_ItemDB` (emplacement, niveau d'objet, niveau requis, qualité, classe, sous-classe, puis stats ; `dmin`/`dmax`/`speed` pour les armes, `cls` masque de classes).
- `itemSources` : `q<quête>`, `d<PNJ>x<taux pour mille>z<zone>`, `c<sort>p<métier>s<compétence>` (métier : rang dans la liste de ForeverLevelingBiS, 1 Alchimie… 13 Pêche), séparés par `|`.

## Cartes des donjons

`Data/Imported/DungeonJournal/Maps.lua`, généré par `Tools/import/dungeonmaps.lua` à partir de DungeonJournal installé (voir [DESIGN.md](DESIGN.md#carte-des-donjons)) :

```lua
DB.dungeonMaps = {
	["deadmines"] = {
		{ name = "The Deadmines",
			floors = {
				{ map = 291, tiles = "Interface\\WorldMap\\TheDeadmines\\TheDeadmines1_", patches = { { "Interface\\AddOns\\ForeverDungeonJournal\\Media\\MapPatches\\TheDeadmines1_s1", 0.3313, 0.5898, 0.3653, 0.6407 } } },
				{ map = 292, tiles = "Interface\\WorldMap\\TheDeadmines\\TheDeadmines2_" },
			},
			entrances = { { 1, 0.295, 0.135 } },
			transitions = { { 1, 2, 0.615, 0.61 } },
			bosses = {
				{ npc = 644, name = "Rhahk'Zor", f = 1, x = 0.365, y = 0.61 },
				{ npc = 3586, name = "Miner Johnson", f = 1, x = 0.535, y = 0.52, rare = true },
			},
		},
	},
}
```

- Clé : celle de `DB.dungeons` ; un donjon de Forever absent de `DB.dungeons` garde une clé propre et ses ailes portent `extra = true`. Une clé a plusieurs ailes quand DungeonJournal les sépare (Monastère écarlate, Hache-Tripes, Stratholme) ; `name` est le nom anglais de l'aile dans DungeonJournal.
- `floors` : un étage par page de DungeonJournal. `map` : `uiMapID` du client ; `tiles` : tuiles du client (`<préfixe>1..12`) ; `image` : image de DungeonJournal, avec la part utile de la texture (`right`, `bottom`, de 0 à 1) ; `reyes` : cartographie de Santiago Reyes, à créditer ; `label` : nom anglais de l'étage ; `patches` : retouches de DungeonJournal posées sur la carte du client, `{ image, x0, y0, x1, y1, opacité }`.
- Positions de 0 à 1 sur l'étage, depuis le coin haut gauche. `entrances` : `{ étage, x, y }` ; `transitions` : `{ étage, étage d'arrivée, x, y }` ; `turnins` : `{ nom anglais du PNJ, étage, x, y }`.
- `bosses` : `npc` (absent si DungeonJournal ne le donne pas), nom anglais, étage `f`, `x`, `y`, `rare`, `alt` (autre point d'apparition possible du même boss), `quests` (quêtes qui le visent), `encounters` (numéros de rencontre d'`ENCOUNTER_END`, les mêmes dans toutes les langues du client ; plusieurs quand le jeu en a ajouté de nouveaux).
- Les images restent dans le dossier de DungeonJournal : elles ne s'affichent que s'il est installé.

## Vendeurs de munitions

`Data/Imported/Polestar/AmmoVendors.lua`, généré par `Tools/import/ammo.py` :

```lua
DB.ammoVendors = {
	[3165] = "a H 1 362 -4764 1411 53.0 41.0|Ghrawt",
}
```

- Une chaîne par PNJ : munitions présumées (`a` flèches, `b` balles, `ab` les deux), faction (`A`, `H`, `N` pour les deux ; sans faction dans forever-db, celle des PNJ qui l'entourent quand ils sont tous de la même), carte monde, nord, ouest (yards, comme `UnitPosition`), carte du client, x, y (pour cent), puis le nom anglais après `|`.
- forever-db ne dit pas ce que vend un marchand : il est retenu sur son titre (« Bowyer », « Gunsmith », « General Supplies »…). Ce qu'il vend vraiment est appris en jeu à l'ouverture du marchand et gardé dans les réglages du module `Ammo` (`vendors`), qui l'emportent sur l'import.

## Guides sur mesure

`Data/Custom.lua` et `Data/Custom/*.lua` des addons de faction (un fichier par guide, chacun dans le TOC), générés par `Tools/custom/compose.lua` depuis une recette (`Tools/custom/recipes/*.lua`) :

```powershell
luajit Tools/custom/compose.lua Tools/custom/recipes/ilhron-56-60.lua [dossier forever-db] [SavedVariables du personnage]
```

La recette donne l'identifiant, le titre, la faction, les classes, la tranche de niveaux, le fichier de sortie, le rapport (`docs/reports/`) et les **sections**, dans l'ordre : une tranche d'un guide importé (`guide`, `from`, `to`, numéros d'étapes) ou des étapes écrites à la main (`steps`). Le guide composé :

- garde les fiches de maîtres de sa faction et de ses classes, et renumérote les `candidates` ;
- retire les quêtes dont un objectif dépend d'un **butin incertain**, et celles qui en dépendent par leurs prérequis. Un objet est sûr s'il vient d'un objet du monde, ou s'il tombe à 100 % d'un monstre normal (d'un élite ou d'un boss, seulement s'il n'en faut qu'un), sans trop de sources à taux partiel. Un objet que forever-db ne connaît pas est sûr s'il est donné par une quête ou si Polestar ne le fait prendre que sur des objets. Sont aussi retirées les quêtes répétables, celles lancées par un objet incertain et les quêtes de groupe, d'élite, de donjon et de raid. `exclude` et `allow` de la recette forcent le choix ;
- avec `solo = true`, retire aussi les quêtes où il faut tuer un élite (objectif `group.kind = "elite"` sans `near`), le contenu de groupe, de donjon ou de raid, et les quêtes que Polestar réserve aux groupes (condition `when` `group`). Les quêtes au milieu d'élites (`near`) restent ;
- avec `honorIgnored = true` et les SavedVariables, retire les quêtes ignorées en jeu et garde les quêtes de groupe auxquelles le joueur a répondu « la faire » ;
- avec `skipDone = true` et les SavedVariables, retire les quêtes rendues d'après les étapes faites des guides suivis (un guide terminé ne suffit pas : ses quêtes sautées passeraient pour rendues). Une quête qui en suit une déjà rendue reste ;
- avec `gold = { level, copperPerXP, minPerQuest }` (guide d'or au niveau maximum), estime l'or de chaque quête : l'argent de la récompense quand forever-db le donne (`money_copper`, connu pour une partie des quêtes seulement), plus l'expérience convertie en argent au taux `copperPerXP` (pièces de cuivre par point, supposé : à vérifier en jeu). Une quête qui rapporte moins de `minPerQuest` est retirée, sauf si une quête qui la suit sur le trajet rapporte assez ;
- retire les acceptations sans rendu plus loin, les étapes vidées, les trajets devenus inutiles et les objectifs `level` ;
- met dans une étape `when onquest` les objectifs placés avant l'acceptation de leur quête ;
- préfixe les `label` par la section (`s3:…`) et reprend les traductions de ses guides d'origine (`textsFrom`).

Le rapport liste les sections, les quêtes retirées et leur raison, les quêtes gardées, et un bilan d'expérience (quêtes et monstres des objectifs) depuis le niveau de départ, ou, avec `gold`, un bilan d'or estimé (argent connu des récompenses et expérience convertie, sans les objets donnés ni le butin). Avec les SavedVariables, il compte comme faites les quêtes des guides déjà finis ; en jeu, le guide saute de lui-même les quêtes rendues.

## Expérience des quêtes

`Data/Imported/Polestar/QuestXP.lua`, généré par `Tools/import/questxp.py` depuis forever-db (`quest.jsonl`) :

```lua
DB.questXP = { [2] = 245030 }        -- [quête] = xp * 100 + niveau de la quête
DB.questXPByLevel = { [30] = 2450 }  -- médiane de l'expérience des quêtes de ce niveau
```

- `xp` : expérience du rendu au niveau de la quête ; 0 quand forever-db ne la donne pas (la médiane du niveau en tient lieu).
- Sert à la prévision de niveau du guide (`Modules/Guide/Pace.lua`) : l'expérience est réduite comme dans le jeu quand le personnage dépasse la quête de 6 niveaux ou plus (80, 60, 40, 20, puis 10 %).

## Import

```powershell
.\Tools\import\run.ps1    # télécharge, convertit, puis lance luacheck et les tests
```

1. `fetch.ps1` télécharge le commit de Polestar indiqué dans `polestar.lock` (extraction partielle, en cache dans `Tools/import/cache/`, ignoré par git). Il met aussi de côté, dans `cache/polestar-loot/`, le `Polestar_ItemDB/Forever.lua` et sa notice du commit `loot` (Polestar `lootversion`, 0.4.2.2) : Polestar a retiré en 0.4.3 le butin des boss et les objets fabriqués de ForeverLevelingBiS, que `dungeons.py` reprend de là.
2. `import.lua` exécute les fichiers compilés de Polestar dans un environnement isolé (sans accès aux fichiers ni au système, bytecode refusé), vérifie le numéro de format, lit les étapes que les guides hors montée de niveau portent en une chaîne de code (`stepsSrc`, depuis Polestar 0.4.3 ; même environnement vide, bytecode refusé, nombre d'étapes vérifié), convertit, écrit les fichiers, puis les relit pour comparer avec la source. Toute fonction `Polestar.*` inconnue arrête l'import : c'est le signe d'un changement de format. Une licence de pack autre que GPL-3.0-only l'arrête aussi. Chaque fichier généré rappelle le copyright et la licence de Polestar, et l'import recopie sans modification les notices de Polestar dans un `LICENSE-DATA.txt` à côté des données (voir [DATA_SOURCES.md](DATA_SOURCES.md#obligations)).
3. Le rapport [`Tools/import/last-import.md`](../Tools/import/last-import.md) donne les totaux, la couverture des noms et les avertissements.
4. `gear.lua` exécute `Gear/Weights.lua` et `Gear/SpecData.lua` de Polestar dans un environnement isolé, écrit les [poids de stats](#poids-de-stats) et recopie la notice de ces données (wowsims, MIT) dans `Gear-LICENSE-DATA.txt`.
5. `dungeons.py` (Python, lancé avec `-I`) lit forever-db (`forever-db/data/*.jsonl`), `Polestar_ItemDB` (`Items.lua`, `Forever.lua`) et le butin mis de côté par `fetch.ps1`, écrit les [donjons](#donjons) et recopie les notices (`ForeverDB-NOTICE.md`, `ItemDB-LICENSE-DATA.txt`, qui reçoit aussi la notice MIT de ForeverLevelingBiS pour le butin).
6. `questxp.py` lit `forever-db/data/quest.jsonl` et écrit l'[expérience des quêtes](#expérience-des-quêtes).

Les cartes des donjons ont leur propre import, hors de `run.ps1` (il lit DungeonJournal installé, pas Polestar) :

```powershell
luajit Tools/import/dungeonmaps.lua    # dossier de DungeonJournal en argument, sinon celui de WoW Forever
```

Il découpe la table `FDJ.DUNGEON_MAPS` dans `Core/Journal.lua` et l'évalue sans aucune globale, exécute `Data/Dungeons.lua` et `Data/RunLogEncounters.lua` (numéros de rencontre des boss) dans un environnement isolé, écrit les [cartes des donjons](#cartes-des-donjons), les relit, et écrit le rapport [`Tools/import/dungeonmaps-report.md`](../Tools/import/dungeonmaps-report.md) (totaux, étages de Santiago Reyes, boss sans PNJ ou sans position, numéros de rencontre sans boss sur la carte). À relancer après chaque mise à jour de DungeonJournal, puis `Tools\check.ps1`.

L'import est **reproductible** : deux exécutions sur le même commit produisent des fichiers identiques, ce qui rend les différences lisibles dans git.

Pour importer une nouvelle version de Polestar : modifier `commit`, `date` et `version` dans `polestar.lock`, relancer `run.ps1`, relire le rapport et la différence. Si le `format` change, revoir la conversion avant de modifier `polestar.lock`.

### Extraction de la carte

```powershell
.\Tools\worldmap\run.ps1    # extrait, décode, génère, puis lance luacheck et les tests
```

Les textures des zones inexplorées viennent des tables `WorldMapOverlay` et `WorldMapOverlayTile` du client installé. Outils de développement, jamais livrés ; versions figées dans `Tools/worldmap/worldmap.lock` ; tout ce qui est téléchargé ou extrait va dans `Tools/worldmap/cache/` (ignoré par git). Nécessite le SDK .NET 10.

1. Vérifie que la version installée (`.build.info`, produit `wowf`) est celle de `worldmap.lock` : les définitions de WoWDBDefs doivent la couvrir.
2. Compile **TACTTool** ([TACTSharp](https://github.com/wowdev/TACTSharp), MIT), qui lit les deux tables dans le stockage CASC de l'installation, en lecture seule. Mettre en pause un téléchargement du jeu en cours est conseillé.
3. `Export` ([DBCD](https://github.com/wowdev/DBCD), MIT, avec les définitions de [WoWDBDefs](https://github.com/wowdev/WoWDBDefs)) les décode en TSV.
4. `generate.lua` vérifie que la grille de tuiles de chaque superposition est complète et conforme à sa taille, écrit `MapOverlays.lua`, le relit pour comparer, et écrit le rapport [`Tools/worldmap/last-import.md`](../Tools/worldmap/last-import.md) (superpositions sans tuiles, superpositions conditionnelles, avertissements).

Après un patch du jeu : vérifier que WoWDBDefs couvre la nouvelle version, mettre à jour `build` (et au besoin `wowdbdefs_commit`) dans `worldmap.lock`, relancer `run.ps1` et relire la différence.

### Transformations

| Polestar | NextStep |
|---|---|
| Races `Human`, `Scourge`, `NightElf`… | `HUMAN`, `SCOURGE`, `NIGHTELF`… |
| `next` texte | `next` liste |
| `npcName`, `itemName`, `objName`, `spellName`, `factionName`, titre de quête, `preTitles`, `from` | Tables de noms anglais (retirés des objectifs) |
| `names` du guide | Tables de noms ; seules les variantes différentes restent dans `guide.names` |
| `candidates` (fiches partagées) | `guide.pool` + indices |
| `author`, `pack`, `written`, `zoneName` | Retirés (`written` se recalcule à partir des noms) |
| Noms et textes français | Seuls ceux que les guides utilisent |

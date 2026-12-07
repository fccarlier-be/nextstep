# Conception de NextStep

Ce document consigne les décisions de conception prises avant le développement. Il sert de référence : toute modification importante d'une décision doit être reportée ici et dans le [CHANGELOG](../CHANGELOG.md).

Les points marqués **[À vérifier]** dépendent du comportement réel du client et seront tranchés lors de la phase 1 de la [feuille de route](ROADMAP.md).

## Sommaire

1. [Contexte technique](#1-contexte-technique)
2. [Principes](#2-principes)
3. [Architecture](#3-architecture)
4. [Données](#4-données)
5. [Moteur du guide](#5-moteur-du-guide)
6. [Métiers](#6-métiers)
7. [Items](#7-items)
8. [Interface du guide](#8-interface-du-guide)
9. [Module UI](#9-module-ui)
10. [Idées à l'étude](#10-idées-à-létude)

---

## 1. Contexte technique

WoW Forever est un client officiel Blizzard au contenu de style Classic, construit sur le **moteur moderne** (base 12.0).

| Élément | Valeur |
|---|---|
| Numéro d'interface | `16001` (patch 1.60.1) |
| Nom de code / suffixe TOC | `Camelot` → `NextStep_Camelot.toc` (le nom pourrait changer) |
| `WOW_PROJECT_ID` | `WOW_PROJECT_CAMELOT` |
| Lua | 5.1 modifié : pas de `goto`, pas d'opérateurs bit à bit natifs (bibliothèque `bit`), pas de `io`, `os`, `require` |
| API | Espaces de noms modernes (`C_Item`, `C_Spell`, `C_Map`, `C_Container`, `C_QuestLog`, `C_TooltipInfo`…). Beaucoup d'anciennes fonctions globales n'existent plus (`GetItemInfo`, `GetSpellInfo`, `GetItemStats`, `UnitAura`, `GetContainerItemInfo`…) |
| Cartes | `uiMapID` du Classic (ex. forêt d'Elwynn = `1429`) |
| Dossier du jeu | `World of Warcraft\_forever_\` ; addons dans `_forever_\Interface\AddOns\` (créé au premier lancement) |

### Secret values

En combat, certaines valeurs transmises aux addons sont **secrètes** : leur type est normal (`number`, `string`), mais toute comparaison ou opération arithmétique provoque une erreur. Sont concernés notamment `UnitHealth`, certains noms d'unités et certains booléens (`UnitExists`, `UnitCanAttack`). `COMBAT_LOG_EVENT_UNFILTERED` n'est pas utilisable.

Règles pour NextStep :
- ne jamais comparer ni calculer sur une valeur potentiellement secrète ;
- la transmettre telle quelle aux widgets (`StatusBar:SetValue`, textes) ;
- tester avec `issecretvalue` quand la fonction existe.

### Actions protégées et combat

- Vérifier `InCombatLockdown()` avant de montrer, cacher ou déplacer un cadre protégé ; différer à `PLAYER_REGEN_ENABLED`.
- Ne jamais écrire d'attributs sécurisés sur les cadres Blizzard.
- Un appel bloqué peut échouer sans erreur Lua : le client affiche « Interface action failed because of an AddOn ».

---

## 2. Principes

1. **Un seul addon** pour l'utilisateur (éventuellement découpé en sous-dossiers chargés à la demande, livrés ensemble).
2. **Aucune donnée envoyée** : pas d'enregistrement de session, pas d'application compagnon.
3. **Améliorer l'interface Blizzard, ne pas la remplacer** ; activer d'abord les options natives quand elles existent.
4. **Les faits sont séparés des routes** ; le moteur ne connaît pas l'origine des données.
5. **Toute logique de jeu dans les données, pas dans le code** quand elle peut changer (seuils, bonus raciaux, prix…).
6. **Identifiants plutôt que noms** : l'addon fonctionne quelle que soit la langue du client.

---

## 3. Architecture

```
addon/                       -- les dossiers d'addon, seuls livrés aux joueurs
├── NextStep/                -- cœur + données communes, toujours chargé
│   ├── NextStep.toc
│   ├── Core/                -- initialisation, événements, sauvegardes, modules, options, commandes
│   ├── Libs/                -- LibStub, CallbackHandler, HereBeDragons
│   ├── Locales/             -- traductions (les clés sont les textes anglais)
│   ├── Data/
│   │   ├── Imported/        -- généré par le script d'import, jamais modifié à la main
│   │   └── Overrides/       -- corrections et ajouts NextStep, appliqués en dernier
│   └── Modules/
│       ├── Guide/           -- moteur, état du joueur, navigation, fenêtre et flèche du guide
│       ├── Professions/
│       ├── Items/
│       └── UI/
├── NextStep_Alliance/       -- données Alliance, gardées pour un personnage Alliance
├── NextStep_Horde/          -- données Horde, gardées pour un personnage Horde
├── NextStep_Nav/            -- calculateur de chemins à pied (Polestar), chargé à la demande
├── NextStep_Nav_EK/         -- cartes de marche des Royaumes de l'Est, chargées par lui
└── NextStep_Nav_Kalimdor/   -- cartes de marche de Kalimdor, chargées par lui
Tools/                       -- scripts de développement et d'import (non livrés)
tests/                       -- tests hors jeu et simulation de l'API du jeu
docs/
```

### Fichiers TOC

Un seul fichier `NextStep.toc` par addon, **sans suffixe de version** (`_Camelot`) : NextStep ne vise que Forever, et un suffixe dont le nom pourrait changer avant la sortie serait un risque inutile. Polestar fait le même choix. `## Interface: 16001`.

### Cœur

| Fichier | Rôle |
|---|---|
| `Core/Init.lua` | Espace de noms `ns` (seule globale : `NextStep`), `ns:Print`, `ns.SafeCall` |
| `Core/Errors.lua` | Relevé des erreurs Lua : enveloppe le gestionnaire d'erreurs du jeu (`seterrorhandler`, comme BugGrabber ; le précédent reçoit toujours l'erreur), note celles dont le texte ou la pile cite `AddOns/NextStep*`, et les actions bloquées (`ADDON_ACTION_BLOCKED`/`FORBIDDEN`), dans `NextStepDB.errors` : message, pile (12 lignes), nombre, première et dernière heure, version ; 50 erreurs différentes au plus. Chargé juste après `Init.lua` : les erreurs du chargement attendent la lecture des sauvegardes. `/ns errors` |
| `Core/Locale.lua`, `Locales/*.lua` | Table `ns.L` ; une clé sans traduction s'affiche telle quelle (anglais) |
| `Core/Events.lua` | Un seul cadre écoute le jeu ; abonnés identifiés par un propriétaire ; messages internes ; erreur d'un abonné isolée des autres |
| `Core/Storage.lua` | `NextStepDB` (compte) et `NextStepCharDB` (personnage), numéro de schéma, migrations, valeurs par défaut |
| `Core/DB.lua` | Couche d'accès aux données : guides, noms, traductions, rendu des textes (voir [DATA_FORMAT.md](DATA_FORMAT.md)) |
| `Core/Modules.lua` | Registre des modules : cycle `OnInitialize` → `OnEnable` / `OnDisable`, état mémorisé, détection des addons concurrents |
| `Core/Factions.lua` | Chargement de l'addon de faction ; message `NEXTSTEP_FACTION_LOADED` |
| `Core/Options.lua` | Panneau dans Options > AddOns (API `Settings`) : une case par module, sa description et ses réglages (`module:BuildOptions`) |
| `Core/Slash.lua` | `/ns` et `/nextstep` : `help`, `version`, `modules`, `enable`, `disable`, `options` ; les modules ajoutent leurs commandes (`guide`, `arrow`, `radar`) |
| `Core/Boot.lua` | `ADDON_LOADED` → sauvegardes, modules, options ; `PLAYER_LOGIN` → faction, activation des modules |

### Chargement par faction

Le cœur et les données communes (classes, métiers, réputations, zones, PNJ neutres) sont toujours chargés. `NextStep_Alliance` et `NextStep_Horde` sont chargés par le client au démarrage, juste après le cœur ; chacun s'arrête à sa première ligne si le personnage est de l'autre faction (`NextStep.Factions:Wants`), et ses guides ne sont pas enregistrés : le fichier est lu par le client, puis oublié. Un personnage dont la faction n'est pas encore connue garde les deux. Ils ne sont plus chargés à la demande (2026-11-29) : `C_AddOns.LoadAddOn`, appelé par l'addon, fait envoyer `ADDON_LOADED` dans l'exécution de l'addon, ce qui souillait le mode Édition et le suivi d'objectifs de Blizzard (« GetAuraDataByIndex() […] tainted by 'NextStep_Alliance' »).

**[À vérifier]** La race Skyborne existe dans les deux factions : s'assurer que la faction est connue au moment du chargement.

### Couche d'accès aux données

Le moteur n'accède jamais directement aux tables de données ; il passe par `ns.DB` (`DB:GetGuide(id)`, `DB:IterateGuides(filter)`, `DB:GetName(kind, id)`, `DB:Render(text)`…). Changer de source, de format ou de stratégie de chargement ne touche que cette couche.

### Modules

Chaque module (et chaque sous-module UI) s'enregistre auprès du cœur, peut être activé ou désactivé dans les options, et se désactive s'il détecte un addon concurrent (Bagnon, ElvUI…), en le signalant.

---

## 4. Données

Les sources et licences sont détaillées dans [DATA_SOURCES.md](DATA_SOURCES.md).

Le format exact des fichiers, la couche d'accès `ns.DB` et la procédure d'import sont décrits dans [DATA_FORMAT.md](DATA_FORMAT.md). Les principes :

- **Import, pas dépendance** : les guides compilés de Polestar sont convertis par `Tools/import/import.lua`, exécutés dans un environnement isolé. Le numéro de format est vérifié (`format = 11` au 2026-11-22) : un format inconnu est refusé plutôt que de produire des données fausses. L'import est reproductible et consigne la version source.
- **Structure** : guide → étapes → objectifs. Chaque étape regroupe les objectifs à accomplir ensemble au même endroit. Le vocabulaire (types d'objectifs `accept`, `turnin`, `kill`, `collect`, `goto`…, conditions `when`, restrictions `only`, `along`, `label`, `skipto`) est celui de Polestar, pour que l'import reste quasi direct.
- **Races et classes en jetons** (`HUMAN`, `SCOURGE`, `WARRIOR`…), jamais en masques de bits : les ID raciaux de Skyborne (95, 96) dépassent 32 bits, la limite de la bibliothèque `bit` de Lua 5.1.
- **Pas de noms dans les guides** : les textes contiennent des emplacements `{genre:id}`, remplacés à l'affichage par le nom dans la langue du client (traduction importée, puis nom fourni par le client, puis anglais).
- **Coordonnées en pourcentage de carte, dans leur repère d'origine** : les coordonnées marquées `f = "e"` sont dans le repère *era* du Classic et sont **converties en jeu**, car les repères des cartes de Forever ne sont connus que du client. Les repères *era* sont importés (`DB.mapFrames.era`).
- **Seules les données utilisées sont importées** : les guides, les noms qu'ils citent et leurs traductions. Les statistiques d'items (phase 6) et les faits de forever-db pour le mode conseil (phase 10) seront importés avec les modules qui en ont besoin.

### Noms appris

Polestar ne traduit qu'une partie des noms de PNJ. Le module **Noms appris** (`Modules/Names.lua`) complète les traductions avec les noms que le client affiche :

- **Actif par défaut sur tous les clients non anglais**, désactivable dans les options. Sur un client anglais, il ne fait rien (les noms importés sont complets).
- **Sources** : cible, survol, nameplates, dialogue avec un PNJ (dialogue, quête, marchand, maître). L'identifiant du PNJ est lu dans son GUID (`Creature-0-…-<id>-…`), le nom avec `UnitName`.
- **À la demande** : le nom d'un PNJ jamais croisé est demandé au client par son infobulle (`C_TooltipInfo.GetHyperlink("unit:Creature-0-0-0-0-<id>-…")`), une seule fois par session. **[À vérifier]** sur Forever.
- **Jamais en combat**, et toute valeur secrète est ignorée.
- **Priorité** : le nom vu en jeu passe **avant** la traduction importée, car c'est celui que le jeu affiche réellement.
- **Stockage** : sauvegardes du compte (`NextStepDB.modules.Names.learned[locale]`), partagées par tous les personnages. Rien n'est envoyé.
- **Désactiver** arrête la collecte ; les noms déjà appris restent utilisés jusqu'à ce qu'on les efface (bouton « Oublier les noms appris »).

Ce n'est pas un enregistrement d'activité : seule une correspondance identifiant → nom est conservée.

---

## 5. Moteur du guide

Fichiers : `Modules/Guide/Conditions.lua` (à qui s'adresse une étape, dans quel état), `Goals.lua` (état d'un objectif selon son type), `Engine.lua` (parcours du guide), `Guide.lua` (module : guide actif, progression sauvegardée). Le moteur est **pur** : il ne lit jamais le jeu, il interroge un objet « état du joueur ». Dans les tests, c'est une simulation (`tests/player.lua`) ; en jeu, ce sera l'API du client, branchée en phase 4 avec les événements.

### Règles fondamentales

1. **L'étape courante est calculée, jamais stockée.** À chaque recalcul, le moteur parcourt le guide depuis le début et s'arrête à la première étape qui retient le joueur.
2. **Une étape dépassée garde son résultat** (faite, hors sujet, sautée, en chemin), comme dans Polestar : une étape « achète de l'eau » passée parce que les sacs étaient pleins ne revient pas quand l'eau est épuisée. Ces résultats sont mémorisés **par clé stable**, jamais par position : le `label` de l'étape, sinon la signature de ses premiers objectifs (type, quête, PNJ, objet). Ajouter ou déplacer une étape dans une nouvelle version d'un guide ne fausse donc pas la progression.
3. **Les choix du joueur sont sauvegardés** de la même façon : étapes ignorées, validations manuelles, réponses aux quêtes de groupe.
4. **Rien n'est mémorisé tant que le journal de quêtes n'est pas lu** (juste après la connexion), pour ne pas enregistrer des étapes comme hors sujet à tort.

### États d'une étape

| État | Signification |
|---|---|
| `current` | L'étape courante |
| `ahead` | Après l'étape courante ; ses objectifs sont déjà évalués (étape faite en avance) |
| `done` | Ses objectifs non facultatifs sont accomplis |
| `na` | Hors sujet : autre race ou classe, condition `when` fausse au passage, ou tous ses objectifs hors sujet |
| `skipped` | Ignorée par le joueur (réversible) |
| `jumped` | Sautée par un `skipto` du guide (réversible) |
| `along` | Étape « en chemin » : la route ne s'y arrête pas, ses objectifs ouverts sont listés sous l'étape courante, jusqu'à l'étape indiquée ou jusqu'à ce qu'ils soient faits |
| `ask` | La route attend la réponse du joueur pour une quête de groupe (la faire ou la passer) |

### États d'un objectif

| État | Signification | Retient l'étape |
|---|---|---|
| `done` | Accompli (ou implicite : un déplacement est accompli dès qu'un objectif suivant de l'étape l'est) | Non |
| `todo` | À faire | Oui |
| `blocked` | À faire mais impossible pour l'instant : niveau insuffisant pour accepter une quête, ou quête à rendre dont les objectifs ne sont pas remplis (la ligne dit lesquels, d'après le journal) | Oui (l'étape affiche la raison) |
| `manual` | Invisible pour l'addon (parler à un PNJ, voir un maître, utiliser un objet sans quête) : validé par le joueur ou par un événement du jeu | Oui |
| `na` | Hors sujet ou plus disponible : quête fermée par une quête exclusive, prérequis manquant, quête dont l'acceptation a été ignorée ou sautée | Non |
| `info` | Simple note | Non |

Un objectif `optional` ne retient jamais l'étape.

**Prérequis manquant ou quête fermée : hors sujet plutôt que bloqué.** Un prérequis que la route n'apporte plus ne viendra jamais : bloquer le guide indéfiniment serait pire. Seul le niveau bloque, car il finit toujours par venir.

**Une quête écartée emporte ses objectifs** : si l'acceptation d'une quête est ignorée, sautée ou hors sujet, sa remise et ses objectifs plus loin le sont aussi, sauf si le joueur a quand même la quête dans son journal.

### Quête abandonnée

Le guide **ne recule pas tout seul** : une étape dépassée reste dépassée (règle 2), et un abandon peut être volontaire. Le moteur signale la quête abandonnée (acceptée dans une étape dépassée, absente du journal, et rendue plus loin dans le guide) ; l'interface propose de revenir à l'étape d'acceptation (`Guide:Reopen`).

### Conditions et sauts

Sémantique de Polestar (voir [DATA_FORMAT.md](DATA_FORMAT.md#conditions-when)) :
- `only` (race, classe, faction) est vérifié à chaque recalcul ; `when` est vérifié tant que l'étape n'est pas dépassée, puis son résultat est gardé. Une étape réactivée par le joueur s'applique ensuite quelles que soient ses conditions `when`.
- `skipto` est vérifié **à l'arrivée** sur l'étape, si elle n'est pas déjà faite : le bloc jusqu'à l'étape nommée est sauté, une fois pour toutes. Réactiver l'étape qui a déclenché le saut annule ce saut définitivement.
- `when done <label>` est vrai si l'étape nommée a été réellement faite (ni ignorée, ni sautée, ni hors sujet).
- Quête de groupe sans réponse : la route attend à l'étape et pose la question ; une étape « en chemin » n'attend pas ; une quête déjà rendue ne demande rien. Plusieurs quêtes de groupe sur une même étape : une question à la fois, pour la première sans réponse.
- Format 10 et 11 de Polestar : `taxi` (point de vol connu, relevé à la carte des vols ; un point jamais vu compte comme inconnu, ce qui choisit entre l'étape « en vol » et l'étape « à pied ») et `rep` (rang auprès d'une faction, avec ses points éventuels). Les conditions `buff`, `equipped` et `indoors`, inutilisées par les guides importés, restent inconnues : l'étape s'affiche.
- Objectifs du format 11 : `either` (au choix : dès que l'un est fait, les autres ne concernent plus le personnage, et une quête au choix non prise est mise de côté avec ses suites), `upto` (objectif fait quand la ligne du journal compte N), `rep` avec `points` (N points dans le rang, ou un rang plus haut), `auction` (achat à l'hôtel des ventes, compté dans les sacs comme un achat).

### Modes

- **Strict** : une seule étape à la fois.
- **Libre** : les objectifs ouverts de l'étape courante et des étapes suivantes au même endroit (même carte), au plus 6 étapes, jusqu'à un trajet en vol ou par la pierre de foyer. L'interface les trie par distance.

Les deux modes utilisent **le même moteur** ; seul l'affichage change.

### Détours et conseils

| Situation | Réaction |
|---|---|
| Quête du journal que le guide ne cite pas | Listée comme « détour », sans contredire le joueur |
| Étape faite en avance | Validée automatiquement en y arrivant |
| Retour après un détour | Reprise à la première étape non faite |
| Personnage plus haut que le guide | Signalé (`advice.overleveled`), avec le nombre de quêtes grises à venir (`advice.greyAhead`, formule du Classic) |
| Niveau insuffisant | Étape bloquée avec le niveau requis |
| Quête à rendre aux objectifs pas remplis (ramassage d'un passage précédent oublié) | Rendu bloqué : « terminez d'abord : Silex brut : 0/9 » |

### Enchaînement

- En fin de guide, le moteur renvoie les guides suivants (`next`) ; l'interface les propose (« Choisis ton chemin »). Dans les données importées, chaque guide a au plus un suivant.
- **Guide de départ** : `Guide:Suggest` propose les guides de leveling de la faction et de la classe du personnage, à son niveau. La race n'exclut aucun guide : on peut commencer dans la zone de départ d'une autre race. Ordre : le guide de la zone où se trouve le joueur (carte actuelle ou l'une de ses parentes), puis ceux de sa race, les guides communs, et ceux des autres races.
- **Quêtes de classe** : `Guide:ClassGuides` retient les guides de la catégorie `Class` de la classe, de la faction et de la race du personnage, de leur niveau minimal jusqu'à 5 niveaux au-delà du maximal, sauf ceux terminés (`char.completed`) ou dont le personnage connaît déjà les sorts appris (`reward`). La fenêtre en propose deux au plus, sous l'étape (ou sous les guides de départ) ; un clic lance la quête de classe et mémorise le guide de leveling (`char.returnTo`), proposé à la fin (« Reprendre : … »). Exemple : « Dresser une bête » du chasseur au niveau 10.
- Un guide actif remplacé dans Polestar (identifiant retiré) est abandonné à la connexion.
- **Mode conseil** (phase 10) : sans route active, les zones et les quêtes adaptées au niveau, à la race et à la classe. **Réalisé** (`Modules/Guide/Advice.lua`, données `Data/Imported/Polestar/AdviceQuests.lua` : 3 997 quêtes de forever-db prises hors instance) : une quête est proposée si elle est pour la faction, la race et la classe du personnage, ni grise ni plus de 3 niveaux au-dessus, pas faite ni dans le journal, et ses prérequis rendus. Sans guide suivi, la fenêtre du guide liste les 5 plus proches (« Quêtes à prendre près de vous », distance) ; un clic pointe la flèche vers le donneur. Onglet **Zones** du journal (`Modules/Guide/Zones.lua`) : les zones, celles du niveau en tête, avec le nombre de quêtes à prendre ; pour la zone choisie, sa tranche, ses guides de leveling (à suivre), les donjons dont l'entrée s'y trouve (ouvre l'onglet Donjons), et ses quêtes disponibles avec leur donneur.

### Recalcul

`Guide:Refresh` évalue le guide actif, mémorise les étapes dépassées et envoie le message `NEXTSTEP_GUIDE_UPDATED` (le résultat complet, ou `nil` sans guide suivi) à l'interface. Il est déclenché par les événements du jeu (`Modules/Guide/Live.lua`) : quêtes (acceptées, rendues, mises à jour), niveau, expérience, zone, sacs, compétences, sorts, réputations, argent. Les rafales d'événements sont regroupées en un seul calcul (0,1 s). Un minuteur d'une seconde ne recalcule le guide que si un objectif ouvert dépend de la position (`goto`, `explore`) ; sinon, il ne fait que mettre à jour la cible la plus proche.

**État du joueur** (`Modules/Guide/State.lua`) : il répond au moteur avec l'API du jeu, comme le joueur simulé des tests. Journal de quêtes, objets, compétences et sorts sont gardés en cache, vidé par catégorie selon l'événement reçu. Le journal n'est considéré comme lu qu'après le premier `QUEST_LOG_UPDATE` : avant, rien n'est mémorisé. Les régions (`InArea`, `BoundAt`) sont comparées par leur nom, celui du client puis celui du guide. Les points de vol connus sont relevés à chaque ouverture de la carte des vols et sauvegardés par personnage. Toute valeur secrète est ignorée.

**[À vérifier]** `C_QuestLog` (`GetInfo`, `GetQuestObjectives`, `IsQuestFlaggedCompleted`), `GetSkillLineInfo` et le nom des lignes de compétence, `C_Reputation`, `GetBindLocation`, `C_TaxiMap.GetAllTaxiNodes`, valeurs secrètes en combat.

### Vérification

En plus des scénarios unitaires (`tests/spec/engine_spec.lua`, `guide_spec.lua`), un **joueur automatique** (`tests/autoplay.lua`) parcourt chaque guide importé, pour chaque faction, en faisant ce que demande l'étape courante : chacun doit aller jusqu'au bout. C'est le garde-fou contre une régression du moteur ou un changement de données après un import.

---

## 6. Métiers

### Conseiller

Un score par métier, calculé à partir de trois tables de données :

```lua
NS.DB.professionAdvice = {
    race  = { GNOME = { ENGINEERING = 3 }, TAUREN = { HERBALISM = 3 } },
    class = { MAGE = { TAILORING = 3, ENCHANTING = 2 } },
    goal  = { LEVELING = { SKINNING = 2, MINING = 2 }, GOLD = { ... }, ENDGAME = { ... } },
}
```

- L'objectif (leveling, or, end game) se choisit dans les options.
- Le conseiller affiche les 2 ou 3 meilleures combinaisons avec leurs raisons ; le joueur choisit.
- Métiers secondaires (secourisme, cuisine, pêche) conseillés à part.
- **[À vérifier]** Les bonus raciaux de Forever peuvent différer du Classic : ils sont dans les données, pas dans le code.

### Intégration à la route

Le moteur **assemble** à l'affichage la route de leveling et la route de métier (aucune route n'est écrite par combinaison de métiers) :

1. étapes de métier insérées (maître au bon niveau, composants quand on passe devant le vendeur), marquées « métier » et ignorables ;
2. choix de la zone suivante favorisant les ressources adaptées à la compétence ;
3. rappels contextuels (« cette zone a du fer, ta compétence te permet de le miner »).

Une session de farm peut basculer temporairement sur la route de métier ; le retour au leveling se fait là où le joueur en était.

**Réalisé** (`Modules/Professions/Professions.lua`, module `Professions`) : Forever n'a plus `GetNumSkillLines`, donc la maîtrise vient des sorts connus (Apprenti à Artisan) et le rang des messages « Votre compétence en … augmente jusqu'à N » (`SKILL_RANK_UP`) et de la fenêtre du métier ; le guide s'en sert (`State:Skill`). Onglet **Métiers** du journal (et menu du bouton NextStep) : métiers appris avec rang et maîtrise, maîtrise suivante (compétence et niveau requis), routes de métier de Polestar à suivre d'un clic (guide annexe, le leveling est repris ensuite), conseiller (trois meilleures paires avec leurs raisons ; objectif leveling, or ou fin de jeu au clic ; tables `Professions.ADVICE`). Dans la fenêtre du guide : « Herboristerie 75/75 : apprenez Compagnon chez le maître ». Ajoutés ensuite : **où farmer** (`Professions.FARMING`, faits du Classic : par tranche de compétence, ressources et zones ; dépeçage : niveau maximal des bêtes) dans l'onglet Métiers ; ressources de chaque zone pour les métiers du personnage dans l'onglet Zones (choix de zone) ; dans la fenêtre du guide, « Ici, à récolter : … » pour la zone où il se trouve et un clic sur le rappel du maître ouvre l'onglet Métiers. **[À vérifier]** zones et ressources remaniées par Forever. Reste : des étapes de métier insérées dans la route elle-même (le guide signale, il n'ajoute pas d'étape).

### Points de récolte

Idée reprise de GatherMate2 (détection par le sort lancé et l'objet ciblé) ; code propre à NextStep, aucune donnée reprise (celles de GatherMate2_Data sont extraites de Wowhead).

- Chaque récolte (herbe, minerai, coffre, banc de poissons…) est enregistrée automatiquement : carte, coordonnées, type de ressource. Les points très proches sont fusionnés.
- Affichage sur la carte et la minimap (HereBeDragons), filtrable par type ; utilisé par les routes de métier pour « où farmer ».
- Données au niveau du compte, partagées entre les personnages du joueur ; rien n'est envoyé.
- **[À vérifier]** Détection fiable d'une récolte (sort lancé, butin, nom de l'objet ciblé).
- **Réalisé** (`Modules/UI/Gathering.lua`, module `Gathering`) : `UNIT_SPELLCAST_SENT` donne le nom de l'objet ciblé et le sort (Cueillette, Minage, Ouverture, reconnus par leur nom pour tous les rangs), `UNIT_SPELLCAST_SUCCEEDED` du même lancer confirme ; position monde du joueur (`UnitPosition`), points du même nom à moins de 15 m fusionnés (compteur). Affichage sans HereBeDragons, avec le placement des repères du guide : icônes sur la minimap (rotation, minimap carrée) et sur la carte du monde (infobulle : nom et nombre de récoltes), filtres herbes / filons / coffres dans les options. Reste : « où farmer » dans les routes de métier.

---

## 7. Items

### Calcul du score

`Modules/Items/Score.lua` est **le seul** endroit où le score est calculé : capacité à porter l'objet (armure, bouclier, relique, arme autorisée à la classe, compétence d'arme apprise, ambidextrie, niveau ; armure plus lourde à partir du niveau 40), puis somme pondérée des stats selon la spécialisation et la tranche de niveaux, plus les traits raciaux (spécialisation d'arme, multiplicateurs de stats). Algorithme adapté de Polestar (`Gear/Gear.lua`, GPL-3.0-only).

- **Stats** : celles du client, `C_Item.GetItemStats` (chiffres propres à Forever, y compris les suffixes aléatoires). La base d'items de Polestar n'est pas importée (800 Ko) : un objet affiché dans une infobulle, une récompense ou les sacs est toujours connu du client. Bonus « Équipé : » que le client ne liste pas (toucher, critique, puissance d'une école…) : complétés par les caractéristiques importées pour les objets connus de `DB.itemStats` ; les stats de base viennent toujours du client.
- **Poids** : `Data/Imported/Polestar/Gear.lua` (voir [DATA_FORMAT.md](DATA_FORMAT.md#poids-de-stats)) ; par classe et spécialisation, une table par tranche de niveaux (Polestar seul jusqu'au niveau 24 ou 39 pour la plupart des spécialisations, puis mêlé aux simulations de wowsims par tranches de dix niveaux). Les lanceurs de sorts et les druides gardent un petit poids de DPS d'arme ; en Farouche, 14 points de puissance d'attaque valent 1 DPS.
- **Comparaison** : bagues et bijoux remplacent le plus faible des deux ; une arme à deux mains se compare à main droite + main gauche ; une arme à une main face à une deux mains portée s'associe à la meilleure pièce des sacs pour l'autre main ; la main gauche frappe à moitié. Gain en pour cent du score de la pièce remplacée ; un emplacement vide est toujours une amélioration.

### Spécialisation

Détectée automatiquement (arbre de talents le plus rempli, `GetTalentTabInfo`), sinon la spécialisation habituelle de la classe pour monter en niveau ; **modifiable à la main** (bouton des options : automatique, puis chaque spécialisation). `/ns gear` affiche la spécialisation et la tranche de poids utilisées, `/ns gear <lien>` compare un objet. Import d'échelles Pawn envisagé plus tard.

### Fonctions

| Fonction | Décision |
|---|---|
| Récompenses de quête | Item conseillé **mis en évidence** avec la raison ; **jamais choisi automatiquement**. Sans amélioration : l'item le plus cher à revendre |
| Infobulles | Gain ou perte par rapport à l'équipement porté |
| Alerte d'amélioration | Au **centre de l'écran, légèrement au-dessus du milieu**, déplaçable ; **jamais en combat** (différée) ; seuil minimal réglable ; améliorations successives regroupées ; fermeture automatique ou clic droit |
| Items à ne pas rater | Par classe, spécialisation et tranche de niveaux, avec leur provenance ; mis en avant dans la route, proposés en détour, ou rattachés aux donjons recommandés |
| Jalons | Sacs, quêtes de classe, monture, sorts à apprendre (voir [Sorts à apprendre](#sorts-à-apprendre)) ; seuils dans les données |
| Butin des donjons | Récompenses de chaque donjon et de chaque boss ; améliorations pour la spécialisation mises en évidence avec le gain. Enrichit le journal des donjons natif s'il existe, sinon onglet du journal NextStep. Inspiré de DungeonJournal (« All Rights Reserved ») : code propre. AtlasLootClassic est incompatible (GPL-2.0 seule). Données : voir ci-dessous |

Réalisé (v0.3, `Modules/Items/`) : infobulles (« NextStep (Armes) : +12 % », porté, emplacement vide, niveau requis, ou raison en gris), récompenses (encart doré à droite de la fenêtre de quête et cadre sur le bouton conseillé), alerte (cinq objets au plus, clic gauche pour équiper hors combat, clic droit pour fermer, fermeture après 20 s réglable, chaque objet signalé une fois par personnage). Les trois se coupent séparément dans les options ; seuil par défaut : 2 %.

**Onglet Donjons** du journal (`Modules/Items/Dungeons.lua`, `/ns dungeons`, menu du bouton NextStep) : à gauche les donjons de la faction, ceux du niveau du personnage en tête ; à droite le donjon choisi :

- **Quêtes à prendre avant d'y aller** : celles qui concernent le personnage (faction, race, classe) et ne sont pas faites, avec leur état (à prendre, dans le journal, niveau requis, étape avant) et le gain de leur meilleure récompense. Si la quête termine une **suite de quêtes**, les étapes encore à faire sont listées dans l'ordre (prérequis « tous » puis « l'un d'eux », celui du journal en priorité ; les quêtes d'introduction sont laissées de côté), chacune avec son donneur et sa zone ; les suites après la quête sont citées (« Ensuite : … »). Un clic sur une quête ou une étape tourne la flèche vers le donneur (`Guide:PointTo`), jusqu'à l'arrivée. Pour la rendre au guide avant : clic droit sur la flèche, clic sur la ligne « Flèche : … » en tête de la fenêtre du guide, second clic sur la même ligne du journal, ou `/ns arrow`.
- **Butin des boss** : la sélection importée (taux de butin) et le butin **vu en jeu** (objets verts ou mieux du butin ouvert dans le donjon, rangés sous leur boss, au niveau du compte), chacun avec son gain pour la spécialisation.

**Onglet Équipement** (`Modules/Items/Upgrades.lua`) :

- **Prochains jalons** : sorts à apprendre maintenant et au prochain niveau utile (coût), quêtes de classe disponibles, sacs (emplacement vide ou sacs de moins de 10 places à partir du niveau 5), monte au niveau 40 (environ 90 po, part déjà économisée). Seuils dans `Items.MILESTONES`. **[À vérifier]** niveau et prix de la monte sur Forever.
- **Équipement à ne pas rater** : les objets de leveling (ForeverLevelingBiS) portables d'ici cinq niveaux qui amélioreraient l'équipement porté, triés par gain, avec leur provenance (quête et donneur, boss et donjon avec le taux, artisanat) ; un clic sur une quête pointe la flèche vers son donneur.
- **Dans la route** : sur les lignes « accepter » et « rendre » du guide, la récompense qui améliore l'équipement est signalée (« récompense +12 % »).

Les objets que le client n'a pas encore en cache sont notés avec les caractéristiques importées (`DB.itemStats`), le client prenant le relais dès qu'il les connaît. Aucune requête n'est envoyée au serveur pour un objet hors cache pendant un calcul (`C_Item.IsItemDataCachedByID`) : seules les lignes affichées demandent leurs objets. La liste « à ne pas rater » est calculée une fois (équipement, niveau, spécialisation ou quête rendue la refont, pas les objets reçus) ; une quête n'y compte que si son niveau est au plus 8 au-dessus du personnage, un donjon que s'il est à sa portée d'ici cinq niveaux, l'artisanat que pour les métiers du personnage.

**[À vérifier]** sur Forever : équiper depuis l'alerte (`C_Item.EquipItemByName`) ; noms des boutons de récompense (`QuestInfoRewardsFrameQuestInfoItem<n>`) ; signature de `GetTalentTabInfo` ; clés de `C_Item.GetItemStats` pour le toucher et le critique.

**Données du butin des donjons** (vérifiées sur Polestar 0.3.0) :

- `Polestar_ItemDB` (`Forever.lua`, provenance `d<pnj>x<chance>z<zone>`) : 411 butins de 135 boss dans 19 donjons, dont 4 propres à Forever, avec leur taux. Seuls les objets retenus par ForeverLevelingBiS y figurent (environ 3 par boss) : c'est une sélection, pas la table complète. Maraudon, le Temple englouti, les Profondeurs de Rochenoire et Haches-Tripes manquent ; Zul'Farrak n'a qu'un objet.
- forever-db (`item_source.jsonl`) : 38 105 sources, mais pour les boss seulement les objets de quête, tissus et consommables, aucune pièce d'équipement ; aucun point d'apparition en donjon.
- Conséquence : le module part de `Polestar_ItemDB`, l'objectif « améliorations pour ta spécialisation » étant couvert, et complète avec le **butin appris** : objets vus en ouvrant le butin d'un boss (`LOOT_OPENED`, PNJ source par `GetLootSourceInfo`), mémorisés au niveau du compte, comme les noms appris. La liste complète d'un donjon n'est donc pas garantie.

**[À vérifier]** Présence du journal des donjons (`EncounterJournal`) sur Forever ; s'il existe, il fournit la liste complète.

---

## 8. Interface du guide

**Style** : épuré, dans les couleurs de l'interface Blizzard.

### Fenêtre du guide

```
┌─ NextStep ─────────────── Elwynn 1-11 ─ ⚙ ─ ▾ ┐
│ ▶ Le camp des kobolds                          │
│   ☐ Tuer des Vermines kobolds       6/10       │
│   ☑ Ramasser de la viande de loup   8/8        │
│   ☐ (facultatif) Livre grignoté                │
│   ℹ Les kobolds creusent dans les vignes au    │
│     nord-est de l'abbaye.                      │
│ ────────────────────────────────────────────── │
│   Ensuite : Abbaye de Comté-du-Nord            │
│ ────────────────────────────────────────────── │
│ ⤷ Détours : 2 quêtes hors route                │
│ [Ignorer]  [Valider]            Strict ▸ Libre │
└────────────────────────────────────────────────┘
```

Déplaçable, redimensionnable, réductible à une ligne ; verrouillage, échelle, transparence, estompage en combat en option.

**Version v0.1** (`Modules/Guide/Window.lua`) : déplaçable par la barre de titre, réductible à cette barre, verrouillable, position mémorisée. Contenu :

- l'étape courante et ses objectifs (coche, case vide, croix pour un objectif bloqué avec la raison) ; en mode libre, les objectifs ouverts du même endroit ;
- le conseil de l'étape, les objectifs à faire en chemin, les quêtes abandonnées (clic pour reprendre), l'étape suivante, le nombre de détours, l'avertissement « niveau dépassé » ;
- un objectif « à valider » se valide d'un clic ;
- **Sur ta route** (« Ici aussi » avant le 2026-11-28) : les objectifs « accepter » (quête disponible, prérequis rendus) et « rendre » (quête terminée) que le guide place plus loin, quand leur PNJ est à moins de 40 mètres, ou quand passer le voir en allant vers l'objectif en cours coûte au plus `alongDetour` secondes de marche en plus (30 par défaut, réglable de 0 à 120 ; à vol d'oiseau, 7 mètres par seconde), comme les quêtes « en chemin » de Polestar. Aussi (2026-11-30) les objectifs « tuer » et « ramasser » d'une quête déjà dans le journal, encore à faire, que le guide place plus loin : leurs zones d'apparition (`spotsPacked`) comptent comme proches jusqu'à 80 mètres, sinon on retient le détour par la zone la plus avantageuse, avec la même limite ; les monstres de l'étape en cours et des objectifs en chemin n'y sont pas répétés. Chaque objectif dit l'étape où le guide le prévoit et le détour. La liste suit la position (vérifiée chaque seconde). Avertissement « sacs presque pleins » à 4 places libres ou moins ;
- au survol d'un objectif de quête, une infobulle donne son niveau, ses objectifs (texte du client, barrés une fois faits), le résumé et la description du journal de quêtes (lus en sélectionnant la quête un instant, la sélection du joueur est rendue) ; un clic ouvre le journal de quêtes du jeu sur la quête (`QuestMapFrame_OpenToQuestDetails`, sinon `QuestLogFrame`), hors combat. **[À vérifier]** journal de quêtes de Forever ;
- devant chaque objectif de quête, le **niveau de la quête coloré** selon l'écart avec celui du personnage, comme dans le jeu (`Labels.Difficulty`) : gris sous le niveau gris du jeu classique (aucun avant le niveau 6), vert, jaune de 2 niveaux en dessous à 2 au-dessus, orange à 3 ou 4 au-dessus, rouge à 5 ou plus ; le niveau vient du `qlvl` de l'objectif « accepter » de la quête ;
- la mention du contenu de groupe (élite, groupe de N, donjon, raid) ; les quêtes de classe disponibles, avec le retour au guide de leveling à leur fin ;
- **Ignorer** passe l'étape ; **Valider** valide ses objectifs « à valider », ou la passe s'il n'y en a pas ; **Strict / Libre** change de mode ;
- sans guide suivi, les trois premiers guides adaptés au personnage (clic pour commencer) ; à la fin d'un guide, les guides suivants ; pour une quête de groupe, Oui / Non.

**Formules traduites par modèle** (`Locales/GuideTexts_frFR.lua`, `DB:AddTemplates`) : quand un texte de guide n'a pas de traduction de Polestar, ses noms (`{npc:123}`…) deviennent `{1}`, `{2}`…, le modèle est cherché dans une table de formules récurrentes, puis les noms reprennent leur place (l'ordre peut changer). Les textes uniques (conseils, notes) sont traduits par NextStep dans `Locales/GuideNotes_frFR.lua` : `Tools/translate/export.lua` exporte, par faction et catégorie, les textes encore en anglais et leurs paragraphes ; chaque paragraphe est traduit à la même ligne d'un fichier `.fr.txt` ; `Tools/translate/build.py` recompose les notes à plusieurs paragraphes et refuse toute traduction qui ne garde pas exactement les mêmes noms (`{npc:123}`…). Fait au 2026-11-05 : leveling (585 textes) et classes (453) de l'Alliance. La liste des formules vient des textes non traduits les plus fréquents (environ 7 000 textes de guide sans traduction au 2026-11-05) ; vouvoiement, comme Polestar.

**Libellés** (`Modules/Guide/Labels.lua`) : les objectifs importés n'ont presque jamais de texte. Le libellé est construit à partir du type et des noms (« Accepter … », « Tuer … »). Pour un objectif de quête, le texte du client est préféré : il est traduit et donne la progression (« Vermine kobold tuée : 6/10 »).

Redimensionnement, échelle, transparence et estompage en combat viendront avec les compléments.

### Flèche

- En haut au centre ; **désactivable**.
- **Pause du guide** (v0.5.1, `Guide:SetPaused`, `char.paused` par personnage) : bouton de la barre de titre, `/ns pause`, menu du bouton NextStep, raccourci. En pause, la flèche, le tracé du chemin et les repères des cartes disparaissent ; le moteur suit toujours la progression et les annonces au groupe continuent. Un lieu choisi par le joueur (clic sur un donneur) passe outre le temps d'y aller (`Guide:Paused` est faux tant que `pointTarget` existe). Une ligne en tête de la fenêtre rappelle la pause (clic pour reprendre).
- Dessin plat et épuré (chevron avec contour sombre), couleur passant du doré Blizzard au vert dans la bonne direction, rouge-orangé à l'opposé ; rotation fluide ; distance et temps estimé ; coche à l'arrivée.
- Pour `kill` / `collect`, vise la zone de mobs la plus proche.
- **[À vérifier]** Position et orientation du joueur indisponibles en instance : flèche masquée en donjon.

**Version v0.1** (`Modules/Guide/Arrow.lua`) : texture de la flèche de la minimap, couleur verte (devant), dorée (de côté), rouge-orangé (derrière), distance, coche à moins de 5 mètres ; pas encore de temps estimé ni de dessin propre.

**Cible** : en mode strict, l'objectif ouvert le plus proche de l'étape courante (les facultatifs seulement s'il ne reste qu'eux, puis les objectifs en chemin) ; en mode libre, le plus proche de tous. Les points possibles d'un objectif sont sa position, les maîtres proposés au personnage (`candidates`, filtrés par classe et faction) et les zones d'apparition des mobs (`spotsPacked`) : le plus proche est choisi, et la cible est revue chaque seconde.

**Calculs** (`Modules/Guide/Navigation.lua`) : distance et direction se calculent en coordonnées monde, celles de `UnitPosition`. Les coordonnées « era » y passent directement par les cadres importés de Polestar (`DB.mapFrames.era`), les autres par `C_Map.GetWorldPosFromMapPos`. La conversion vers la carte du client (`C_Map.GetMapPosFromWorldPos`) ne sert qu'aux points sur la carte (complément v0.1.x).

**[À vérifier]** Axes de `UnitPosition` (nord, ouest) et cadres « era » des cartes que Forever a modifiées ; textures utilisées.

### Carte du monde et minimap

- **Repères de l'étape** (`Modules/Guide/Pins.lua`, code propre à NextStep) : tous les points des objectifs ouverts (position, maîtres proposés, zones d'apparition des mobs), jusqu'à 80 ; la cible de la flèche en doré et plus grande, les lieux en bleu, les zones de mobs en rouge (`Media/Pin.tga`, teinté, généré par `Tools/pins/textures.py`). Deux options, actives par défaut : minimap, carte du monde.
  - **Minimap** : calcul en coordonnées monde, comme la flèche ; échelle par `Minimap:GetViewRadius` (en secours, diamètres du client selon le zoom, dehors et en intérieur) ; rotation selon le regard si `rotateMinimap` est actif ; minimap ronde. Les points hors de la minimap sont cachés, sauf la cible, collée au bord. Mise à jour toutes les 0,05 s.
  - **Carte du monde** : fournisseur de données ajouté à `WorldMapFrame` (`MapCanvasDataProviderMixin`), rafraîchi à chaque changement de carte et de zoom ; boutons sur le canevas, de taille constante à l'écran, avec le libellé de l'objectif en infobulle. Projection par les bornes de la carte affichée, lues une fois par carte avec `C_Map.GetWorldPosFromMapPos`.
  - HereBeDragons n'est pas utilisé : le guide calcule déjà tout en coordonnées monde, et l'addon reste sans bibliothèque. **[À vérifier]** sur Forever : `Minimap:GetViewRadius`, minimap carrée, ajout d'un fournisseur à la carte du monde.
- En mode conseil : les donneurs des 30 quêtes disponibles les plus proches, en repères bleus sur la carte et la minimap (libellé : niveau, titre, donneur), et la flèche d'un clic.
- Waypoint natif (`C_Map.SetUserWaypoint`) en option. Ne pas utiliser `C_SuperTrack.SetSuperTrackedUserWaypoint`.
- **Zoom à la molette** sur la minimap et sur la carte du monde. **[À vérifier]** zoom natif de la carte sur Forever.
- **Niveau des zones** affiché sur la carte du monde (tranche de niveaux, couleur selon le niveau du joueur), en appui du conseil de zone suivante. Réalisé (module `ZoneLevels`) : tranche à droite du nom de la zone survolée sur la carte d'un continent, et en haut de la carte d'une zone ouverte ; tranches des guides de leveling (propres à Forever), sinon `C_Map.GetMapLevels`, sinon celles du Classic. **[À vérifier]** sur Forever : l'étiquette des zones de la carte (`Label:SetLabel`).

### Chemins à pied

**Réalisé (v0.5.0)** : un trait doré sur la minimap et la carte du monde suit le vrai chemin à pied jusqu'à la destination de la flèche (routes, cols, portes des villes), au lieu de la ligne droite.

- **Calculateur** : celui de Polestar (Polestar_Nav), parti de Shortest Path Forever de Cillian Berragan, avec les cartes de navigation de Leffe (GPL-3.0-or-later, voir `CREDITS.md`). `Tools/import/nav.py` le copie depuis la version de Polestar de `polestar.lock` dans trois addons chargés à la demande : `NextStep_Nav` (le calculateur, environ 2,5 Mo), `NextStep_Nav_EK` et `NextStep_Nav_Kalimdor` (les cartes, environ 37 et 49 Mo, chargées par le calculateur sur le continent du joueur). Seuls les noms globaux changent (`NextStepPathData`, `NextStep_NavEngine`...), pour que NextStep et Polestar installés ensemble ne partagent rien. Les deux crochets facultatifs vers les modules de Polestar (politique de danger, trajets connus) restent vides : le calculateur fonctionne sans, en mode non strict (les villes de l'autre faction coûtent vingt fois plus, sans être interdites). `Tools/import/navcheck.lua` vérifie hors du jeu quelques trajets connus après chaque import (zlib par FFI).
- **Demandes** (`Modules/Guide/Route.lua`) : `NextStep_Nav` est chargé à la première demande, hors combat. Destination : celle de la flèche (`Guide:ArrowGoal` : lieu choisi, cible de l'étape, ou quai de départ vers l'autre continent). Un chemin est demandé quand la destination change, puis quand le joueur s'écarte de plus de 25 yards du chemin (au plus toutes les 3 s), et 10 s après un échec ; jamais en combat, ni hors du continent de la destination. Vérification 4 fois par seconde.
- **Flèche** : par défaut, elle vise l'objectif tout droit (v0.5.2, à la demande d'un joueur : suivre le tracé à la manière d'un GPS gênait). Sur option (`Guide.db.arrowFollowsRoute`, « La flèche suit le chemin à pied »), avec un chemin, elle vise le point du chemin 15 yards devant le joueur, et la distance affichée est celle du chemin restant.
- **Tracé** : un trait doré de 3 pixels (4 sur la carte du monde) sur un contour sombre, du joueur à la destination, sous les repères. Minimap : lignes (`CreateLine`) sur le cadre des repères, coupées au bord rond ou carré, redessinées avec eux (20 fois par seconde). Carte du monde : sur le canevas, coupées au bord de la carte, points à moins de 3 pixels fusionnés, redessinées 2 fois par seconde carte ouverte. Suit les options des repères (minimap, carte du monde).
- **Options** : « Tracer le chemin à pied sur les cartes », activée par défaut (`Guide.db.routeLines`) ; « La flèche suit le chemin à pied », coupée par défaut.
- **Taille** : l'archive passe d'environ 14 à 85 Mo, à cause des cartes de marche (déjà compressées). Leurs octets de contrôle sont échappés par `nav.py` (`escape_controls`) : le BigWigs packager retire une partie des octets `` des fichiers `.lua`, ce qui cassait les chaînes brutes des cartes (plus aucun chemin trouvé). `navcheck.lua` se lance aussi sur l'archive extraite.
- Pas encore : trajets en vol, en bateau ou en zeppelin tracés de bout en bout (Polestar les planifie avec son module de trajets) ; tracé des étapes suivantes.

### Journal

Grande fenêtre à onglets : **Routes** (dont « Choisis ton chemin »), **Métiers**, **Items**, **Zones**, **Options**.

**Réalisé** (`Modules/Guide/Journal.lua`), ouvert par le menu du bouton NextStep (« Journal du guide », « Sorts de classe »), `/ns journal` ou un raccourci ; déplaçable, Échap ou la croix pour fermer, listes à la molette :

- **Routes** : à gauche les catégories qui ont des guides pour le personnage (Leveling, Classe, Métiers, Réputation, Collection, Exploration, Divers, Ancien contenu), avec leur nombre ; au milieu les guides de la catégorie, rangés par dossier puis par niveau, avec la tranche de niveaux colorée comme le niveau des quêtes (gris en dessous, jaune dedans, orange ou rouge au-dessus) et l'avancement (suivi, terminé, ou pourcentage d'étapes passées) ; à droite le détail du guide choisi (zone, argument, récompense, guide suivant, avancement) et **Suivre ce guide** (un guide annexe, de classe, de collection, de réputation ou de métier, garde le guide de leveling à reprendre : la fenêtre du guide affiche « Reprendre : … » en tête tant qu'il est suivi, et le propose à la fin ; un autre guide de leveling remplace simplement le précédent). En tête du leveling, **Choisis ton chemin** : les guides suivants du guide suivi, puis les guides conseillés (`Guide:Suggest`). Filtre : faction et classe toujours, race hors leveling, guides retirés jamais.
- **Sorts de classe** : le plan des sorts (voir [Sorts à apprendre](#sorts-à-apprendre)).
- **Options** : bouton vers les options de NextStep.
- Restent : onglets Métiers, Items et Zones (phases suivantes), recherche.

### Style des fenêtres

Sombre et doré, commun aux fenêtres de NextStep (`Core/Style.lua`, choix du 2026-11-05) : fond presque noir, barre de titre avec le logo et un liseré doré, panneaux un peu plus clairs, cartes avec survol et sélection teintés d'or, boutons plats (onglet actif souligné d'or), barres d'avancement dorées, icônes du jeu aux coins rognés. Aucun modèle XML du client : seulement des aplats d'une texture blanche teintée, pour ne dépendre d'aucune texture propre à une version du jeu. Le journal, la fenêtre du guide et la **fenêtre des options** l'utilisent. Options (`Core/Options.lua`) : fenêtre défilante, une section par module (interrupteur doré, description, réglages alignés en retrait, séparateur), cases, curseurs et boutons au même style (`Options.AddCheck`, `AddSlider`, `AddButton`) ; la page NextStep des options du jeu n'a plus qu'un bouton qui ouvre cette fenêtre. Ils (barre de titre avec le logo, boutons Journal, Options et Réduire ; boutons Ignorer, Valider et Strict / Libre plats, estompés quand ils sont désactivés) ; les autres fenêtres y passeront.

**Relief (2026-11-09)** : `Style.Frame` (fond, reflet clair en haut qui s'efface vers le bas, ombre portée, liseré, coins dorés en équerre) pour toutes les fenêtres et encarts (guide, journal, horloge, alerte, récompenses, célébration) ; barre de titre avec reflet et liseré doré qui s'estompe aux bouts (`Style.FadeLine`) ; boutons avec reflet, liseré discret qui s'allume au survol, texte qui s'enfonce à l'appui. Dégradés par `SetGradient` + `CreateColor` (ancienne API `SetGradientAlpha` en secours). Fenêtre du guide : titre de l'étape sur un bandeau doré dégradé, une icône du jeu par type d'objectif (accepter, rendre, tuer, ramasser, parler, acheter, aller, voler, foyer…), coche quand c'est fait, croix si bloqué, surlignage des lignes cliquables au survol. **[À vérifier]** textures `Interface\CURSOR\*` sur Forever.

**Habillage illustré (2026-11-24, v0.4.0)**, inspiré du Journal des donjons (addon DungeonJournal de Forever) à la demande de l'utilisateur :
- **Textures propres** dans `Media/Theme/`, dessinées par `Tools/theme/textures.py` (Python + Pillow, TGA 32 bits) : pierre sombre raccordable (`Background`, posée en mosaïque), bordure dorée biseautée (`Edge`, 64 x 16, tournée par `SetTexCoord` à 8 valeurs pour les 4 côtés), coin orné à rivet (`Corner`), bouton de fermeture rond rouge cerclé d'or (`Close`), halo (`Glow`), anneau (`Ring`).
- **`Style.Frame(frame, couleur, épaisseur)`** : pierre, ombre portée de 2 pixels à 40 % (6 en v0.4.0, puis 3, jugées trop épaisses), bordure ornée (`Style.Ornate`) sur un cadre fils posé 20 niveaux au-dessus pour passer devant le contenu, qui déborde un peu du cadre ; épaisseur 16 pour les fenêtres (`Style.Window`), 12 pour la fenêtre du guide, 10 pour les encarts ; une couleur autre que l'or teinte la bordure (alerte de munitions).
- **Titres** dans la police dorée du jeu en plus grand (celle de `GameFontNormal`, `Style.TitleFont`, avec ombre ; Morpheus, essayée en v0.4.0, rendait mal) ; **croix** remplacée par le bouton rond (`Style.CloseButton`) ; boutons avec bas assombri et liseré doré plus marqué.
- **Journal, onglet Routes** : cartes de 74 px illustrées (peinture de la zone du guide, sinon de sa catégorie, recadrée et assombrie à gauche et en bas pour le texte), titre en Morpheus, niveaux et zone en bas, coche verte quand le guide est fini, « Suivi » ou pourcentage en haut à droite, barre d'avancement le long du bas ; survol et choix éclairent l'image et dorent le liseré. Détail : bandeau illustré de 92 px avec le titre par-dessus.
- **Illustrations** : 60 peintures (53 zones, 7 catégories sans zone) générées en local par FLUX 2 Klein via ComfyUI (`Tools/theme/illustrations.py`, `Tools/theme/comfy.py` ; originaux 1536 x 384 dans `Tools/theme/cache/`, non versionné), livrées en `Media/Zones/<clé>.tga` (512 x 128, TGA 24 bits, 192 Ko ; le BLP en palette écrit par Pillow, essayé en v0.4.0, n'est pas lu par le client Forever : cartes vertes). La liste des clés est dans `Journal.lua` (`Guide.ART_KEYS`) ; un test vérifie qu'à chaque clé correspond un fichier et que chaque zone de guide en a une.
- **Fenêtre du guide allégée (v0.4.2)**, à la demande de l'utilisateur (« bordure trop grossière, interface trop chargée ») : bordure ornée deux fois plus fine (épaisseur 7) ; la note de l'étape est repliée sur 2 lignes (`SetMaxLines`), texte entier au survol, dépliée ou repliée d'un clic (`Guide.noteOpen`, par étape) ; les lignes du bas (suite, détours, sorts à apprendre, maîtrise de métier à prendre, récolte de la zone, quêtes ignorées) deviennent une rangée d'icônes avec un nombre (orange pour une alerte), la phrase entière en infobulle, le clic garde son action. Restent des lignes : dépassement du niveau du guide, rappel du mode libre en groupe, quêtes de classe, sacs pleins.
- Image introuvable (`SetTexture` renvoie `false`) : cachée, le fond sombre de la carte reste. La liste ne montre plus une carte qui dépasserait du bas.

### Divers

- Le suivi d'objectifs Blizzard est **masqué quand le guide est actif** (option). **[À vérifier]** Nom du cadre sur Forever (`ObjectiveTrackerFrame` ou `QuestWatchFrame`) et masquage sans souillure. **Réglé** : jamais `Hide`/`Show` sur un cadre de Blizzard (ils lancent ses scripts depuis le code de l'addon et le souillent, d'où des erreurs sur les auras secrètes) ; le suivi devient transparent (`SetAlpha(0)`) et ne prend plus la souris.
- **Validations automatiques** des objectifs « à valider » de l'étape courante, des objectifs en chemin et du mode libre : `talk` à l'ouverture d'un dialogue avec le PNJ, `vendor` à l'ouverture d'un marchand, `train` à l'ouverture d'un des maîtres proposés, `getfp` (sans identifiant) à l'ouverture de la carte des vols (avec identifiant, il est constaté par les points relevés sur cette carte), `fly` dès que le vol vers son point est choisi sur la carte des vols (`TakeTaxiNode`), `cast` au sort lancé. Elles valent pour la session ; une fois l'étape passée, son résultat est mémorisé.
- Commande `/ns`, raccourcis clavier, bouton minimap (voir [Bouton NextStep et menu des addons](#bouton-nextstep-et-menu-des-addons)).

### Sorts à apprendre

Données reprises de What's Training (MIT, prend en charge Forever), importées comme celles de Polestar.

- Liste des sorts disponibles chez le maître de classe pour le niveau actuel et les suivants, selon la classe et la race, avec leur coût et le total.
- Dans la route : étape « maître de classe » quand des sorts sont disponibles et qu'on passe dans une ville qui en a un ; avertissement si l'or ne suffit pas.
- Données : table par classe (sort, rang, niveau, coût, race éventuelle) dans les données, complétée et corrigée par la liste lue chez le maître à chaque visite (mémorisée au niveau du compte, comme les [noms appris](#noms-appris)).
- **[À vérifier]** Exactitude des tables de What's Training pour Forever ; lecture des services du maître sur Forever.
- **Réalisé** (`Modules/Guide/Spells.lua`, données `Data/Imported/WhatsTraining/Spells.lua`) : `Guide:SpellsToLearn` retient les sorts de la classe jusqu'au niveau du personnage qu'il ne connaît pas (`IsPlayerSpell`), selon sa race, sa faction, ses talents et ses compétences, dont les prérequis sont connus ou appris pendant la même visite ; un sort exigé par un sort connu est tenu pour connu (rang dépassé). Dans la fenêtre : le nombre de sorts et leur coût sur l'objectif « maître de classe », un rappel sous l'étape sinon (orange si l'argent manque), l'infobulle détaille chaque sort, le total, l'argent manquant et le prochain niveau à nouveaux sorts ; fenêtre « Sorts de classe » (`Modules/Guide/SpellsWindow.lua`, menu du bouton NextStep ou `/ns spells`) avec le plan des sorts (`Guide:SpellPlan`) : maintenant, puis chaque niveau à venir jusqu'au 60 qui apporte de nouveaux sorts (en apprenant tout au fur et à mesure, rangs enchaînés ; compétences non vérifiées pour l'avenir), prix de chaque sort et total du niveau, défilement à la molette, Échap pour fermer ; `/ns spells list` dans le chat. L'étape « maître de classe » est faite quand il n'y a rien à apprendre ; sans données pour la classe, la règle des niveaux pairs (dernière visite retenue) reste en secours. **Liste lue chez le maître** : à chaque visite (`TRAINER_SHOW`, `TRAINER_UPDATE`), les sorts « disponibles » de la fenêtre du maître sont retenus pour le personnage (`char.trainerList`, avec leur coût) ; tant que son niveau ne change pas, cette liste remplace celle des tables (fenêtre du guide, journal, étape « maître de classe ») et se vide à mesure que les sorts sont appris. **En ville** : avec des sorts à apprendre et l'argent pour, à moins de 400 m d'un maître de classe connu des guides, le rappel devient « Maître de classe tout près (nom, distance) : … », et un clic y pointe la flèche (détour facultatif, l'étape en cours reste).

### Voyages

**Réalisé (v0.6.0)**, à la demande d'un joueur : choisir une destination et se laisser guider par le trajet le plus rapide, vols et bateaux compris.

- **Choix** : Ctrl+clic sur la carte du monde (gestionnaire de clic du canevas, `AddCanvasClickHandler` ; Polestar prend Maj+clic), `/ns voyage` (ou `/ns trip`) et le menu du bouton NextStep ouvrent la carte avec la marche à suivre. La carte s'ouvre par `C_Map.OpenWorldMap` (`Guide.OpenWorldMap`, aussi pour le clic sur un donneur), jamais par `OpenWorldMap` ni `ToggleWorldMap` : appelées depuis l'addon, elles souillent la carte, puis le mode Édition et le suivi d'objectifs (erreur sur les auras secrètes, 2026-11-30) ; jamais en combat ; sans `C_Map.OpenWorldMap`, la carte n'est pas ouverte. La destination est retenue pour le personnage (`char.trip`) : le voyage reprend après un `/reload`.
- **Liste des destinations** (v0.6.1, `Modules/Guide/TripMenu.lua`) : petit bouton au bord de la minimap (icône de maître de vol, déplaçable, `db.tripButtonAngle` ; option pour le masquer). Clic : menu (MenuUtil) avec deux listes, Kalimdor et les Royaumes de l'Est, puis les zones (`C_Map.GetMapChildrenInfo` du continent, plus celles des lieux), puis les lieux : villes (auberges des tables de voyage, nom de zone du client), points de vol de la faction (connus, ou « pas encore découvert » en gris), quais, centre de la zone. Clic droit : annule le voyage.
- **Données** : tables de voyage de Polestar copiées par `Tools/import/nav.py` dans `NextStep_Nav` (`Travel.lua` : points de vol avec faction et classe, vols directs avec leur longueur, bateaux, zeppelins, tram et dirigeables avec attente et traversée moyennes, portails ; `FlightTracks.lua` : tracé de chaque vol), GPL-3.0-or-later comme le calculateur.
- **Calcul** (`Modules/Guide/Trip.lua`, `Trip.Plan`) : Dijkstra sur une centaine de lieux (joueur, destination, points de vol de la faction, quais, portails sans objet requis). Marche entre deux lieux d'un même continent à 1,3 fois la ligne droite, à la vitesse de course du joueur (7 à 14 yards/s, monture comprise) ; vol à 30 yards/s, 2 s par escale, 4 s pour parler au maître de vol ; transports : attente moyenne plus traversée. **Points de vol connus et inconnus** : un vol n'arrive qu'à un point connu du personnage (`char.taxi`, relevé à chaque ouverture de la carte des vols) ; un point inconnu peut servir de départ, 10 s de plus pour le découvrir, et l'étape le dit. Les escales successives ne font qu'une étape. Les points inconnus à moins de 300 yards d'une marche sont signalés (fenêtre, repères gris).
- **Suivi** : la flèche vise l'étape en cours (lieu choisi marqué `trip`, sans retour au guide à 5 yards) ; chemin à pied pour les marches seulement (`noRoute` sinon). Étape atteinte à 20 yards (marche), 150 (vol), 300 (bateau), 100 (portail), 15 pour la destination, en sautant celles d'avant (vol pris de soi-même). Rien pendant un vol (`UnitOnTaxi`). En marchant, nouveau calcul toutes les 10 s, gardé s'il fait gagner 30 s ; aussitôt si le joueur est ailleurs ou quitte à pied le départ d'un vol ou d'un bateau, et à l'ouverture de la carte des vols.
- **Guide de côté** : la fenêtre montre les étapes du voyage (faites en gris, en cours en bleu) et le temps restant ; les repères sont ceux du voyage ; le guide suit toujours la progression et reprend à l'arrivée ou à l'annulation (clic sur le titre, clic droit sur la flèche, `/ns voyage stop`).
- **Carte du monde** : la suite du voyage en bleu (vols par leur tracé réel, bateaux et marches à venir en ligne droite), sous le chemin à pied doré de l'étape en cours.
- **Durée d'un vol** : un encart en haut de l'écran donne le temps restant pendant un vol, même hors voyage. Départ et arrivée viennent de la carte des vols (`C_TaxiMap.GetAllTaxiNodes`, emplacement de chaque point) et du point choisi (`TakeTaxiNode`, accroché) ; durée apprise des vols déjà faits (`db.flightTimes`), sinon estimée sur le plus court enchaînement de vols connus. Noms des points dans la langue du client retenus à la carte des vols (`db.taxiNames`).

### Transports

Horaires des bateaux, zeppelins et du tram (`Modules/UI/Transports.lua`, module « Horaires des bateaux, zeppelins et tram »). Le jeu ne donne ni la position d'un transport ni son horaire ; chacun suit pourtant un tour fixe. Modèle repris de NauticusClassicResurrected (suite de NauticusClassic pour Forever, MIT, voir CREDITS.md).

- **Tours** (`Transports.ROUTES`) : pour chaque transport, la durée du tour et ses escales dans l'ordre du trajet, avec l'instant d'arrivée et de départ de chacune depuis le début du tour (données `rtts`/`packedData` de NauticusClassicResurrected, version Forever). Sur Forever, le bateau de Menethil fait escale à **Austrivage** : Menethil → Austrivage → Auberdine → Menethil, tour de 486 s (et non l'aller-retour de 296 s de Classic). Hurlevent–Auberdine : 246,5 s.
- **Où en est le tour** : un seul départ vu suffit. Le joueur à bord : la position (`UnitPosition`) avance alors qu'il ne marche pas (`GetUnitSpeed` nul, hors trajet de vol). Un mouvement qui part à moins de 150 m du point d'accostage d'une escale et dure 8 secondes transporté (sans marcher) est un départ de cette escale : l'arrivée n'est pas attendue, car on descend souvent en marchant dès l'arrêt. Chaque escale a son propre point d'accostage (NCR) : les deux bateaux de Menethil, les plateformes des tours de zeppelins et les deux voies du tram sont ainsi distingués. Début du tour = heure du départ − heure de départ de ce quai dans le tour ; tous les départs, à chaque escale, s'en déduisent (`(début + départ du quai − maintenant) mod tour`).
- **Quais** : là où le bateau accoste, d'après les tracés de NauticusClassicResurrected, convertis en repère « era ». Les quais relevés dans les guides étaient à plus de 300 m du bateau au port de Hurlevent et à 140 m à Rut'theran.
- **Tram de Forgefer** : instance 369, où `UnitPosition` donne une position ; quais et voies (nord 4,5 et −45,4) repris de NauticusClassic. Deux rames, reconnues à leur voie ; au quai, une seule ligne : la prochaine qui part.
- **Partage** : chaque départ vu est envoyé au groupe et à la guilde (message d'addon `NextStepTr`, « T|transport|début du tour|heure de l'observation », heures du serveur) ; à la connexion, une demande (« Q ») fait répondre ceux qui ont un horaire récent, après un délai aléatoire (une réponse déjà entendue n'est pas répétée). L'ancien format « S|… » est ignoré.
- **Mémoire** : par royaume, commune aux personnages (`db.realms`, `{ start, seen }`) ; une observation de plus de 24 h n'est plus utilisée (un redémarrage du serveur peut décaler les tours). Les observations de la version précédente (dernier départ d'un quai) sont converties.
- **Affichage** : à moins de 150 m d'un quai, un encart en haut de l'écran : « Bateau pour Austrivage puis Auberdine : départ dans 2:21 », « à quai, départ dans 0:20 » quand il attend déjà, ou « horaire inconnu, prenez-le une fois ».
- **Diagnostic** : `/ns transports` donne la position, la vitesse propre, le quai le plus proche et les derniers départs et arrivées détectés (gardés dans `db.trace`).
- **[À vérifier]** position du quai d'Austrivage (déduite du tracé) ; axes de `UnitPosition` dans l'instance du tram ; tenue des tours au-delà d'un jour (Azeroth Tripview affirme qu'ils suivent l'horloge du serveur).

### Célébration de niveau

Inspirée de SkyrimSong, dans le style de NextStep (aucune musique ni image d'un autre jeu).

- À chaque niveau : bandeau au centre de l'écran, son tiré des fichiers du jeu, résumé de ce que le niveau apporte (sorts disponibles, jalons, zone suivante conseillée).
- Jamais en combat (différée), désactivable, son désactivable séparément ; graphismes générés avec FLUX, comme le logo.

Réalisé (`Modules/Guide/Celebration.lua`) : bandeau doré en haut de l'écran (« Niveau 22 ! »), son du jeu (fin de quête), puis les nouveaux sorts chez le maître avec leur coût, une quête de classe qui s'ouvre à ce niveau, et la suite conseillée quand le guide de leveling suivi est dépassé. Fermeture après 10 secondes ou d'un clic ; un clic sur une ligne ouvre le journal (onglet Sorts de classe ou Routes). Options « Célébrer chaque niveau gagné » et « Jouer un son pour la célébration ». Graphismes FLUX : en phase 11.

### Logo et icônes

Une arche de pierre moussue, une étoile dorée sur la clé de voûte, des marches qui montent vers une lumière dorée : la prochaine étape. Généré avec FLUX.2 [klein] 4B, détouré, puis décliné par `Tools/logo/prepare.py` (voir [CREDITS.md](../CREDITS.md#logo)) :

| Fichier | Taille | Usage |
|---|---|---|
| `img/logo/nextstep-1024.png` | 1024 × 1024 | Maître détouré |
| `img/logo/nextstep-curseforge-400.png` | 400 × 400 | Page CurseForge, README |
| `addon/NextStep/Media/Icon.tga` | 128 × 128 | Liste des addons (`## IconTexture` du TOC) |
| `addon/NextStep/Media/IconSmall.tga` | 64 × 64 | Bouton de la minimap |
| `addon/NextStep/Media/RadarRing.tga` | 512 × 512 | Anneau du radar de récolte (`Tools/radar/textures.py`) |
| `addon/NextStep/Media/RadarMask.tga` | 64 × 64 | Masque transparent du radar : cache le terrain de la minimap (`Tools/radar/textures.py`) |

Les textures du jeu sont des TGA 32 bits non compressés, aux dimensions en puissances de 2. **[À vérifier]** l'affichage de `IconTexture` sur Forever. Si l'icône est trop chargée en 32 pixels sur la minimap, une version simplifiée (même arche, sans lierre ni rochers) sera faite.

---

## 9. Module UI

Sous-modules indépendants, chacun activable : `UnitText`, `Bags`, `Junk`, `Minimap`, `Radar`, `Clock`, `Windows`, `MapReveal`, `DungeonMap`.

### Valeurs de vie et de ressources

- Cadres du joueur, de la cible, de la cible de la cible, du familier, du groupe, **et nameplates**.
- Format par défaut : `4 523 / 6 000 (75 %)` ; format court (`4,5k / 6k`) en option, réglable séparément pour les cadres et les nameplates.
- Stratégie : (1) option native « Texte de statut » si elle existe ; (2) nos propres textes ailleurs, les valeurs étant transmises sans calcul ; (3) repli sur un format autorisé en combat.
- **[À vérifier]** Fonctions de formatage des secret values ; nameplates verrouillées (alliés en donjon).
- **Réalisé** (`Modules/UI/UnitText.lua`, module `UnitText`) : le diagnostic montre que la santé est secrète même hors combat. Cadres d'unité : texte de statut natif (`statusText = 1`, `statusTextDisplay` = valeur et pourcentage, valeur ou pourcentage au choix), réglages d'origine rendus à la désactivation. Barres de nom : texte de NextStep sous la barre, mis à jour sur `UNIT_HEALTH` ; formats court (`4,5k (75 %)`), complet (`4 523 / 6 000`) ou pourcentage, chaque forme essayée sous `pcall`, repli sur une forme plus simple si une valeur secrète refuse l'opération ; barres verrouillées (`IsForbidden`) ignorées. Format court des cadres : non, le texte natif n'en a pas. Mis de côté si Plater, KuiNameplates ou ThreatPlates est chargé.

### Sacs et banque

- Option native « Sacs combinés » enrichie si elle existe, sinon fenêtre propre (boutons d'objets sécurisés).
- Recherche, tri, cases libres, or.
- Marques : améliorations (module Items), objets de quête et objets demandés par le guide, composants de métier, camelote ; niveau d'objet en option.
- **Banque unifiée**, **consultable à distance en lecture seule** (contenu mémorisé à chaque visite, avec la date).
- Mémoire des sacs et banques des autres personnages du compte ; compteurs dans les infobulles.
- **Réalisé** (`Modules/UI/Inventory.lua`, module `Inventory`) : les sacs natifs (combinés ou non) sont enrichis, pas remplacés (recherche et tri sont ceux du client) : flèche verte sur les améliorations (module Items), pièce grise sur la camelote (module Camelote, exceptions comprises), niveau d'objet en option, places libres sous les sacs combinés. Sacs, banque (à chaque visite, avec la date) et argent de chaque personnage retenus au niveau du compte ; infobulle : nombre par personnage (sacs, banque) et total. Fenêtre « Sacs et banque » (`/ns bank`, menu du bouton NextStep) : sacs et banque de n'importe quel personnage, en lecture seule, avec une recherche. **[À vérifier]** sur Forever : numéros des sacs de banque, `BANKFRAME_OPENED`, `C_Item.GetDetailedItemLevelInfo`.
- **Réalisé en avance** (`Modules/UI/QuestItems.lua`, module `QuestItems`, actif par défaut) : marque dorée (`Media/Pin.tga`) en haut à gauche des objets utiles à une quête du journal, dans les sacs du client, et ligne « Objet de quête : <quête> » dans leur infobulle (`TooltipDataProcessor`). Objet de quête : selon le client (`C_Container.GetContainerItemQuestInfo`, quête du journal), ou demandé par un objectif « ramasser » du guide suivi pour une quête du journal. Accroches sur `UpdateItems` des cadres de sacs (`ContainerFrameCombinedBags`, `ContainerFrameN`), ou `ContainerFrame_Update` ; liste refaite à chaque mise à jour du journal et du guide. **[À vérifier]** sur Forever : boutons des sacs et `GetContainerItemQuestInfo`.

### Camelote

Vente automatique **activée par défaut** : objets gris uniquement, résumé dans le chat, liste d'exceptions. Les objets restent rachetables chez le marchand.

**Réalisé** (`Modules/UI/Junk.lua`, module `Junk`) : à `MERCHANT_SHOW`, les objets gris des sacs (qualité 0, avec une valeur) sont vendus par `C_Container.UseContainerItem`, douze au plus par visite (taille de l'onglet Rachat), les autres signalés ; prix de vente lu dans `C_Item.GetItemInfo` ; exceptions par `/ns keep <lien ou identifiant>` ; Maj enfoncée à l'ouverture : rien n'est vendu. Mis de côté si Scrap, Peddler ou AutoVendor est chargé.

### Rachats à l'hôtel des ventes

But : repérer les objets habituellement chers dont le prix vient d'être cassé par quelques vendeurs de masse, pour les racheter tous et les remettre en vente plus cher. **L'addon n'achète jamais** : il calcule et ouvre l'objet ; le joueur achète lui-même avec l'interface du jeu.

Sources, sans scan maison :

- **Auctionator** (version 358 sur Forever) garde, par objet et par jour, le prix le plus bas (`l`), le plus haut des prix les plus bas (`h`) et les unités en vente (`a`), plus le dernier prix vu (`m`), sur 21 jours. Son API publique (`Auctionator.API.v1`) ne donne que le dernier prix : NextStep lit son tableau interne `Auctionator.Database.db` (déjà décodé pour le royaume en cours), avec des contrôles de type, comme le fait Crafter's Journal (`Auctionator.Database:GetPriceHistory`). Relevé du 2026-12-07 : 13 jours de scans complets, 7 700 objets à clé simple, 51 000 équipements à suffixe (ignorés : plusieurs variantes sous un même objet).
- **Crafter's Journal** lit ce même historique. Ses propres relevés (`CraftersJournalDB.history`, `track`) ne couvrent que les objets de métier, sur quelques scans, et n'ont aucun vendeur : le scan complet du client (`GetReplicateItemInfo`) ne nomme pas les vendeurs sur Forever (`ownerPct = 0` dans ses relevés). Rien à en tirer de plus.
- **Les vendeurs** ne pourraient venir que d'une recherche ciblée (`C_AuctionHouse.SendSearchQuery`, champ `owners` des résultats), comme la colonne « Vendeur(s) » d'Auctionator. **Constaté en jeu le 2026-12-07 : Forever ne les donne pas non plus** (« vendeurs inconnus » pour l'équipement comme pour les matériaux). La fenêtre montre alors les annonces sous le prix cible, lot par lot : de gros lots au même prix trahissent un vendeur de masse. La recherche ciblée reste nécessaire pour les annonces en cours.

**Réalisé** (`Modules/Auction/Flip.lua`, `FlipWindow.lua`, module `AuctionFlip`, activé par défaut) :

1. **Candidats** d'après l'historique (`Flip.Candidates`) : sur les 14 derniers jours, au moins 5 jours de prix ; prix habituel = médiane des prix les plus bas des jours précédant le dernier jour vu (le prix cassé n'y entre pas) ; prix habituel d'au moins 50 pa ; dernier prix vu il y a 2 jours au plus et tombé d'au moins 35 %. Classés par écart x unités en vente ; les 40 premiers sont vérifiés. Sur les relevés du joueur, 174 objets passaient ce filtre le 6 décembre.
2. **Vérification en direct**, au clic sur « Analyser » à l'hôtel des ventes : une recherche par candidat, l'une après l'autre (`IsThrottledMessageSystemReady`, `AUCTION_HOUSE_THROTTLED_SYSTEM_READY`, 5 s au plus par objet). Bilan de chaque objet (occasion, rien sous le prix cible, aucune annonce, pas de réponse) : résumé sous le bouton, détail par `/ns hv` (prix habituel, dernier prix d'Auctionator, annonce la moins chère trouvée). **Pause** tant que l'hôtel des ventes du jeu affiche les annonces d'un objet (`ItemBuyFrame`, `CommoditiesBuyFrame`, `ItemSellFrame`, `CommoditiesSellFrame` visibles) : le jeu ne garde que les résultats de la dernière recherche, et chercher un autre objet vidait sa liste sous la souris (erreur « attempt to index local 'rowData' (a nil value) », `Blizzard_AuctionHouseUtil.lua:53`, au survol, vue en jeu le 2026-12-07) ; on regarde chaque seconde. Premier essai en jeu : 2 occasions sur 20 objets, sans savoir pourquoi les autres tombaient ; le bilan sert à le voir. Matériaux (`COMMODITY_SEARCH_RESULTS_UPDATED`) : prix à l'unité, achat d'une partie possible ; autres objets (`ITEM_SEARCH_RESULTS_UPDATED`) : lots entiers. Les annonces du joueur sont retirées.
3. **Analyse** (`Flip.Analyze`) : prix cible = (revente x 95 % - dépôt par unité) / (1 + marge) ; toutes les annonces sous le prix cible sont à racheter. Revente conseillée = prix habituel, plafonné à la première annonce qui reste moins une pièce (on ne revend pas plus cher que la concurrence restante) ; le prix cible baisse alors, on recommence jusqu'à stabilité. Bénéfice = unités x revente x 95 % - coût - dépôt : le dépôt est rendu à la vente, il est compté perdu une fois par prudence. Dépôt : `C_AuctionHouse.CalculateCommodityDeposit` (indice 3 = 24 h) pour les matériaux, sinon la règle de l'hôtel de faction relevée par Crafter's Journal (5 % du prix marchand par tranche de 2 h, 1 pa au moins par annonce). Vendeurs regroupés avec leurs lots ; « vendeurs de masse » = au plus trois.
4. **Argent** : `GetMoney()` moins la réserve choisie. Rachat total si coût + dépôt tiennent dans le budget, sinon rachat partiel des moins chères d'abord (lots entiers pour l'équipement), sinon rien. Classement : d'abord ce qu'on peut se payer, par bénéfice atteignable. `PLAYER_MONEY` recalcule après chaque achat.
5. **Liquidité** (`Flip.Liquidity`, 0 à 100) : présence (jours en vente / jours de la fenêtre) x (0,5 + 0,5 x min(1, unités en vente un jour habituel / unités rachetées)) ; bonne dès 60, moyenne dès 30. Auctionator ne relève pas les ventes : c'est une estimation de la profondeur du marché, pas un volume de ventes.
6. **Fenêtre** à droite de l'hôtel des ventes (`AUCTION_HOUSE_SHOW` / `CLOSED`) : argent (et part utilisable), bouton Analyser, bilan, dix meilleures occasions sur trois lignes de hauteur fixe, sans retour à la ligne (nom et bénéfice ; unités sous le prix cible, coût, revente ; vendeurs ou annonces, liquidité), montants courts en texte (« 12 po 89 pa »). Infobulle : tout le détail, vendeurs ou lots compris. Clic : `AuctionHouseFrame:SelectBrowseResult` ouvre l'objet dans l'interface du jeu, la quantité proposée est placée dans la case des matériaux, et le chat rappelle combien acheter et à quel prix au plus.
7. Options : prix habituel minimum, baisse minimale, marge minimale, or à garder sur soi.

**[À vérifier]** sur Forever : `CalculateCommodityDeposit` et son indice de durée ; `SelectBrowseResult` et `BuyDisplay:SetQuantitySelected` ; stabilité du tableau interne d'Auctionator d'une version à l'autre. Limites : l'historique n'est à jour qu'après un scan d'Auctionator ; un autre vendeur peut casser le prix après le rachat ; sur un serveur peu peuplé, la revente peut prendre des jours.

### Annonce au groupe

**Réalisé** (`Modules/UI/QuestAnnounce.lua`, module `QuestAnnounce`, actif par défaut) : quand une quête du journal passe d'inachevée à prête à rendre (`C_QuestLog.IsComplete`, comparé au relevé précédent à chaque `QUEST_LOG_UPDATE`), « {rt1} NextStep : [Quête] est prête à rendre » part dans le chat du groupe (`PARTY`, ou `RAID` en raid), avec le lien de la quête (`GetQuestLink`). En option (activée par défaut, case dans les options du module), chaque objectif rempli d'une quête pas encore prête est annoncé aussi (« NextStep : [Quête] - <texte de l'objectif> », `C_QuestLog.GetQuestObjectives`, passage de `finished` à vrai) ; le dernier objectif ne donne que « prête à rendre ». Rien hors groupe, rien au premier relevé (connexion, `/reload`, écran de chargement), rien pour une quête déjà prête en l'acceptant. **[À vérifier]** sur Forever : `GetQuestLink(questID)` et l'étoile de `{rt1}`.

### Minimap

- **Carrée par défaut**, ronde en option (forme déclarée aux autres addons via `GetMinimapShape`).
- Zoom à la molette (retour automatique au zoom par défaut en option), coordonnées, horloge et zone lisibles, taille réglable.
- Bascule rapide du suivi herbes / minerais.
- **Réalisé** (`Modules/UI/Minimap.lua`, module `Minimap`, actif par défaut, mis de côté si SexyMap, BasicMinimap ou Chinchilla est chargé) : masque carré (`Interface\ChatFrame\ChatFrameBackground`) et liseré noir, décorations rondes cachées (`MinimapBorder`, `MinimapBorderTop`, `MinimapCompassTexture`, si elles existent), icône jour / nuit (`GameTimeFrame`) posée sur le coin en haut à droite du carré, `GetMinimapShape` déclarée (la déclaration d'un autre addon est rendue en repassant en rond) ; zoom à la molette. Tout est rétabli à la désactivation ; changements différés après le combat si la minimap est protégée ; le radar ouvert garde son masque. Ajoutés ensuite : taille réglable (échelle de `MinimapCluster`, pas en combat si protégé ; par `SetScaleBase`, la méthode d'origine du client, jamais par `SetScale`, que le mode Édition remplace par du Lua qui replace le cadre et relance le suivi d'objectifs, et qui serait souillé lancé depuis l'addon ; à 100 %, la taille du mode Édition reste intacte, 2026-11-30), retour au zoom le plus large après un délai réglable (20 s par défaut). Coordonnées, horloge et zone : affichées par le client Forever. **Écarté** : la bascule du suivi herbes / minerais, qui demande de lancer un sort (action protégée).

### Bouton NextStep et menu des addons

Un seul bouton sur la minimap, celui de NextStep (`Media/IconSmall.tga`), donne accès aux paramètres de **chaque addon installé** ; les boutons des autres addons sont masqués.

- **Clic gauche** : ouvre le menu des addons. **Clic droit** : options de NextStep. **Glisser** : déplace le bouton autour de la minimap (position mémorisée).
- **Menu des addons** : une ligne par addon chargé (`C_AddOns.GetNumAddOns`, `GetAddOnInfo`), avec son icône (`## IconTexture` du TOC) et son titre, triée par ordre alphabétique, avec une recherche au-delà de 15 addons. Les addons désactivés ou non chargés n'apparaissent pas.
- **Ce que fait un clic sur un addon**, dans cet ordre :
  1. l'action de son propre bouton de minimap, s'il en a un : lanceur LibDataBroker (`OnClick` de l'objet de données) ou clic transmis au bouton masqué ;
  2. sinon, son entrée du compartiment d'addons de Blizzard (`## AddonCompartmentFunc` du TOC), si ce compartiment existe sur Forever ;
  3. sinon, sa page dans *Options → AddOns* (`Settings.OpenToCategory`), retrouvée par le titre de l'addon ;
  4. sinon, la ligne est grisée, avec « Pas de paramètres » dans l'infobulle.
- **Boutons masqués** : les boutons de LibDBIcon (`LibDBIcon10_*`) et les autres enfants de `Minimap` et de `MinimapCluster` qui ne sont pas de Blizzard. Ceux de Blizzard (zoom, suivi, courrier, file d'attente, horloge, calendrier) sont reconnus par une liste dans les données. Recherche au `PLAYER_LOGIN`, puis quelques secondes plus tard et à chaque `ADDON_LOADED`, pour les boutons créés tardivement.
- **Masquage réversible** : NextStep cache les cadres (`Hide` et accroche sur `Show`) sans toucher aux réglages des autres addons ni à ceux de LibDBIcon. Désactiver l'option les fait réapparaître. Une liste d'exceptions dans les options garde visibles les boutons choisis.
- **Compartiment d'addons de Blizzard** (`AddonCompartmentFrame`) : masqué aussi en option, puisque le menu de NextStep le remplace.
- **Addons concurrents** (MinimapButtonButton, Bazooka, ButtonBin…) : le masquage se désactive et le signale ; le menu reste disponible.
- Le bouton peut être caché (option) ; le menu reste alors accessible par `/ns addons`.
- **Réalisé** (`Modules/UI/AddonsMenu.lua`, module `AddonsMenu`) : bouton sur la minimap, sur le cercle ou le bord du carré selon `GetMinimapShape` ; clic gauche : menu (`MenuUtil.CreateContextMenu`) avec en tête le **radar de récolte** et les options de NextStep, puis les addons chargés (hors NextStep) ; clic droit : options ; **clic milieu : radar** ; glisser : déplacement autour de la minimap. Action d'un addon : bouton LibDBIcon (`LibDBIcon10_<nom>`), puis `## AddonCompartmentFunc`, puis la page des options dont le nom est le nom ou le titre de l'addon (`SettingsPanel:GetAllCategories`) ; sinon ligne grisée. Masquage limité pour l'instant aux boutons `LibDBIcon10_*` (les enfants de Blizzard de la minimap n'ont pas de nom sur Forever), à la connexion, 5 s après et à chaque `ADDON_LOADED`. Ajoutés ensuite : au-delà de 15 addons, sous-menus par groupe de lettres ; « Garder visibles sur la minimap » (cases à cocher par bouton masqué) ; option pour cacher le bouton NextStep (menu par `/ns addons`) ; compartiment d'addons de Blizzard masqué en option (transparent, sans souris, jamais `Hide`) ; si MinimapButtonButton, Bazooka, ButtonBin ou MBB est chargé, NextStep ne masque aucun bouton et le dit.
- **[À vérifier]** Présence du compartiment d'addons (`AddonCompartmentFrame`) sur Forever ; catégories enregistrées dans les options (`SettingsPanel`) et moyen de retrouver celle d'un addon ; API de menu (`MenuUtil.CreateContextMenu`) ; liste des enfants de Blizzard de la minimap.

### Horloge

Panneau ouvert depuis l'horloge de la minimap :
- **alarmes** à heure fixe (locale ou serveur), nommées ;
- **minuteurs** multiples et nommés ; **chronomètre** ;
- signal sonore et alerte au centre de l'écran (affichée **même en combat**, en format réduit) ;
- les minuteurs survivent au `/reload` et à la déconnexion (heure de fin sauvegardée) ; un minuteur terminé hors ligne est signalé à la connexion.
- **Réalisé** (`Modules/UI/Clock.lua`, module `Clock`) : panneau au style de NextStep (clic droit sur l'horloge de la minimap `TimeManagerClockButton`, menu du bouton NextStep, `/ns clock`) avec alarmes (nom, hh:mm, heure locale ou du serveur, une fois par jour), minuteurs (nom, minutes, temps restant) et chronomètre (démarrer, pause, remise à zéro) ; `/ns timer <minutes> [nom]`, `/ns alarm <hh:mm> [nom]`. Alerte au centre de l'écran avec le son d'avertissement de raid, réduite en combat, fermée d'un clic ou après 15 s, et rappelée dans le chat. Alarmes et minuteurs par personnage. **[À vérifier]** sur Forever : `TimeManagerClockButton`, `GetGameTime`.

### Munitions du chasseur

- **Réalisé** (`Modules/Items/Ammo.lua`, module `Ammo`) : quand les flèches (arc, arbalète) ou les balles (fusil) du chasseur passent sous un seuil réglable (200 par défaut), un encart s'affiche au milieu de l'écran avec le son d'avertissement de raid : munitions restantes, **vendeur le plus proche** (zone, distance) et munition conseillée pour le niveau. Clic : la flèche du guide pointe le vendeur ; clic droit : fermer. Une seconde alerte quand il n'y en a plus ; réarmée après le plein. Jamais en combat (attend la fin). `/ns ammo` affiche l'état à la demande.
- Vendeurs : présumés sur leur titre dans forever-db (`Tools/import/ammo.py`), puis appris à chaque ouverture d'un marchand (ce qu'il vend, où il est), commun aux personnages. Un vendeur pas encore vu est marqué « à confirmer ». **[À vérifier]** sur Forever : `GetMerchantItemID`, `GetItemInfoInstant` (classe 6 projectile), les vendeurs présumés.

### Fenêtres déplaçables

Inspiré de BlizzMove, dont le code est « All Rights Reserved » : code propre à NextStep.

- Les fenêtres Blizzard (personnage, grimoire, talents, journal de quêtes, marchands, maîtres…) se déplacent en les faisant glisser ; positions mémorisées, réinitialisables. Le mode Édition natif reste utilisé pour les éléments du HUD.
- Fenêtres chargées plus tard (`Blizzard_*`) prises en charge à leur chargement (`ADDON_LOADED`).
- Jamais en combat pour les cadres protégés ; retrait du gestionnaire de positions de `UIParent` sans écrire d'attributs sécurisés.

**Réalisé** (`Modules/UI/Windows.lua`, module `Windows`), sans la partie « plusieurs fenêtres » : les fenêtres de la liste (toujours chargées, puis celles des addons de Blizzard chargés à la demande) deviennent déplaçables (`SetMovable`, `RegisterForDrag`, accroches `OnDragStart`/`OnDragStop`) ; la position est retenue par fenêtre et rendue à l'ouverture (`OnShow`) et après chaque placement de Blizzard (`hooksecurefunc("UpdateUIPanelPositions")`) ; Alt + clic droit l'oublie ; réinitialisation dans les options. Jamais `Show`/`Hide`, ni `UIPanelWindows`, ni attribut sécurisé : c'est ce qui souille l'interface (voir les erreurs « tainted » de la v0.1.1). Les cadres protégés ne bougent pas en combat.

**Passage au premier plan** (réalisé) : un clic sur une fenêtre prise en charge l'avance devant les autres (`Raise`, jamais un cadre protégé en combat) ; les fenêtres de NextStep sont `SetToplevel`.

**Plusieurs fenêtres ouvertes en même temps** *(écarté : demande de modifier `UIPanelWindows`, ce qui souille l'interface)*. Le gestionnaire de Blizzard (`ShowUIPanel`, table `UIPanelWindows`) ne garde que deux ou trois fenêtres, rangées à gauche ou au centre : ouvrir une fenêtre ferme ou décale les autres. NextStep sort de ce gestionnaire les fenêtres qu'il gère, pour qu'elles restent ouvertes ensemble, chacune à sa position mémorisée.

- **Fenêtres concernées** : seulement les fenêtres **non protégées**. Une fenêtre protégée garde le comportement de Blizzard (déplaçable hors combat seulement). Liste tenue dans les données, fenêtre par fenêtre, selon les résultats du diagnostic.
- **Sortie du gestionnaire** : hors combat uniquement, au chargement de la fenêtre. La fenêtre est retirée de `UIPanelWindows` et ajoutée à `UISpecialFrames`, pour que Échap la ferme toujours. Désactiver l'option la remet dans le gestionnaire au rechargement de l'interface (`/reload`).
- **Première ouverture** : une fenêtre sans position mémorisée s'ouvre en cascade, décalée par rapport à la précédente, pour ne pas en cacher une autre.
- **Focus** :
  - un clic n'importe où sur une fenêtre la passe au premier plan (`SetToplevel`, puis `Raise`) ;
  - toutes les fenêtres gérées sont dans la même strate, pour pouvoir passer l'une devant l'autre ;
  - une fenêtre qui s'ouvre prend le focus ;
  - NextStep tient la pile des fenêtres ouvertes, de la plus récente à la plus ancienne.
- **Échap** ferme seulement la fenêtre au premier plan, puis la suivante à chaque nouvel appui. En combat, ou si l'interception n'est pas possible, Échap garde le comportement de Blizzard et ferme toutes les fenêtres.
- **Option** : « Plusieurs fenêtres ouvertes » est activée par défaut et peut être désactivée séparément du déplacement.
- **Risque** : modifier `UIPanelWindows` peut souiller (*taint*) l'ouverture des fenêtres protégées. C'est la raison de la limite aux fenêtres non protégées et aux changements hors combat ; à tester fenêtre par fenêtre.
- **[À vérifier]** Liste des fenêtres déplaçables sans souillure (*taint*) sur Forever ; fenêtres non protégées sorties du gestionnaire sans erreur à l'ouverture en combat ; interception d'Échap pour ne fermer que la fenêtre au premier plan.

### Carte sans brouillard

Inspiré de Leatrix Maps et de Mapster, tous deux « All Rights Reserved » : code et table propres à NextStep.

- Les zones inexplorées de la carte du monde sont affichées, dans une teinte atténuée réglable ; désactivable.
- Le client ne fournit que les textures des zones explorées (`C_MapExplorationInfo`) : une table des textures de chaque carte est nécessaire, dans les données. Forever reprenant les cartes du Classic, une table du Classic devrait convenir.
- Table générée par un script d'import (non livré) à partir des tables de superposition de cartes du client Forever (`WorldMapOverlay`, `WorldMapOverlayTile`), comme les noms extraits des tables du client.
- Chaîne d'extraction (outils de développement, jamais livrés) : **TACTTool** de [TACTSharp](https://github.com/wowdev/TACTSharp) (MIT) lit le stockage CASC de l'installation locale (`-p wowf -d <dossier du jeu>`), **[DBCD](https://github.com/wowdev/DBCD)** (MIT) décode les DB2 avec les définitions de [WoWDBDefs](https://github.com/wowdev/WoWDBDefs), qui couvrent déjà la version de Forever installée (1.60.1.70707). Nécessite le SDK .NET 10 sur le poste de développement. Script : `Tools/worldmap/run.ps1` ([DATA_FORMAT.md](DATA_FORMAT.md#extraction-de-la-carte)).
- **Vérifié** (3 novembre 2026, client 1.60.1.70707, téléchargement en cours) : la chaîne d'extraction fonctionne ; 1 081 superpositions, 1 739 tuiles, 84 cartes (`UiMapArtID`). Tuiles de 256 pixels, rangée par rangée.
- Table de l'addon (`DB.mapOverlays`) : par `UiMapArtID` (`C_Map.GetMapArtID`), la liste des superpositions `{ largeur, hauteur, décalage X, décalage Y, FileDataID… }`, soit les champs de `C_MapExplorationInfo.GetExploredMapTextures`. Le module dessine celles que le client ne renvoie pas comme explorées ; la taille et le décalage les identifient.
- Module `MapReveal` (`Modules/UI/MapReveal.lua`), actif par défaut, mis de côté si Leatrix Maps ou Mapster est chargé. Il s'accroche (`hooksecurefunc`) à `RefreshOverlays` de la punaise d'exploration de `WorldMapFrame` (`MapExplorationPinTemplate`), ou attend `ADDON_LOADED` de `Blizzard_WorldMap` ; après chaque rafraîchissement, il dessine les superpositions inexplorées avec ses propres textures, sur la punaise, en couche `BORDER` (sous les textures explorées). Dernière tuile d'une rangée ou d'une colonne rognée (fichier à la puissance de 2 supérieure, 16 au minimum). Luminosité réglable de 20 à 100 % (60 % par défaut), par un curseur dans les options.
- **[À vérifier]** En jeu : absence de souillure (*taint*) de la carte du monde, en combat compris ; couche `BORDER` bien sous les textures explorées ; curseur sans modèle du client lisible dans le panneau d'options.
- **[À vérifier]** En jeu, avec le rapport de diagnostic (section « Carte : exploration ») : textures explorées identiques à celles de la table ; rôle du drapeau `Flags = 4`, porté par 555 superpositions de 43 cartes (aucune n'a de `PlayerConditionID`), voir `Tools/worldmap/last-import.md` : s'il correspond à `isShownByMouseOver` ou `isDrawOnTopLayer` de `GetExploredMapTextures`, l'ajouter à la table. 8 superpositions sans tuiles sont écartées.

### Radar de récolte

Aide au farm des ressources, sur le principe de FarmHud (code propre à NextStep) : la minimap s'affiche en grand et en transparence au centre de l'écran, autour du personnage, pour repérer herbes, filons et bancs de poissons sans quitter le personnage des yeux.

- Le client ne laisse pas un addon dessiner le terrain : le module `Radar` (`Modules/UI/Radar.lua`) **emprunte le vrai cadre `Minimap`**. À l'ouverture, il mémorise tout ce qu'il change (parent, points, taille, échelle, couche, transparence, souris et molette, zoom, option `rotateMinimap`, enfants affichés) et le rétablit à la fermeture ; le masque rendu suit `GetMinimapShape` (carré ou rond).
- Pendant le radar : minimap centrée, diamètre réglable (30 à 90 % de la hauteur de l'écran, 60 % par défaut), opacité réglable (20 à 100 %, 70 % par défaut), zoom le plus large, aucun clic intercepté, couche `BACKGROUND`. Le terrain est caché par un masque transparent (`Media/RadarMask.tga`) ; il peut être affiché en option. Les enfants de `Minimap` (boutons d'addons) sont cachés, sauf les cadres protégés.
- Rotation avec la caméra (option, activée par défaut) ; anneau (`Media/RadarRing.tga`) et points cardinaux N, E, S, O placés d'après `GetPlayerFacing`, cachés si le cap est inconnu ou secret.
- Ouverture et fermeture par `/ns radar`, un raccourci clavier, le clic milieu sur le bouton NextStep ; fermeture aussi par **Échap** (cadre dans `UISpecialFrames`) ou la **croix** en haut à droite de l'anneau, seul élément qui prend la souris (`Bindings.xml`, Raccourcis > NextStep). Si `Minimap` est protégée en combat, le changement est différé à la sortie du combat. L'option `rotateMinimap` est rendue à la déconnexion. Actif par défaut, désactivable, mis de côté si FarmHud est chargé.
- Plus tard : ouverture automatique sur une étape « farmer ici » d'une route de métier ; points de récolte de la base (phase 9) dessinés sur le radar.
- **[À vérifier]** En jeu : `Minimap` déplaçable et redimensionnable sur Forever, en combat compris ; points de suivi toujours visibles quand le terrain est masqué ; masque rond d'origine (`Textures\MinimapMask`) ; zoom 0 bien le plus large ; raccourci affiché dans le menu des raccourcis.

### Carte des donjons

**Réalisé (2026-11-26), sans le groupe.** Demande de joueurs : DungeonJournal sert à se repérer en donjon, mais sa carte ne montre pas les membres du groupe. En donjon, la carte du monde (M) affiche la carte du donjon, avec les boss, les quêtes et les boss rares. Module `DungeonMap` (`Modules/UI/DungeonMap.lua`), actif par défaut, désactivable.

**Résultat du diagnostic en donjon (2026-11-26, Zul'Farrak, groupe de 5, client 1.60.1 build 71139) : le groupe ne peut pas être affiché.** En instance, le client de Forever ne donne aucune carte au personnage (`C_Map.GetBestMapForUnit` à nil pour le joueur et pour `party1` à `party4`), ne connaît aucune carte de donjon classique (`C_Map.GetMapInfo` à nil pour 213, 279, 280, 291, 300, 306, 310, 690), et ne donne aucune position, **pas même celle du joueur** (`UnitPosition` à nil pour les cinq). La carte du monde reste sur Azeroth. Il n'existe donc aucune carte sur laquelle le client dessinerait le groupe, et aucune position qu'un addon pourrait placer, ni lire chez soi pour l'envoyer aux autres. C'est aussi pourquoi DungeonJournal ne montre pas le groupe. Plus tôt, aux Souilles de Tranchebauge, donner à la carte du monde la carte classique de l'étage (300) l'avait cassée (erreurs `layers` et `mapInfo`) : elle n'existe pas dans le client. Le module garde son utilité (repères des boss, quêtes, rares, passages, boss tués) ; tous les étages des donjons classiques passent par le panneau de NextStep.

Ce qui suit est la conception d'origine, gardée pour mémoire ; les points rendus caducs par le diagnostic sont signalés.

**Pourquoi DungeonJournal ne montre pas le groupe** (hypothèse d'origine, démentie : voir le diagnostic ci-dessus). Sur le moteur moderne, un addon ne peut pas lire la position des autres joueurs en instance : `UnitPosition` et `C_Map.GetPlayerMapPosition` ne renvoient rien pour eux (seule celle du joueur reste lisible). La carte du monde native, elle, dessine les membres du groupe sans passer par Lua (fournisseur `GroupMembersDataProvider`, cadre `UnitPositionFrame`). DungeonJournal pose **sa propre image** du donjon au-dessus de la carte native (couche 9300 et plus, `Systems/WorldMapOverlay.lua`) : il cache ainsi les membres du groupe que la carte native aurait dessinés.

**Principe retenu : garder la carte native, ne pas la recouvrir** (sans objet sur Forever, qui n'a pas de carte native en donjon ; gardé pour un étage dont le client aurait la carte).

- En donjon (`IsInInstance`, type `party` ou `raid`), à l'ouverture de la carte, NextStep montre l'étage du donjon sur `WorldMapFrame` (`SetMapID`) au lieu de la zone extérieure. Le client a les cartes des donjons classiques (tuiles `Interface\WorldMap\<Nom>\<Nom><étage>_1..12`, `uiMapID` avec `C_Map.GetMapArtLayers`) ; si `C_Map.GetBestMapForUnit("player")` renvoie déjà la carte du donjon, il n'y a rien à faire.
- Table `instanceID` (8e retour de `GetInstanceInfo`) → `uiMapID` des étages, dans les données ; à défaut, recherche des cartes au nom du donjon qui ont des textures (`C_Map.GetMapInfo`, `C_Map.GetMapArtLayerTextures`), une fois par donjon, mémorisée. Les étages se choisissent avec le menu natif de la carte (`C_Map.GetMapGroupMembersInfo`).
- Les membres du groupe sont dessinés **par le client**, sans code NextStep. Un bouton en haut de la carte rebascule vers la zone extérieure (entrée du donjon, repères du guide), et inversement.
- Repères ajoutés par un fournisseur de données, comme ceux du guide (`MapCanvasDataProviderMixin`, voir [Carte du monde et minimap](#carte-du-monde-et-minimap)) :
  - **Boss** : crâne doré, grisé une fois tué dans cette instance (`ENCOUNTER_END` réussi, mémorisé jusqu'à la sortie ou la réinitialisation). Infobulle : nom, niveau, quêtes du journal qui le concernent, meilleure amélioration de son butin avec le gain. Clic : onglet **Donjons** du journal ouvert sur ce boss.
  - **Quêtes** : point d'interrogation jaune pour les PNJ qui prennent ou rendent des quêtes dans le donjon ; sur un boss visé par une quête du journal, petite marque de quête (état : en cours, objectif rempli). Quêtes reprises de `Dungeons.lua` (forever-db), déjà rattachées aux donjons et aux boss.
  - **Boss rares** : étoile argentée, avec le nom et, s'il est connu, le butin notable ; gris s'il a été vu mort dans cette instance.
  - **Entrée** et **passages d'étage** : flèche verte ; un clic sur un passage affiche l'étage où il mène.
- Cohabitation : si l'option « carte du donjon sur la carte du monde » de DungeonJournal est active (`ForeverDungeonJournalDB.worldMapOverlay ~= false`), son image passe par-dessus la nôtre. NextStep ne touche pas à ses réglages : un message unique explique comment couper cette option pour voir le groupe. Même chose pour FojjiCore (`InstanceMap.lua`) s'il recouvre la carte.

**Données : cartes reprises de DungeonJournal** (décisions du porteur du projet, 2026-11-26 : les positions des boss sont des faits publiés partout ; les images des cartes sont utilisées en créditant leur auteur). Ni le code ni les textes de DungeonJournal ne sont repris.

- **Source** : DungeonJournal 2.1.5 (Exehn), table `FDJ.DUNGEON_MAPS` de `Core/Journal.lua` : 34 ailes de donjon, par nom anglais. Pour chacune : les étages (`uiMapID` du client et ses tuiles, ou image de l'addon), l'entrée, les passages d'un étage à l'autre (`transitions`), les PNJ qui prennent des quêtes dans le donjon (`turnins`) et les boss (`name`, `floor`, `x`, `y`, coordonnées de 0 à 1 sur l'étage). Le drapeau `rare = true` des boss et leur PNJ viennent de `Data/Dungeons.lua`.
- **Import** (**réalisé**) : `Tools/import/dungeonmaps.lua` découpe la table littérale dans `Core/Journal.lua` et l'évalue sans aucune globale, exécute `Data/Dungeons.lua` dans un environnement isolé, et n'exécute rien d'autre de l'addon. Chaque aile est rattachée à un donjon de `Dungeons.lua` par ses boss (PNJ, puis nom), ou à la main (donjons dont NextStep ne connaît pas les boss) ; les donjons de Forever absents des données de NextStep (prison d'Alcaz, Blackmaw Hold, Krol'dok, Terrasse du Façonneur, Cité engloutie) gardent une clé propre, marquée `extra`. Sortie : `Data/Imported/DungeonJournal/Maps.lua` (format : [DATA_FORMAT.md](DATA_FORMAT.md#cartes-des-donjons)) et le rapport `Tools/import/dungeonmaps-report.md`. Premier import : 34 ailes, 59 étages (39 cartes du client, 21 images), 241 positions de boss dont 18 rares, 34 entrées, 17 passages, 5 PNJ de quêtes. 20 boss rares du journal n'ont pas de position sur sa carte, 3 boss pas de PNJ connu : listés dans le rapport. À relancer à chaque mise à jour de DungeonJournal.
- **Images** : les cartes des donjons de Forever et les retouches des cartes classiques (`MapPatches`, Grottes des Lamentations complètes) sont celles de DungeonJournal. Elles ne sont **pas copiées** dans NextStep, dont le dépôt est public et qui est publié sur CurseForge : le fichier généré garde leur chemin (`Interface\AddOns\ForeverDungeonJournal\Media\…`), et le jeu les lit dans le dossier de DungeonJournal s'il est installé. Sans DungeonJournal, seuls les étages qui ont une carte du client s'affichent. Elles sont dessinées sur le canevas de la carte native, **sous** les repères des membres du groupe.
- **Crédits** : DungeonJournal (Exehn) et Santiago Reyes (cartographie de Blackmaw Hold et d'Atal'Byzal, étages marqués `reyes`) dans `CREDITS.md`, [DATA_SOURCES.md](DATA_SOURCES.md) et en tête du fichier généré ; l'infobulle d'un étage de Santiago Reyes le cite.
- **Donjons propres à Forever** : leurs positions sont rapportées aux images de DungeonJournal. Le groupe n'y apparaît que si le client a aussi une carte de ce donjon (`uiMapID`) sur laquelle placer ses membres : à vérifier donjon par donjon. Sinon, la carte montre l'image, les boss et les quêtes, sans le groupe.
- **Grottes des Lamentations** : la carte du client est celle d'après le patch 4.1, sans le dédale de l'est que Forever a gardé. Les positions sont les mêmes à l'ouest ; Pythas et Skum tombent sur une partie non dessinée de la carte. Ils sont affichés quand même.
- **En complément, positions apprises** en jeu, au niveau du compte, comme le butin appris : position du joueur sur la carte du donjon (`C_Map.GetPlayerMapPosition`, qui reste lisible pour soi) quand un boss meurt (`ENCOUNTER_END`) ou que son butin est ouvert (`LOOT_OPENED`, `GetLootSourceInfo`). Elles ne servent qu'aux boss que la table n'a pas.

**Repli si la carte native ne montre pas le groupe en donjon** (**impossible** : le joueur lui-même n'a pas de position en instance, il n'y a rien à envoyer) : chaque joueur NextStep envoie sa propre position au groupe (message d'addon, deux fois par seconde au plus, seulement carte ouverte chez quelqu'un), et NextStep dessine les autres. Seuls les joueurs équipés de NextStep apparaîtraient : solution de second choix.

**Pistes pour une position approchée** (à mesurer : section « Donjon : indices de position » de `/nsdiag donjon`, et changements de sous-zone notés automatiquement) : faute de coordonnées, placer chaque membre à peu près, par message d'addon entre joueurs NextStep. (1) **Dernier repère connu** : un membre qui cible ou combat un PNJ placé (boss, rare, PNJ de quête, numéro tiré du GUID) est montré près de lui, avec l'âge de l'information. (2) **Sous-zone** : si le jeu nomme les salles en instance (`GetSubZoneText`), chaque membre est placé dans sa salle et son étage. (3) **Proximité** : `UnitInRange`, `CheckInteractDistance` et `UnitIsVisible` disent qui est près du joueur. (4) **Repère manuel** : « je suis ici » posé d'un clic sur la carte du donjon. (5) **Estime** depuis l'entrée (direction et vitesse) : peu probable, dérive vite, et `GetPlayerFacing` est sans doute caché en instance.

**Étapes** (chacune sa version) :

1. **Import** des cartes de DungeonJournal (hors jeu), avec son rapport et ses tests : **réalisé**.
2. **Diagnostic en donjon** (**réalisé** le 2026-11-26 à Zul'Farrak : `/nsdiag donjon`, et combats de boss notés automatiquement ; résultat en tête de section) : carte renvoyée par `C_Map.GetBestMapForUnit("player")` et ses textures ; membres du groupe dessinés par la carte native après `SetMapID` sur l'étage ; `UnitPosition` et `C_Map.GetPlayerMapPosition` pour le joueur et pour `party1` ; `GetInstanceInfo` ; `ENCOUNTER_START` / `ENCOUNTER_END` pour un boss classique ; cartes du client pour les donjons propres à Forever.
3. Carte native sur l'étage du donjon, bouton de bascule, message de cohabitation : **réalisé**.
4. Repères des boss, boss tués grisés, rares, entrée et passages d'étage : **réalisé**.
5. Repères des quêtes (PNJ de quêtes du donjon, boss visés par une quête du journal) : **réalisé**.
6. ~~Si besoin : repli par messages d'addon.~~ Impossible (aucune position en instance).

**Réalisé** (`Modules/UI/DungeonMap.lua`, module `DungeonMap`, actif par défaut) :

- **Donjon en cours** : carte du client du personnage (`C_Map.GetBestMapForUnit`) retrouvée parmi les étages importés, sinon instance (`GetInstanceInfo`, `instance` de `DB.dungeons`), sinon nom du donjon (traduit par le client, ou nom anglais de l'aile pour les donjons `extra`). Hors donjon (`IsInInstance` autre que `party` ou `raid`), rien ne change.
- **Ouverture** (`HookScript` sur `OnShow` de `WorldMapFrame`, option « Ouvrir la carte du donjon avec la carte du monde ») : si la carte ne montre pas déjà un étage du donjon, `SetMapID` sur l'étage du personnage, sinon le premier ; revérifié 0,1 s plus tard (la carte de Forever peut remettre la carte précédente, d'après DungeonJournal).
- **Étage avec carte du client** : fournisseur de données (`MapCanvasDataProviderMixin`). Les retouches et l'image complète de DungeonJournal (Grottes des Lamentations) sur un cadre du canevas juste au-dessus du fond ; les repères à `PIN_LEVEL` (1500) au-dessus du canevas, sous les membres du groupe. Taille constante à l'écran (divisée par l'échelle du canevas).
- **Étage sans carte du client** (pas de `map`, ou une carte de WoW Classic que le client de Forever ne connaît pas : `C_Map.GetMapInfo` vide ou aucune couche dans `C_Map.GetMapArtLayers` ; la donner à `SetMapID` casse la carte du monde) : panneau noir sur la zone de la carte (`ScrollContainer`), image de DungeonJournal centrée à ses proportions (1002 × 668), titre (donjon, étage), boutons < et > entre les étages. Sans DungeonJournal installé (`C_AddOns.DoesAddOnExist`), un message remplace l'image ; les repères restent.
- **Repères** : crâne doré (boss), étoile argentée (rare ; les autres points d'apparition d'un même rare aussi), flèche verte (entrée, passages : un clic montre l'étage d'arrivée), point d'interrogation (PNJ de quêtes) ; petite marque de quête sur un boss visé par une quête du journal. Boss tué : grisé (`ENCOUNTER_END` réussi, reconnu par son numéro de rencontre, repris de DungeonJournal et le même dans toutes les langues, sinon par le nom donné par l'événement ; mémorisé par personnage pour l'instance en cours, oublié dans une autre). Infobulle : nom traduit (`DB:GetName`), rare, tué, quêtes du journal ; clic sur un boss : onglet Donjons du journal sur ce donjon.
- **Bouton** « Carte du monde » / « Carte du donjon » en haut à droite de la carte, en donjon seulement : carte parente de l'étage (`parentMapID`), ou retour à l'étage.
- **Mention de l'auteur** en bas à droite : « Carte : Santiago Reyes (sreyesmaps.com), via DungeonJournal » sur ses étages, « Détails de la carte : DungeonJournal (Exehn) » sur les autres images et retouches.
- **Cohabitation** : si DungeonJournal est chargé avec sa carte sur la carte du monde, elle passe par-dessus celle de NextStep ; un message (une fois par session) explique comment la couper.
- **Options** : ouverture automatique, boss rares, PNJ de quêtes et marques de quête.

Plus tard : la flèche et les repères du guide à l'intérieur des donjons (aujourd'hui masqués en instance).

- **[À vérifier]** sur Forever : boss tués grisés (numéro de rencontre d'`ENCOUNTER_END`) ; images de DungeonJournal lues depuis son dossier.

---

## 10. Idées à l'étude

Idées retenues sur le principe, pas encore planifiées.

### Prix de l'hôtel des ventes

Inspiré d'Auctionator, en version légère : prix mémorisés lors des visites à l'hôtel des ventes, utilisés pour le choix des récompenses de quête, l'objectif « or » des métiers et les infobulles. Pas d'interface de vente. **[À vérifier]** Type d'hôtel des ventes sur Forever (Classic ou moderne).

### Écartées

- **Auras** (Forever Aura) et **options diverses** (Leatrix Plus) : peu prioritaires ; les auras sont en outre très limitées par les *secret values*.
- **Refonte de l'interface** (EllesmereUI) : contraire au principe 3.
- **Guide de leveling** (RestedXP) : c'est déjà le cœur de NextStep.
- **Partage automatique des données entre joueurs NextStep** (noms appris, sorts des maîtres, points de récolte) : trop complexe (pas d'envoi « à proximité », protection contre les données fausses, limites des messages d'addon) et contraire au principe 2.

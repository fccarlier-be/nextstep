-- Recette du guide sur mesure d'Ilhron (chasseur Alliance) : du niveau 56 au niveau 60,
-- sans quête dont un objectif dépend d'un butin incertain. Composée par
-- Tools/custom/compose.lua (docs/DATA_FORMAT.md, « Guides sur mesure »).
--
-- Trajet : la fin des Steppes ardentes, les Terres foudroyées et le marais des Chagrins
-- (où il en est), Forgefer, les Maleterres de l'Ouest (et l'ouest des Maleterres de l'Est),
-- puis Kalimdor une seule fois : Darnassus, le Berceau-de-l'Hiver (avec Un'Goro, Gangrebois
-- et Reflet-de-Lune), le mont Hyjal et Silithus. Les tranches reprennent les guides de
-- Polestar, déjà ordonnés pour les déplacements ; les sauts d'un guide à l'autre suivent
-- leurs propres trajets (vols, bateaux). Quelques étapes propres ajoutent des quêtes sûres
-- que ces guides n'ont pas, là où le trajet passe déjà.

-- Positions : forever-db (repère du client), comme les guides de Polestar sans f = "e".
local FALLEN_HERO = { map = 1435, x = 34.38, y = 66.08 }

return {
    id = "custom/alliance/ilhron-56-60",
    title = "Ilhron: 56 to 60, no uncertain loot",
    folder = "Custom",
    faction = "Alliance",
    classes = { "HUNTER" },
    minLevel = 56,
    maxLevel = 60,
    zone = 1422,
    pitch = "The end of the {zone:1428} and the {zone:1419}, {zone:1422}, then {zone:1452}, {area:616} and {zone:1451}.",
    why = "Only quests whose objectives never wait on a drop below 100 %.",
    output = "addon/NextStep_Alliance/Data/Custom.lua",
    report = "docs/reports/guide-ilhron-56-60.md",
    reportTitle = "Guide sur mesure : Ilhron, du niveau 56 au niveau 60",

    sections = {
        -- Morgan's Vigil, Nethergarde, puis le Héros déchu dans le marais des Chagrins.
        { guide = "forever/alliance/50-60/01-burning-steppes", from = 20, to = 35 },
        {
            title = "Les serviteurs des seigneurs démons (début)",
            steps = {
                {
                    title = "{npc:7572}",
                    note = "His tale told, the Fallen Hero asks you to slay the servants of four demon lords, by their stones in the {zone:1435}, {zone:1430} and {zone:1419}.",
                    goals = {
                        { t = "accept", quest = 2681, npc = 7572, map = FALLEN_HERO.map, x = FALLEN_HERO.x, y = FALLEN_HERO.y, minLevel = 45, qlvl = 57 },
                    },
                },
                {
                    title = "Servants of Grol and Sevine",
                    note = "Grol's servants (53-54) stand by the stones in the south-west of the {zone:1435}; Sevine's (55-56) just over the border, at the south-east end of {zone:1430}. Only three of each: wait for a respawn if needed.",
                    goals = {
                        { t = "kill", quest = 2681, oi = 2, npc = 7669, count = 3, target = "Servant of Grol", map = 1435, x = 19, y = 80, lvl = 54 },
                        { t = "kill", quest = 2681, oi = 4, npc = 7671, count = 3, target = "Servant of Sevine", map = 1430, x = 71, y = 93, lvl = 56 },
                    },
                },
            },
        },
        -- Retour dans les Terres foudroyées : Danneth, Nethergarde.
        { guide = "forever/alliance/50-60/01-burning-steppes", from = 36, to = 43 },
        {
            title = "Les serviteurs des seigneurs démons (fin)",
            steps = {
                {
                    title = "Servants of Allistarj and Razelikh",
                    note = "Allistarj's servants (54-55) guard the stones in the north-east of the {zone:1419}; Razelikh's (57) the stones in the middle of the zone, south-west of them.",
                    goals = {
                        { t = "kill", quest = 2681, oi = 3, npc = 7670, count = 3, target = "Servant of Allistarj", map = 1419, x = 64, y = 41, lvl = 55 },
                        { t = "kill", quest = 2681, oi = 1, npc = 7668, count = 9, target = "Servant of Razelikh", map = 1419, x = 57, y = 54, lvl = 57 },
                    },
                },
                {
                    title = "{npc:7572}",
                    note = "Back north to the Fallen Hero. Corporal Thund Splithoof waits beside him, with the spectral lockbox.",
                    goals = {
                        { t = "turnin", quest = 2681, npc = 7572, map = FALLEN_HERO.map, x = FALLEN_HERO.x, y = FALLEN_HERO.y },
                        { t = "accept", quest = 2702, npc = 7572, map = FALLEN_HERO.map, x = FALLEN_HERO.x, y = FALLEN_HERO.y, pre = { 2681 }, qlvl = 57 },
                        { t = "turnin", quest = 2702, npc = 7750, map = 1435, x = 33.5, y = 66 },
                        { t = "accept", quest = 2701, npc = 7750, map = 1435, x = 33.5, y = 66, pre = { 2702 }, qlvl = 57 },
                        { t = "turnin", quest = 2701, object = 141980, map = 1435, x = 33.3, y = 66.2 },
                    },
                },
            },
        },
        -- Pierre de foyer pour Forgefer.
        { guide = "forever/alliance/50-60/01-burning-steppes", from = 44, to = 44 },
        -- Archesonus, à Forgefer : les reliques des Steppes.
        { guide = "forever/alliance/50-60/01-burning-steppes", from = 50, to = 50 },
        -- Forgefer (maître des chasseurs, Silithus), Austrebrune, Chillwind et les Maleterres,
        -- jusqu'au vol pour Menethil.
        { guide = "forever/alliance/50-60/04-western-plaguelands", from = 13, to = 93 },
        -- Bateau pour Auberdine.
        { guide = "forever/alliance/50-60/01-burning-steppes", from = 52, to = 52 },
        -- Rut'theran et Darnassus.
        { guide = "forever/alliance/50-60/04-western-plaguelands", from = 1, to = 8 },
        -- Berceau-de-l'Hiver, avec « Activité des Tombe-hiver » de Salfa (réputation des
        -- Grumegueules) : prise près de Donova, tuée au village Tombe-hiver après Long-guet,
        -- rendue avant le tunnel de la fin.
        { guide = "forever/alliance/50-60/03-winterspring", from = 1, to = 8 },
        { guide = "forever/reputation/timbermaw-hold", from = 7, to = 7 },
        { guide = "forever/alliance/50-60/03-winterspring", from = 9, to = 84 },
        { guide = "forever/reputation/timbermaw-hold", from = 8, to = 8 },
        { guide = "forever/alliance/50-60/03-winterspring", from = 85, to = 87 },
        { guide = "forever/reputation/timbermaw-hold", from = 9, to = 9 },
        { guide = "forever/alliance/50-60/03-winterspring", from = 88, to = 88 },
        { guide = "forever/50-60/mount-hyjal" },
        { guide = "forever/alliance/50-60/06-silithus" },
    },

    -- Exclusions décidées à la main, en plus des règles de l'outil.
    exclude = {
        [6031] = "trente étoffes runiques : butin incertain des humanoïdes",
        [5211] = "les esprits de Darrowshire n'apparaissent pas à chaque goule tuée",
    },
    -- Quêtes gardées malgré les règles : l'objet vient d'objets du monde, que forever-db
    -- ne relie pas à la quête.
    allow = {
        [5149] = "la poupée de Pamela s'assemble de trois morceaux ramassés dans les maisons",
    },

    names = {
        ["npc:7669"] = "Servant of Grol",
        ["npc:7670"] = "Servant of Allistarj",
        ["npc:7671"] = "Servant of Sevine",
        ["npc:7668"] = "Servant of Razelikh",
        ["npc:7750"] = "Corporal Thund Splithoof",
        ["object:141980"] = "Spectral Lockbox",
        ["quest:2681"] = "The Stones That Bind Us",
        ["quest:2702"] = "Heroes of Old",
        ["quest:2701"] = "Heroes of Old",
    },

    -- Nom du dossier du journal des guides (texte commun à tous les guides).
    sharedTexts = {
        frFR = { Custom = "Sur mesure" },
    },

    texts = {
        frFR = {
            ["Ilhron: 56 to 60, no uncertain loot"] = "Ilhron : du 56 au 60, sans butin incertain",
            ["The end of the {zone:1428} and the {zone:1419}, {zone:1422}, then {zone:1452}, {area:616} and {zone:1451}."] =
                "La fin des {zone:1428} et les {zone:1419}, les {zone:1422}, puis le {zone:1452}, le {area:616} et {zone:1451}.",
            ["Only quests whose objectives never wait on a drop below 100 %."] =
                "Seulement des quêtes dont aucun objectif ne dépend d'un butin à moins de 100 %.",
            ["His tale told, the Fallen Hero asks you to slay the servants of four demon lords, by their stones in the {zone:1435}, {zone:1430} and {zone:1419}."] =
                "Son récit terminé, le Héros déchu vous demande de tuer les serviteurs de quatre seigneurs démons, près de leurs pierres dans le {zone:1435}, le {zone:1430} et les {zone:1419}.",
            ["Servants of Grol and Sevine"] = "Serviteurs de Grol et de Sevine",
            ["Grol's servants (53-54) stand by the stones in the south-west of the {zone:1435}; Sevine's (55-56) just over the border, at the south-east end of {zone:1430}. Only three of each: wait for a respawn if needed."] =
                "Les serviteurs de Grol (53-54) se tiennent près des pierres au sud-ouest du {zone:1435} ; ceux de Sevine (55-56) juste de l'autre côté de la limite, au bout sud-est du {zone:1430}. Il n'y en a que trois de chaque : attendez leur retour s'il le faut.",
            ["Servants of Allistarj and Razelikh"] = "Serviteurs d'Allistarj et de Razelikh",
            ["Allistarj's servants (54-55) guard the stones in the north-east of the {zone:1419}; Razelikh's (57) the stones in the middle of the zone, south-west of them."] =
                "Les serviteurs d'Allistarj (54-55) gardent les pierres au nord-est des {zone:1419} ; ceux de Razelikh (57), les pierres du milieu de la zone, au sud-ouest des premières.",
            ["Back north to the Fallen Hero. Corporal Thund Splithoof waits beside him, with the spectral lockbox."] =
                "Retour au nord, auprès du Héros déchu. Le caporal Thund Fendsabot l'attend à côté, avec le coffret spectral.",
        },
    },
}

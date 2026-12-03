-- Recette du second guide sur mesure d'Ilhron (chasseur Alliance) : du niveau 57 au
-- niveau 60, en solo et sans quête dont un objectif dépend d'un butin incertain. Composée
-- par Tools/custom/compose.lua (docs/DATA_FORMAT.md, « Guides sur mesure »).
--
-- Même trajet que ilhron-56-60.lua, sans les quêtes de groupe : la suite du Héros déchu
-- (« The Stones That Bind Us », serviteurs invoqués trop forts pour un joueur seul), les
-- quêtes où il faut tuer un élite, et celles que Polestar réserve aux groupes. Les quêtes
-- ignorées en jeu (clic droit dans le guide) sont aussi retirées, d'après les
-- SavedVariables passées à l'outil.

return {
    id = "custom/alliance/ilhron-57-60",
    title = "Ilhron: 57 to 60, solo",
    folder = "Custom",
    faction = "Alliance",
    classes = { "HUNTER" },
    minLevel = 57,
    maxLevel = 60,
    zone = 1422,
    pitch = "The end of the {zone:1428} and the {zone:1419}, {zone:1422}, then {zone:1452}, {area:616} and {zone:1451}.",
    why = "Quests a hunter can do alone, none waiting on a drop below 100 %.",
    output = "addon/NextStep_Alliance/Data/Custom/ilhron-57-60.lua",
    report = "docs/reports/guide-ilhron-57-60.md",
    reportTitle = "Guide sur mesure : Ilhron, du niveau 57 au niveau 60, en solo",
    solo = true,
    honorIgnored = true,

    sections = {
        -- Morgan's Vigil, Nethergarde, puis les Terres foudroyées.
        { guide = "forever/alliance/50-60/01-burning-steppes", from = 20, to = 43 },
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
        [2681] = "quête de groupe : les serviteurs des seigneurs démons sont trop forts seul",
    },
    -- Quêtes gardées malgré les règles : l'objet vient d'objets du monde, que forever-db
    -- ne relie pas à la quête.
    allow = {
        [5149] = "la poupée de Pamela s'assemble de trois morceaux ramassés dans les maisons",
    },

    texts = {
        frFR = {
            ["Ilhron: 57 to 60, solo"] = "Ilhron : du 57 au 60, en solo",
            ["The end of the {zone:1428} and the {zone:1419}, {zone:1422}, then {zone:1452}, {area:616} and {zone:1451}."] =
                "La fin des {zone:1428} et les {zone:1419}, les {zone:1422}, puis le {zone:1452}, le {area:616} et {zone:1451}.",
            ["Quests a hunter can do alone, none waiting on a drop below 100 %."] =
                "Des quêtes qu'un chasseur fait seul, dont aucune ne dépend d'un butin à moins de 100 %.",
        },
    },
}

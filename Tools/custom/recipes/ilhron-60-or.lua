-- Recette du guide d'or d'Ilhron (chasseur Alliance, niveau 60) : des quêtes faciles qui
-- rapportent de l'or, pour la monture rapide. Composée par Tools/custom/compose.lua
-- (docs/DATA_FORMAT.md, « Guides sur mesure »).
--
-- « Faciles » : faisables seul (pas d'élite à tuer, pas de quête de groupe), sans objectif
-- qui dépend d'un butin incertain. Au niveau 60, l'expérience d'une quête est versée en
-- argent : l'outil estime l'or de chaque quête (argent de la récompense quand forever-db
-- le connaît, plus l'expérience convertie au taux supposé copperPerXP) et retire celles
-- qui rapportent moins de minPerQuest, sauf si elles ouvrent une suite qui rapporte plus.
-- Les quêtes déjà rendues d'après les SavedVariables passées à l'outil sont retirées ; en
-- jeu, le guide passe de lui-même celles que ces données ignorent.

return {
    id = "custom/alliance/ilhron-60-or",
    title = "Ilhron: gold at 60, solo",
    folder = "Custom",
    faction = "Alliance",
    classes = { "HUNTER" },
    minLevel = 60,
    maxLevel = 60,
    zone = 1451,
    pitch = "Quests left in {zone:1451}, {zone:1449} and {zone:1452}, then {zone:1422} and {zone:1423}.",
    why = "At level 60 quest experience is paid in gold: easy solo quests, none waiting on a drop below 100 %.",
    output = "addon/NextStep_Alliance/Data/Custom/ilhron-60-or.lua",
    report = "docs/reports/guide-ilhron-60-or.md",
    reportTitle = "Guide sur mesure : Ilhron, de l'or au niveau 60, en solo",
    solo = true,
    honorIgnored = true,
    skipDone = true,
    gold = {
        level = 60,
        -- Taux supposé de conversion de l'expérience en argent au niveau maximum, en pièces
        -- de cuivre par point : à vérifier en jeu.
        copperPerXP = 6,
        -- Seuil par quête (suite comprise) : 1 po 50 pa.
        minPerQuest = 15000,
    },

    -- Tranches choisies pour le trajet : Silithus, Un'Goro juste à côté, Berceau-de-l'Hiver,
    -- puis les Maleterres. Laissés de côté : les quêtes qui se prennent à Rut'theran ou à
    -- Cabestan (aller-retour de plus), les Steppes ardentes et Hyjal (plus rien de rentable
    -- d'après le tri), et les guides du 40-50 (quêtes grises, presque rien en or au 60).
    sections = {
        -- Silithus, sans le début à Long-guet : Ilhron y est déjà.
        { guide = "forever/alliance/50-60/06-silithus", from = 5, to = 28 },
        -- Un'Goro, en vol direct depuis Fort Cénarien.
        { guide = "forever/alliance/50-60/03-winterspring", from = 23, to = 50 },
        -- Berceau-de-l'Hiver : Long-guet et Donova, puis Kel'Theril et les sauvages.
        { guide = "forever/alliance/50-60/03-winterspring", from = 1, to = 8 },
        { guide = "forever/alliance/50-60/03-winterspring", from = 72, to = 87 },
        -- Royaumes de l'Est : Forgefer, les Maleterres de l'Ouest et de l'Est, Hurlevent.
        { guide = "forever/alliance/50-60/04-western-plaguelands", from = 10, to = 94 },
    },

    -- Exclusions décidées à la main, en plus des règles de l'outil (comme le guide du 57 au 60).
    exclude = {
        [6031] = "trente étoffes runiques : butin incertain des humanoïdes",
        [5211] = "les esprits de Darrowshire n'apparaissent pas à chaque goule tuée",
        [2681] = "quête de groupe : les serviteurs des seigneurs démons sont trop forts seul",
    },
    allow = {
        [5149] = "la poupée de Pamela s'assemble de trois morceaux ramassés dans les maisons",
    },

    texts = {
        frFR = {
            ["Ilhron: gold at 60, solo"] = "Ilhron : de l'or au niveau 60, en solo",
            ["Quests left in {zone:1451}, {zone:1449} and {zone:1452}, then {zone:1422} and {zone:1423}."] =
                "Les quêtes restantes en {zone:1451}, à {zone:1449} et au {zone:1452}, puis dans les {zone:1422} "
                .. "et les {zone:1423}.",
            ["At level 60 quest experience is paid in gold: easy solo quests, none waiting on a drop below 100 %."] =
                "Au niveau 60, l'expérience des quêtes est payée en or : des quêtes faciles, en solo, dont aucune "
                .. "ne dépend d'un butin à moins de 100 %.",
        },
    },
}

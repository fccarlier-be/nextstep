local wow = require("wow")

local ELWYNN = "forever/alliance/human/01-elwynn-forest"
local WESTFALL = "forever/alliance/02-westfall"

local function countGuides(DB, filter)
    local count = 0
    for _ in DB:IterateGuides(filter) do
        count = count + 1
    end
    return count
end

local function byFaction(faction)
    return function(guide)
        return guide.faction == faction
    end
end

-- Remplace des fonctions du client avant le chargement (noms fournis par le jeu).
local function withClient(apis)
    return function()
        for name, api in pairs(apis) do
            _G[name] = api
        end
    end
end

describe("Données importées", function()
    it("ne charge que les guides de la faction du personnage", function()
        local alliance = wow.boot({ faction = "Alliance" }).ns.DB
        expect(countGuides(alliance, byFaction("Alliance")) > 0, "des guides Alliance")
        expect_eq(countGuides(alliance, byFaction("Horde")), 0, "aucun guide Horde")
        local common = countGuides(alliance, function(guide)
            return guide.faction == nil
        end)
        expect(common > 0, "des guides communs (classes, métiers...)")

        local horde = wow.boot({ faction = "Horde" }).ns.DB
        expect(countGuides(horde, byFaction("Horde")) > 0, "des guides Horde")
        expect_eq(countGuides(horde, byFaction("Alliance")), 0, "aucun guide Alliance")
    end)

    it("conserve la structure d'un guide de départ", function()
        local DB = wow.boot({ faction = "Alliance" }).ns.DB
        local guide = DB:GetGuide(ELWYNN)
        expect(guide, "guide de la forêt d'Elwynn")
        expect_eq(guide.races, { "HUMAN" })
        expect_eq(guide.zone, 1429)
        expect_eq(guide.next, { WESTFALL })
        local first = guide.steps[1].goals[1]
        expect_eq(first.t, "accept")
        expect_eq(first.quest, 783)
        expect_eq(first.npc, 823)
        expect(first.npcName == nil and first.title == nil, "les noms anglais sont retirés des objectifs")
    end)

    it("convertit les jetons de race au format du client", function()
        local DB = wow.boot({ faction = "Horde" }).ns.DB
        local valid = { HUMAN = true, DWARF = true, GNOME = true, NIGHTELF = true, ORC = true,
            TROLL = true, TAUREN = true, SCOURGE = true, SKYBORNE = true }
        for id, guide in DB:IterateGuides() do
            for _, race in ipairs(guide.races or {}) do
                expect(valid[race], id .. " : jeton de race inconnu " .. race)
            end
        end
    end)

    it("référence les maîtres candidats dans la réserve du guide", function()
        local guide = wow.boot({ faction = "Alliance" }).ns.DB:GetGuide(ELWYNN)
        local found = false
        for _, step in ipairs(guide.steps) do
            for _, goal in ipairs(step.goals) do
                if goal.candidates then
                    found = true
                    for _, index in ipairs(goal.candidates) do
                        expect(guide.pool[index] and guide.pool[index].npc, "index valide dans pool")
                    end
                end
            end
        end
        expect(found, "au moins une étape « voir le maître »")
    end)

    it("donne les noms anglais sur un client anglais", function()
        local DB = wow.boot({ locale = "enUS" }).ns.DB
        expect_eq(DB:GetName("npc", 197), "Marshal McBride")
        expect_eq(DB:GetName("quest", 7), "Kobold Camp Cleanup")
    end)

    it("donne les noms français sur un client français", function()
        local DB = wow.boot({ locale = "frFR" }).ns.DB
        expect_eq(DB:GetName("quest", 7), "Nettoyer le camp des kobolds")
    end)

    it("préfère la variante d'un guide en anglais", function()
        local DB = wow.boot({ locale = "enUS", faction = "Alliance" }).ns.DB
        local westfall = DB:GetGuide(WESTFALL)
        expect_eq(DB:GetName("zone", 1453), "Stormwind City")
        expect_eq(DB:GetName("zone", 1453, westfall), "Stormwind")
    end)

    it("utilise le nom fourni par le client quand la traduction manque", function()
        local DB = wow.boot({
            locale = "frFR",
            beforeInit = withClient({
                C_Map = {
                    GetAreaInfo = function(id)
                        return id == 24 and "Abbaye de Comté-du-Nord" or nil
                    end,
                },
            }),
        }).ns.DB
        expect_eq(DB:Render("{area:24}"), "Abbaye de Comté-du-Nord")
    end)

    it("traduit et complète un texte de guide", function()
        local DB = wow.boot({ locale = "frFR", faction = "Alliance" }).ns.DB
        local guide = DB:GetGuide(WESTFALL)
        local rendered = DB:Render("Back to {area:108}", guide)
        expect(rendered:find("^Retour à "), "texte traduit : " .. rendered)
        expect(not rendered:find("{"), "plus aucun {genre:id} : " .. rendered)
    end)

    it("affiche ? pour un nom introuvable", function()
        local DB = wow.boot({ locale = "enUS" }).ns.DB
        expect_eq(DB:Render("Talk to {npc:999999999}"), "Talk to ?")
    end)

    it("enregistre la source, les guides retirés et les repères de cartes", function()
        local DB = wow.boot().ns.DB
        expect_eq(DB.sources[1].name, "Polestar")
        expect(next(DB.retired), "des anciens identifiants de guides")
        expect(DB.mapFrames.era[1429], "repère « era » de la forêt d'Elwynn")
    end)

    it("charge les superpositions de la carte sans brouillard", function()
        local DB = wow.boot().ns.DB
        local client
        for _, source in ipairs(DB.sources) do
            if source.name == "Client Forever" then
                client = source
            end
        end
        expect(client and client.version, "source « Client Forever » et sa version")
        local maps, overlays = 0, 0
        for mapArtID, list in pairs(DB.mapOverlays) do
            maps = maps + 1
            for _, overlay in ipairs(list) do
                overlays = overlays + 1
                local width, height = overlay[1], overlay[2]
                local tiles = math.ceil(width / 256) * math.ceil(height / 256)
                expect_eq(#overlay, 4 + tiles, ("tuiles de la carte %d (%dx%d)"):format(mapArtID, width, height))
            end
        end
        expect(maps > 50 and overlays > 1000, ("%d cartes, %d superpositions"):format(maps, overlays))
    end)

    it("charge les cartes des donjons reprises de DungeonJournal", function()
        local DB = wow.boot().ns.DB
        local known = {}
        for _, dungeon in ipairs(DB.dungeons) do
            known[dungeon.key] = true
        end
        local bosses, rares, reyes = 0, 0, 0
        for key, wings in pairs(DB.dungeonMaps) do
            for _, wing in ipairs(wings) do
                expect(known[key] or wing.extra, key .. " : donjon inconnu de NextStep sans marque « extra »")
                expect(#wing.floors > 0, wing.name .. " : aucun étage")
                for _, floor in ipairs(wing.floors) do
                    expect(floor.map or floor.image, wing.name .. " : étage sans carte ni image")
                    if floor.image then
                        expect(floor.image:find("^Interface\\AddOns\\ForeverDungeonJournal\\"),
                            wing.name .. " : image hors du dossier de DungeonJournal")
                    end
                    reyes = reyes + (floor.reyes and 1 or 0)
                end
                for _, boss in ipairs(wing.bosses) do
                    bosses = bosses + 1
                    rares = rares + (boss.rare and 1 or 0)
                    expect(wing.floors[boss.f], wing.name .. " : étage inconnu pour " .. boss.name)
                    expect(boss.x >= 0 and boss.x <= 1 and boss.y >= 0 and boss.y <= 1, boss.name .. " : hors carte")
                end
            end
        end
        expect(DB.dungeonMaps.deadmines and DB.dungeonMaps.deadmines[1].floors[1].map == 291, "Mortemines, étage 1")
        expect(bosses > 200 and rares > 10 and reyes > 0, ("%d boss, %d rares, %d étages de Reyes"):format(bosses,
            rares, reyes))
    end)
end)

local function readText(path)
    local file = assert(io.open(path, "rb"), "fichier manquant : " .. path)
    local content = file:read("*a")
    file:close()
    return content
end

local function contains(text, part)
    return text:find(part, 1, true) ~= nil
end

describe("Formules des guides traduites par NextStep", function()
    it("traduit une formule récurrente que Polestar ne traduit pas", function()
        local DB = wow.boot({ locale = "frFR", faction = "Alliance" }).ns.DB
        local guide = DB:GetGuide("forever/alliance/02-westfall")
        local zone = DB:GetName("zone", 1436, guide)
        expect_eq(DB:Render("{zone:1436}: kill these as you meet them", guide), zone .. " : à tuer en chemin")
        expect_eq(DB:Translate("Fly to {zone:1453}"), "Volez jusqu'à {zone:1453}", "traduction de Polestar d'abord")
        expect_eq(DB:Translate("Hearth to {zone:99999}"), "Pierre de foyer vers {zone:99999}")
        expect_eq(DB:Translate("Texte jamais vu {npc:1}"), "Texte jamais vu {npc:1}", "inconnu : l'anglais")
    end)

    it("traduit les notes des guides que Polestar ne traduit pas", function()
        local DB = wow.boot({ locale = "frFR", faction = "Alliance" }).ns.DB
        -- Note de deux paragraphes (étape de Ruisselune, Marche de l'Ouest).
        local note = "Defias Pathstalkers and Knuckledusters walk {area:20}; Highwaymen (level 17) patrol the "
            .. "hills south and east of it in pairs: pull them apart. {area:1581} entrance in the smithy is a "
            .. "group dungeon.\nCareful: The camps in the hills hold mixed groups of Defias, so it is easy to "
            .. "pull more than one at a time if you are low level."
        local french = DB:Translate(note)
        expect(french ~= note, "note traduite")
        expect(french:find("Attention", 1, true) and french:find("{area:1581}", 1, true), french)
        expect_eq(DB:Translate("Sacks of Oats in the fields around the farm"),
            "Sacs d'avoine dans les champs autour de la ferme")
    end)

    it("remet les noms à leur place, même dans un autre ordre", function()
        local game = wow.boot({ locale = "frFR" })
        local DB = game.ns.DB
        DB:AddTemplates("frFR", function() return { ["{1} gives {2}"] = "{2} vient de {1}" } end)
        expect_eq(DB:Translate("{npc:1} gives {item:2}"), "{item:2} vient de {npc:1}")
    end)

    it("dit sur quels monstres trouver un objet à ramasser", function()
        local DB = wow.boot({ faction = "Alliance" }).ns
        local guide = DB.DB:GetGuide("forever/alliance/02-westfall")
        local goal = { t = "collect", item = 731, fromNpcs = {
            { npc = 454, npcName = "Young Goretusk" }, { npc = 157, npcName = "Goretusk" } } }
        local source = DB.GuideLabels.CollectSource(goal, guide)
        expect(source:find("Young Goretusk", 1, true) and source:find("Goretusk", 1, true), source)
        local object = DB.GuideLabels.CollectSource({ t = "collect", fromKind = "object", fromId = 562103 }, guide)
        expect(object and object:find("Waterlogged Saw", 1, true), tostring(object))
        expect_eq(DB.GuideLabels.CollectSource({ t = "kill", npc = 1 }, guide), nil)
    end)
end)

describe("Licences livrées avec l'addon", function()
    it("inclut le texte de la GPL, identique à celui du dépôt", function()
        expect(readText("addon/NextStep/LICENSE.txt") == readText("LICENSE"),
            "addon/NextStep/LICENSE.txt doit être une copie de LICENSE")
    end)

    it("place les notices des sources à côté de chaque dossier de données importées", function()
        local folders = {
            "addon/NextStep/Data/Imported/Polestar/",
            "addon/NextStep_Alliance/Data/",
            "addon/NextStep_Horde/Data/",
        }
        for _, folder in ipairs(folders) do
            local notice = readText(folder .. "LICENSE-DATA.txt")
            expect(contains(notice, "Copyright (c) 2026 The Polestar authors"), folder .. " : copyright de Polestar")
            expect(contains(notice, "Copyright (c) 2017-2021 Eric Mauser (Shagu)"),
                folder .. " : notice MIT de pfQuest")
            expect(contains(notice, "CMaNGOS"), folder .. " : crédit de CMaNGOS")
        end
        local common = readText(folders[1] .. "LICENSE-DATA.txt")
        expect(contains(common, "Copyright Yendi"), "crédit de DingDB (noms frFR)")
        expect(contains(common, "# Credits of Ding's game data"), "CREDITS.md de DingDB recopié")
    end)

    it("livre la notice MIT de What's Training à côté des sorts importés", function()
        local folder = "addon/NextStep/Data/Imported/WhatsTraining/"
        local notice = readText(folder .. "LICENSE-DATA.txt")
        expect(contains(notice, "MIT License"), "licence MIT")
        expect(contains(notice, "Permission is hereby granted"), "texte complet de la licence")
        local head = readText(folder .. "Spells.lua"):sub(1, 400)
        expect(contains(head, "What's Training") and contains(head, "MIT"), "source et licence en tête")
    end)

    it("rappelle la licence et le copyright de Polestar en tête des fichiers générés", function()
        local files = {
            "addon/NextStep/Data/Imported/Polestar/Guides.lua",
            "addon/NextStep/Data/Imported/Polestar/Meta.lua",
            "addon/NextStep/Data/Imported/Polestar/Names_enUS.lua",
            "addon/NextStep/Data/Imported/Polestar/Names_frFR.lua",
            "addon/NextStep/Data/Imported/Polestar/Texts_frFR.lua",
            "addon/NextStep_Alliance/Data/Guides.lua",
            "addon/NextStep_Horde/Data/Guides.lua",
        }
        for _, path in ipairs(files) do
            local head = readText(path):sub(1, 400)
            expect(contains(head, "Copyright (c) 2026 The Polestar authors"), path .. " : copyright")
            expect(contains(head, "GPL-3.0-only"), path .. " : licence")
        end
    end)
end)

describe("Corrections des guides (Data/Overrides)", function()
    -- Herble Baubbletump (PNJ 3133) ne vend pas de tube en bronze sur Forever ; Polestar
    -- 0.3.7.2 l'a retiré des guides (hôtel des ventes ou Gearcutter Cogspinner).
    it("n'envoie plus acheter le tube en bronze chez Herble Baubbletump", function()
        local game = wow.boot({ faction = "Alliance" })
        for _, guide in game.ns.DB:IterateGuides() do
            for _, step in ipairs(guide.steps) do
                for _, goal in ipairs(step.goals) do
                    if goal.item == 4371 then
                        expect(goal.npc ~= 3133, guide.id .. " : plus chez Herble Baubbletump")
                    end
                end
            end
        end
        expect_eq(#game.errors, 0)
    end)

    it("ne fait accepter « Proche de la famille » qu'après la statuette rendue", function()
        local game = wow.boot({ faction = "Alliance" })
        local found = {}
        for _, guide in game.ns.DB:IterateGuides() do
            for _, step in ipairs(guide.steps) do
                for _, goal in ipairs(step.goals) do
                    if goal.t == "accept" and (goal.quest == 98190 or goal.quest == 98191) then
                        found[goal.quest] = goal.pre and goal.pre[1]
                    end
                end
            end
        end
        expect_eq(found[98190], 98189)
        expect_eq(found[98191], 98190)
        expect_eq(#game.errors, 0)
    end)
end)

describe("Guides sur mesure (Data/Custom.lua)", function()
    local ILHRON = "custom/alliance/ilhron-56-60"

    local function questsOf(guide)
        local found = {}
        for _, step in ipairs(guide.steps) do
            for _, goal in ipairs(step.goals) do
                if goal.quest and (goal.t == "accept" or goal.t == "turnin") then
                    found[goal.quest] = true
                end
            end
        end
        return found
    end

    it("charge le guide d'Ilhron pour un chasseur de l'Alliance seulement", function()
        local guide = wow.boot({ faction = "Alliance" }).ns.DB:GetGuide(ILHRON)
        expect(guide, "guide chargé")
        expect_eq(guide.category, "Leveling")
        expect_eq(guide.faction, "Alliance")
        expect_eq(#guide.classes, 1)
        expect_eq(guide.classes[1], "HUNTER")
        expect(#guide.steps > 100, #guide.steps .. " étapes")
        expect_eq(wow.boot({ faction = "Horde" }).ns.DB:GetGuide(ILHRON), nil)
    end)

    it("ne garde aucune quête dont un objectif dépend d'un butin incertain", function()
        local found = questsOf(wow.boot({ faction = "Alliance" }).ns.DB:GetGuide(ILHRON))
        -- Fourrure épaisse de yéti (3783, 977), textes cryptés (8318, 8323), étoffe runique
        -- (6031), bajoues et poumons des Terres foudroyées (2581, 2583), gouttelettes (5086).
        for _, quest in ipairs({ 3783, 977, 8318, 8323, 6031, 2581, 2583, 5086 }) do
            expect(not found[quest], "quête " .. quest .. " retirée")
        end
        -- Quêtes sûres gardées : objets ramassés dans le monde, monstres à tuer.
        for _, quest in ipairs({ 5097, 4972, 8284, 2681, 8464 }) do
            expect(found[quest], "quête " .. quest .. " gardée")
        end
    end)

    it("n'emporte que les fiches de maîtres d'un chasseur de l'Alliance", function()
        local guide = wow.boot({ faction = "Alliance" }).ns.DB:GetGuide(ILHRON)
        for _, entry in ipairs(guide.pool) do
            expect(entry.faction ~= "H", "pas de maître de la Horde")
            local hunter = not entry.classes
            for _, class in ipairs(entry.classes or {}) do
                hunter = hunter or class == "HUNTER"
            end
            expect(hunter, "maître du chasseur : " .. tostring(entry.npc))
        end
        for _, step in ipairs(guide.steps) do
            for _, goal in ipairs(step.goals) do
                for _, index in ipairs(goal.candidates or {}) do
                    expect(guide.pool[index], "fiche " .. index .. " présente")
                end
            end
        end
    end)

    it("reprend les traductions des guides dont il est composé", function()
        local DB = wow.boot({ locale = "frFR", faction = "Alliance" }).ns.DB
        local guide = DB:GetGuide(ILHRON)
        -- Les traductions propres aux guides d'origine (« Fly to … » de Polestar) ne sont
        -- rangées que sous leur identifiant : le guide composé doit les retrouver.
        local checked = 0
        for _, step in ipairs(guide.steps) do
            for _, text in ipairs({ step.title or false, step.note or false }) do
                for _, source in ipairs(text and guide.textsFrom or {}) do
                    local theirs = DB.texts.frFR.guides[source]
                    if theirs and theirs[text] then
                        expect_eq(DB:Translate(text, guide), theirs[text])
                        checked = checked + 1
                        break
                    end
                end
            end
        end
        expect(checked > 0, "aucun texte propre aux guides d'origine")
        expect_eq(DB:Translate("Fly to {area:1537}", guide), "Prendre un vol pour {area:1537}")
        expect_eq(DB:Translate(guide.title, guide), "Ilhron : du 56 au 60, sans butin incertain")
        expect_eq(DB:Translate(guide.folder), "Sur mesure")
    end)

    it("garde le guide solo d'Ilhron sans quête de groupe ni élite à tuer", function()
        local DB = wow.boot({ locale = "frFR", faction = "Alliance" }).ns.DB
        local guide = DB:GetGuide("custom/alliance/ilhron-57-60")
        expect(guide, "guide solo chargé")
        expect_eq(guide.minLevel, 57)
        expect_eq(DB:Translate(guide.title, guide), "Ilhron : du 57 au 60, en solo")
        local found = questsOf(guide)
        -- Héros déchu, A Final Blow, Cult Closure (Polestar : quêtes de groupe), Drawing
        -- Down the Malevolent (élite à tuer), Heroes of Darrowshire.
        for _, quest in ipairs({ 2681, 2702, 2701, 5242, 93584, 96003, 5168 }) do
            expect(not found[quest], "quête " .. quest .. " retirée")
        end
        for _, quest in ipairs({ 5097, 4972, 8284, 8464 }) do
            expect(found[quest], "quête " .. quest .. " gardée")
        end
        for _, step in ipairs(guide.steps) do
            for _, goal in ipairs(step.goals) do
                local group = goal.group
                expect(not group or (group.kind == "elite" and group.near),
                    "pas d'élite à tuer : " .. tostring(goal.npc or goal.quest))
            end
        end
    end)

    it("garde dans le guide d'or d'Ilhron des quêtes faciles qui rapportent", function()
        local DB = wow.boot({ locale = "frFR", faction = "Alliance" }).ns.DB
        local guide = DB:GetGuide("custom/alliance/ilhron-60-or")
        expect(guide, "guide d'or chargé")
        expect_eq(guide.minLevel, 60)
        expect_eq(DB:Translate(guide.title, guide), "Ilhron : de l'or au niveau 60, en solo")
        local found = questsOf(guide)
        -- Butin incertain (venins et glandes de Silithus, fourrure de yéti, étoffe runique),
        -- quête de groupe (Héros déchu), rapporte peu (To Winterspring!, The Stone Circle).
        for _, quest in ipairs({ 8277, 8278, 3783, 977, 6031, 2681, 5249, 3444 }) do
            expect(not found[quest], "quête " .. quest .. " retirée")
        end
        -- Silithus, Un'Goro, Berceau-de-l'Hiver, Maleterres.
        for _, quest in ipairs({ 8287, 4501, 5082, 6004 }) do
            expect(found[quest], "quête " .. quest .. " gardée")
        end
        for _, step in ipairs(guide.steps) do
            for _, goal in ipairs(step.goals) do
                -- Ni palier de niveau, ni pierre de foyer liée en chemin.
                expect(goal.t ~= "level" and goal.t ~= "sethome", "objectif " .. goal.t)
                local group = goal.group
                expect(not group or (group.kind == "elite" and group.near),
                    "pas d'élite à tuer : " .. tostring(goal.npc or goal.quest))
            end
        end
    end)

    it("préfère la traduction propre au guide à celle des guides d'origine", function()
        local DB = wow.boot({ locale = "frFR" }).ns.DB
        DB:AddTexts("frFR", "source", function() return { Hello = "Bonjour", Bye = "Au revoir" } end)
        DB:AddTexts("frFR", "mine", function() return { Hello = "Salut" } end)
        local guide = { id = "mine", textsFrom = { "source" } }
        expect_eq(DB:Translate("Hello", guide), "Salut")
        expect_eq(DB:Translate("Bye", guide), "Au revoir")
        expect_eq(DB:Translate("Bye", { id = "other" }), "Bye")
    end)
end)

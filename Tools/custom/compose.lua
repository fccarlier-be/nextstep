-- Compose un guide sur mesure à partir des guides importés de Polestar : des tranches
-- de guides, dans un ordre choisi, sans les quêtes dont un objectif dépend d'un butin
-- incertain (taux inférieur à 100 %, ou inconnu), ni celles qui en dépendent.
--
--   luajit Tools/custom/compose.lua <recette> [dossier forever-db] [SavedVariables du personnage]
--
-- À lancer depuis la racine du dépôt. La recette (Tools/custom/recipes/*.lua) donne l'identifiant,
-- le titre, les tranches et les exclusions manuelles. forever-db : par défaut
-- Tools/import/cache/polestar/forever-db/data (Tools\import\fetch.ps1 le télécharge).
-- Les SavedVariables du personnage (NextStep.lua du dossier WTF), facultatives, ne
-- servent qu'au rapport : quêtes déjà rendues d'après les guides suivis, et bilan
-- d'expérience. Le guide lui-même s'adapte en jeu (quêtes rendues, prérequis).
--
-- Écrit le guide (recipe.output) et un rapport en Markdown (recipe.report).
-- Format des guides : docs/DATA_FORMAT.md. Mode d'emploi : docs/DATA_FORMAT.md,
-- « Guides sur mesure ».

local RECIPE = assert(arg[1], "usage : luajit Tools/custom/compose.lua <recette> [forever-db] [SavedVariables]")
local DB_DIR = arg[2] or "Tools/import/cache/polestar/forever-db/data"
local SAVED = arg[3]

---------------------------------------------------------------------------
-- Lecture de JSON (une valeur par ligne, forever-db)
---------------------------------------------------------------------------

local decode
do
    local s, i

    local function skip()
        i = s:find("[^ \t\r\n]", i) or #s + 1
    end

    local value

    local ESCAPES = { ['"'] = '"', ["\\"] = "\\", ["/"] = "/", b = "\b", f = "\f", n = "\n", r = "\r", t = "\t" }

    local function utf8(code)
        if code < 0x80 then
            return string.char(code)
        elseif code < 0x800 then
            return string.char(0xC0 + math.floor(code / 64), 0x80 + code % 64)
        end
        return string.char(0xE0 + math.floor(code / 4096), 0x80 + math.floor(code / 64) % 64, 0x80 + code % 64)
    end

    local function str()
        local out = {}
        i = i + 1
        while true do
            local c = s:sub(i, i)
            if c == '"' then
                i = i + 1
                return table.concat(out)
            elseif c == "\\" then
                local e = s:sub(i + 1, i + 1)
                if e == "u" then
                    out[#out + 1] = utf8(tonumber(s:sub(i + 2, i + 5), 16))
                    i = i + 6
                else
                    out[#out + 1] = assert(ESCAPES[e], "échappement JSON inconnu")
                    i = i + 2
                end
            elseif c == "" then
                error("chaîne JSON non terminée")
            else
                local j = s:find('["\\]', i) or #s + 1
                out[#out + 1] = s:sub(i, j - 1)
                i = j
            end
        end
    end

    function value()
        skip()
        local c = s:sub(i, i)
        if c == "{" then
            local t = {}
            i = i + 1
            skip()
            if s:sub(i, i) == "}" then
                i = i + 1
                return t
            end
            while true do
                skip()
                local key = str()
                skip()
                assert(s:sub(i, i) == ":", "':' attendu")
                i = i + 1
                t[key] = value()
                skip()
                local d = s:sub(i, i)
                i = i + 1
                if d == "}" then
                    return t
                end
                assert(d == ",", "',' attendu")
            end
        elseif c == "[" then
            local t = {}
            i = i + 1
            skip()
            if s:sub(i, i) == "]" then
                i = i + 1
                return t
            end
            while true do
                t[#t + 1] = value()
                skip()
                local d = s:sub(i, i)
                i = i + 1
                if d == "]" then
                    return t
                end
                assert(d == ",", "',' attendu")
            end
        elseif c == '"' then
            return str()
        elseif s:sub(i, i + 3) == "true" then
            i = i + 4
            return true
        elseif s:sub(i, i + 4) == "false" then
            i = i + 5
            return false
        elseif s:sub(i, i + 3) == "null" then
            i = i + 4
            return nil
        end
        local num = s:match("^-?%d+%.?%d*[eE]?[-+]?%d*", i)
        assert(num and #num > 0, "valeur JSON inattendue")
        i = i + #num
        return tonumber(num)
    end

    function decode(text)
        s, i = text, 1
        return value()
    end
end

local function rows(name)
    local path = DB_DIR .. "/" .. name .. ".jsonl"
    local f = assert(io.open(path, "rb"), path .. " introuvable : lancer Tools\\import\\fetch.ps1")
    local list = {}
    for line in f:lines() do
        if line:find("%S") then
            list[#list + 1] = decode(line)
        end
    end
    f:close()
    return list
end

---------------------------------------------------------------------------
-- Données
---------------------------------------------------------------------------

local recipe = dofile(RECIPE)

-- Guides importés : chargés comme dans le jeu, avec un DB minimal.
local guides = {}
-- Les fichiers de données écrivent dans la globale NextStep, comme dans le jeu.
NextStep = {
    Factions = { Wants = function() return true end },
    DB = {
        AddGuide = function(build)
            local guide = build()
            guides[guide.id] = guide
        end,
    },
}
dofile("addon/NextStep/Data/Imported/Polestar/Guides.lua")
dofile("addon/NextStep_Alliance/Data/Guides.lua")
dofile("addon/NextStep_Horde/Data/Guides.lua")
dofile("addon/NextStep/Data/Imported/Polestar/QuestGroups.lua")
local questGroups = NextStep.DB.questGroups

local quests, objectives, starts, prereqs, sources, npcRank, rewarded = {}, {}, {}, {}, {}, {}, {}
for _, r in ipairs(rows("quest")) do
    quests[r.id] = r
end
for _, r in ipairs(rows("quest_objective")) do
    objectives[r.quest] = objectives[r.quest] or {}
    table.insert(objectives[r.quest], r)
end
for _, r in ipairs(rows("quest_start")) do
    starts[r.quest] = starts[r.quest] or {}
    table.insert(starts[r.quest], r)
end
for _, r in ipairs(rows("quest_prereq")) do
    prereqs[r.quest] = prereqs[r.quest] or {}
    table.insert(prereqs[r.quest], r)
end
for _, r in ipairs(rows("item_source")) do
    sources[r.item] = sources[r.item] or {}
    table.insert(sources[r.item], r)
end
for _, r in ipairs(rows("npc")) do
    npcRank[r.id] = r.rank or 0
end
for _, r in ipairs(rows("quest_reward")) do
    if r.kind == "item" then
        rewarded[r.id] = true
    end
end

-- Provenance des objets d'après les guides : objets ramassés dans le monde (fromKind
-- "object") ou sur des monstres (fromNpcs). Sert quand forever-db ne connaît pas l'objet.
local guideSources = {}
for _, guide in pairs(guides) do
    for _, step in ipairs(guide.steps) do
        for _, goal in ipairs(step.goals or {}) do
            if goal.t == "collect" and goal.item then
                local entry = guideSources[goal.item] or {}
                guideSources[goal.item] = entry
                if goal.fromNpcs or goal.fromKind == "npc" then
                    entry.npc = true
                elseif goal.fromKind == "object" then
                    entry.object = true
                end
            end
        end
    end
end

-- Choix du joueur, lus dans les SavedVariables quand la recette le demande
-- (recipe.honorIgnored) : quêtes ignorées (clic droit dans le guide), et réponses aux
-- quêtes de groupe (« la faire » : gardée même en solo, souvent déjà commencée).
local ignoredQuests, answers = {}, {}
if recipe.honorIgnored and SAVED then
    local f = assert(io.open(SAVED, "rb"))
    local text = f:read("*a")
    f:close()
    for q in (text:match('%["ignoredQuests"%] = (%b{})') or ""):gmatch("%[(%d+)%] = true") do
        ignoredQuests[tonumber(q)] = true
    end
    for q, answer in (text:match('%["answers"%] = (%b{})') or ""):gmatch("%[(%d+)%] = (%a+)") do
        answers[tonumber(q)] = answer == "true"
    end
end

-- Quêtes impossibles en solo (recipe.solo), d'après les guides : un objectif qui fait
-- tuer un élite (group.kind "elite" sans near : près des élites, sans devoir les tuer, la
-- quête reste faisable), un contenu de groupe, de donjon ou de raid, ou une étape que
-- Polestar réserve aux groupes (condition when k = "group").
local function soloProblem(goal)
    local group = goal.group
    if type(group) ~= "table" then
        return nil
    end
    if group.kind ~= "elite" then
        return "contenu " .. tostring(group.kind)
    end
    if not group.near then
        return ("élite à tuer (niveau %s)"):format(group.lvl or "?")
    end
end

local groupQuests = {}
if recipe.solo then
    for _, guide in pairs(guides) do
        for _, step in ipairs(guide.steps) do
            for _, cond in ipairs(step.when or {}) do
                if cond.k == "group" and not cond.neg and type(cond.q) == "number" and not answers[cond.q] then
                    groupQuests[cond.q] = groupQuests[cond.q] or "quête de groupe (Polestar)"
                end
            end
            for _, goal in ipairs(step.goals or {}) do
                local problem = goal.quest and soloProblem(goal)
                if problem then
                    groupQuests[goal.quest] = groupQuests[goal.quest] or problem
                end
            end
        end
    end
end

-- Quêtes déjà rendues d'après les étapes faites des guides suivis (outcomes "done" des
-- SavedVariables), retirées quand la recette le demande (recipe.skipDone). Un guide
-- terminé ne compte pas ici : ses quêtes sautées passeraient pour rendues. En jeu, le
-- guide passe de lui-même les quêtes rendues que ces données ignorent.
local doneQuests = {}
if recipe.skipDone and SAVED then
    local f = assert(io.open(SAVED, "rb"))
    local text = f:read("*a")
    f:close()
    for key, status in text:gmatch('%["([^"]*turnin[^"]*)"%] = "(%a+)"') do
        if status == "done" then
            for q in key:gmatch("turnin:(%d+):") do
                doneQuests[tonumber(q)] = true
            end
        end
    end
end

-- Expérience d'une quête pour un personnage de ce niveau : réduite quand la quête est
-- plus de 5 niveaux en dessous (comme en jeu).
local REDUCED = { [6] = 0.8, [7] = 0.6, [8] = 0.4, [9] = 0.2 }

local function questXP(q, level)
    local info = quests[q]
    local xp = info and info.xp or 0
    local diff = level - (info and info.level or level)
    if diff <= 5 then
        return xp
    end
    return math.floor(xp * (REDUCED[diff] or 0.1) / 5 + 0.5) * 5
end

-- Or d'une quête au niveau maximum (recipe.gold) : l'argent de la récompense quand
-- forever-db le donne (money_copper, connu pour une partie des quêtes seulement), plus
-- l'expérience convertie en argent au taux de la recette (copperPerXP, estimé).
-- Renvoie l'argent connu et l'estimation tirée de l'expérience, en pièces de cuivre.
local GOLD = recipe.gold
local function questGold(q)
    local info = quests[q] or {}
    return info.money_copper or 0, math.floor(questXP(q, GOLD.level or 60) * GOLD.copperPerXP)
end

-- Quêtes qui suivent une quête (prérequis non facultatif), pour garder une quête qui
-- rapporte peu quand elle ouvre une suite qui rapporte bien.
local followers = {}
for q, list in pairs(prereqs) do
    for _, pre in ipairs(list) do
        if not pre.breadcrumb then
            followers[pre.pre] = followers[pre.pre] or {}
            table.insert(followers[pre.pre], q)
        end
    end
end
-- Quêtes présentes dans les tranches de la recette (remplie à la lecture des tranches).
local routeQuests = {}

---------------------------------------------------------------------------
-- Quêtes à butin incertain
---------------------------------------------------------------------------

-- Un objet est sûr s'il vient d'un objet du monde, ou à 100 % d'un monstre ordinaire (un
-- élite ou un boss seulement pour un objet unique), et que les monstres qui le laissent
-- tomber avec un taux plus faible ne sont pas la règle (tissus, sphères...).
-- Renvoie true, ou false et la raison.
local function itemCertain(item, count)
    local list = sources[item]
    if not list then
        if rewarded[item] then
            return true
        end
        local known = guideSources[item]
        if known and known.object and not known.npc then
            return true
        end
        if known and known.npc then
            return false, "butin de monstre, taux inconnu"
        end
        return false, "provenance inconnue"
    end
    local full, partial, object = 0, 0, false
    for _, source in ipairs(list) do
        local chance = source.chance
        if source.kind == "object" and (not chance or chance >= 100) then
            object = true
        elseif chance and chance >= 100 then
            local rank = npcRank[source.id] or 0
            if rank == 0 or ((rank == 1 or rank == 3) and (count or 1) == 1) then
                full = full + 1
            else
                partial = partial + 1
            end
        else
            partial = partial + 1
        end
    end
    if object then
        return true
    end
    if full > 0 and partial <= math.max(2, full) then
        return true
    end
    local best = 0
    for _, source in ipairs(list) do
        if (source.chance or 0) > best and (source.chance or 0) < 100 then
            best = source.chance
        end
    end
    if full == 0 and best == 0 then
        return false, "butin de monstre, taux inconnu"
    end
    return false, ("butin à %s %% au mieux"):format(best > 0 and best or "?")
end

local GROUP_KINDS = { e = "élite", g = "de groupe", d = "de donjon", r = "de raid" }

local function money(copper)
    local g, s, c = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
    if g > 0 then
        return ("%d po %02d pa"):format(g, s)
    elseif s > 0 then
        return ("%d pa %02d pc"):format(s, c)
    end
    return ("%d pc"):format(c)
end

local baseReasons

-- Une quête vaut le trajet si elle rapporte au moins recipe.gold.minPerQuest, ou si une
-- quête qui la suit sur ce trajet, gardée par ailleurs, le vaut.
local function worth(q, seen)
    local known, fromXP = questGold(q)
    if known + fromXP >= GOLD.minPerQuest then
        return true
    end
    seen = seen or {}
    if seen[q] then
        return false
    end
    seen[q] = true
    for _, d in ipairs(followers[q] or {}) do
        if routeQuests[d] and not doneQuests[d] and not baseReasons(d) and worth(d, seen) then
            return true
        end
    end
    return false
end

-- Raisons propres à la quête (sans ses prérequis), ou nil.
local function ownReasons(q)
    local reasons = baseReasons(q)
    if reasons or (recipe.allow and recipe.allow[q]) then
        return reasons
    end
    if doneQuests[q] then
        return { "déjà rendue (étape faite dans un guide)" }
    end
    if GOLD and not worth(q) then
        local known, fromXP = questGold(q)
        return { ("rapporte peu : environ %s, sans suite qui rapporte plus"):format(money(known + fromXP)) }
    end
end

function baseReasons(q)
    if recipe.allow and recipe.allow[q] then
        return nil
    end
    local reasons = {}
    local manual = recipe.exclude and recipe.exclude[q]
    if manual then
        reasons[#reasons + 1] = manual
    end
    if ignoredQuests[q] then
        reasons[#reasons + 1] = "ignorée en jeu"
    end
    if groupQuests[q] then
        reasons[#reasons + 1] = groupQuests[q]
    end
    local info = quests[q]
    if info and info.repeatable then
        reasons[#reasons + 1] = "répétable"
    end
    local group = questGroups[q]
    if group and GROUP_KINDS[group] and not (recipe.allowGroup and recipe.allowGroup[q]) then
        reasons[#reasons + 1] = "quête " .. GROUP_KINDS[group]
    end
    for _, objective in ipairs(objectives[q] or {}) do
        if objective.kind == "item" then
            local ok, why = itemCertain(objective.target, objective.count)
            if not ok then
                reasons[#reasons + 1] = ("objet %d : %s"):format(objective.target, why)
            end
        end
    end
    for _, start in ipairs(starts[q] or {}) do
        if start.kind == "item" then
            local ok, why = itemCertain(start.id, 1)
            if not ok then
                reasons[#reasons + 1] = ("commence par l'objet %d : %s"):format(start.id, why)
            end
        end
    end
    return #reasons > 0 and reasons or nil
end

local reasonCache = {}
local function excludedReasons(q, seen)
    if reasonCache[q] ~= nil then
        return reasonCache[q] or nil
    end
    seen = seen or {}
    if seen[q] then
        return nil
    end
    seen[q] = true
    local reasons = ownReasons(q)
    if not reasons then
        local any, anyOk = {}, false
        for _, pre in ipairs(prereqs[q] or {}) do
            -- Un prérequis déjà rendu est acquis, même retiré du guide.
            if doneQuests[pre.pre] and pre.mode == "any" then
                anyOk = true
            elseif not pre.breadcrumb and not doneQuests[pre.pre] then
                local bad = excludedReasons(pre.pre, seen)
                if pre.mode == "all" and bad then
                    reasons = { ("suite de %d, exclue"):format(pre.pre) }
                    break
                elseif pre.mode == "any" then
                    any[#any + 1] = pre.pre
                    anyOk = anyOk or not bad
                end
            end
        end
        if not reasons and #any > 0 and not anyOk then
            reasons = { ("suite de %s, exclue"):format(table.concat(any, " ou ")) }
        end
    end
    reasonCache[q] = reasons or false
    return reasons
end

---------------------------------------------------------------------------
-- Composition
---------------------------------------------------------------------------

-- Ce qui concerne le personnage visé : classes (only.classes, fiches de maîtres) et
-- faction (only.factions ; fiches : "A", "H", "AH").
local function forUs(classes, wanted)
    if not classes or not wanted then
        return true
    end
    for _, a in ipairs(classes) do
        for _, b in ipairs(wanted) do
            if a == b then
                return true
            end
        end
    end
    return false
end

local FACTION_LETTER = { Alliance = "A", Horde = "H" }

local function forFaction(letters)
    local wanted = FACTION_LETTER[recipe.faction or ""]
    return not letters or not wanted or letters:find(wanted, 1, true) ~= nil
end

local function onlyForUs(only)
    if not only then
        return true
    end
    return forUs(only.classes, recipe.classes) and forUs(only.factions, recipe.faction and { recipe.faction })
end

local TRAVEL = { ["goto"] = true, fly = true, hearth = true, enter = true, explore = true, note = true }

local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for k, v in pairs(value) do
        out[k] = copy(v)
    end
    return out
end

-- Objet demandé par une quête exclue (pour retirer les ramassages qui ne servent qu'à elle).
local excludedItems = {}

local composed = {
    id = recipe.id,
    title = recipe.title,
    category = "Leveling",
    folder = recipe.folder,
    faction = recipe.faction,
    classes = recipe.classes,
    minLevel = recipe.minLevel,
    maxLevel = recipe.maxLevel,
    zone = recipe.zone,
    names = {},
    pool = {},
    steps = {},
    textsFrom = {},
}

for key, name in pairs(recipe.names or {}) do
    composed.names[key] = name
end

local report = { sections = {}, dropped = {}, kept = {} }
local accepted, turnedIn = {}, {}

local function questOf(goal)
    return goal.quest
end

for index, section in ipairs(recipe.sections) do
    local steps
    local sectionInfo = { index = index }
    if section.steps then
        steps = section.steps
        sectionInfo.title = section.title or "étapes propres"
    else
        local guide = assert(guides[section.guide], "guide inconnu : " .. tostring(section.guide))
        sectionInfo.title = section.guide
        local first, last = section.from or 1, section.to or #guide.steps
        sectionInfo.from, sectionInfo.to = first, last
        steps = {}
        for s = first, last do
            steps[#steps + 1] = guide.steps[s]
        end
        -- Fiches de maîtres : seules celles du personnage visé, renumérotées.
        local remap = {}
        for i, entry in ipairs(guide.pool or {}) do
            if forUs(entry.classes, recipe.classes) and forFaction(entry.faction) then
                composed.pool[#composed.pool + 1] = copy(entry)
                remap[i] = #composed.pool
            end
        end
        sectionInfo.remap = remap
        for key, name in pairs(guide.names or {}) do
            if composed.names[key] == nil then
                composed.names[key] = name
            end
        end
        local known = false
        for _, id in ipairs(composed.textsFrom) do
            known = known or id == guide.id
        end
        if not known then
            composed.textsFrom[#composed.textsFrom + 1] = guide.id
        end
    end
    sectionInfo.steps = steps
    report.sections[index] = sectionInfo
    for _, step in ipairs(steps) do
        for _, goal in ipairs(step.goals or {}) do
            if goal.quest then
                routeQuests[goal.quest] = true
            end
        end
    end
end

-- Première passe : quêtes exclues, objets à retirer.
for _, section in ipairs(report.sections) do
    for _, step in ipairs(section.steps) do
        for _, goal in ipairs(step.goals or {}) do
            local q = questOf(goal)
            if q and excludedReasons(q) then
                for _, objective in ipairs(objectives[q] or {}) do
                    if objective.kind == "item" then
                        excludedItems[objective.target] = true
                    end
                end
            end
        end
    end
end

local function keepGoal(goal)
    -- Paliers de niveau des guides d'origine : avec moins de quêtes, ils bloqueraient.
    if goal.t == "level" or not onlyForUs(goal.only) then
        return false
    end
    -- En solo, pas d'élite à tuer, même facultatif.
    if recipe.solo and soloProblem(goal) then
        return false
    end
    local q = questOf(goal)
    if q then
        if goal.t == "abandon" then
            return not excludedReasons(q)
        end
        return not excludedReasons(q)
    end
    if goal.t == "collect" and goal.item and excludedItems[goal.item] then
        return false
    end
    return true
end

-- Deuxième passe : filtrage des objectifs et des étapes.
local labelsBySection = {}
for _, section in ipairs(report.sections) do
    local out = {}
    for s, step in ipairs(section.steps) do
        local goals, questGoals, keptQuests = {}, 0, 0
        for _, goal in ipairs(step.goals or {}) do
            local q = questOf(goal)
            if q then
                questGoals = questGoals + 1
            end
            if keepGoal(goal) then
                local g = copy(goal)
                if g.candidates and section.remap then
                    local list = {}
                    for _, c in ipairs(g.candidates) do
                        list[#list + 1] = section.remap[c]
                    end
                    g.candidates = list
                end
                goals[#goals + 1] = g
                if q then
                    keptQuests = keptQuests + 1
                end
            elseif q then
                report.dropped[q] = report.dropped[q] or excludedReasons(q)
            end
        end
        local travelOnly = true
        for _, goal in ipairs(goals) do
            if not TRAVEL[goal.t] then
                travelOnly = false
            end
        end
        local copyStep = {}
        for k, v in pairs(step) do
            if k ~= "goals" then
                copyStep[k] = copy(v)
            end
        end
        copyStep.goals = goals
        out[#out + 1] = {
            step = copyStep,
            source = (section.from or 1) + s - 1,
            removed = not onlyForUs(step.only) or (questGoals > 0 and keptQuests == 0)
                or (#goals == 0 and #(step.goals or {}) > 0),
            travelOnly = travelOnly and #goals > 0,
            hadGoals = #(step.goals or {}) > 0,
        }
    end
    -- Déplacements qui ne mènent plus à rien : un déplacement reste s'il précède, avant
    -- le prochain déplacement, au moins une étape gardée.
    for i, entry in ipairs(out) do
        if entry.travelOnly and not entry.removed then
            -- En fin de tranche, le déplacement mène à la tranche suivante : gardé.
            local useful = true
            for j = i + 1, #out do
                useful = false
                local next = out[j]
                if next.travelOnly and not next.removed then
                    break
                end
                if not next.removed and not next.travelOnly and next.hadGoals then
                    useful = true
                    break
                end
                if not next.hadGoals and not next.removed then
                    useful = true
                    break
                end
            end
            entry.removed = not useful
        end
    end
    -- Étapes sans objectif (simple conseil) : retirées si l'étape suivante l'est.
    for i = #out, 1, -1 do
        local entry = out[i]
        if not entry.hadGoals and not entry.removed then
            local next = out[i + 1]
            if not next or next.removed then
                entry.removed = true
            end
        end
    end
    section.entries = out
    labelsBySection[section.index] = {}
    for _, entry in ipairs(out) do
        if entry.step.label then
            labelsBySection[section.index][entry.step.label] = true
        end
    end
end

-- Étiquettes : préfixées par la tranche ; celle d'une étape retirée passe à l'étape gardée
-- suivante de la même tranche ; un saut vers une étiquette hors de la tranche est retiré.
for _, section in ipairs(report.sections) do
    local prefix = "s" .. section.index .. ":"
    local pending
    for _, entry in ipairs(section.entries) do
        local label = entry.step.label
        if entry.removed then
            pending = pending or label
        else
            if label then
                entry.step.label = prefix .. label
                if pending then
                    -- Deux étiquettes sur la même étape : la seconde l'emporte, la première
                    -- pointe dessus par l'alias.
                    section.alias = section.alias or {}
                    section.alias[pending] = label
                    pending = nil
                end
            elseif pending then
                entry.step.label = prefix .. pending
                pending = nil
            end
        end
    end
    local function rename(label)
        if section.alias and section.alias[label] then
            label = section.alias[label]
        end
        if labelsBySection[section.index][label] then
            return prefix .. label
        end
    end
    for _, entry in ipairs(section.entries) do
        local step = entry.step
        if step.skipto then
            local kept = {}
            for _, jump in ipairs(step.skipto) do
                local to = rename(jump.to)
                if to then
                    jump.to = to
                    kept[#kept + 1] = jump
                end
            end
            step.skipto = #kept > 0 and kept or nil
        end
        if step.along then
            step.along = rename(step.along)
        end
        for _, cond in ipairs(step.when or {}) do
            if cond.k == "done" and cond.label then
                cond.label = rename(cond.label) or cond.label
            end
        end
    end
end

-- Ordre des prises et des rendus dans le guide composé. Une quête est « suivie » si elle
-- est prise puis rendue plus loin dans ce guide. Ses objectifs placés avant sa prise, et
-- tous ceux d'une quête rendue ici sans y être prise (prise ailleurs, avant ce guide), vont
-- dans une étape à part, affichée seulement si la quête est dans le journal. Une quête prise
-- sans rendu plus loin perd sa prise et ce qui suit, sauf si la recette la garde (keepCarried).
local position, firstAccept, lastTurnin = 0, {}, {}
for _, section in ipairs(report.sections) do
    for _, entry in ipairs(section.entries) do
        if not entry.removed then
            position = position + 1
            entry.position = position
            for _, goal in ipairs(entry.step.goals) do
                local q = goal.quest
                if goal.t == "accept" and not firstAccept[q] then
                    firstAccept[q] = position
                elseif goal.t == "turnin" then
                    lastTurnin[q] = position
                end
            end
        end
    end
end
local followed, inLogOnly = {}, {}
for q, at in pairs(firstAccept) do
    if (lastTurnin[q] and lastTurnin[q] >= at) or (recipe.keepCarried and recipe.keepCarried[q]) then
        followed[q] = true
        accepted[q] = true
        turnedIn[q] = lastTurnin[q] ~= nil
    end
end
for q in pairs(lastTurnin) do
    if not followed[q] and not firstAccept[q] then
        inLogOnly[q] = true
        turnedIn[q] = true
    end
end
for _, section in ipairs(report.sections) do
    for _, entry in ipairs(section.entries) do
        if not entry.removed then
            local goals, extra = {}, {}
            for _, goal in ipairs(entry.step.goals) do
                local q = goal.quest
                if not q then
                    goals[#goals + 1] = goal
                elseif followed[q] and entry.position >= firstAccept[q] then
                    goals[#goals + 1] = goal
                elseif (followed[q] and entry.position < firstAccept[q]) or inLogOnly[q] then
                    extra[q] = extra[q] or {}
                    table.insert(extra[q], goal)
                    if goal.t == "turnin" then
                        inLogOnly[q] = true
                    end
                else
                    report.dropped[q] = report.dropped[q] or { "pas rendue plus loin sur ce trajet" }
                end
            end
            entry.step.goals = goals
            entry.extra = extra
            if #goals == 0 and entry.hadGoals and not next(extra) then
                entry.removed = true
            end
        end
    end
end

-- Assemblage.
local extraSteps = {}
for _, section in ipairs(report.sections) do
    section.kept = 0
    for _, entry in ipairs(section.entries) do
        if not entry.removed then
            local extraList = {}
            for q in pairs(entry.extra or {}) do
                extraList[#extraList + 1] = q
            end
            table.sort(extraList)
            for _, q in ipairs(extraList) do
                extraSteps[#composed.steps + 1] = true
                composed.steps[#composed.steps + 1] = {
                    title = entry.step.title,
                    note = entry.step.note,
                    when = { { k = "onquest", q = { q } } },
                    goals = entry.extra[q],
                }
                section.kept = section.kept + 1
            end
            if #entry.step.goals > 0 or not entry.hadGoals then
                composed.steps[#composed.steps + 1] = entry.step
                section.kept = section.kept + 1
            end
        end
    end
end

-- Étiquettes : chaque étiquette visée existe et est unique.
do
    local labels = {}
    for _, step in ipairs(composed.steps) do
        if step.label then
            assert(not labels[step.label], "étiquette en double : " .. step.label)
            labels[step.label] = true
        end
    end
    for _, step in ipairs(composed.steps) do
        for _, jump in ipairs(step.skipto or {}) do
            assert(labels[jump.to], "saut vers une étiquette absente : " .. jump.to)
        end
        if step.along then
            assert(labels[step.along], "« along » vers une étiquette absente : " .. step.along)
        end
    end
end

---------------------------------------------------------------------------
-- Écriture du guide
---------------------------------------------------------------------------

local function serialize(value, indent)
    local t = type(value)
    if t == "string" then
        return string.format("%q", value):gsub("\\\n", "\\n")
    elseif t == "number" then
        if value % 1 == 0 then
            return string.format("%d", value)
        end
        return string.format("%.14g", value)
    elseif t == "boolean" then
        return tostring(value)
    elseif t ~= "table" then
        error("valeur non sérialisable : " .. t)
    end
    local n = #value
    local parts = {}
    for i = 1, n do
        parts[#parts + 1] = serialize(value[i], indent)
    end
    local keys = {}
    for k in pairs(value) do
        if not (type(k) == "number" and k >= 1 and k <= n and k % 1 == 0) then
            keys[#keys + 1] = k
        end
    end
    table.sort(keys, function(a, b)
        return tostring(a) < tostring(b)
    end)
    for _, k in ipairs(keys) do
        local key = type(k) == "string" and k:match("^[%a_][%w_]*$") and k or ("[" .. serialize(k) .. "]")
        parts[#parts + 1] = key .. " = " .. serialize(value[k], indent)
    end
    if #parts == 0 then
        return "{}"
    end
    return "{ " .. table.concat(parts, ", ") .. " }"
end

local out = {}
local function w(line)
    out[#out + 1] = line
end
w("-- Généré par Tools/custom/compose.lua depuis la recette " .. RECIPE:gsub("\\", "/") .. ". Ne pas modifier :")
w("-- relancer l'outil. Guide composé de tranches des guides de Polestar (" .. #composed.textsFrom .. " guides).")
w("-- Copyright (c) 2026 The Polestar authors. Données sous licence GPL-3.0-only ; sources tierces :")
w("-- LICENSE-DATA.txt dans ce dossier, et CREDITS.md. Format : docs/DATA_FORMAT.md.")
w("")
if recipe.faction then
    w(('if not NextStep.Factions:Wants("%s") then return end'):format(recipe.faction))
    w("")
end
w("local DB = NextStep.DB")
w("")
w("DB.AddGuide(function() return {")
local order = { "id", "title", "category", "folder", "faction", "classes", "minLevel", "maxLevel", "zone",
    "pitch", "why", "textsFrom", "names", "pool" }
composed.pitch = recipe.pitch
composed.why = recipe.why
for _, key in ipairs(order) do
    if composed[key] ~= nil and not (type(composed[key]) == "table" and next(composed[key]) == nil) then
        if key == "pool" then
            w("\tpool = {")
            for _, entry in ipairs(composed.pool) do
                w("\t\t" .. serialize(entry) .. ",")
            end
            w("\t},")
        else
            w("\t" .. key .. " = " .. serialize(composed[key]) .. ",")
        end
    end
end
w("\tsteps = {")
for _, step in ipairs(composed.steps) do
    local goals = step.goals
    step.goals = nil
    local head = serialize(step)
    w("\t\t{")
    w("\t\t\t" .. head:sub(3, -3) .. ",")
    w("\t\t\tgoals = {")
    for _, goal in ipairs(goals) do
        w("\t\t\t\t" .. serialize(goal) .. ",")
    end
    w("\t\t\t},")
    w("\t\t},")
    step.goals = goals
end
w("\t},")
w("} end)")
for locale, texts in pairs(recipe.sharedTexts or {}) do
    w("")
    w(("DB:AddTexts(%q, nil, function() return %s end)"):format(locale, serialize(texts)))
end
if recipe.texts then
    for locale, texts in pairs(recipe.texts) do
        w("")
        w(("DB:AddTexts(%q, %q, function() return %s end)"):format(locale, recipe.id, serialize(texts)))
    end
end
w("")
local f = assert(io.open(recipe.output, "wb"))
f:write(table.concat(out, "\n"))
f:close()

-- Relecture : le fichier se charge et redonne le même guide.
do
    local reread
    local env = {
        NextStep = {
            Factions = { Wants = function() return true end },
            DB = { AddGuide = function(build) reread = build() end, AddTexts = function() end },
        },
    }
    local chunk = assert(loadfile(recipe.output))
    setfenv(chunk, env)
    chunk()
    assert(reread and reread.id == recipe.id and #reread.steps == #composed.steps, "relecture du guide")
end

---------------------------------------------------------------------------
-- Rapport et bilan d'expérience
---------------------------------------------------------------------------

-- Quêtes rendues d'après les SavedVariables de NextStep : tous les rendus des guides
-- terminés, et les rendus marqués faits dans les autres.
local done = {}
local savedNote = "sans SavedVariables : aucune quête comptée comme rendue"
if SAVED then
    local f2 = assert(io.open(SAVED, "rb"))
    local text = f2:read("*a")
    f2:close()
    local completedBlock = text:match('%["completed"%] = (%b{})')
    local completed = {}
    for id in (completedBlock or ""):gmatch('%["([^"]+)"%] = true') do
        completed[#completed + 1] = id
        for _, step in ipairs(guides[id] and guides[id].steps or {}) do
            for _, goal in ipairs(step.goals or {}) do
                if goal.t == "turnin" and goal.quest then
                    done[goal.quest] = true
                end
            end
        end
    end
    for key, status in text:gmatch('%["([^"]*turnin[^"]*)"%] = "(%a+)"') do
        if status == "done" then
            for q in key:gmatch("turnin:(%d+):") do
                done[tonumber(q)] = true
            end
        end
    end
    savedNote = ("%d guides terminés et étapes faites lus dans %s"):format(#completed, SAVED:gsub("\\", "/"))
end

local XP_TO_LEVEL = { [56] = 187900, [57] = 195000, [58] = 202300, [59] = 209800 }
-- Expérience d'un monstre (formule du Classic), pour les monstres à tuer des objectifs.
local function mobXP(level, mobLevel)
    local base = level * 5 + 45
    if mobLevel >= level then
        return math.floor(base * (1 + 0.05 * math.min(mobLevel - level, 4)))
    end
    local gray = level - (level <= 59 and 9 or 10)
    if mobLevel <= gray then
        return 0
    end
    return math.floor(base * (1 - (level - mobLevel) / 12))
end

local level, xp = recipe.minLevel, 0
local questTotal, killTotal = 0, 0
local counted = {}
local function gain(amount)
    xp = xp + amount
    while XP_TO_LEVEL[level] and xp >= XP_TO_LEVEL[level] do
        xp = xp - XP_TO_LEVEL[level]
        level = level + 1
    end
end
for s, step in ipairs(composed.steps) do
    for _, goal in ipairs(step.goals) do
        local q = goal.quest
        if goal.t == "kill" and goal.count and q and not done[q] and followed[q] and not extraSteps[s] then
            local mob = goal.lvl or (quests[q] and quests[q].level) or level
            local amount = goal.count * mobXP(level, mob)
            killTotal = killTotal + amount
            gain(amount)
        elseif goal.t == "turnin" and q and not done[q] and not counted[q] and followed[q] and not extraSteps[s] then
            counted[q] = true
            local amount = questXP(q, level)
            questTotal = questTotal + amount
            gain(amount)
        end
    end
end

-- Bilan d'or (recipe.gold) : quêtes rendues dans ce guide et pas encore rendues d'après
-- les SavedVariables.
local goldKnown, goldFromXP, goldQuests, moneyUnknown = 0, 0, 0, 0
if GOLD then
    local seen = {}
    for s, step in ipairs(composed.steps) do
        for _, goal in ipairs(step.goals) do
            local q = goal.quest
            if goal.t == "turnin" and q and not done[q] and not seen[q] and followed[q] and not extraSteps[s] then
                seen[q] = true
                local known, fromXP = questGold(q)
                goldKnown, goldFromXP, goldQuests = goldKnown + known, goldFromXP + fromXP, goldQuests + 1
                if not (quests[q] and quests[q].money_copper) then
                    moneyUnknown = moneyUnknown + 1
                end
            end
        end
    end
end

local r = {}
local function line(text)
    r[#r + 1] = text or ""
end
line("# " .. recipe.reportTitle)
line()
line("Généré par `Tools/custom/compose.lua` depuis `" .. RECIPE:gsub("\\", "/")
    .. "`. Ne pas modifier : relancer l'outil.")
line()
line("## Tranches")
line()
line("| # | Source | Étapes source | Étapes gardées |")
line("|---|---|---|---|")
for _, section in ipairs(report.sections) do
    line(("| %d | %s | %s | %d |"):format(section.index, section.title,
        section.from and (section.from .. "-" .. section.to) or "-", section.kept))
end
line()
line(("Guide composé : %d étapes."):format(#composed.steps))
line()
if GOLD then
    line("## Bilan d'or (estimation)")
    line()
    line("Quêtes déjà rendues : " .. savedNote .. ".")
    line()
    line(("- Quêtes rendues dans ce guide et pas encore rendues : **%d**"):format(goldQuests))
    line(("- Argent des récompenses, quand forever-db le donne : **%s** (%d de ces quêtes sans montant connu, "
        .. "comptées pour 0)"):format(money(goldKnown), moneyUnknown))
    line(("- Expérience convertie en argent au niveau %d, au taux supposé de %s pc par point : **%s**")
        :format(GOLD.level or 60, GOLD.copperPerXP, money(goldFromXP)))
    line(("- Total estimé : **%s**"):format(money(goldKnown + goldFromXP)))
    line()
    line("Le taux de conversion n'est pas vérifié sur le serveur : comparer l'or reçu en jeu pour deux ou trois "
        .. "quêtes et corriger `gold.copperPerXP` dans la recette. Ne sont pas comptés : les objets donnés en "
        .. "récompense (prix de vente inconnu), le butin et l'argent des monstres tués en chemin.")
    line()
else
    line("## Bilan d'expérience")
    line()
    line("Quêtes déjà rendues : " .. savedNote .. ".")
    line()
    line(("- Expérience des quêtes rendues dans ce guide (réduite selon l'écart de niveau, comme en jeu) : **%d**")
        :format(questTotal))
    line(("- Expérience des monstres que les objectifs demandent de tuer (formule du Classic, sans les autres "
        .. "monstres) : **%d**"):format(killTotal))
    local need = 0
    for l = recipe.minLevel, 59 do
        need = need + XP_TO_LEVEL[l]
    end
    line(("- Total : **%d**, pour **%d** du début du niveau %d au niveau 60")
        :format(questTotal + killTotal, need, recipe.minLevel))
    line(("- Niveau atteint à la fin, en partant du début du niveau %d : **%d**%s"):format(recipe.minLevel, level,
        level < 60 and (" et %d %% du niveau suivant"):format(math.floor(xp / XP_TO_LEVEL[level] * 100)) or ""))
    line()
    line("Les monstres tués en chemin, les objets à ramasser et les rendus d'autres guides ne sont pas comptés : "
        .. "ils ajoutent de l'expérience.")
    line()
end
local unknownXP, unknownCount = 0, 0
for q, reasons in pairs(report.dropped) do
    local unknown = false
    for _, reason in ipairs(reasons) do
        if reason:find("taux inconnu") or reason:find("provenance inconnue") then
            unknown = true
        end
    end
    if unknown and not done[q] then
        unknownXP = unknownXP + (quests[q] and quests[q].xp or 0)
        unknownCount = unknownCount + 1
    end
end
line(("Quêtes retirées parce que forever-db ne donne pas le taux de leur butin (souvent les quêtes propres à "
    .. "Forever) : %d, pour %d points d'expérience à leur niveau. Elles ne sont pas comptées ci-dessus.")
    :format(unknownCount, unknownXP))
line()
line("## Quêtes retirées")
line()
line("| Quête | Titre | Niveau | Raisons |")
line("|---|---|---|---|")
local droppedList = {}
for q in pairs(report.dropped) do
    droppedList[#droppedList + 1] = q
end
table.sort(droppedList)
for _, q in ipairs(droppedList) do
    local info = quests[q] or {}
    line(("| %d | %s | %s | %s |"):format(q, info.title or "?", info.level or "?",
        table.concat(report.dropped[q], " ; ")))
end
line()
line("## Quêtes gardées")
line()
if GOLD then
    line("| Quête | Titre | Niveau | Argent connu | Estimé (expérience) | Déjà rendue |")
    line("|---|---|---|---|---|---|")
else
    line("| Quête | Titre | Niveau | Expérience | Déjà rendue |")
    line("|---|---|---|---|---|")
end
local keptList = {}
for q in pairs(turnedIn) do
    if accepted[q] or inLogOnly[q] then
        keptList[#keptList + 1] = q
    end
end
table.sort(keptList)
for _, q in ipairs(keptList) do
    local info = quests[q] or {}
    local already = done[q] and "oui" or (inLogOnly[q] and "si dans le journal" or "")
    if GOLD then
        local known, fromXP = questGold(q)
        line(("| %d | %s | %s | %s | %s | %s |"):format(q, info.title or "?", info.level or "?",
            info.money_copper and money(known) or "?", money(fromXP), already))
    else
        line(("| %d | %s | %s | %s | %s |"):format(q, info.title or "?", info.level or "?", info.xp or "?", already))
    end
end
line()
local f3 = assert(io.open(recipe.report, "wb"))
f3:write(table.concat(r, "\n"))
f3:close()

if GOLD then
    print(("%d étapes, %d quêtes gardées, %d retirées ; or estimé %s (récompenses %s + expérience %s)"):format(
        #composed.steps, #keptList, #droppedList, money(goldKnown + goldFromXP), money(goldKnown), money(goldFromXP)))
else
    print(("%d étapes, %d quêtes gardées, %d retirées ; xp quêtes %d + monstres %d ; niveau final %d"):format(
        #composed.steps, #keptList, #droppedList, questTotal, killTotal, level))
end

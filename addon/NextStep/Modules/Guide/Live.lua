-- Module Guide en jeu : état réel du joueur, recalcul sur les événements,
-- validations automatiques, cible de la flèche, suivi de quêtes Blizzard masqué.
--
-- Validations automatiques (objectifs « à valider » de l'étape courante, des
-- objectifs en chemin et du mode libre) :
--   talk      dialogue ouvert avec le PNJ (bavardage, quête) ;
--   vendor    marchand ouvert (le PNJ indiqué, ou n'importe lequel) ;
--   train     maître ouvert (un des maîtres proposés par le guide) ;
--   getfp     carte des vols ouverte (point de vol sans identifiant) ;
--   fly       vol pris vers le point de vol de l'objectif (TakeTaxiNode, Trip.lua) ;
--   cast      sort lancé par le joueur.

local _, ns = ...

local Guide = ns.Modules:Get("Guide")
local Engine, Navigation = ns.GuideEngine, ns.Navigation

local REFRESH_DELAY = 0.1   -- secondes : regroupe les rafales d'événements
local POSITION_PERIOD = 1   -- secondes : arrivée aux points de passage, cible la plus proche

local OPEN = { todo = true, manual = true, blocked = true }
local NEEDS_POSITION = { ["goto"] = true, explore = true }

-- Événements où un PNJ (unité « npc ») ouvre une fenêtre : type d'objectif validé.
local NPC_EVENTS = {
    GOSSIP_SHOW = "talk",
    QUEST_GREETING = "talk",
    QUEST_DETAIL = "talk",
    QUEST_PROGRESS = "talk",
    QUEST_COMPLETE = "talk",
    MERCHANT_SHOW = "vendor",
    TRAINER_SHOW = "train",
}

-- Fenêtres qui montrent la liste des quêtes du PNJ (ReadOffers).
local LIST_EVENTS = { GOSSIP_SHOW = true, QUEST_GREETING = true }

local function now()
    return GetTime and GetTime() or 0
end

-- Niveau, expérience et expérience du niveau, ou nil si le jeu ne les donne pas.
local function playerXP()
    local level, xp, maxXP = UnitLevel("player"), UnitXP("player"), UnitXPMax("player")
    if ns.Usable(level) and ns.Usable(xp) and ns.Usable(maxXP) and level and xp and maxXP then
        return level, xp, maxXP
    end
end

-- Expérience par heure, pour la prévision de niveau (Pace.lua).
function Guide:UpdateXPSession()
    local level, xp, maxXP = playerXP()
    if not level then
        return
    end
    if self.xpSession then
        ns.GuidePace.Update(self.xpSession, level, xp, maxXP)
    else
        self.xpSession = ns.GuidePace.NewSession(now(), level, xp, maxXP)
    end
end

-- Prévision de niveau pour le résultat affiché, et secondes avant le niveau suivant.
function Guide:Forecast(result)
    local level, xp, maxXP = playerXP()
    if not level then
        return nil
    end
    local forecast = ns.GuidePace.Forecast(result, level, xp / math.max(maxXP, 1), maxXP)
    if forecast and self.xpSession then
        forecast.seconds = ns.GuidePace.SecondsToLevel(self.xpSession, now(), xp, maxXP)
    end
    return forecast
end

function Guide:OnEnable()
    self:UpdateXPSession()
    self.live = self.live or ns.GuideState.New(self.char.taxi)
    if not self.state then
        self:SetState(self.live)
    end

    for event in pairs(ns.GuideState.EVENTS) do
        self:RegisterEvent(event, function(_, _, ...)
            self.live:OnEvent(event, ...)
            -- Une quête rendue peut en débloquer d'autres : les refus constatés ne valent plus.
            if event == "QUEST_TURNED_IN" then
                self.char.notOffered = {}
            elseif event == "PLAYER_XP_UPDATE" then
                self:UpdateXPSession()
            end
            self:RequestRefresh()
        end)
    end
    for event, kind in pairs(NPC_EVENTS) do
        self:RegisterEvent(event, function()
            local npc = ns.NpcID(UnitGUID("npc"))
            self:OnNpcWindow(kind, npc)
            if kind == "talk" then
                local starts = self:DialogStarts(npc)
                if LIST_EVENTS[event] or starts then
                    self:ReadOffers(event, npc)
                end
            end
        end)
    end
    for _, event in ipairs({ "GOSSIP_CLOSED", "QUEST_FINISHED" }) do
        self:RegisterEvent(event, function()
            if self.dialog then
                self.dialog.closedAt = now()
            end
        end)
    end
    self:RegisterEvent("TAXIMAP_OPENED", function()
        local map = GetTaxiMapID and GetTaxiMapID() or C_Map.GetBestMapForUnit("player")
        if map then
            self.live:RecordTaxi(map)
            self:RecordTaxiMap(map)
        end
        -- Les points connus viennent d'être relevés : un « getfp » avec identifiant
        -- n'est pas un objectif à valider, seul un recalcul le constate.
        if not self:OnNpcWindow("getfp", ns.NpcID(UnitGUID("npc"))) then
            self:RequestRefresh()
        end
    end)
    self:RegisterEvent("PLAYER_LEVEL_UP", function(_, _, level)
        self.live:OnEvent("PLAYER_LEVEL_UP", level)
        self:RequestRefresh()
        self:OnLevelUp(level)
    end)
    -- Sort appris chez le maître : la liste lue se met à jour.
    self:RegisterEvent("TRAINER_UPDATE", function()
        if not (IsTradeskillTrainer and IsTradeskillTrainer()) then
            self:ReadTrainer()
            self:RequestRefresh()
        end
    end)
    self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, _, unit, _, spell)
        if ns.Usable(unit) and unit == "player" and ns.Usable(spell) then
            self:Validate(function(goal)
                return goal.t == "cast" and goal.spell == spell
            end)
        end
    end)

    if C_Timer and C_Timer.NewTicker then
        self.ticker = C_Timer.NewTicker(POSITION_PERIOD, function()
            self:OnTick()
        end)
    end
    self:CreateInterface()
    self:Refresh()
end

function Guide:OnDisable()
    if self.ticker then
        self.ticker:Cancel()
        self.ticker = nil
    end
    self.result = nil
    self.target = nil
    self:HideInterface()
    self:UpdateTracker()
end

-- Recalcul différé : plusieurs événements de suite ne coûtent qu'un calcul.
function Guide:RequestRefresh()
    if not self.enabled then
        return
    end
    if not (C_Timer and C_Timer.After) then
        self:Refresh()
        return
    end
    if self.refreshPending then
        return
    end
    self.refreshPending = true
    C_Timer.After(REFRESH_DELAY, function()
        self.refreshPending = false
        if self.enabled then
            self:Refresh()
        end
    end)
end

-- En chemin : ce que le guide prévoit plus loin auprès d'un PNJ et qu'on peut faire
-- tout de suite (accepter une quête désormais disponible, rendre une quête terminée),
-- quand le PNJ est tout proche, ou que passer le voir en allant vers l'objectif en
-- cours coûte peu de marche (au plus db.alongDetour secondes, à la course). Évite les
-- allers-retours, comme les quêtes « en chemin » de Polestar.
local NEARBY_YARDS = 40
local RUN_SPEED = 7 -- yards par seconde, à pied

-- Yards de marche en plus pour passer par le point en allant vers l'objectif, ou nil.
local function detourYards(goal, target)
    local d = Navigation.DistanceTo(goal.map, goal.x, goal.y, goal.f)
    if not (d and target) then
        return d and math.huge
    end
    local instance, north, west = Navigation.WorldPosition(goal.map, goal.x, goal.y, goal.f)
    local tInstance, tNorth, tWest = Navigation.WorldPosition(target.map, target.x, target.y, target.f)
    local direct = Navigation.DistanceTo(target.map, target.x, target.y, target.f)
    if not (instance and tInstance == instance and direct) then
        return math.huge
    end
    local dn, dw = tNorth - north, tWest - west
    return d + math.sqrt(dn * dn + dw * dw) - direct
end

-- Monstres à tuer (ou objets à leur prendre) pour une quête déjà dans le journal, que le
-- guide fait faire plus loin : leurs zones d'apparition comptent comme proches jusqu'à
-- NEARBY_MOBS_YARDS (on les voit de loin), sinon le détour par la plus avantageuse.
local NEARBY_MOBS_YARDS = 80
local MOB_GOALS = { kill = true, collect = true }

-- Clé d'un objectif de quête : la quête, le genre et l'objectif du journal.
local function questGoalKey(goal)
    return goal.quest .. goal.t .. (goal.oi or "")
end

-- Distance et détour (yards) jusqu'à la zone d'apparition la plus avantageuse.
local function bestSpot(goal, target)
    local bestDistance, bestDetour
    for _, spot in ipairs(Navigation.Spots(goal) or {}) do
        local point = { map = goal.map, x = spot.x, y = spot.y, f = goal.f }
        local distance = Navigation.DistanceTo(point.map, point.x, point.y, point.f)
        if distance then
            local detour = distance <= NEARBY_MOBS_YARDS and 0 or detourYards(point, target)
            if not bestDetour or detour < bestDetour then
                bestDistance, bestDetour = distance, detour
            end
        end
    end
    return bestDistance, bestDetour
end

function Guide:NearbyActions(result)
    result = result or self.result
    local list = {}
    if not (result and result.current and self.state) then
        return list
    end
    local guide, state = result.guide, self.state
    local ctx = { droppedQuests = {}, notOffered = self:NotOffered(), seen = function() return false end }
    local seen = {}
    -- Les monstres de l'étape en cours et des objectifs en chemin sont déjà affichés.
    for _, entry in ipairs(self:OpenGoals(result)) do
        local goal = guide.steps[entry.step].goals[entry.goal]
        if goal.quest and MOB_GOALS[goal.t] then
            seen[questGoalKey(goal)] = true
        end
    end
    local target = self:ArrowGoal()
    local budget = (self.db.alongDetour or 30) * RUN_SPEED
    for i = result.current + 1, #guide.steps do
        for j, goal in ipairs(guide.steps[i].goals) do
            local q = goal.quest
            local ignored = q and (self.char.ignoredQuests or {})[q]
            if q and not ignored and goal.map and not seen[questGoalKey(goal)] then
                local distance, detour
                if (goal.t == "accept" or goal.t == "turnin") and goal.x and goal.y then
                    local ready
                    if goal.t == "accept" then
                        ready = ns.GuideGoals.Evaluate(goal, state, ctx).status == "todo"
                    else
                        ready = state:InLog(q) and state:Complete(q)
                    end
                    if ready then
                        distance = Navigation.DistanceTo(goal.map, goal.x, goal.y, goal.f)
                        detour = distance and (distance <= NEARBY_YARDS and 0 or detourYards(goal, target))
                    end
                elseif MOB_GOALS[goal.t] and goal.spotsPacked and state:InLog(q)
                    and ns.GuideGoals.Evaluate(goal, state, ctx).status == "todo" then
                    distance, detour = bestSpot(goal, target)
                end
                if distance and detour <= budget then
                    seen[questGoalKey(goal)] = true
                    list[#list + 1] = {
                        step = i, goal = j, kind = goal.t,
                        seconds = detour / RUN_SPEED,
                    }
                end
            end
        end
    end
    return list
end

local function nearbyKey(list)
    local parts = {}
    for index, entry in ipairs(list) do
        parts[index] = entry.step .. ":" .. entry.goal
    end
    return table.concat(parts, ",")
end

function Guide:OnTick()
    local result = self.result
    if not result then
        return
    end
    -- Un PNJ s'approche ou s'éloigne : la fenêtre montre ou retire « Ici aussi ».
    local key = nearbyKey(self:NearbyActions(result))
    if key ~= self.nearbyKey then
        self.nearbyKey = key
        if self.UpdateWindow then
            self:UpdateWindow(result)
        end
    end
    if result.needsPosition then
        self:Refresh()
    elseif result.target and result.target.choices > 1 then
        -- Plusieurs points possibles (zones de mobs, maîtres) : le plus proche change.
        result.target = self:FindTarget(result)
        self:SendMessage("NEXTSTEP_TARGET_UPDATED", result.target)
    end
end

---------------------------------------------------------------------------
-- Objectifs ouverts et validations
---------------------------------------------------------------------------

-- Objectifs d'une quête : sans la quête dans le journal, ils n'avancent pas.
local QUEST_OBJECTIVES = { kill = true, collect = true, interact = true, use = true, complete = true }

-- Objectif qui attend l'acceptation de sa quête : ni cible ni repère. Rendre une quête pas
-- encore acceptée, ou tuer, ramasser, utiliser pour elle : il faut d'abord la prendre
-- (souvent chez un PNJ de la même étape, ou d'une étape voisine en mode libre).
local function waitsForAccept(goal, state)
    local q = goal.quest
    if not (q and state) or state:InLog(q) or state:TurnedIn(q) then
        return false
    end
    return goal.t == "turnin" or QUEST_OBJECTIVES[goal.t] == true
end

-- Objectifs encore à faire, dans l'ordre d'affichage : { step, goal, status }.
-- Mode strict : étape courante puis objectifs en chemin ; mode libre : liste libre.
function Guide:OpenGoals(result)
    result = result or self.result
    local list = {}
    if not (result and result.current) then
        return list
    end
    local steps, state = result.guide.steps, self.state
    local function add(entry)
        if not waitsForAccept(steps[entry.step].goals[entry.goal], state) then
            list[#list + 1] = entry
        end
    end
    if result.mode == "free" then
        for _, entry in ipairs(result.free) do
            add(entry)
        end
    else
        local i = result.current
        for j, goal in ipairs(steps[i].goals) do
            local status = result.steps[i].goals and result.steps[i].goals[j].status
            if OPEN[status] then
                add({ step = i, goal = j, status = status, optional = goal.optional })
            end
        end
    end
    for _, entry in ipairs(result.along) do
        add(entry)
    end
    return list
end

-- Valide pour la session les objectifs ouverts qui répondent à match(goal) : ceux
-- « à valider », ou ceux dont le statut est dans statuses ({ todo = true… }).
function Guide:Validate(match, statuses)
    local result = self.result
    if not (result and result.current) then
        return false
    end
    local guide = result.guide
    local keys = Engine.Keys(guide)
    local seen = self.seen[guide.id] or {}
    local changed = false
    for _, entry in ipairs(self:OpenGoals(result)) do
        local goal = guide.steps[entry.step].goals[entry.goal]
        local open = entry.status == "manual" or (statuses ~= nil and statuses[entry.status] == true)
        if open and match(goal, guide) then
            seen[keys.goals[entry.step][entry.goal]] = true
            changed = true
        end
    end
    if changed then
        self.seen[guide.id] = seen
        self:Refresh()
    end
    return changed
end

local function isCandidate(goal, guide, npc)
    for _, index in ipairs(goal.candidates or {}) do
        local entry = guide.pool and guide.pool[index]
        if entry and entry.npc == npc then
            return true
        end
    end
    return false
end

-- Le PNJ est-il un maître de classe ? D'après le client (un maître de métier
-- répond vrai à IsTradeskillTrainer), sinon d'après les maîtres de classe du guide.
local function classTrainer(guide, npc)
    if IsTradeskillTrainer then
        return not IsTradeskillTrainer()
    end
    for _, entry in ipairs(guide and guide.pool or {}) do
        if entry.npc == npc and entry.classes then
            return true
        end
    end
    return false
end

-- Vol pris vers le point de vol node : l'objectif « fly » vers ce point est accompli
-- sans attendre l'arrivée, constatée par le nom de la région (absent des données
-- pour Hurlevent, et jamais lu pendant le vol). Sans identifiant, le vol suffit.
function Guide:OnFlightTaken(node)
    return self:Validate(function(goal)
        return goal.t == "fly" and (goal.node == nil or goal.node == node)
    end, { todo = true })
end

-- Une fenêtre de PNJ s'ouvre (dialogue, marchand, maître, vols). Vrai si un
-- objectif a été validé (le guide est alors recalculé).
function Guide:OnNpcWindow(kind, npc)
    if kind == "train" and classTrainer(self:ActiveGuide(), npc) then
        self:ReadTrainer()
        -- Retenu d'une session à l'autre : l'étape « maître de classe » ne renvoie
        -- pas chez le maître tant qu'il n'y a rien de nouveau à apprendre.
        self.char.trainedLevel = (self.state and self.state:Level()) or self.char.trainedLevel
    end
    return self:Validate(function(goal, guide)
        if goal.t ~= kind then
            return false
        end
        if kind == "talk" then
            return npc ~= nil and goal.npc == npc
        elseif kind == "vendor" then
            return goal.npc == nil or goal.npc == npc
        elseif kind == "train" then
            if goal.npc then
                return goal.npc == npc
            end
            return not goal.candidates or isCandidate(goal, guide, npc)
        elseif kind == "getfp" then
            return goal.node == nil and (goal.npc == nil or goal.npc == npc)
        end
        return false
    end)
end

---------------------------------------------------------------------------
-- Quêtes que le PNJ ne propose pas
---------------------------------------------------------------------------

-- Les données de Polestar ne connaissent pas toutes les conditions de Forever (chaîne
-- refaite, quête retirée) : « Rapporter la statuette » au capitaine de port de Menethil,
-- « Les lingots de sancteforge » chez Glorin Steelbrow. Le dialogue du PNJ fait foi :
-- une quête que le guide fait accepter ici, mais absente de sa liste, est mise de côté
-- (char.notOffered) jusqu'au prochain rendu de quête ou au prochain niveau, qui peuvent
-- la débloquer. Elle revient aussi dès que le PNJ la propose.

-- Écart de niveau à partir duquel une quête devient grise : le client peut la cacher
-- (suivi des quêtes de bas niveau), son absence ne prouve alors rien.
local TRIVIAL_GAP = 5

-- Un dialogue qui reprend moins de DIALOG_GAP secondes après la fermeture d'une fenêtre
-- du même PNJ continue le précédent (liste -> quête choisie, rendu -> quête suivante).
local DIALOG_GAP = 2

-- Cette fenêtre de quête ouvre-t-elle un nouveau dialogue avec le PNJ ? Ouverte
-- directement, sans liste, elle dit que le PNJ n'a que cette quête pour nous : une
-- quête en cours (« ? » gris de Whelgar) et rien à proposer, ou une seule à proposer.
function Guide:DialogStarts(npc)
    local dialog = self.dialog
    local continuing = dialog ~= nil and dialog.npc == npc
        and (dialog.closedAt == nil or now() - dialog.closedAt < DIALOG_GAP)
    if continuing then
        dialog.closedAt = nil
    else
        self.dialog = { npc = npc }
    end
    return not continuing
end

-- Quêtes proposées par le PNJ : { [quête] = true }, ou nil si la liste est illisible.
local function offeredQuests(event)
    local offered = {}
    if event == "QUEST_DETAIL" then
        -- Fenêtre ouverte d'emblée : la seule quête proposée.
        local id = GetQuestID and GetQuestID()
        if not ns.Usable(id) or type(id) ~= "number" or id == 0 then
            return nil
        end
        offered[id] = true
    elseif event == "QUEST_PROGRESS" or event == "QUEST_COMPLETE" then
        -- Une quête à rendre, ouverte d'emblée : rien d'autre à proposer.
        return offered
    elseif event == "GOSSIP_SHOW" then
        if not (C_GossipInfo and C_GossipInfo.GetAvailableQuests) then
            return nil
        end
        for _, info in ipairs(C_GossipInfo.GetAvailableQuests() or {}) do
            local id = info.questID
            if not ns.Usable(id) or type(id) ~= "number" then
                return nil
            end
            offered[id] = true
        end
    else
        if not (GetNumAvailableQuests and GetAvailableQuestInfo) then
            return nil
        end
        local count = GetNumAvailableQuests()
        if not ns.Usable(count) then
            return nil
        end
        for i = 1, count or 0 do
            local id = select(5, GetAvailableQuestInfo(i))
            if not ns.Usable(id) or type(id) ~= "number" then
                return nil
            end
            offered[id] = true
        end
    end
    return offered
end

function Guide:ReadOffers(event, npc)
    local result, state = self.result, self.state
    if not (npc and result and result.current and state) then
        return
    end
    local offered = offeredQuests(event)
    if not offered then
        return
    end
    local level = state:Level()
    local notOffered = self.char.notOffered or {}
    self.char.notOffered = notOffered
    local changed = false
    for q in pairs(offered) do
        if notOffered[q] then
            notOffered[q] = nil
            changed = true
        end
    end
    for _, entry in ipairs(self:OpenGoals(result)) do
        local goal = result.guide.steps[entry.step].goals[entry.goal]
        local q = goal.quest
        if goal.t == "accept" and q and goal.npc == npc and entry.status == "todo"
            and not offered[q] and not state:InLog(q)
            and not (goal.qlvl and level - goal.qlvl >= TRIVIAL_GAP) then
            notOffered[q] = level
            changed = true
        end
    end
    if changed then
        self:Refresh()
    end
end

---------------------------------------------------------------------------
-- Cible de la flèche
---------------------------------------------------------------------------

local FACTIONS = { A = { Alliance = true }, H = { Horde = true }, AH = { Alliance = true, Horde = true } }

local function contains(list, value)
    for _, item in ipairs(list or {}) do
        if item == value then
            return true
        end
    end
    return false
end

-- Maître de classe tout près (dans une ville) : le plus proche des maîtres connus des
-- guides chargés, à moins de TRAINER_YARDS. -> { map, x, y, f, npc }, distance
local TRAINER_YARDS = 400
function Guide:NearbyClassTrainer()
    local state = self.state
    if not state then
        return nil
    end
    local best, bestDistance
    for _, guide in ns.DB:IterateGuides() do
        for _, entry in ipairs(guide.pool or {}) do
            if entry.map and entry.classes and contains(entry.classes, state:Class())
                and (not entry.faction or (FACTIONS[entry.faction] or {})[state:Faction()]) then
                local distance = Navigation.DistanceTo(entry.map, entry.x, entry.y, entry.f)
                if distance and distance <= TRAINER_YARDS and (not bestDistance or distance < bestDistance) then
                    best, bestDistance = entry, distance
                end
            end
        end
    end
    return best, bestDistance
end

-- Points possibles d'un objectif : sa position, les maîtres proposés au personnage,
-- les zones d'apparition des mobs. kind : "place" (position, maître) ou "zone".
local function pointsOf(goal, guide, state)
    local points = {}
    if goal.map and goal.x and goal.y then
        points[#points + 1] = { map = goal.map, x = goal.x, y = goal.y, f = goal.f, kind = "place" }
    end
    for _, index in ipairs(goal.candidates or {}) do
        local entry = guide.pool and guide.pool[index]
        if entry and entry.map
            and (not entry.classes or contains(entry.classes, state:Class()))
            and (not entry.faction or (FACTIONS[entry.faction] or {})[state:Faction()]) then
            points[#points + 1] = { map = entry.map, x = entry.x, y = entry.y, f = entry.f, npc = entry.npc,
                kind = "place" }
        end
    end
    for _, spot in ipairs(Navigation.Spots(goal) or {}) do
        points[#points + 1] = { map = goal.map, x = spot.x, y = spot.y, f = goal.f, kind = "zone" }
    end
    return points
end

-- Points d'un objectif, pour les repères de la carte et de la minimap.
function Guide:GoalPoints(goal, guide)
    return pointsOf(goal, guide, self.state)
end

-- Point le plus proche (le premier si aucune distance n'est connue).
local function nearest(points)
    local best, bestDistance
    for _, point in ipairs(points) do
        local distance = Navigation.DistanceTo(point.map, point.x, point.y, point.f)
        if distance and (not bestDistance or distance < bestDistance) then
            best, bestDistance = point, distance
        end
    end
    return best or points[1], bestDistance
end

-- Libellé d'un objectif pour la flèche et la carte. Un déplacement dit pourquoi on
-- y va : le premier objectif suivant de l'étape encore à faire (« Aller à
-- Comté-de-l'Or, pour : Aller voir votre maître de classe »).
local SETTLED = { done = true, na = true, info = true }

function Guide:GoalLabel(result, i, j)
    local guide = result.guide
    local goals = guide.steps[i].goals
    local text = ns.GuideLabels.Goal(goals[j], guide, self.state)
    if not ns.GuideGoals.TRAVEL[goals[j].t] then
        return text
    end
    local statuses = result.steps[i] and result.steps[i].goals or {}
    for k = j + 1, #goals do
        local status = statuses[k] and statuses[k].status
        if not ns.GuideGoals.TRAVEL[goals[k].t] and not SETTLED[status] then
            return ns.L["%s, for: %s"]:format(text, ns.GuideLabels.Goal(goals[k], guide, self.state))
        end
    end
    return text
end

-- Point le plus proche parmi des objectifs ouverts : { step, goal, choices, ... }, où
-- choices compte tous les points possibles (plus d'un : la cible change en route).
local function nearestGoal(entries, guide, state)
    local best, total = nil, 0
    for _, entry in ipairs(entries) do
        local points = pointsOf(guide.steps[entry.step].goals[entry.goal], guide, state)
        if #points > 0 then
            total = total + #points
            local point, distance = nearest(points)
            if not best or (distance and (not best.distance or distance < best.distance)) then
                best = {
                    step = entry.step, goal = entry.goal,
                    map = point.map, x = point.x, y = point.y, f = point.f, distance = distance,
                }
            end
        end
    end
    if best then
        best.choices = total
    end
    return best
end

-- Cible : mode strict, l'objectif ouvert le plus proche de l'étape courante (les
-- objectifs facultatifs seulement s'il ne reste qu'eux), puis les objectifs en
-- chemin ; mode libre, le plus proche de tous.
function Guide:FindTarget(result)
    if not (result and result.current) then
        return nil
    end
    local guide, state = result.guide, self.state
    local open = self:OpenGoals(result)
    if result.mode == "free" then
        local best = nearestGoal(open, guide, state)
        if best then
            best.choices = math.max(best.choices, 2)   -- en mode libre, la plus proche change
        end
        return best
    end
    local required, optional, along = {}, {}, {}
    for _, entry in ipairs(open) do
        if entry.step ~= result.current then
            along[#along + 1] = entry
        elseif entry.optional then
            optional[#optional + 1] = entry
        else
            required[#required + 1] = entry
        end
    end
    return nearestGoal(required, guide, state) or nearestGoal(optional, guide, state)
        or nearestGoal(along, guide, state)
end

-- Appelé par Guide:Refresh avant l'envoi du résultat.
function Guide:Decorate(result)
    local needsPosition = false
    for _, entry in ipairs(self:OpenGoals(result)) do
        if NEEDS_POSITION[result.guide.steps[entry.step].goals[entry.goal].t] then
            needsPosition = true
        end
    end
    result.needsPosition = needsPosition
    result.ready = self.state:Ready() ~= false
    result.target = self:FindTarget(result)
    self:UpdateTracker()
end

---------------------------------------------------------------------------
-- Suivi de quêtes Blizzard : masqué quand un guide est suivi
---------------------------------------------------------------------------

-- [À vérifier] sur Forever : nom du cadre (ObjectiveTrackerFrame sur le client
-- moderne, QuestWatchFrame sur l'ancien) et masquage sans souillure.
local function trackerFrame()
    return ObjectiveTrackerFrame or QuestWatchFrame
end

function Guide:UpdateTracker()
    local frame = trackerFrame()
    if not frame then
        return
    end
    local hide = self.enabled and self.db.hideTracker and self.char.active ~= nil
    if InCombatLockdown() and frame:IsProtected() then
        if not self.trackerPending then
            self.trackerPending = true
            self:RegisterEvent("PLAYER_REGEN_ENABLED", function()
                self:UnregisterEvent("PLAYER_REGEN_ENABLED")
                self.trackerPending = nil
                self:UpdateTracker()
            end)
        end
        return
    end
    -- Jamais Hide ni Show : ils lanceraient les scripts du suivi (OnShow, OnHide) depuis
    -- le code de l'addon, ce qui souille le suivi et le mode Édition (erreurs « tainted »
    -- sur les auras secrètes). Le suivi devient seulement transparent et ne prend plus
    -- la souris ; il continue de se mettre à jour normalement.
    if hide then
        if not self.trackerHidden then
            self.trackerHidden = true
            self.trackerAlpha = frame:GetAlpha()
            self.trackerMouse = frame.IsMouseEnabled and frame:IsMouseEnabled()
        end
        frame:SetAlpha(0)
        if frame.EnableMouse then
            frame:EnableMouse(false)
        end
    elseif self.trackerHidden then
        self.trackerHidden = false
        frame:SetAlpha(self.trackerAlpha or 1)
        if frame.EnableMouse and self.trackerMouse ~= nil then
            frame:EnableMouse(self.trackerMouse)
        end
    end
end

---------------------------------------------------------------------------
-- Commandes, options, raccourcis
---------------------------------------------------------------------------

-- Libellés du menu Raccourcis (Bindings.xml).
BINDING_NAME_NEXTSTEP_GUIDE = ns.L["Show or hide the guide window"]
BINDING_NAME_NEXTSTEP_ARROW = ns.L["Show or hide the arrow"]
BINDING_NAME_NEXTSTEP_DONE = ns.L["Mark the current step as done"]
BINDING_NAME_NEXTSTEP_JOURNAL = ns.L["Open the guide journal"]
BINDING_NAME_NEXTSTEP_PAUSE = ns.L["Pause or resume the guide"]

local SUBCOMMANDS = {}

function SUBCOMMANDS.list(self)
    local list = self:Suggest()
    if #list == 0 then
        ns:Print(ns.L["No leveling guide for your level."])
        return
    end
    ns:Print(ns.L["Guides for your character:"])
    for index, guide in ipairs(list) do
        local line = ("  %d. %s |cffa0a0a0(%s)|r"):format(index, ns.GuideLabels.Guide(guide), guide.id)
        DEFAULT_CHAT_FRAME:AddMessage(line)
    end
end

function SUBCOMMANDS.start(self, argument)
    local guide = ns.DB:GetGuide(argument)
    if not guide then
        guide = self:Suggest()[tonumber(argument) or 1]
    end
    if not guide then
        ns:Print(ns.L["Unknown guide: %s"]:format(argument))
        return
    end
    self:Start(guide.id)
    self:SetWindowShown(true)
end

function SUBCOMMANDS.stop(self)
    self:Stop()
end

function SUBCOMMANDS.reset(self)
    self:Reset()
    ns:Print(ns.L["Progress of the guide reset."])
end

function SUBCOMMANDS.skip(self)
    local result = self.result
    if result and result.current then
        self:Skip(result.current)
    end
end

function SUBCOMMANDS.back(self)
    self:Back()
end

function SUBCOMMANDS.done(self)
    self:ValidateCurrent()
end

function SUBCOMMANDS.mode(self)
    self:SetMode(self.char.mode == "free" and "strict" or "free")
end

-- /ns debug : état du guide et de sa fenêtre, pour diagnostiquer en jeu sans /run.
-- Texte technique, non traduit.
function Guide:PrintDebug()
    local function out(...)
        local parts = {}
        for i = 1, select("#", ...) do
            parts[i] = tostring((select(i, ...)))
        end
        DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99NS debug|r " .. table.concat(parts, " "))
    end
    local function try(label, fn)
        local ok, a, b, c = pcall(fn)
        if ok then
            out(label, a, b, c)
        else
            out(label, "ERREUR", a)
        end
    end
    out("version", ns.version, "module", self.enabled, "actif", self.char and self.char.active)
    local refused = {}
    for event in pairs(ns.Events.refused) do
        refused[#refused + 1] = event
    end
    table.sort(refused)
    out("événements refusés", #refused > 0 and table.concat(refused, ", ") or "aucun")
    out("écoute QUEST_LOG_UPDATE", ns.Events:IsListening("QUEST_LOG_UPDATE"),
        "PLAYER_ENTERING_WORLD", ns.Events:IsListening("PLAYER_ENTERING_WORLD"))
    local live = self.live
    out("état réel", live ~= nil, "état utilisé = réel", self.state == live)
    if live then
        try("prêt", function() return live:Ready(), "questsSeen", live.questsSeen end)
        try("niveau/race/classe", function() return live:Level(), live:Race(), live:Class() end)
        try("faction", function() return live:Faction() end)
        try("cartes", function()
            local list = {}
            for map in pairs(live:Maps()) do
                list[#list + 1] = map
            end
            return table.concat(list, ",")
        end)
        try("quêtes du journal", function() return #live:LogQuests() end)
        try("quête 783 rendue", function() return live:TurnedIn(783) end)
    end
    try("suggestions", function()
        local list = self:Suggest()
        return #list, list[1] and list[1].id
    end)
    local result = self.result
    out("résultat", result ~= nil, "prêt", result and result.ready, "étape", result and result.current,
        "mode", self.char.mode, "groupe", IsInGroup and IsInGroup() or false)
    -- Objectifs de l'étape courante : ce qui la retient.
    if result and result.current then
        local step = result.guide.steps[result.current]
        local statuses = result.steps[result.current].goals or {}
        for j, goal in ipairs(step.goals) do
            local entry = statuses[j] or {}
            local reason = entry.reason and (entry.reason.kind .. (entry.reason.level and (" " .. entry.reason.level)
                or entry.reason.quest and (" " .. entry.reason.quest) or "")) or ""
            out("  objectif", j, goal.t, goal.quest or goal.npc or goal.item or "", entry.status or "?", reason,
                goal.optional and "facultatif" or "")
        end
    end
    out("repères", self.pinPoints and #self.pinPoints, "minimap", self.minimapPins ~= nil,
        "carte du monde", self.mapProvider ~= nil,
        "rayon minimap", Minimap and Minimap.GetViewRadius and Minimap:GetViewRadius())
    local route = self.route
    out("chemin à pied", self.navEngine == nil and "non chargé" or self.navEngine and "calculateur prêt"
        or "calculateur absent", route and (route.points and (#route.points .. " points") or route.job
        and "en calcul" or route.reason) or "aucun", route and route.current and "suivi" or "")
    local frame = self.window
    if not frame then
        out("fenêtre absente")
        return
    end
    out("fenêtre", frame:IsShown(), frame:IsVisible(), "hauteur", frame:GetHeight(),
        "échelle", frame:GetEffectiveScale())
    out("corps", frame.body:IsShown(), frame.body:IsVisible(), frame.body:GetWidth(), frame.body:GetHeight())
    out("textes", self.windowTexts and #self.windowTexts, "lignes", #frame.lines)
    for i = 1, math.min(#frame.lines, 4) do
        local line = frame.lines[i]
        local _, _, _, a = line.text:GetTextColor()
        out("ligne", i, line:IsShown(), line:IsVisible(), line:GetHeight(), "alpha", line.text:GetAlpha(), a,
            "police", line.text:GetFont(), "texte", line.text:GetText())
    end
end

function Guide:AddCommands()
    ns.Slash:Add("guide", function(input)
        local name, argument = input:match("^(%S*)%s*(.-)$")
        local command = SUBCOMMANDS[(name or ""):lower()]
        if not self.enabled then
            ns:Print(ns.L["%s is disabled: enable it in the options."]:format(self.title))
        elseif command then
            command(self, argument or "")
        elseif name == "" then
            self:ToggleWindow()
        else
            ns:Print(ns.L["Usage: /ns guide [list | start <number or id> | stop | reset | skip | done | back | mode]"])
        end
    end, ns.L["Show or hide the guide; /ns guide list, start, stop, reset, skip, done, back, mode"])
    ns.Slash:Add("arrow", function()
        -- Vers un lieu choisi : d'abord le retour au guide.
        if self.pointTarget then
            self:BackToGuide()
            return
        end
        self:SetArrowShown(not self.db.arrow)
    end, ns.L["Show or hide the arrow (or point it back to the guide)"])
    local function trip(argument)
        argument = (argument or ""):lower()
        if argument == "stop" or argument == "cancel" or argument == "annuler" then
            if self.trip then
                self:EndTrip(false)
            end
        else
            self:ChooseTripDestination()
        end
    end
    ns.Slash:Add("trip", trip, ns.L["Choose a destination on the world map (/ns trip stop to cancel the trip)"])
    ns.Slash:Add("voyage", trip, ns.L["Same as /ns trip"])
    ns.Slash:Add("pause", function()
        self:TogglePause()
    end, ns.L["Pause or resume the guide (hides the arrow, the route and the map pins)"])
    ns.Slash:Add("journal", function()
        self:ToggleJournal("routes")
    end, ns.L["Open the guide journal"])
    ns.Slash:Add("spells", function(input)
        if input == "list" then
            self:PrintSpells()
        else
            self:ToggleSpellsWindow()
        end
    end, ns.L["Show your class spells, now and at the next levels (list: in the chat)"])
    ns.Slash:Add("debug", function()
        self:PrintDebug()
    end, ns.L["Show debugging information"])
end

function Guide:BuildOptions(panel, anchor)
    local Options = ns.Options
    local arrow = Options.AddCheck(panel, anchor, ns.L["Show the arrow"],
        function() return self.db.arrow end,
        function(value) self:SetArrowShown(value) end)
    local tracker = Options.AddCheck(panel, arrow, ns.L["Hide the Blizzard quest tracker while following a guide"],
        function() return self.db.hideTracker end,
        function(value)
            self.db.hideTracker = value
            self:UpdateTracker()
        end)
    local minimap = Options.AddCheck(panel, tracker, ns.L["Show the step's points on the minimap"],
        function() return self.db.minimapPins end,
        function(value) self:SetMinimapPinsShown(value) end)
    local map = Options.AddCheck(panel, minimap, ns.L["Show the step's points on the world map"],
        function() return self.db.mapPins end,
        function(value) self:SetMapPinsShown(value) end)
    local route = Options.AddCheck(panel, map, ns.L["Draw the walking route on the maps"],
        function() return self.db.routeLines ~= false end,
        function(value) self:SetRouteLinesShown(value) end)
    local tripButton = Options.AddCheck(panel, route, ns.L["Show the trip button on the minimap"],
        function() return self.db.tripButton ~= false end,
        function(value)
            self.db.tripButton = value
            self:UpdateTripButton()
        end)
    local follow = Options.AddCheck(panel, tripButton,
        ns.L["The arrow follows the walking route (otherwise it points straight at the objective)"],
        function() return self.db.arrowFollowsRoute end,
        function(value)
            self.db.arrowFollowsRoute = value
            self:SetArrowTarget(self.result and self.result.target)
        end)
    local detour = Options.AddSlider(panel, follow, 0, 120, 10,
        function(value)
            return ns.L["Quests along the way: up to %d seconds of extra walking"]:format(value)
        end,
        function() return self.db.alongDetour or 30 end,
        function(value)
            self.db.alongDetour = value
            self:RequestRefresh()
        end)
    local celebrate = Options.AddCheck(panel, detour, ns.L["Celebrate each level"],
        function() return self.db.celebration end,
        function(value) self.db.celebration = value end)
    local sound = Options.AddCheck(panel, celebrate, ns.L["Play a sound for the celebration"],
        function() return self.db.celebrationSound end,
        function(value) self.db.celebrationSound = value end)
    local locked = Options.AddCheck(panel, sound, ns.L["Lock the guide window"],
        function() return self.db.window.locked end,
        function(value) self:SetWindowLocked(value) end)
    return locked
end

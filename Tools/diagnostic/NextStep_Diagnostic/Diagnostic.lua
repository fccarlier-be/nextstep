-- NextStep - Diagnostic : vérifie en jeu les points marqués [À vérifier] dans
-- docs/DESIGN.md (phase 1 de la feuille de route). Outil de développement, jamais
-- livré aux joueurs.
--
--   /nsdiag          lance toutes les vérifications hors combat et résume dans le chat
--   /nsdiag combat   arme la capture : attaquer ensuite un monstre (secret values)
--   /nsdiag show     affiche le dernier rapport dans une fenêtre, pour le copier
--   /nsdiag media    formats d'image lus par le client, images de NextStep, polices,
--                    API d'affichage ; fenêtre des échantillons à capturer
--   /nsdiag donjon   en groupe dans un donjon : cartes du client, positions du joueur
--                    et du groupe, carte du monde (docs/DESIGN.md, « Carte des donjons »)
--
-- Captures automatiques : la liste d'un maître à son ouverture, les derniers
-- butins (monstres, boss, récoltes) avec leur source et le dernier sort lancé, et
-- en donjon le début et la fin de chaque combat de boss, avec les positions, et
-- chaque changement de sous-zone. Chez un maître de vol : la carte des vols à son
-- ouverture (points, états), le vol choisi (TakeTaxiNode), les messages du client
-- (nouveau trajet appris) et les noms de zone à l'atterrissage.
--
-- Le rapport est écrit dans NextStepDiagDB (sauvegardé au /reload ou à la
-- déconnexion), puis converti par Tools/diagnostic/report.ps1.
--
-- Tout est appelé sous pcall : l'outil ne doit jamais provoquer d'erreur, et il
-- n'effectue aucune action protégée.

local ADDON = ...

local PREFIX = "|cff66ccffNextStep Diagnostic|r "
local STATUS_ORDER = { "ok", "warn", "missing", "info" }

local function print(...)
    DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. table.concat({ ... }, " "))
end

-- Valeur d'un chemin pointé depuis _G : "C_QuestLog.IsOnQuest".
local function resolve(path)
    local value = _G
    for part in path:gmatch("[^%.]+") do
        if type(value) ~= "table" then
            return nil
        end
        value = value[part]
    end
    return value
end

local function isSecret(value)
    local check = _G.issecretvalue
    if not check then
        return false
    end
    local ok, secret = pcall(check, value)
    return ok and secret == true
end

-- Texte sûr pour le rapport, même pour une valeur secrète.
local function describe(value)
    if value == nil then
        return "nil"
    end
    if isSecret(value) then
        return "<secret " .. type(value) .. ">"
    end
    if type(value) == "table" then
        local count = 0
        for _ in pairs(value) do
            count = count + 1
        end
        return ("<table %d>"):format(count)
    end
    local ok, text = pcall(tostring, value)
    return ok and text or "<illisible>"
end

---------------------------------------------------------------------------
-- Rapport
---------------------------------------------------------------------------

local report, current

local function newReport(kind)
    local version, build, date, interface = GetBuildInfo()
    return {
        kind = kind,
        time = time(),
        client = { version = version, build = build, date = date, interface = interface, locale = GetLocale() },
        sections = {},
    }
end

local function section(name)
    current = { name = name, results = {} }
    report.sections[#report.sections + 1] = current
end

local function add(id, status, value, note)
    current.results[#current.results + 1] = {
        id = id,
        status = status,
        value = value ~= nil and describe(value) or nil,
        note = note,
    }
end

-- Existence d'une API (fonction ou table).
local function exists(path, note)
    local value = resolve(path)
    add(path, value ~= nil and "ok" or "missing", value ~= nil and type(value) or nil, note)
end

-- Valeur renvoyée par une sonde : ok si utilisable, warn si nil ou secrète.
local function probe(id, fn, note)
    local ok, a, b = pcall(fn)
    if not ok then
        add(id, "warn", nil, "erreur : " .. describe(a))
    elseif a == nil then
        add(id, "warn", nil, note or "nil")
    elseif isSecret(a) then
        add(id, "warn", a, note)
    else
        local value = b ~= nil and (describe(a) .. " | " .. describe(b)) or a
        add(id, "ok", value, note)
    end
end

local function info(id, value, note)
    add(id, "info", value, note)
end

---------------------------------------------------------------------------
-- Vérifications hors combat
---------------------------------------------------------------------------

local factionAtLoad, raceAtLoad

local API = {
    ["Quêtes"] = {
        "C_QuestLog.GetNumQuestLogEntries", "C_QuestLog.GetInfo", "C_QuestLog.GetLogIndexForQuestID",
        "C_QuestLog.IsOnQuest", "C_QuestLog.IsComplete", "C_QuestLog.IsQuestFlaggedCompleted",
        "C_QuestLog.GetQuestObjectives", "C_QuestLog.GetTitleForQuestID", "C_QuestLog.GetAllCompletedQuestIDs",
        "GetQuestsCompleted", "GetQuestLogTitle",
    },
    ["Cartes et position"] = {
        "C_Map.GetBestMapForUnit", "C_Map.GetPlayerMapPosition", "C_Map.GetMapInfo", "C_Map.GetAreaInfo",
        "C_Map.GetWorldPosFromMapPos", "C_Map.GetMapPosFromWorldPos", "C_Map.SetUserWaypoint",
        "C_Map.CanSetUserWaypointOnMap", "C_SuperTrack", "GetPlayerFacing", "CreateVector2D",
        "UiMapPoint.CreateFromCoordinates", "C_MapExplorationInfo.GetExploredAreaIDsAtPosition",
        "GetZoneText", "GetSubZoneText", "GetRealZoneText", "GetMinimapZoneText", "IsIndoors",
    },
    ["Objets et sacs"] = {
        "C_Item.GetItemNameByID", "C_Item.GetItemCount", "C_Item.GetItemInfo", "C_Item.EquipItemByName",
        "EquipItemByName", "C_Container.GetContainerNumSlots", "C_Container.GetContainerItemInfo",
        "C_Container.SortBags", "C_Container.UseContainerItem", "GetItemStats", "C_TooltipInfo.GetBagItem",
    },
    ["Sorts, métiers, réputation"] = {
        "C_Spell.GetSpellName", "C_Spell.GetSpellInfo", "IsPlayerSpell", "IsSpellKnown", "C_SpellBook",
        "GetNumSkillLines", "GetSkillLineInfo", "C_TradeSkillUI", "C_Reputation.GetFactionDataByID",
        "GetFactionInfoByID", "GetBindLocation", "GetMoney", "UnitXP", "UnitXPMax",
        "C_TaxiMap.GetAllTaxiNodes", "TaxiNodeName", "NumTaxiNodes",
    },
    ["Unités et combat"] = {
        "UnitHealth", "UnitHealthMax", "UnitPower", "UnitPowerMax", "UnitHealthPercent", "UnitPowerPercent",
        "AbbreviateNumbers", "AbbreviateLargeNumbers", "BreakUpLargeNumbers", "issecretvalue", "canaccessvalue",
        "UnitGUID", "UnitName", "UnitRace", "UnitClass", "InCombatLockdown", "C_NamePlate.GetNamePlateForUnit",
        "C_NamePlate.GetNamePlates", "C_TooltipInfo.GetHyperlink", "C_TooltipInfo.GetUnit",
        "CombatLogGetCurrentEventInfo",
    },
    ["Interface et addons"] = {
        "Settings.RegisterCanvasLayoutCategory", "Settings.RegisterAddOnCategory", "Settings.OpenToCategory",
        "C_AddOns.LoadAddOn", "C_AddOns.IsAddOnLoaded", "C_AddOns.GetAddOnMetadata",
        "C_AddOns.GetAddOnMemoryUsage", "UpdateAddOnMemoryUsage", "GetAddOnMemoryUsage", "C_Timer.After",
        "C_CVar.GetCVar", "GetMinimapShape", "HandleModifiedItemClick", "C_AddOns.EnableAddOn",
        "C_AddOns.GetNumAddOns", "C_AddOns.GetAddOnInfo", "SettingsPanel", "Settings.GetCategory",
        "MenuUtil.CreateContextMenu", "AddonCompartmentFrame", "MinimapCluster", "LibStub",
    },
    ["Maîtres et butin"] = {
        "GetNumTrainerServices", "GetTrainerServiceInfo", "GetTrainerServiceCost", "GetTrainerServiceLevelReq",
        "GetTrainerServiceSkillReq", "GetTrainerServiceTypeFilter", "SetTrainerServiceTypeFilter",
        "C_TooltipInfo.GetTrainerService", "GetNumLootItems", "GetLootSlotInfo", "GetLootSlotLink",
        "GetLootSlotType", "GetLootSourceInfo", "C_Loot",
    },
    ["Donjons, carte, fenêtres, sons"] = {
        "EJ_GetNumTiers", "EJ_SelectTier", "EJ_GetInstanceByIndex", "EJ_SelectInstance",
        "EJ_GetEncounterInfoByIndex", "EJ_GetLootInfoByIndex", "C_EncounterJournal", "EncounterJournal_LoadUI",
        "C_MapExplorationInfo.GetExploredMapTextures", "C_Map.GetMapArtID", "C_Map.GetMapArtLayers",
        "C_Map.GetMapArtLayerTextures", "MapExplorationDataProviderMixin", "UIPanelWindows",
        "UpdateUIPanelPositions", "ShowUIPanel", "HideUIPanel", "GetUIPanel", "UISpecialFrames",
        "CloseSpecialWindows", "CloseAllWindows", "PlaySound", "PlaySoundFile", "SOUNDKIT",
        "LevelUpDisplay",
    },
}

local API_ORDER = {
    "Quêtes", "Cartes et position", "Objets et sacs", "Sorts, métiers, réputation", "Unités et combat",
    "Interface et addons", "Maîtres et butin", "Donjons, carte, fenêtres, sons",
}

local function checkClient()
    section("Client")
    local _, _, _, interface = GetBuildInfo()
    add("Interface", interface == 16001 and "ok" or "warn", interface, "attendu : 16001")
    info("WOW_PROJECT_ID", _G.WOW_PROJECT_ID)
    info("WOW_PROJECT_CAMELOT", _G.WOW_PROJECT_CAMELOT)
    info("Langue", GetLocale())
    local ok, raceName, raceFile = pcall(UnitRace, "player")
    info("UnitRace (raceFile)", ok and raceFile, ok and describe(raceName) or nil)
    local okClass, _, classFile = pcall(UnitClass, "player")
    info("UnitClass (classFile)", okClass and classFile)
    probe("UnitFactionGroup", function()
        return UnitFactionGroup("player")
    end)
    info("Faction au chargement", factionAtLoad, "UnitFactionGroup lu à ADDON_LOADED")
    info("raceFile au chargement", raceAtLoad)
end

local function checkAPIs()
    for _, name in ipairs(API_ORDER) do
        section("API : " .. name)
        for _, path in ipairs(API[name]) do
            exists(path)
        end
    end
end

local function firstLogQuest()
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries) then
        return nil
    end
    for index = 1, C_QuestLog.GetNumQuestLogEntries() do
        local questInfo = C_QuestLog.GetInfo(index)
        if questInfo and not questInfo.isHeader and questInfo.questID then
            return questInfo.questID
        end
    end
end

local function tooltipName(id)
    local data = C_TooltipInfo.GetHyperlink(("unit:Creature-0-0-0-0-%d-0000000000"):format(id))
    return data and data.lines and data.lines[1] and data.lines[1].leftText
end

local function checkValues()
    section("Valeurs lues hors combat")
    probe("Niveau et expérience", function()
        return UnitLevel("player"), UnitXP("player") .. "/" .. UnitXPMax("player")
    end)
    probe("Argent", GetMoney)
    probe("Quêtes dans le journal", function()
        return C_QuestLog.GetNumQuestLogEntries()
    end)
    local quest = firstLogQuest()
    info("Première quête du journal", quest)
    if quest then
        probe("Titre de cette quête", function()
            return C_QuestLog.GetTitleForQuestID(quest)
        end)
        probe("Objectifs de cette quête", function()
            local objectives = C_QuestLog.GetQuestObjectives(quest)
            local first = objectives and objectives[1]
            return objectives and #objectives, first and (first.text .. " / fini=" .. tostring(first.finished))
        end)
    end
    probe("Quête 783 rendue ? (IsQuestFlaggedCompleted)", function()
        return tostring(C_QuestLog.IsQuestFlaggedCompleted(783))
    end)
    probe("Quêtes rendues (GetAllCompletedQuestIDs)", function()
        return #C_QuestLog.GetAllCompletedQuestIDs()
    end)
    probe("Région 12 (C_Map.GetAreaInfo)", function()
        return C_Map.GetAreaInfo(12)
    end, "Forêt d'Elwynn attendue")
    probe("Carte 1429 (C_Map.GetMapInfo)", function()
        return C_Map.GetMapInfo(1429).name
    end, "Forêt d'Elwynn attendue")
    probe("Sort 6603 (C_Spell.GetSpellName)", function()
        return C_Spell.GetSpellName(6603)
    end, "Attaque attendue")
    probe("Objet 6948 (C_Item.GetItemNameByID)", function()
        return C_Item.GetItemNameByID(6948)
    end, "Pierre de foyer attendue (peut être nil au premier appel)")
    probe("Pierre de foyer dans les sacs (C_Item.GetItemCount)", function()
        return C_Item.GetItemCount(6948)
    end)
    probe("Foyer (GetBindLocation)", GetBindLocation)
    probe("Zone / sous-zone", function()
        return GetZoneText(), GetSubZoneText()
    end)
    probe("Compétences (GetNumSkillLines)", GetNumSkillLines)
    probe("Points de vol connus (C_TaxiMap.GetAllTaxiNodes)", function()
        return #C_TaxiMap.GetAllTaxiNodes(C_Map.GetBestMapForUnit("player"))
    end, "souvent vide hors de la carte des vols")
    probe("Orientation (GetPlayerFacing)", GetPlayerFacing)
    probe("PNJ 197 par infobulle (C_TooltipInfo.GetHyperlink)", function()
        return tooltipName(197)
    end, "Maréchal McBride attendu (si le client le connaît)")
    probe("PNJ 6 par infobulle", function()
        return tooltipName(6)
    end, "Vermine kobold attendue")
    probe("Cible : GUID", function()
        return UnitGUID("target")
    end, "cibler un PNJ avant /nsdiag")
    probe("Cible : nom", function()
        return UnitName("target")
    end, "cibler un PNJ avant /nsdiag")
    probe("Santé du joueur hors combat secrète ?", function()
        return tostring(isSecret(UnitHealth("player")))
    end, "false attendu")
end

local function cvar(name)
    return C_CVar and C_CVar.GetCVar and C_CVar.GetCVar(name)
end

local function template(frameType, name)
    local ok, frame = pcall(CreateFrame, frameType, nil, UIParent, name)
    if ok and frame then
        frame:Hide()
    end
    add("Modèle " .. name, ok and "ok" or "missing", nil, not ok and describe(frame) or nil)
end

local function checkNative()
    section("Interface native")
    probe("CVar statusText", function()
        return cvar("statusText")
    end, "texte de statut des cadres d'unité")
    probe("CVar statusTextDisplay", function()
        return cvar("statusTextDisplay")
    end, "NUMERIC, PERCENT, BOTH")
    probe("CVar combinedBags", function()
        return cvar("combinedBags")
    end, "sacs combinés")
    probe("CVar nameplateShowEnemies", function()
        return cvar("nameplateShowEnemies")
    end)
    probe("Horloge Blizzard (Blizzard_TimeManager)", function()
        return tostring(C_AddOns.IsAddOnLoaded("Blizzard_TimeManager")), tostring(_G.TimeManagerFrame ~= nil)
    end, "chargée | cadre présent")
    probe("Zoom de la carte du monde", function()
        local container = WorldMapFrame and WorldMapFrame.ScrollContainer
        return container and tostring(container.ZoomIn ~= nil or container.SetZoomTarget ~= nil)
    end, "ScrollContainer et fonctions de zoom")
    probe("Niveaux de zoom de la minimap", function()
        return Minimap:GetZoomLevels(), Minimap:GetZoom()
    end)
    probe("Molette sur la minimap", function()
        return tostring(Minimap:IsMouseWheelEnabled())
    end, "false : à activer nous-mêmes")
    template("CheckButton", "UICheckButtonTemplate")
    template("Button", "UIPanelButtonTemplate")
    template("Frame", "BackdropTemplate")
    template("ScrollFrame", "UIPanelScrollFrameTemplate")
    template("Button", "ContainerFrameItemButtonTemplate")
    probe("Sacs combinés : cadre", function()
        return tostring(_G.ContainerFrameCombinedBags ~= nil)
    end)
    probe("Suivi d'objectifs Blizzard", function()
        return tostring((_G.QuestWatchFrame or _G.ObjectiveTrackerFrame or _G.WatchFrame) ~= nil),
            (_G.ObjectiveTrackerFrame and "ObjectiveTrackerFrame") or (_G.QuestWatchFrame and "QuestWatchFrame")
            or (_G.WatchFrame and "WatchFrame")
    end)
end

local function memoryKB(name)
    if UpdateAddOnMemoryUsage then
        UpdateAddOnMemoryUsage()
    end
    local get = (C_AddOns and C_AddOns.GetAddOnMemoryUsage) or GetAddOnMemoryUsage
    return get and get(name)
end

local function checkNextStep()
    section("NextStep")
    local NS = _G.NextStep
    add("NextStep chargé", NS and "ok" or "missing", NS and NS.version)
    for _, name in ipairs({ "NextStep", "NextStep_Alliance", "NextStep_Horde", "NextStep_Nav", "NextStep_Nav_EK",
        "NextStep_Nav_Kalimdor" }) do
        probe("Mémoire " .. name .. " (Ko)", function()
            if not C_AddOns.IsAddOnLoaded(name) then
                return nil
            end
            return math.floor(memoryKB(name))
        end, "nil : non chargé")
    end
    if not NS then
        return
    end
    probe("Faction chargée", function()
        local loaded = {}
        for faction in pairs(NS.Factions.loaded) do
            loaded[#loaded + 1] = faction
        end
        return table.concat(loaded, ", ")
    end)
    probe("Guides disponibles", function()
        local count = 0
        for _ in NS.DB:IterateGuides() do
            count = count + 1
        end
        return count
    end)
    probe("Rendu d'un texte de guide", function()
        return NS.DB:Render("{npc:197} {area:12} {zone:1429} {spell:6603} {item:6948}")
    end, "noms dans la langue du client")
    probe("Noms appris", function()
        local Names = NS.Modules:Get("Names")
        return Names and Names:Count(), Names and tostring(Names.enabled)
    end, "nombre | module actif")
    probe("Panneau d'options", function()
        return NS.Options.category and "enregistré"
    end)
end

local function eraToWorld(frame, x, y)
    return frame.top + (frame.bottom - frame.top) * y / 100, frame.left + (frame.right - frame.left) * x / 100
end

local function checkCoordinates()
    section("Coordonnées")
    local map = C_Map.GetBestMapForUnit("player")
    info("Carte du joueur (uiMapID)", map)
    if not map then
        return
    end
    local position = C_Map.GetPlayerMapPosition(map, "player")
    if not position then
        add("Position du joueur", "warn", nil, "indisponible (instance ?)")
        return
    end
    local x, y = position:GetXY()
    add("Position du joueur", "ok", ("%.2f, %.2f"):format(x * 100, y * 100))
    local continent, world = C_Map.GetWorldPosFromMapPos(map, position)
    if not world then
        add("Position monde", "warn", nil, "C_Map.GetWorldPosFromMapPos sans résultat")
        return
    end
    local worldX, worldY = world:GetXY()
    add("Position monde", "ok", ("continent %s : %.1f, %.1f"):format(tostring(continent), worldX, worldY))
    local NS = _G.NextStep
    local frame = NS and NS.DB.mapFrames.era and NS.DB.mapFrames.era[map]
    if not frame then
        info("Repère era de cette carte", nil, "absent : carte propre à Forever ?")
        return
    end
    local eraX, eraY = eraToWorld(frame, x * 100, y * 100)
    local gap = math.sqrt((eraX - worldX) ^ 2 + (eraY - worldY) ^ 2)
    add("Écart repère era / client (yards)", gap < 5 and "ok" or "warn", ("%.1f"):format(gap),
        gap < 5 and "carte identique au Classic" or "carte modifiée : la conversion en jeu est nécessaire")
end

-- Carte sans brouillard : le client ne donne que les textures déjà explorées ; leur
-- forme dit ce que la table extraite des DB2 devra fournir.
local function checkExploration()
    section("Carte : exploration")
    local map = C_Map.GetBestMapForUnit("player")
    info("Carte du joueur (uiMapID)", map)
    if not map then
        return
    end
    probe("MapArtID (C_Map.GetMapArtID)", function()
        return C_Map.GetMapArtID(map)
    end, "clé des tables WorldMapOverlay")
    probe("Couches (C_Map.GetMapArtLayers)", function()
        local layer = C_Map.GetMapArtLayers(map)[1]
        return ("%dx%d, tuiles %dx%d"):format(layer.layerWidth, layer.layerHeight, layer.tileWidth,
            layer.tileHeight)
    end, "taille de la carte | taille des tuiles")
    probe("Textures explorées (nombre)", function()
        return #C_MapExplorationInfo.GetExploredMapTextures(map)
    end)
    probe("Première texture explorée", function()
        local t = C_MapExplorationInfo.GetExploredMapTextures(map)[1]
        if not t then
            return nil
        end
        local ids = t.fileDataIDs or {}
        return ("%dx%d en %d,%d, %d fichier(s), premier %s"):format(t.textureWidth, t.textureHeight, t.offsetX,
            t.offsetY, #ids, tostring(ids[1]))
    end, "taille, décalage, fichiers : champs que la table devra fournir")
end

-- Fenêtres déplaçables et ouvertes ensemble : présence, protection, gestion par
-- UIPanelWindows, fermeture par Échap (UISpecialFrames), strate et premier plan.
local WINDOWS = {
    "CharacterFrame", "SpellBookFrame", "PlayerSpellsFrame", "PlayerTalentFrame", "TalentFrame", "QuestLogFrame",
    "FriendsFrame", "GossipFrame", "QuestFrame", "MerchantFrame", "ClassTrainerFrame", "TradeSkillFrame",
    "ProfessionsFrame", "MailFrame", "BankFrame", "AuctionHouseFrame", "AuctionFrame", "WorldMapFrame",
    "EncounterJournal", "DressUpFrame", "TaxiFrame", "LootFrame",
}

local function checkWindows()
    section("Fenêtres Blizzard")
    local panels = _G.UIPanelWindows or {}
    local special = {}
    for _, name in ipairs(_G.UISpecialFrames or {}) do
        special[name] = true
    end
    for _, name in ipairs(WINDOWS) do
        local frame = _G[name]
        if not frame then
            info(name, nil, "absente (chargée à la demande ?)")
        else
            probe(name, function()
                local panel = panels[name]
                return ("protégée=%s, déplaçable=%s, UIPanelWindows=%s, Échap=%s, strate=%s, premier plan=%s")
                    :format(tostring(frame:IsProtected()), tostring(frame:IsMovable()),
                        panel and tostring(panel.area) or "non", special[name] and "UISpecialFrames" or "non",
                        tostring(frame:GetFrameStrata()), tostring(frame:IsToplevel()))
            end)
        end
    end
end

local function checkDungeonJournal()
    section("Journal des donjons")
    probe("Blizzard_EncounterJournal", function()
        local name, _, _, loadable, reason = C_AddOns.GetAddOnInfo("Blizzard_EncounterJournal")
        return name and ("présent, chargeable=%s %s"):format(tostring(loadable), tostring(reason or "")) or nil
    end, "nil : absent du client")
    probe("Cadre EncounterJournal", function()
        return tostring(_G.EncounterJournal ~= nil)
    end, "false : pas encore chargé")
    probe("Tiers (EJ_GetNumTiers)", function()
        return EJ_GetNumTiers()
    end)
    probe("Premier donjon du dernier tier", function()
        EJ_SelectTier(EJ_GetNumTiers())
        return EJ_GetInstanceByIndex(1, false)
    end, "id | nom")
end

-- Bouton NextStep et menu des addons : d'où viennent les boutons de la minimap, et
-- comment retrouver les options d'un addon.
local function childNames(parent)
    local names = {}
    for _, child in ipairs({ parent:GetChildren() }) do
        names[#names + 1] = child:GetName() or "<sans nom>"
    end
    table.sort(names)
    return #names, table.concat(names, ", ")
end

local function checkAddonMenu()
    section("Minimap et options des addons")
    probe("Addons installés (C_AddOns.GetNumAddOns)", function()
        return C_AddOns.GetNumAddOns()
    end)
    probe("Compartiment d'addons (AddonCompartmentFrame)", function()
        local frame = _G.AddonCompartmentFrame
        return frame and ("présent, %s addon(s) inscrit(s), affiché=%s"):format(
            tostring(frame.registeredAddons and #frame.registeredAddons), tostring(frame:IsShown())) or nil
    end, "nil : absent de Forever")
    probe("Catégories d'options (SettingsPanel)", function()
        local categories = SettingsPanel:GetAllCategories()
        local names = {}
        for i = 1, math.min(#categories, 12) do
            names[#names + 1] = describe(categories[i]:GetName())
        end
        return #categories, table.concat(names, ", ")
    end, "nombre | premiers noms")
    probe("Enfants de Minimap", function()
        return childNames(Minimap)
    end, "nombre | noms : Blizzard et boutons d'addons")
    probe("Enfants de MinimapCluster", function()
        return childNames(_G.MinimapCluster)
    end)
    probe("Boutons LibDBIcon", function()
        local icon = LibStub("LibDBIcon-1.0", true)
        return icon and #icon:GetButtonList()
    end, "nil : aucun addon chargé ne l'utilise")
    probe("Lanceurs LibDataBroker", function()
        local ldb = LibStub("LibDataBroker-1.1", true)
        if not ldb then
            return nil
        end
        local launchers = 0
        for _, data in ldb:DataObjectIterator() do
            if data.type == "launcher" or data.OnClick then
                launchers = launchers + 1
            end
        end
        return launchers
    end, "objets avec une action au clic")
end

local function count(results)
    local counts = {}
    for _, status in ipairs(STATUS_ORDER) do
        counts[status] = 0
    end
    for _, s in ipairs(results.sections) do
        for _, r in ipairs(s.results) do
            counts[r.status] = counts[r.status] + 1
        end
    end
    return counts
end

local function store(kind)
    NextStepDiagDB = NextStepDiagDB or {}
    NextStepDiagDB.reports = NextStepDiagDB.reports or {}
    NextStepDiagDB.reports[kind] = report
end

local function runAll()
    if InCombatLockdown() then
        print("à lancer hors combat.")
        return
    end
    report = newReport("general")
    for _, check in ipairs({ checkClient, checkAPIs, checkValues, checkNative, checkNextStep, checkCoordinates,
        checkExploration, checkWindows, checkDungeonJournal, checkAddonMenu }) do
        local ok, err = pcall(check)
        if not ok then
            section("Erreur")
            add("Vérification interrompue", "warn", nil, describe(err))
        end
    end
    store("general")
    local c = count(report)
    print(("%d OK, %d à revoir, %d absents, %d infos."):format(c.ok, c.warn, c.missing, c.info))
    print("Tapez /reload pour enregistrer le rapport. /nsdiag show pour le voir.")
end

---------------------------------------------------------------------------
-- Capture en combat (secret values)
---------------------------------------------------------------------------

local armed = false
local testText, testBar

local function combatChecks(unit)
    section("Combat : " .. unit)
    info("UnitExists secret ?", tostring(isSecret(UnitExists(unit))))
    local values = {
        UnitHealth = UnitHealth(unit),
        UnitHealthMax = UnitHealthMax(unit),
        UnitPower = UnitPower(unit),
        UnitName = UnitName(unit),
        UnitGUID = UnitGUID(unit),
    }
    for _, name in ipairs({ "UnitHealth", "UnitHealthMax", "UnitPower", "UnitName", "UnitGUID" }) do
        add(name .. " secret ?", "info", tostring(isSecret(values[name])))
    end
    local health, maxHealth = values.UnitHealth, values.UnitHealthMax
    local function attempt(id, fn)
        local ok, result = pcall(fn)
        add(id, ok and "ok" or "warn", ok and result or nil, not ok and describe(result) or nil)
    end
    attempt("Arithmétique sur la santé", function()
        return health + 0
    end)
    attempt("Comparaison sur la santé", function()
        return tostring(health > 0)
    end)
    attempt("string.format %d", function()
        return ("%d"):format(health)
    end)
    attempt("FontString:SetText(santé)", function()
        testText:SetText(health)
        return "accepté"
    end)
    attempt("StatusBar:SetMinMaxValues + SetValue", function()
        testBar:SetMinMaxValues(0, maxHealth)
        testBar:SetValue(health)
        return "accepté"
    end)
    if _G.AbbreviateNumbers then
        attempt("AbbreviateNumbers(santé) vers SetText", function()
            testText:SetText(AbbreviateNumbers(health))
            return "accepté"
        end)
    end
    if _G.UnitHealthPercent then
        attempt("UnitHealthPercent", function()
            local percent = UnitHealthPercent(unit)
            testText:SetText(percent)
            return "secret=" .. tostring(isSecret(percent))
        end)
    end
    attempt("SetFormattedText(%d / %d)", function()
        testText:SetFormattedText("%d / %d", health, maxHealth)
        return "accepté"
    end)
end

local function captureCombat()
    report = newReport("combat")
    for _, unit in ipairs({ "player", "target" }) do
        local ok, err = pcall(combatChecks, unit)
        if not ok then
            section("Erreur")
            add("Capture " .. unit .. " interrompue", "warn", nil, describe(err))
        end
    end
    pcall(function()
        section("Combat : nameplates")
        local plates = C_NamePlate.GetNamePlates()
        info("Nameplates visibles", #plates)
        local plate = plates[1]
        local unit = plate and (plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit))
        info("Unité de la première", unit)
        if unit then
            info("GUID secret ?", tostring(isSecret(UnitGUID(unit))))
            info("Santé secrète ?", tostring(isSecret(UnitHealth(unit))))
        end
    end)
    store("combat")
    print("capture en combat enregistrée. Tapez /reload après le combat.")
end

---------------------------------------------------------------------------
-- Captures à l'ouverture d'un maître et d'un butin (automatiques)
---------------------------------------------------------------------------

local MAX_LOOTS = 6
local lastSpell -- dernier sort réussi du joueur : { id, name, time }

local function captureTrainer()
    report = newReport("trainer")
    section("Maître : " .. describe(UnitName("npc")))
    info("GUID du maître", UnitGUID("npc"))
    for _, filter in ipairs({ "available", "unavailable", "used" }) do
        probe("Filtre " .. filter, function()
            return tostring(GetTrainerServiceTypeFilter(filter))
        end)
    end
    local ok, total = pcall(GetNumTrainerServices)
    add("Services listés", ok and "ok" or "warn", ok and total or nil, not ok and describe(total) or nil)
    for index = 1, math.min(ok and total or 0, 10) do
        probe("Service " .. index, function()
            local name, rank, category = GetTrainerServiceInfo(index)
            local cost = GetTrainerServiceCost(index)
            local level = GetTrainerServiceLevelReq(index)
            return ("%s (%s) [%s] coût=%s niveau=%s"):format(describe(name), describe(rank), describe(category),
                describe(cost), describe(level))
        end, "nom (rang) [catégorie] coût niveau")
    end
    probe("Identifiant du sort (C_TooltipInfo.GetTrainerService)", function()
        local data = C_TooltipInfo.GetTrainerService(1)
        return data and (data.id or data.hyperlink), data and data.type
    end, "id | type de données")
    store("trainer")
    print("liste du maître enregistrée.")
end

local function lootSection(r)
    local x, y
    local map = C_Map.GetBestMapForUnit("player")
    local position = map and C_Map.GetPlayerMapPosition(map, "player")
    if position then
        x, y = position:GetXY()
    end
    local items = GetNumLootItems()
    current = { name = ("Butin du %s : %d objet(s)"):format(date("%H:%M:%S"), items), results = {} }
    r.sections[#r.sections + 1] = current
    info("Carte et position", map and ("%s %s"):format(map, x and ("%.2f, %.2f"):format(x * 100, y * 100) or "?"))
    info("En instance", tostring(IsInInstance()))
    if lastSpell and GetTime() - lastSpell.time < 10 then
        info("Dernier sort du joueur", lastSpell.id, lastSpell.name)
    end
    for slot = 1, math.min(items, 8) do
        probe("Emplacement " .. slot, function()
            local sources = { GetLootSourceInfo(slot) }
            return ("%s (type %s), source %s"):format(describe(GetLootSlotLink(slot)), describe(GetLootSlotType(slot)),
                describe(sources[1]))
        end, "objet (type), GUID de la source : Creature-… ou GameObject-…")
    end
end

local function captureLoot()
    NextStepDiagDB = NextStepDiagDB or {}
    NextStepDiagDB.reports = NextStepDiagDB.reports or {}
    local r = NextStepDiagDB.reports.loot or newReport("loot")
    report = r
    local ok, err = pcall(lootSection, r)
    if not ok then
        section("Erreur")
        add("Capture du butin interrompue", "warn", nil, describe(err))
    end
    while #r.sections > MAX_LOOTS do
        table.remove(r.sections, 1)
    end
    NextStepDiagDB.reports.loot = r
end

---------------------------------------------------------------------------
-- Donjon : cartes du client et positions du groupe
---------------------------------------------------------------------------

local MAX_CAPTURES = 20
local GROUP = { "player", "party1", "party2", "party3", "party4" }

-- Carte du client : nom, type, parent, couches d'image.
local function mapText(map)
    if not map then
        return "nil"
    end
    local okInfo, mapInfo = pcall(C_Map.GetMapInfo, map)
    local okLayers, layers = pcall(C_Map.GetMapArtLayers, map)
    local text = ("%s : "):format(tostring(map))
    if okInfo and type(mapInfo) == "table" then
        text = text .. ("%s (type %s, parent %s)"):format(describe(mapInfo.name), describe(mapInfo.mapType),
            describe(mapInfo.parentMapID))
    else
        text = text .. "GetMapInfo nil"
    end
    if okLayers and type(layers) == "table" then
        local first = layers[1]
        text = text .. (", %d couche(s)"):format(#layers)
        if first then
            text = text .. (" %sx%s"):format(describe(first.layerWidth), describe(first.layerHeight))
        end
    else
        text = text .. ", GetMapArtLayers nil"
    end
    return text
end

-- Position d'une unité : carte du client et position sur elle, position monde.
local function unitPositions(unit)
    if not UnitExists(unit) then
        info(unit, nil, "absent")
        return
    end
    local map = C_Map.GetBestMapForUnit(unit)
    local onMap = "?"
    if map then
        local ok, position = pcall(C_Map.GetPlayerMapPosition, map, unit)
        if ok and position then
            local x, y = position:GetXY()
            onMap = ("%.2f, %.2f"):format(x * 100, y * 100)
        else
            onMap = "nil"
        end
    end
    add(unit .. " : carte du client", map and "ok" or "warn", map and ("%s, position %s"):format(map, onMap),
        map and nil or "GetBestMapForUnit nil")
    probe(unit .. " : UnitPosition", function()
        local y, x, _, instance = UnitPosition(unit)
        if y == nil or isSecret(y) then
            return y
        end
        return ("%.1f, %.1f (instance %s)"):format(y, x, describe(instance))
    end, "monde, en yards ; nil si le jeu la cache en instance")
end

-- Sous-zone du joueur : seul repère de lieu que le jeu pourrait encore donner en instance.
local function zoneText()
    local function text(fn)
        local ok, value = pcall(fn)
        return ok and describe(value) or "erreur"
    end
    return ("zone %s, sous-zone %s, minicarte %s"):format(text(GetRealZoneText), text(GetSubZoneText),
        text(GetMinimapZoneText))
end

-- Indices qui remplaceraient une position absente : sous-zone, direction et vitesse
-- du joueur, distance de chaque membre, cible de chacun (docs/DESIGN.md, « Carte des
-- donjons »). Relevé à faire en marchant, membres du groupe à des distances variées.
local function positionHints()
    section("Donjon : indices de position")
    for _, name in ipairs({ "GetRealZoneText", "GetZoneText", "GetSubZoneText", "GetMinimapZoneText" }) do
        probe(name, _G[name], "chaîne vide : pas de sous-zone ici")
    end
    probe("GetPlayerFacing", GetPlayerFacing, "radians ; nil si le jeu la cache en instance")
    probe("GetUnitSpeed", function()
        local speed, run = GetUnitSpeed("player")
        return ("%s (course %s)"):format(describe(speed), describe(run))
    end, "yards par seconde")
    probe("IsFalling", IsFalling)
    exists("C_ChatInfo.SendAddonMessage", "envoi des indices au groupe")

    for _, unit in ipairs(GROUP) do
        if unit ~= "player" and UnitExists(unit) then
            probe(unit .. " : distances", function()
                local parts = {}
                local inRange, checked = UnitInRange(unit)
                parts[#parts + 1] = ("à 40 m %s (vérifié %s)"):format(describe(inRange), describe(checked))
                for index, label in ipairs({ "28 m", "11 m", "10 m", "28 m suivre" }) do
                    local ok, near = pcall(CheckInteractDistance, unit, index)
                    parts[#parts + 1] = ("%s %s"):format(label, ok and describe(near) or "erreur")
                end
                parts[#parts + 1] = "visible " .. describe(UnitIsVisible(unit))
                return table.concat(parts, ", ")
            end)
        end
    end
    for _, unit in ipairs(GROUP) do
        local target = unit == "player" and "target" or unit .. "target"
        if UnitExists(unit) then
            probe(unit .. " : cible", function()
                if not UnitExists(target) then
                    return "aucune"
                end
                return ("%s, %s"):format(describe(UnitName(target)), describe(UnitGUID(target)))
            end, "cibler un PNJ avant le relevé ; le numéro du PNJ est dans le GUID")
        end
    end
end

local function checkDungeon()
    section("Donjon : instance")
    local inside, kind = IsInInstance()
    info("IsInInstance", ("%s, %s"):format(describe(inside), describe(kind)))
    local name, instanceType, difficulty, _, maxPlayers, _, _, instanceID = GetInstanceInfo()
    info("GetInstanceInfo", ("%s, %s, difficulté %s, %s joueurs, instanceID %s"):format(describe(name),
        describe(instanceType), describe(difficulty), describe(maxPlayers), describe(instanceID)))
    info("Membres du groupe", GetNumGroupMembers())
    local NS = _G.NextStep
    local DungeonMap = NS and NS.Modules and NS.Modules.Get and NS.Modules:Get("DungeonMap")
    local key, wing, floor
    if DungeonMap then
        key, wing, floor = DungeonMap:Current()
        info("Donjon reconnu par NextStep", key and ("%s, aile %s, étage %s"):format(key, describe(wing),
            describe(floor)), not key and "aucun" or nil)
    end

    section("Donjon : positions")
    for _, unit in ipairs(GROUP) do
        unitPositions(unit)
    end

    positionHints()

    section("Donjon : cartes du client")
    local map = C_Map.GetBestMapForUnit("player")
    info("Carte du joueur", mapText(map))
    local okGroup, group = pcall(C_Map.GetMapGroupID, map)
    if okGroup and group then
        local okMembers, members = pcall(C_Map.GetMapGroupMembersInfo, group)
        for _, member in ipairs(okMembers and members or {}) do
            info("Étage du groupe de cartes", mapText(member.mapID), describe(member.name))
        end
    end
    local maps = NS and NS.DB and NS.DB.dungeonMaps
    for _, w in ipairs(key and maps and maps[key] or {}) do
        for index, f in ipairs(w.floors) do
            if f.map then
                local known = DungeonMap and DungeonMap.ClientHasMap and DungeonMap.ClientHasMap(f.map)
                add(("%s, étage %d (DungeonJournal)"):format(w.name, index), known and "ok" or "warn",
                    mapText(f.map), known and "connue du client" or "inconnue du client : panneau de NextStep")
            end
        end
    end
    -- Le client a-t-il des cartes de donjon ? Quelques étages classiques.
    local found = {}
    for _, id in ipairs({ 213, 279, 280, 291, 300, 306, 310, 690 }) do
        local ok, mapInfo = pcall(C_Map.GetMapInfo, id)
        if ok and mapInfo then
            found[#found + 1] = ("%d %s"):format(id, describe(mapInfo.name))
        end
    end
    info("Étages classiques connus du client", #found > 0 and table.concat(found, " ; ") or "aucun")

    section("Donjon : carte du monde")
    local world = WorldMapFrame
    info("Carte affichée", world and world:GetMapID() and mapText(world:GetMapID()))
    probe("Membres du groupe dessinés", function()
        local pins = 0
        for _ in world:EnumeratePinsByTemplate("GroupMembersPinTemplate") do
            pins = pins + 1
        end
        return pins
    end, "repères du groupe sur la carte affichée (ouvrir la carte avant /nsdiag donjon)")
end

-- Début et fin d'un combat de boss : numéro, nom, position du joueur.
local function encounterSection(r, event, encounterID, name, success)
    local text = ("%s du %s : %s %s"):format(event == "ENCOUNTER_START" and "Début" or "Fin", date("%H:%M:%S"),
        describe(encounterID), describe(name))
    if event == "ENCOUNTER_END" then
        text = text .. (success == 1 and " (tué)" or " (échec)")
    end
    current = { name = text, results = {} }
    r.sections[#r.sections + 1] = current
    local _, _, _, _, _, _, _, instanceID = GetInstanceInfo()
    info("instanceID", instanceID)
    info("Lieu", zoneText())
    unitPositions("player")
end

-- Changement de sous-zone en instance : montre si le donjon a des salles nommées.
local lastZone
local function zoneSection(r)
    local text = zoneText()
    if text == lastZone then
        return false
    end
    lastZone = text
    current = { name = ("Lieu du %s : %s"):format(date("%H:%M:%S"), text), results = {} }
    r.sections[#r.sections + 1] = current
    probe("GetPlayerFacing", GetPlayerFacing, "radians ; nil si le jeu la cache en instance")
end

-- Ajoute au rapport « dungeon » une section construite par build, en gardant la
-- vérification « Donjon » et les dernières captures.
local function captureDungeon(build, ...)
    NextStepDiagDB = NextStepDiagDB or {}
    NextStepDiagDB.reports = NextStepDiagDB.reports or {}
    local r = NextStepDiagDB.reports.dungeon or newReport("dungeon")
    report = r
    local ok, err = pcall(build, r, ...)
    if not ok then
        section("Erreur")
        add("Capture interrompue", "warn", nil, describe(err))
    end
    local first = 1
    while r.sections[first] and r.sections[first].name:find("^Donjon") do
        first = first + 1
    end
    while #r.sections - first + 1 > MAX_CAPTURES do
        table.remove(r.sections, first)
    end
    NextStepDiagDB.reports.dungeon = r
end

local function runDungeon()
    if InCombatLockdown() then
        print("à lancer hors combat.")
        return
    end
    report = newReport("dungeon")
    local ok, err = pcall(checkDungeon)
    if not ok then
        section("Erreur")
        add("Vérification interrompue", "warn", nil, describe(err))
    end
    store("dungeon")
    local c = count(report)
    print(("donjon : %d OK, %d à revoir, %d absents, %d infos."):format(c.ok, c.warn, c.missing, c.info))
    print("Les combats de boss et les sous-zones sont notés. /reload pour enregistrer, /nsdiag show pour voir.")
end

---------------------------------------------------------------------------
-- Fenêtre d'export
---------------------------------------------------------------------------

local exportFrame

local function reportText()
    local lines = {}
    for _, kind in ipairs({ "general", "combat", "trainer", "loot", "dungeon" }) do
        local r = NextStepDiagDB and NextStepDiagDB.reports and NextStepDiagDB.reports[kind]
        if r then
            lines[#lines + 1] = ("== %s (%s, build %s)"):format(kind, tostring(r.client.version),
                tostring(r.client.build))
            for _, s in ipairs(r.sections) do
                lines[#lines + 1] = "-- " .. s.name
                for _, res in ipairs(s.results) do
                    lines[#lines + 1] = ("[%s] %s = %s %s"):format(res.status, res.id, tostring(res.value),
                        res.note and ("(" .. res.note .. ")") or "")
                end
            end
        end
    end
    return table.concat(lines, "\n")
end

local function show()
    if not exportFrame then
        local frame = CreateFrame("Frame", "NextStepDiagnosticFrame", UIParent, "BackdropTemplate")
        frame:SetSize(700, 500)
        frame:SetPoint("CENTER")
        frame:SetFrameStrata("DIALOG")
        frame:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 } })
        frame:SetBackdropColor(0, 0, 0, 0.9)
        frame:EnableMouse(true)
        frame:SetMovable(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", frame.StartMoving)
        frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

        local scroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT", 12, -12)
        scroll:SetPoint("BOTTOMRIGHT", -32, 40)
        local edit = CreateFrame("EditBox", nil, scroll)
        edit:SetMultiLine(true)
        edit:SetFontObject(ChatFontNormal)
        edit:SetWidth(640)
        edit:SetAutoFocus(false)
        edit:SetScript("OnEscapePressed", function()
            frame:Hide()
        end)
        scroll:SetScrollChild(edit)
        frame.edit = edit

        local close = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        close:SetSize(100, 22)
        close:SetPoint("BOTTOMRIGHT", -12, 10)
        close:SetText(CLOSE or "Fermer")
        close:SetScript("OnClick", function()
            frame:Hide()
        end)
        exportFrame = frame
    end
    exportFrame.edit:SetText(reportText())
    exportFrame.edit:HighlightText()
    exportFrame:Show()
end

---------------------------------------------------------------------------
-- Médias : formats d'image, images de NextStep, polices, API d'affichage
-- (/nsdiag media). Affiche aussi les échantillons dans une fenêtre, pour une
-- capture d'écran si les API ne suffisent pas à dire qu'une image est illisible.
---------------------------------------------------------------------------

local SAMPLE_DIR = "Interface\\AddOns\\NextStep_Diagnostic\\Media\\"
-- Références : tga_plain est lu (v0.4.1), blp_pillow ne l'est pas (v0.4.0),
-- absent.tga n'existe pas.
local SAMPLES = { "tga_plain.tga", "tga_rle.tga", "blp_pillow.blp", "blp_pal_mips.blp",
    "blp_dxt1_mips.blp", "blp_dxt1.blp", "blp_argb_mips.blp", "absent.tga" }
local NS_MEDIA = "Interface\\AddOns\\NextStep\\Media\\"
local NS_FILES = { "Arrow", "Icon", "IconSmall", "Pin", "RadarMask", "RadarRing", "Theme\\Background",
    "Theme\\Edge", "Theme\\Corner", "Theme\\Close", "Theme\\Glow", "Theme\\Ring" }
local FONTS = { "Fonts\\FRIZQT__.TTF", "Fonts\\MORPHEUS.TTF", "Fonts\\ARIALN.TTF", "Fonts\\SKURRI.TTF" }

local mediaFrame

local function mediaWindow()
    if mediaFrame then
        return mediaFrame
    end
    local frame = CreateFrame("Frame", "NextStepDiagnosticMedia", UIParent, "BackdropTemplate")
    frame:SetSize(560, 40 + math.ceil(#SAMPLES / 2) * 86)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    if frame.SetBackdrop then
        frame:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 } })
        frame:SetBackdropColor(0, 0, 0, 0.9)
    end
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", 0, -10)
    title:SetText("NextStep Diagnostic : formats d'image (capture d'écran, puis /reload)")
    frame.textures = {}
    for index, name in ipairs(SAMPLES) do
        local column, row = (index - 1) % 2, math.floor((index - 1) / 2)
        local label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        label:SetPoint("TOPLEFT", 14 + column * 272, -32 - row * 86)
        label:SetText(name)
        local texture = frame:CreateTexture(nil, "ARTWORK")
        texture:SetSize(256, 64)
        texture:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -3)
        frame.textures[name] = texture
    end
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 0, 0)
    mediaFrame = frame
    return frame
end

local function textureState(texture)
    local parts = {}
    local ok, path = pcall(texture.GetTexture, texture)
    parts[#parts + 1] = "GetTexture=" .. describe(ok and path or nil)
    if texture.GetTextureFileID then
        local okID, id = pcall(texture.GetTextureFileID, texture)
        parts[#parts + 1] = "FileID=" .. describe(okID and id or nil)
    end
    if texture.IsObjectLoaded then
        local okLoaded, loaded = pcall(texture.IsObjectLoaded, texture)
        parts[#parts + 1] = "IsObjectLoaded=" .. describe(okLoaded and loaded or nil)
    end
    return table.concat(parts, ", ")
end

-- SetTexture : ok si le client dit avoir trouvé l'image, missing s'il renvoie false.
local function setTextureResult(texture, path)
    local ok, result = pcall(texture.SetTexture, texture, path)
    if not ok then
        return "warn", "erreur : " .. describe(result)
    end
    if result == false then
        return "missing", "SetTexture=false"
    end
    return result == true and "ok" or "info", "SetTexture=" .. describe(result)
end

local function checkMediaNow(frame)
    section("Images : échantillons de formats")
    for _, name in ipairs(SAMPLES) do
        local status, note = setTextureResult(frame.textures[name], SAMPLE_DIR .. name)
        add(name, status, nil, note .. ", " .. textureState(frame.textures[name]))
    end

    section("Images de NextStep")
    local probeTexture = frame:CreateTexture(nil, "BACKGROUND")
    probeTexture:Hide()
    local files = {}
    for _, file in ipairs(NS_FILES) do
        files[#files + 1] = file
    end
    local NS = _G.NextStep
    local guide = NS and NS.Modules and NS.Modules:Get("Guide")
    local keys = {}
    for key in pairs(guide and guide.ART_KEYS or {}) do
        keys[#keys + 1] = key
    end
    table.sort(keys)
    local missing = {}
    for _, file in ipairs(files) do
        local status, note = setTextureResult(probeTexture, NS_MEDIA .. file)
        add(file, status, nil, note)
    end
    for _, key in ipairs(keys) do
        local status = setTextureResult(probeTexture, NS_MEDIA .. "Zones\\" .. key)
        if status ~= "ok" then
            missing[#missing + 1] = key .. " (" .. status .. ")"
        end
    end
    add("Illustrations du journal (" .. #keys .. ")", #missing == 0 and "ok" or "warn",
        #missing == 0 and "toutes trouvées" or nil, #missing > 0 and table.concat(missing, ", ") or nil)

    section("Polices")
    local fontString = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fontString:Hide()
    local normal = GameFontNormal and GameFontNormal.GetFont and GameFontNormal:GetFont()
    info("Police de GameFontNormal", normal)
    for _, font in ipairs(FONTS) do
        local ok, result = pcall(fontString.SetFont, fontString, font, 14, "")
        local good = ok and result ~= false
        add(font, good and "ok" or "missing", ok and result or nil, not ok and describe(result) or nil)
    end

    section("API d'affichage")
    local texture = frame:CreateTexture(nil, "BACKGROUND")
    texture:Hide()
    for _, method in ipairs({ "SetGradient", "SetGradientAlpha", "SetHorizTile", "SetVertTile", "SetTexCoord",
        "GetTextureFileID", "IsObjectLoaded" }) do
        add("Texture:" .. method, texture[method] and "ok" or "missing")
    end
    for _, method in ipairs({ "SetMaxLines", "SetWordWrap", "GetStringWidth", "SetShadowOffset" }) do
        add("FontString:" .. method, fontString[method] and "ok" or "missing")
    end
    for _, path in ipairs({ "CreateColor", "GetQuestLink", "SendChatMessage", "GetSpellTexture",
        "C_Spell.GetSpellTexture", "IsInGroup", "IsInRaid", "OpenWorldMap" }) do
        exists(path)
    end
    probe("SetGradient avec CreateColor", function()
        return texture:SetGradient("VERTICAL", CreateColor(0, 0, 0, 0), CreateColor(0, 0, 0, 1)) ~= false
    end)
    probe("GetQuestLink(783)", function()
        return GetQuestLink(783)
    end, "nil : quête ni dans le journal ni en cache")
end

-- Une seconde et demie plus tard : état des échantillons une fois chargés.
local function checkMediaLater(frame)
    section("Images : échantillons après chargement")
    for _, name in ipairs(SAMPLES) do
        add(name, "info", nil, textureState(frame.textures[name]))
    end
end

local function runMedia()
    if InCombatLockdown() then
        print("à lancer hors combat.")
        return
    end
    report = newReport("media")
    local frame = mediaWindow()
    frame:Show()
    local ok, err = pcall(checkMediaNow, frame)
    if not ok then
        section("Erreur")
        add("Vérification interrompue", "warn", nil, describe(err))
    end
    store("media")
    local c = count(report)
    print(("médias : %d OK, %d à revoir, %d absents, %d infos."):format(c.ok, c.warn, c.missing, c.info))
    local mediaReport = report
    C_Timer.After(1.5, function()
        report = mediaReport
        pcall(checkMediaLater, frame)
        store("media")
        print("Faites une capture d'écran de la fenêtre des formats, puis /reload pour enregistrer.")
    end)
end

---------------------------------------------------------------------------
-- Captures chez le maître de vol (automatiques)
---------------------------------------------------------------------------

local MAX_TAXI_SECTIONS = 8
local taxiOpenedAt, flying -- dernière ouverture de la carte des vols ; vol pris

-- Ajoute une section au rapport des vols, en gardant les plus récentes.
local function taxiSection(name)
    NextStepDiagDB = NextStepDiagDB or {}
    NextStepDiagDB.reports = NextStepDiagDB.reports or {}
    local r = NextStepDiagDB.reports.taxi
    if not r then
        r = newReport("taxi")
        NextStepDiagDB.reports.taxi = r
    end
    report = r
    current = { name = ("%s (%s)"):format(name, date("%H:%M:%S")), results = {} }
    r.sections[#r.sections + 1] = current
    while #r.sections > MAX_TAXI_SECTIONS do
        table.remove(r.sections, 1)
    end
end

local function zoneProbes()
    probe("Zone, sous-zone, minicarte", function()
        return ("%s / %s / %s"):format(describe(GetZoneText()), describe(GetSubZoneText()),
            describe(GetMinimapZoneText()))
    end)
    probe("Carte du joueur (C_Map.GetBestMapForUnit)", function()
        return C_Map.GetBestMapForUnit("player")
    end)
end

local function captureTaxiMap()
    taxiOpenedAt = GetTime()
    taxiSection("Carte des vols : " .. describe(UnitName("npc")))
    info("GUID du maître de vol", UnitGUID("npc"))
    probe("GetTaxiMapID", function() return GetTaxiMapID() end)
    zoneProbes()
    probe("NumTaxiNodes", function() return NumTaxiNodes() end)
    probe("Enum.FlightPathState", function()
        local e = Enum.FlightPathState
        return ("Current=%s Reachable=%s Unreachable=%s"):format(describe(e.Current), describe(e.Reachable),
            describe(e.Unreachable))
    end)
    local map = GetTaxiMapID and GetTaxiMapID() or C_Map.GetBestMapForUnit("player")
    local ok, nodes = pcall(C_TaxiMap.GetAllTaxiNodes, map)
    add("C_TaxiMap.GetAllTaxiNodes(" .. describe(map) .. ")", ok and nodes and "ok" or "warn",
        ok and nodes and #nodes or nil, not ok and describe(nodes) or nil)
    for i, node in ipairs(ok and nodes or {}) do
        if i > 40 then
            break
        end
        info("Point " .. describe(node.nodeID), ("emplacement %s, état %s, %s"):format(describe(node.slotIndex),
            describe(node.state), describe(node.name)))
    end
end

local function captureTakeTaxi(slot)
    flying = true
    taxiSection("Vol pris")
    info("Emplacement (TakeTaxiNode)", slot)
    probe("TaxiNodeName", function() return TaxiNodeName(slot) end)
    probe("UnitOnTaxi", function() return tostring(UnitOnTaxi("player")) end)
end

local function captureInfoMessage(messageType, message)
    if not (taxiOpenedAt and GetTime() - taxiOpenedAt < 10) then
        return
    end
    taxiSection("Message du client")
    info("UI_INFO_MESSAGE " .. describe(messageType), message)
    info("ERR_NEWTAXIPATH", ERR_NEWTAXIPATH)
end

local function captureLanding()
    if not flying or UnitOnTaxi("player") then
        return
    end
    flying = false
    taxiSection("Atterrissage")
    zoneProbes()
end

---------------------------------------------------------------------------
-- Événements et commande
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("TRAINER_SHOW")
events:RegisterEvent("LOOT_OPENED")
events:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
events:RegisterEvent("ENCOUNTER_START")
events:RegisterEvent("ENCOUNTER_END")
events:RegisterEvent("ZONE_CHANGED")
events:RegisterEvent("ZONE_CHANGED_INDOORS")
events:RegisterEvent("ZONE_CHANGED_NEW_AREA")
events:RegisterEvent("TAXIMAP_OPENED")
events:RegisterEvent("UI_INFO_MESSAGE")
events:RegisterEvent("PLAYER_CONTROL_GAINED")
if hooksecurefunc and TakeTaxiNode then
    hooksecurefunc("TakeTaxiNode", function(slot)
        pcall(captureTakeTaxi, slot)
    end)
end
events:SetScript("OnEvent", function(_, event, name, ...)
    if event == "TAXIMAP_OPENED" then
        pcall(captureTaxiMap)
        return
    elseif event == "UI_INFO_MESSAGE" then
        pcall(captureInfoMessage, name, ...)
        return
    elseif event == "PLAYER_CONTROL_GAINED" then
        pcall(captureLanding)
        return
    elseif event == "TRAINER_SHOW" then
        pcall(captureTrainer)
        return
    elseif event == "LOOT_OPENED" then
        captureLoot()
        return
    elseif event == "ENCOUNTER_START" or event == "ENCOUNTER_END" then
        local encounterName, _, _, success = ...
        captureDungeon(encounterSection, event, name, encounterName, event == "ENCOUNTER_END" and success or nil)
        return
    elseif event == "ZONE_CHANGED" or event == "ZONE_CHANGED_INDOORS" or event == "ZONE_CHANGED_NEW_AREA" then
        if IsInInstance() then
            captureDungeon(zoneSection)
        else
            lastZone = nil
        end
        return
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if name == "player" then
            local _, spellID = ...
            pcall(function()
                lastSpell = { id = spellID, name = C_Spell.GetSpellName(spellID), time = GetTime() }
            end)
        end
        return
    end
    if event == "ADDON_LOADED" and name == ADDON then
        factionAtLoad = describe(UnitFactionGroup("player"))
        local _, raceFile = UnitRace("player")
        raceAtLoad = describe(raceFile)
        testText = UIParent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        testText:Hide()
        testBar = CreateFrame("StatusBar", nil, UIParent)
        testBar:Hide()
    elseif event == "PLAYER_REGEN_DISABLED" and armed then
        armed = false
        -- Laisser la cible et les nameplates se mettre à jour.
        C_Timer.After(1, captureCombat)
    end
end)

SLASH_NEXTSTEPDIAG1 = "/nsdiag"
SlashCmdList.NEXTSTEPDIAG = function(input)
    local command = (input or ""):match("^%s*(%S*)"):lower()
    if command == "combat" then
        armed = true
        print("capture armée : ciblez un monstre et attaquez-le.")
    elseif command == "show" then
        show()
    elseif command == "media" then
        runMedia()
    elseif command == "donjon" or command == "dungeon" then
        runDungeon()
    else
        runAll()
    end
end

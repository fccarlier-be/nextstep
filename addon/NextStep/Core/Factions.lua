-- Données de faction : NextStep_Alliance et NextStep_Horde sont chargés par le client
-- au démarrage, juste après NextStep, et seul celui de la faction du personnage garde
-- ses guides (Factions:Wants, en tête de ses fichiers).
--
-- Jamais de C_AddOns.LoadAddOn depuis l'addon : le client enverrait ADDON_LOADED dans
-- l'exécution de l'addon, et les gestionnaires de Blizzard qui l'écoutent (mode
-- Édition, suivi d'objectifs) seraient souillés (erreurs « GetAuraDataByIndex() […]
-- tainted by 'NextStep_Alliance' »).

local _, ns = ...
local L = ns.L

local Factions = {}
ns.Factions = Factions

local DATA_ADDONS = {
    Alliance = "NextStep_Alliance",
    Horde = "NextStep_Horde",
}

-- [faction] = true une fois les données de la faction chargées.
Factions.loaded = {}

-- Les données de cette faction servent-elles au personnage ? Oui aussi tant que sa
-- faction n'est pas connue (personnage neutre) : les deux sont alors gardées.
function Factions:Wants(faction)
    local mine = UnitFactionGroup and UnitFactionGroup("player")
    return DATA_ADDONS[mine] == nil or mine == faction
end

-- Appelé par Data.lua de chaque addon de faction, après ses fichiers de données.
function Factions:Register(faction)
    self.loaded[faction] = true
end

local function onFactionChanged(self, _, unit)
    if unit == "player" then
        self:Load()
    end
end

-- À la connexion : vérifie que les données de la faction du personnage sont là. Si la
-- faction n'est pas encore connue (personnage neutre), réessaie dès qu'elle change.
-- Envoie le message NEXTSTEP_FACTION_LOADED (faction) en cas de succès.
function Factions:Load()
    local faction = UnitFactionGroup("player")
    local addon = DATA_ADDONS[faction]
    if not addon then
        ns.Events:Register("UNIT_FACTION", self, onFactionChanged)
        return false
    end
    ns.Events:Unregister("UNIT_FACTION", self)
    self.faction = faction

    if not self.loaded[faction] then
        local reason
        if C_AddOns.GetAddOnInfo then
            reason = select(5, C_AddOns.GetAddOnInfo(addon))
        end
        ns:Print(L["Could not load %s (%s)."]:format(addon, tostring(reason or "DISABLED")))
        return false
    end
    ns.Events:SendMessage("NEXTSTEP_FACTION_LOADED", faction)
    return true
end

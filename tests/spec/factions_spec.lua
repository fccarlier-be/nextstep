local wow = require("wow")

local function trackFaction(received)
    return function(ns)
        ns.Events:RegisterMessage("NEXTSTEP_FACTION_LOADED", "test", function(_, _, faction)
            received[#received + 1] = faction
        end)
    end
end

describe("Données de faction", function()
    it("garde seulement les données Alliance pour un personnage Alliance", function()
        local received = {}
        local game = wow.boot({ faction = "Alliance", beforeInit = trackFaction(received) })
        expect(game.loaded.NextStep_Alliance and game.loaded.NextStep_Horde, "chargés par le client")
        expect(game.ns.Factions.loaded.Alliance, "les données sont enregistrées")
        expect(not game.ns.Factions.loaded.Horde, "celles de la Horde s'arrêtent aussitôt")
        expect_eq(game.ns.Factions.faction, "Alliance")
        expect_eq(received, { "Alliance" })
    end)

    it("garde seulement les données Horde pour un personnage Horde", function()
        local game = wow.boot({ faction = "Horde" })
        expect(game.ns.Factions.loaded.Horde)
        expect(not game.ns.Factions.loaded.Alliance)
    end)

    it("n'appelle jamais LoadAddOn (souillure du mode Édition et du suivi d'objectifs)", function()
        local calls = 0
        local game = wow.boot({ faction = "Alliance", beforeInit = function()
            local load = _G.C_AddOns.LoadAddOn
            _G.C_AddOns.LoadAddOn = function(...)
                calls = calls + 1
                return load(...)
            end
        end })
        expect(game.ns.Factions.loaded.Alliance)
        expect_eq(calls, 0)
    end)

    it("attend que la faction d'un personnage neutre soit connue", function()
        local received = {}
        local game = wow.boot({ faction = "Neutral", beforeInit = trackFaction(received) })
        expect(game.ns.Factions.loaded.Alliance and game.ns.Factions.loaded.Horde, "les deux sont gardées")
        expect_eq(received, {})
        game.faction = "Horde"
        game:fire("UNIT_FACTION", "target")
        expect_eq(received, {}, "seul le joueur compte")
        game:fire("UNIT_FACTION", "player")
        expect_eq(received, { "Horde" })
        expect(not game:isEventRegistered("UNIT_FACTION"), "plus besoin d'écouter")
    end)

    it("prévient si l'addon de faction est désactivé", function()
        local game = wow.boot({ faction = "Alliance", disabled = { NextStep_Alliance = true } })
        expect(not game.loaded.NextStep_Alliance)
        expect(game:chatText():find("NextStep_Alliance"), "le joueur est prévenu")
    end)
end)

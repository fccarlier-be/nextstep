local wow = require("wow")

local ADDON_FILE = "Tools/diagnostic/NextStep_Diagnostic/Diagnostic.lua"

-- Fonctions du client absentes de la simulation générale.
local function stubClient()
    _G.GetBuildInfo = function()
        return "1.60.1", "70425", "Nov 3 2026", 16001
    end
    _G.UnitRace = function()
        return "Humain", "Human"
    end
    _G.UnitClass = function()
        return "Guerrier", "WARRIOR"
    end
    _G.UnitLevel = function()
        return 1
    end
    _G.UnitHealth = function()
        return 50
    end
    _G.UIParent = CreateFrame("Frame")
    _G.time = os.time
end

local function loadDiagnostic(game)
    stubClient()
    assert(loadfile(ADDON_FILE))("NextStep_Diagnostic", {})
    game:fire("ADDON_LOADED", "NextStep_Diagnostic")
end

describe("Addon de diagnostic", function()
    it("produit un rapport sans erreur, même quand des API manquent", function()
        local game = wow.boot({ locale = "frFR" })
        loadDiagnostic(game)
        SlashCmdList.NEXTSTEPDIAG("")
        local report = NextStepDiagDB.reports.general
        expect(report, "rapport enregistré")
        expect(#report.sections >= 8, "toutes les sections : " .. #report.sections)
        expect_eq(report.client.interface, 16001)
        expect_eq(#game.errors, 0, "aucune erreur remontée au jeu")
        expect(game:chatText():find("/reload", 1, true), "explique comment enregistrer")
    end)

    it("vérifie les formats d'image, les images de NextStep et les polices (/nsdiag media)", function()
        local game = wow.boot({ locale = "frFR" })
        loadDiagnostic(game)
        local later
        _G.C_Timer = { After = function(_, fn) later = fn end }
        SlashCmdList.NEXTSTEPDIAG("media")
        local report = NextStepDiagDB.reports.media
        expect(report, "rapport médias enregistré")
        local names = {}
        for _, s in ipairs(report.sections) do
            names[#names + 1] = s.name
        end
        local text = table.concat(names, " | ")
        expect(text:find("échantillons de formats", 1, true), text)
        expect(text:find("Images de NextStep", 1, true), text)
        expect(text:find("Polices", 1, true), text)
        expect(later, "seconde vérification programmée")
        later()
        expect(#NextStepDiagDB.reports.media.sections == #names + 1, "état après chargement ajouté")
        expect(game:chatText():find("capture", 1, true), "demande la capture")
        expect_eq(#game.errors, 0)
    end)

    it("refuse de tourner en combat et arme la capture", function()
        local game = wow.boot()
        loadDiagnostic(game)
        game.inCombat = true
        SlashCmdList.NEXTSTEPDIAG("")
        expect(not (NextStepDiagDB and NextStepDiagDB.reports), "rien en combat")
        SlashCmdList.NEXTSTEPDIAG("combat")
        expect(game:chatText():find("capture armée", 1, true))
    end)

    it("capture la liste d'un maître à son ouverture", function()
        local game = wow.boot({ locale = "frFR" })
        loadDiagnostic(game)
        _G.GetNumTrainerServices = function()
            return 2
        end
        _G.GetTrainerServiceInfo = function(index)
            return "Sort " .. index, "Rang 1", "available"
        end
        _G.GetTrainerServiceCost = function()
            return 100
        end
        _G.GetTrainerServiceLevelReq = function()
            return 4
        end
        game:fire("TRAINER_SHOW")
        local report = NextStepDiagDB.reports.trainer
        expect(report, "liste du maître enregistrée")
        local text = ""
        for _, r in ipairs(report.sections[1].results) do
            text = text .. tostring(r.value) .. "\n"
        end
        expect(text:find("Sort 2 (Rang 1) [available] coût=100 niveau=4", 1, true), text)
        expect_eq(#game.errors, 0, "aucune erreur remontée au jeu")
    end)

    it("garde les derniers butins, même quand les API manquent", function()
        local game = wow.boot({ locale = "frFR" })
        loadDiagnostic(game)
        for _ = 1, 8 do
            game:fire("LOOT_OPENED")
        end
        local report = NextStepDiagDB.reports.loot
        expect(report, "butin enregistré")
        expect(#report.sections <= 6, "au plus 6 butins : " .. #report.sections)
        expect_eq(#game.errors, 0, "aucune erreur remontée au jeu")
    end)

    it("relève la carte des vols, le vol pris et l'atterrissage", function()
        local game = wow.boot({ locale = "frFR" })
        local onTaxi = false
        _G.GetTime, _G.date = os.clock, os.date
        _G.TakeTaxiNode = function() end
        _G.UnitOnTaxi = function() return onTaxi end
        _G.GetTaxiMapID = function() return 1415 end
        _G.TaxiNodeName = function() return "Hurlevent, Elwynn" end
        _G.C_TaxiMap = { GetAllTaxiNodes = function()
            return { { nodeID = 2, slotIndex = 3, state = 1, name = "Hurlevent, Elwynn" } }
        end }
        loadDiagnostic(game)
        game:fire("TAXIMAP_OPENED")
        game:fire("UI_INFO_MESSAGE", 57, "Nouveau trajet de vol découvert !")
        TakeTaxiNode(3)
        onTaxi = true
        game:fire("PLAYER_CONTROL_GAINED")
        onTaxi = false
        game:fire("PLAYER_CONTROL_GAINED")
        local report = NextStepDiagDB.reports.taxi
        expect(report, "vols enregistrés")
        local text = ""
        for _, sec in ipairs(report.sections) do
            text = text .. sec.name .. "\n"
            for _, r in ipairs(sec.results) do
                text = text .. r.id .. " = " .. tostring(r.value) .. "\n"
            end
        end
        expect(text:find("emplacement 3, état 1, Hurlevent, Elwynn", 1, true), text)
        expect(text:find("Nouveau trajet", 1, true), text)
        expect(text:find("TaxiNodeName = Hurlevent", 1, true), text)
        expect_eq(#report.sections, 4, "carte, message, vol, un seul atterrissage")
        expect_eq(#game.errors, 0, "aucune erreur remontée au jeu")
        _G.TakeTaxiNode, _G.UnitOnTaxi, _G.GetTaxiMapID, _G.TaxiNodeName, _G.C_TaxiMap = nil, nil, nil, nil, nil
        _G.GetTime, _G.date = nil, nil
    end)

    it("convertit les sauvegardes en rapport Markdown", function()
        local game = wow.boot({ locale = "frFR" })
        loadDiagnostic(game)
        SlashCmdList.NEXTSTEPDIAG("")
        game:fire("LOOT_OPENED")
        -- Sauvegarde telle que le jeu l'écrirait, puis conversion.
        local saved = os.tmpname()
        local out = os.tmpname()
        local function serialize(value, indent)
            if type(value) == "table" then
                local parts = {}
                for k, v in pairs(value) do
                    parts[#parts + 1] = ("%s[%s] = %s,"):format(indent .. "\t",
                        type(k) == "string" and ("%q"):format(k) or tostring(k), serialize(v, indent .. "\t"))
                end
                return "{\n" .. table.concat(parts, "\n") .. "\n" .. indent .. "}"
            elseif type(value) == "string" then
                return ("%q"):format(value)
            end
            return tostring(value)
        end
        local file = assert(io.open(saved, "wb"))
        file:write("NextStepDiagDB = " .. serialize(NextStepDiagDB, "") .. "\n")
        file:close()

        local previous = _G.arg
        _G.arg = { saved, out }
        local ok, err = pcall(dofile, "Tools/diagnostic/report.lua")
        _G.arg = previous
        expect(ok, tostring(err))
        local markdown = assert(io.open(out, "rb")):read("*a")
        os.remove(saved)
        os.remove(out)
        expect(markdown:find("# Rapport de diagnostic", 1, true))
        expect(markdown:find("C_QuestLog.IsOnQuest", 1, true), "les API vérifiées sont listées")
        expect(markdown:find("Derniers butins et récoltes", 1, true), "les butins capturés sont inclus")
    end)
end)

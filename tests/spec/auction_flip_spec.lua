local wow = require("wow")

-- Rachats à l'hôtel des ventes (Modules/Auction/Flip.lua, FlipWindow.lua).

local DAY = 86400

-- Entrée d'Auctionator : prix habituel `usual` du jour 90 au jour 99 (jours en
-- clés texte, comme dans le jeu), puis `broken` le jour `last` (100 par défaut).
local function entry(usual, broken, last, avail)
    local e = { m = broken, h = {}, l = {}, a = {} }
    for day = 90, 99 do
        e.h[tostring(day)] = usual
        e.a[tostring(day)] = avail or 20
    end
    last = last or 100
    e.h[tostring(last)] = broken
    e.a[tostring(last)] = 40
    return e
end

-- Annonces d'un dumping par trois vendeurs, puis le prix habituel.
local function dump(whole)
    return {
        { unit = 3200, qty = 10, owners = { "Bravo" }, whole = whole },
        { unit = 3000, qty = 5, owners = { "Alpha" }, whole = whole },
        { unit = 3500, qty = 4, owners = { "Charlie" }, whole = whole },
        { unit = 9600, qty = 2, owners = { "Delta" }, whole = whole },
        { unit = 12000, qty = 1, owners = { "Echo" }, whole = whole },
    }
end

local STATS = { reference = 10000, current = 3000, presence = 1, depth = 20, days = 11 }

local function boot(world)
    local game = wow.boot({
        locale = world.locale,
        player = { money = world.money or 1000000 },
        beforeInit = function()
            world.queries, world.bought, world.opened = {}, {}, {}
            if world.db then
                _G.Auctionator = {
                    Constants = { SCAN_DAY_0 = os.time() - 100 * DAY - 3600 },
                    Database = { db = world.db },
                }
            end
            local function buy(name)
                return function(...)
                    world.bought[#world.bought + 1] = { name, ... }
                end
            end
            _G.C_AuctionHouse = {
                MakeItemKey = function(itemID) return { itemID = itemID } end,
                IsThrottledMessageSystemReady = function() return not world.throttled end,
                SendSearchQuery = function(itemKey) world.queries[#world.queries + 1] = itemKey.itemID end,
                GetNumCommoditySearchResults = function(itemID) return #(world.listings[itemID] or {}) end,
                GetCommoditySearchResultInfo = function(itemID, index) return world.listings[itemID][index] end,
                GetNumItemSearchResults = function(itemKey) return #(world.listings[itemKey.itemID] or {}) end,
                GetItemSearchResultInfo = function(itemKey, index) return world.listings[itemKey.itemID][index] end,
                StartCommoditiesPurchase = buy("StartCommoditiesPurchase"),
                ConfirmCommoditiesPurchase = buy("ConfirmCommoditiesPurchase"),
                PlaceBid = buy("PlaceBid"),
            }
            _G.AuctionHouseFrame = {
                SelectBrowseResult = function(_, result) world.opened[#world.opened + 1] = result.itemKey.itemID end,
            }
        end,
    })
    return game, game.ns.Modules:Get("AuctionFlip")
end

describe("Rachats à l'hôtel des ventes : historique", function()
    it("tire le prix habituel des jours d'avant le prix cassé", function()
        local game, flip = boot({})
        local e = entry(10000, 3000)
        e.h["95"], e.l["95"] = 12000, 8000  -- le plus bas du jour compte
        local stats = flip.Stats(e, 100)
        expect_eq(stats.reference, 10000)
        expect_eq(stats.current, 3000)
        expect_eq(stats.lastDay, 100)
        expect_eq(stats.days, 11)
        expect_eq(stats.presence, 1)
        expect_eq(stats.depth, 20)
        expect_eq(flip.Stats({ m = 1, h = { ["99"] = 5, ["100"] = 1 } }, 100), nil, "trop peu de jours")
        expect_eq(#game.errors, 0)
    end)

    it("ne garde que les objets chers au prix cassé, vus récemment", function()
        local _, flip = boot({})
        local db = {
            ["111"] = entry(10000, 3000),            -- candidat
            ["222"] = entry(1000, 300),              -- prix habituel trop bas
            ["333"] = entry(10000, 9000),            -- pas de chute
            ["gr:444:5"] = entry(10000, 3000),       -- équipement à suffixe : ignoré
            ["555"] = entry(10000, 3000, 96),        -- dernier prix trop ancien (ci-dessous)
            ["666"] = entry(20000, 5000),            -- candidat plus prometteur
            version = 2,
        }
        for day = 97, 99 do
            db["555"].h[tostring(day)] = nil
        end
        local list = flip.Candidates(db, 100, { minPrice = 5000, drop = 35 })
        expect_eq(#list, 2)
        expect_eq(list[1].itemID, 666)
        expect_eq(list[2].itemID, 111)
    end)
end)

describe("Rachats à l'hôtel des ventes : analyse", function()
    it("rachète tout sous le prix cible et sous-cote l'annonce suivante", function()
        local _, flip = boot({})
        local r = flip.Analyze(dump(), STATS, { money = 1000000, margin = 0.15, depositUnit = 0 })
        -- Revente plafonnée à l'annonce de Delta (9 600) moins une pièce.
        expect_eq(r.resale, 9599)
        expect_eq(r.target, 7929)
        expect_eq(r.units, 19)
        expect_eq(r.cost, 61000)
        expect_eq(r.revenue, 173261, "19 x 9 599 x 95 %")
        expect_eq(r.profit, 112261)
        expect_eq(r.wall.unit, 9600)
        expect_eq(#r.sellers, 3)
        expect_eq(r.sellers[1].name, "Bravo")
        expect_eq(r.sellers[1].qty, 10)
        expect_eq(r.sellers[1].cost, 32000)
        expect(r.known and r.mass, "trois vendeurs de masse")
        expect_eq(r.buy, "full")
        expect_eq(r.buyProfit, r.profit)
    end)

    it("compte la commission et le dépôt dans le bénéfice", function()
        local _, flip = boot({})
        local r = flip.Analyze(dump(), STATS, { money = 1000000, margin = 0.15, depositUnit = 100,
            deposit = function(n) return n * 100 end })
        expect_eq(r.deposit, r.units * 100)
        expect_eq(r.profit, r.revenue - r.cost - r.deposit)
        expect(r.target < 7929, "le dépôt baisse le prix cible")
    end)

    it("rachète en partie quand l'argent manque, les moins chères d'abord", function()
        local _, flip = boot({})
        local r = flip.Analyze(dump(), STATS, { money = 40000, margin = 0.15, depositUnit = 0 })
        expect_eq(r.buy, "partial")
        expect_eq(r.buyUnits, 12, "5 d'Alpha, puis 7 des 10 de Bravo")
        expect_eq(r.buyCost, 37400)
        expect_eq(r.buyProfit, 72028)
        -- Lots entiers (équipement) : celui de Bravo ne se coupe pas.
        r = flip.Analyze(dump(true), STATS, { money = 40000, margin = 0.15, depositUnit = 0 })
        expect_eq(r.buyUnits, 5)
        expect_eq(r.buyProfit, 30595)
        r = flip.Analyze(dump(), STATS, { money = 0, margin = 0.15, depositUnit = 0 })
        expect_eq(r.buy, "none")
        expect_eq(r.buyProfit, 0)
    end)

    it("ne propose rien sans annonce sous le prix cible, et signale les vendeurs inconnus", function()
        local _, flip = boot({})
        expect_eq(flip.Analyze({ { unit = 9000, qty = 5, owners = { "Alpha" } } }, STATS, { money = 1e6 }), nil)
        local r = flip.Analyze({ { unit = 3000, qty = 5, owners = {} } }, STATS, { money = 1e6 })
        expect(not r.known and not r.mass, "vendeurs inconnus")
        expect_eq(r.sellers[1].name, "?")
    end)

    it("estime la liquidité d'après la présence et le volume habituel", function()
        local _, flip = boot({})
        expect_eq({ flip.Liquidity({ presence = 1, depth = 20 }, 10) }, { 100, "good" })
        expect_eq({ flip.Liquidity({ presence = 0.5, depth = 0 }, 10) }, { 25, "poor" })
        expect_eq({ flip.Liquidity({ presence = 0.8, depth = 5 }, 10) }, { 60, "good" })
        expect_eq({ flip.Liquidity({ presence = 0.6, depth = 2 }, 10) }, { 36, "fair" })
    end)
end)

describe("Rachats à l'hôtel des ventes : à l'hôtel des ventes", function()
    local function world()
        return {
            db = { ["111"] = entry(10000, 3000), ["222"] = entry(30000, 9000) },
            listings = {
                [111] = {
                    { unitPrice = 3000, quantity = 5, owners = { "Alpha" } },
                    { unitPrice = 3200, quantity = 12, numOwnerItems = 2, owners = { "player", "Bravo" } },
                    { unitPrice = 9600, quantity = 2, owners = { "Delta" } },
                },
                [222] = {
                    { buyoutAmount = 9000, quantity = 1, owners = { "Zulu" } },
                    { buyoutAmount = 9500, quantity = 1, owners = { "Mine" }, containsOwnerItem = true },
                },
            },
        }
    end

    local function find(flip, itemID)
        for index, found in ipairs(flip.results) do
            if found.itemID == itemID then
                return found, index
            end
        end
    end

    it("vérifie chaque candidat en direct et classe les occasions, sans jamais acheter", function()
        local w = world()
        local game, flip = boot(w)
        game:fire("AUCTION_HOUSE_SHOW")
        expect(flip.window, "fenêtre ouverte avec l'hôtel des ventes")
        game:runScript(flip.window.analyze, "OnClick")
        expect_eq(w.queries, { 222 }, "le plus prometteur d'abord")
        game:fire("ITEM_SEARCH_RESULTS_UPDATED", { itemID = 222 })
        expect_eq(w.queries, { 222, 111 })
        game:fire("COMMODITY_SEARCH_RESULTS_UPDATED", 999)  -- un autre objet : ignoré
        game:fire("COMMODITY_SEARCH_RESULTS_UPDATED", 111)
        expect(not flip:Busy(), "analyse finie")
        expect_eq(#flip.results, 2)
        expect_eq(flip.results[1].itemID, 111, "le plus gros bénéfice d'abord")
        expect_eq(find(flip, 222).result.units, 1, "l'annonce du joueur est laissée")
        local second = find(flip, 111).result
        expect_eq(second.units, 15, "5 d'Alpha et 10 de Bravo (sans les 2 du joueur)")
        expect(second.commodity, "matériau")
        expect_eq(second.sellers[1].name, "Bravo", "« player » retiré des vendeurs")
        expect(flip.window.rows[1].name.text, "ligne affichée")
        expect(flip.window.purse.text:find("Your money", 1, true), flip.window.purse.text)
        expect(flip.window.status.text:find("2 opportunities", 1, true), flip.window.status.text)
        expect_eq(w.bought, {}, "aucun achat")
        expect_eq(#game.errors, 0)
    end)

    it("suit l'argent du joueur et la réserve", function()
        local w = world()
        w.money = 40000
        local game, flip = boot(w)
        game:fire("AUCTION_HOUSE_SHOW")
        flip:Start()
        game:fire("ITEM_SEARCH_RESULTS_UPDATED", { itemID = 222 })
        game:fire("COMMODITY_SEARCH_RESULTS_UPDATED", 111)
        local commodity = find(flip, 111).result
        expect_eq(commodity.buy, "partial")
        game.player.money = 1000000
        game:fire("PLAYER_MONEY")
        expect_eq(commodity.buy, "full")
        flip.db.reserve = 100  -- 100 po gardées : rien n'est utilisable
        game:fire("PLAYER_MONEY")
        expect_eq(commodity.buy, "none")
        expect(flip.window.purse.text:find("usable", 1, true), flip.window.purse.text)
    end)

    it("ouvre l'objet d'un clic et dit quoi acheter, sans acheter", function()
        local w = world()
        local game, flip = boot(w)
        game:fire("AUCTION_HOUSE_SHOW")
        flip:Start()
        game:fire("ITEM_SEARCH_RESULTS_UPDATED", { itemID = 222 })
        game:fire("COMMODITY_SEARCH_RESULTS_UPDATED", 111)
        local _, index = find(flip, 111)
        local row = flip.window.rows[index]
        game:runScript(row, "OnClick")
        expect_eq(w.opened, { 111 })
        expect(game:chatText():find("buy 15 units", 1, true), game:chatText())
        expect_eq(w.bought, {})
    end)

    it("attend que l'hôtel des ventes accepte la recherche, et passe un objet sans réponse", function()
        local w = world()
        w.throttled = true
        local timers = {}
        local game, flip = boot(w)
        _G.C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
        game:fire("AUCTION_HOUSE_SHOW")
        flip:Start()
        expect_eq(w.queries, {}, "hôtel des ventes occupé")
        w.throttled = false
        game:fire("AUCTION_HOUSE_THROTTLED_SYSTEM_READY")
        expect_eq(w.queries, { 222 })
        timers[#timers]()  -- pas de réponse à temps
        expect_eq(w.queries, { 222, 111 })
        game:fire("AUCTION_HOUSE_CLOSED")
        expect(not flip:Busy(), "fermer l'hôtel des ventes arrête l'analyse")
    end)

    it("fait le bilan de chaque objet vérifié, aussi par /ns hv", function()
        local w = world()
        w.db["333"] = entry(50000, 10000)       -- le plus prometteur : pas de réponse
        w.db["444"] = entry(10000, 3000)        -- aucune annonce
        w.listings[444] = {}
        local timers = {}
        local game, flip = boot(w)
        _G.C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
        game:fire("AUCTION_HOUSE_SHOW")
        SlashCmdList.NEXTSTEP("hv")
        expect(game:chatText():find("No analysis yet", 1, true), game:chatText())
        flip:Start()
        expect_eq(w.queries, { 333 })
        timers[1]()
        game:fire("ITEM_SEARCH_RESULTS_UPDATED", { itemID = 222 })
        game:fire("COMMODITY_SEARCH_RESULTS_UPDATED", w.queries[3])
        game:fire("COMMODITY_SEARCH_RESULTS_UPDATED", w.queries[4])
        expect(not flip:Busy(), "analyse finie")
        local counts = flip:LogCounts()
        expect_eq(counts, { total = 4, found = 2, nothing = 0, empty = 1, timeout = 1 })
        expect(flip.window.status.text:find("4 items checked", 1, true), flip.window.status.text)
        SlashCmdList.NEXTSTEP("hv")
        local text = game:chatText()
        expect(text:find("Last analysis (4 items)", 1, true), text)
        expect(text:find("no answer", 1, true) and text:find("no listing", 1, true), text)
        expect_eq(#game.errors, 0)
    end)

    it("montre les annonces quand l'hôtel des ventes ne nomme pas les vendeurs", function()
        local _, flip = boot({})
        local listings = dump()
        for _, l in ipairs(listings) do
            l.owners = {}
        end
        local r = flip.Analyze(listings, STATS, { money = 1e6 })
        local opportunity = { itemID = 111, stats = STATS, result = r }
        expect(flip.Sellers(opportunity):find("3 listings", 1, true), flip.Sellers(opportunity))
        local found = false
        for _, line in ipairs(flip.Details(opportunity)) do
            if line[1] == "10 u." then
                found = true
            end
        end
        expect(found, "lot de 10 dans l'infobulle")
        expect_eq(flip.Short(128985), "12 g 89 s")
        expect_eq(flip.Short(120000), "12 g")
        expect_eq(flip.Short(8503), "85 s 3 c")
        expect_eq(flip.Short(7), "7 c")
    end)

    it("attend tant que le jeu affiche les annonces d'un objet, pour ne pas vider sa liste", function()
        local w = world()
        local timers = {}
        local game, flip = boot(w)
        _G.C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
        local shown = true
        AuctionHouseFrame.ItemBuyFrame = { IsShown = function() return shown end }
        game:fire("AUCTION_HOUSE_SHOW")
        flip:Start()
        expect_eq(w.queries, {}, "aucune recherche pendant que le jeu montre un objet")
        expect(flip.window.status.text:find("Paused", 1, true), flip.window.status.text)
        timers[#timers]()
        expect_eq(w.queries, {}, "toujours en pause")
        shown = false
        timers[#timers]()
        expect_eq(w.queries, { 222 }, "reprise au retour à la liste")
        expect(flip.window.status.text:find("Checking 1 of 2", 1, true), flip.window.status.text)
        expect_eq(#game.errors, 0)
    end)

    it("explique l'absence d'historique d'Auctionator", function()
        local game, flip = boot({ listings = {} })
        game:fire("AUCTION_HOUSE_SHOW")
        game:runScript(flip.window.analyze, "OnClick")
        expect(flip.window.status.text:find("Auctionator", 1, true), flip.window.status.text)
    end)

    it("se désactive dans les options", function()
        local w = world()
        local game, flip = boot(w)
        expect(flip.enabled, "activé par défaut")
        game.ns.Modules:SetEnabled("AuctionFlip", false)
        game:fire("AUCTION_HOUSE_SHOW")
        expect(not flip.open, "plus rien à l'hôtel des ventes")
        expect_eq(flip:Start(), false)
        game.ns.Modules:SetEnabled("AuctionFlip", true)
        game:fire("AUCTION_HOUSE_SHOW")
        expect(flip.open, "réactivé")
    end)

    it("est traduit en français", function()
        local game, flip = boot({ locale = "frFR", db = {}, listings = {} })
        expect_eq(flip.title, "Rachats à l'hôtel des ventes")
        game:fire("AUCTION_HOUSE_SHOW")
        expect(flip.window.status.text:find("Analyser", 1, true), flip.window.status.text)
    end)
end)

-- Rachats à l'hôtel des ventes (docs/DESIGN.md, « Rachats à l'hôtel des ventes ») :
-- repère les objets habituellement chers dont le prix vient d'être cassé par quelques
-- vendeurs, calcule ce que coûterait le rachat de tout ce qui est sous un prix cible
-- et ce que rapporterait la remise en vente. L'addon n'achète jamais : le joueur
-- ouvre chaque objet d'un clic et achète lui-même avec l'interface du jeu.
--
-- Deux étapes, sans scan complet de l'hôtel des ventes :
--   1. Candidats, d'après l'historique d'Auctionator (Auctionator.Database.db, son
--      tableau interne : par objet, m = dernier prix le plus bas vu, et par jour
--      l = le plus bas, h = le plus haut des prix les plus bas, a = unités en vente).
--      Un candidat a un prix habituel (médiane des jours précédents) d'au moins
--      minPrice, et son dernier prix est tombé d'au moins drop %.
--   2. Vérification en direct, quand le joueur clique « Analyser » à l'hôtel des
--      ventes : une recherche par candidat (C_AuctionHouse.SendSearchQuery, la même
--      que fait le jeu en cliquant un objet) donne les annonces, leurs prix et
--      leurs vendeurs.
--
-- Crafter's Journal lit le même historique d'Auctionator ; ses propres relevés ne
-- couvrent que les objets de métier et ne connaissent pas les vendeurs (le scan
-- complet du client ne les donne pas) : ils n'apportent rien de plus ici.
--
-- Bénéfice = unités x revente x (1 - 5 %) - coût du rachat - dépôt. Le dépôt est
-- rendu si l'objet se vend ; il est compté comme perdu une fois, par prudence.
--
-- [À vérifier] sur Forever : le tableau interne d'Auctionator (version 358) ; les
-- noms des vendeurs dans les résultats de recherche (owners) ; l'indice de durée de
-- C_AuctionHouse.CalculateCommodityDeposit (3 = 24 h) ; AuctionHouseFrame:
-- SelectBrowseResult pour ouvrir un objet.

local _, ns = ...
local L = ns.L

local Flip = ns.Modules:New("AuctionFlip", {
    title = L["Auction house flips"],
    description = L["At the auction house, finds usually expensive items whose price was just broken by a few "
        .. "sellers, using Auctionator's price history, and shows the cost of buying them out, the resale "
        .. "price and the profit. You always buy yourself: the addon never buys anything."],
    defaults = {
        minPrice = 5000,  -- prix habituel minimum, en pièces de cuivre (50 pa)
        drop = 35,        -- baisse minimale du dernier prix, en %
        margin = 15,      -- marge minimale sur chaque unité rachetée, en %
        reserve = 0,      -- or gardé sur soi, en pièces d'or
    },
})

Flip.COMMISSION = 0.05    -- commission de l'hôtel des ventes de faction
Flip.DEPOSIT_RATE = 0.05  -- dépôt : 5 % du prix chez le marchand par tranche de 2 h
Flip.HOURS = 24           -- durée de remise en vente prise en compte
Flip.MIN_DEPOSIT = 100    -- dépôt minimum par annonce (1 pa)
Flip.MIN_DAYS = 5         -- jours d'historique au moins pour avoir un prix habituel
Flip.WINDOW = 14          -- jours d'historique pris en compte
Flip.FRESH_DAYS = 2       -- dernier prix vu il y a au plus tant de jours
Flip.MAX_SEARCH = 40      -- candidats vérifiés en direct par analyse
Flip.MASS_SELLERS = 3     -- « quelques vendeurs » : au plus tant
Flip.SEARCH_TIMEOUT = 5   -- secondes d'attente d'une réponse de l'hôtel des ventes
Flip.DAY_ZERO = 1577836800 -- jour 0 d'Auctionator si sa constante manque (1-1-2020)

local function now()
    return time and time() or os.time()
end

---------------------------------------------------------------------------
-- Historique d'Auctionator
---------------------------------------------------------------------------

-- Tableau des prix d'Auctionator pour ce royaume, ou nil (absent, autre format).
function Flip.AuctionatorDB()
    local db = type(Auctionator) == "table" and type(Auctionator.Database) == "table" and Auctionator.Database.db
    if type(db) == "table" then
        return db
    end
end

-- Jour courant dans le décompte d'Auctionator.
function Flip.Today()
    local constants = type(Auctionator) == "table" and Auctionator.Constants
    local zero = type(constants) == "table" and tonumber(constants.SCAN_DAY_0) or Flip.DAY_ZERO
    return math.floor((now() - zero) / 86400)
end

local function median(list)
    local n = #list
    if n == 0 then
        return nil
    end
    table.sort(list)
    if n % 2 == 1 then
        return list[(n + 1) / 2]
    end
    return math.floor((list[n / 2] + list[n / 2 + 1]) / 2)
end

-- Statistiques d'un objet d'après une entrée d'Auctionator { m, l = {}, h = {}, a = {} }
-- (jours en clés texte ou nombre), ou nil si l'historique est trop court :
--   reference : prix habituel, médiane des prix les plus bas des jours précédant le
--               dernier jour vu (le prix cassé n'y entre pas)
--   current   : dernier prix le plus bas vu ; lastDay : son jour ; days : jours vus
--   presence  : part des jours de la fenêtre où l'objet était en vente (0 à 1)
--   depth     : unités en vente un jour habituel (médiane)
function Flip.Stats(entry, today)
    if type(entry) ~= "table" or type(entry.h) ~= "table" then
        return nil
    end
    local low, avail = entry.l or {}, entry.a or {}
    local days = {}
    for day, price in pairs(entry.h) do
        local d, p = tonumber(day), tonumber(low[day]) or tonumber(price)
        if d and p and p > 0 and d > today - Flip.WINDOW and d <= today then
            days[#days + 1] = { day = d, price = p, avail = tonumber(avail[day]) }
        end
    end
    if #days < Flip.MIN_DAYS then
        return nil
    end
    table.sort(days, function(a, b) return a.day < b.day end)
    local last = days[#days]
    local before, units = {}, {}
    for index, d in ipairs(days) do
        if index < #days then
            before[#before + 1] = d.price
        end
        if d.avail then
            units[#units + 1] = d.avail
        end
    end
    local first = days[1].day
    local span = math.min(Flip.WINDOW, today - first + 1)
    local current = tonumber(entry.m)
    if not current or current <= 0 then
        current = last.price
    end
    return {
        reference = median(before),
        current = current,
        lastDay = last.day,
        lastAvail = last.avail,
        days = #days,
        span = span,
        presence = math.min(1, #days / math.max(1, span)),
        depth = median(units) or 0,
    }
end

-- Candidats d'après l'historique : { itemID, stats, potential }, du plus prometteur au
-- moins prometteur. settings : { minPrice, drop (en %) }.
function Flip.Candidates(db, today, settings)
    local list = {}
    if type(db) ~= "table" then
        return list
    end
    local ceiling = 1 - (settings.drop or 35) / 100
    for key, entry in pairs(db) do
        local itemID = type(key) == "string" and tonumber(key:match("^(%d+)$")) or (type(key) == "number" and key)
        if itemID then
            local stats = Flip.Stats(entry, today)
            if stats and stats.reference and stats.reference >= (settings.minPrice or 0)
                and today - stats.lastDay <= Flip.FRESH_DAYS
                and stats.current <= stats.reference * ceiling then
                local gain = stats.reference * (1 - Flip.COMMISSION) - stats.current
                list[#list + 1] = { itemID = itemID, stats = stats,
                    potential = gain * math.max(1, math.min(stats.lastAvail or 1, stats.depth * 2 + 1)) }
            end
        end
    end
    table.sort(list, function(a, b)
        if a.potential ~= b.potential then
            return a.potential > b.potential
        end
        return a.itemID < b.itemID
    end)
    return list
end

---------------------------------------------------------------------------
-- Analyse d'un objet
---------------------------------------------------------------------------

local LIQUIDITY = { { 60, "good" }, { 30, "fair" }, { 0, "poor" } }

-- Indice de liquidité (0 à 100) : l'objet est-il en vente presque tous les jours
-- (presence), et le marché absorbe-t-il les unités remises en vente (depth, unités
-- en vente un jour habituel, comparé aux unités rachetées) ? Auctionator ne relève
-- pas les ventes : c'est une estimation.
function Flip.Liquidity(stats, units)
    local depthRatio = math.min(1, (stats.depth or 0) / math.max(1, units or 1))
    local score = math.floor(100 * (stats.presence or 0) * (0.5 + 0.5 * depthRatio) + 0.5)
    for _, level in ipairs(LIQUIDITY) do
        if score >= level[1] then
            return score, level[2]
        end
    end
end

local UNKNOWN = "?"

local function sellerKey(owners)
    if type(owners) ~= "table" or #owners == 0 then
        return UNKNOWN
    end
    return table.concat(owners, ", ")
end

-- Achat avec l'argent disponible : les annonces les moins chères d'abord, en entier
-- pour les objets qui ne se vendent pas à l'unité. Renvoie unités, coût, dépôt.
local function affordable(lots, budget, depositUnit)
    local units, cost = 0, 0
    for _, lot in ipairs(lots) do
        local each = lot.unit + depositUnit
        local room = budget - cost - units * depositUnit
        local take = lot.qty
        if lot.unit * lot.qty + depositUnit * lot.qty > room then
            take = lot.whole and 0 or math.max(0, math.floor(room / math.max(1, each)))
        end
        if take > 0 then
            units = units + take
            cost = cost + lot.unit * take
        end
        if take < lot.qty then
            break
        end
    end
    return units, cost
end

-- Analyse les annonces en cours d'un objet.
--   listings : { { unit = prix à l'unité, qty, owners = { noms }, whole = vrai si le
--              lot s'achète en entier } } (sans les annonces du joueur)
--   stats    : Flip.Stats ; opts : { money, margin (0 à 1), depositUnit, deposit(n) }
-- Renvoie nil s'il n'y a rien à racheter avec la marge voulue, sinon :
--   target, resale, units, cost, deposit, revenue, profit, lots (rachetés), sellers
--   ({ name, qty, cost }, du plus gros au plus petit), known (vendeurs connus),
--   mass (au plus MASS_SELLERS vendeurs), wall (première annonce gardée), buy
--   ("full", "partial" ou "none"), buyUnits, buyCost, buyProfit, liquidity, level.
function Flip.Analyze(listings, stats, opts)
    if not (stats and stats.reference and stats.reference > 0) then
        return nil
    end
    local sorted = {}
    for _, l in ipairs(listings or {}) do
        if l.unit and l.unit > 0 and l.qty and l.qty > 0 then
            sorted[#sorted + 1] = l
        end
    end
    table.sort(sorted, function(a, b) return a.unit < b.unit end)
    local margin, depositUnit = opts.margin or 0.15, opts.depositUnit or 0
    local keep = 1 - Flip.COMMISSION

    -- Le prix de revente ne peut pas dépasser la première annonce qui reste : on la
    -- sous-cote d'une pièce. Cela baisse le prix cible, qui peut laisser une autre
    -- annonce : on recommence jusqu'à ce que rien ne bouge.
    local resale, target, wall = stats.reference, 0, nil
    for _ = 1, 20 do
        target = math.floor((resale * keep - depositUnit) / (1 + margin))
        wall = nil
        for _, l in ipairs(sorted) do
            if l.unit > target then
                wall = l
                break
            end
        end
        local capped = wall and math.min(stats.reference, wall.unit - 1) or stats.reference
        if capped >= resale then
            break
        end
        resale = capped
    end
    if target <= 0 then
        return nil
    end

    local lots, units, cost = {}, 0, 0
    local bySeller, known = {}, true
    for _, l in ipairs(sorted) do
        if l.unit > target then
            break
        end
        lots[#lots + 1] = l
        units = units + l.qty
        cost = cost + l.unit * l.qty
        local key = sellerKey(l.owners)
        if key == UNKNOWN then
            known = false
        end
        local seller = bySeller[key]
        if not seller then
            seller = { name = key, qty = 0, cost = 0 }
            bySeller[key] = seller
        end
        seller.qty = seller.qty + l.qty
        seller.cost = seller.cost + l.unit * l.qty
    end
    if units == 0 then
        return nil
    end
    local sellers = {}
    for _, seller in pairs(bySeller) do
        sellers[#sellers + 1] = seller
    end
    table.sort(sellers, function(a, b)
        if a.qty ~= b.qty then
            return a.qty > b.qty
        end
        return a.name < b.name
    end)

    local function depositFor(n)
        if opts.deposit then
            return opts.deposit(n)
        end
        return depositUnit * n
    end
    local function profitFor(n, paid)
        return math.floor(n * resale * keep) - paid - depositFor(n)
    end

    local result = {
        target = target, resale = resale, units = units, cost = cost, lots = lots,
        deposit = depositFor(units), revenue = math.floor(units * resale * keep),
        profit = profitFor(units, cost), sellers = sellers, known = known,
        mass = known and #sellers <= Flip.MASS_SELLERS, wall = wall,
    }
    local budget = math.max(0, opts.money or 0)
    if cost + result.deposit <= budget then
        result.buy, result.buyUnits, result.buyCost = "full", units, cost
    else
        local n, paid = affordable(lots, budget, depositUnit)
        result.buy = n > 0 and "partial" or "none"
        result.buyUnits, result.buyCost = n, paid
    end
    result.buyProfit = result.buyUnits > 0 and profitFor(result.buyUnits, result.buyCost) or 0
    result.liquidity, result.level = Flip.Liquidity(stats, units)
    return result
end

-- Classe les occasions : d'abord celles qu'on peut se payer, par bénéfice atteignable.
function Flip.Rank(list)
    table.sort(list, function(a, b)
        local ra, rb = a.result, b.result
        if (ra.buyUnits > 0) ~= (rb.buyUnits > 0) then
            return ra.buyUnits > 0
        end
        if ra.buyProfit ~= rb.buyProfit then
            return ra.buyProfit > rb.buyProfit
        end
        return ra.profit > rb.profit
    end)
    return list
end

---------------------------------------------------------------------------
-- Argent, dépôt
---------------------------------------------------------------------------

-- Argent utilisable : ce que le joueur a sur lui, moins la réserve choisie.
function Flip:Budget()
    local money = GetMoney and GetMoney() or 0
    return math.max(0, money - (self.db.reserve or 0) * 10000), money
end

local function vendorPrice(itemID)
    local info = C_Item and C_Item.GetItemInfo
    local price = info and select(11, info(itemID))
    return tonumber(price) or 0
end

-- Dépôt de remise en vente de n unités (24 h) : celui du jeu si possible, sinon la
-- règle de l'hôtel des ventes de faction (5 % du prix marchand par tranche de 2 h).
function Flip.Deposit(itemID, n, commodity)
    local AH = C_AuctionHouse
    if commodity and AH and AH.CalculateCommodityDeposit then
        local ok, value = pcall(AH.CalculateCommodityDeposit, itemID, 3, n)
        if ok and type(value) == "number" and value > 0 then
            return value
        end
    end
    local value = math.floor(vendorPrice(itemID) * Flip.DEPOSIT_RATE * Flip.HOURS / 2 * n)
    local lots = commodity and 1 or n
    return math.max(value, Flip.MIN_DEPOSIT * lots)
end

---------------------------------------------------------------------------
-- Recherche en direct
---------------------------------------------------------------------------

local function priceSorts()
    local order = Enum and Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price or 0
    return { { sortOrder = order, reverseSort = false } }
end

local function ownersOf(info)
    local owners = {}
    for _, name in ipairs(info.owners or {}) do
        if name ~= "player" and name ~= "" then
            owners[#owners + 1] = name
        end
    end
    return owners
end

-- Annonces d'un objet « en vrac » (matériaux) : le prix est à l'unité, on peut en
-- acheter une partie. Les annonces du joueur sont retirées.
function Flip.ReadCommodity(itemID)
    local AH, listings = C_AuctionHouse, {}
    local count = AH.GetNumCommoditySearchResults(itemID) or 0
    for index = 1, count do
        local info = AH.GetCommoditySearchResultInfo(itemID, index)
        if info and info.unitPrice then
            local qty = (info.quantity or 0) - (info.numOwnerItems or 0)
            if qty > 0 then
                listings[#listings + 1] = { unit = info.unitPrice, qty = qty, owners = ownersOf(info) }
            end
        end
    end
    return listings
end

-- Annonces d'un objet vendu par lots (équipement...) : un lot s'achète en entier.
function Flip.ReadItems(itemKey)
    local AH, listings = C_AuctionHouse, {}
    local count = AH.GetNumItemSearchResults(itemKey) or 0
    for index = 1, count do
        local info = AH.GetItemSearchResultInfo(itemKey, index)
        local qty = info and (info.quantity or 1)
        if info and info.buyoutAmount and info.buyoutAmount > 0 and not info.containsOwnerItem and qty > 0 then
            listings[#listings + 1] = { unit = math.floor(info.buyoutAmount / qty), qty = qty,
                owners = ownersOf(info), whole = true }
        end
    end
    return listings
end

local function after(seconds, fn)
    if C_Timer and C_Timer.After then
        C_Timer.After(seconds, fn)
    end
end

-- Lance l'analyse : candidats d'après l'historique, puis une recherche par candidat.
-- Renvoie false et la raison si elle ne peut pas commencer.
function Flip:Start()
    if not (C_AuctionHouse and C_AuctionHouse.SendSearchQuery) then
        return false, "api"
    end
    if not self.open then
        return false, "closed"
    end
    local db = self.AuctionatorDB()
    if not db then
        return false, "auctionator"
    end
    local candidates = self.Candidates(db, self.Today(), self.db)
    local queue = {}
    for index = 1, math.min(#candidates, self.MAX_SEARCH) do
        queue[index] = candidates[index]
    end
    self.scan = { queue = queue, index = 0, total = #queue, found = {}, log = {},
        id = (self.scan and self.scan.id or 0) + 1 }
    self.results = {}
    self:Next()
    return true
end

function Flip:Stop()
    self.scan = nil
end

function Flip:Busy()
    return self.scan ~= nil
end

-- Candidat suivant : attend que l'hôtel des ventes accepte une nouvelle recherche.
function Flip:Next()
    local scan = self.scan
    if not scan then
        return
    end
    scan.current = nil
    scan.index = scan.index + 1
    local candidate = scan.queue[scan.index]
    if not candidate then
        self.results = Flip.Rank(scan.found)
        self.log = scan.log
        self.scan = nil
        self:Refresh()
        return
    end
    scan.current = candidate
    self:Refresh()
    self:Send()
end

-- Vrai si l'hôtel des ventes du jeu affiche les annonces d'un objet (achat ou vente).
-- Le jeu ne garde que les résultats de la dernière recherche : chercher un autre objet
-- viderait sa liste sous la souris (« attempt to index local 'rowData' (a nil
-- value) » au survol, Blizzard_AuctionHouseUtil.lua:53). L'analyse attend alors.
function Flip.GameShowsItem()
    local frame = AuctionHouseFrame
    if type(frame) ~= "table" then
        return false
    end
    for _, key in ipairs({ "ItemBuyFrame", "CommoditiesBuyFrame", "ItemSellFrame", "CommoditiesSellFrame" }) do
        local view = frame[key]
        if type(view) == "table" and view.IsShown and view:IsShown() then
            return true
        end
    end
    return false
end

Flip.PAUSE_CHECK = 1  -- secondes entre deux regards quand l'analyse attend

function Flip:Send()
    local scan, AH = self.scan, C_AuctionHouse
    local candidate = scan and scan.current
    if not candidate or candidate.sent then
        return
    end
    if self.GameShowsItem() then
        if not scan.paused then
            scan.paused = true
            self:Refresh()
        end
        local id = scan.id
        after(self.PAUSE_CHECK, function()
            if self.scan and self.scan.id == id then
                self:Send()
            end
        end)
        return
    end
    if scan.paused then
        scan.paused = false
        self:Refresh()
    end
    if AH.IsThrottledMessageSystemReady and not AH.IsThrottledMessageSystemReady() then
        return  -- AUCTION_HOUSE_THROTTLED_SYSTEM_READY relancera
    end
    candidate.sent = true
    candidate.itemKey = AH.MakeItemKey and AH.MakeItemKey(candidate.itemID) or { itemID = candidate.itemID }
    AH.SendSearchQuery(candidate.itemKey, priceSorts(), true)
    local id, index = scan.id, scan.index
    after(self.SEARCH_TIMEOUT, function()
        local current = self.scan
        if current and current.id == id and current.index == index then
            -- pas de réponse : on passe au suivant
            current.log[#current.log + 1] = { itemID = candidate.itemID, stats = candidate.stats, outcome = "timeout" }
            self:Next()
        end
    end)
end

-- Réponse de l'hôtel des ventes pour le candidat en cours.
function Flip:OnResults(itemID, commodity)
    local scan = self.scan
    local candidate = scan and scan.current
    if not (candidate and candidate.sent and candidate.itemID == itemID) then
        return
    end
    local listings
    if commodity then
        listings = self.ReadCommodity(itemID)
    else
        listings = self.ReadItems(candidate.itemKey)
    end
    -- Dépôt par unité : sur 100 unités pour les matériaux, que le dépôt minimum d'une
    -- annonce ne gonfle pas ; par lot pour le reste.
    local probe = commodity and self.Deposit(itemID, 100, true) / 100 or self.Deposit(itemID, 1, false)
    local result = self.Analyze(listings, candidate.stats, {
        money = self:Budget(),
        margin = (self.db.margin or 15) / 100,
        depositUnit = probe,
        deposit = function(n)
            return self.Deposit(itemID, n, commodity)
        end,
    })
    -- Bilan de l'objet, pour l'état de la fenêtre et /ns hv : trouvé, rien sous le prix
    -- cible ou aucune annonce ; et la moins chère des annonces.
    local lowest
    for _, l in ipairs(listings) do
        lowest = math.min(lowest or l.unit, l.unit)
    end
    local outcome = result and "found" or (#listings > 0 and "nothing" or "empty")
    scan.log[#scan.log + 1] = { itemID = itemID, stats = candidate.stats, outcome = outcome,
        listings = #listings, lowest = lowest }
    if result then
        result.commodity = commodity
        scan.found[#scan.found + 1] = { itemID = itemID, stats = candidate.stats, result = result }
    end
    self:Next()
end

-- L'argent a changé (un achat) : les achats possibles sont recalculés.
function Flip:Rebudget()
    local budget = self:Budget()
    for _, entry in ipairs(self.results or {}) do
        local r = entry.result
        if r.cost + r.deposit <= budget then
            r.buy, r.buyUnits, r.buyCost = "full", r.units, r.cost
        else
            local n, paid = affordable(r.lots, budget, r.units > 0 and r.deposit / r.units or 0)
            r.buy, r.buyUnits, r.buyCost = n > 0 and "partial" or "none", n, paid
        end
        r.buyProfit = r.buyUnits > 0
            and math.floor(r.buyUnits * r.resale * (1 - Flip.COMMISSION)) - r.buyCost
                - math.floor(r.deposit * r.buyUnits / r.units)
            or 0
    end
    if self.results then
        Flip.Rank(self.results)
    end
end

---------------------------------------------------------------------------
-- Cycle de vie
---------------------------------------------------------------------------

function Flip:OnInitialize()
    ns.Slash:Add("hv", function()
        self:PrintLog()
    end, L["Auction house flips: details of the last analysis"])
end

function Flip:OnEnable()
    self:RegisterEvent("AUCTION_HOUSE_SHOW", function()
        self.open = true
        self:Show()
    end)
    self:RegisterEvent("AUCTION_HOUSE_CLOSED", function()
        self.open = false
        self:Stop()
        self:Hide()
    end)
    self:RegisterEvent("COMMODITY_SEARCH_RESULTS_UPDATED", function(_, _, itemID)
        self:OnResults(itemID, true)
    end)
    self:RegisterEvent("ITEM_SEARCH_RESULTS_UPDATED", function(_, _, itemKey)
        self:OnResults(type(itemKey) == "table" and itemKey.itemID, false)
    end)
    self:RegisterEvent("AUCTION_HOUSE_THROTTLED_SYSTEM_READY", function()
        self:Send()
    end)
    self:RegisterEvent("PLAYER_MONEY", function()
        self:Rebudget()
        self:Refresh()
    end)
end

function Flip:OnDisable()
    self.open = false
    self:Stop()
    self:Hide()
end

-- Affichage (Modules/Auction/FlipWindow.lua) : sans fenêtre, ne fait rien.
function Flip:Show() end
function Flip:Hide() end
function Flip:Refresh() end

---------------------------------------------------------------------------
-- Options
---------------------------------------------------------------------------

function Flip:BuildOptions(panel, anchor)
    local Options = ns.Options
    local function money(copper)
        return Flip.Money and Flip.Money(copper) or tostring(copper)
    end
    anchor = Options.AddSlider(panel, anchor, 10, 2000, 10, function(value)
        return L["Usual price of at least %s"]:format(money(value * 100))
    end, function()
        return math.floor((self.db.minPrice or 5000) / 100)
    end, function(value)
        self.db.minPrice = math.floor(value + 0.5) * 100
    end)
    anchor = Options.AddSlider(panel, anchor, 20, 80, 5, function(value)
        return L["Price fallen by at least %d%%"]:format(value)
    end, function()
        return self.db.drop or 35
    end, function(value)
        self.db.drop = math.floor(value + 0.5)
    end)
    anchor = Options.AddSlider(panel, anchor, 5, 50, 5, function(value)
        return L["Margin of at least %d%% on each unit"]:format(value)
    end, function()
        return self.db.margin or 15
    end, function(value)
        self.db.margin = math.floor(value + 0.5)
    end)
    anchor = Options.AddSlider(panel, anchor, 0, 200, 1, function(value)
        return L["Always keep %d gold on you"]:format(value)
    end, function()
        return self.db.reserve or 0
    end, function(value)
        self.db.reserve = math.floor(value + 0.5)
    end)
    return anchor
end

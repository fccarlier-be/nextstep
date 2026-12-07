-- Fenêtre des rachats à l'hôtel des ventes (docs/DESIGN.md, « Rachats à l'hôtel des
-- ventes ») : à droite de l'hôtel des ventes, l'argent disponible, le bouton Analyser,
-- puis les meilleures occasions. Survol : le détail (vendeurs, prix cible, dépôt,
-- liquidité). Clic : l'objet s'ouvre dans l'hôtel des ventes du jeu, où le joueur
-- achète lui-même ; l'addon n'achète rien.
--
-- [À vérifier] sur Forever : AuctionHouseFrame:SelectBrowseResult (ouvrir un objet),
-- CommoditiesBuyFrame.BuyDisplay:SetQuantitySelected (quantité proposée).

local _, ns = ...
local L = ns.L

local Flip = ns.Modules:Get("AuctionFlip")

local WIDTH, HEIGHT = 440, 660
local ROWS, ROW_HEIGHT = 10, 52
local PROFIT_WIDTH = 110

local function money(copper)
    local Guide = ns.Modules:Get("Guide")
    copper = math.floor(copper or 0)
    if copper < 0 then
        return "-" .. money(-copper)
    end
    return Guide and Guide.FormatMoney and Guide.FormatMoney(copper) or tostring(copper)
end
Flip.Money = money

-- Somme courte, en texte, pour les lignes de la liste : « 12 po 89 pa », « 85 pa 3 pc ».
local function short(copper)
    copper = math.floor(copper or 0)
    if copper < 0 then
        return "-" .. short(-copper)
    end
    local gold, silver, rest = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
    local big, small, bigKey, smallKey = silver, rest, "%d s", "%d c"
    if gold > 0 then
        big, small, bigKey, smallKey = gold, silver, "%d g", "%d s"
    elseif silver == 0 then
        return L["%d c"]:format(rest)
    end
    if small > 0 then
        return L[bigKey]:format(big) .. " " .. L[smallKey]:format(small)
    end
    return L[bigKey]:format(big)
end
Flip.Short = short

local LEVELS = { good = L["good"], fair = L["fair"], poor = L["poor"] }

local function itemName(itemID)
    local info = C_Item and C_Item.GetItemInfo
    local name, icon
    if info then
        name = info(itemID)
        icon = select(10, info(itemID))
    end
    return name or ("#" .. itemID), icon or "Interface\\Icons\\INV_Misc_QuestionMark"
end

---------------------------------------------------------------------------
-- Textes
---------------------------------------------------------------------------

-- Lignes de résumé d'une occasion dans la liste : quantités et prix, puis vendeurs
-- (ou annonces, quand l'hôtel des ventes ne nomme pas les vendeurs) et liquidité.
function Flip.Summary(entry)
    local r = entry.result
    return L["%d u. under %s · cost %s · resale %s"]:format(r.units, short(r.target), short(r.cost),
        short(r.resale))
end

function Flip.Sellers(entry)
    local r = entry.result
    local who = r.known and L["%d sellers"]:format(#r.sellers) or L["%d listings"]:format(#r.lots)
    return ("%s · %s"):format(who, L["liquidity %s"]:format(LEVELS[r.level] or r.level))
end

-- État de l'achat avec l'argent du joueur.
function Flip.BuyText(r)
    if r.buy == "full" then
        return L["Full buyout: %s profit"]:format(money(r.profit))
    elseif r.buy == "partial" then
        return L["Partial buyout: %d of %d units, %s profit"]:format(r.buyUnits, r.units, money(r.buyProfit))
    end
    return L["Not enough money (%s needed)"]:format(money(r.cost + r.deposit))
end

-- Lignes de l'infobulle : { texte de gauche, texte de droite } ou { texte }.
function Flip.Details(entry)
    local r, s = entry.result, entry.stats
    local lines = {
        { L["Usual price"], money(s.reference) },
        { L["Lowest price now"], money(r.lots[1] and r.lots[1].unit or s.current) },
        { L["Target price (buy up to)"], money(r.target) },
        { L["Units under the target"], tostring(r.units) },
        { L["Buyout cost"], money(r.cost) },
        { L["Advised resale price"], money(r.resale) },
        { L["Sale after the 5% cut"], money(r.revenue) },
        { L["Deposit (24 h)"], money(r.deposit) },
        { L["Profit"], money(r.profit) },
        { L["Liquidity"], L["%d/100 (%s)"]:format(r.liquidity, LEVELS[r.level] or r.level) },
        { L["On sale %d of the last %d days, usually %d units."]:format(s.days, s.span or s.days, s.depth) },
    }
    if r.wall then
        lines[#lines + 1] = { L["Next listing kept: %s"]:format(money(r.wall.unit)) }
    end
    lines[#lines + 1] = { " " }
    if r.known then
        lines[#lines + 1] = { L["Sellers (%d):"]:format(#r.sellers) }
        for index, seller in ipairs(r.sellers) do
            if index > 6 then
                lines[#lines + 1] = { L["... and %d more"]:format(#r.sellers - 6) }
                break
            end
            lines[#lines + 1] = { seller.name, L["%d u. for %s"]:format(seller.qty, money(seller.cost)) }
        end
    else
        -- Sans vendeurs, les annonces : de gros lots au même prix trahissent un vendeur de masse.
        lines[#lines + 1] = { L["Listings under the target (%d), sellers not given by the auction house:"]:format(
            #r.lots) }
        for index, lot in ipairs(r.lots) do
            if index > 8 then
                lines[#lines + 1] = { L["... and %d more"]:format(#r.lots - 8) }
                break
            end
            lines[#lines + 1] = { L["%d u."]:format(lot.qty), money(lot.unit) }
        end
    end
    lines[#lines + 1] = { " " }
    lines[#lines + 1] = { Flip.BuyText(r) }
    lines[#lines + 1] = { L["Click: open the item in the auction house (you buy it yourself)."] }
    return lines
end

-- Texte d'état sous le bouton Analyser.
function Flip:StatusText()
    if self.scan then
        if self.scan.paused then
            return L["Paused while the auction house shows an item: go back to the list to continue."]
        end
        return L["Checking %d of %d..."]:format(self.scan.index, self.scan.total)
    end
    if self.failure == "auctionator" then
        return L["Auctionator's price history was not found: install Auctionator and scan the auction house once."]
    elseif self.failure == "api" then
        return L["This auction house is not supported."]
    end
    if not self.results then
        return L["Click Analyze to check the items whose price just broke."]
    end
    local text
    if #self.results == 0 then
        text = L["No item to buy out right now."]
    else
        text = L["%d opportunities, best first."]:format(#self.results)
    end
    local counts = self:LogCounts()
    if counts.total > 0 then
        text = text .. " " .. L["%d items checked: %d with nothing under the target, %d without listings, "
            .. "%d without answer (/ns hv)."]:format(counts.total, counts.nothing, counts.empty, counts.timeout)
    end
    return text
end

-- Bilan de la dernière analyse : nombre d'objets par résultat.
function Flip:LogCounts()
    local counts = { total = 0, found = 0, nothing = 0, empty = 0, timeout = 0 }
    for _, line in ipairs(self.log or {}) do
        counts.total = counts.total + 1
        counts[line.outcome] = (counts[line.outcome] or 0) + 1
    end
    return counts
end

local OUTCOMES = {
    found = L["opportunity"],
    nothing = L["nothing under the target"],
    empty = L["no listing"],
    timeout = L["no answer"],
}

-- /ns hv : chaque objet vérifié, son prix habituel, le dernier prix d'Auctionator, la
-- moins chère des annonces trouvées et le résultat.
function Flip:PrintLog()
    if not self.log or #self.log == 0 then
        ns:Print(L["No analysis yet: click Analyze at the auction house."])
        return
    end
    ns:Print(L["Last analysis (%d items):"]:format(#self.log))
    for _, line in ipairs(self.log) do
        local s = line.stats
        ns:Print(L["%s: usual %s, Auctionator %s, now %s - %s"]:format(itemName(line.itemID), short(s.reference),
            short(s.current), line.lowest and short(line.lowest) or "-", OUTCOMES[line.outcome] or line.outcome))
    end
end

---------------------------------------------------------------------------
-- Achat (par le joueur)
---------------------------------------------------------------------------

-- Ouvre l'objet dans l'hôtel des ventes du jeu et rappelle quoi acheter. Pour les
-- matériaux, la quantité proposée est placée dans la case du jeu quand c'est possible.
function Flip:Open(entry)
    local r = entry.result
    local frame, AH = AuctionHouseFrame, C_AuctionHouse
    if frame and frame.SelectBrowseResult and AH and AH.MakeItemKey then
        pcall(frame.SelectBrowseResult, frame, { itemKey = AH.MakeItemKey(entry.itemID), minPrice = 0,
            totalQuantity = 0, containsOwnerItem = false })
    end
    local name = itemName(entry.itemID)
    local units = r.buyUnits > 0 and r.buyUnits or r.units
    ns:Print(L["%s: buy %d units at %s at most, then sell them at %s."]:format(name, units, money(r.target),
        money(r.resale)))
    if r.commodity and C_Timer and C_Timer.After then
        C_Timer.After(0.5, function()
            local buy = frame and frame.CommoditiesBuyFrame
            local display = buy and buy.BuyDisplay
            if display and display.SetQuantitySelected then
                pcall(display.SetQuantitySelected, display, units)
            end
        end)
    end
end

---------------------------------------------------------------------------
-- Fenêtre
---------------------------------------------------------------------------

local function showTooltip(row)
    if not (GameTooltip and row.entry) then
        return
    end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:AddLine(itemName(row.entry.itemID), 1, 0.82, 0)
    for _, line in ipairs(Flip.Details(row.entry)) do
        if line[2] then
            GameTooltip:AddDoubleLine(line[1], line[2], 0.8, 0.8, 0.8, 1, 1, 1)
        else
            GameTooltip:AddLine(line[1], 0.8, 0.8, 0.8, true)
        end
    end
    GameTooltip:Show()
end

local function newRow(self, parent, index)
    local Style, C = ns.Style, ns.Style.COLORS
    local row = CreateFrame("Button", nil, parent)
    row:SetSize(WIDTH - 24, ROW_HEIGHT - 2)
    row:SetPoint("TOPLEFT", 12, -(index - 1) * ROW_HEIGHT)
    row.bg = Style.Fill(row, C.card)
    row.icon = Style.Icon(row, 36)
    row.icon:SetPoint("LEFT", 4, 0)
    -- Trois lignes d'une hauteur fixe, sans retour à la ligne : nom et bénéfice, prix,
    -- vendeurs et liquidité.
    local textWidth = WIDTH - 24 - 46
    row.name = Style.Text(row, "GameFontNormal", C.gold)
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 6, 4)
    row.name:SetWidth(textWidth - PROFIT_WIDTH)
    row.profit = Style.Text(row, "GameFontHighlight", C.green, "RIGHT")
    row.profit:SetPoint("TOPRIGHT", -6, -4)
    row.profit:SetWidth(PROFIT_WIDTH)
    row.line = Style.Text(row, "GameFontHighlightSmall", C.text)
    row.line:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -3)
    row.line:SetWidth(textWidth)
    row.more = Style.Text(row, "GameFontHighlightSmall", C.muted)
    row.more:SetPoint("TOPLEFT", row.line, "BOTTOMLEFT", 0, -2)
    row.more:SetWidth(textWidth)
    for _, text in ipairs({ row.name, row.profit, row.line, row.more }) do
        text:SetWordWrap(false)
    end
    row:SetScript("OnEnter", function(button)
        button.bg:SetVertexColor(C.cardHover[1], C.cardHover[2], C.cardHover[3], C.cardHover[4])
        showTooltip(button)
    end)
    row:SetScript("OnLeave", function(button)
        button.bg:SetVertexColor(C.card[1], C.card[2], C.card[3], C.card[4])
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)
    row:SetScript("OnClick", function(button)
        if button.entry then
            self:Open(button.entry)
        end
    end)
    row:Hide()
    return row
end

function Flip:CreateWindow()
    local Style, C = ns.Style, ns.Style.COLORS
    local frame = Style.Window("NextStepAuctionFlipFrame", WIDTH, HEIGHT, L["Auction house flips"])

    local purse = Style.Text(frame, "GameFontHighlight", C.text)
    purse:SetPoint("TOPLEFT", 14, -48)
    purse:SetWidth(WIDTH - 28)
    frame.purse = purse

    local analyze = Style.Button(frame, L["Analyze"], 120, 24, function()
        local ok, reason = self:Start()
        self.failure = not ok and reason or nil
        self:Refresh()
    end)
    analyze:SetPoint("TOPLEFT", purse, "BOTTOMLEFT", 0, -8)
    frame.analyze = analyze

    local status = Style.Text(frame, "GameFontHighlightSmall", C.muted)
    status:SetPoint("TOPLEFT", analyze, "BOTTOMLEFT", 0, -6)
    status:SetSize(WIDTH - 28, 26)
    status:SetJustifyV("TOP")
    frame.status = status

    local list = CreateFrame("Frame", nil, frame)
    list:SetPoint("TOPLEFT", status, "BOTTOMLEFT", -12, -6)
    list:SetSize(WIDTH, ROWS * ROW_HEIGHT)
    frame.rows = {}
    for index = 1, ROWS do
        frame.rows[index] = newRow(self, list, index)
    end

    local note = Style.Text(frame, "GameFontHighlightSmall", C.muted)
    note:SetPoint("BOTTOMLEFT", 14, 12)
    note:SetWidth(WIDTH - 28)
    note:SetText(L["Prices from Auctionator's history. The addon never buys: check each listing before buying."])

    self.window = frame
    return frame
end

function Flip:Show()
    if not self.window then
        self:CreateWindow()
    end
    local frame = self.window
    if AuctionHouseFrame then
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT", 4, 0)
    end
    frame:Show()
    self:Refresh()
end

function Flip:Hide()
    if self.window then
        self.window:Hide()
    end
end

function Flip:Refresh()
    local frame = self.window
    if not frame then
        return
    end
    local budget, total = self:Budget()
    if budget < total then
        frame.purse:SetText(L["Your money: %s (%s usable)"]:format(money(total), money(budget)))
    else
        frame.purse:SetText(L["Your money: %s"]:format(money(total)))
    end
    frame.status:SetText(self:StatusText())
    frame.analyze:SetEnabled(not self.scan)
    local results = self.results or {}
    for index, row in ipairs(frame.rows) do
        local entry = results[index]
        row.entry = entry
        if entry then
            local name, icon = itemName(entry.itemID)
            local r = entry.result
            row.icon:SetTexture(icon)
            row.name:SetText(name)
            row.profit:SetText(short(r.buyUnits > 0 and r.buyProfit or r.profit))
            local color = r.buyUnits > 0 and ns.Style.COLORS.green or ns.Style.COLORS.orange
            row.profit:SetTextColor(color[1], color[2], color[3])
            row.line:SetText(Flip.Summary(entry))
            row.more:SetText(Flip.Sellers(entry))
            row:Show()
        else
            row:Hide()
        end
    end
end

--[[ VideGris — WoW Forever
     Dès qu'une fenêtre de marchand s'ouvre, vend tous les objets gris (qualité Médiocre) des
     sacs, puis écrit une ligne dans le chat avec le nombre d'objets et la somme encaissée.
     Pas d'option, pas de SavedVariables : c'est tout ce que fait l'addon.
]]

local MSG = GetLocale() == "frFR" and "%d |4objet vendu:objets vendus;, %s"
                                   or "%d |4item sold:items sold;, %s"

-- C_Container sur les clients récents, API globale sinon.
local C = C_Container or {}
local GetNumSlots = C.GetContainerNumSlots or GetContainerNumSlots
local UseItem = C.UseContainerItem or UseContainerItem
-- Sur WoW Forever, ces deux fonctions n'existent plus qu'en version espace de noms.
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local CoinText = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or GetCoinTextureString

local POOR = (Enum and Enum.ItemQuality and Enum.ItemQuality.Poor) or 0

local function GetSlotInfo(bag, slot)
    if C.GetContainerItemInfo then
        local info = C.GetContainerItemInfo(bag, slot)
        if info then return info.hyperlink, info.stackCount, info.quality, info.isLocked end
        return nil
    end
    local _, count, locked, quality, _, _, link = GetContainerItemInfo(bag, slot)
    return link, count, quality, locked
end

local function SellGreys()
    local sold, total = 0, 0
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, GetNumSlots(bag) or 0 do
            local link, count, quality, locked = GetSlotInfo(bag, slot)
            if link and quality == POOR and not locked then
                -- Prix de vente unitaire ; 0 pour les gris que le marchand refuse.
                local price = select(11, GetItemInfo(link)) or 0
                if price > 0 then
                    UseItem(bag, slot)
                    sold = sold + 1
                    total = total + price * (count or 1)
                end
            end
        end
    end
    if sold > 0 then
        print("|cff9d9d9dVideGris|r " .. MSG:format(sold, CoinText(total)))
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("MERCHANT_SHOW")
events:SetScript("OnEvent", SellGreys)

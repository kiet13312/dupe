-- GemVirtualShop.lua
-- Client-side virtual currency shop prototype for your own Roblox place.
-- Gems and inventory here are LOCAL ONLY: they reset when the client restarts
-- and are not real server-owned purchases.

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local GemData = {
    Gems = 100000,
    Inventory = {},
    Equipped = nil
}

local function BuyItem(itemName, price, item)
    if typeof(itemName) ~= "string" or itemName == "" then
        return false, "Invalid item name"
    end

    if typeof(price) ~= "number" or price <= 0 or price ~= price then
        return false, "Invalid price"
    end

    if not item or not item:IsA("Tool") then
        return false, "Item must be a Tool"
    end

    if GemData.Inventory[itemName] then
        return false, "Already owned"
    end

    if GemData.Gems < price then
        return false, "Not enough Gems"
    end

    GemData.Gems -= price
    GemData.Inventory[itemName] = item:Clone()

    return true, "Purchased " .. itemName
end

local function EquipItem(itemName)
    local item = GemData.Inventory[itemName]
    if not item then
        return false, "Item not owned"
    end

    local backpack = player:FindFirstChildOfClass("Backpack")
    if not backpack then
        return false, "Backpack not ready"
    end

    -- Avoid repeatedly cloning the same tool into the Backpack.
    local existing = backpack:FindFirstChild(itemName)
    if existing then
        existing:Destroy()
    end

    local character = player.Character
    if character then
        local equipped = character:FindFirstChild(itemName)
        if equipped then
            equipped:Destroy()
        end
    end

    local clone = item:Clone()
    clone.Parent = backpack
    GemData.Equipped = itemName

    return true, "Equipped " .. itemName
end

local function AddGems(amount)
    if typeof(amount) ~= "number" or amount <= 0 or amount ~= amount then
        return false
    end

    GemData.Gems += math.floor(amount)
    return true
end

_G.GemHub = {
    Data = GemData,
    Buy = BuyItem,
    Equip = EquipItem,
    AddGems = AddGems
}

print("[GemVirtualShop] Loaded. Gems:", GemData.Gems)

-- Example:
-- local tool = game:GetService("ReplicatedStorage"):FindFirstChild("ExampleTool")
-- local ok, message = _G.GemHub.Buy("ExampleTool", 250, tool)
-- print(ok, message)
-- if ok then
--     _G.GemHub.Equip("ExampleTool")
-- end

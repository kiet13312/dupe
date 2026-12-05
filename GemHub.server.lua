-- Gem Hub server
-- Place this Script in ServerScriptService in YOUR Roblox experience.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local MAX_ADD = 1000000000
local REQUEST_COOLDOWN = 0.5

local function getOrCreateRemote(name)
	local remote = ReplicatedStorage:FindFirstChild(name)
	if remote and not remote:IsA("RemoteEvent") then
		error(name .. " exists but is not a RemoteEvent")
	end
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = ReplicatedStorage
	end
	return remote
end

local requestEvent = getOrCreateRemote("GemHubRequest")
local resultEvent = getOrCreateRemote("GemHubResult")

local function isAdmin(player)
	-- Everyone can test in Studio. Live servers still enforce ownership/rank.
	if RunService:IsStudio() then
		return true
	end

	if game.CreatorType == Enum.CreatorType.User then
		return player.UserId == game.CreatorId
	end

	local ok, rank = pcall(function()
		return player:GetRankInGroup(game.CreatorId)
	end)
	return ok and rank == 255
end

local function setupPlayer(player)
	player:SetAttribute("GemHubAdmin", isAdmin(player))
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	setupPlayer(player)
end

local function findGemValue(player)
	-- Prefer leaderstats, then search the player's data folders.
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local value = leaderstats:FindFirstChild("Gems") or leaderstats:FindFirstChild("Gem")
		if value and (value:IsA("IntValue") or value:IsA("NumberValue")) then
			return value
		end
	end

	for _, name in ipairs({ "Gems", "Gem" }) do
		local value = player:FindFirstChild(name, true)
		if value and (value:IsA("IntValue") or value:IsA("NumberValue")) then
			return value
		end
	end
	return nil
end

local lastRequestAt = {}

requestEvent.OnServerEvent:Connect(function(player, action, rawAmount)
	if action ~= "Add" then
		return
	end

	if not isAdmin(player) then
		resultEvent:FireClient(player, false, "Bạn không có quyền dùng Gem Hub.")
		return
	end

	local now = os.clock()
	if lastRequestAt[player] and now - lastRequestAt[player] < REQUEST_COOLDOWN then
		resultEvent:FireClient(player, false, "Thao tác quá nhanh, thử lại nhé.")
		return
	end
	lastRequestAt[player] = now

	local amount = tonumber(rawAmount)
	if not amount or amount ~= amount or amount == math.huge or amount <= 0 then
		resultEvent:FireClient(player, false, "Nhập số gem hợp lệ lớn hơn 0.")
		return
	end

	amount = math.floor(amount)
	if amount < 1 or amount > MAX_ADD then
		resultEvent:FireClient(player, false, "Mỗi lần chỉ được thêm tối đa 1.000.000.000 gem.")
		return
	end

	local gemValue = findGemValue(player)
	if not gemValue then
		resultEvent:FireClient(player, false, "Không tìm thấy IntValue/NumberValue tên Gems hoặc Gem trong Player.")
		return
	end

	local newValue = gemValue.Value + amount
	if gemValue:IsA("IntValue") and newValue > 2147483647 then
		resultEvent:FireClient(player, false, "Số gem vượt giới hạn IntValue.")
		return
	end

	gemValue.Value = newValue
	resultEvent:FireClient(player, true, "Đã thêm " .. tostring(amount) .. " gem.")
end)

Players.PlayerRemoving:Connect(function(player)
	lastRequestAt[player] = nil
end)

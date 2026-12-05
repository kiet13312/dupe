local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local GEM_NAME = "Gems"

local function isAdmin(plr)
	if RunService:IsStudio() then return true end
	if game.CreatorType == Enum.CreatorType.User then
		return plr.UserId == game.CreatorId
	end
	return plr:GetRankInGroup(game.CreatorId) == 255
end

if RunService:IsServer() then
	-- SERVER
	local event = RS:FindFirstChild("AdminEvent")
	if not event then
		event = Instance.new("RemoteEvent")
		event.Name = "AdminEvent"
		event.Parent = RS
	end

	local function setup(plr)
		if not isAdmin(plr) then return end
		local copy = script:Clone()
		copy.RunContext = Enum.RunContext.Client
		copy.Parent = plr:WaitForChild("PlayerGui")
	end

	Players.PlayerAdded:Connect(setup)
	for _, p in ipairs(Players:GetPlayers()) do
		task.spawn(setup, p)
	end

	local function getGems(plr)
		local gems = plr:FindFirstChild("Gems", true)
			or plr:FindFirstChild("Gem", true)
			or plr:FindFirstChild(GEM_NAME, true)
		if not gems then return nil end

		if gems:IsA("IntValue") then
			local parent, value, name = gems.Parent, gems.Value, gems.Name
			gems:Destroy()
			local new = Instance.new("NumberValue")
			new.Name = name
			new.Value = value
			new.Parent = parent
			gems = new
		end
		return gems
	end

	event.OnServerEvent:Connect(function(plr, action, a)
		if not isAdmin(plr) then return end

		if action == "Gems" then
			local amount = tonumber(a)
			local gems = getGems(plr)
			if amount and amount == amount and amount > 0 and amount < 1e12 and gems then
				gems.Value += amount
			end
		end
	end)
else
	-- CLIENT UI
	local UIS = game:GetService("UserInputService")
	local plr = Players.LocalPlayer
	local event = RS:WaitForChild("AdminEvent")

	local function mk(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end

	local function round(o, r)
		mk("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
	end

	local playerGui = plr:WaitForChild("PlayerGui")
	local oldGui = playerGui:FindFirstChild("AdminHub")
	if oldGui then oldGui:Destroy() end

	local gui = mk("ScreenGui", {
		Name = "AdminHub",
		ResetOnSpawn = false
	}, playerGui)

	local main = mk("Frame", {
		Size = UDim2.fromOffset(280, 130),
		Position = UDim2.fromOffset(20, 80),
		BackgroundColor3 = Color3.fromRGB(24, 24, 32),
		Active = true,
		Draggable = true,
	}, gui)
	round(main, 12)

	mk("TextLabel", {
		Size = UDim2.new(1, -50, 0, 36),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = "Gem Hub",
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
	}, main)

	local closeBtn = mk("TextButton", {
		Text = "X",
		Position = UDim2.new(1, -34, 0, 6),
		Size = UDim2.fromOffset(26, 24),
		BackgroundColor3 = Color3.fromRGB(170, 60, 60),
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
	}, main)
	round(closeBtn, 8)
	closeBtn.MouseButton1Click:Connect(function()
		main.Visible = false
	end)

	UIS.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.RightShift then
			main.Visible = not main.Visible
		end
	end)

	local gemBox = mk("TextBox", {
		Text = "",
		PlaceholderText = "Số gem muốn thêm",
		Position = UDim2.fromOffset(10, 44),
		Size = UDim2.new(1, -20, 0, 30),
		BackgroundColor3 = Color3.fromRGB(38, 38, 50),
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.Gotham,
		TextSize = 14,
		ClearTextOnFocus = false,
	}, main)
	round(gemBox, 8)

	local addBtn = mk("TextButton", {
		Text = "Thêm Gem",
		Position = UDim2.fromOffset(10, 82),
		Size = UDim2.new(1, -20, 0, 32),
		BackgroundColor3 = Color3.fromRGB(90, 90, 200),
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
	}, main)
	round(addBtn, 8)
	addBtn.MouseButton1Click:Connect(function()
		event:FireServer("Gems", gemBox.Text)
	end)
end

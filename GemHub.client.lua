-- Gem Hub client
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.
-- The server script must also be installed in ServerScriptService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local requestEvent = ReplicatedStorage:WaitForChild("GemHubRequest")
local resultEvent = ReplicatedStorage:WaitForChild("GemHubResult")

-- Wait briefly for the server to publish the admin attribute.
local deadline = os.clock() + 10
while player:GetAttribute("GemHubAdmin") == nil and os.clock() < deadline do
	task.wait(0.1)
end

if player:GetAttribute("GemHubAdmin") ~= true then
	return
end

local oldGui = playerGui:FindFirstChild("GemHub")
if oldGui then
	oldGui:Destroy()
end

local function make(className, properties, parent)
	local object = Instance.new(className)
	for property, value in pairs(properties) do
		object[property] = value
	end
	object.Parent = parent
	return object
end

local function addCorner(object, radius)
	make("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, object)
end

local gui = make("ScreenGui", {
	Name = "GemHub",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 50,
}, playerGui)

local main = make("Frame", {
	Name = "Main",
	Size = UDim2.fromOffset(300, 178),
	Position = UDim2.new(0, 20, 0.35, 0),
	BackgroundColor3 = Color3.fromRGB(25, 27, 38),
	BorderSizePixel = 0,
	Active = true,
	Draggable = true,
}, gui)
addCorner(main, 12)

make("TextLabel", {
	Size = UDim2.new(1, -52, 0, 38),
	Position = UDim2.fromOffset(14, 0),
	BackgroundTransparency = 1,
	Text = "Gem Hub",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextXAlignment = Enum.TextXAlignment.Left,
	Font = Enum.Font.GothamBold,
	TextSize = 17,
}, main)

local hideButton = make("TextButton", {
	Size = UDim2.fromOffset(30, 28),
	Position = UDim2.new(1, -38, 0, 5),
	BackgroundColor3 = Color3.fromRGB(170, 62, 62),
	Text = "X",
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold,
	TextSize = 14,
}, main)
addCorner(hideButton, 7)

local amountBox = make("TextBox", {
	Size = UDim2.new(1, -24, 0, 38),
	Position = UDim2.fromOffset(12, 48),
	BackgroundColor3 = Color3.fromRGB(40, 43, 57),
	BorderSizePixel = 0,
	Text = "",
	PlaceholderText = "Nhập số gem muốn thêm",
	PlaceholderColor3 = Color3.fromRGB(165, 168, 180),
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.Gotham,
	TextSize = 14,
	ClearTextOnFocus = false,
}, main)
addCorner(amountBox, 8)

local addButton = make("TextButton", {
	Size = UDim2.new(1, -24, 0, 36),
	Position = UDim2.fromOffset(12, 96),
	BackgroundColor3 = Color3.fromRGB(85, 105, 210),
	BorderSizePixel = 0,
	Text = "Thêm Gem",
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold,
	TextSize = 14,
}, main)
addCorner(addButton, 8)

local status = make("TextLabel", {
	Size = UDim2.new(1, -24, 0, 27),
	Position = UDim2.fromOffset(12, 140),
	BackgroundTransparency = 1,
	Text = "Nhấn RightShift để ẩn/hiện",
	TextColor3 = Color3.fromRGB(185, 190, 205),
	TextXAlignment = Enum.TextXAlignment.Left,
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, main)

local reopenButton = make("TextButton", {
	Size = UDim2.fromOffset(88, 32),
	Position = UDim2.new(0, 20, 0.35, 0),
	BackgroundColor3 = Color3.fromRGB(85, 105, 210),
	BorderSizePixel = 0,
	Text = "Gem Hub",
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	Visible = false,
}, gui)
addCorner(reopenButton, 8)

local function hideHub()
	main.Visible = false
	reopenButton.Visible = true
end

local function showHub()
	main.Visible = true
	reopenButton.Visible = false
end

hideButton.Activated:Connect(hideHub)
reopenButton.Activated:Connect(showHub)

UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.RightShift then
		if main.Visible then
			hideHub()
		else
			showHub()
		end
	end
end)

addButton.Activated:Connect(function()
	if amountBox.Text == "" then
		status.Text = "Nhập số gem trước đã."
		return
	end
	status.Text = "Đang gửi yêu cầu..."
	requestEvent:FireServer("Add", amountBox.Text)
end)

resultEvent.OnClientEvent:Connect(function(success, message)
	status.Text = tostring(message or (success and "Thành công." or "Có lỗi xảy ra."))
	status.TextColor3 = success
		and Color3.fromRGB(110, 225, 145)
		or Color3.fromRGB(255, 130, 130)
end)

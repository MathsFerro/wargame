--!strict
-- O visual próprio do prompt de pegar: o símbolo de trocar sobre a miniatura da arma, a tecla, o
-- quanto já se segurou e o nome da arma embaixo. O toque é tratado aqui, porque o prompt não usa o
-- visual do Roblox. Com mouse e teclado vale só a tecla: nada da GUI captura o clique, que continua
-- atirando.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local DroppedWeaponConfig = require(ReplicatedStorage.Shared.DroppedWeaponConfig)
local ItemIcon = require(script.Parent.Parent.Inventory.ItemIcon)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local PROMPT = DroppedWeaponConfig.Prompt

type Gui = {
	billboard: BillboardGui,
	fill: Frame,
	badge: TextLabel,
	holdTween: Tween,
	touchButton: TextButton, -- só existe na tela para quem joga por toque
	isPressed: boolean, -- o dedo está sobre o botão
	prompt: ProximityPrompt?, -- nil com a GUI escondida
	connections: { RBXScriptConnection },
}

local guis: { [string]: Gui } = {}
local isTouch = false

local DroppedWeaponPromptGui = {}

local function addCorner(parent: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, PROMPT.CornerRadius)
	corner.Parent = parent
end

-- Um Frame, e não um botão, para não capturar o clique
local function createPanel(parent: Instance): Frame
	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromScale(1, 1)
	panel.BackgroundColor3 = PROMPT.BackgroundColor
	panel.BackgroundTransparency = PROMPT.BackgroundTransparency
	panel.Parent = parent
	addCorner(panel)

	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = PROMPT.BorderColor
	stroke.Transparency = PROMPT.BorderTransparency
	stroke.Parent = panel

	return panel
end

local function createTouchButton(parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Size = UDim2.fromScale(1, 1)
	button.BackgroundTransparency = 1
	button.Text = ""
	button.ZIndex = 5
	button.Parent = parent

	return button
end

-- Sobe de baixo para cima enquanto se segura
local function createFill(parent: Instance): Frame
	local fill = Instance.new("Frame")
	fill.AnchorPoint = Vector2.new(0, 1)
	fill.Position = UDim2.fromScale(0, 1)
	fill.Size = UDim2.fromScale(1, 0)
	fill.BackgroundColor3 = PROMPT.FillColor
	fill.BackgroundTransparency = PROMPT.FillTransparency
	fill.BorderSizePixel = 0
	fill.Parent = parent
	addCorner(fill)

	return fill
end

local function createBadge(parent: Instance): TextLabel
	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.fromOffset(PROMPT.BadgeSize, PROMPT.BadgeSize)
	badge.BackgroundColor3 = PROMPT.BadgeColor
	badge.FontFace = UiConfig.Font
	badge.Text = PROMPT.KeyCode.Name
	badge.TextColor3 = PROMPT.TextColor
	badge.TextSize = PROMPT.BadgeTextSize
	badge.ZIndex = 4
	badge.Parent = parent
	addCorner(badge)

	return badge
end

-- Por cima da miniatura, que o ItemIcon desenha no ZIndex 2
local function createSwapSymbol(parent: Instance)
	local symbol = Instance.new("TextLabel")
	symbol.Size = UDim2.fromScale(1, 1)
	symbol.BackgroundTransparency = 1
	symbol.FontFace = UiConfig.Font
	symbol.Text = PROMPT.SwapSymbol
	symbol.TextColor3 = PROMPT.TextColor
	symbol.TextSize = PROMPT.SwapTextSize
	symbol.ZIndex = 3
	symbol.Parent = parent

	-- Contorno escuro, para se ler sobre qualquer arma
	local stroke = Instance.new("UIStroke")
	stroke.Color = PROMPT.BackgroundColor
	stroke.Thickness = PROMPT.SwapStrokeThickness
	stroke.Parent = symbol
end

local function createName(parent: Instance, text: string)
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.new(0.5, 0, 1, PROMPT.NameGap)
	label.Size = UDim2.fromOffset(PROMPT.NameWidth, PROMPT.NameHeight)
	label.BackgroundTransparency = 1
	label.FontFace = UiConfig.Font
	label.Text = text
	label.TextColor3 = PROMPT.TextColor
	label.TextSize = PROMPT.NameTextSize
	label.Parent = parent

	-- Contorno escuro, para se ler sobre qualquer chão
	local stroke = Instance.new("UIStroke")
	stroke.Color = PROMPT.BackgroundColor
	stroke.Thickness = PROMPT.NameStrokeThickness
	stroke.Parent = label
end

-- Só encerra o aperto do dedo, para não cancelar o de quem segura a tecla
local function releasePress(gui: Gui)
	if gui.isPressed and gui.prompt then
		gui.prompt:InputHoldEnd()
	end
	gui.isPressed = false
end

local function connectPress(gui: Gui)
	gui.touchButton.InputBegan:Connect(function(input)
		local isNewTouch = input.UserInputType == Enum.UserInputType.Touch
			and input.UserInputState ~= Enum.UserInputState.Change
		if gui.prompt and isNewTouch then
			gui.isPressed = true
			gui.prompt:InputHoldBegin()
		end
	end)
	gui.touchButton.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			releasePress(gui)
		end
	end)
end

local function applyInputMode(gui: Gui)
	gui.billboard.Active = isTouch
	gui.touchButton.Visible = isTouch
	if not isTouch then
		releasePress(gui)
	end
end

local function build(weaponId: string, playerGui: Instance): Gui
	local billboard = Instance.new("BillboardGui")
	billboard.Name = PROMPT.Name
	billboard.Size = UDim2.fromOffset(PROMPT.Size, PROMPT.Size)
	billboard.AlwaysOnTop = true
	billboard.ResetOnSpawn = false
	billboard.ClipsDescendants = false -- o nome fica fora do quadrado do prompt
	createName(billboard, WeaponConfig.Weapons[weaponId].DisplayName)

	local panel = createPanel(billboard)
	local fill = createFill(panel)
	ItemIcon.new(weaponId, ViewModelConfig.Items[weaponId], panel)
	createSwapSymbol(panel)

	local gui: Gui = {
		billboard = billboard,
		fill = fill,
		badge = createBadge(panel),
		touchButton = createTouchButton(panel),
		isPressed = false,
		holdTween = TweenService:Create(
			fill,
			TweenInfo.new(PROMPT.HoldDuration, Enum.EasingStyle.Linear),
			{ Size = UDim2.fromScale(1, 1) }
		),
		connections = {},
	}
	connectPress(gui)
	applyInputMode(gui)
	billboard.Parent = playerGui

	return gui
end

local function emptyFill(gui: Gui)
	gui.holdTween:Cancel()
	gui.fill.Size = UDim2.fromScale(1, 0)
end

-- Solta o prompt anterior: conexões e o quanto já se segurou
local function detach(gui: Gui)
	for _, connection in gui.connections do
		connection:Disconnect()
	end
	table.clear(gui.connections)
	emptyFill(gui)
	gui.isPressed = false
	gui.prompt = nil
	gui.billboard.Adornee = nil
	gui.billboard.Enabled = false
end

-- A GUI de cada arma é criada uma vez e passa de um prompt a outro
function DroppedWeaponPromptGui.show(
	prompt: ProximityPrompt,
	weaponId: string,
	showsKey: boolean,
	playerGui: Instance
)
	local gui = guis[weaponId] or build(weaponId, playerGui)
	guis[weaponId] = gui
	detach(gui)

	gui.prompt = prompt
	gui.badge.Visible = showsKey
	gui.connections = {
		prompt.PromptButtonHoldBegan:Connect(function()
			gui.holdTween:Play()
		end),
		prompt.PromptButtonHoldEnded:Connect(function()
			emptyFill(gui)
		end),
	}
	gui.billboard.Adornee = prompt.Parent :: Attachment
	gui.billboard.Enabled = true
end

-- Ignorado se a GUI já passou para outro prompt
function DroppedWeaponPromptGui.hide(prompt: ProximityPrompt, weaponId: string)
	local gui = guis[weaponId]
	if gui and gui.prompt == prompt then
		detach(gui)
	end
end

TouchInput.observe(function(value)
	isTouch = value
	for _, gui in guis do
		applyInputMode(gui)
	end
end)

return table.freeze(DroppedWeaponPromptGui)

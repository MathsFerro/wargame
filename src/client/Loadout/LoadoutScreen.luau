--!strict
-- Tela provisória de loadout: um cartão por arma do catálogo, o slot bloqueado e o "Deploy".

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCard = require(script.Parent.LoadoutCard)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local DISPLAY_ORDER = 10
local BACKDROP_COLOR = Color3.fromRGB(15, 15, 20)
local BACKDROP_TRANSPARENCY = 0.2
local DEPLOY_COLOR = Color3.fromRGB(40, 160, 70)
local DISABLED_COLOR = Color3.fromRGB(80, 80, 85)
local TEXT_COLOR = Color3.new(1, 1, 1)
local PANEL_SIZE = UDim2.fromScale(0.94, 0.94)
local PANEL_MAX_SIZE = Vector2.new(720, 420)
local HEADER_HEIGHT = 24
local DEPLOY_SIZE = UDim2.fromOffset(220, 48)
local MESSAGE_HEIGHT = 18
local GAP = 6
local COLUMN_COUNT = 3

type State = {
	_screen: ScreenGui,
	_deployButton: TextButton,
	_messageLabel: TextLabel,
	_cards: { [WeaponConfig.Slot]: { [string]: TextButton } },
	_selection: WeaponConfig.Loadout,
	_connections: { RBXScriptConnection },
}

local LoadoutScreen = {}
LoadoutScreen.__index = LoadoutScreen

export type LoadoutScreen = typeof(setmetatable({} :: State, LoadoutScreen))

local function createLabel(text: string, textSize: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = TEXT_COLOR
	label.TextSize = textSize
	label.Parent = parent

	return label
end

-- Cobre o jogo: engole toques e cliques e, por ser Modal, solta o cursor
local function createBackdrop(parent: Instance): TextButton
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = BACKDROP_COLOR
	backdrop.BackgroundTransparency = BACKDROP_TRANSPARENCY
	backdrop.AutoButtonColor = false
	backdrop.Modal = true
	backdrop.Text = ""
	backdrop.Parent = parent

	return backdrop
end

local function createPanel(parent: Instance): Frame
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = PANEL_SIZE
	panel.BackgroundTransparency = 1
	panel.Parent = parent

	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = PANEL_MAX_SIZE
	constraint.Parent = panel

	return panel
end

-- Retorna a lista rolável onde entram os cartões do slot
local function createColumn(title: string, index: number, parent: Instance): ScrollingFrame
	local column = Instance.new("Frame")
	column.Name = title
	column.Position = UDim2.new((index - 1) / COLUMN_COUNT, GAP / 2, 0, HEADER_HEIGHT + GAP)
	column.Size = UDim2.new(
		1 / COLUMN_COUNT,
		-GAP,
		1,
		-(HEADER_HEIGHT + DEPLOY_SIZE.Y.Offset + MESSAGE_HEIGHT + GAP * 3)
	)
	column.BackgroundTransparency = 1
	column.Parent = parent

	createLabel(title, 16, column).Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)

	local list = Instance.new("ScrollingFrame")
	list.Position = UDim2.fromOffset(0, HEADER_HEIGHT)
	list.Size = UDim2.new(1, 0, 1, -HEADER_HEIGHT)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarThickness = 4
	list.Parent = column

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, GAP)
	layout.SortOrder = Enum.SortOrder.Name
	layout.Parent = list

	-- Sem a folga, a borda do cartão marcado é cortada pela lista
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, GAP / 2)
	padding.PaddingLeft = UDim.new(0, GAP / 2)
	padding.PaddingRight = UDim.new(0, GAP)
	padding.Parent = list

	return list
end

local function createDeployButton(parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = "Deploy"
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Position = UDim2.fromScale(0.5, 1)
	button.Size = DEPLOY_SIZE
	button.Font = Enum.Font.GothamBold
	button.TextColor3 = TEXT_COLOR
	button.TextSize = 22
	button.Parent = parent

	Instance.new("UICorner").Parent = button

	return button
end

local function refreshSelection(self: LoadoutScreen)
	for slot, cards in self._cards do
		for weaponId, card in cards do
			LoadoutCard.setSelected(card, self._selection[slot] == weaponId)
		end
	end
end

local function addWeaponCards(self: LoadoutScreen, slot: WeaponConfig.Slot, list: Instance)
	self._cards[slot] = {}

	for weaponId, weapon in WeaponConfig.Weapons do
		if weapon.Slot ~= slot then
			continue
		end

		local card = LoadoutCard.createWeapon(weapon, list)
		self._cards[slot][weaponId] = card
		table.insert(
			self._connections,
			card.Activated:Connect(function()
				self._selection[slot] = weaponId
				refreshSelection(self)
			end)
		)
	end
end

function LoadoutScreen.new(playerGui: Instance): LoadoutScreen
	local screen = Instance.new("ScreenGui")
	screen.Name = "Loadout"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = DISPLAY_ORDER
	screen.Enabled = false
	screen.Parent = playerGui

	local panel = createPanel(createBackdrop(screen))
	createLabel("Loadout", 22, panel).Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)

	local messageLabel = createLabel("", 14, panel)
	messageLabel.AnchorPoint = Vector2.new(0, 1)
	messageLabel.Position = UDim2.new(0, 0, 1, -(DEPLOY_SIZE.Y.Offset + GAP))
	messageLabel.Size = UDim2.new(1, 0, 0, MESSAGE_HEIGHT)

	local self = setmetatable({
		_screen = screen,
		_deployButton = createDeployButton(panel),
		_messageLabel = messageLabel,
		_cards = {},
		_selection = table.clone(WeaponConfig.DefaultLoadout),
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutScreen)

	addWeaponCards(self, "Primary", createColumn("Primary", 1, panel))
	addWeaponCards(self, "Secondary", createColumn("Secondary", 2, panel))
	LoadoutCard.createLocked("Locked", "Coming soon", createColumn("Construction", 3, panel))
	self:setCountdown(0)

	return self
end

function LoadoutScreen.open(self: LoadoutScreen, selection: WeaponConfig.Loadout)
	self._selection = table.clone(selection)
	self._messageLabel.Text = ""
	refreshSelection(self)
	self._screen.Enabled = true
end

function LoadoutScreen.close(self: LoadoutScreen)
	self._screen.Enabled = false
end

function LoadoutScreen.isOpen(self: LoadoutScreen): boolean
	return self._screen.Enabled
end

function LoadoutScreen.getSelection(self: LoadoutScreen): WeaponConfig.Loadout
	return table.clone(self._selection)
end

-- Enquanto faltar tempo, o "Deploy" fica desativado e mostra a contagem
function LoadoutScreen.setCountdown(self: LoadoutScreen, remainingSeconds: number)
	local isReady = remainingSeconds <= 0
	local button = self._deployButton

	button.Active = isReady
	button.AutoButtonColor = isReady
	button.BackgroundColor3 = if isReady then DEPLOY_COLOR else DISABLED_COLOR
	button.Text = if isReady then "Deploy" else `Deploy ({math.ceil(remainingSeconds)})`
end

-- Pedido em andamento: o "Deploy" fica desativado até o personagem nascer ou a contagem voltar
function LoadoutScreen.setDeploying(self: LoadoutScreen)
	local button = self._deployButton

	self._messageLabel.Text = ""
	button.Active = false
	button.AutoButtonColor = false
	button.BackgroundColor3 = DISABLED_COLOR
	button.Text = "Deploying..."
end

function LoadoutScreen.setMessage(self: LoadoutScreen, message: string)
	self._messageLabel.Text = message
end

function LoadoutScreen.onDeployPressed(self: LoadoutScreen, callback: () -> ())
	table.insert(
		self._connections,
		self._deployButton.Activated:Connect(function()
			if self._deployButton.Active then
				callback()
			end
		end)
	)
end

function LoadoutScreen.Destroy(self: LoadoutScreen)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return LoadoutScreen

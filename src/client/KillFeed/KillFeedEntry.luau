--!strict
-- Uma linha do killfeed: monta os elementos, conta o tempo e sai deslizando para a direita.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotConfig = require(ReplicatedStorage.Shared.BotConfig)
local KillFeedConfig = require(ReplicatedStorage.Shared.KillFeedConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local ROW_HEIGHT = 26
local ROW_COLOR = Color3.fromRGB(20, 26, 38)
local ROW_TRANSPARENCY = 0.3
local ROW_CORNER_RADIUS = UDim.new(0, 4)
local SIDE_PADDING = UDim.new(0, 8)
local ITEM_SPACING = UDim.new(0, 8)
local ICON_SIZE = UDim2.fromOffset(44, 18)
local TEXT_SIZE = 14
local WEAPON_TEXT_COLOR = Color3.new(1, 1, 1)
local RESTING_POSITION = UDim2.fromScale(1, 0)
-- Além da própria largura, cobre a margem da lista e a área fora da zona segura do aparelho
local EXIT_EXTRA_DISTANCE = 120

type ExitListener = (entry: any) -> ()

type State = {
	_slot: Frame,
	_row: Frame,
	_spring: SpringModule.Spring<UDim2>,
	_expireThread: thread?,
	_isExiting: boolean,
	_onExit: ExitListener,
}

local KillFeedEntry = {}
KillFeedEntry.__index = KillFeedEntry

export type KillFeedEntry = typeof(setmetatable({} :: State, KillFeedEntry))

local function createText(text: string, color: Color3, order: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.LayoutOrder = order
	label.Size = UDim2.fromScale(0, 1)
	label.AutomaticSize = Enum.AutomaticSize.X
	label.BackgroundTransparency = 1
	label.FontFace = UiConfig.Font
	label.Text = text
	label.TextColor3 = color
	label.TextSize = TEXT_SIZE
	label.Parent = parent

	return label
end

-- Nomes curtos ficam compactos; só os longos são cortados, para a linha não cobrir a mira
local function createName(name: string, color: Color3, order: number, parent: Instance)
	local label = createText(name, color, order, parent)
	label.TextTruncate = Enum.TextTruncate.AtEnd

	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(KillFeedConfig.MaxNameWidth, math.huge)
	constraint.Parent = label
end

local function createBotTag(order: number, parent: Instance)
	local style = KillFeedConfig.BotTag
	local label = createText(BotConfig.Label, style.Color, order, parent)
	label.TextSize = style.TextSize
end

local function createWeapon(weaponId: string, order: number, parent: Instance)
	local style = (KillFeedConfig.Weapons :: any)[weaponId]
	if not style or style.IconId == "" then
		local weapon = WeaponConfig.Weapons[weaponId]
		-- O que não é arma do WeaponConfig traz o nome no próprio estilo
		local styleName = if style then style.DisplayName else nil
		local text = styleName or (if weapon then weapon.DisplayName else weaponId)
		createText(text, WEAPON_TEXT_COLOR, order, parent)
		return
	end

	local icon = Instance.new("ImageLabel")
	icon.LayoutOrder = order
	icon.Size = ICON_SIZE
	icon.BackgroundTransparency = 1
	icon.Image = style.IconId
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = parent
end

-- A faixa escura, alinhada à direita e com a largura do conteúdo
local function createRow(data: KillFeedConfig.Entry, parent: Instance): Frame
	local row = Instance.new("Frame")
	row.AnchorPoint = Vector2.new(1, 0)
	row.Position = RESTING_POSITION
	row.Size = UDim2.fromScale(0, 1)
	row.AutomaticSize = Enum.AutomaticSize.X
	row.BackgroundColor3 = ROW_COLOR
	row.BackgroundTransparency = ROW_TRANSPARENCY
	row.BorderSizePixel = 0

	local corner = Instance.new("UICorner")
	corner.CornerRadius = ROW_CORNER_RADIUS
	corner.Parent = row

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = SIDE_PADDING
	padding.PaddingRight = SIDE_PADDING
	padding.Parent = row

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = ITEM_SPACING
	layout.Parent = row

	createName(data.killerName, data.killerColor, 1, row)
	if data.isKillerBot then
		createBotTag(2, row)
	end
	createWeapon(data.weaponId, 3, row)
	createName(data.victimName, data.victimColor, 4, row)
	if data.isVictimBot then
		createBotTag(5, row)
	end
	row.Parent = parent

	return row
end

-- onExit é chamado uma única vez, quando a linha começa a sair
function KillFeedEntry.new(
	data: KillFeedConfig.Entry,
	order: number,
	parent: Instance,
	onExit: ExitListener
): KillFeedEntry
	-- O UIListLayout posiciona este frame; só a faixa dentro dele se move
	local slot = Instance.new("Frame")
	slot.LayoutOrder = order
	slot.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	slot.BackgroundTransparency = 1

	local self = setmetatable({
		_slot = slot,
		_row = createRow(data, slot),
		_spring = SpringModule.new(RESTING_POSITION, KillFeedConfig.ExitSpring),
		_expireThread = nil :: thread?,
		_isExiting = false,
		_onExit = onExit,
	}, KillFeedEntry)

	slot.Parent = parent
	self._expireThread = task.delay(KillFeedConfig.Duration, function()
		-- Uma thread não pode cancelar a si mesma em dismiss
		self._expireThread = nil
		self:dismiss()
	end)

	return self
end

local function cancelExpiration(self: KillFeedEntry)
	if self._expireThread then
		task.cancel(self._expireThread)
		self._expireThread = nil
	end
end

function KillFeedEntry.dismiss(self: KillFeedEntry)
	if self._isExiting then
		return
	end

	self._isExiting = true
	cancelExpiration(self)
	self._onExit(self)

	self._spring:Bind(function(position)
		self._row.Position = position

		if self._spring:IsAtRest() then
			self:Destroy()
		end
	end)

	-- AbsoluteSize já vem escalado, e o Offset é escalado de novo pelo contêiner
	local width = self._row.AbsoluteSize.X / ScreenScaleModule.getScale()
	local exitDistance = width + EXIT_EXTRA_DISTANCE
	self._spring:SetTarget(RESTING_POSITION + UDim2.fromOffset(exitDistance, 0))
end

function KillFeedEntry.Destroy(self: KillFeedEntry)
	cancelExpiration(self)
	self._spring:Destroy()
	self._slot:Destroy()
end

return KillFeedEntry

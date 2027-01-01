--!strict
-- Ícone do boost de XP: o selo, o tempo restante e, ao lado, a explicação ou o anúncio da Ração.
-- Fica dentro do contador de terra e some, muda de lugar e de tamanho com ele. Nenhum elemento é
-- botão nem Active, então o toque passa por eles.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)
local XpBoostConfig = require(ReplicatedStorage.Shared.XpBoostConfig)
local XpBoostServiceClient = require(script.Parent.XpBoostServiceClient)

local CONFIG = XpBoostConfig.Hud
local MIN_WAIT = 0.05 -- entre duas leituras do tempo

type State = {
	_root: Frame,
	_time: TextLabel,
	_explanation: Frame,
	_explanationText: TextLabel,
	_connections: { RBXScriptConnection },
	_timeThread: thread?,
	_hideThread: thread?, -- ativa durante a explicação automática ou um anúncio
	_announcement: string?, -- o que está na tela
	_announcements: { string }, -- à espera do ícone
	_source: XpBoostConfig.Source?,
	_buyerName: string,
	_isOnScreen: boolean, -- o contador de terra está visível
	_isAnnouncePending: boolean,
	_isHovered: boolean,
}

local XpBoostHud = {}
XpBoostHud.__index = XpBoostHud

export type XpBoostHud = typeof(setmetatable({} :: State, XpBoostHud))

local function createText(name: string, text: string, parent: Instance): TextLabel
	local label = SettingsElements.createLabel(text, CONFIG.TextSize, parent)
	label.Name = name
	label.FontFace = UiConfig.Font

	return label
end

local function createRoot(parent: Instance): Frame
	local width = CONFIG.BadgeWidth + CONFIG.Gap + CONFIG.TimeWidth
	local root = SettingsElements.createFrame(UiConfig.BodyColor, 1, parent)
	root.Name = "XpBoost"
	root.AnchorPoint = Vector2.new(0, 1)
	root.Position = UDim2.fromOffset(0, -CONFIG.Gap)
	root.Size = UDim2.fromOffset(width, CONFIG.Height)
	root.Visible = false

	return root
end

local function createBadge(parent: Instance)
	local badge = SettingsElements.createCard(SettingsConfig.Menu.AccentColor, parent)
	badge.Name = "Badge"
	badge.Size = UDim2.new(0, CONFIG.BadgeWidth, 1, 0)

	local label = createText("Label", CONFIG.Text, badge)
	label.Size = UDim2.fromScale(1, 1)
	label.TextColor3 = UiConfig.DarkTextColor
	label.TextXAlignment = Enum.TextXAlignment.Center
end

local function createTime(parent: Instance): TextLabel
	local label = createText("Time", "", parent)
	label.Position = UDim2.fromOffset(CONFIG.BadgeWidth + CONFIG.Gap, 0)
	label.Size = UDim2.new(0, CONFIG.TimeWidth, 1, 0)
	label.TextStrokeTransparency = CONFIG.TextStrokeTransparency

	return label
end

-- À direita do tempo, crescendo para cima
local function createExplanation(parent: Instance): (Frame, TextLabel)
	local size = CONFIG.ExplanationSize
	local panel =
		SettingsElements.createFrame(UiConfig.BodyColor, CONFIG.ExplanationTransparency, parent)
	panel.Name = "Explanation"
	panel.AnchorPoint = Vector2.new(0, 1)
	panel.Position = UDim2.new(1, CONFIG.Gap, 1, -CONFIG.ExplanationRaise)
	panel.Size = UDim2.fromOffset(size.X, size.Y)
	panel.Visible = false
	SettingsElements.addCorner(panel)
	SettingsElements.addBorder(UiConfig.BorderColor, panel)

	local label = createText("Label", "", panel)
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return panel, label
end

-- Sem os segundos nos tempos longos: "100:00" não caberia
local function formatTime(seconds: number): string
	if seconds >= XpBoostConfig.HoursFormatFrom then
		return string.format("%dh%02d", seconds // 3600, seconds % 3600 // 60)
	end

	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

local function cutName(name: string): string
	local maxLength = XpBoostConfig.NameMaxLength
	if (utf8.len(name) or #name) <= maxLength then
		return name
	end

	-- Sobram duas letras para os pontos
	local cutAt = utf8.offset(name, maxLength - 1) :: number

	return string.sub(name, 1, cutAt - 1) .. ".."
end

local function fillName(template: string, name: string): string
	-- Por função: um "%" no nome não é lido como captura
	return (string.gsub(template, "{name}", function()
		return cutName(name)
	end))
end

local function refreshExplanation(self: XpBoostHud)
	local announcement = self._announcement
	local size = CONFIG.ExplanationSize
	local height = if announcement then CONFIG.AnnouncementHeight else size.Y
	local template = if self._source then XpBoostConfig.Explanations[self._source] else ""

	self._explanation.Size = UDim2.fromOffset(size.X, height)
	self._explanationText.Text = announcement or fillName(template, self._buyerName)
	self._explanation.Visible = self._isHovered or self._hideThread ~= nil
end

local function stopAutomatic(self: XpBoostHud)
	if self._hideThread then
		task.cancel(self._hideThread)
		self._hideThread = nil
	end
	self._announcement = nil
end

local function stopTime(self: XpBoostHud)
	if self._timeThread then
		task.cancel(self._timeThread)
		self._timeThread = nil
	end
end

-- Muda o texto só quando o segundo vira
local function startTime(self: XpBoostHud, endsAt: number)
	stopTime(self)
	self._timeThread = task.spawn(function()
		while true do
			local remaining = math.max(endsAt - workspace:GetServerTimeNow(), 0)
			self._time.Text = formatTime(math.ceil(remaining))
			task.wait(math.max(remaining % 1, MIN_WAIT))
		end
	end)
end

-- O boost ou um anúncio podem chegar antes de o ícone aparecer: esperam por ele. Um anúncio por
-- vez, sempre no lugar da explicação automática
local function tryAnnounce(self: XpBoostHud)
	if not self._isOnScreen or not self._root.Visible or self._announcement then
		return
	end

	local announcement = table.remove(self._announcements, 1)
	local isExplaining = self._isAnnouncePending and self._source == "Personal"
	if not announcement and not isExplaining then
		return
	end

	stopAutomatic(self)
	self._isAnnouncePending = false
	self._announcement = announcement
	self._hideThread = task.delay(CONFIG.ExplanationDuration, function()
		self._hideThread = nil
		self._announcement = nil
		tryAnnounce(self)
		refreshExplanation(self)
	end)
	refreshExplanation(self)
end

-- Só com mouse: no toque, MouseEnter também dispara
local function setHovered(self: XpBoostHud, isHovered: boolean)
	local hasMouse = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	self._isHovered = isHovered and hasMouse
	refreshExplanation(self)
end

function XpBoostHud.new(parent: Instance): XpBoostHud
	local root = createRoot(parent)
	createBadge(root)
	local explanation, explanationText = createExplanation(root)

	local self = setmetatable({
		_root = root,
		_time = createTime(root),
		_explanation = explanation,
		_explanationText = explanationText,
		_connections = {} :: { RBXScriptConnection },
		_timeThread = nil :: thread?,
		_hideThread = nil :: thread?,
		_announcement = nil :: string?,
		_announcements = {} :: { string },
		_source = nil :: XpBoostConfig.Source?,
		_buyerName = "",
		_isOnScreen = false,
		_isAnnouncePending = false,
		_isHovered = false,
	}, XpBoostHud)
	table.insert(
		self._connections,
		root.MouseEnter:Connect(function()
			setHovered(self, true)
		end)
	)
	table.insert(
		self._connections,
		root.MouseLeave:Connect(function()
			setHovered(self, false)
		end)
	)

	return self
end

-- nil com o relógio parado: o ícone some
function XpBoostHud.show(self: XpBoostHud, state: XpBoostServiceClient.State?)
	local source = if state then state.source else nil
	if self._source == "Ration" and source ~= "Ration" then
		-- A Ração acabou: o que ainda esperava não vale mais
		table.clear(self._announcements)
		stopAutomatic(self)
	elseif self._source ~= source and not self._announcement then
		stopAutomatic(self)
	end
	self._source = source
	self._buyerName = if state then state.buyerName or "" else ""
	self._root.Visible = state ~= nil
	refreshExplanation(self)
	if not state then
		stopTime(self)
		setHovered(self, false)
		return
	end

	startTime(self, state.endsAt)
	tryAnnounce(self)
end

-- Mostra o anúncio por alguns segundos, depois dos que já esperam
function XpBoostHud.queueAnnouncement(self: XpBoostHud, name: string, isExtra: boolean)
	local text = fillName(XpBoostConfig.Announcement, name)
	table.insert(
		self._announcements,
		if isExtra then text .. XpBoostConfig.ExtraAnnouncement else text
	)
	tryAnnounce(self)
end

-- Mostra a explicação por alguns segundos, assim que o ícone estiver na tela
function XpBoostHud.announce(self: XpBoostHud)
	self._isAnnouncePending = true
	tryAnnounce(self)
end

-- Sumindo com o cursor em cima, o MouseLeave pode não vir
function XpBoostHud.setOnScreen(self: XpBoostHud, isOnScreen: boolean)
	self._isOnScreen = isOnScreen
	if not isOnScreen then
		setHovered(self, false)
	end
	tryAnnounce(self)
end

function XpBoostHud.Destroy(self: XpBoostHud)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	stopTime(self)
	stopAutomatic(self)
	table.clear(self._announcements)
	self._root:Destroy()
end

return XpBoostHud

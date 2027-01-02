--!strict
-- Área com rolagem horizontal da trilha de níveis. No toque, a trilha é arrastada; com mouse e
-- teclado, rola pelas setas das pontas e pela roda do mouse, que quem usa repassa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local screenConfig = LoadoutConfig.Screen
local config = screenConfig.Track

-- Sem a folga, a área corta o contorno do cartão visto
local BORDER = screenConfig.ViewedBorderThickness
-- Largura reservada a cada seta, com o vão até os cartões
local ARROW_SPACE = config.ArrowWidth + config.Gap
local MIN_SCROLL = 0.5 -- em pixels da tela; menos que isso é arredondamento

export type Options = {
	size: Vector2, -- medida de desenho da área inteira
	contentWidth: number, -- medida de desenho do que rola
	step: number, -- quanto um clique na seta ou um passo da roda anda, em medida de desenho
}

type State = {
	_options: Options,
	_root: Frame,
	_list: ScrollingFrame,
	_content: Frame,
	_previousButton: TextButton,
	_nextButton: TextButton,
	_viewportWidth: number,
	_centerX: number?, -- último ponto pedido para o meio, até o jogador rolar pelas setas ou pela roda
	_isTouch: boolean,
	_connections: { RBXScriptConnection },
}

local LoadoutTrackScroller = {}
LoadoutTrackScroller.__index = LoadoutTrackScroller

export type LoadoutTrackScroller = typeof(setmetatable({} :: State, LoadoutTrackScroller))

local function createRoot(size: Vector2, parent: Instance): Frame
	local root = Instance.new("Frame")
	root.Name = "Track"
	root.Size = UDim2.fromOffset(size.X, size.Y)
	root.BackgroundTransparency = 1
	root.Parent = parent

	return root
end

local function createList(options: Options, root: Instance): ScrollingFrame
	local list = Instance.new("ScrollingFrame")
	list.Name = "Columns"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.CanvasSize = UDim2.fromOffset(options.contentWidth + BORDER * 2, 0)
	list.ScrollingDirection = Enum.ScrollingDirection.X
	-- Sem barra: mesmo com espessura 0, o Roblox ainda desenha um risco de 1 px
	list.ScrollBarThickness = 0
	list.ScrollBarImageTransparency = 1
	list.Selectable = false
	list.Parent = root

	return list
end

local function createContent(options: Options, list: Instance): Frame
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Position = UDim2.fromOffset(BORDER, BORDER)
	content.Size = UDim2.fromOffset(options.contentWidth, options.size.Y)
	content.BackgroundTransparency = 1
	content.Parent = list

	return content
end

local function createArrow(text: string, isAtRight: boolean, root: Instance): TextButton
	local edge = if isAtRight then 1 else 0
	local button = SettingsElements.createButton(text, root)
	button.Name = if isAtRight then "Next" else "Previous"
	button.AnchorPoint = Vector2.new(edge, 0)
	-- Da altura dos cartões: ao lado dos nós não há o que tocar
	button.Position = UDim2.new(edge, 0, 0, config.CardsTop)
	button.Size = UDim2.new(0, config.ArrowWidth, 1, -config.CardsTop)
	button.BackgroundColor3 = ui.CardColor
	button.TextSize = config.ArrowTextSize
	button.Visible = false

	return button
end

-- A rolagem é em pixels da tela, e a janela é ampliada em telas grandes
local function getPixelScale(self: LoadoutTrackScroller): number
	local width = self._list.AbsoluteSize.X

	return if width > 0 then width / (self._viewportWidth + BORDER * 2) else 1
end

local function getMaxScroll(self: LoadoutTrackScroller): number
	return math.max(0, self._list.AbsoluteCanvasSize.X - self._list.AbsoluteWindowSize.X)
end

local function setArrowEnabled(button: TextButton, isEnabled: boolean)
	button.Active = isEnabled
	button.AutoButtonColor = isEnabled
	button.BackgroundColor3 = if isEnabled then ui.CardColor else ui.DisabledButtonColor
	button.TextColor3 = if isEnabled then menu.TextColor else ui.MutedTextColor
end

-- A seta de uma ponta apaga quando a trilha já está nela
local function refreshArrows(self: LoadoutTrackScroller)
	local position = self._list.CanvasPosition.X
	setArrowEnabled(self._previousButton, position > MIN_SCROLL)
	setArrowEnabled(self._nextButton, position < getMaxScroll(self) - MIN_SCROLL)
end

-- Com mouse e teclado, as setas tiram um pedaço de cada ponta da área e o arrasto fica desligado
local function applyInputMode(self: LoadoutTrackScroller)
	local hasArrows = self:canScroll() and not self._isTouch
	local reserved = if hasArrows then ARROW_SPACE else 0
	local size = self._options.size
	self._viewportWidth = size.X - reserved * 2
	self._previousButton.Visible = hasArrows
	self._nextButton.Visible = hasArrows
	self._list.ScrollingEnabled = self._isTouch
	self._list.Position = UDim2.fromOffset(reserved - BORDER, -BORDER)
	self._list.Size = UDim2.fromOffset(self._viewportWidth + BORDER * 2, size.Y + BORDER * 2)
end

function LoadoutTrackScroller.new(options: Options, parent: Instance): LoadoutTrackScroller
	local root = createRoot(options.size, parent)
	local list = createList(options, root)
	local self: LoadoutTrackScroller = setmetatable({
		_options = options,
		_root = root,
		_list = list,
		_content = createContent(options, list),
		_previousButton = createArrow(config.PreviousText, false, root),
		_nextButton = createArrow(config.NextText, true, root),
		_viewportWidth = options.size.X,
		_centerX = nil :: number?,
		_isTouch = false,
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutTrackScroller)

	local function refresh()
		refreshArrows(self)
	end
	-- Recém-criada ou recém-mostrada, a área ainda não tem medida na tela: o pedido é refeito quando
	-- ela chega
	local function onWindowResized()
		if self._centerX then
			self:scrollToCenter(self._centerX)
		end
		refresh()
	end
	self._connections = {
		self._previousButton.Activated:Connect(function()
			self:scrollSteps(-1)
		end),
		self._nextButton.Activated:Connect(function()
			self:scrollSteps(1)
		end),
		list:GetPropertyChangedSignal("CanvasPosition"):Connect(refresh),
		list:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(refresh),
		list:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(onWindowResized),
		TouchInput.observe(function(isTouch)
			self._isTouch = isTouch
			applyInputMode(self)
		end),
	}
	refresh()

	return self
end

-- A área inteira, que quem cria posiciona
function LoadoutTrackScroller.getObject(self: LoadoutTrackScroller): Frame
	return self._root
end

-- Onde a trilha é desenhada, em medidas de desenho a partir do canto dela
function LoadoutTrackScroller.getContent(self: LoadoutTrackScroller): Frame
	return self._content
end

function LoadoutTrackScroller.canScroll(self: LoadoutTrackScroller): boolean
	return self._options.contentWidth > self._options.size.X
end

-- Deixa no meio da área o ponto a x da borda esquerda do conteúdo, em medida de desenho. O Roblox
-- limita a rolagem ao fim da trilha
function LoadoutTrackScroller.scrollToCenter(self: LoadoutTrackScroller, x: number)
	local target = math.max(0, x - self._viewportWidth / 2)
	self._centerX = x
	self._list.CanvasPosition = Vector2.new(target * getPixelScale(self), 0)
end

-- Passos das setas e da roda do mouse: positivo anda para o fim da trilha. No toque vale o arrasto
function LoadoutTrackScroller.scrollSteps(self: LoadoutTrackScroller, steps: number)
	if self._isTouch or not self:canScroll() then
		return
	end

	self._centerX = nil
	local distance = steps * self._options.step * getPixelScale(self)
	local position = math.clamp(self._list.CanvasPosition.X + distance, 0, getMaxScroll(self))
	self._list.CanvasPosition = Vector2.new(position, 0)
end

function LoadoutTrackScroller.Destroy(self: LoadoutTrackScroller)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._root:Destroy()
end

return LoadoutTrackScroller

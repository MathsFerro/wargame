--!strict
-- Na tela: a moldura do zoom, a barra de progresso abaixo da mira e o "Fire" e o "Zoom" do toque.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BinocularsConfig = require(ReplicatedStorage.Shared.BinocularsConfig)
local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local TouchButtonLayout = require(script.Parent.Parent.Input.TouchButtonLayout)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local createRoundButton = require(script.Parent.Parent.Input.createRoundButton)

type State = {
	_screens: { ScreenGui },
	_connections: { RBXScriptConnection },
	_frameScreen: ScreenGui,
	_controls: ScreenGui,
	_fireButton: TextButton,
	_zoomButton: TextButton,
	_lens: Frame,
	_track: Frame,
	_fill: Frame,
}

local BinocularsHud = {}
BinocularsHud.__index = BinocularsHud

export type BinocularsHud = typeof(setmetatable({} :: State, BinocularsHud))

local function createScreen(
	name: string,
	insets: Enum.ScreenInsets,
	displayOrder: number,
	parent: Instance
): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = name
	screen.ResetOnSpawn = false
	screen.ScreenInsets = insets
	screen.DisplayOrder = displayOrder
	screen.Parent = parent

	return screen
end

-- Um visor arredondado, com o contorno grosso cobrindo o resto da tela
local function createLens(parent: Instance): Frame
	local config = BinocularsConfig.Frame

	local lens = Instance.new("Frame")
	lens.Name = "Lens"
	lens.AnchorPoint = Vector2.one / 2
	lens.Position = UDim2.fromScale(0.5, 0.5)
	lens.SizeConstraint = Enum.SizeConstraint.RelativeYY
	lens.Size = UDim2.fromScale(config.LensSize.X, config.LensSize.Y)
	lens.BackgroundTransparency = 1
	lens.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = lens

	local mask = Instance.new("UIStroke")
	mask.Color = config.Color
	mask.Thickness = config.MaskThickness
	mask.Parent = lens

	return lens
end

local function createBar(color: Color3, parent: Instance): Frame
	local bar = Instance.new("Frame")
	bar.BackgroundColor3 = color
	bar.BorderSizePixel = 0
	bar.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = bar

	return bar
end

local function createTrack(parent: Instance): Frame
	local config = BinocularsConfig.Bar
	local track = createBar(config.TrackColor, parent)
	track.Name = "MarkProgress"
	track.AnchorPoint = Vector2.new(0.5, 0)
	track.Position = UDim2.new(0.5, 0, 0.5, config.OffsetY)
	track.Size = UDim2.fromOffset(config.Width, config.Height)
	track.BackgroundTransparency = config.TrackTransparency
	track.Visible = false

	local outline = Instance.new("UIStroke")
	outline.Color = config.OutlineColor
	outline.Thickness = config.OutlineThickness
	outline.Parent = track

	return track
end

function BinocularsHud.new(playerGui: Instance): BinocularsHud
	-- A moldura fica abaixo do resto do HUD
	local frameScreen = createScreen("BinocularsFrame", Enum.ScreenInsets.None, -1, playerGui)
	frameScreen.Enabled = false
	local lens = createLens(frameScreen)

	-- Tela inteira, para o centro da barra coincidir com o da mira
	local barScreen = createScreen("BinocularsBar", Enum.ScreenInsets.None, 0, playerGui)
	local track = createTrack(ScreenScaleModule.createRoot(barScreen))

	local controls =
		createScreen("BinocularsControls", Enum.ScreenInsets.DeviceSafeInsets, 0, playerGui)
	controls.Enabled = false
	local touch = InventoryConfig.TouchButtons
	local fireButton = createRoundButton("Fire", touch.FireSize, touch.FirePosition, controls)
	local zoom = BinocularsConfig.ZoomButton
	local zoomButton = createRoundButton("Zoom", zoom.Size, zoom.Position, controls)

	return setmetatable({
		_screens = { frameScreen, barScreen, controls },
		_connections = {
			TouchInput.observe(function(isTouch)
				fireButton.Visible = isTouch
				zoomButton.Visible = isTouch
			end),
			TouchButtonLayout.observe(fireButton, touch.FirePosition),
			TouchButtonLayout.observe(zoomButton, zoom.Position),
		},
		_frameScreen = frameScreen,
		_controls = controls,
		_fireButton = fireButton,
		_zoomButton = zoomButton,
		_lens = lens,
		_track = track,
		_fill = createBar(BinocularsConfig.Bar.Color, track),
	}, BinocularsHud)
end

function BinocularsHud.onFirePressed(self: BinocularsHud, callback: (input: InputObject) -> ())
	local connection = self._fireButton.InputBegan:Connect(function(input)
		local inputType = input.UserInputType
		local isPress = inputType == Enum.UserInputType.Touch
			or inputType == Enum.UserInputType.MouseButton1

		-- Um dedo que só passa por cima, ao virar a câmera, não marca
		if isPress and input.UserInputState == Enum.UserInputState.Begin then
			callback(input)
		end
	end)
	table.insert(self._connections, connection)
end

function BinocularsHud.onZoomPressed(self: BinocularsHud, callback: () -> ())
	table.insert(self._connections, self._zoomButton.Activated:Connect(callback))
end

-- O "Fire" e o "Zoom" só aparecem com o Binóculo na mão
function BinocularsHud.setHolding(self: BinocularsHud, isHolding: boolean)
	self._controls.Enabled = isHolding
end

-- progress de 0 a 1: a moldura se fecha em volta da visão conforme o zoom entra
function BinocularsHud.setZoomProgress(self: BinocularsHud, progress: number)
	local config = BinocularsConfig.Frame
	local size = config.LensSize * (1 + (config.StartScale - 1) * (1 - progress))
	self._lens.Size = UDim2.fromScale(size.X, size.Y)
	self._frameScreen.Enabled = progress > 0.01
end

-- progress de 0 a 1; vazia, a barra não aparece
function BinocularsHud.setProgress(self: BinocularsHud, progress: number)
	self._track.Visible = progress > 0
	self._fill.Size = UDim2.fromScale(math.clamp(progress, 0, 1), 1)
end

function BinocularsHud.Destroy(self: BinocularsHud)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)

	for _, screen in self._screens do
		screen:Destroy()
	end
	table.clear(self._screens)
end

return BinocularsHud

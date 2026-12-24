--!strict
-- UI provisória da arma: botões, mira, contador de munição e marcador de acerto.

local TouchInput = require(script.Parent.Parent.Input.TouchInput)

local HIT_MARKER_DURATION = 0.15
local TEXT_COLOR = Color3.new(1, 1, 1)
local BUTTON_COLOR = Color3.new(0, 0, 0)
local BUTTON_TRANSPARENCY = 0.5
local CENTER = Vector2.new(0.5, 0.5)

-- Distâncias do canto inferior direito: à esquerda do botão de pulo do Roblox no celular e abaixo
-- dele no tablet, deixando o canto superior direito livre para o killfeed
local FIRE_BUTTON_SIZE = 80
local FIRE_BUTTON_POSITION = UDim2.new(1, -110, 1, -8)
local RELOAD_BUTTON_SIZE = 60
local RELOAD_BUTTON_POSITION = UDim2.new(1, -206, 1, -8)
local AIM_BUTTON_SIZE = 60
-- Logo acima do botão de recarga
local AIM_BUTTON_POSITION = UDim2.new(1, -206, 1, -76)

type State = {
	_screens: { ScreenGui },
	_connections: { RBXScriptConnection },
	_aimScreen: ScreenGui,
	_controls: ScreenGui,
	_fireButton: TextButton,
	_reloadButton: TextButton,
	_aimButton: TextButton,
	_crosshair: TextLabel,
	_ammoLabel: TextLabel,
	_hitMarker: TextLabel,
	_hitCount: number,
}

local WeaponHud = {}
WeaponHud.__index = WeaponHud

export type WeaponHud = typeof(setmetatable({} :: State, WeaponHud))

local function createScreen(name: string, parent: Instance): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = name
	screen.ResetOnSpawn = false
	screen.Parent = parent

	return screen
end

local function createLabel(text: string, size: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.AnchorPoint = CENTER
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromOffset(size * 6, size)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = TEXT_COLOR
	label.TextSize = size
	label.TextStrokeTransparency = 0.5
	label.Parent = parent

	return label
end

local function createButton(
	text: string,
	size: number,
	position: UDim2,
	parent: Instance
): TextButton
	local button = Instance.new("TextButton")
	button.Name = text
	button.AnchorPoint = Vector2.one
	button.Position = position
	button.Size = UDim2.fromOffset(size, size)
	button.BackgroundColor3 = BUTTON_COLOR
	button.BackgroundTransparency = BUTTON_TRANSPARENCY
	button.Font = Enum.Font.GothamBold
	button.Text = text
	button.TextColor3 = TEXT_COLOR
	button.TextSize = 16
	button.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = button

	return button
end

-- Agrupa os botões de toque para escondê-los sem afetar o contador de munição
local function createTouchContainer(parent: Instance): Frame
	local container = Instance.new("Frame")
	container.Name = "TouchButtons"
	container.Size = UDim2.fromScale(1, 1)
	container.BackgroundTransparency = 1
	container.Parent = parent

	return container
end

function WeaponHud.new(playerGui: Instance): WeaponHud
	-- A mira usa a tela inteira para coincidir com o centro da câmera
	local aimScreen = createScreen("WeaponAim", playerGui)
	aimScreen.ScreenInsets = Enum.ScreenInsets.None
	local crosshair = createLabel("+", 24, aimScreen)
	local hitMarker = createLabel("X", 32, aimScreen)
	hitMarker.Visible = false

	-- Os controles respeitam a área segura do aparelho
	local controls = createScreen("WeaponControls", playerGui)
	local ammoLabel = createLabel("", 20, controls)
	-- Acima da barra de itens do Roblox
	ammoLabel.Position = UDim2.new(0.5, 0, 1, -90)

	local touchButtons = createTouchContainer(controls)
	local touchConnection = TouchInput.observe(function(isTouch)
		touchButtons.Visible = isTouch
	end)

	return setmetatable({
		_screens = { aimScreen, controls },
		_connections = { touchConnection },
		_aimScreen = aimScreen,
		_controls = controls,
		_fireButton = createButton("Fire", FIRE_BUTTON_SIZE, FIRE_BUTTON_POSITION, touchButtons),
		_reloadButton = createButton(
			"Reload",
			RELOAD_BUTTON_SIZE,
			RELOAD_BUTTON_POSITION,
			touchButtons
		),
		_aimButton = createButton("Aim", AIM_BUTTON_SIZE, AIM_BUTTON_POSITION, touchButtons),
		_crosshair = crosshair,
		_ammoLabel = ammoLabel,
		_hitMarker = hitMarker,
		_hitCount = 0,
	}, WeaponHud)
end

function WeaponHud.onFirePressed(self: WeaponHud, callback: (input: InputObject) -> ())
	local connection = self._fireButton.InputBegan:Connect(function(input)
		local inputType = input.UserInputType
		local isPress = inputType == Enum.UserInputType.Touch
			or inputType == Enum.UserInputType.MouseButton1

		-- Um dedo que só passa por cima, ao virar a câmera, não dispara
		if isPress and input.UserInputState == Enum.UserInputState.Begin then
			callback(input)
		end
	end)
	table.insert(self._connections, connection)
end

function WeaponHud.onReloadPressed(self: WeaponHud, callback: () -> ())
	local connection = self._reloadButton.Activated:Connect(function()
		callback()
	end)
	table.insert(self._connections, connection)
end

function WeaponHud.onAimPressed(self: WeaponHud, callback: () -> ())
	local connection = self._aimButton.Activated:Connect(function()
		callback()
	end)
	table.insert(self._connections, connection)
end

-- Só o ponto de mira some: o marcador de acerto continua na mesma tela
function WeaponHud.setAiming(self: WeaponHud, isAiming: boolean)
	self._crosshair.Visible = not isAiming
end

function WeaponHud.setAmmo(
	self: WeaponHud,
	ammo: number,
	magazineSize: number,
	isReloading: boolean
)
	self._ammoLabel.Text = if isReloading then "Reloading..." else `Ammo: {ammo} / {magazineSize}`
end

-- Esconde botões e contador; a mira continua para a ferramenta em uso
function WeaponHud.setStowed(self: WeaponHud, isStowed: boolean)
	self._controls.Enabled = not isStowed
end

-- Morto, não há mira nem o que acionar
function WeaponHud.setAlive(self: WeaponHud, isAlive: boolean)
	self._aimScreen.Enabled = isAlive
	self._fireButton.Visible = isAlive
	self._reloadButton.Visible = isAlive
	self._aimButton.Visible = isAlive
end

function WeaponHud.showHit(self: WeaponHud)
	self._hitCount += 1
	local hit = self._hitCount
	self._hitMarker.Visible = true

	task.delay(HIT_MARKER_DURATION, function()
		if self._hitCount == hit then
			self._hitMarker.Visible = false
		end
	end)
end

function WeaponHud.Destroy(self: WeaponHud)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)

	for _, screen in self._screens do
		screen:Destroy()
	end
	table.clear(self._screens)
end

return WeaponHud

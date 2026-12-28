--!strict
-- UI provisória da arma: botões, marcador de acerto, pente, barra de recarga e efeitos de
-- eliminação. A mira fica no Crosshair.

local AmmoBar = require(script.Parent.AmmoBar)
local EliminationFeedback = require(script.Parent.Elimination.EliminationFeedback)
local HitMarker = require(script.Parent.HitMarker)
local ReloadBar = require(script.Parent.ReloadBar)
local TouchButtonLayout = require(script.Parent.Parent.Input.TouchButtonLayout)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)

local TEXT_COLOR = Color3.new(1, 1, 1)
local BUTTON_COLOR = Color3.new(0, 0, 0)
local BUTTON_TRANSPARENCY = 0.5

-- Distâncias do canto inferior direito no tablet: abaixo do botão de pulo do Roblox, deixando o
-- canto superior direito livre para o killfeed. No celular, o TouchButtonLayout os rearranja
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
	_hitMarker: HitMarker.HitMarker,
	_reloadBar: ReloadBar.ReloadBar,
	_ammoBar: AmmoBar.AmmoBar,
	_eliminationFeedback: EliminationFeedback.EliminationFeedback,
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

-- Agrupa os botões de toque para escondê-los sem afetar o resto da tela
local function createTouchContainer(parent: Instance): Frame
	local container = Instance.new("Frame")
	container.Name = "TouchButtons"
	container.Size = UDim2.fromScale(1, 1)
	container.BackgroundTransparency = 1
	container.Parent = parent

	return container
end

function WeaponHud.new(playerGui: Instance): WeaponHud
	-- O marcador usa a tela inteira para coincidir com o centro da câmera
	local aimScreen = createScreen("WeaponAim", playerGui)
	aimScreen.ScreenInsets = Enum.ScreenInsets.None
	local hitMarker = HitMarker.new(aimScreen)

	-- Os controles respeitam a área segura do aparelho
	local controls = createScreen("WeaponControls", playerGui)

	local touchButtons = createTouchContainer(controls)
	local touchConnection = TouchInput.observe(function(isTouch)
		touchButtons.Visible = isTouch
	end)

	local fireButton = createButton("Fire", FIRE_BUTTON_SIZE, FIRE_BUTTON_POSITION, touchButtons)
	local reloadButton =
		createButton("Reload", RELOAD_BUTTON_SIZE, RELOAD_BUTTON_POSITION, touchButtons)
	local aimButton = createButton("Aim", AIM_BUTTON_SIZE, AIM_BUTTON_POSITION, touchButtons)

	return setmetatable({
		_screens = { aimScreen, controls },
		_connections = {
			touchConnection,
			TouchButtonLayout.observe(fireButton, FIRE_BUTTON_POSITION),
			TouchButtonLayout.observe(reloadButton, RELOAD_BUTTON_POSITION),
			TouchButtonLayout.observe(aimButton, AIM_BUTTON_POSITION),
		},
		_aimScreen = aimScreen,
		_controls = controls,
		_fireButton = fireButton,
		_reloadButton = reloadButton,
		_aimButton = aimButton,
		_hitMarker = hitMarker,
		_reloadBar = ReloadBar.new(aimScreen),
		_ammoBar = AmmoBar.new(aimScreen),
		_eliminationFeedback = EliminationFeedback.new(aimScreen),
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

-- Esconde os botões
function WeaponHud.setStowed(self: WeaponHud, isStowed: boolean)
	self._controls.Enabled = not isStowed
end

-- Morto, não há marcador, anel, caveiras, moedas nem o que acionar
function WeaponHud.setAlive(self: WeaponHud, isAlive: boolean)
	self._aimScreen.Enabled = isAlive
	self._fireButton.Visible = isAlive
	self._reloadButton.Visible = isAlive
	self._aimButton.Visible = isAlive
	-- A sequência de eliminações não sobra para a vida seguinte. Também ao nascer, porque o arame
	-- farpado pode eliminar com o dono morto
	self._eliminationFeedback:reset()
end

function WeaponHud.showHit(self: WeaponHud, isHeadshot: boolean, isElimination: boolean)
	self._hitMarker:show(isHeadshot, isElimination)
end

function WeaponHud.showKill(self: WeaponHud, victimName: string, isHeadshot: boolean)
	self._eliminationFeedback:showKill(victimName, isHeadshot)
end

function WeaponHud.showAssist(self: WeaponHud, victimName: string)
	self._eliminationFeedback:showAssist(victimName)
end

-- progress de 0 a 1; nil sem recarga em andamento
function WeaponHud.setReloadProgress(self: WeaponHud, progress: number?)
	self._reloadBar:setProgress(progress)
end

-- ammo nil esconde o indicador
function WeaponHud.setAmmo(self: WeaponHud, ammo: number?, magazineSize: number)
	self._ammoBar:setAmmo(ammo, magazineSize)
end

function WeaponHud.Destroy(self: WeaponHud)
	self._hitMarker:Destroy()
	self._reloadBar:Destroy()
	self._ammoBar:Destroy()
	self._eliminationFeedback:Destroy()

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

--!strict
-- UI provisória da arma: botões, marcador de acerto, pente, barra de recarga e efeitos de
-- eliminação. A mira fica no Crosshair.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AmmoBar = require(script.Parent.AmmoBar)
local EliminationFeedback = require(script.Parent.Elimination.EliminationFeedback)
local HitMarker = require(script.Parent.HitMarker)
local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local ReloadBar = require(script.Parent.ReloadBar)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local TouchButtonLayout = require(script.Parent.Parent.Input.TouchButtonLayout)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local createRoundButton = require(script.Parent.Parent.Input.createRoundButton)

-- Distâncias do canto inferior direito no tablet: abaixo do botão de pulo do Roblox, deixando o
-- canto superior direito livre para o killfeed. No celular, o TouchButtonLayout os rearranja
local FIRE_BUTTON_SIZE = InventoryConfig.TouchButtons.FireSize
local FIRE_BUTTON_POSITION = InventoryConfig.TouchButtons.FirePosition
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
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Parent = parent

	return screen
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
	local aimRoot = ScreenScaleModule.createRoot(aimScreen)
	local hitMarker = HitMarker.new(aimRoot)

	-- Os controles respeitam a área segura do aparelho
	local controls = createScreen("WeaponControls", playerGui)

	local touchButtons = createTouchContainer(controls)
	local touchConnection = TouchInput.observe(function(isTouch)
		touchButtons.Visible = isTouch
	end)

	local fireButton =
		createRoundButton("Fire", FIRE_BUTTON_SIZE, FIRE_BUTTON_POSITION, touchButtons)
	local reloadButton =
		createRoundButton("Reload", RELOAD_BUTTON_SIZE, RELOAD_BUTTON_POSITION, touchButtons)
	local aimButton = createRoundButton("Aim", AIM_BUTTON_SIZE, AIM_BUTTON_POSITION, touchButtons)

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
		_reloadBar = ReloadBar.new(aimRoot),
		_ammoBar = AmmoBar.new(aimRoot),
		_eliminationFeedback = EliminationFeedback.new(aimRoot),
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

function WeaponHud.showHit(
	self: WeaponHud,
	isHeadshot: boolean,
	isElimination: boolean,
	hasHitShield: boolean
)
	self._hitMarker:show(isHeadshot, isElimination, hasHitShield)
end

function WeaponHud.showKill(self: WeaponHud, victimName: string, isHeadshot: boolean)
	self._eliminationFeedback:showKill(victimName, isHeadshot)
end

function WeaponHud.showAssist(self: WeaponHud, victimName: string)
	self._eliminationFeedback:showAssist(victimName)
end

function WeaponHud.showSupport(self: WeaponHud, source: string, amount: number)
	self._eliminationFeedback:showSupport(source, amount)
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

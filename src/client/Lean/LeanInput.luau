--!strict
-- Para que lado o jogador está pedindo para inclinar: Q e E seguradas ou os botões de toque,
-- que ligam e desligam. Quem decide se dá para inclinar é o controller.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local LeanConfig = require(ReplicatedStorage.Shared.LeanConfig)
local PromptState = require(script.Parent.Parent.Input.PromptState)
local ToggleButton = require(script.Parent.Parent.Input.ToggleButton)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)

local KEY_SIDES: { [Enum.KeyCode]: number } = {
	[LeanConfig.LeftKey] = -1,
	[LeanConfig.RightKey] = 1,
}

type State = {
	_heldSides: { number }, -- na ordem em que as teclas foram apertadas
	_toggledSide: number, -- pelo botão de toque; 0 é desligado
	_buttons: { [number]: ToggleButton.ToggleButton }, -- por lado
}

local LeanInput = {}
LeanInput.__index = LeanInput

export type LeanInput = typeof(setmetatable({} :: State, LeanInput))

local function release(self: LeanInput, side: number)
	local index = table.find(self._heldSides, side)
	if index then
		table.remove(self._heldSides, index)
	end
end

local function setToggled(self: LeanInput, side: number)
	self._toggledSide = side
	for buttonSide, button in self._buttons do
		button:setOn(buttonSide == side)
	end
end

local function createButton(
	self: LeanInput,
	playerGui: Instance,
	side: number,
	options: ToggleButton.Options
)
	local button = ToggleButton.new(playerGui, options)
	button:onPressed(function()
		if not ActionLock.isLocked() then
			setToggled(self, if self._toggledSide == side then 0 else side)
		end
	end)
	self._buttons[side] = button
end

-- Com o martelo na mão, Q e E trocam a construção; com um prompt na tela, a tecla é dele
local function isKeyTaken(keyCode: Enum.KeyCode): boolean
	local character = Players.LocalPlayer.Character
	local hasHammer = character ~= nil
		and character:FindFirstChild(BlockPlacementConfig.ToolName) ~= nil

	return hasHammer or PromptState.isKeyTaken(keyCode)
end

local function watchKeys(self: LeanInput)
	UserInputService.InputBegan:Connect(function(input, isGameProcessed)
		local side = KEY_SIDES[input.KeyCode]
		if not side or isGameProcessed or ActionLock.isLocked() or isKeyTaken(input.KeyCode) then
			return
		end

		release(self, side)
		table.insert(self._heldSides, side)
	end)

	-- Sem filtrar isGameProcessed: a tecla pode ser solta com o chat aberto
	UserInputService.InputEnded:Connect(function(input)
		local side = KEY_SIDES[input.KeyCode]
		if side then
			release(self, side)
		end
	end)

	-- Fora da janela, o soltar da tecla não chega
	UserInputService.WindowFocusReleased:Connect(function()
		table.clear(self._heldSides)
	end)
end

-- Uma por sessão: as conexões valem até o jogador sair
function LeanInput.new(playerGui: Instance): LeanInput
	local self: LeanInput =
		setmetatable({ _heldSides = {}, _toggledSide = 0, _buttons = {} }, LeanInput)
	local config = InventoryConfig.TouchButtons

	createButton(self, playerGui, -1, {
		text = LeanConfig.LeftButtonText,
		screenName = "LeanLeftControls",
		position = config.LeanLeftPosition,
	})
	createButton(self, playerGui, 1, {
		text = LeanConfig.RightButtonText,
		screenName = "LeanRightControls",
		position = config.LeanRightPosition,
	})
	watchKeys(self)

	-- Sem toque os botões somem, e a inclinação ligada por eles não teria como ser desligada
	TouchInput.observe(function(isTouch)
		if not isTouch then
			setToggled(self, 0)
		end
	end)
	-- Fechar o menu não retoma a inclinação
	ActionLock.onLocked(function()
		self:clear()
	end)

	return self
end

-- A última tecla segurada vence; sem tecla, o botão ligado
function LeanInput.getSide(self: LeanInput): number
	return self._heldSides[#self._heldSides] or self._toggledSide
end

function LeanInput.clearToggle(self: LeanInput)
	setToggled(self, 0)
end

function LeanInput.clear(self: LeanInput)
	table.clear(self._heldSides)
	setToggled(self, 0)
end

function LeanInput.setAlive(self: LeanInput, isAlive: boolean)
	for _, button in self._buttons do
		button:setAlive(isAlive)
	end
end

function LeanInput.setButtonsShown(self: LeanInput, isShown: boolean)
	-- Um toque ainda não aplicado não sobrevive aos botões: voltaria sozinho ao sacar a arma
	if not isShown and self._toggledSide ~= 0 then
		setToggled(self, 0)
	end
	for _, button in self._buttons do
		button:setShown(isShown)
	end
end

return LeanInput

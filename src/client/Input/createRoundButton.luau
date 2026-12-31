--!strict
-- Botão redondo de toque, ancorado pelo canto inferior direito. O nome escolhe o tamanho, a
-- posição e o ícone; sem ícone, o botão mostra o nome. Devolve também quem o liga e desliga.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TouchButtonConfig = require(ReplicatedStorage.Shared.TouchButtonConfig)
local TouchIcons = require(script.Parent.TouchIcons)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local function createRoundButton(name: string, parent: Instance): (TextButton, (boolean) -> ())
	local settings = TouchButtonConfig.Buttons[name]

	local button = Instance.new("TextButton")
	button.Name = name
	button.AnchorPoint = Vector2.one
	button.Position = settings.Position
	button.Size = UDim2.fromOffset(settings.Size, settings.Size)
	button.BackgroundTransparency = TouchButtonConfig.BackgroundTransparency
	button.FontFace = UiConfig.Font
	button.TextSize = TouchButtonConfig.TextSize

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = button

	local setIconColor = TouchIcons.create(button, settings.Size)
	button.Text = if setIconColor then "" else name

	-- Ligado, as cores se invertem
	local function paint(isOn: boolean)
		local background = TouchButtonConfig.BackgroundColor
		local content = TouchButtonConfig.ContentColor
		button.BackgroundColor3 = if isOn then content else background
		button.TextColor3 = if isOn then background else content
		if setIconColor then
			setIconColor(button.TextColor3)
		end
	end

	local isPaintedOn = false
	paint(isPaintedOn)
	button.Parent = parent

	-- Chamado a cada frame por quem acompanha um estado
	local function setOn(isOn: boolean)
		if isOn ~= isPaintedOn then
			isPaintedOn = isOn
			paint(isOn)
		end
	end

	return button, setOn
end

return createRoundButton

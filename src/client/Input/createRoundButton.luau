--!strict
-- Botão redondo de toque, ancorado pelo canto inferior direito. O nome é o texto, que o
-- TouchButtonLayout usa para achar a posição no celular.

local TEXT_COLOR = Color3.new(1, 1, 1)
local BUTTON_COLOR = Color3.new(0, 0, 0)
local BUTTON_TRANSPARENCY = 0.5

local function createRoundButton(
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

return createRoundButton

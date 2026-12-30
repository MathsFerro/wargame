--!strict
-- Tela de luneta: um visor redondo com retículo e o resto da tela coberto. Fica abaixo do HUD e
-- da fumaça e não captura toques. Quem decide quando aparece é o ViewModel.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)

local SCOPE = CombatHudConfig.Scope

type State = {
	_screen: ScreenGui,
}

local ScopeOverlay = {}
ScopeOverlay.__index = ScopeOverlay

export type ScopeOverlay = typeof(setmetatable({} :: State, ScopeOverlay))

local function createLine(position: UDim2, size: UDim2, color: Color3, parent: Instance): Frame
	local line = Instance.new("Frame")
	line.AnchorPoint = Vector2.one / 2
	line.Position = position
	line.Size = size
	line.BackgroundColor3 = color
	line.BorderSizePixel = 0
	line.Parent = parent

	return line
end

local function roundCorners(target: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = target
end

-- O visor é transparente: quem cobre o resto da tela é o contorno grosso dele
local function createLens(parent: Instance): Frame
	local lens = Instance.new("Frame")
	lens.Name = "Lens"
	lens.AnchorPoint = Vector2.one / 2
	lens.Position = UDim2.fromScale(0.5, 0.5)
	lens.SizeConstraint = Enum.SizeConstraint.RelativeYY
	lens.Size = UDim2.fromScale(SCOPE.LensDiameter, SCOPE.LensDiameter)
	lens.BackgroundTransparency = 1
	lens.Parent = parent
	roundCorners(lens)

	local mask = Instance.new("UIStroke")
	mask.Color = SCOPE.MaskColor
	mask.Thickness = SCOPE.MaskThickness
	mask.Parent = lens

	return lens
end

-- Duas linhas finas de borda a borda, as pontas grossas nos lados e embaixo e o ponto no centro
local function createReticle(lens: Frame)
	local color = SCOPE.ReticleColor
	local line = SCOPE.LineThickness
	local post = SCOPE.PostThickness
	local length = SCOPE.PostLength
	local center = UDim2.fromScale(0.5, 0.5)

	createLine(center, UDim2.new(1, 0, 0, line), color, lens)
	createLine(center, UDim2.new(0, line, 1, 0), color, lens)

	createLine(UDim2.fromScale(length / 2, 0.5), UDim2.new(length, 0, 0, post), color, lens)
	createLine(UDim2.fromScale(1 - length / 2, 0.5), UDim2.new(length, 0, 0, post), color, lens)
	createLine(UDim2.fromScale(0.5, 1 - length / 2), UDim2.new(0, post, length, 0), color, lens)

	local size = UDim2.fromOffset(SCOPE.DotSize, SCOPE.DotSize)
	roundCorners(createLine(center, size, SCOPE.DotColor, lens))
end

function ScopeOverlay.new(playerGui: Instance): ScopeOverlay
	local screen = Instance.new("ScreenGui")
	screen.Name = "ScopeOverlay"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.None
	-- Sem isso, a cobertura seria recortada em celular com notch
	screen.ClipToDeviceSafeArea = false
	screen.DisplayOrder = SCOPE.DisplayOrder
	screen.Enabled = false

	createReticle(createLens(screen))
	screen.Parent = playerGui

	return setmetatable({ _screen = screen }, ScopeOverlay)
end

function ScopeOverlay.setVisible(self: ScopeOverlay, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function ScopeOverlay.Destroy(self: ScopeOverlay)
	self._screen:Destroy()
end

return ScopeOverlay

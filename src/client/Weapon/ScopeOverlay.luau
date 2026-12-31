--!strict
-- Tela de luneta: um visor redondo com retículo e o resto da tela coberto. Fica abaixo do HUD e
-- da fumaça e não captura toques. Quem decide o quanto aparece é o ViewModel.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)
local Pso1Reticle = require(script.Parent.Pso1Reticle)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

local SCOPE = CombatHudConfig.Scope

-- layer é a camada inteira, e lines, os traços dela
type Reticle = { layer: Frame, lines: { Frame } }

type State = {
	_screen: ScreenGui,
	_mask: UIStroke,
	_reticles: { [ViewModelConfig.ScopeReticle]: Reticle },
	_activeReticle: Reticle?, -- nil até a primeira arma com luneta
	_opacity: number,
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
local function createLens(parent: Instance): (Frame, UIStroke)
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

	return lens, mask
end

-- Duas linhas finas de borda a borda, as pontas grossas nos lados e embaixo e o ponto no centro
local function createCrosshair(lens: Instance): { Frame }
	local color = SCOPE.ReticleColor
	local line = SCOPE.LineThickness
	local post = SCOPE.PostThickness
	local length = SCOPE.PostLength
	local center = UDim2.fromScale(0.5, 0.5)

	local size = UDim2.fromOffset(SCOPE.DotSize, SCOPE.DotSize)
	local dot = createLine(center, size, SCOPE.DotColor, lens)
	dot.ZIndex = 2 -- por cima das linhas
	roundCorners(dot)

	local leftPost = UDim2.fromScale(length / 2, 0.5)
	local rightPost = UDim2.fromScale(1 - length / 2, 0.5)
	local bottomPost = UDim2.fromScale(0.5, 1 - length / 2)

	return {
		createLine(center, UDim2.new(1, 0, 0, line), color, lens),
		createLine(center, UDim2.new(0, line, 1, 0), color, lens),
		createLine(leftPost, UDim2.new(length, 0, 0, post), color, lens),
		createLine(rightPost, UDim2.new(length, 0, 0, post), color, lens),
		createLine(bottomPost, UDim2.new(0, post, length, 0), color, lens),
		dot,
	}
end

local RETICLES: { [ViewModelConfig.ScopeReticle]: (parent: Instance) -> { Frame } } = {
	Crosshair = createCrosshair,
	PSO1 = Pso1Reticle.create,
}

-- Uma camada do tamanho do visor por retículo, para trocar de um para o outro de uma vez
local function createLayer(name: string, lens: Frame): Frame
	local layer = Instance.new("Frame")
	layer.Name = name
	layer.Size = UDim2.fromScale(1, 1)
	layer.BackgroundTransparency = 1
	layer.Visible = false
	layer.Parent = lens

	return layer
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

	local lens, mask = createLens(screen)
	local reticles: { [ViewModelConfig.ScopeReticle]: Reticle } = {}
	for name, createReticle in RETICLES do
		local layer = createLayer(name, lens)
		reticles[name] = { layer = layer, lines = createReticle(layer) }
	end
	screen.Parent = playerGui

	return setmetatable({
		_screen = screen,
		_mask = mask,
		_reticles = reticles,
		_activeReticle = nil :: Reticle?,
		_opacity = 0,
	}, ScopeOverlay)
end

local function setReticleOpacity(reticle: Reticle, opacity: number)
	for _, line in reticle.lines do
		line.BackgroundTransparency = 1 - opacity
	end
end

function ScopeOverlay.setReticle(self: ScopeOverlay, reticle: ViewModelConfig.ScopeReticle)
	local current = self._activeReticle
	local chosen = self._reticles[reticle]
	if current == chosen then
		return
	end

	if current then
		current.layer.Visible = false
	end
	-- O que estava escondido não acompanhou as mudanças de opacidade
	setReticleOpacity(chosen, self._opacity)
	chosen.layer.Visible = true
	self._activeReticle = chosen
end

-- De 0 (escondida) a 1 (opaca)
function ScopeOverlay.setOpacity(self: ScopeOverlay, opacity: number)
	if opacity == self._opacity then
		return
	end

	self._opacity = opacity
	self._screen.Enabled = opacity > 0

	self._mask.Transparency = 1 - opacity
	if self._activeReticle then
		setReticleOpacity(self._activeReticle, opacity)
	end
end

function ScopeOverlay.Destroy(self: ScopeOverlay)
	self._screen:Destroy()
end

return ScopeOverlay

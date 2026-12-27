--!strict
-- Pente da arma na mão, à direita da mira: uma barra de progresso vertical, fina e pequena, que só
-- aparece quando as balas estão acabando e esvazia de cima para baixo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)

local CONFIG = CombatHudConfig.AmmoBar
local OUTLINE_COLOR = Color3.new(0, 0, 0)

type State = {
	_track: Frame,
	_fill: Frame,
}

local AmmoBar = {}
AmmoBar.__index = AmmoBar

export type AmmoBar = typeof(setmetatable({} :: State, AmmoBar))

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

-- A tela do pai precisa cobrir a janela inteira, para o centro coincidir com o da mira
function AmmoBar.new(parent: Instance): AmmoBar
	local track = createBar(CONFIG.TrackColor, parent)
	track.Name = "AmmoBar"
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0.5, CONFIG.OffsetX, 0.5, 0)
	track.Size = UDim2.fromOffset(CONFIG.Width, CONFIG.Height)
	track.BackgroundTransparency = CONFIG.TrackTransparency
	track.Visible = false

	local outline = Instance.new("UIStroke")
	outline.Color = OUTLINE_COLOR
	outline.Transparency = CONFIG.OutlineTransparency
	outline.Parent = track

	local fill = createBar(CONFIG.MediumColor, track)
	fill.AnchorPoint = Vector2.yAxis
	fill.Position = UDim2.fromScale(0, 1)
	fill.BackgroundTransparency = CONFIG.Transparency

	return setmetatable({ _track = track, _fill = fill }, AmmoBar)
end

-- ammo nil esconde a barra
function AmmoBar.setAmmo(self: AmmoBar, ammo: number?, magazineSize: number)
	local fraction = if ammo then ammo / magazineSize else nil
	local isShown = fraction ~= nil and fraction <= CONFIG.ShowFraction
	self._track.Visible = isShown
	if not isShown or not fraction then
		return
	end

	self._fill.Size = UDim2.fromScale(1, fraction)
	self._fill.BackgroundColor3 = if fraction <= CONFIG.LowFraction
		then CONFIG.LowColor
		else CONFIG.MediumColor
end

function AmmoBar.Destroy(self: AmmoBar)
	self._track:Destroy()
end

return AmmoBar

--!strict
-- Barra de progresso da recarga, pequena, logo abaixo da mira.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)

local CONFIG = CombatHudConfig.ReloadBar
local OUTLINE_COLOR = Color3.new(0, 0, 0)

type State = {
	_track: Frame,
	_fill: Frame,
}

local ReloadBar = {}
ReloadBar.__index = ReloadBar

export type ReloadBar = typeof(setmetatable({} :: State, ReloadBar))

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
function ReloadBar.new(parent: Instance): ReloadBar
	local track = createBar(CONFIG.TrackColor, parent)
	track.Name = "ReloadBar"
	track.AnchorPoint = Vector2.new(0.5, 0)
	track.Position = UDim2.new(0.5, 0, 0.5, CONFIG.OffsetY)
	track.Size = UDim2.fromOffset(CONFIG.Width, CONFIG.Height)
	track.BackgroundTransparency = CONFIG.TrackTransparency
	track.Visible = false

	local outline = Instance.new("UIStroke")
	outline.Color = OUTLINE_COLOR
	outline.Parent = track

	return setmetatable(
		{ _track = track, _fill = createBar(CONFIG.ProgressColor, track) },
		ReloadBar
	)
end

-- progress de 0 a 1, da esquerda para a direita; nil esconde a barra
function ReloadBar.setProgress(self: ReloadBar, progress: number?)
	self._track.Visible = progress ~= nil
	if progress == nil then
		return
	end

	self._fill.Size = UDim2.fromScale(math.clamp(progress, 0, 1), 1)
end

function ReloadBar.Destroy(self: ReloadBar)
	self._track:Destroy()
end

return ReloadBar

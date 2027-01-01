--!strict
-- Nível do jogador no canto direito do header da tela de loadout: uma barra que enche com a XP
-- dentro do nível, no amarelo escurecido do bloco de nível do HUD, com o nível escrito por cima.
-- Sem os dados carregados, não aparece.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

type State = {
	_frame: Frame,
	_fill: Frame,
	_label: TextLabel,
}

local LoadoutLevelBadge = {}
LoadoutLevelBadge.__index = LoadoutLevelBadge

export type LoadoutLevelBadge = typeof(setmetatable({} :: State, LoadoutLevelBadge))

-- Da altura das abas, com largura fixa para a barra não mudar de tamanho com o texto
local function createTrack(header: Instance): Frame
	local track = SettingsElements.createCard(ui.TrackColor, header)
	track.Name = "Level"
	track.AnchorPoint = Vector2.new(1, 0.5)
	track.Position = UDim2.new(1, -config.Padding, 0.5, 0)
	track.Size = UDim2.fromOffset(config.LevelBadgeWidth, config.TabHeight)
	track.Visible = false

	return track
end

local function createFill(track: Instance): Frame
	local color = menu.AccentColor:Lerp(Color3.new(), ui.HudBox.Shade)
	local fill = SettingsElements.createFrame(color, 0, track)
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	SettingsElements.addCorner(fill)

	return fill
end

local function createLabel(track: Instance): TextLabel
	local label = SettingsElements.createLabel("", config.LevelBadgeTextSize, track)
	label.FontFace = menu.TitleFont
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextStrokeTransparency = ui.HudBox.TextStrokeTransparency
	label.ZIndex = 2

	return label
end

function LoadoutLevelBadge.new(header: Instance): LoadoutLevelBadge
	local track = createTrack(header)

	return setmetatable({
		_frame = track,
		_fill = createFill(track),
		_label = createLabel(track),
	}, LoadoutLevelBadge)
end

function LoadoutLevelBadge.show(self: LoadoutLevelBadge, level: number?)
	self._frame.Visible = level ~= nil
	if level then
		self._label.Text = (string.gsub(config.LevelBadgeText, "{level}", tostring(level)))
	end
end

-- fraction: quanto do nível atual já foi feito, de 0 a 1
function LoadoutLevelBadge.setProgress(self: LoadoutLevelBadge, fraction: number)
	self._fill.Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1)
end

return LoadoutLevelBadge

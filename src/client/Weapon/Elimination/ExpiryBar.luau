--!strict
-- Barra dourada abaixo do total de moedas, que esvazia no tempo que falta para a sequência sumir.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)

local COINS = CombatHudConfig.CoinReward
local CONFIG = CombatHudConfig.ExpiryBar
local FULL_SIZE = UDim2.fromScale(1, 1)
local EMPTY_SIZE = UDim2.fromScale(0, 1)

type State = {
	_track: Frame,
	_fill: Frame,
	_drain: Tween,
}

local ExpiryBar = {}
ExpiryBar.__index = ExpiryBar

export type ExpiryBar = typeof(setmetatable({} :: State, ExpiryBar))

local function createTrack(parent: Instance): Frame
	local track = Instance.new("Frame")
	track.Name = "ExpiryBar"
	track.Position = UDim2.new(0.5, COINS.Offset.X, 0.5, COINS.Offset.Y + CONFIG.GapBelowTotal)
	track.Size = UDim2.fromOffset(CONFIG.Width, CONFIG.Height)
	track.BackgroundColor3 = CONFIG.TrackColor
	track.BackgroundTransparency = CONFIG.TrackTransparency
	track.BorderSizePixel = 0
	track.Visible = false
	track.Parent = parent

	return track
end

function ExpiryBar.new(parent: Instance, duration: number): ExpiryBar
	local track = createTrack(parent)

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = FULL_SIZE
	fill.BackgroundColor3 = COINS.Color
	fill.BorderSizePixel = 0
	fill.Parent = track

	local drain = TweenService:Create(
		fill,
		TweenInfo.new(duration, Enum.EasingStyle.Linear),
		{ Size = EMPTY_SIZE }
	)

	return setmetatable({ _track = track, _fill = fill, _drain = drain }, ExpiryBar)
end

-- Enche de novo e recomeça a contagem
function ExpiryBar.restart(self: ExpiryBar)
	self._drain:Cancel()
	self._fill.Size = FULL_SIZE
	self._track.Visible = true
	self._drain:Play()
end

function ExpiryBar.hide(self: ExpiryBar)
	self._drain:Cancel()
	self._track.Visible = false
end

function ExpiryBar.Destroy(self: ExpiryBar)
	self._drain:Destroy()
	self._track:Destroy()
end

return ExpiryBar

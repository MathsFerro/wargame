--!strict
-- Conta a sequência de eliminações e coordena o que aparece na tela: caveiras, moedas e impacto.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)
local CoinReward = require(script.Parent.CoinReward)
local KillImpact = require(script.Parent.KillImpact)
local SkullRow = require(script.Parent.SkullRow)

local CONFIG = CombatHudConfig.EliminationStreak

type State = {
	_skulls: SkullRow.SkullRow,
	_coins: CoinReward.CoinReward,
	_impact: KillImpact.KillImpact,
	_streak: number,
	_version: number,
}

local EliminationFeedback = {}
EliminationFeedback.__index = EliminationFeedback

export type EliminationFeedback = typeof(setmetatable({} :: State, EliminationFeedback))

function EliminationFeedback.new(parent: Instance): EliminationFeedback
	return setmetatable({
		_skulls = SkullRow.new(parent),
		_coins = CoinReward.new(parent),
		_impact = KillImpact.new(parent),
		_streak = 0,
		_version = 0,
	}, EliminationFeedback)
end

function EliminationFeedback.reset(self: EliminationFeedback)
	self._version += 1
	self._streak = 0
	self._skulls:clear()
	self._coins:hide()
	self._impact:hide()
end

local function scheduleExpiry(self: EliminationFeedback)
	local version = self._version

	-- Uma eliminação mais nova recomeça a contagem
	task.delay(CONFIG.Window, function()
		if self._version ~= version then
			return
		end

		self._coins:shrink()
		self._skulls:shrink()
		task.wait(CONFIG.ExitDuration)
		if self._version == version then
			self:reset()
		end
	end)
end

function EliminationFeedback.show(self: EliminationFeedback)
	self._version += 1
	self._streak += 1
	self._skulls:add()
	self._coins:add(self._streak)
	self._impact:play()
	scheduleExpiry(self)
end

function EliminationFeedback.Destroy(self: EliminationFeedback)
	self:reset()
	self._skulls:Destroy()
	self._coins:Destroy()
	self._impact:Destroy()
end

return EliminationFeedback

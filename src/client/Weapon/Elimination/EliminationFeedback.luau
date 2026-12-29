--!strict
-- Soma a sequência de eliminações e assistências e coordena o que aparece na tela: caveiras,
-- moedas, barra de tempo, lista de recompensas e impacto.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CoinReward = require(script.Parent.CoinReward)
local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)
local ExpiryBar = require(script.Parent.ExpiryBar)
local KillImpact = require(script.Parent.KillImpact)
local RewardList = require(script.Parent.RewardList)
local SkullRow = require(script.Parent.SkullRow)

local CONFIG = CombatHudConfig.EliminationStreak
local REWARDS = CombatHudConfig.CoinReward
local NAME_COLOR = CombatHudConfig.RewardList.NameColor:ToHex()
local KILL_FORMAT = '+%d Kill <font color="#%s">(%s)</font>'
local ASSIST_FORMAT = '+%d Assist <font color="#%s">(%s)</font>'
local HEADSHOT_COLOR = CombatHudConfig.RewardList.HeadshotColor:ToHex()
local HEADSHOT_FORMAT = '<font color="#%s">+%d Headshot</font>'

type State = {
	_skulls: SkullRow.SkullRow,
	_coins: CoinReward.CoinReward,
	_expiryBar: ExpiryBar.ExpiryBar,
	_impact: KillImpact.KillImpact,
	_rewards: RewardList.RewardList,
	_total: number,
	_version: number,
}

local EliminationFeedback = {}
EliminationFeedback.__index = EliminationFeedback

export type EliminationFeedback = typeof(setmetatable({} :: State, EliminationFeedback))

-- Os nomes entram em um texto com RichText
local function escapeRichText(text: string): string
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

function EliminationFeedback.new(parent: Instance): EliminationFeedback
	return setmetatable({
		_skulls = SkullRow.new(parent),
		_coins = CoinReward.new(parent),
		_expiryBar = ExpiryBar.new(parent, CONFIG.Window),
		_impact = KillImpact.new(parent),
		_rewards = RewardList.new(parent, CONFIG.Window),
		_total = 0,
		_version = 0,
	}, EliminationFeedback)
end

function EliminationFeedback.reset(self: EliminationFeedback)
	self._version += 1
	self._total = 0
	self._skulls:clear()
	self._coins:hide()
	self._expiryBar:hide()
	self._impact:hide()
	self._rewards:clear()
end

local function scheduleExpiry(self: EliminationFeedback)
	local version = self._version

	-- Uma recompensa mais nova recomeça a contagem
	task.delay(CONFIG.Window, function()
		if self._version ~= version then
			return
		end

		self._coins:shrink()
		self._skulls:shrink()
		self._expiryBar:hide()
		task.wait(CONFIG.ExitDuration)
		if self._version == version then
			self:reset()
		end
	end)
end

local function addReward(self: EliminationFeedback, amount: number, line: string)
	local isFirst = self._total == 0
	self._version += 1
	self._total += amount
	self._coins:show(self._total, isFirst)
	self._expiryBar:restart()
	self._rewards:add(line)
	scheduleExpiry(self)
end

function EliminationFeedback.showKill(
	self: EliminationFeedback,
	victimName: string,
	isHeadshot: boolean
)
	self._skulls:add()
	self._impact:play()

	local amount = REWARDS.PerElimination
	local name = escapeRichText(victimName)
	addReward(self, amount, KILL_FORMAT:format(amount, NAME_COLOR, name))

	if isHeadshot then
		local bonus = REWARDS.PerHeadshot
		addReward(self, bonus, HEADSHOT_FORMAT:format(HEADSHOT_COLOR, bonus))
	end
end

-- Assistência não dá caveira nem impacto: quem eliminou foi outro jogador
function EliminationFeedback.showAssist(self: EliminationFeedback, victimName: string)
	local amount = REWARDS.PerAssist
	local name = escapeRichText(victimName)
	addReward(self, amount, ASSIST_FORMAT:format(amount, NAME_COLOR, name))
end

function EliminationFeedback.Destroy(self: EliminationFeedback)
	self:reset()
	self._skulls:Destroy()
	self._coins:Destroy()
	self._expiryBar:Destroy()
	self._impact:Destroy()
	self._rewards:Destroy()
end

return EliminationFeedback

--!strict
-- Soma a sequência de eliminações, assistências e XP de apoio e coordena o que aparece na tela: caveiras,
-- moedas, barra de tempo, lista de recompensas e impacto.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CoinReward = require(script.Parent.CoinReward)
local CombatHudConfig = require(ReplicatedStorage.Shared.CombatHudConfig)
local ExpiryBar = require(script.Parent.ExpiryBar)
local KillImpact = require(script.Parent.KillImpact)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local RewardList = require(script.Parent.RewardList)
local SkullRow = require(script.Parent.SkullRow)
local XpBoostServiceClient = require(script.Parent.Parent.Parent.XpBoost.XpBoostServiceClient)

local CONFIG = CombatHudConfig.EliminationStreak
local REWARDS = CombatHudConfig.CoinReward
local SUPPORT = CombatHudConfig.RewardList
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
	-- Das caveiras, que só as eliminações e assistências renovam
	_skullVersion: number,
}

local EliminationFeedback = {}
EliminationFeedback.__index = EliminationFeedback

export type EliminationFeedback = typeof(setmetatable({} :: State, EliminationFeedback))

-- Os nomes entram em um texto com RichText
local function escapeRichText(text: string): string
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

-- Mostra a XP, e não os pontos: parte dela contra um bot, arredondada como no server, e o dobro com um
-- 2x XP valendo. A XP de apoio já chega do server calculada
local function toXp(points: number, isBot: boolean): number
	local scale = if isBot then ProgressionConfig.BotXpScale else 1
	local xp = math.floor(points * ProgressionConfig.XpPerPoint * scale)
	return xp * XpBoostServiceClient.getMultiplier()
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
		_skullVersion = 0,
	}, EliminationFeedback)
end

function EliminationFeedback.reset(self: EliminationFeedback)
	self._version += 1
	self._skullVersion += 1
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
		self._expiryBar:hide()
		task.wait(CONFIG.ExitDuration)
		if self._version == version then
			self._total = 0
			self._coins:hide()
			self._rewards:clear()
		end
	end)
end

-- A XP de apoio chega o tempo todo e não pode segurar as caveiras na tela
local function scheduleSkullExpiry(self: EliminationFeedback)
	self._skullVersion += 1
	local version = self._skullVersion

	task.delay(CONFIG.Window, function()
		if self._skullVersion ~= version then
			return
		end

		self._skulls:shrink()
		task.wait(CONFIG.ExitDuration)
		if self._skullVersion == version then
			self._skulls:clear()
		end
	end)
end

local function addToTotal(self: EliminationFeedback, amount: number)
	local isFirst = self._total == 0
	self._version += 1
	self._total += amount
	self._coins:show(self._total, isFirst)
	self._expiryBar:restart()
	scheduleExpiry(self)
end

local function addReward(self: EliminationFeedback, amount: number, line: string)
	addToTotal(self, amount)
	self._rewards:add(line)
end

function EliminationFeedback.showKill(
	self: EliminationFeedback,
	victimName: string,
	isHeadshot: boolean,
	isBot: boolean
)
	self._skulls:add()
	scheduleSkullExpiry(self)
	self._impact:play()

	local amount = toXp(REWARDS.PerElimination, isBot)
	local name = escapeRichText(victimName)
	addReward(self, amount, KILL_FORMAT:format(amount, NAME_COLOR, name))

	if isHeadshot then
		-- O server arredonda a soma, então o bônus é o que falta até ela
		local bonus = toXp(REWARDS.PerElimination + REWARDS.PerHeadshot, isBot) - amount
		addReward(self, bonus, HEADSHOT_FORMAT:format(HEADSHOT_COLOR, bonus))
	end
end

-- Assistência não dá caveira nem impacto: quem eliminou foi outro jogador
function EliminationFeedback.showAssist(
	self: EliminationFeedback,
	victimName: string,
	isBot: boolean,
	points: number
)
	local amount = toXp(points, isBot)
	local name = escapeRichText(victimName)
	addReward(self, amount, ASSIST_FORMAT:format(amount, NAME_COLOR, name))
	-- A assistência também dá mais tempo às caveiras que já estão na tela
	scheduleSkullExpiry(self)
end

-- XP de apoio: entra no total da sequência, com uma linha que soma por origem
function EliminationFeedback.showSupport(self: EliminationFeedback, source: string, amount: number)
	local name = SUPPORT.SupportNames[source]
	if not name then
		return
	end

	addToTotal(self, amount)
	self._rewards:stack(source, amount, function(total)
		return SUPPORT.SupportText:format(total, name)
	end)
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

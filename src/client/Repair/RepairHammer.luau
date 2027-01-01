--!strict
-- O reparo automático do jogador local: escolhe a peça, avisa o server quando ela muda e move o
-- martelo. Como na obra, esconde o fantasma e o toque não constrói; mas não mexe na corrida, e por isso
-- não passa pelo SiteHammer. A cada frame, quem chama é o controle do martelo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ConstructionSiteServiceClient =
	require(script.Parent.Parent.ConstructionSite.ConstructionSiteServiceClient)
local DamagedConstructions = require(script.Parent.DamagedConstructions)
local HammerSwing = require(script.Parent.Parent.ConstructionSite.HammerSwing)
local RepairConfig = require(ReplicatedStorage.Shared.RepairConfig)
local RepairTargeting = require(script.Parent.RepairTargeting)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)

local current: BasePart? = nil
local lastStartTime = 0
local isActive = false
local releaseTime = 0 -- até quando ainda conta como reparando depois de perder o alvo

local RepairHammer = {}

-- O server pode ter descartado o começo ou encerrado o reparo por conta própria
local function isUnconfirmed(character: Model): boolean
	return character:GetAttribute(RepairConfig.RepairingAttribute) ~= true
		and os.clock() - lastStartTime >= ConstructionSiteConfig.ResendDelay
end

local function stopStriking()
	if current then
		current = nil
		ConstructionSiteServiceClient.setHammering(nil)
	end
end

-- Avisa o server da peça mirada. false se o limite de avisos ainda não deixa começar nela
local function follow(character: Model, construction: BasePart): boolean
	if construction == current and not isUnconfirmed(character) then
		return true
	end

	local now = os.clock()
	if now - lastStartTime < RepairConfig.MinStartInterval then
		stopStriking()
		return false
	end

	current = construction
	lastStartTime = now
	ConstructionSiteServiceClient.setHammering(construction)

	return true
end

local function release()
	isActive = false
	releaseTime = 0
end

function RepairHammer.stop()
	release()
	stopStriking()
end

-- Uma obra assumiu o martelo. O aviso dela já encerrou o reparo no server, e um aviso de parar agora
-- pararia a obra
function RepairHammer.yieldToSite()
	release()
	current = nil
end

-- Se o último update decidiu que o martelo está reparando: sem fantasma, e o toque não constrói
function RepairHammer.isRepairing(): boolean
	return isActive
end

-- canStrike é falso com um menu, no saque e na escada. Retorna o mesmo que isRepairing
function RepairHammer.update(character: Model, canStrike: boolean): boolean
	if not canStrike then
		RepairHammer.stop()
		return false
	end

	local construction = RepairTargeting.find(character)
	local canHit = true
	if construction then
		canHit = follow(character, construction)
	else
		stopStriking()
	end

	-- Nos dois casos o server recusa os hits, sem encerrar o reparo
	local isWaiting = SprintState.isSprinting()
		or (construction ~= nil and DamagedConstructions.isPaused(construction))
	if isWaiting then
		release()
		return false
	end

	-- Vale o alvo, e não o aviso: trocar de peça depressa não pisca o fantasma
	local now = os.clock()
	if construction then
		releaseTime = now + RepairConfig.ReleaseDelay
		if canHit then
			HammerSwing.update()
		end
	end
	isActive = now < releaseTime

	return isActive
end

return table.freeze(RepairHammer)

--!strict
-- As batidas automáticas do jogador local: escolhe a obra, avisa o server quando ela muda e move o
-- martelo. A cada frame, quem chama é o controle do martelo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ConstructionSiteServiceClient = require(script.Parent.ConstructionSiteServiceClient)
local SiteTargeting = require(script.Parent.SiteTargeting)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)

local current: BasePart? = nil
local lastRequestTime = 0
local nextSwingTime = 0

local SiteHammer = {}

local function request(site: BasePart?)
	current = site
	lastRequestTime = os.clock()
	ConstructionSiteServiceClient.setHammering(site)
end

-- O server descarta um começo acima do limite dele, e sem isto o jogador bateria à toa
local function isUnconfirmed(character: Model): boolean
	return character:GetAttribute(ConstructionSiteConfig.HammeringAttribute) ~= true
		and os.clock() - lastRequestTime >= ConstructionSiteConfig.ResendDelay
end

function SiteHammer.isHammering(): boolean
	return current ~= nil
end

function SiteHammer.stop()
	if current then
		request(nil)
	end
end

-- Retorna se há uma obra sendo batida. canStrike é falso com um menu, no saque e na escada
function SiteHammer.update(character: Model, canStrike: boolean): boolean
	local site = if canStrike then SiteTargeting.find(character, current) else nil
	if not site then
		SiteHammer.stop()
		return false
	end

	if site ~= current or isUnconfirmed(character) then
		request(site)
	end

	local now = os.clock()
	if now >= nextSwingTime then
		nextSwingTime = now + ConstructionSiteConfig.HitInterval
		ViewModelHands.swing()
	end

	return true
end

-- O toque que posiciona já é uma batida
function SiteHammer.notePlacement()
	nextSwingTime = os.clock() + ConstructionSiteConfig.HitInterval
	SiteTargeting.notePlacement()
end

return table.freeze(SiteHammer)

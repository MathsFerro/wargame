--!strict
-- Uma obra: os hits, o prazo e se o lugar está ocupado. Publica tudo em atributos da Part que a
-- representa, e cada client monta o desenho.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionService = require(script.Parent.Parent.Construction.ConstructionService)
local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)

export type Placement = {
	construction: ConstructionConfig.Construction,
	cframe: CFrame, -- o centro do volume da peça
	point: Vector3, -- o do pedido, já validado
}

type State = {
	part: Part,
	owner: ConstructionService.Owner,
	construction: ConstructionConfig.Construction,
	_hits: number,
	_expiresAt: number, -- em os.clock()
	_blocker: Player?, -- quem tentou o último hit com o lugar ocupado
	_nextBlockCheck: number,
}

local ConstructionSite = {}
ConstructionSite.__index = ConstructionSite

export type ConstructionSite = typeof(setmetatable({} :: State, ConstructionSite))

-- Sem as tags de construção e fora de colisões e consultas: tiro, golpe, explosão, apoio e escada a
-- ignoram
local function createPart(size: Vector3, cframe: CFrame): Part
	local part = Instance.new("Part")
	part.Name = "ConstructionSite"
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.Transparency = 1
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false

	return part
end

local function renew(self: ConstructionSite)
	self._expiresAt = os.clock() + ConstructionSiteConfig.IdleDuration
	self.part:SetAttribute(
		ConstructionSiteConfig.ExpiresAtAttribute,
		workspace:GetServerTimeNow() + ConstructionSiteConfig.IdleDuration
	)
end

-- A Part vem ainda sem pai
function ConstructionSite.new(
	owner: ConstructionService.Owner,
	placement: Placement
): ConstructionSite
	local construction = placement.construction
	local part = createPart(construction.Size, placement.cframe)
	local self = setmetatable({
		part = part,
		owner = owner,
		construction = construction,
		_hits = 0,
		_expiresAt = 0,
		_blocker = nil :: Player?,
		_nextBlockCheck = 0,
	}, ConstructionSite)

	part:SetAttribute(ConstructionSiteConfig.IdAttribute, construction.Id)
	part:SetAttribute(ConstructionSiteConfig.OwnerAttribute, owner.userId)
	part:SetAttribute(ConstructionSiteConfig.TeamAttribute, owner.teamName)
	part:SetAttribute(ConstructionSiteConfig.HitsAttribute, 0)
	part:SetAttribute(ConstructionSiteConfig.PointAttribute, placement.point)
	renew(self)
	part:AddTag(ConstructionSiteConfig.Tag)

	return self
end

-- Se o próximo hit é o que deixa a peça pronta
function ConstructionSite.isLastHit(self: ConstructionSite): boolean
	return self._hits + 1 >= ConstructionSiteConfig.HitsRequired
end

function ConstructionSite.addHit(self: ConstructionSite)
	self._hits += 1
	self.part:SetAttribute(ConstructionSiteConfig.HitsAttribute, self._hits)
	renew(self)
end

function ConstructionSite.isExpired(self: ConstructionSite, now: number): boolean
	return now >= self._expiresAt
end

-- nil libera. O lugar é conferido de novo por quem tentou, mesmo que ele pare de bater
function ConstructionSite.setBlocker(self: ConstructionSite, player: Player?)
	self._blocker = player
	self._nextBlockCheck = os.clock() + ConstructionSiteConfig.HitInterval
	self.part:SetAttribute(ConstructionSiteConfig.BlockedAttribute, player ~= nil)
end

function ConstructionSite.findDueBlocker(self: ConstructionSite, now: number): Player?
	return if now >= self._nextBlockCheck then self._blocker else nil
end

return ConstructionSite

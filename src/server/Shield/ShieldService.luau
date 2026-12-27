--!strict
-- Regra do escudo: concede e gasta os pontos de um personagem (jogador ou boneco). Quem nasce
-- não tem escudo, e ele não se recupera sozinho.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)
local ShieldModule = require(ReplicatedStorage.Shared.Modules.ShieldModule)

local SHIELD = HealthConfig.Shield

export type Response = { Success: boolean, Message: string }

local ShieldService = {}

local function setPoints(character: Model, points: number)
	character:SetAttribute(SHIELD.CharacterAttribute, points)
end

-- Soma ao escudo que o personagem já tem, até o máximo
function ShieldService.grant(character: Model, amount: number): Response
	-- A comparação invertida também recusa NaN
	if not (amount > 0) then
		return { Success = false, Message = "Invalid shield amount" }
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return { Success = false, Message = "You can't get a shield right now" }
	end

	local points = ShieldModule.read(character)
	if points >= SHIELD.MaxPoints then
		return { Success = false, Message = "Shield is already full" }
	end

	setPoints(character, math.min(SHIELD.MaxPoints, points + amount))

	return { Success = true, Message = "Shield added" }
end

-- Retorna quanto do dano o escudo segurou. O que sobra é de quem chamou
function ShieldService.absorb(character: Model, damage: number): number
	local points = ShieldModule.read(character)
	local absorbed = math.min(points, damage)
	if absorbed <= 0 then
		return 0
	end

	setPoints(character, points - absorbed)

	return absorbed
end

return table.freeze(ShieldService)

--!strict
-- Colisão dos personagens (jogadores, bots e bonecos de teste): os vivos se atravessam, e o corpo
-- de quem morre some.

local PhysicsService = game:GetService("PhysicsService")

local GearService = require(script.Parent.Parent.Gear.GearService)

-- CanCollide não basta: no client, o Humanoid morto volta a ligá-lo nos membros, e o corpo
-- invisível barraria quem passa por cima, como para pegar a arma. O grupo ele não mexe
local CORPSE_GROUP = "Corpse"
-- Continua colidindo com "Default": o mapa segura o personagem, e tiros e golpes o acertam
local CHARACTER_GROUP = "Character"

local BodyService = {}

-- O corpo é escondido em vez de destruído: destruí-lo junto da morte poderia impedir
-- o client de quem morreu de receber o Died
local function hide(instance: Instance)
	if instance:IsA("Decal") then
		instance.Transparency = 1
		return
	end

	if not instance:IsA("BasePart") then
		return
	end

	instance.Transparency = 1
	instance.CollisionGroup = CORPSE_GROUP
	instance.CanCollide = false
	instance.CanQuery = false
	instance.CanTouch = false
	-- Sem colisão, o corpo solto cairia para fora do mapa
	instance.Anchored = true
end

local function hideBody(body: Instance)
	for _, descendant in body:GetDescendants() do
		hide(descendant)
	end
end

local function joinCharacterGroup(instance: Instance)
	if instance:IsA("BasePart") then
		instance.CollisionGroup = CHARACTER_GROUP
	end
end

local function letOthersThrough(body: Instance)
	-- Antes de varrer: o que entra depois, como a roupa e o item na mão, também precisa do grupo
	body.DescendantAdded:Connect(joinCharacterGroup)
	for _, descendant in body:GetDescendants() do
		joinCharacterGroup(descendant)
	end
end

local function watchCharacter(instance: Instance)
	if not instance:IsA("Humanoid") then
		return
	end

	if instance.Parent then
		letOthersThrough(instance.Parent)
	end

	instance.Died:Once(function()
		local body = instance.Parent
		if body then
			-- Antes de esconder: o equipamento é reaproveitado e não pode sumir junto do corpo. Chamado
			-- daqui porque a ordem entre dois Died não é garantida
			GearService.recover(body :: Model)
			hideBody(body)
		end
	end)
end

function BodyService.init()
	PhysicsService:RegisterCollisionGroup(CORPSE_GROUP)
	PhysicsService:CollisionGroupSetCollidable(CORPSE_GROUP, "Default", false)
	PhysicsService:CollisionGroupSetCollidable(CORPSE_GROUP, CORPSE_GROUP, false)
	PhysicsService:RegisterCollisionGroup(CHARACTER_GROUP)
	PhysicsService:CollisionGroupSetCollidable(CHARACTER_GROUP, CHARACTER_GROUP, false)
	PhysicsService:CollisionGroupSetCollidable(CHARACTER_GROUP, CORPSE_GROUP, false)
	workspace.DescendantAdded:Connect(watchCharacter)
	for _, descendant in workspace:GetDescendants() do
		watchCharacter(descendant)
	end
end

return table.freeze(BodyService)

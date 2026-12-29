--!strict
-- Some com o corpo de quem morre, jogador ou boneco de teste.

local PhysicsService = game:GetService("PhysicsService")

local HelmetService = require(script.Parent.Parent.Helmet.HelmetService)

-- CanCollide não basta: no client, o Humanoid morto volta a ligá-lo nos membros, e o corpo
-- invisível barraria quem passa por cima, como para pegar a arma. O grupo ele não mexe
local CORPSE_GROUP = "Corpse"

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

local function watchDeath(instance: Instance)
	if not instance:IsA("Humanoid") then
		return
	end

	instance.Died:Once(function()
		local body = instance.Parent
		if body then
			-- Antes de esconder: o capacete é reaproveitado e não pode sumir junto do corpo. Chamado
			-- daqui porque a ordem entre dois Died não é garantida
			HelmetService.recover(body :: Model)
			hideBody(body)
		end
	end)
end

function BodyService.init()
	PhysicsService:RegisterCollisionGroup(CORPSE_GROUP)
	PhysicsService:CollisionGroupSetCollidable(CORPSE_GROUP, "Default", false)
	PhysicsService:CollisionGroupSetCollidable(CORPSE_GROUP, CORPSE_GROUP, false)
	workspace.DescendantAdded:Connect(watchDeath)
	for _, descendant in workspace:GetDescendants() do
		watchDeath(descendant)
	end
end

return table.freeze(BodyService)

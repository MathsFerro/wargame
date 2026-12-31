--!strict
-- Regra de quando o HUD do personagem aparece: com o jogador vivo e fora da tela de loadout.
-- Some antes do primeiro nascimento.

local Players = game:GetService("Players")

local LoadoutScreenState = require(script.Parent.Parent.Loadout.LoadoutScreenState)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)

-- humanoid é nil com o jogador morto ou antes do primeiro nascimento
type Listener = (humanoid: Humanoid?, isVisible: boolean) -> ()

local player = Players.LocalPlayer

local HudVisibility = {}

-- Chama a cada mudança que pode afetar o HUD, inclusive de vida e de vida máxima
function HudVisibility.observe(listener: Listener)
	local currentHumanoid: Humanoid? = nil
	local lifeConnections: { RBXScriptConnection } = {}

	local function refresh()
		local humanoid = currentHumanoid
		local isVisible = humanoid ~= nil
			and humanoid.Health > 0
			and not LoadoutScreenState.isOpen()
		listener(humanoid, isVisible)
	end

	local function endLife()
		for _, connection in lifeConnections do
			connection:Disconnect()
		end
		table.clear(lifeConnections)
		currentHumanoid = nil
		refresh()
	end

	local function startLife(character: Model)
		endLife()

		local humanoid = character:WaitForChild("Humanoid") :: Humanoid
		-- Pode ter renascido durante a espera
		if player.Character ~= character then
			return
		end

		currentHumanoid = humanoid
		local maxHealthChanged = humanoid:GetPropertyChangedSignal("MaxHealth")
		table.insert(lifeConnections, humanoid.HealthChanged:Connect(refresh))
		table.insert(lifeConnections, maxHealthChanged:Connect(refresh))
		table.insert(lifeConnections, humanoid.Died:Connect(endLife))
		-- Queda do mapa: o corpo sai do workspace
		table.insert(
			lifeConnections,
			character.AncestryChanged:Connect(function()
				if not character:IsDescendantOf(workspace) then
					endLife()
				end
			end)
		)
		refresh()
	end

	LoadoutScreenState.onChanged(refresh)

	player.CharacterAdded:Connect(startLife)
	player.CharacterRemoving:Connect(endLife)
	LocalDeath.observe(endLife)
	if player.Character then
		task.spawn(startLife, player.Character)
	end
end

return table.freeze(HudVisibility)

--!strict
-- Entrega os itens de cada nascimento direto na mochila, para a ordem da barra ser garantida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockToolFactory = require(script.Parent.Parent.BlockPlacement.BlockToolFactory)
local ShovelFactory = require(script.Parent.Parent.Shovel.ShovelFactory)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponToolFactory = require(script.Parent.Parent.Weapon.WeaponToolFactory)

-- Um por arma do catálogo, clonado a cada nascimento
local weaponTemplates: { [string]: Tool } = {}

local StarterToolService = {}

-- Único ponto que decide as armas de um jogador, na ordem da barra
local function findWeaponIds(_player: Player): { string }
	local loadout = WeaponConfig.DefaultLoadout

	return { loadout.Primary, loadout.Secondary }
end

local function createTools(player: Player): { Tool }
	local tools = {}
	for _, weaponId in findWeaponIds(player) do
		table.insert(tools, weaponTemplates[weaponId]:Clone())
	end
	table.insert(tools, ShovelFactory.create())
	table.insert(tools, BlockToolFactory.create())

	return tools
end

-- Arma sem aparência para o servidor aqui, com o nome dela, e não no meio de um nascimento
function StarterToolService.init()
	for weaponId in WeaponConfig.Weapons do
		weaponTemplates[weaponId] = WeaponToolFactory.create(weaponId)
	end
end

-- Chamado uma vez por nascimento, depois que o personagem e a mochila novos existem.
-- O jogador já nasce com o primeiro item na mão
function StarterToolService.deliver(player: Player)
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not humanoid or humanoid.Health <= 0 then
		return
	end

	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then
		warn(`[Equipment] {player.Name} nasceu sem Backpack e ficou sem itens`)
		return
	end

	local tools = createTools(player)
	for _, tool in tools do
		tool.Parent = backpack
	end
	humanoid:EquipTool(tools[1])
end

return table.freeze(StarterToolService)

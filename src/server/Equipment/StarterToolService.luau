--!strict
-- Entrega os itens de cada nascimento direto na mochila, para a ordem da barra ser garantida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockToolFactory = require(script.Parent.Parent.BlockPlacement.BlockToolFactory)
local GadgetService = require(script.Parent.Parent.Gadget.GadgetService)
local LoadoutService = require(script.Parent.Parent.Loadout.LoadoutService)
local ShovelFactory = require(script.Parent.Parent.Shovel.ShovelFactory)
local ShovelService = require(script.Parent.Parent.Shovel.ShovelService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponToolFactory = require(script.Parent.Parent.Weapon.WeaponToolFactory)

-- Um por arma do catálogo, clonado a cada nascimento
local weaponTemplates: { [string]: Tool } = {}

local StarterToolService = {}

local function createTools(player: Player): { Tool }
	local tools = {}
	for _, weaponId in LoadoutService.getWeaponIds(player) do
		table.insert(tools, weaponTemplates[weaponId]:Clone())
	end
	local shovel = ShovelFactory.create()
	-- A ativação replica para o server mesmo quando o golpe não acerta nada
	shovel.Activated:Connect(function()
		ShovelService.swing(player)
	end)
	table.insert(tools, shovel)
	table.insert(tools, GadgetService.createTool(player, LoadoutService.getGadgetId(player)))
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

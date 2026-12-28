--!strict
-- Entrega os itens de cada nascimento direto na mochila, para a ordem da barra ser garantida, e
-- sabe qual arma primária cada um carrega nesta vida.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockToolFactory = require(script.Parent.Parent.BlockPlacement.BlockToolFactory)
local GadgetService = require(script.Parent.Parent.Gadget.GadgetService)
local LoadoutService = require(script.Parent.Parent.Loadout.LoadoutService)
local ShovelFactory = require(script.Parent.Parent.Shovel.ShovelFactory)
local ShovelService = require(script.Parent.Parent.Shovel.ShovelService)
local ThrowableService = require(script.Parent.Parent.Throwable.ThrowableService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponToolFactory = require(script.Parent.Parent.Weapon.WeaponToolFactory)

-- Um por arma do catálogo, clonado a cada nascimento
local weaponTemplates: { [string]: Tool } = {}

-- A entregue no nascimento ou a pega do chão. Só vale para o personagem em que foi entregue
type Primary = { character: Model, weaponId: string }

local primaries: { [Player]: Primary } = {}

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
	table.insert(tools, ThrowableService.createTool(player, LoadoutService.getThrowableId(player)))
	table.insert(tools, BlockToolFactory.create())

	return tools
end

-- Arma sem aparência para o servidor aqui, com o nome dela, e não no meio de um nascimento
function StarterToolService.init()
	for weaponId in WeaponConfig.Weapons do
		weaponTemplates[weaponId] = WeaponToolFactory.create(weaponId)
	end

	Players.PlayerRemoving:Connect(function(player)
		primaries[player] = nil
	end)
end

-- Chamado uma vez por nascimento, depois que o personagem e a mochila novos existem.
-- O jogador já nasce com o primeiro item na mão
function StarterToolService.deliver(player: Player)
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not character or not humanoid or humanoid.Health <= 0 then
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
	primaries[player] = { character = character, weaponId = tools[1].Name }
end

-- A arma primária desta vida e a Tool dela, na mão ou na mochila. nil se o jogador não a tem
function StarterToolService.findPrimary(player: Player): (string?, Tool?)
	local primary = primaries[player]
	local character = player.Character
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not primary or not character or primary.character ~= character or not backpack then
		return nil, nil
	end

	local tool = character:FindFirstChild(primary.weaponId)
		or backpack:FindFirstChild(primary.weaponId)
	if not tool or not tool:IsA("Tool") then
		return nil, nil
	end

	return primary.weaponId, tool
end

-- Troca a arma primária e saca a nova, qualquer que seja o item na mão
function StarterToolService.swapPrimary(player: Player, weaponId: string): boolean
	local _, oldTool = StarterToolService.findPrimary(player)
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not oldTool or not humanoid or humanoid.Health <= 0 or not backpack then
		return false
	end

	-- Antes de entregar a nova, para nunca haver duas primárias
	oldTool:Destroy()
	local tool = weaponTemplates[weaponId]:Clone()
	tool.Parent = backpack
	humanoid:EquipTool(tool)
	primaries[player].weaponId = weaponId

	return true
end

-- Retira a primária de quem morreu. Só responde uma vez por vida
function StarterToolService.takePrimary(player: Player, character: Model): string?
	local primary = primaries[player]
	if not primary or primary.character ~= character then
		return nil
	end

	primaries[player] = nil

	return primary.weaponId
end

return table.freeze(StarterToolService)

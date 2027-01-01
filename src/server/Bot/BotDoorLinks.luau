--!strict
-- Faz os caminhos passarem pelo vão da parede com porta. Dependendo da posição e do giro dela, o cálculo
-- não vê o vão, estreito, e fica sem caminho ou atravessa a chapa. Cada porta pronta ganha uma ligação
-- entre os dois lados, pelo centro do vão.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)

local DOOR_LINK = BotNavigationConfig.DoorLink
local LINK_NAME = "BotDoorLink"

local BotDoorLinks = {}

local function createEnd(door: BasePart, point: CFrame): Attachment
	local attachment = Instance.new("Attachment")
	attachment.Name = LINK_NAME
	-- A peça principal é só uma das laterais, e não o centro da porta
	attachment.CFrame = door.CFrame:ToObjectSpace(point)
	attachment.Parent = door

	return attachment
end

-- door é uma parede com porta pronta. A ligação é filha dela e some junto
function BotDoorLinks.add(door: BasePart)
	local volume = ConstructionModule.findVolume(door)
	-- O aviso pode chegar de novo se a porta mudar de pai
	if not volume or door:FindFirstChild(LINK_NAME) then
		return
	end

	-- O cálculo assenta cada ponta no chão
	local foot = volume.cframe * CFrame.new(0, DOOR_LINK.Rise - volume.size.Y / 2, 0)
	local link = Instance.new("PathfindingLink")
	link.Name = LINK_NAME
	link.Attachment0 = createEnd(door, foot * CFrame.new(0, 0, DOOR_LINK.Distance))
	link.Attachment1 = createEnd(door, foot * CFrame.new(0, 0, -DOOR_LINK.Distance))
	link.Parent = door
end

return table.freeze(BotDoorLinks)

--!strict
-- Ícone de pá sobre a pilha do próprio time, para mostrar onde dá para pegar terra.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DirtPileConfig = require(ReplicatedStorage.Shared.DirtPileConfig)
local DirtPileModule = require(ReplicatedStorage.Shared.Modules.DirtPileModule)
local ItemIcon = require(script.Parent.Parent.Inventory.ItemIcon)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

local localPlayer = Players.LocalPlayer

local icons: { [Model]: BillboardGui } = {}

local DirtPileIcon = {}

local function createLabel(parent: Instance)
	local config = DirtPileConfig.Icon

	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0, 1)
	label.Position = UDim2.fromScale(0, 1)
	label.Size = UDim2.new(1, 0, 0, config.TextHeight)
	label.BackgroundTransparency = 1
	label.FontFace = config.Font
	label.Text = config.Text
	label.TextColor3 = config.TextColor
	label.TextScaled = true
	label.Parent = parent

	local stroke = Instance.new("UIStroke")
	stroke.Color = config.StrokeColor
	stroke.Thickness = config.StrokeThickness
	stroke.Parent = label
end

local function createIcon(piece: BasePart, base: CFrame): BillboardGui
	local config = DirtPileConfig.Icon

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "DirtPileIcon"
	billboard.Size = UDim2.fromOffset(config.Width, config.Size + config.TextHeight)
	billboard.MaxDistance = config.MaxDistance
	billboard.ResetOnSpawn = false
	billboard.Adornee = piece
	-- Cresce para cima do ponto: com tamanho fixo, de longe ele cobriria a pilha
	billboard.SizeOffset = Vector2.new(0, 0.5)
	-- A altura é contada da base da pilha, e não da peça que segura o ícone
	billboard.StudsOffsetWorldSpace = base.Position + Vector3.yAxis * config.Height - piece.Position

	-- A miniatura passa do próprio espaço; a moldura menor evita que o billboard a corte
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.one / 2
	holder.Position = UDim2.new(0.5, 0, 0, config.Size / 2)
	holder.Size = UDim2.fromOffset(config.Size * config.IconScale, config.Size * config.IconScale)
	holder.BackgroundTransparency = 1
	holder.Parent = billboard

	ItemIcon.new(ShovelConfig.ToolName, ViewModelConfig.Items[ShovelConfig.ToolName], holder)
	createLabel(billboard)
	billboard.Parent = localPlayer:WaitForChild("PlayerGui")

	return billboard
end

local function removeIcon(pile: Model)
	local icon = icons[pile]
	if icon then
		icon:Destroy()
		icons[pile] = nil
	end
end

local function update(part: Instance)
	local pile = DirtPileModule.findPile(part)
	if not pile or not part:IsA("BasePart") then
		return
	end
	if not DirtPileModule.isTeamPile(localPlayer, pile) then
		removeIcon(pile)
		return
	end

	local base = pile:GetAttribute(DirtPileConfig.BaseAttribute)
	if icons[pile] or typeof(base) ~= "CFrame" then
		return
	end

	icons[pile] = createIcon(part, base)
end

local function updateAll()
	for _, part in CollectionService:GetTagged(DirtPileConfig.Tag) do
		update(part)
	end
end

-- Com o streaming, a peça que segura o ícone pode sair e voltar
local function forget(part: Instance)
	for pile, icon in icons do
		if icon.Adornee == part then
			removeIcon(pile)
		end
	end
end

function DirtPileIcon.start()
	CollectionService:GetInstanceAddedSignal(DirtPileConfig.Tag):Connect(update)
	CollectionService:GetInstanceRemovedSignal(DirtPileConfig.Tag):Connect(forget)
	localPlayer:GetPropertyChangedSignal("Team"):Connect(updateAll)
	updateAll()
end

return table.freeze(DirtPileIcon)

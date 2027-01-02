--!strict
-- Faixa de uma categoria com os blocos de escolha lado a lado, em partes iguais. Bloco escondido não
-- ocupa lugar e, sem nenhum à vista, a faixa some da lista.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)

local menu = SettingsConfig.Menu

local SettingsChoiceStrip = {}

local function findVisibleBlocks(strip: Frame): { GuiObject }
	local blocks: { GuiObject } = {}
	for _, child in strip:GetChildren() do
		if child:IsA("GuiObject") and child.Visible then
			table.insert(blocks, child)
		end
	end
	table.sort(blocks, function(first, second)
		return first.LayoutOrder < second.LayoutOrder
	end)

	return blocks
end

local function arrange(strip: Frame)
	local blocks = findVisibleBlocks(strip)
	local count = #blocks
	strip.Visible = count > 0

	local gap = menu.BlockGap
	for index, block in blocks do
		block.Position = UDim2.new((index - 1) / count, (index - 1) * gap / count, 0, 0)
		block.Size = UDim2.new(1 / count, -gap * (count - 1) / count, 1, 0)
	end
end

-- Os blocos são os filhos da faixa, na ordem do LayoutOrder. As conexões acabam junto com ela e
-- com os blocos
function SettingsChoiceStrip.create(order: number, parent: Instance): Frame
	local strip = Instance.new("Frame")
	strip.Name = "Choices"
	strip.LayoutOrder = order
	strip.Size = UDim2.new(1, 0, 0, menu.ChoiceHeight)
	strip.BackgroundTransparency = 1
	strip.Visible = false
	strip.Parent = parent

	local function rearrange()
		arrange(strip)
	end
	strip.ChildAdded:Connect(function(child)
		if child:IsA("GuiObject") then
			child:GetPropertyChangedSignal("Visible"):Connect(rearrange)
			-- Quem cria o bloco pode dar a ordem depois de colocá-lo na faixa
			child:GetPropertyChangedSignal("LayoutOrder"):Connect(rearrange)
		end
		rearrange()
	end)
	strip.ChildRemoved:Connect(rearrange)

	return strip
end

return table.freeze(SettingsChoiceStrip)

--!strict
-- Os desenhos das obras, reaproveitados por tipo de peça.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local TransparentModel = require(script.Parent.Parent.BlockPlacement.TransparentModel)

export type SiteModel = {
	constructionId: ConstructionConfig.Id,
	drawing: TransparentModel.TransparentModel,
	colors: { Color3 }, -- a original de cada peça visível
}

local folder = Instance.new("Folder")
folder.Name = "ConstructionSites"
folder.Parent = workspace

-- Sem aquecimento: são poucas obras ao mesmo tempo, e cada tipo só é criado quando aparece
local pools: { [ConstructionConfig.Id]: ObjectPoolModule.ObjectPool<SiteModel> } = {}

local SiteModels = {}

local function createModel(construction: ConstructionConfig.Construction): SiteModel
	local drawing = TransparentModel.create(construction, "ConstructionSite")
	local colors: { Color3 } = {}
	for index, piece in drawing.pieces do
		colors[index] = piece.Color
	end

	return { constructionId = construction.Id, drawing = drawing, colors = colors }
end

local function getPool(
	construction: ConstructionConfig.Construction
): ObjectPoolModule.ObjectPool<SiteModel>
	local pool = pools[construction.Id]
	if not pool then
		pool = ObjectPoolModule.new({
			Create = function()
				return createModel(construction)
			end,
			OnAcquire = function(model: SiteModel)
				model.drawing.main.Parent = folder
			end,
			OnRelease = function(model: SiteModel)
				model.drawing.main.Parent = nil
			end,
		})
		pools[construction.Id] = pool
	end

	return pool
end

function SiteModels.acquire(construction: ConstructionConfig.Construction): SiteModel
	return getPool(construction):Acquire()
end

function SiteModels.release(model: SiteModel)
	pools[model.constructionId]:Release(model)
end

function SiteModels.paint(model: SiteModel, transparency: number, isBlocked: boolean)
	local tint = if isBlocked then ConstructionSiteConfig.BlockedTint else 0
	for index, piece in model.drawing.pieces do
		piece.Transparency = transparency
		piece.Color = model.colors[index]:Lerp(ConstructionSiteConfig.BlockedColor, tint)
	end
end

-- cframe é o centro do volume da peça
function SiteModels.place(model: SiteModel, cframe: CFrame)
	model.drawing.main:PivotTo(cframe * model.drawing.offset)
end

return table.freeze(SiteModels)

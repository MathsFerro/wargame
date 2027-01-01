--!strict
-- Lista com rolagem do ranking. As linhas são criadas uma só vez, em lotes, e reaproveitadas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local LeaderboardRow = require(script.Parent.LeaderboardRow)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = LeaderboardConfig.Panel

type State = {
	_frame: ScrollingFrame,
	_localUserId: number,
	_rows: { LeaderboardRow.LeaderboardRow },
	-- Muda a cada lista mostrada ou escondida: interrompe a criação em lotes da anterior
	_version: number,
}

local LeaderboardList = {}
LeaderboardList.__index = LeaderboardList

export type LeaderboardList = typeof(setmetatable({} :: State, LeaderboardList))

local function getRowHeight(index: number): number
	return if index <= config.TopRows then config.TopRowHeight else config.RowHeight
end

-- Até o topo da linha, contando os vãos. Com o total de linhas mais 1, é a altura da lista
local function getRowTop(index: number): number
	local previous = index - 1
	local topRows = math.min(previous, config.TopRows)

	return topRows * config.TopRowHeight
		+ (previous - topRows) * config.RowHeight
		+ previous * config.RowGap
end

local function createFrame(parent: Instance): ScrollingFrame
	local frame = Instance.new("ScrollingFrame")
	frame.Name = "List"
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.ScrollingDirection = Enum.ScrollingDirection.Y
	frame.ScrollBarThickness = ui.ScrollBar.Thickness
	frame.Selectable = false
	frame.Visible = false
	frame.Parent = parent

	return frame
end

function LeaderboardList.new(localUserId: number, parent: Instance): LeaderboardList
	return setmetatable({
		_frame = createFrame(parent),
		_localUserId = localUserId,
		_rows = {},
		_version = 0,
	}, LeaderboardList)
end

function LeaderboardList.setBounds(self: LeaderboardList, position: UDim2, size: UDim2)
	self._frame.Position = position
	self._frame.Size = size
end

local function findOrCreateRow(self: LeaderboardList, index: number): LeaderboardRow.LeaderboardRow
	local existing = self._rows[index]
	if existing then
		return existing
	end

	local row = LeaderboardRow.new(index <= config.TopRows, self._frame)
	row.frame.Position = UDim2.fromOffset(0, getRowTop(index))
	-- O espaço da barra de rolagem fica sempre reservado, para alinhar com o título e a linha própria
	row.frame.Size =
		UDim2.new(1, -(ui.ScrollBar.Thickness + ui.ScrollBar.Gap), 0, getRowHeight(index))
	self._rows[index] = row

	return row
end

-- Volta ao topo. Pausa a thread enquanto ainda faltarem linhas a criar
function LeaderboardList.show(
	self: LeaderboardList,
	categoryId: LeaderboardConfig.CategoryId,
	rows: { LeaderboardConfig.Row }
)
	self._version += 1
	local version = self._version
	for index = #rows + 1, #self._rows do
		self._rows[index]:hide()
	end
	self._frame.CanvasSize = UDim2.fromOffset(0, math.max(getRowTop(#rows + 1) - config.RowGap, 0))
	self._frame.CanvasPosition = Vector2.zero
	self._frame.Visible = true

	local createdCount = 0
	for index, row in rows do
		if not self._rows[index] then
			createdCount += 1
		end
		findOrCreateRow(self, index):show(categoryId, {
			UserId = row.UserId,
			Rank = row.Rank,
			Name = row.Name,
			Value = row.Value,
			IsLocal = row.UserId == self._localUserId,
		})

		if createdCount == config.RowBatchSize then
			createdCount = 0
			task.wait()
			if version ~= self._version then
				return
			end
		end
	end
end

function LeaderboardList.hide(self: LeaderboardList)
	self._version += 1
	self._frame.Visible = false
end

function LeaderboardList.Destroy(self: LeaderboardList)
	self._version += 1
	self._frame:Destroy()
end

return LeaderboardList

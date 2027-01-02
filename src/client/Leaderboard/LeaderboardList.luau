--!strict
-- Lista com rolagem do ranking: o pódio dos primeiros no topo e, abaixo, uma linha por jogador. O
-- pódio rola junto. As linhas são criadas uma só vez, em lotes, e reaproveitadas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local LeaderboardPodium = require(script.Parent.LeaderboardPodium)
local LeaderboardRow = require(script.Parent.LeaderboardRow)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = LeaderboardConfig.Panel

local PODIUM_SIZE = LeaderboardPodium.Size
local INSET = config.ListInset
local ROWS_TOP = INSET + config.PodiumHeight + config.PodiumGap
-- O espaço da barra de rolagem fica sempre reservado, para alinhar com a linha própria
local SCROLL_BAR_SPACE = ui.ScrollBar.Thickness + ui.ScrollBar.Gap

type State = {
	_frame: ScrollingFrame,
	_localUserId: number,
	_podium: LeaderboardPodium.LeaderboardPodium,
	_rows: { LeaderboardRow.LeaderboardRow }, -- a partir do primeiro jogador fora do pódio
	-- Muda a cada lista mostrada ou escondida: interrompe a criação em lotes da anterior
	_version: number,
}

local LeaderboardList = {}
LeaderboardList.__index = LeaderboardList

export type LeaderboardList = typeof(setmetatable({} :: State, LeaderboardList))

-- Onde as linhas começam e a largura delas, sem o espaço da barra de rolagem
LeaderboardList.RowLeft = INSET
LeaderboardList.RowWidth = UDim.new(1, -(SCROLL_BAR_SPACE + INSET))

-- rowIndex: a posição entre as linhas, sem contar o pódio
local function getRowTop(rowIndex: number): number
	return ROWS_TOP + (rowIndex - 1) * (config.RowHeight + config.RowGap)
end

-- Só o pódio, ou ele e as linhas até a última
local function getCanvasHeight(rowCount: number): number
	if rowCount == 0 then
		return INSET * 2 + config.PodiumHeight
	end

	return getRowTop(rowCount) + config.RowHeight + INSET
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

local function createPodium(frame: ScrollingFrame): LeaderboardPodium.LeaderboardPodium
	local rowWidth = LeaderboardList.RowWidth
	local podium = LeaderboardPodium.new(frame)
	podium.frame.Position = UDim2.fromOffset(INSET, INSET)
	podium.frame.Size = UDim2.new(rowWidth.Scale, rowWidth.Offset, 0, config.PodiumHeight)

	return podium
end

function LeaderboardList.new(localUserId: number, parent: Instance): LeaderboardList
	local frame = createFrame(parent)

	return setmetatable({
		_frame = frame,
		_localUserId = localUserId,
		_podium = createPodium(frame),
		_rows = {},
		_version = 0,
	}, LeaderboardList)
end

function LeaderboardList.setBounds(self: LeaderboardList, position: UDim2, size: UDim2)
	self._frame.Position = position
	self._frame.Size = size
end

-- Devolve também se a linha foi criada agora
local function findOrCreateRow(
	self: LeaderboardList,
	rowIndex: number
): (LeaderboardRow.LeaderboardRow, boolean)
	local existing = self._rows[rowIndex]
	if existing then
		return existing, false
	end

	local rowWidth = LeaderboardList.RowWidth
	local row = LeaderboardRow.new(self._frame)
	row.frame.Position = UDim2.fromOffset(INSET, getRowTop(rowIndex))
	row.frame.Size = UDim2.new(rowWidth.Scale, rowWidth.Offset, 0, config.RowHeight)
	self._rows[rowIndex] = row

	return row, true
end

-- Volta ao topo. Pausa a thread enquanto ainda faltarem linhas a criar
function LeaderboardList.show(
	self: LeaderboardList,
	categoryId: LeaderboardConfig.CategoryId,
	rows: { LeaderboardConfig.Row }
)
	self._version += 1
	local version = self._version
	local rowCount = math.max(#rows - PODIUM_SIZE, 0)
	for rowIndex = rowCount + 1, #self._rows do
		self._rows[rowIndex]:hide()
	end

	self._podium:show(categoryId, rows, self._localUserId)
	self._frame.CanvasSize = UDim2.fromOffset(0, getCanvasHeight(rowCount))
	self._frame.CanvasPosition = Vector2.zero
	self._frame.Visible = true

	local createdCount = 0
	for rowIndex = 1, rowCount do
		local content = rows[PODIUM_SIZE + rowIndex]
		local row, isNew = findOrCreateRow(self, rowIndex)
		row:show(categoryId, {
			Rank = content.Rank,
			Name = content.Name,
			Value = content.Value,
			IsLocal = content.UserId == self._localUserId,
		})

		createdCount += if isNew then 1 else 0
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

--!strict
-- Conteúdo da aba "Top 100": as categorias à esquerda e, à direita, a lista com o pódio (carregando,
-- vazia, indisponível ou com dados) e a linha do próprio jogador, fixa embaixo. Os avisos da lista
-- vão para quem cria o painel, que os mostra ao lado do "Deploy".

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EntranceModule = require(ReplicatedStorage.Shared.Modules.EntranceModule)
local LeaderboardCategories = require(script.Parent.LeaderboardCategories)
local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local LeaderboardFormat = require(script.Parent.LeaderboardFormat)
local LeaderboardList = require(script.Parent.LeaderboardList)
local LeaderboardRow = require(script.Parent.LeaderboardRow)
local LeaderboardServiceClient = require(script.Parent.LeaderboardServiceClient)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TileElements = require(script.Parent.Parent.Ui.TileElements)

local config = LeaderboardConfig.Panel

local menu = SettingsConfig.Menu

type Category = LeaderboardConfig.Category

export type Options = {
	parent: Instance,
	player: Player,
	-- O aviso da categoria aberta; vazio com a aba fechada
	onNoticeChanged: (notice: string) -> (),
}

type State = {
	_player: Player,
	_onNoticeChanged: (notice: string) -> (),
	_categories: LeaderboardCategories.LeaderboardCategories,
	_listColumn: Frame,
	_status: Frame,
	_statusLabel: TextLabel,
	_list: LeaderboardList.LeaderboardList,
	_ownRow: LeaderboardRow.LeaderboardRow,
	_category: Category,
	-- Muda a cada pedido e ao fechar: a resposta de um pedido antigo é ignorada
	_request: number,
	_isUnavailable: boolean, -- o último pedido falhou e pode ser repetido
	_stopEntrance: (() -> ())?,
}

local LeaderboardPanel = {}
LeaderboardPanel.__index = LeaderboardPanel

export type LeaderboardPanel = typeof(setmetatable({} :: State, LeaderboardPanel))

local function findCategory(id: LeaderboardConfig.CategoryId): Category
	for _, category in LeaderboardConfig.Categories do
		if category.Id == id then
			return category
		end
	end

	error(`Categoria inexistente no LeaderboardConfig: {id}`)
end

local function createListColumn(parent: Instance): Frame
	local left = LeaderboardCategories.Width + config.ColumnGap
	local column = Instance.new("Frame")
	column.Name = "Ranking"
	column.Position = UDim2.fromOffset(left, 0)
	column.Size = UDim2.new(1, -left, 1, 0)
	column.BackgroundTransparency = 1
	column.Parent = parent

	return column
end

-- Bloco no lugar da lista, com a mensagem no meio
local function createStatus(position: UDim2, size: UDim2, parent: Instance): (Frame, TextLabel)
	local status = TileElements.createTile(parent)
	status.Name = "Status"
	status.Position = position
	status.Size = size

	local label = SettingsElements.createLabel("", config.StatusTextSize, status)
	label.Size = UDim2.fromScale(1, 1)
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Center

	return status, label
end

-- Fixa embaixo da lista, alinhada às linhas dela, com o contorno de destaque
local function createOwnRow(parent: Instance): LeaderboardRow.LeaderboardRow
	local rowWidth = LeaderboardList.RowWidth
	local row = LeaderboardRow.new(parent)
	row.frame.Name = "OwnRow"
	row.frame.AnchorPoint = Vector2.new(0, 1)
	row.frame.Position = UDim2.new(0, LeaderboardList.RowLeft, 1, 0)
	row.frame.Size = UDim2.new(rowWidth.Scale, rowWidth.Offset, 0, config.OwnRowHeight)
	local border = SettingsElements.addBorder(menu.AccentColor, row.frame)
	border.Thickness = config.OwnRowBorderThickness
	row:hide()

	return row
end

-- No lugar da lista
local function showStatus(self: LeaderboardPanel, text: string)
	self._list:hide()
	self._statusLabel.Text = text
	self._status.Visible = true
end

local function showOwnRow(self: LeaderboardPanel, own: LeaderboardConfig.Own)
	local player = self._player
	self._ownRow:show(self._category.Id, {
		Rank = own.Rank,
		Name = (LeaderboardConfig.OwnStatusTexts :: any)[own.Status] or player.DisplayName,
		Value = own.Value,
		IsLocal = true,
	})
end

-- Pausa a thread na primeira vez, enquanto as linhas são criadas
local function showResponse(self: LeaderboardPanel, response: LeaderboardConfig.Response)
	local rows = response.Rows or {}
	if response.Own then
		showOwnRow(self, response.Own)
	end
	if #rows == 0 then
		showStatus(self, LeaderboardConfig.EmptyText)
		return
	end

	self._status.Visible = false
	self._list:show(self._category.Id, rows)
end

-- Não pausa quem chama. Um pedido novo, ou o fechamento, durante a espera cancela este
local function load(self: LeaderboardPanel, delaySeconds: number)
	self._request += 1
	local request = self._request
	local categoryId = self._category.Id
	self._isUnavailable = false
	self._ownRow:hide()
	showStatus(self, LeaderboardConfig.LoadingText)

	task.spawn(function()
		if delaySeconds > 0 then
			task.wait(delaySeconds)
		end
		if request ~= self._request then
			return
		end

		local response = LeaderboardServiceClient.load(categoryId)
		if request ~= self._request then
			return
		end

		if not response then
			self._isUnavailable = true
			showStatus(self, LeaderboardConfig.UnavailableText)
			return
		end

		showResponse(self, response)
	end)
end

local function selectCategory(self: LeaderboardPanel, category: Category, delaySeconds: number)
	self._category = category
	self._categories:setSelected(category)
	self._onNoticeChanged(LeaderboardFormat.notice(category))
	load(self, delaySeconds)
end

local function stopEntrance(self: LeaderboardPanel)
	if self._stopEntrance then
		self._stopEntrance()
		self._stopEntrance = nil
	end
end

function LeaderboardPanel.new(options: Options): LeaderboardPanel
	local self: LeaderboardPanel
	local parent = options.parent
	local player = options.player
	local listColumn = createListColumn(parent)
	local listPosition = UDim2.new()
	local listSize = UDim2.new(1, 0, 1, -(config.OwnRowGap + config.OwnRowHeight))
	local list = LeaderboardList.new(player.UserId, listColumn)
	list:setBounds(listPosition, listSize)
	local status, statusLabel = createStatus(listPosition, listSize, listColumn)

	self = setmetatable({
		_player = player,
		_onNoticeChanged = options.onNoticeChanged,
		_categories = LeaderboardCategories.new(parent, function(category)
			if category ~= self._category then
				selectCategory(self, category, LeaderboardConfig.CategoryRequestDelay)
			else
				self:retry()
			end
		end),
		_listColumn = listColumn,
		_status = status,
		_statusLabel = statusLabel,
		_list = list,
		_ownRow = createOwnRow(listColumn),
		_category = findCategory(LeaderboardConfig.DefaultCategory),
		_request = 0,
		_isUnavailable = false,
		_stopEntrance = nil :: (() -> ())?,
	}, LeaderboardPanel)

	return self
end

-- A aba abre sempre na categoria padrão
function LeaderboardPanel.show(self: LeaderboardPanel)
	selectCategory(self, findCategory(LeaderboardConfig.DefaultCategory), 0)

	stopEntrance(self)
	local objects = self._categories:getObjects()
	table.insert(objects, self._listColumn)
	self._stopEntrance = EntranceModule.playObjects(objects)
end

-- Toque na aba ou na categoria já aberta: só repete um pedido que falhou
function LeaderboardPanel.retry(self: LeaderboardPanel)
	if self._isUnavailable then
		load(self, 0)
	end
end

-- A aba foi fechada: o pedido em espera não é enviado, e a resposta pendente não vale mais
function LeaderboardPanel.hide(self: LeaderboardPanel)
	self._request += 1
	self._list:hide()
	stopEntrance(self)
	self._onNoticeChanged("")
end

function LeaderboardPanel.Destroy(self: LeaderboardPanel)
	self:hide()
	self._categories:Destroy()
	self._list:Destroy()
	self._listColumn:Destroy()
end

return LeaderboardPanel

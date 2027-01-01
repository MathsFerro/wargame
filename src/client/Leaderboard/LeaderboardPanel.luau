--!strict
-- Conteúdo da aba "Top 100": as categorias à esquerda e, à direita, a lista (carregando, vazia,
-- indisponível ou com dados) e a linha do próprio jogador.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EntranceModule = require(ReplicatedStorage.Shared.Modules.EntranceModule)
local LeaderboardCategories = require(script.Parent.LeaderboardCategories)
local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local LeaderboardList = require(script.Parent.LeaderboardList)
local LeaderboardRow = require(script.Parent.LeaderboardRow)
local LeaderboardServiceClient = require(script.Parent.LeaderboardServiceClient)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = LeaderboardConfig.Panel

-- À direita do título e da linha própria, para alinharem com as linhas da lista
local SCROLL_BAR_SPACE = ui.ScrollBar.Thickness + ui.ScrollBar.Gap

type Category = LeaderboardConfig.Category

type State = {
	_player: Player,
	_categories: LeaderboardCategories.LeaderboardCategories,
	_listColumn: Frame,
	_valueTitle: TextLabel,
	_status: TextLabel,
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

local function createHeading(text: string, left: number, parent: Instance): TextLabel
	local heading = SettingsElements.createLabel(text, config.HeadingTextSize, parent)
	heading.Position = UDim2.fromOffset(left, 0)
	heading.Size = UDim2.fromOffset(config.ValueWidth, config.HeadingHeight)
	heading.TextColor3 = ui.MutedTextColor

	return heading
end

-- Os títulos das colunas. Devolve o do valor, que muda com a categoria
local function createHeadings(parent: Instance): TextLabel
	createHeading(LeaderboardConfig.RankTitle, config.RankInset, parent)
	createHeading(LeaderboardConfig.NameTitle, config.RankInset + config.RankWidth, parent)

	local valueTitle = createHeading("", 0, parent)
	valueTitle.AnchorPoint = Vector2.new(1, 0)
	valueTitle.Position = UDim2.new(1, -(SCROLL_BAR_SPACE + config.ValueInset), 0, 0)
	valueTitle.TextXAlignment = Enum.TextXAlignment.Right

	return valueTitle
end

local function createStatus(position: UDim2, size: UDim2, parent: Instance): TextLabel
	local status = SettingsElements.createLabel("", config.StatusTextSize, parent)
	status.Name = "Status"
	status.Position = position
	status.Size = size
	status.TextWrapped = true
	status.TextXAlignment = Enum.TextXAlignment.Center

	return status
end

local function createOwnRow(parent: Instance): LeaderboardRow.LeaderboardRow
	local row = LeaderboardRow.new(false, parent)
	row.frame.Name = "OwnRow"
	row.frame.AnchorPoint = Vector2.new(0, 1)
	row.frame.Position = UDim2.fromScale(0, 1)
	row.frame.Size = UDim2.new(1, -SCROLL_BAR_SPACE, 0, config.OwnRowHeight)
	row:hide()

	return row
end

-- No lugar da lista
local function showStatus(self: LeaderboardPanel, text: string)
	self._list:hide()
	self._status.Text = text
	self._status.Visible = true
end

local function showOwnRow(self: LeaderboardPanel, own: LeaderboardConfig.Own)
	local player = self._player
	self._ownRow:show(self._category.Id, {
		UserId = player.UserId,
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
	self._valueTitle.Text = category.ValueTitle
	load(self, delaySeconds)
end

local function stopEntrance(self: LeaderboardPanel)
	if self._stopEntrance then
		self._stopEntrance()
		self._stopEntrance = nil
	end
end

function LeaderboardPanel.new(parent: Instance, player: Player): LeaderboardPanel
	local self: LeaderboardPanel
	local listColumn = createListColumn(parent)
	local listPosition = UDim2.fromOffset(0, config.HeadingHeight)
	local listSize =
		UDim2.new(1, 0, 1, -(config.HeadingHeight + config.OwnRowGap + config.OwnRowHeight))
	local list = LeaderboardList.new(player.UserId, listColumn)
	list:setBounds(listPosition, listSize)

	self = setmetatable({
		_player = player,
		_categories = LeaderboardCategories.new(parent, function(category)
			if category ~= self._category then
				selectCategory(self, category, LeaderboardConfig.CategoryRequestDelay)
			else
				self:retry()
			end
		end),
		_listColumn = listColumn,
		_valueTitle = createHeadings(listColumn),
		_status = createStatus(listPosition, listSize, listColumn),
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
end

function LeaderboardPanel.Destroy(self: LeaderboardPanel)
	self:hide()
	self._categories:Destroy()
	self._list:Destroy()
	self._listColumn:Destroy()
end

return LeaderboardPanel

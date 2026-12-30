--!strict
-- Conteúdo da aba de Profile, em três estados: carregando, dados e indisponível.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local ProfileConfig = require(ReplicatedStorage.Shared.ProfileConfig)
local ProfileElements = require(script.Parent.ProfileElements)
local ProfileFormat = require(script.Parent.ProfileFormat)
local ProfileServiceClient = require(script.Parent.ProfileServiceClient)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)

local config = ProfileConfig.Panel

type State = {
	_content: Frame,
	_status: TextLabel,
	_band: ProfileElements.LevelBand,
	_values: { [ProfileConfig.CardId]: TextLabel },
	-- Muda a cada abertura e fechamento: a resposta de um pedido antigo é ignorada
	_request: number,
	_isUnavailable: boolean, -- o último pedido falhou e pode ser repetido
}

local ProfilePanel = {}
ProfilePanel.__index = ProfilePanel

export type ProfilePanel = typeof(setmetatable({} :: State, ProfilePanel))

local function createContent(parent: Instance): Frame
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.AnchorPoint = Vector2.new(0.5, 0.5)
	content.Position = UDim2.fromScale(0.5, 0.5)
	content.Size = UDim2.fromScale(1, 1)
	content.BackgroundTransparency = 1
	content.Parent = parent

	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(math.huge, config.MaxHeight)
	limit.Parent = content

	return content
end

local function createGrid(content: Instance): Frame
	local top = config.LevelBandHeight + config.Gap
	local grid = Instance.new("Frame")
	grid.Name = "Grid"
	grid.Position = UDim2.fromOffset(0, top)
	grid.Size = UDim2.new(1, 0, 1, -top)
	grid.BackgroundTransparency = 1
	grid.Parent = content

	local columns = config.Columns
	local rows = math.ceil(#ProfileConfig.Cards / columns)
	-- Arredondado para cima, para a última coluna nunca passar para a linha de baixo
	local widthGap = math.ceil(config.Gap * (columns - 1) / columns)
	local heightGap = math.ceil(config.Gap * (rows - 1) / rows)
	local layout = Instance.new("UIGridLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.FillDirectionMaxCells = columns
	layout.CellPadding = UDim2.fromOffset(config.Gap, config.Gap)
	layout.CellSize = UDim2.new(1 / columns, -widthGap, 1 / rows, -heightGap)
	layout.Parent = grid

	return grid
end

local function createValues(grid: Instance): { [ProfileConfig.CardId]: TextLabel }
	local values: { [ProfileConfig.CardId]: TextLabel } = {}
	for order, card in ProfileConfig.Cards do
		local value = ProfileElements.createStatCard(card, grid)
		local frame = value.Parent :: Frame
		frame.LayoutOrder = order
		values[card.Id] = value
	end

	return values
end

local function createStatus(parent: Instance): TextLabel
	local status = SettingsElements.createLabel("", config.StatusTextSize, parent)
	status.Name = "Status"
	status.Size = UDim2.fromScale(1, 1)
	status.TextWrapped = true
	status.TextXAlignment = Enum.TextXAlignment.Center

	return status
end

local function showStatus(self: ProfilePanel, text: string)
	self._content.Visible = false
	self._status.Visible = true
	self._status.Text = text
end

local function showProfile(self: ProfilePanel, profile: ProfileConfig.Profile)
	local band = self._band
	local level = string.gsub(ProfileConfig.LevelText, "{level}", tostring(profile.Level))
	band.levelText.Text = level
	band.fill.Size = UDim2.fromScale(math.clamp(profile.XpInLevel / profile.XpToNext, 0, 1), 1)

	band.xpText.Text = LevelModule.formatXp(profile.XpInLevel, profile.XpToNext)

	for id, value in self._values do
		value.Text = ProfileFormat.card(id, profile)
	end

	self._status.Visible = false
	self._content.Visible = true
end

function ProfilePanel.new(parent: Instance): ProfilePanel
	local content = createContent(parent)

	return setmetatable({
		_content = content,
		_status = createStatus(parent),
		_band = ProfileElements.createLevelBand(content),
		_values = createValues(createGrid(content)),
		_request = 0,
		_isUnavailable = false,
	}, ProfilePanel)
end

-- Pede os dados de novo a cada abertura da aba. Não pausa quem chama
function ProfilePanel.load(self: ProfilePanel)
	self._request += 1
	local request = self._request
	self._isUnavailable = false
	showStatus(self, ProfileConfig.LoadingText)

	task.spawn(function()
		local profile = ProfileServiceClient.load()
		if request ~= self._request then
			return
		end

		if not profile then
			self._isUnavailable = true
			showStatus(self, ProfileConfig.UnavailableText)
			return
		end

		showProfile(self, profile)
	end)
end

-- Toque na aba já aberta: só repete um pedido que falhou, nunca em paralelo com outro
function ProfilePanel.retry(self: ProfilePanel)
	if self._isUnavailable then
		self:load()
	end
end

-- A aba foi fechada: a resposta pendente não vale mais
function ProfilePanel.cancel(self: ProfilePanel)
	self._request += 1
end

function ProfilePanel.Destroy(self: ProfilePanel)
	self:cancel()
	self._content:Destroy()
	self._status:Destroy()
end

return ProfilePanel

--!strict
-- Conteúdo da aba de Profile, em três estados: carregando, dados e indisponível. Com dados, o
-- cartão do jogador fica à esquerda e, à direita, os blocos de combate e as listas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCatalog = require(script.Parent.Parent.Loadout.LoadoutCatalog)
local ProfileConfig = require(ReplicatedStorage.Shared.ProfileConfig)
local ProfileElements = require(script.Parent.ProfileElements)
local ProfileFormat = require(script.Parent.ProfileFormat)
local ProfilePlayerCard = require(script.Parent.ProfilePlayerCard)
local ProfileServiceClient = require(script.Parent.ProfileServiceClient)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local TileElements = require(script.Parent.Parent.Ui.TileElements)

local config = ProfileConfig.Panel
local sections = ProfileConfig.Sections

type State = {
	_content: Frame,
	_status: Frame,
	_statusLabel: TextLabel,
	_playerCard: ProfilePlayerCard.PlayerCard,
	_values: ProfileElements.Values,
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
	content.Size = UDim2.fromScale(1, 1)
	content.BackgroundTransparency = 1
	content.Parent = parent

	return content
end

-- À direita do cartão do jogador: os blocos de combate em cima e as listas lado a lado embaixo
local function createSections(content: Instance): ProfileElements.Values
	local values: ProfileElements.Values = {}
	local left = config.PlayerWidth + config.Gap
	local halfGap = config.Gap / 2
	local listsTop = ProfileElements.getGridHeight(sections.Combat) + config.Gap

	local area = Instance.new("Frame")
	area.Name = "Sections"
	area.Position = UDim2.fromOffset(left, 0)
	area.Size = UDim2.new(1, -left, 1, 0)
	area.BackgroundTransparency = 1
	area.Parent = content

	ProfileElements.fillGrid(sections.Combat, area, values)
	for index, section in { sections.Match, sections.Build } do
		local list = ProfileElements.createList(section, area, values)
		list.Position = UDim2.new((index - 1) / 2, (index - 1) * halfGap, 0, listsTop)
		list.Size = UDim2.new(0.5, -halfGap, 1, -listsTop)
	end

	return values
end

-- Bloco na área toda, com a mensagem no meio
local function createStatus(parent: Instance): (Frame, TextLabel)
	local status = TileElements.createTile(parent)
	status.Name = "Status"
	status.Size = UDim2.fromScale(1, 1)

	local label = SettingsElements.createLabel("", config.StatusTextSize, status)
	label.Size = UDim2.fromScale(1, 1)
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Center

	return status, label
end

local function showStatus(self: ProfilePanel, text: string)
	self._content.Visible = false
	self._status.Visible = true
	self._statusLabel.Text = text
end

local function showProfile(self: ProfilePanel, profile: ProfileConfig.Profile)
	self._playerCard:show(profile)
	for id, value in self._values do
		value.Text = ProfileFormat.stat(id, profile)
	end

	self._status.Visible = false
	self._content.Visible = true
end

function ProfilePanel.new(parent: Instance, player: Player): ProfilePanel
	local content = createContent(parent)
	local status, statusLabel = createStatus(parent)

	return setmetatable({
		_content = content,
		_status = status,
		_statusLabel = statusLabel,
		_playerCard = ProfilePlayerCard.new(content, player),
		_values = createSections(content),
		_request = 0,
		_isUnavailable = false,
	}, ProfilePanel)
end

-- O próximo item que o nível libera, no pé do cartão do jogador. Sem item, o bloco some
function ProfilePanel.showNextUnlock(
	self: ProfilePanel,
	item: LoadoutCatalog.Item?,
	progress: number
)
	self._playerCard:showNextUnlock(item, progress)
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
	self._playerCard:Destroy()
	self._content:Destroy()
	self._status:Destroy()
end

return ProfilePanel

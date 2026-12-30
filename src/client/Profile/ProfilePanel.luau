--!strict
-- Conteúdo da aba de Profile, em três estados: carregando, dados e indisponível.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProfileConfig = require(ReplicatedStorage.Shared.ProfileConfig)
local ProfileElements = require(script.Parent.ProfileElements)
local ProfileFormat = require(script.Parent.ProfileFormat)
local ProfilePlayerCard = require(script.Parent.ProfilePlayerCard)
local ProfileServiceClient = require(script.Parent.ProfileServiceClient)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)

local config = ProfileConfig.Panel
local sections = ProfileConfig.Sections

type State = {
	_content: Frame,
	_status: TextLabel,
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

-- À direita do cartão do jogador: "Combat" em cima e as listas lado a lado embaixo
local function createSections(content: Instance): ProfileElements.Values
	local values: ProfileElements.Values = {}
	local left = config.PlayerWidth + config.Gap
	local halfGap = config.Gap / 2
	local fraction = config.CombatHeightFraction

	local area = Instance.new("Frame")
	area.Name = "Sections"
	area.Position = UDim2.fromOffset(left, 0)
	area.Size = UDim2.new(1, -left, 1, 0)
	area.BackgroundTransparency = 1
	area.Parent = content

	local combat = ProfileElements.createSection(sections.Combat.Title, area)
	combat.frame.Size = UDim2.new(1, 0, fraction, -halfGap)
	ProfileElements.fillGrid(sections.Combat, combat.body, values)

	for index, section in { sections.Match, sections.Build } do
		local list = ProfileElements.createSection(section.Title, area)
		list.frame.Position = UDim2.new((index - 1) / 2, (index - 1) * halfGap, fraction, halfGap)
		list.frame.Size = UDim2.new(0.5, -halfGap, 1 - fraction, -halfGap)
		ProfileElements.fillList(section, list.body, values)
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
	self._playerCard:show(profile)
	for id, value in self._values do
		value.Text = ProfileFormat.stat(id, profile)
	end

	self._status.Visible = false
	self._content.Visible = true
end

function ProfilePanel.new(parent: Instance, player: Player): ProfilePanel
	local content = createContent(parent)

	return setmetatable({
		_content = content,
		_status = createStatus(parent),
		_playerCard = ProfilePlayerCard.new(content, player),
		_values = createSections(content),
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

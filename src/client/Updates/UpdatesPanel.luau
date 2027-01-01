--!strict
-- Conteúdo da aba de novidades, só para leitura, e a regra do selo dela na tela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutScrollArea = require(script.Parent.Parent.Loadout.LoadoutScrollArea)
local UpdatesConfig = require(ReplicatedStorage.Shared.UpdatesConfig)
local UpdatesElements = require(script.Parent.UpdatesElements)
local UpdatesServiceClient = require(script.Parent.UpdatesServiceClient)

local config = UpdatesConfig.Panel

type BadgeCallback = (isVisible: boolean) -> ()

type State = {
	_scrollArea: LoadoutScrollArea.LoadoutScrollArea,
	-- Nesta sessão: os blocos já foram montados. Aberta antes de os dados chegarem, o server é
	-- avisado quando eles chegarem
	_wasOpened: boolean,
	_badgeCallback: BadgeCallback?,
	_connection: RBXScriptConnection?,
}

local UpdatesPanel = {}
UpdatesPanel.__index = UpdatesPanel

export type UpdatesPanel = typeof(setmetatable({} :: State, UpdatesPanel))

-- O selo some assim que a aba é aberta, sem esperar o server
local function refreshBadge(self: UpdatesPanel)
	local hasUnseen = UpdatesServiceClient.hasUnseen()
	if hasUnseen and self._wasOpened then
		UpdatesServiceClient.markSeen()
	end
	if self._badgeCallback then
		self._badgeCallback(hasUnseen and not self._wasOpened)
	end
end

-- A área já nasce com a altura final; os blocos só são montados na primeira abertura
function UpdatesPanel.new(parent: Instance): UpdatesPanel
	local scrollArea = LoadoutScrollArea.new(parent, {
		minHeight = UpdatesElements.getHeight(UpdatesConfig.Versions),
		gap = config.ContentGap,
		padding = config.ContentPadding,
		verticalAlignment = Enum.VerticalAlignment.Top,
	})

	local self: UpdatesPanel = setmetatable({
		_scrollArea = scrollArea,
		_wasOpened = false,
		_badgeCallback = nil :: BadgeCallback?,
		_connection = nil :: RBXScriptConnection?,
	}, UpdatesPanel)
	self._connection = UpdatesServiceClient.onUnseenChanged(function()
		refreshBadge(self)
	end)

	return self
end

-- Avisa na hora e a cada mudança
function UpdatesPanel.onBadgeChanged(self: UpdatesPanel, callback: BadgeCallback)
	self._badgeCallback = callback
	refreshBadge(self)
end

-- A aba apareceu: a lista volta ao topo
function UpdatesPanel.show(self: UpdatesPanel)
	if not self._wasOpened then
		self._wasOpened = true
		UpdatesElements.fill(UpdatesConfig.Versions, self._scrollArea:getHolder())
	end
	self._scrollArea:scrollToTop()
	refreshBadge(self)
end

function UpdatesPanel.Destroy(self: UpdatesPanel)
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
	self._scrollArea:Destroy()
end

return UpdatesPanel

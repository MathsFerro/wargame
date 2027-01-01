--!strict
-- Tela de loadout: guarda os itens equipados, o que está sendo visto e a aba, e monta as partes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local EntranceModule = require(ReplicatedStorage.Shared.Modules.EntranceModule)
local LeaderboardPanel = require(script.Parent.Parent.Leaderboard.LeaderboardPanel)
local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutDeployButton = require(script.Parent.LoadoutDeployButton)
local LoadoutDetails = require(script.Parent.LoadoutDetails)
local LoadoutItemList = require(script.Parent.LoadoutItemList)
local LoadoutLayout = require(script.Parent.LoadoutLayout)
local LoadoutLevelBadge = require(script.Parent.LoadoutLevelBadge)
local LoadoutPassServiceClient = require(script.Parent.LoadoutPassServiceClient)
local LoadoutSlots = require(script.Parent.LoadoutSlots)
local LoadoutTabs = require(script.Parent.LoadoutTabs)
local LoadoutWarning = require(script.Parent.LoadoutWarning)
local ProfilePanel = require(script.Parent.Parent.Profile.ProfilePanel)
local ShopPanel = require(script.Parent.Parent.Shop.ShopPanel)
local UnlockConfig = require(ReplicatedStorage.Shared.UnlockConfig)
local UnlockModule = require(ReplicatedStorage.Shared.Modules.UnlockModule)
local UpdatesPanel = require(script.Parent.Parent.Updates.UpdatesPanel)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = LoadoutConfig.Screen

type State = {
	_layout: LoadoutLayout.Layout,
	_slots: LoadoutSlots.LoadoutSlots,
	_items: LoadoutItemList.LoadoutItemList,
	_details: LoadoutDetails.LoadoutDetails,
	_deployButton: LoadoutDeployButton.LoadoutDeployButton,
	_tabs: LoadoutTabs.LoadoutTabs,
	_levelBadge: LoadoutLevelBadge.LoadoutLevelBadge,
	_profile: ProfilePanel.ProfilePanel,
	_shop: ShopPanel.ShopPanel,
	_leaderboard: LeaderboardPanel.LeaderboardPanel,
	_updates: UpdatesPanel.UpdatesPanel,
	_warning: LoadoutWarning.LoadoutWarning,
	_tab: LoadoutTabs.Tab,
	_isNextRespawn: boolean, -- aberta em vida: a troca só vale no próximo nascimento
	_equipped: LoadoutConfig.Loadout,
	_slot: LoadoutConfig.Slot,
	_viewedId: string,
	_level: number, -- só para a tela; quem decide o bloqueio é o server
	_darkenTween: Tween,
	_stopEntrance: (() -> ())?,
}

local LoadoutScreen = {}
LoadoutScreen.__index = LoadoutScreen

export type LoadoutScreen = typeof(setmetatable({} :: State, LoadoutScreen))

local function render(self: LoadoutScreen)
	local equippedId = self._equipped[self._slot]
	local function isLocked(itemId: string): boolean
		return not UnlockModule.isUnlocked(itemId, self._level)
			and not LoadoutPassServiceClient.isOwned(itemId)
	end
	local isViewedLocked = isLocked(self._viewedId)

	self._slots:setSelected(self._slot)
	self._items:show(self._slot, self._viewedId, equippedId, isLocked)
	self._details:show(
		LoadoutCatalog.Items[self._viewedId],
		self._viewedId == equippedId,
		isViewedLocked,
		if isViewedLocked then LoadoutPassServiceClient.getPrice(self._viewedId) else nil
	)
end

-- O aviso de troca no respawn é só da aba do loadout
local function updateWarning(self: LoadoutScreen)
	self._warning:setVisible(self._isNextRespawn and self._tab == "Loadout")
end

local function stopEntrance(self: LoadoutScreen)
	if self._stopEntrance then
		self._stopEntrance()
		self._stopEntrance = nil
	end
end

-- A mesma entrada da loja: as seções, os cartões à vista e o painel do item
local function playEntrance(self: LoadoutScreen)
	local objects = self._slots:getObjects()
	for _, card in self._items:getVisibleCards() do
		table.insert(objects, card)
	end
	table.insert(objects, self._layout.detailColumn)
	self._stopEntrance = EntranceModule.playObjects(objects)
end

-- Abrir o Profile ou o Top 100 pede os dados de novo; sair descarta o pedido pendente
local function showTab(self: LoadoutScreen, tab: LoadoutTabs.Tab)
	local isLoadout = tab == "Loadout"
	local isProfile = tab == "Profile"
	local isShop = tab == "Shop"
	local isLeaderboard = tab == "Leaderboard"
	local isUpdates = tab == "Updates"
	local layout = self._layout
	self._tab = tab
	self._tabs:setSelected(tab)
	layout.slotColumn.Visible = isLoadout
	layout.cardColumn.Visible = isLoadout
	layout.detailColumn.Visible = isLoadout
	layout.profileColumn.Visible = isProfile
	layout.shopColumn.Visible = isShop
	layout.leaderboardColumn.Visible = isLeaderboard
	layout.updatesColumn.Visible = isUpdates
	updateWarning(self)

	stopEntrance(self)
	if isLoadout then
		playEntrance(self)
	end

	if isProfile then
		self._profile:load()
	else
		self._profile:cancel()
	end

	if isShop then
		self._shop:show()
	else
		self._shop:hide()
	end

	if isLeaderboard then
		self._leaderboard:show()
	else
		self._leaderboard:hide()
	end

	if isUpdates then
		self._updates:show()
	end
end

-- Um slot abre mostrando o item equipado nele ou, sem nenhum, o primeiro da seção, com a lista
-- já rolada até ele
local function selectSlot(self: LoadoutScreen, slot: LoadoutConfig.Slot)
	local equippedId = self._equipped[slot]
	self._slot = slot
	self._viewedId = if LoadoutCatalog.Items[equippedId]
		then equippedId
		else LoadoutCatalog.findFirstId(slot)
	render(self)
	self._items:scrollTo(self._viewedId)
end

local function view(self: LoadoutScreen, itemId: string)
	self._viewedId = itemId
	render(self)
end

local function equipViewed(self: LoadoutScreen)
	self._equipped[self._slot] = self._viewedId
	render(self)
end

function LoadoutScreen.new(playerGui: Instance): LoadoutScreen
	local layout = LoadoutLayout.create(playerGui)
	local self: LoadoutScreen

	self = setmetatable({
		_layout = layout,
		_slots = LoadoutSlots.new(layout.slotColumn, function(slot)
			selectSlot(self, slot)
		end),
		_items = LoadoutItemList.new(layout.cardColumn, function(itemId)
			view(self, itemId)
		end),
		_details = LoadoutDetails.new(layout.detailColumn),
		_deployButton = LoadoutDeployButton.new(layout.footer),
		_tabs = LoadoutTabs.new(layout.header, function(tab)
			if tab ~= self._tab then
				showTab(self, tab)
			elseif tab == "Profile" then
				self._profile:retry()
			elseif tab == "Leaderboard" then
				self._leaderboard:retry()
			end
		end),
		_levelBadge = LoadoutLevelBadge.new(layout.header),
		_profile = ProfilePanel.new(layout.profileColumn, Players.LocalPlayer),
		_shop = ShopPanel.new(layout.shopColumn),
		_leaderboard = LeaderboardPanel.new(layout.leaderboardColumn, Players.LocalPlayer),
		_updates = UpdatesPanel.new(layout.updatesColumn),
		_warning = LoadoutWarning.new(playerGui, layout.panel),
		_tab = "Loadout" :: LoadoutTabs.Tab,
		_isNextRespawn = false,
		_equipped = table.clone(LoadoutConfig.DefaultLoadout),
		_slot = "Primary" :: LoadoutConfig.Slot,
		_viewedId = LoadoutConfig.DefaultLoadout.Primary,
		_level = UnlockConfig.BaseLevel,
		_stopEntrance = nil :: (() -> ())?,
		_darkenTween = TweenService:Create(
			layout.backdrop,
			TweenInfo.new(config.DarkenDuration),
			{ BackgroundTransparency = config.DarkBackdropTransparency }
		),
	}, LoadoutScreen)

	self._details:onEquipPressed(function()
		equipViewed(self)
	end)
	self._updates:onBadgeChanged(function(isVisible)
		self._tabs:setBadgeVisible("Updates", isVisible)
	end)
	self:setCountdown(0)

	return self
end

function LoadoutScreen.open(self: LoadoutScreen, selection: LoadoutConfig.Loadout)
	self._equipped = table.clone(selection)
	self._deployButton:setMessage("")
	selectSlot(self, "Primary")
	showTab(self, "Loadout")
	self._darkenTween:Cancel()
	self._layout.backdrop.BackgroundTransparency = ui.BackdropTransparency
	self._layout.screen.Enabled = true
end

function LoadoutScreen.close(self: LoadoutScreen)
	self._layout.screen.Enabled = false
	stopEntrance(self)
	self._profile:cancel()
	self._shop:hide()
	self._leaderboard:hide()
	-- No toque o aviso é de outra ScreenGui: não some junto com a tela
	self._warning:setVisible(false)
end

function LoadoutScreen.isOpen(self: LoadoutScreen): boolean
	return self._layout.screen.Enabled
end

-- Destrava os cartões na hora, inclusive com a tela aberta. Não equipa nada. Sem nível (dados
-- não carregados), valem só os itens livres e o header fica sem ele
-- fraction: quanto do nível atual já foi feito, de 0 a 1. Só mexe na barra do header
function LoadoutScreen.setLevelProgress(self: LoadoutScreen, fraction: number)
	self._levelBadge:setProgress(fraction)
end

function LoadoutScreen.setLevel(self: LoadoutScreen, level: number?)
	self._level = level or UnlockConfig.BaseLevel
	self._levelBadge:show(level)
	render(self)
end

-- Redesenha depois de chegar a posse ou o preço de um item
function LoadoutScreen.refresh(self: LoadoutScreen)
	render(self)
	self._shop:refreshPasses()
end

-- Marca um item recém-comprado no slot dele, sem mudar o que está sendo visto
function LoadoutScreen.equip(self: LoadoutScreen, itemId: string)
	local slot = LoadoutCatalog.Items[itemId].Slot
	local equipped = self._equipped :: any
	equipped[slot] = itemId
	self:refresh()
end

function LoadoutScreen.onBuyPressed(self: LoadoutScreen, callback: (itemId: string) -> ())
	self._details:onBuyPressed(function()
		callback(self._viewedId)
	end)
end

-- Os itens equipados, não o que está só sendo visto
function LoadoutScreen.getSelection(self: LoadoutScreen): LoadoutConfig.Loadout
	return table.clone(self._equipped)
end

-- A volta da contagem encerra o pedido em andamento
function LoadoutScreen.setCountdown(self: LoadoutScreen, remainingSeconds: number)
	self._isNextRespawn = false
	updateWarning(self)
	self._deployButton:setCountdown(remainingSeconds)
	self._details:setDeploying(false)
end

-- Jogador vivo: confirma a troca para o próximo nascimento, com o aviso
function LoadoutScreen.setNextRespawn(self: LoadoutScreen)
	self._isNextRespawn = true
	updateWarning(self)
	self._deployButton:setNextRespawn()
	self._details:setDeploying(false)
end

-- Volta ao normal na próxima abertura
function LoadoutScreen.darken(self: LoadoutScreen)
	self._darkenTween:Play()
end

-- Sem "Equip" durante o pedido: o personagem nasce com os itens já enviados
function LoadoutScreen.setDeploying(self: LoadoutScreen)
	self._deployButton:setDeploying()
	self._details:setDeploying(true)
end

function LoadoutScreen.setMessage(self: LoadoutScreen, message: string)
	self._deployButton:setMessage(message)
end

function LoadoutScreen.onDeployPressed(self: LoadoutScreen, callback: () -> ())
	self._deployButton:onPressed(callback)
end

function LoadoutScreen.Destroy(self: LoadoutScreen)
	stopEntrance(self)
	for _, connection in self._layout.connections do
		connection:Disconnect()
	end
	self._slots:Destroy()
	self._items:Destroy()
	self._details:Destroy()
	self._deployButton:Destroy()
	self._tabs:Destroy()
	self._profile:Destroy()
	self._shop:Destroy()
	self._leaderboard:Destroy()
	self._updates:Destroy()
	self._warning:Destroy()
	self._layout.screen:Destroy()
end

return LoadoutScreen

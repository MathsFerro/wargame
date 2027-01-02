--!strict
-- Tela de loadout: guarda os itens equipados, a aba e o que o menu do "CHANGE" mostra, e monta as
-- partes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local EntranceModule = require(ReplicatedStorage.Shared.Modules.EntranceModule)
local LeaderboardPanel = require(script.Parent.Parent.Leaderboard.LeaderboardPanel)
local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutChangeMenu = require(script.Parent.LoadoutChangeMenu)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutDeployButton = require(script.Parent.LoadoutDeployButton)
local LoadoutLayout = require(script.Parent.LoadoutLayout)
local LoadoutLevelBadge = require(script.Parent.LoadoutLevelBadge)
local LoadoutMosaic = require(script.Parent.LoadoutMosaic)
local LoadoutNextUnlock = require(script.Parent.LoadoutNextUnlock)
local LoadoutPassServiceClient = require(script.Parent.LoadoutPassServiceClient)
local LoadoutResize = require(script.Parent.LoadoutResize)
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
	_mosaic: LoadoutMosaic.LoadoutMosaic,
	_menu: LoadoutChangeMenu.LoadoutChangeMenu,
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
	_slot: LoadoutConfig.Slot, -- o do menu do "CHANGE"
	_viewedId: string, -- o item visto no menu
	_level: number, -- só para a tela; quem decide o bloqueio é o server
	_shownLevel: number?, -- nil sem os dados carregados
	_totalXp: number?, -- nil sem os dados carregados
	_darkenTween: Tween,
	_stopEntrance: (() -> ())?,
	_stopResize: () -> (),
	_changeMenuCallback: ((isOpen: boolean) -> ())?,
}

local LoadoutScreen = {}
LoadoutScreen.__index = LoadoutScreen

export type LoadoutScreen = typeof(setmetatable({} :: State, LoadoutScreen))

local function isLocked(self: LoadoutScreen, itemId: string): boolean
	return not UnlockModule.isUnlocked(itemId, self._level)
		and not LoadoutPassServiceClient.isOwned(itemId)
end

-- Sem os dados carregados não há o que prometer: o bloco some
local function renderNextUnlock(self: LoadoutScreen)
	local level = self._shownLevel
	local totalXp = self._totalXp
	local item = if level
		then LoadoutNextUnlock.find(level, LoadoutPassServiceClient.isOwned)
		else nil
	if not item or not level or not totalXp then
		self._mosaic:showNextUnlock(nil, 0)
		self._profile:showNextUnlock(nil, 0)
		return
	end

	local progress = LoadoutNextUnlock.getProgress(item, level, totalXp)
	self._mosaic:showNextUnlock(item, progress)
	self._profile:showNextUnlock(item, progress)
end

local function getMenuView(self: LoadoutScreen): LoadoutChangeMenu.View
	local viewedId = self._viewedId

	return {
		slot = self._slot,
		viewedId = viewedId,
		equippedId = self._equipped[self._slot],
		level = self._level,
		shownLevel = self._shownLevel,
		isLocked = function(itemId: string): boolean
			return isLocked(self, itemId)
		end,
		price = if isLocked(self, viewedId)
			then LoadoutPassServiceClient.getPrice(viewedId)
			else nil,
	}
end

local function render(self: LoadoutScreen)
	self._mosaic:show(self._equipped)
	renderNextUnlock(self)
	if self._menu:isOpen() then
		self._menu:show(getMenuView(self))
	end
end

-- O aviso de troca no respawn é só da aba do loadout e do menu do "CHANGE", que é dela
local function updateWarning(self: LoadoutScreen)
	self._warning:setVisible(self._isNextRespawn and self._tab == "Loadout")
end

local function stopEntrance(self: LoadoutScreen)
	if self._stopEntrance then
		self._stopEntrance()
		self._stopEntrance = nil
	end
end

-- A mesma entrada da loja, um bloco do mosaico depois do outro
local function playEntrance(self: LoadoutScreen)
	self._stopEntrance = EntranceModule.playObjects(self._mosaic:getObjects())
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
	layout.mosaicColumn.Visible = isLoadout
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

-- Com o menu aberto, o conjunto atrás dele some: os toques não chegam aos botões dele e as miniaturas
-- não são desenhadas à toa
local function notifyChangeMenu(self: LoadoutScreen)
	self._layout.panel.Visible = not self._menu:isOpen()
	if self._changeMenuCallback then
		self._changeMenuCallback(self._menu:isOpen())
	end
end

local function closeMenu(self: LoadoutScreen)
	self._menu:close()
	notifyChangeMenu(self)
end

-- O menu abre no item equipado no slot ou, sem nenhum, no primeiro da trilha, já rolada até ele
local function openMenu(self: LoadoutScreen, slot: LoadoutConfig.Slot)
	local equippedId = self._equipped[slot]
	self._slot = slot
	self._viewedId = if LoadoutCatalog.Items[equippedId]
		then equippedId
		else LoadoutCatalog.findFirstId(slot)
	self._menu:open(getMenuView(self))
	notifyChangeMenu(self)
end

local function view(self: LoadoutScreen, itemId: string)
	self._viewedId = itemId
	render(self)
end

-- O menu continua aberto: só o "X" volta ao mosaico
local function equipViewed(self: LoadoutScreen)
	self._equipped[self._slot] = self._viewedId
	render(self)
end

function LoadoutScreen.new(playerGui: Instance): LoadoutScreen
	local layout = LoadoutLayout.create(playerGui)
	local self: LoadoutScreen

	self = setmetatable({
		_layout = layout,
		_mosaic = LoadoutMosaic.new(LoadoutLayout.getContentSize(layout), layout.mosaicColumn),
		_menu = LoadoutChangeMenu.new(layout.changeMenuHost),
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
		_leaderboard = LeaderboardPanel.new({
			parent = layout.leaderboardColumn,
			player = Players.LocalPlayer,
			-- Os avisos da lista ficam ao lado do "Deploy"
			onNoticeChanged = function(notice)
				self._deployButton:setNote(notice)
			end,
		}),
		_updates = UpdatesPanel.new(layout.updatesColumn),
		_warning = LoadoutWarning.new(playerGui),
		_tab = "Loadout" :: LoadoutTabs.Tab,
		_isNextRespawn = false,
		_equipped = table.clone(LoadoutConfig.DefaultLoadout),
		_slot = "Primary" :: LoadoutConfig.Slot,
		_viewedId = LoadoutConfig.DefaultLoadout.Primary,
		_level = UnlockConfig.BaseLevel,
		_shownLevel = nil :: number?,
		_totalXp = nil :: number?,
		_stopEntrance = nil :: (() -> ())?,
		_stopResize = function() end,
		_changeMenuCallback = nil :: ((isOpen: boolean) -> ())?,
		_darkenTween = TweenService:Create(
			layout.backdrop,
			TweenInfo.new(config.DarkenDuration),
			{ BackgroundTransparency = config.DarkBackdropTransparency }
		),
	}, LoadoutScreen)

	self._stopResize = LoadoutResize.observe(layout.panel, function()
		self._mosaic:resize(LoadoutLayout.getContentSize(layout))
	end)
	self._mosaic:onChangePressed(function(slot)
		openMenu(self, slot)
	end)
	self._menu:onClosePressed(function()
		closeMenu(self)
	end)
	self._menu:onItemPressed(function(itemId)
		view(self, itemId)
	end)
	self._menu:onEquipPressed(function()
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
	closeMenu(self)
	render(self)
	showTab(self, "Loadout")
	self._darkenTween:Cancel()
	self._layout.backdrop.BackgroundTransparency = ui.BackdropTransparency
	self._layout.screen.Enabled = true
end

function LoadoutScreen.close(self: LoadoutScreen)
	self._layout.screen.Enabled = false
	closeMenu(self)
	stopEntrance(self)
	self._profile:cancel()
	self._shop:hide()
	self._leaderboard:hide()
	-- O aviso é de outra ScreenGui: não some junto com a tela
	self._warning:setVisible(false)
end

function LoadoutScreen.isOpen(self: LoadoutScreen): boolean
	return self._layout.screen.Enabled
end

-- fraction: quanto do nível atual já foi feito, de 0 a 1. Só mexe na barra do header
function LoadoutScreen.setLevelProgress(self: LoadoutScreen, fraction: number)
	self._levelBadge:setProgress(fraction)
end

-- Destrava os cartões na hora, inclusive com a tela aberta. Não equipa nada. Sem nível (dados
-- não carregados), valem só os itens livres e o header fica sem ele
function LoadoutScreen.setLevel(self: LoadoutScreen, level: number?)
	self._level = level or UnlockConfig.BaseLevel
	self._shownLevel = level
	self._levelBadge:show(level)
	render(self)
end

-- XP total do jogador, para a barra do próximo desbloqueio
function LoadoutScreen.setTotalXp(self: LoadoutScreen, totalXp: number)
	self._totalXp = totalXp
	renderNextUnlock(self)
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
	self._menu:onBuyPressed(function()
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
	self._menu:setDeploying(false)
end

-- Jogador vivo: confirma a troca para o próximo nascimento, com o aviso
function LoadoutScreen.setNextRespawn(self: LoadoutScreen)
	self._isNextRespawn = true
	updateWarning(self)
	self._deployButton:setNextRespawn()
	self._menu:setDeploying(false)
end

-- Volta ao normal na próxima abertura
function LoadoutScreen.darken(self: LoadoutScreen)
	self._darkenTween:Play()
end

-- Sem "Equip" durante o pedido: o personagem nasce com os itens já enviados
function LoadoutScreen.setDeploying(self: LoadoutScreen)
	self._deployButton:setDeploying()
	self._menu:setDeploying(true)
end

-- A mensagem fica ao lado do "Deploy", atrás do menu do "CHANGE": com ela, o menu fecha
function LoadoutScreen.setMessage(self: LoadoutScreen, message: string)
	self._deployButton:setMessage(message)
	if message ~= "" then
		closeMenu(self)
	end
end

-- Volta ao mosaico, com o "Deploy" à vista
function LoadoutScreen.closeChangeMenu(self: LoadoutScreen)
	closeMenu(self)
end

-- Avisa quando o menu do "CHANGE" abre e fecha, inclusive junto com a tela
function LoadoutScreen.onChangeMenuToggled(self: LoadoutScreen, callback: (isOpen: boolean) -> ())
	self._changeMenuCallback = callback
end

function LoadoutScreen.onDeployPressed(self: LoadoutScreen, callback: () -> ())
	self._deployButton:onPressed(callback)
end

function LoadoutScreen.Destroy(self: LoadoutScreen)
	stopEntrance(self)
	self._stopResize()
	for _, connection in self._layout.connections do
		connection:Disconnect()
	end
	self._mosaic:Destroy()
	self._menu:Destroy()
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

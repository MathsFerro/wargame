--!strict
-- Miniatura de um item da tela de loadout sobre o fundo claro, para os itens escuros aparecerem.
-- As armas são vistas de lado. Trocar o item refaz a miniatura; bloqueado, ela escurece.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local ItemIcon = require(script.Parent.Parent.Inventory.ItemIcon)
local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = LoadoutConfig.Screen

local UNTINTED = Color3.new(1, 1, 1)

type State = {
	_holder: Frame,
	_aspectRatio: number,
	_icon: ItemIcon.ItemIcon?,
	_itemId: string?,
	_isLocked: boolean,
}

local LoadoutItemPreview = {}
LoadoutItemPreview.__index = LoadoutItemPreview

export type LoadoutItemPreview = typeof(setmetatable({} :: State, LoadoutItemPreview))

-- aspectRatio: largura sobre altura de onde a miniatura fica. Quem cria posiciona o fundo
function LoadoutItemPreview.new(aspectRatio: number, parent: Instance): LoadoutItemPreview
	local holder = SettingsElements.createFrame(ui.PreviewColor, 0, parent)
	holder.Name = "Preview"
	SettingsElements.addCorner(holder)

	return setmetatable({
		_holder = holder,
		_aspectRatio = aspectRatio,
		_icon = nil :: ItemIcon.ItemIcon?,
		_itemId = nil :: string?,
		_isLocked = false,
	}, LoadoutItemPreview)
end

function LoadoutItemPreview.getObject(self: LoadoutItemPreview): Frame
	return self._holder
end

local function applyTint(self: LoadoutItemPreview)
	if self._icon then
		self._icon:setTint(if self._isLocked then config.LockedIconColor else UNTINTED)
	end
end

local function createIcon(self: LoadoutItemPreview, itemId: string)
	if self._icon then
		self._icon:Destroy()
	end
	local isWeapon = LoadoutCatalog.Items[itemId].Weapon ~= nil
	self._itemId = itemId
	self._icon = ItemIcon.new(itemId, ViewModelConfig.Items[itemId], self._holder, {
		Framing = if isWeapon then InventoryConfig.Icon.WideWeaponFraming else nil,
		AspectRatio = self._aspectRatio,
	})
	applyTint(self)
end

function LoadoutItemPreview.show(self: LoadoutItemPreview, itemId: string)
	if self._itemId ~= itemId then
		createIcon(self, itemId)
	end
end

-- O lugar da miniatura mudou de proporção: o enquadramento é refeito
function LoadoutItemPreview.setAspectRatio(self: LoadoutItemPreview, aspectRatio: number)
	if self._aspectRatio == aspectRatio then
		return
	end

	self._aspectRatio = aspectRatio
	if self._itemId then
		createIcon(self, self._itemId)
	end
end

function LoadoutItemPreview.setLocked(self: LoadoutItemPreview, isLocked: boolean)
	self._isLocked = isLocked
	applyTint(self)
end

function LoadoutItemPreview.Destroy(self: LoadoutItemPreview)
	if self._icon then
		self._icon:Destroy()
		self._icon = nil
	end
	self._holder:Destroy()
end

return LoadoutItemPreview

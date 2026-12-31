--!strict
-- Um slot da barra: estados normal, equipado, sem unidades e vazio, com selo, quantidade e nome.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CooldownRing = require(script.Parent.CooldownRing)
local Elements = require(script.Parent.InventorySlotElements)
local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local ItemIcon = require(script.Parent.ItemIcon)
local ScreenScaleConfig = require(ReplicatedStorage.Shared.ScreenScaleConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

type State = {
	_button: TextButton,
	_stroke: UIStroke,
	_hitArea: TextButton,
	_hitSize: UISizeConstraint,
	_badge: TextLabel,
	_nameLabel: TextLabel,
	_countLabel: TextLabel,
	_ring: CooldownRing.CooldownRing,
	_sizeSpring: SpringModule.Spring<UDim2>,
	_icon: ItemIcon.ItemIcon?,
	_toolName: string?,
	_isEquipped: boolean,
	_isDimmed: boolean,
}

local InventorySlot = {}
InventorySlot.__index = InventorySlot

export type InventorySlot = typeof(setmetatable({} :: State, InventorySlot))

local function createSizeSpring(button: TextButton): SpringModule.Spring<UDim2>
	local spring = SpringModule.new(button.Size, InventoryConfig.SizeSpring)
	spring:Bind(function(size)
		button.Size = size
	end)

	return spring
end

function InventorySlot.new(
	order: number,
	slot: InventoryConfig.Slot,
	parent: Instance
): InventorySlot
	local button = Elements.createButton(order, parent)
	local hitArea, hitSize = Elements.createHitArea(button)

	return setmetatable({
		_button = button,
		_stroke = Elements.createStroke(button),
		_hitArea = hitArea,
		_hitSize = hitSize,
		_badge = Elements.createBadge(slot.KeyLabel, button),
		_nameLabel = Elements.createNameLabel(button),
		_countLabel = Elements.createCountLabel(button),
		_ring = CooldownRing.new(button),
		_sizeSpring = createSizeSpring(button),
		_icon = nil :: ItemIcon.ItemIcon?,
		_toolName = nil :: string?,
		_isEquipped = false,
		_isDimmed = false,
	}, InventorySlot)
end

-- A área de toque pode passar do desenho, e um toque chega só a um dos dois botões
function InventorySlot.onPressed(self: InventorySlot, callback: () -> ()): { RBXScriptConnection }
	return {
		self._button.Activated:Connect(function()
			callback()
		end),
		self._hitArea.Activated:Connect(function()
			callback()
		end),
	}
end

-- Com a barra reduzida, a área de toque e o texto não encolhem além do mínimo
function InventorySlot.applyScale(self: InventorySlot, scale: number)
	local minTouch = ScreenScaleConfig.MinTouchSize / scale
	self._hitSize.MinSize = Vector2.new(minTouch, minTouch)

	local minText = InventoryConfig.MinTextSize / scale
	self._badge.TextSize = math.max(InventoryConfig.Badge.TextSize, minText)
	self._nameLabel.TextSize = math.max(InventoryConfig.Name.TextSize, minText)
	self._countLabel.TextSize = math.max(InventoryConfig.CountTextSize, minText)
end

function InventorySlot.getToolName(self: InventorySlot): string?
	return self._toolName
end

local function setEmptyLook(self: InventorySlot, isEmpty: boolean)
	self._button.BackgroundTransparency = if isEmpty
		then InventoryConfig.EmptyBackgroundTransparency
		else InventoryConfig.BackgroundTransparency
	if not self._isEquipped then
		self._stroke.Transparency = if isEmpty
			then InventoryConfig.EmptyBorderTransparency
			else InventoryConfig.BorderTransparency
	end
end

-- O ícone só é refeito quando o item do slot muda
function InventorySlot.setItem(self: InventorySlot, toolName: string)
	if toolName == self._toolName then
		return
	end

	if self._icon then
		self._icon:Destroy()
		self._icon = nil
	end

	self._toolName = toolName
	setEmptyLook(self, false)
	local item = ViewModelConfig.Items[toolName]
	if not item then
		self._nameLabel.Text = ""
		return
	end

	local weapon = WeaponConfig.Weapons[toolName]
	self._nameLabel.Text = if weapon
		then weapon.DisplayName
		else InventoryConfig.DisplayNames[toolName] or toolName
	local icon = ItemIcon.new(toolName, item, self._button)
	icon:setEquipped(self._isEquipped)
	icon:setDimmed(self._isDimmed)
	self._icon = icon
end

-- Deixa o slot apagado, sem ícone, nome, número nem anel
function InventorySlot.clearItem(self: InventorySlot)
	if self._icon then
		self._icon:Destroy()
		self._icon = nil
	end

	self:setEquipped(false)
	self._toolName = nil
	self._isDimmed = false
	self._nameLabel.Text = ""
	self._countLabel.Text = ""
	self._ring:stop()
	setEmptyLook(self, true)
end

function InventorySlot.setDimmed(self: InventorySlot, isDimmed: boolean)
	self._isDimmed = isDimmed
	if self._icon then
		self._icon:setDimmed(isDimmed)
	end
end

function InventorySlot.setEquipped(self: InventorySlot, isEquipped: boolean)
	if isEquipped == self._isEquipped then
		return
	end

	self._isEquipped = isEquipped
	local size = if isEquipped then InventoryConfig.EquippedSize else InventoryConfig.SlotSize
	self._sizeSpring:SetTarget(UDim2.fromOffset(size, size))
	self._stroke.Thickness = if isEquipped
		then InventoryConfig.EquippedBorderThickness
		else InventoryConfig.BorderThickness
	self._stroke.Transparency = if isEquipped then 0 else InventoryConfig.BorderTransparency
	self._nameLabel.Visible = isEquipped

	local badge = InventoryConfig.Badge
	self._badge.BackgroundColor3 = if isEquipped then badge.EquippedColor else badge.Color
	self._badge.TextColor3 = if isEquipped then badge.EquippedTextColor else badge.TextColor

	if self._icon then
		self._icon:setEquipped(isEquipped)
	end
end

function InventorySlot.setCount(self: InventorySlot, count: number)
	self._countLabel.Text = tostring(count)
end

function InventorySlot.setBadgeVisible(self: InventorySlot, isVisible: boolean)
	self._badge.Visible = isVisible
end

function InventorySlot.startCooldown(self: InventorySlot, startedAt: number, duration: number)
	self._ring:start(startedAt, duration)
end

function InventorySlot.stopCooldown(self: InventorySlot)
	self._ring:stop()
end

function InventorySlot.Destroy(self: InventorySlot)
	self._sizeSpring:Destroy()
	self._ring:Destroy()
	self._button:Destroy()
end

return InventorySlot

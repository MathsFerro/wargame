--!strict
-- Se a loja está aberta.

local isOpen = false
local changed = Instance.new("BindableEvent")

local ShopMenuState = {}

function ShopMenuState.isOpen(): boolean
	return isOpen
end

function ShopMenuState.setOpen(value: boolean)
	if value == isOpen then
		return
	end

	isOpen = value
	changed:Fire(value)
end

function ShopMenuState.onChanged(callback: (isOpen: boolean) -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

return table.freeze(ShopMenuState)

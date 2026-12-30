--!strict
-- Lista do killfeed no canto superior direito: ordem das linhas e limite de linhas ativas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local KillFeedConfig = require(ReplicatedStorage.Shared.KillFeedConfig)
local KillFeedEntry = require(script.Parent.KillFeedEntry)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)

local LIST_WIDTH = 300
local SCREEN_MARGIN = 8
local ROW_SPACING = UDim.new(0, 4)
-- Fixo, mesmo com o widget de XP escondido, para as linhas não pularem
local TOP_OFFSET = SCREEN_MARGIN + ProgressionConfig.Widget.ReservedHeight

type State = {
	_list: Frame,
	_activeEntries: { KillFeedEntry.KillFeedEntry },
	_entryCount: number,
}

local KillFeedHud = {}
KillFeedHud.__index = KillFeedHud

export type KillFeedHud = typeof(setmetatable({} :: State, KillFeedHud))

function KillFeedHud.new(playerGui: Instance): KillFeedHud
	-- A lista de jogadores do Roblox ocupa o mesmo canto e cobriria o killfeed
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)

	local screen = Instance.new("ScreenGui")
	screen.Name = "KillFeed"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.DisplayOrder = KillFeedConfig.DisplayOrder

	local list = Instance.new("Frame")
	list.AnchorPoint = Vector2.new(1, 0)
	list.Position = UDim2.new(1, -SCREEN_MARGIN, 0, TOP_OFFSET)
	list.Size = UDim2.fromOffset(LIST_WIDTH, 0)
	list.AutomaticSize = Enum.AutomaticSize.Y
	list.BackgroundTransparency = 1
	list.Parent = ScreenScaleModule.createRoot(screen)

	-- A linha mais nova entra embaixo
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = ROW_SPACING
	layout.Parent = list

	screen.Parent = playerGui

	return setmetatable({
		_list = list,
		_activeEntries = {} :: { KillFeedEntry.KillFeedEntry },
		_entryCount = 0,
	}, KillFeedHud)
end

-- Quem está saindo deixa de contar no limite
local function forget(self: KillFeedHud, entry: KillFeedEntry.KillFeedEntry)
	local index = table.find(self._activeEntries, entry)
	if index then
		table.remove(self._activeEntries, index)
	end
end

function KillFeedHud.add(self: KillFeedHud, data: KillFeedConfig.Entry)
	self._entryCount += 1

	local entry = KillFeedEntry.new(data, self._entryCount, self._list, function(exiting)
		forget(self, exiting)
	end)
	table.insert(self._activeEntries, entry)

	if #self._activeEntries > KillFeedConfig.MaxEntries then
		self._activeEntries[1]:dismiss()
	end
end

return KillFeedHud

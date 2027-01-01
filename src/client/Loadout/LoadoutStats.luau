--!strict
-- Atributos da arma vista, com o valor do catálogo e uma barra: mais cheia é melhor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

local LABEL_WIDTH = 44
local VALUE_WIDTH = 52
local BAR_GAP = 6
local BAR_HEIGHT = 6
local TEXT_SIZE = 11
local MISSING_VALUE = "-"

type Row = { value: TextLabel, fill: Frame }

type State = { _rows: { Row } }

local LoadoutStats = {}
LoadoutStats.__index = LoadoutStats

export type LoadoutStats = typeof(setmetatable({} :: State, LoadoutStats))

local function createRow(stat: LoadoutConfig.Stat, order: number, parent: Instance): Row
	local row = Instance.new("Frame")
	row.Name = stat.Attribute
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, config.StatRowHeight)
	row.BackgroundTransparency = 1
	row.Parent = parent

	local label = SettingsElements.createLabel(stat.Label, TEXT_SIZE, row)
	label.Size = UDim2.new(0, LABEL_WIDTH, 1, 0)
	label.TextColor3 = ui.MutedTextColor

	local track = SettingsElements.createFrame(ui.TrackColor, 0, row)
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0, LABEL_WIDTH, 0.5, 0)
	track.Size = UDim2.new(1, -(LABEL_WIDTH + VALUE_WIDTH + BAR_GAP), 0, BAR_HEIGHT)

	local value = SettingsElements.createLabel("", TEXT_SIZE, row)
	value.Position = UDim2.new(1, -VALUE_WIDTH, 0, 0)
	value.Size = UDim2.new(0, VALUE_WIDTH, 1, 0)
	value.TextXAlignment = Enum.TextXAlignment.Right

	return { value = value, fill = SettingsElements.createFrame(menu.AccentColor, 0, track) }
end

-- Com vários projéteis, o dano é o do tiro inteiro; na recarga por bala, o tempo é o do pente todo;
-- na rajada, a cadência conta a pausa
local function findValue(weapon: WeaponConfig.Weapon, attribute: string): number?
	local value: number? = (weapon :: any)[attribute]
	if not value then
		return nil
	end

	if attribute == "BodyDamage" and weapon.Pellets then
		return value * weapon.Pellets.Count
	end
	if attribute == "ReloadDuration" and weapon.ReloadsPerShell then
		return value * weapon.MagazineSize
	end

	if attribute == "FireRate" and weapon.Burst then
		return weapon.Burst.Count * weapon.Burst.Rate
	end

	return value
end

local function showValue(row: Row, stat: LoadoutConfig.Stat, value: number?)
	if not value then
		row.value.Text = MISSING_VALUE
		row.fill.Size = UDim2.fromScale(0, 1)
		return
	end

	local ratio = math.clamp((value - stat.Empty) / (stat.Full - stat.Empty), 0, 1)
	-- Uma casa decimal: o valor exato do dano não cabe bem no card
	row.value.Text = `{math.floor(value * 10 + 0.5) / 10}{stat.Unit}`
	row.fill.Size = UDim2.fromScale(ratio, 1)
end

function LoadoutStats.new(parent: Instance): LoadoutStats
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = parent

	local rows = {}
	for order, stat in LoadoutConfig.Stats do
		rows[order] = createRow(stat, order, parent)
	end

	return setmetatable({ _rows = rows }, LoadoutStats)
end

function LoadoutStats.show(self: LoadoutStats, weapon: WeaponConfig.Weapon)
	for index, stat in LoadoutConfig.Stats do
		showValue(self._rows[index], stat, findValue(weapon, stat.Attribute))
	end
end

return LoadoutStats

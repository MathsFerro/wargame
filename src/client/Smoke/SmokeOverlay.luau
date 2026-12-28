--!strict
-- Cobertura da tela na cor do time com a câmera dentro de uma nuvem. Fica abaixo do HUD. A
-- câmera é a do momento, então vale também na câmera de morte.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SmokeConfig = require(ReplicatedStorage.Shared.SmokeConfig)
local SmokeVolumeModule = require(ReplicatedStorage.Shared.Modules.SmokeVolumeModule)

local OVERLAY = SmokeConfig.Overlay

type State = {
	_screen: ScreenGui,
	_cover: Frame,
}

local SmokeOverlay = {}
SmokeOverlay.__index = SmokeOverlay

export type SmokeOverlay = typeof(setmetatable({} :: State, SmokeOverlay))

function SmokeOverlay.new(playerGui: Instance): SmokeOverlay
	local screen = Instance.new("ScreenGui")
	screen.Name = "SmokeOverlay"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.None
	-- Sem isso, a cobertura seria recortada em celular com notch
	screen.ClipToDeviceSafeArea = false
	screen.DisplayOrder = OVERLAY.DisplayOrder
	screen.Enabled = false
	screen.Parent = playerGui

	local cover = Instance.new("Frame")
	cover.Size = UDim2.fromScale(1, 1)
	cover.BackgroundTransparency = OVERLAY.Transparency
	cover.BorderSizePixel = 0
	cover.Parent = screen

	return setmetatable({ _screen = screen, _cover = cover }, SmokeOverlay)
end

function SmokeOverlay.update(self: SmokeOverlay)
	local camera = workspace.CurrentCamera
	local margin = if self._screen.Enabled then OVERLAY.ExitMargin else OVERLAY.EnterMargin
	local cloud = if camera
		then SmokeVolumeModule.findContaining(camera.CFrame.Position, margin)
		else nil
	self._screen.Enabled = cloud ~= nil
	if cloud then
		local tones = SmokeConfig.Colors[cloud.teamName] or SmokeConfig.DefaultColors
		self._cover.BackgroundColor3 = tones[2] -- o tom do meio
	end
end

function SmokeOverlay.Destroy(self: SmokeOverlay)
	self._screen:Destroy()
end

return SmokeOverlay

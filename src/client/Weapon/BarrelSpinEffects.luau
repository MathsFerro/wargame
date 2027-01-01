--!strict
-- Canos girando e som do giro nos personagens, o do jogador local e os dos outros. Só visual: gira a
-- peça da Tool que leva as outras (RootPartName) por um só Weld, neste client. Roda a cada frame
-- apenas enquanto alguém gira, e confere a arma na mão em cada um, para nada ficar preso quando ela
-- é guardada ou o personagem some.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CameraMode = require(script.Parent.Parent.Camera.CameraMode)
local SpinModule = require(ReplicatedStorage.Shared.Modules.SpinModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponSounds = require(script.Parent.Parent.WeaponSound.WeaponSounds)

-- A arma que gira na mão de um personagem
type Rig = {
	tool: Tool,
	handle: BasePart,
	spin: WeaponConfig.Spin,
	barrelSpin: ViewModelConfig.BarrelSpin,
	gripOffset: CFrame, -- da empunhadura até o Handle
	weld: Weld, -- da peça que leva as outras
	restC0: CFrame, -- com os canos parados
	state: SpinModule.State,
	angle: number, -- em radianos
}

type Spinner = { isOn: boolean, rig: Rig? }

local spinners: { [Model]: Spinner } = {}
local connection: RBXScriptConnection? = nil

local BarrelSpinEffects = {}

local function findGripOffset(item: ViewModelConfig.Item): CFrame?
	for _, spec in item.Parts do
		if spec.Name == ViewModelConfig.GripPartName then
			return spec.Offset
		end
	end

	return nil
end

-- nil sem uma arma que gira na mão, ou se ela ainda não chegou inteira a este client
local function createRig(character: Model): Rig?
	local tool = character:FindFirstChildWhichIsA("Tool")
	local weapon = if tool then WeaponConfig.Weapons[tool.Name] else nil
	local item = if tool then ViewModelConfig.Items[tool.Name] else nil
	if not tool or not weapon or not item or not character:IsDescendantOf(workspace) then
		return nil
	end

	local handle = tool:FindFirstChild("Handle")
	local gripOffset = findGripOffset(item)
	local barrelSpin = item.BarrelSpin
	if not weapon.Spin or not barrelSpin or not gripOffset then
		return nil
	end
	if not handle or not handle:IsA("BasePart") then
		return nil
	end

	local rootPart = tool:FindFirstChild(barrelSpin.RootPartName)
	local weld = if rootPart then rootPart:FindFirstChildOfClass("Weld") else nil
	if not weld then
		return nil
	end

	return {
		tool = tool,
		handle = handle,
		spin = weapon.Spin,
		barrelSpin = barrelSpin,
		gripOffset = gripOffset,
		weld = weld,
		restC0 = weld.C0,
		state = SpinModule.STOPPED,
		angle = 0,
	}
end

-- A Tool guardada volta à mão depois, e um novo giro parte do C0 de repouso
local function releaseRig(spinner: Spinner)
	local rig = spinner.rig
	if not rig then
		return
	end

	spinner.rig = nil
	rig.weld.C0 = rig.restC0
end

-- Giro interrompido (arma guardada, morte ou saída): o som dele é cortado junto
local function removeRig(character: Model, spinner: Spinner)
	if spinner.rig then
		WeaponSounds.stopSpin(character)
		releaseRig(spinner)
	end
end

-- Em 1ª pessoa, a arma do próprio personagem não aparece
local function isShown(character: Model, rig: Rig): boolean
	local localPlayer = Players.LocalPlayer
	if character == localPlayer.Character and not CameraMode.isThirdPerson() then
		return false
	end

	local camera = workspace.CurrentCamera
	if not camera then
		return false
	end

	local distance = (rig.handle.Position - camera.CFrame.Position).Magnitude

	return distance <= ViewModelConfig.BarrelSpinMaxDistance
end

local function rotateBarrels(character: Model, rig: Rig, progress: number, deltaTime: number)
	rig.angle = SpinModule.advanceAngle(rig.angle, rig.barrelSpin.Speed * progress, deltaTime)
	if not isShown(character, rig) then
		return
	end

	local rotation = SpinModule.getRotation(rig.barrelSpin.Center, rig.angle)
	-- O eixo é o do feixe, dado a partir da empunhadura do modelo; o C0, a partir do Handle
	rig.weld.C0 = rig.gripOffset:Inverse() * rotation * rig.gripOffset * rig.restC0
end

-- Refeita quando a arma na mão muda. nil com o giro desligado ou enquanto a arma não chega: o aviso
-- do giro pode vir antes dela
local function refreshRig(character: Model, spinner: Spinner): Rig?
	local current = spinner.rig
	if current and current.tool.Parent == character and character:IsDescendantOf(workspace) then
		return current
	end

	removeRig(character, spinner)
	local rig = if spinner.isOn then createRig(character) else nil
	if rig then
		spinner.rig = rig
	end

	return rig
end

-- Retorna false quando não há mais nada a girar neste personagem
local function updateSpinner(character: Model, spinner: Spinner, deltaTime: number): boolean
	local hadRig = spinner.rig ~= nil
	local rig = refreshRig(character, spinner)
	if not rig then
		-- O personagem que saiu do mundo no meio do giro não é mais esperado
		return spinner.isOn and (not hadRig or character:IsDescendantOf(workspace))
	end

	local now = os.clock()
	if rig.state.isOn ~= spinner.isOn then
		rig.state = SpinModule.setOn(rig.spin, rig.state, spinner.isOn, now)
		WeaponSounds.playSpin(character, rig.tool.Name, spinner.isOn)
	end

	local progress = SpinModule.getProgress(rig.spin, rig.state, now)
	if not spinner.isOn and progress <= 0 then
		-- Parou sozinho: o som do fim do giro, mais longo que a parada, toca até o fim
		releaseRig(spinner)
		return false
	end

	rotateBarrels(character, rig, progress, deltaTime)

	return true
end

local function stopIfIdle()
	if connection and next(spinners) == nil then
		connection:Disconnect()
		connection = nil
	end
end

local function update(deltaTime: number)
	for character, spinner in spinners do
		if not updateSpinner(character, spinner, deltaTime) then
			spinners[character] = nil
		end
	end
	stopIfIdle()
end

-- Desligado, os canos ainda param aos poucos
function BarrelSpinEffects.setSpinning(character: Model, isOn: boolean)
	local spinner = spinners[character]
	if spinner then
		spinner.isOn = isOn
		return
	end
	if not isOn then
		return
	end

	spinners[character] = { isOn = true, rig = nil }
	if not connection then
		connection = RunService.PreRender:Connect(update)
	end
end

-- Para na hora, na morte e na saída do personagem
function BarrelSpinEffects.stop(character: Model)
	local spinner = spinners[character]
	if not spinner then
		return
	end

	removeRig(character, spinner)
	spinners[character] = nil
	stopIfIdle()
end

return table.freeze(BarrelSpinEffects)

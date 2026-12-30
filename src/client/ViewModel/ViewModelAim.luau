--!strict
-- A mira pela arma em 1ª pessoa: leva o item do repouso até o centro da tela, com a linha de
-- mira alinhada, e aproxima o campo de visão.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FieldOfView = require(script.Parent.Parent.Camera.FieldOfView)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

type State = {
	_aim: ViewModelConfig.Aim,
	_restCFrame: CFrame,
	_aimCFrame: CFrame,
	_progress: SpringModule.Spring<number>, -- 0 no repouso, 1 mirando
	_target: number,
	_tilt: SpringModule.Spring<number>, -- giro para o lado em que se anda, em radianos
}

local ViewModelAim = {}
ViewModelAim.__index = ViewModelAim

export type ViewModelAim = typeof(setmetatable({} :: State, ViewModelAim))

local function findPart(item: ViewModelConfig.Item, partName: string): ViewModelConfig.PartSpec
	for _, spec in item.Parts do
		if spec.Name == partName then
			return spec
		end
	end

	error(`item "{item.ToolName}" sem a peça de mira "{partName}"`)
end

local function findTop(item: ViewModelConfig.Item, partName: string): Vector3
	local spec = findPart(item, partName)

	return spec.Offset:PointToWorldSpace(Vector3.new(0, spec.Size.Y / 2, 0))
end

-- Onde o item fica, em relação à câmera, para o ponto da red dot, ou a linha alça-massa, passar
-- pelo centro da tela
local function getAimCFrame(item: ViewModelConfig.Item, aim: ViewModelConfig.Aim): CFrame
	local eye = CFrame.new(0, 0, -aim.EyeDistance)
	if aim.ReticlePart then
		return eye * CFrame.new(-findPart(item, aim.ReticlePart).Offset.Position)
	end

	local sight = ViewModelConfig.Sight
	local rear = Vector3.zero
	for _, partName in sight.RearParts do
		rear += findTop(item, partName)
	end
	rear /= #sight.RearParts

	local sightLine = CFrame.lookAt(rear, findTop(item, sight.FrontPart))

	return eye * sightLine:Inverse()
end

-- Retorna nil para um item sem mira
function ViewModelAim.new(item: ViewModelConfig.Item): ViewModelAim?
	local aim = item.Aim
	if not aim then
		return nil
	end

	local progress = SpringModule.new(0, {
		Frequency = aim.Spring.Frequency,
		DampingRatio = aim.Spring.DampingRatio,
		Manual = true,
	})

	local tilt = SpringModule.new(0, {
		Frequency = ViewModelConfig.AimTilt.Spring.Frequency,
		DampingRatio = ViewModelConfig.AimTilt.Spring.DampingRatio,
		Manual = true,
	})

	return setmetatable({
		_tilt = tilt,
		_aim = aim,
		_restCFrame = CFrame.new(item.RestOffset),
		_aimCFrame = getAimCFrame(item, aim),
		_progress = progress,
		_target = 0,
	}, ViewModelAim)
end

local function getProgress(self: ViewModelAim): number
	-- Trocar de alvo no meio do movimento pode fazer a mola passar um pouco das pontas
	return math.clamp(self._progress:GetPosition(), 0, 1)
end

function ViewModelAim.update(
	self: ViewModelAim,
	deltaTime: number,
	isAiming: boolean,
	isVisible: boolean,
	strafe: number
)
	-- Positivo tomba para a esquerda, daí o sinal trocado
	self._tilt:SetTarget(-strafe * ViewModelConfig.AimTilt.MaxAngle)
	self._tilt:Step(deltaTime)

	local target = if isAiming then 1 else 0
	if target ~= self._target then
		self._target = target
		self._progress:SetTarget(target)
	end
	self._progress:Step(deltaTime)

	local normal = ViewModelConfig.NormalFieldOfView
	local progress = if isVisible then getProgress(self) else 0
	FieldOfView.setOffset("Aim", (self._aim.FieldOfView - normal) * progress)
end

function ViewModelAim.getBaseCFrame(self: ViewModelAim): CFrame
	return self._restCFrame:Lerp(self._aimCFrame, getProgress(self))
end

-- Giro em volta do centro da tela, que aparece conforme a arma entra na mira
function ViewModelAim.getTilt(self: ViewModelAim): number
	return self._tilt:GetPosition() * getProgress(self)
end

-- Sai na hora em que a mira é desfeita, sem esperar a mola voltar
function ViewModelAim.isScoped(self: ViewModelAim): boolean
	return self._aim.HasScope == true
		and self._target == 1
		and getProgress(self) >= ViewModelConfig.ScopeThreshold
end

-- Quanto do recuo e do balanço sobra, para a mira não sair do centro
function ViewModelAim.getScales(self: ViewModelAim): (number, number)
	local progress = getProgress(self)

	return 1 + (self._aim.RecoilScale - 1) * progress, 1 + (self._aim.SwayScale - 1) * progress
end

function ViewModelAim.Destroy(self: ViewModelAim)
	self._progress:Destroy()
	self._tilt:Destroy()
	FieldOfView.setOffset("Aim", 0)
end

return ViewModelAim

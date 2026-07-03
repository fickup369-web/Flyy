local Players = game:GetService("Players")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

local isFlying = false
local flySpeed = 40
local moveVector = Vector3.new(0, 0, 0)

-- Функция для обновления скорости полёта
local function updateVelocity()
	if not isFlying or not humanoidRootPart then return end
	local bodyVelocity = nil
	for _, obj in ipairs(humanoidRootPart:GetChildren()) do
		if obj:IsA("BodyVelocity") then
			bodyVelocity = obj
			break
		end
	end

	if not bodyVelocity then
		bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.Parent = humanoidRootPart
		bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	end

	bodyVelocity.Velocity = moveVector.Unit * flySpeed
end

-- Обработчики кнопок: просто меняем вектор движения
local function setMove(direction)
	if not isFlying then return end
	moveVector = direction
	updateVelocity()
end

local function stopMove()
	moveVector = Vector3.new(0, 0, 0)
	updateVelocity()
end

-- Привязываем кнопки из GUI
local gui = player:WaitForChild("PlayerGui"):FindFirstChildWhichIsA("ScreenGui")
if gui then
	local toggle = gui:FindFirstChild("FlyToggle")
	local btnForward = gui:FindFirstChild("BtnForward")
	local btnBack = gui:FindFirstChild("BtnBack")
	local btnLeft = gui:FindFirstChild("BtnLeft")
	local btnRight = gui:FindFirstChild("BtnRight")
	local btnUp = gui:FindFirstChild("BtnUp")
	local btnDown = gui:FindFirstChild("BtnDown")

	-- Кнопка включения/выключения полёта
	if toggle then
		toggle.MouseButton1Click:Connect(function()
			isFlying = not isFlying
			if isFlying then
				moveVector = Vector3.new(0, 0, 0)
				updateVelocity()
			else
				-- Удаляем BodyVelocity при выключении
				for _, obj in ipairs(humanoidRootPart:GetChildren()) do
					if obj:IsA("BodyVelocity") then obj:Destroy() end
				end
			end
		end)
	end

	-- Кнопки движения
	if btnForward then btnForward.MouseButton1Down:Connect(function() setMove(Vector3.new(0, 0, -1)) end) end
	if btnBack then btnBack.MouseButton1Down:Connect(function() setMove(Vector3.new(0, 0, 1)) end) end
	if btnLeft then btnLeft.MouseButton1Down:Connect(function() setMove(Vector3.new(-1, 0, 0)) end) end
	if btnRight then btnRight.MouseButton1Down:Connect(function() setMove(Vector3.new(1, 0, 0)) end) end
	if btnUp then btnUp.MouseButton1Down:Connect(function() setMove(Vector3.new(0, 1, 0)) end) end
	if btnDown then btnDown.MouseButton1Down:Connect(function() setMove(Vector3.new(0, -1, 0)) end) end

	-- Когда отпускают кнопку — останавливаем движение в этом направлении
	-- (для простоты тут просто сбрасываем вектор; для более точного контроля можно хранить каждое направление отдельно)
	local allButtons = {btnForward, btnBack, btnLeft, btnRight, btnUp, btnDown}
	for _, btn in ipairs(allButtons) do
		if btn then
			btn.MouseButton1Up:Connect(stopMove)
		end
	end
end

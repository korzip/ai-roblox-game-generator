-- 클라이언트 총기 조작 스크립트
-- 이 스크립트를 StarterPlayerScripts에 넣으세요

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Mouse = game.Players.LocalPlayer:GetMouse()

local player = Players.LocalPlayer

-- 원격 이벤트 생성 (서버와 통신용)
local remoteEvents = Instance.new("Folder")
remoteEvents.Name = "WeaponEvents"
remoteEvents.Parent = ReplicatedStorage

local fireEvent = Instance.new("RemoteEvent")
fireEvent.Name = "FireWeapon"
fireEvent.Parent = remoteEvents

local reloadEvent = Instance.new("RemoteEvent")
reloadEvent.Name = "ReloadWeapon"
reloadEvent.Parent = remoteEvents

-- 마우스 클릭으로 발사
Mouse.Button1Down:Connect(function()
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        -- 마우스 위치로 발사
        fireEvent:FireServer(Mouse.Hit.Position)
    end
end)

-- R키로 재장전
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.R then
        reloadEvent:FireServer()
    end
end)

-- 크로스헤어 생성
local function createCrosshair()
    local playerGui = player:WaitForChild("PlayerGui")
    
    local crosshairGui = Instance.new("ScreenGui")
    crosshairGui.Name = "CrosshairGui"
    crosshairGui.Parent = playerGui
    
    -- 수직선
    local verticalLine = Instance.new("Frame")
    verticalLine.Size = UDim2.new(0, 2, 0, 20)
    verticalLine.Position = UDim2.new(0.5, -1, 0.5, -10)
    verticalLine.BackgroundColor3 = Color3.new(1, 1, 1)
    verticalLine.BorderSizePixel = 0
    verticalLine.Parent = crosshairGui
    
    -- 수평선
    local horizontalLine = Instance.new("Frame")
    horizontalLine.Size = UDim2.new(0, 20, 0, 2)
    horizontalLine.Position = UDim2.new(0.5, -10, 0.5, -1)
    horizontalLine.BackgroundColor3 = Color3.new(1, 1, 1)
    horizontalLine.BorderSizePixel = 0
    horizontalLine.Parent = crosshairGui
end

-- 플레이어 스폰 시 크로스헤어 생성
player.CharacterAdded:Connect(function()
    wait(1) -- 로딩 대기
    createCrosshair()
end)

print("🎯 클라이언트 총기 시스템 로드 완료!")
print("🖱️ 마우스 클릭: 발사")
print("⌨️ R키: 재장전")

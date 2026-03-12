-- 총기 시스템 스크립트
-- 이 스크립트를 ServerScriptService에 넣으세요

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- 총기 설정
local WEAPONS = {
    AssaultRifle = {
        damage = 25,
        fireRate = 0.1,
        range = 200,
        ammo = 30,
        reloadTime = 2
    },
    SniperRifle = {
        damage = 80,
        fireRate = 1.5,
        range = 500,
        ammo = 5,
        reloadTime = 3
    },
    Pistol = {
        damage = 35,
        fireRate = 0.3,
        range = 100,
        ammo = 12,
        reloadTime = 1.5
    }
}

-- 플레이어 데이터
local playerData = {}

-- 플레이어 입장 시 초기화
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
        local humanoid = character:WaitForChild("Humanoid")
        
        playerData[player] = {
            health = 100,
            currentWeapon = nil,
            ammo = 0,
            lastShot = 0,
            team = math.random(1, 2) -- 1=Red, 2=Blue
        }
        
        -- 팀 스폰
        local spawnPosition
        if playerData[player].team == 1 then
            spawnPosition = Vector3.new(-80, 5, -80) -- Red spawn
            character.Head.BrickColor = BrickColor.new("Bright red")
        else
            spawnPosition = Vector3.new(-20, 5, -20) -- Blue spawn
            character.Head.BrickColor = BrickColor.new("Bright blue")
        end
        
        character:SetPrimaryPartCFrame(CFrame.new(spawnPosition))
        
        -- GUI 생성
        createPlayerGUI(player)
    end)
end)

-- 무기 획득 시스템
function equipWeapon(player, weaponName)
    local character = player.Character
    if not character then return end
    
    local data = playerData[player]
    data.currentWeapon = weaponName
    data.ammo = WEAPONS[weaponName].ammo
    
    -- 무기 모델을 플레이어에게 부착
    local weapon = workspace:FindFirstChild(weaponName)
    if weapon then
        weapon.Parent = character
        weapon.CFrame = character.RightHand.CFrame
        
        -- 무기를 손에 고정
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = character.RightHand
        weld.Part1 = weapon
        weld.Parent = character.RightHand
    end
    
    updateGUI(player)
end

-- 발사 시스템
function fireWeapon(player, targetPosition)
    local data = playerData[player]
    local weapon = WEAPONS[data.currentWeapon]
    
    if not weapon or data.ammo <= 0 then return end
    if tick() - data.lastShot < weapon.fireRate then return end
    
    data.lastShot = tick()
    data.ammo = data.ammo - 1
    
    local character = player.Character
    local startPosition = character.Head.Position
    
    -- 레이캐스팅으로 적중 확인
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {character}
    
    local direction = (targetPosition - startPosition).Unit * weapon.range
    local raycastResult = workspace:Raycast(startPosition, direction, raycastParams)
    
    -- 총알 이펙트 생성
    createBulletTrail(startPosition, targetPosition)
    
    if raycastResult then
        local hitPart = raycastResult.Instance
        local hitCharacter = hitPart.Parent
        
        -- 플레이어 적중 시 데미지 처리
        if hitCharacter:FindFirstChild("Humanoid") then
            local hitPlayer = Players:GetPlayerFromCharacter(hitCharacter)
            if hitPlayer and playerData[hitPlayer] then
                -- 같은 팀이 아닐 때만 데미지
                if playerData[hitPlayer].team ~= data.team then
                    dealDamage(hitPlayer, weapon.damage)
                end
            end
        end
        
        -- 적중 이펙트
        createHitEffect(raycastResult.Position)
    end
    
    updateGUI(player)
end

-- 데미지 처리
function dealDamage(player, damage)
    local data = playerData[player]
    data.health = data.health - damage
    
    if data.health <= 0 then
        -- 플레이어 사망 처리
        respawnPlayer(player)
    else
        updateGUI(player)
    end
end

-- 리스폰 시스템
function respawnPlayer(player)
    local data = playerData[player]
    data.health = 100
    data.currentWeapon = nil
    data.ammo = 0
    
    local character = player.Character
    if character then
        local spawnPosition
        if data.team == 1 then
            spawnPosition = Vector3.new(-80, 5, -80)
        else
            spawnPosition = Vector3.new(-20, 5, -20)
        end
        
        character:SetPrimaryPartCFrame(CFrame.new(spawnPosition))
    end
    
    updateGUI(player)
end

-- 총알 궤적 이펙트
function createBulletTrail(startPos, endPos)
    local trail = Instance.new("Part")
    trail.Name = "BulletTrail"
    trail.Size = Vector3.new(0.1, 0.1, (endPos - startPos).Magnitude)
    trail.CFrame = CFrame.lookAt(startPos, endPos) * CFrame.new(0, 0, -trail.Size.Z/2)
    trail.BrickColor = BrickColor.new("Bright yellow")
    trail.Material = Enum.Material.Neon
    trail.Anchored = true
    trail.CanCollide = false
    trail.Parent = workspace
    
    -- 0.1초 후 제거
    game:GetService("Debris"):AddItem(trail, 0.1)
end

-- 적중 이펙트
function createHitEffect(position)
    local effect = Instance.new("Explosion")
    effect.Position = position
    effect.BlastRadius = 5
    effect.BlastPressure = 0
    effect.Parent = workspace
end

-- GUI 생성
function createPlayerGUI(player)
    local playerGui = player:WaitForChild("PlayerGui")
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "WeaponGUI"
    screenGui.Parent = playerGui
    
    -- 체력 바
    local healthFrame = Instance.new("Frame")
    healthFrame.Size = UDim2.new(0, 200, 0, 20)
    healthFrame.Position = UDim2.new(0, 10, 0, 10)
    healthFrame.BackgroundColor3 = Color3.new(1, 0, 0)
    healthFrame.Parent = screenGui
    
    local healthLabel = Instance.new("TextLabel")
    healthLabel.Size = UDim2.new(1, 0, 1, 0)
    healthLabel.BackgroundTransparency = 1
    healthLabel.Text = "Health: 100"
    healthLabel.TextColor3 = Color3.new(1, 1, 1)
    healthLabel.Parent = healthFrame
    
    -- 탄약 정보
    local ammoLabel = Instance.new("TextLabel")
    ammoLabel.Size = UDim2.new(0, 200, 0, 30)
    ammoLabel.Position = UDim2.new(0, 10, 0, 40)
    ammoLabel.BackgroundTransparency = 1
    ammoLabel.Text = "No Weapon"
    ammoLabel.TextColor3 = Color3.new(1, 1, 1)
    ammoLabel.TextScaled = true
    ammoLabel.Parent = screenGui
end

-- GUI 업데이트
function updateGUI(player)
    local data = playerData[player]
    local gui = player.PlayerGui:FindFirstChild("WeaponGUI")
    if not gui then return end
    
    local healthLabel = gui.Frame.TextLabel
    local ammoLabel = gui.TextLabel
    
    healthLabel.Text = "Health: " .. data.health
    
    if data.currentWeapon then
        ammoLabel.Text = data.currentWeapon .. " - Ammo: " .. data.ammo
    else
        ammoLabel.Text = "No Weapon - Find weapons on yellow pads!"
    end
end

-- 무기 획득 감지
for weaponName, _ in pairs(WEAPONS) do
    local weapon = workspace:FindFirstChild(weaponName)
    if weapon then
        local detector = Instance.new("Part")
        detector.Name = weaponName .. "Detector"
        detector.Size = Vector3.new(4, 4, 4)
        detector.Position = weapon.Position
        detector.Transparency = 1
        detector.Anchored = true
        detector.CanCollide = false
        detector.Parent = workspace
        
        detector.Touched:Connect(function(hit)
            local character = hit.Parent
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                local player = Players:GetPlayerFromCharacter(character)
                if player then
                    equipWeapon(player, weaponName)
                end
            end
        end)
    end
end

print("🔫 총기 시스템 로드 완료!")
print("📋 조작법:")
print("- 노란색 패드에서 무기 획득")
print("- 마우스 클릭으로 발사")
print("- R키로 재장전")

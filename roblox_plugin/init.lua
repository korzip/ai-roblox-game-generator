-- Vibe Blocks MCP 컴패니언 플러그인
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local SERVER_URL = "http://localhost:8000/plugin_command"
local RESULT_URL = "http://localhost:8000/plugin_result"
local POLL_INTERVAL = 1 -- 초

-- 명령 실행 함수들
local CommandExecutors = {}

function CommandExecutors.create_instance(args)
    local className = args.className
    local parent = args.parent or "workspace"
    local name = args.name or className
    local properties = args.properties or {}
    
    -- 인스턴스 생성
    local success, instance = pcall(function()
        return Instance.new(className)
    end)
    
    if not success then
        return {success = false, message = "인스턴스 생성 실패: " .. tostring(instance)}
    end
    
    -- 이름 설정
    instance.Name = name
    
    -- 속성 설정
    for prop, value in pairs(properties) do
        pcall(function()
            if prop == "Position" and type(value) == "table" then
                instance[prop] = Vector3.new(value[1] or 0, value[2] or 0, value[3] or 0)
            elseif prop == "Size" and type(value) == "table" then
                instance[prop] = Vector3.new(value[1] or 1, value[2] or 1, value[3] or 1)
            elseif prop == "Color" and type(value) == "table" then
                instance[prop] = Color3.fromRGB(value[1] or 255, value[2] or 255, value[3] or 255)
            else
                instance[prop] = value
            end
        end)
    end
    
    -- 부모 설정
    if parent == "workspace" then
        instance.Parent = workspace
    elseif parent == "ReplicatedStorage" then
        instance.Parent = game.ReplicatedStorage
    else
        -- 경로로 부모 찾기
        local parentObj = workspace:FindFirstChild(parent)
        instance.Parent = parentObj or workspace
    end
    
    return {success = true, message = "인스턴스 '" .. name .. "' 생성됨"}
end

function CommandExecutors.set_property(args)
    local path = args.path
    local property = args.property
    local value = args.value
    
    -- 인스턴스 찾기
    local instance = workspace:FindFirstChild(path)
    if not instance then
        return {success = false, message = "인스턴스를 찾을 수 없음: " .. path}
    end
    
    -- 속성 설정
    local success, err = pcall(function()
        if property == "Position" and type(value) == "table" then
            instance[property] = Vector3.new(value[1] or 0, value[2] or 0, value[3] or 0)
        elseif property == "Size" and type(value) == "table" then
            instance[property] = Vector3.new(value[1] or 1, value[2] or 1, value[3] or 1)
        elseif property == "Color" and type(value) == "table" then
            instance[property] = Color3.fromRGB(value[1] or 255, value[2] or 255, value[3] or 255)
        else
            instance[property] = value
        end
    end)
    
    if success then
        return {success = true, message = property .. " 속성이 설정됨"}
    else
        return {success = false, message = "속성 설정 실패: " .. tostring(err)}
    end
end

function CommandExecutors.delete_instance(args)
    local path = args.path
    
    local instance = workspace:FindFirstChild(path)
    if not instance then
        return {success = false, message = "인스턴스를 찾을 수 없음: " .. path}
    end
    
    instance:Destroy()
    return {success = true, message = "인스턴스 '" .. path .. "' 삭제됨"}
end

function CommandExecutors.execute_luau(args)
    local script = args.script
    
    local success, result = pcall(function()
        return loadstring(script)()
    end)
    
    if success then
        return {success = true, message = "스크립트 실행 완료", result = tostring(result)}
    else
        return {success = false, message = "스크립트 실행 실패: " .. tostring(result)}
    end
end

-- 명령 실행
local function executeCommand(command)
    local commandType = command.type
    local args = command.arguments or {}
    
    if CommandExecutors[commandType] then
        return CommandExecutors[commandType](args)
    else
        return {success = false, message = "알 수 없는 명령: " .. commandType}
    end
end

-- 결과를 서버로 전송
local function sendResult(commandId, result)
    local data = {
        commandId = commandId,
        result = result
    }
    
    pcall(function()
        HttpService:PostAsync(RESULT_URL, HttpService:JSONEncode(data))
    end)
end

-- 서버에서 명령 폴링
local function pollServer()
    local success, response = pcall(function()
        return HttpService:GetAsync(SERVER_URL)
    end)
    
    if success then
        local data = HttpService:JSONDecode(response)
        if data.command then
            local result = executeCommand(data.command)
            print("명령 실행 결과:", result.message)
            
            -- 결과를 서버로 전송
            if data.command.id then
                sendResult(data.command.id, result)
            end
        end
    end
end

-- 주기적으로 서버 폴링
local lastPoll = 0
RunService.Heartbeat:Connect(function()
    local currentTime = tick()
    if currentTime - lastPoll >= POLL_INTERVAL then
        lastPoll = currentTime
        pollServer()
    end
end)

print("Vibe Blocks MCP 플러그인 로드됨 - 서버: " .. SERVER_URL)

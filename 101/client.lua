-- =========================
-- Helper Functions
-- =========================

-- Converts degrees to radians
local function deg2rad(deg)
    return deg * math.pi / 180.0
end

-- Converts radians to degrees
local function rad2deg(rad)
    return rad * 180.0 / math.pi
end

-- Get forward vector from camera rotation
local function getForwardVector(rot)
    local pitch = deg2rad(rot.x)
    local yaw = deg2rad(rot.z)

    local x = -math.sin(yaw) * math.cos(pitch)
    local y =  math.cos(yaw) * math.cos(pitch)
    local z =  math.sin(pitch)

    return vector3(x, y, z)
end

-- Get right vector from camera rotation
local function getRightVector(rot)
    local yaw = deg2rad(rot.z + 90.0)
    return vector3(-math.sin(yaw), math.cos(yaw), 0.0)
end

-- =========================
-- 101 Variables
-- =========================
local camEnabled = false
local cam = nil
local speed = 1.5
local sensitivity = 5.0  -- mouse look sensitivity

-- =========================
-- Command: /cam
-- =========================
RegisterCommand("cam", function()
    camEnabled = not camEnabled
    local ped = PlayerPedId()

    if camEnabled then
        -- Create cam
        local coords = GetEntityCoords(ped)
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
        SetCamCoord(cam, coords.x, coords.y, coords.z + 1.0)
        SetCamRot(cam, 0.0, 0.0, GetEntityHeading(ped))
        RenderScriptCams(true, true, 0, true, true)

        SetEntityVisible(ped, false, false)
        SetEntityCollision(ped, false, false)
        FreezeEntityPosition(ped, true)

        TriggerServerEvent("101:log", true)
    else
        -- Disable cam
        if cam then
            local coords = GetCamCoord(cam)
            DestroyCam(cam, false)
            RenderScriptCams(false, true, 0, true, true)
            cam = nil

            SetEntityCoords(ped, coords.x, coords.y, coords.z - 1.0)
        end

        SetEntityVisible(ped, true, false)
        SetEntityCollision(ped, true, true)
        FreezeEntityPosition(ped, false)

        TriggerServerEvent("101:log", false)
    end
end, false)

-- =========================
-- 101 Movement + Mouse Look
-- =========================
CreateThread(function()
    while true do
        Wait(0)
        if camEnabled and cam then
            local coords = GetCamCoord(cam)
            local rot = GetCamRot(cam, 2)

            -- ====================
            -- Mouse look
            -- ====================
            local mouseX = GetControlNormal(0, 1) -- look left/right
            local mouseY = GetControlNormal(0, 2) -- look up/down

            rot = vector3(
                rot.x - mouseY * sensitivity, -- pitch
                0.0,                          -- roll (keep 0)
                rot.z - mouseX * sensitivity  -- yaw
            )

            -- clamp pitch (X) between -89 and 89 degrees
            if rot.x > 89.0 then rot.x = 89.0 end
            if rot.x < -89.0 then rot.x = -89.0 end

            SetCamRot(cam, rot.x, rot.y, rot.z, 2)

            -- ====================
            -- Movement
            -- ====================
            if IsControlPressed(0, 21) then -- Shift
                speed = 5.0
            else
                speed = 1.5
            end

            -- Forward / Backward
            if IsControlPressed(0, 32) then -- W
                coords = coords + getForwardVector(rot) * speed
            elseif IsControlPressed(0, 33) then -- S
                coords = coords - getForwardVector(rot) * speed
            end

            -- Left / Right
            if IsControlPressed(0, 34) then -- A
                coords = coords - getRightVector(rot) * speed
            elseif IsControlPressed(0, 35) then -- D
                coords = coords + getRightVector(rot) * speed
            end

            -- Up / Down
            if IsControlPressed(0, 44) then -- Q
                coords = coords + vector3(0.0, 0.0, speed)
            elseif IsControlPressed(0, 36) then -- Ctrl
                coords = coords - vector3(0.0, 0.0, speed)
            end

            -- Apply updated coords
            SetCamCoord(cam, coords.x, coords.y, coords.z)
            SetEntityCoordsNoOffset(PlayerPedId(), coords.x, coords.y, coords.z - 1.0, true, true, true)
        end
    end
end)

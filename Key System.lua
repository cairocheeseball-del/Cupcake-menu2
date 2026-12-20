Menu.AllowedUUIDs = {
    "17917464",
    "17921379",
    "17967427",
}

Menu.UUIDVerified = false
Menu.DetectedUUID = nil
Menu.UUIDField = nil


local function DetectUUID()
    local api = _G.Susano
    if type(api) ~= "table" then return nil, nil end

    local names = {
        "GetUUID", "UUID", "uuid", "GetUserId", "UserId", "userId",
        "GetKey", "GetLicense", "GetLicenseKey", "GetHWID", "GetSerial",
        "GetAuthenticationKey", "AuthKey", "authKey", "id", "Id", "UID"
    }

    for _, key in ipairs(names) do
        local val = api[key]
        if type(val) == "function" then
            local ok, res = pcall(val)
            if ok and res ~= nil then
                local s = tostring(res)
                if s ~= "" and s ~= "nil" then
                    print("[AUTH] Found UUID via " .. key .. "() = " .. s)
                    return s, key
                end
            end
        elseif val ~= nil then
            local s = tostring(val)
            if s ~= "" and s ~= "nil" then
                print("[AUTH] Found UUID via " .. key .. " = " .. s)
                return s, key
            end
        end
    end

    return nil, nil
end


function Menu.VerifyUUID()
    local uuid, field = DetectUUID()

    if not uuid then
        print("[AUTH] BLOCKED — no UUID detected")
        Menu.UUIDVerified = false
        return false
    end

    Menu.DetectedUUID = uuid
    Menu.UUIDField = field

    for _, allowed in ipairs(Menu.AllowedUUIDs) do
        if tostring(allowed) == uuid then
            Menu.UUIDVerified = true
            print("[AUTH] ✓ UUID authorized: " .. uuid .. " (via " .. field .. ")")
            return true
        end
    end

    Menu.UUIDVerified = false
    print("[AUTH] ✗ UUID NOT authorized: " .. uuid)
    return false
end


Citizen.CreateThread(function()
    Wait(1500)
    print("  UUID AUTH CHECK")
    local authorized = Menu.VerifyUUID()
    print("[AUTH] Result: " .. (authorized and "GRANTED" or "DENIED"))

    
    if not authorized then
        Citizen.CreateThread(function()
            while true do
                Wait(500)
                -- Force menu closed
                Menu.Visible = false
                Menu.Authenticated = false
                Menu.PasswordScreen = true
                -- Kill active features
                if Menu.ActiveFeatures then
                    for k in pairs(Menu.ActiveFeatures) do
                        Menu.ActiveFeatures[k] = false
                    end
                end
            end
        end)
    end
end)

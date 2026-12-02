-----------------------------------
-- OTP Mog Satchel guard
-- Requires git patch: 126-NoOtpSatchelGrant.patch
--
-- LSB's login server gives every character on an account a Mog Satchel (sized to the
-- inventory) after each 2FA login. Patch 126 removes that. apply_patches.py only prints
-- ERROR and carries on when a patch stops applying, so this module checks the built
-- login server binary at map server start and logs a loud error, and warns GMs at
-- login, if the grant SQL is still in it. (ZENITHDEV-296)
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_otp_satchel_guard')

-- Part of the UPDATE that LSB's src/login/auth_session.cpp runs after an OTP login
local grantSql = 'SET a.satchel = b.inventory'

xi.otpSatchelGuard = xi.otpSatchelGuard or {}
xi.otpSatchelGuard.grantFound = false

-- true when the binary holds the grant SQL, false when it does not, nil when no binary was found
xi.otpSatchelGuard.loginBinaryGrantsSatchel = function(path)
    local paths = path and { path } or { './xi_connect.exe', './xi_connect' }

    for _, binaryPath in ipairs(paths) do
        local file = io.open(binaryPath, 'rb')
        if file then
            local content = file:read('*a')
            file:close()

            return string.find(content, grantSql, 1, true) ~= nil
        end
    end

    return nil
end

m:addOverride('xi.server.onServerStart', function()
    super()

    local grants = xi.otpSatchelGuard.loginBinaryGrantsSatchel()
    xi.otpSatchelGuard.grantFound = grants or false

    if grants == nil then
        print('[otpSatchelGuard] xi_connect binary not found next to the map server, satchel grant check not run.')
    elseif grants then
        print('[otpSatchelGuard] ERROR: xi_connect still gives every character a Mog Satchel on 2FA logins.')
        print('[otpSatchelGuard] ERROR: git patch 126-NoOtpSatchelGrant.patch did not apply. Fix it, rebuild xi_connect and restart it.')
    end
end)

m:addOverride('xi.player.onGameIn', function(player, firstLogin, zoning)
    super(player, firstLogin, zoning)

    if
        xi.otpSatchelGuard.grantFound and
        not zoning and
        player:getGMLevel() > 0
    then
        player:printToPlayer('[Staff] The login server still grants the Mog Satchel on 2FA logins: patch 126 did not apply.', xi.msg.channel.SYSTEM_3)
    end
end)

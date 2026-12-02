-- ZenithXI 2FA Mog Satchel grant (modules/zenith-public/git-patches/126-NoOtpSatchelGrant.patch and
-- modules/zenith-public/lua/3-complete/otp_satchel_guard.lua).
--
-- LSB's login server sets satchel = inventory for every character on the account after each 2FA
-- login. Patch 126 removes that UPDATE. xi_test cannot log in through the login server, so these
-- cases read the built xi_connect binary next to xi_test (CI's build artifact ships it there) for
-- the grant SQL, and check the guard that warns staff when a broken patch leaves it in.

describe('Zenith OTP Mog Satchel grant', function()
    local scratchPath = './otp_satchel_guard_test.bin'

    local function writeScratch(content)
        local file = assert(io.open(scratchPath, 'wb'), 'precondition: could not write ' .. scratchPath)
        file:write(content)
        file:close()
    end

    -- Text of every 0x017 chat line (printToPlayer) the server sent since the last clear
    local function chatLines(who)
        local lines = {}
        for _, pkt in ipairs(who.packets:getIncoming()) do
            if pkt.type == 0x017 then
                local chars = {}
                for i = 23, pkt.size - 1 do
                    local byte = pkt.data[i]
                    if byte == nil or byte == 0 then
                        break
                    end

                    table.insert(chars, string.char(byte))
                end

                table.insert(lines, table.concat(chars))
            end
        end

        return lines
    end

    local function hasLine(lines, text)
        for _, line in ipairs(lines) do
            if string.find(line, text, 1, true) then
                return true
            end
        end

        return false
    end

    local savedGrantFound

    before_each(function()
        savedGrantFound = xi.otpSatchelGuard and xi.otpSatchelGuard.grantFound
    end)

    after_each(function()
        os.remove(scratchPath)

        if xi.otpSatchelGuard then
            xi.otpSatchelGuard.grantFound = savedGrantFound
        end
    end)

    it('the built login server no longer grants the Mog Satchel on 2FA logins', function()
        assert(xi.otpSatchelGuard, 'precondition: otp_satchel_guard.lua is not loaded')

        local grants = xi.otpSatchelGuard.loginBinaryGrantsSatchel()

        assert(grants ~= nil, 'precondition: no xi_connect binary next to xi_test, build the xi_connect target')
        assert(grants == false, 'xi_connect still runs "SET a.satchel = b.inventory" after 2FA logins: patch 126 did not apply')
    end)

    it('finds the grant SQL in a login binary that still has it', function()
        assert(xi.otpSatchelGuard, 'precondition: otp_satchel_guard.lua is not loaded')

        writeScratch('\0\0UPDATE char_storage a JOIN char_storage b ON a.charid = b.charid SET a.satchel = b.inventory WHERE\0')
        assert(xi.otpSatchelGuard.loginBinaryGrantsSatchel(scratchPath) == true, 'the guard missed the grant SQL')

        writeScratch('\0\0UPDATE accounts SET accounts.timelastmodify = NULL WHERE accounts.id = ?\0')
        assert(xi.otpSatchelGuard.loginBinaryGrantsSatchel(scratchPath) == false, 'the guard reported a grant in a binary without one')

        os.remove(scratchPath)
        assert(xi.otpSatchelGuard.loginBinaryGrantsSatchel(scratchPath) == nil, 'the guard did not report a missing binary as nil')
    end)

    it('warns GMs at login while the grant is present, and only then', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE })
        local entity = GetPlayerByID(player:getID())
        local text   = 'patch 126 did not apply'

        entity:setGMLevel(1)

        assert(xi.otpSatchelGuard, 'precondition: otp_satchel_guard.lua is not loaded')

        xi.otpSatchelGuard.grantFound = true
        player.packets:clear()
        xi.player.onGameIn(entity, false, false)
        assert(hasLine(chatLines(player), text), 'a GM logging in was not warned about the satchel grant')

        player.packets:clear()
        xi.player.onGameIn(entity, false, true)
        assert(not hasLine(chatLines(player), text), 'a GM was warned again on zoning')

        entity:setGMLevel(0)
        player.packets:clear()
        xi.player.onGameIn(entity, false, false)
        assert(not hasLine(chatLines(player), text), 'a player without GM level was warned')

        xi.otpSatchelGuard.grantFound = false
        entity:setGMLevel(1)
        player.packets:clear()
        xi.player.onGameIn(entity, false, false)
        assert(not hasLine(chatLines(player), text), 'a GM was warned although the login server is patched')
    end)
end)

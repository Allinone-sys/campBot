print("CampDetector loaded!")

local frame = CreateFrame("Frame")

------------------------------------------------
-- Settings
------------------------------------------------

local CAMP_WORD = "camp"

------------------------------------------------
-- Invite when someone whispers "camp"
------------------------------------------------

local function HandleWhisper(msg, sender)

    if not msg or string.lower(msg) ~= CAMP_WORD then
        return
    end

    print("Camp request from:", sender)

    -- Convert party to raid if needed
    if GetNumPartyMembers() > 0 and GetNumRaidMembers() == 0 then
        print("Converting party to raid...")
        ConvertToRaid()
    end

    -- Wait 1 second before inviting
    local inviteFrame = CreateFrame("Frame")
    local elapsed = 0

    inviteFrame:SetScript("OnUpdate", function()

        elapsed = elapsed + arg1

        if elapsed >= 1 then
            InviteByName(sender)
            print("Inviting:", sender)

            inviteFrame:SetScript("OnUpdate", nil)
        end

    end)
end

------------------------------------------------
-- Remove offline players
------------------------------------------------

local function CheckOfflinePlayers()

    -- Party
    for i = 1, GetNumPartyMembers() do

        local unit = "party"..i

        if UnitExists(unit) then

            local name = UnitName(unit)

            if name and not UnitIsConnected(unit) then
                print("Removing offline player:", name)
                UninviteByName(name)
            end
        end
    end

    -- Raid
    for i = 1, GetNumRaidMembers() do

        local name, _, _, _, _, _, _, online = GetRaidRosterInfo(i)

        if name and not online then
            print("Removing offline raid member:", name)
            UninviteByName(name)
        end
    end
end

------------------------------------------------
-- Events
------------------------------------------------

frame:RegisterEvent("CHAT_MSG_WHISPER")
frame:RegisterEvent("PARTY_MEMBERS_CHANGED")

frame:SetScript("OnEvent", function()

    if event == "CHAT_MSG_WHISPER" then

        HandleWhisper(arg1, arg2)

    elseif event == "PARTY_MEMBERS_CHANGED" then

        CheckOfflinePlayers()

    end

end)
-- ============================================================================
-- MARCO POLLO - BEAMMP SERVER SCRIPT
-- ============================================================================

-- STREAMING_CHUNK:Defining configuration parameters...
local Config = {
MarcoCooldown = 15,     -- Seconds between allowed Marco honks
PolloWindow = 5,        -- Seconds hiders have to respond
ExposeDuration = 8,     -- Seconds a failed hider's nametag is visible
CatchDistance = 4,      -- Meters seeker must be within to "tag" a hider (simulates physical contact)
HearDistance = 300,     -- Max distance (meters) a hider can hear the Marco
InfectedMode = false,   -- True: Caught hiders become seekers. False: Spectators
UseZones = false        -- Toggles zone boundaries (placeholder for map limits)
}

-- STREAMING_CHUNK:Initializing state variables...
local Players = {}          -- Track player roles: "seeker", "hider", "spectator"
local Leaderboard = {}      -- { ["playerName"] = wins }
local ActiveMarcos = {}     -- Track active Marco events
local LastMarcoTime = 0

-- STREAMING_CHUNK:Loading the leaderboard from file...
local function loadLeaderboard()
local file = io.open("marcopollo_leaderboard.txt", "r")
if file then
for line in file:lines() do
local name, wins = line:match("([^=]+)=(%d+)")
if name and wins then Leaderboard[name] = tonumber(wins) end
end
file:close()
end
end

-- STREAMING_CHUNK:Saving the leaderboard to file...
local function saveLeaderboard()
local file = io.open("marcopollo_leaderboard.txt", "w")
if file then
for name, wins in pairs(Leaderboard) do
file:write(name .. "=" .. wins .. "\n")
end
file:close()
end
end

-- STREAMING_CHUNK:Calculating distance between 3D coordinates...
local function getDistance(pos1, pos2)
if not pos1 or not pos2 then return 99999 end
local dx = pos1[1] - pos2[1]
local dy = pos1[2] - pos2[2]
local dz = pos1[3] - pos2[3]
return math.sqrt(dxdx + dydy + dz*dz)
end

-- STREAMING_CHUNK:Registering server initialization and events...
function onInit()
print("[MarcoPollo] Server Mod Initialized!")
loadLeaderboard()
MP.RegisterEvent("marcoPollo_marco", "onMarcoReceived")
MP.RegisterEvent("marcoPollo_pollo", "onPolloReceived")
end

function onPlayerJoin(player_id)
Players[player_id] = "hider" -- Default to hider
MP.TriggerClientEvent(player_id, "marcoPollo_syncRole", "hider")
end

function onPlayerDisconnect(player_id)
Players[player_id] = nil
end

-- STREAMING_CHUNK:Handling chat commands for server hosts...
function onChatMessage(player_id, player_name, message)
if string.sub(message, 1, 1) == "/" then
local args = {}
for word in string.gmatch(message, "%S+") do table.insert(args, word) end
local cmd = args[1]:lower()

    if cmd == "/mp_start" then
        -- Assign random seeker
        local ids = {}
        for id, _ in pairs(Players) do table.insert(ids, id) end
        if #ids > 0 then
            local seeker_id = ids[math.random(1, #ids)]
            for _, id in ipairs(ids) do
                Players[id] = (id == seeker_id) and "seeker" or "hider"
                MP.TriggerClientEvent(id, "marcoPollo_syncRole", Players[id])
            end
            MP.SendChatMessage(-1, "Game Started! Seeker is " .. MP.GetPlayerName(seeker_id))
        end
        return 1
    elseif cmd == "/mp_infected" then
        Config.InfectedMode = not Config.InfectedMode
        MP.SendChatMessage(-1, "Infected Mode: " .. tostring(Config.InfectedMode))
        return 1
    elseif cmd == "/mp_heardist" and args[2] then
        Config.HearDistance = tonumber(args[2])
        MP.SendChatMessage(-1, "Marco Hear Distance set to " .. Config.HearDistance .. "m")
        return 1
    elseif cmd == "/mp_leaderboard" then
        MP.SendChatMessage(player_id, "--- Marco Pollo Wins ---")
        for name, wins in pairs(Leaderboard) do
            MP.SendChatMessage(player_id, name .. ": " .. wins)
        end
        return 1
    end
end
return 0


end

-- STREAMING_CHUNK:Processing Marco (Seeker Honk) logic...
function onMarcoReceived(sender_id, data)
if Players[sender_id] ~= "seeker" then return end

local currentTime = os.time()
if currentTime - LastMarcoTime < Config.MarcoCooldown then
    MP.TriggerClientEvent(sender_id, "marcoPollo_msg", "Marco is on cooldown!")
    return
end

LastMarcoTime = currentTime
ActiveMarcos = {} -- Reset active pollo trackers

local seekerVehicles = MP.GetPlayerVehicles(sender_id)
if not seekerVehicles or not seekerVehicles[1] then return end
local seekerPos = MP.GetPosition(sender_id, seekerVehicles[1])

MP.SendChatMessage(-1, "MARCO!")

for id, role in pairs(Players) do
    if role == "hider" then
        local hiderVehicles = MP.GetPlayerVehicles(id)
        if hiderVehicles and hiderVehicles[1] then
            local hiderPos = MP.GetPosition(id, hiderVehicles[1])
            local dist = getDistance(seekerPos, hiderPos)
            
            if dist <= Config.HearDistance then
                ActiveMarcos[id] = { responded = false, pos = hiderPos }
                MP.TriggerClientEvent(id, "marcoPollo_prompt", tostring(Config.PolloWindow))
            end
        end
    end
end

-- Create a timer to check who failed to respond
MP.CreateEventTimer("checkPolloFailures", Config.PolloWindow * 1000, 1)


end

-- STREAMING_CHUNK:Processing Pollo (Hider Honk) logic...
function onPolloReceived(sender_id, data)
if ActiveMarcos[sender_id] and not ActiveMarcos[sender_id].responded then
ActiveMarcos[sender_id].responded = true
MP.TriggerClientEvent(sender_id, "marcoPollo_msg", "Pollo received! You are safe.")
end
end

-- STREAMING_CHUNK:Checking for missed hider responses...
function checkPolloFailures()
local exposedHiders = {}
for id, data in pairs(ActiveMarcos) do
if not data.responded then
table.insert(exposedHiders, { id = id, name = MP.GetPlayerName(id), pos = data.pos })
MP.TriggerClientEvent(id, "marcoPollo_msg", "You failed to answer! Location exposed.")
end
end

-- Send exposed data to all seekers
if #exposedHiders > 0 then
    -- Convert table to JSON-like string for client transfer
    local payload = ""
    for i, h in ipairs(exposedHiders) do
        payload = payload .. h.name .. "|" .. h.pos[1] .. "," .. h.pos[2] .. "," .. h.pos[3] .. ";"
    end

    for id, role in pairs(Players) do
        if role == "seeker" then
            MP.TriggerClientEvent(id, "marcoPollo_expose", payload .. ":" .. tostring(Config.ExposeDuration))
        end
    end
end


end

-- STREAMING_CHUNK:Running the main server tick for tag detection...
function onTick()
-- Check distances for catching
local seekers = {}
local hiders = {}

for id, role in pairs(Players) do
    local vehs = MP.GetPlayerVehicles(id)
    if vehs and vehs[1] then
        local pos = MP.GetPosition(id, vehs[1])
        if role == "seeker" then table.insert(seekers, {id=id, pos=pos}) end
        if role == "hider" then table.insert(hiders, {id=id, pos=pos}) end
    end
end

for _, seeker in ipairs(seekers) do
    for _, hider in ipairs(hiders) do
        if getDistance(seeker.pos, hider.pos) <= Config.CatchDistance then
            local hName = MP.GetPlayerName(hider.id)
            local sName = MP.GetPlayerName(seeker.id)
            MP.SendChatMessage(-1, hName .. " was tagged by " .. sName .. "!")
            
            if Config.InfectedMode then
                Players[hider.id] = "seeker"
                MP.TriggerClientEvent(hider.id, "marcoPollo_syncRole", "seeker")
            else
                Players[hider.id] = "spectator"
                MP.TriggerClientEvent(hider.id, "marcoPollo_syncRole", "spectator")
            end

            -- Win condition check
            local hidersLeft = 0
            for _, r in pairs(Players) do if r == "hider" then hidersLeft = hidersLeft + 1 end end
            
            if hidersLeft == 0 then
                MP.SendChatMessage(-1, "All hiders caught! Seekers win!")
                Leaderboard[sName] = (Leaderboard[sName] or 0) + 1
                saveLeaderboard()
            end
        end
    end
end


end
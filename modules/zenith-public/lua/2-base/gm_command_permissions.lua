-----------------------------------
-- GM Command Permission Configuration Module
-----------------------------------
-- This module provides centralized control of all GM command permission levels.
-- Modify the permission values below to change who can use each command.
--
-- PERMISSION LEVEL REFERENCE:
--   0 = Player      - All players can use
--   1 = GM Level 1  - Junior GM (basic support and diagnostics)
--   2 = GM Level 2  - Junior GM (elevated support and testing)
--   3 = GM Level 3  - GM (player corrections and NPC management)
--   4 = GM Level 4  - Senior GM (advanced moderation and modifications)
--   5 = GM Level 5  - Admin only (development and system commands)
--
-- HOW TO MODIFY PERMISSIONS:
--   1. Find the command in the appropriate category below
--   2. Change the number (0-5) to the desired permission level
--   3. Restart the server for changes to take effect
--
-- HOW TO ADD NEW COMMANDS:
--   1. Add the command name and permission level to the appropriate category
--   2. Follow the format: commandname = X,  -- Description of command
--   3. Restart the server
--
-- COVERAGE:
--   The table covers scripts/commands, LQS/commands and the module commands
--   from zenith-public and zenith-private. It is applied from
--   xi.server.onServerStart, after every module file has loaded, so module
--   commands (registered by 4-additive files, which load after this one) are
--   covered too. Any loaded command missing from the table becomes level 5.
-----------------------------------

local m = Module:new('b_gmCmdPerms')

-----------------------------------
-- Command Permission Definitions
-- Organized by functional category for easy navigation
-----------------------------------
local commandPermissions =
{
    ------------------------------------
    -- PLAYER COMMANDS (Permission 0)
    -- Available to all players
    ------------------------------------
    lfp                     = 0,  -- Toggle Looking for Party flag with trusts out (Module: zenith-public)

    ------------------------------------
    -- TELEPORTATION & MOVEMENT
    ------------------------------------
    addallwarps             = 5,  -- Add all Survival Guides and Home Points (LSB: 1)
    bring                   = 1,  -- Teleport target player to your location
    down                    = 1,  -- Moves an entity vertically downwards.
    gmhome                  = 1,  -- Teleport to GM home location (Ru'Lude Gardens)
    ['goto']                = 1,  -- Teleport to specified coordinates or player
    gotoid                  = 1,  -- Teleport to entity by server ID
    gotoname                = 1,  -- Teleports to a mob or NPC by name.
    homepoint               = 1,  -- Warps a player to their existing home point.
    pos                     = 2,  -- Teleport to exact X Y Z coordinates
    posfix                  = 2,  -- Resets an offline player's session and relocates them to Jeuno.
    ['return']              = 1,  -- Warp GM or target to previous zone (LSB: 1)
    send                    = 2,  -- Teleports a player to another player or zone. Does not inject packets
    speed                   = 1,  -- Set player movement speed multiplier
    up                      = 1,  -- Moves an entity vertically upwards.
    wallhack                = 1,  -- Toggle collision detection (walk through walls)
    where                   = 1,  -- Display current position coordinates and zone
    zone                    = 1,  -- Teleport to specified zone by ID or name

    ------------------------------------
    -- ITEM MANAGEMENT
    ------------------------------------
    addfish                 = 3,  -- Adds a measured fish to the GM's inventory
    additem                 = 3,  -- Add item to your inventory with optional augments
    addtempitem             = 3,  -- Add temporary item (disappears on zone)
    addtreasure             = 4,  -- Adds an item directly to a treasure pool
    delallinventory         = 4,  -- Deletes all items from the main inventory only, not every container
    delcontaineritems       = 4,  -- Delete all items from specific container
    delitem                 = 3,  -- Delete specific item from inventory
    getpool                 = 1,  -- Display treasure pool information
    givebonanzapearl        = 5,  -- Give Mog Bonanza pearl items
    giveitem                = 3,  -- Give item directly to target player
    givemagianitem          = 3,  -- Give magian trial item with trial data
    hasitem                 = 1,  -- Check if player has specific item
    posemannequin           = 1,  -- Set mannequin pose in mog house

    ------------------------------------
    -- KEY ITEMS & TITLES
    ------------------------------------
    addkeyitem              = 3,  -- Add key item to player by ID
    addtitle                = 3,  -- Add title to player by ID
    delkeyitem              = 3,  -- Remove key item from player
    haskeyitem              = 1,  -- Check if player has specific key item
    hastitle                = 1,  -- Check if player has specific title

    ------------------------------------
    -- CURRENCY
    ------------------------------------
    addcurrency             = 4,  -- Add specified currency type and amount
    delcurrency             = 4,  -- Remove specified currency type and amount
    givegil                 = 4,  -- Give gil to target player
    setgil                  = 4,  -- Set player's gil to exact amount
    takegil                 = 4,  -- Remove gil from player

    ------------------------------------
    -- SPELLS & ABILITIES
    ------------------------------------
    addallspells            = 5,  -- Learn all spells
    addallweaponskills      = 5,  -- Unlock all weapon skills
    addspell                = 4,  -- Learn specific spell by ID
    addweaponskillpoints    = 4,  -- Adds weapon skill points to an equipped item
    delallweaponskills      = 5,  -- Remove all unlocked weapon skills
    delspell                = 4,  -- Remove specific learned spell
    getwspoints             = 1,  -- Display current weapon skill points

    ------------------------------------
    -- JOB & SKILLS
    ------------------------------------
    capallskills            = 4,  -- Set all combat/magic skills to current cap
    capskill                = 3,  -- Set specific skill to current cap
    changejob               = 1,  -- Change player's main job
    changesjob              = 1,  -- Change player's support job
    getskill                = 1,  -- Display current skill level and cap
    masterjob               = 5,  -- Masters the target player's current job.
    setskill                = 3,  -- Set specific skill to exact value

    ------------------------------------
    -- CRAFTING
    ------------------------------------
    getcraftrank            = 1,  -- Display crafting rank for specified craft
    setcraftrank            = 3,  -- Set crafting rank for specified craft

    ------------------------------------
    -- PLAYER STATS & STATUS
    ------------------------------------
    addeffect               = 2,  -- Apply status effect with duration and power
    deleffect               = 2,  -- Remove status effect by ID
    geteffects              = 1,  -- Displays active status effects on the specified target
    getstats                = 1,  -- Display all player stats (STR, DEX, etc.)
    getta                   = 1,  -- Identifies the entity that would receive Trick Attack
    godmode                 = 1,  -- Toggle invincibility and infinite resources
    hide                    = 1,  -- Toggle invisibility to other players
    hp                      = 1,  -- Set player HP to specified value
    immortal                = 1,  -- Toggle immortality (cannot die)
    mp                      = 1,  -- Set player MP to specified value
    raise                   = 1,  -- Raise player from KO state
    release                 = 1,  -- Release player from event/cutscene lock
    togglegm                = 1,  -- Toggle GM icon visibility to players
    tp                      = 1,  -- Set player TP to specified value

    ------------------------------------
    -- PLAYER EXPERIENCE & PROGRESSION
    ------------------------------------
    cp                      = 4,  -- Add conquest points to player
    givexp                  = 3,  -- Give experience points to player
    setcapacitypoints       = 5,  -- Set capacity points for job point system
    setjobpoints            = 5,  -- Set job points directly
    setmentor               = 2,  -- Toggle mentor status on player
    setmerits               = 3,  -- Set merit points directly
    setplayerlevel          = 3,  -- Set player's job level
    takexp                  = 3,  -- Remove experience points from player

    ------------------------------------
    -- MISSIONS & QUESTS
    ------------------------------------
    addmission              = 3,  -- Add mission to player's mission log
    addquest                = 3,  -- Add quest to player's quest log
    checkmission            = 1,  -- Check player's current mission status
    checkmissionstatus      = 1,  -- Display detailed mission progress values
    checkquest              = 1,  -- Check player's current quest status
    completemission         = 3,  -- Mark mission as completed
    completequest           = 3,  -- Mark quest as completed
    completerecord          = 4,  -- Complete Records of Eminence objective
    delmission              = 3,  -- Remove mission from player's log
    delquest                = 3,  -- Remove quest from player's log
    getfame                 = 1,  -- Display player fame values by region
    getquestvar             = 1,  -- Display quest variable value
    mission                 = 3,  -- Set mission status directly
    quest                   = 3,  -- Inspect and modify player quests and quest variables
    setfamelevel            = 3,  -- Set player fame level by region
    setmissionstatus        = 3,  -- Set mission status bit flags
    setquestvar             = 3,  -- Set quest variable value

    ------------------------------------
    -- PLAYER MANAGEMENT
    ------------------------------------
    afkcheck                = 4,  -- Send AFK check prompt to player. Suzarn hates this
    costume                 = 1,  -- Set player's costume/model override
    costume2                = 1,  -- Set secondary costume layer
    jail                    = 1,  -- Teleport player to GM jail zone
    logoff                  = 2,  -- Force player to disconnect
    pardon                  = 1,  -- Clear player's jail/penalty status
    racechange              = 4,  -- Makes a player eligible for the Ancestry Moogle race change service
    rename                  = 3,  -- Change player's character name
    reset                   = 1,  -- Resets target recast timers and clears debuffs
    setbag                  = 3,  -- Set inventory container size
    setplayermodel          = 4,  -- Change player's character model
    setplayernation         = 4,  -- Set player's home nation
    setplayervar            = 3,  -- Set character variable value
    setrank                 = 3,  -- Set player's nation rank

    ------------------------------------
    -- ENTITY & NPC MANAGEMENT
    ------------------------------------
    animatenpc              = 2,  -- Play animation on NPC
    animatesubnpc           = 2,  -- Play animation on NPC sub-entity
    animation               = 1,  -- Play animation on target entity
    despawnmob              = 3,  -- Force despawn mob by ID or target
    entityvisual            = 2,  -- Modify entity visual effects
    fafnir                  = 4,  -- Spawns a fightable test Fafnir without loot
    getenmity               = 1,  -- Display detailed enmity values for target
    getmobaction            = 1,  -- Display mob's current action state
    getmobflags             = 1,  -- Display mob's behavior flags
    getmobmod               = 1,  -- Display mob modifier value
    mobhere                 = 3,  -- Spawn mob at your current location
    mobskill                = 4,  -- Force mob to use specific skill
    mobsub                  = 4,  -- Set mob's sub-animation/stance
    npchere                 = 3,  -- Spawn NPC at your current location
    provokeall              = 2,  -- Force all nearby mobs to aggro you
    setallegiance           = 1,  -- Set entity allegiance (friendly/enemy)
    setmobflags             = 3,  -- Set mob behavior flags
    setmoblevel             = 4,  -- Set mob's level
    setmobmod               = 4,  -- Set mob modifier value
    spawnmob                = 3,  -- Spawns a mob by entity ID
    stun                    = 3,  -- Stuns a targeted mob for one hour

    ------------------------------------
    -- PET COMMANDS
    ------------------------------------
    petgodmode              = 4,  -- Toggle godmode for player's pet
    pettp                   = 3,  -- Set pet's TP value

    ------------------------------------
    -- MOUNTS & TRUSTS
    ------------------------------------
    addallmounts            = 5,  -- Unlock all mount types
    addalltrusts            = 5,  -- Unlock all trust NPCs
    chocobo                 = 3,  -- Spawn/manage chocobo mount
    mount                   = 4,  -- Mount specified creature type
    trustengage             = 4,  -- Sets the player's Trust engagement mode, if custom engagement is enabled

    ------------------------------------
    -- SPECIAL CONTENT
    ------------------------------------
    addabytime              = 5,  -- Add time to Abyssea visitant status
    addallatma              = 5,  -- Unlock all Abyssea atma
    addallattachments       = 5,  -- Unlock all automaton attachments
    addallmaps              = 5,  -- Unlock all zone maps
    addallmonstrosity       = 5,  -- Unlocks all Monstrosity species, instincts and variants
    adddynatime             = 5,  -- Add time to Dynamis instance
    addlights               = 5,  -- Add Abyssea light values
    besieged                = 5,  -- Drive Besieged events by hand (LSB: 1)
    checkinstance           = 1,  -- Display current instance/battlefield info
    cnation                 = 4,  -- Checks or changes Campaign allegiance, not home nation
    garrison                = 4,  -- Start garrison battle event
    instance                = 4,  -- Create/manage battlefield instances
    minigame                = 4,  -- Start/manage minigame events
    monstrosity             = 5,  -- Transform player into monster form
    monunlock               = 5,  -- Unlock one Monstrosity family or variant (LSB: 1)
    naga                    = 5,  -- Set up Escha - Ru'Aun fence and spawn Naga Raja (LSB: 5)
    resetlights             = 4,  -- Reset Abyssea light values to zero
    setbattlefieldtime      = 4,  -- Set battlefield time limit
    setprogress             = 4,  -- Changes progress inside an instance
    setstage                = 4,  -- Changes the stage inside an instance
    updateconquest          = 5,  -- Force conquest update calculation

    ------------------------------------
    -- COMMUNICATION & MESSAGES
    ------------------------------------
    messagebasic            = 3,  -- Send basic system message by ID
    messagespecial          = 3,  -- Send special message with parameters
    messagestandard         = 3,  -- Send standard message by ID
    yell                    = 2,  -- Controls a player's ability to use /yell.

    ------------------------------------
    -- CUTSCENES & MENUS
    ------------------------------------
    cs                      = 3,  -- Play cutscene by ID
    cs2                     = 3,  -- Play cutscene with parameters
    menu                    = 3,  -- Displays a basic test menu
    menu_paginated          = 3,  -- Displays a paginated test menu

    ------------------------------------
    -- INFORMATION & DEBUGGING
    ------------------------------------
    ah                      = 2,  -- Open auction house interface anywhere
    build                   = 2,  -- Display current server build information
    cansee                  = 5,  -- Raycast line of sight to cursor target (LSB: 1)
    checkinteraction        = 1,  -- Debug NPC interaction states
    checklocalvar           = 1,  -- Reads a player, mob or NPC's local variable
    checkvar                = 1,  -- Reads a character or server variable
    getfamily               = 1,  -- Display mob family ID (LSB: 1)
    getfishers              = 1,  -- Lists players who have recently fished
    getid                   = 1,  -- Display target's entity ID
    getlocalvars            = 1,  -- Display all local variables for entity
    getmod                  = 1,  -- Display target modifier value
    getprevzoneline         = 1,  -- Display previous zone line used
    getspecies              = 1,  -- Display mob species ID (LSB: 1)
    gettp                   = 1,  -- Display player and target TP (LSB: 1)
    inject                  = 5,  -- Inject packet for testing
    injectaction            = 5,  -- Inject action packet for testing
    inwater                 = 1,  -- Check whether you are standing in water (LSB: 1)
    setlocalvar             = 3,  -- Sets a player, mob or NPC's local variable
    setmod                  = 3,  -- Set target modifier value
    setmusic                = 1,  -- Temporarily changes music on the executing GM's client, not the entire zone
    setweather              = 3,  -- Change zone weather condition
    time                    = 1,  -- Displays Vana'diel time, moon phase, JST and RSE information. Read-only
    uptime                  = 1,  -- Displays zone uptime, rather than overall server uptime

    ------------------------------------
    -- LINKSHELL
    ------------------------------------
    breaklinkshell          = 4,  -- Forcibly disband a linkshell
    givels                  = 3,  -- Creates a pearl for an existing linkshell

    ------------------------------------
    -- MODULE COMMANDS
    -- Centralised permissions for custom module commands
    ------------------------------------
    chatban                 = 4,  -- Permanently ban player from all chat channels (Module: zenith-private)
    chatcheck               = 1,  -- Check player's chat mute status (Module: zenith-private)
    chatmute                = 4,  -- Temporarily mute player from all chat channels (Module: zenith-private)
    chatunmute              = 4,  -- Remove chat mute/ban from player (Module: zenith-private)
    checkwardrobes          = 1,  -- Check and award pending wardrobe/mog case unlocks (Module: zenith-public)
    clearquestbonus         = 4,  -- Clear daily double gil quest bonus counters (Module: zenith-public)
    erascalingtest          = 5,  -- Test era attribute scaling (Module: zenith-public)
    getfishmob              = 1,  -- Display fishing mob info for zone (Module: zenith-private)
    guildstock              = 1,  -- Print a guild shop's live stock (Module: zenith-public)
    outpost                 = 3,  -- Manage a player's outpost teleport unlocks (Module: zenith-public)
    spin                    = 1,  -- Rotate the cursor target or a named player in place (Module: zenith-private)

    ------------------------------------
    -- SERVER ADMINISTRATION
    ------------------------------------
    addtime                 = 5,  -- Add real time to server clock (DANGEROUS)
    crash                   = 5,  -- Intentionally crash the server (DANGEROUS)
    exec                    = 5,  -- Execute Lua code string directly
    gc_full                 = 5,  -- Force full garbage collection
    gc_step                 = 5,  -- Force incremental garbage collection step
    rebuildnavmesh          = 5,  -- Rebuild current zone's navmesh (LSB: 5)
    reloadbattlefield       = 5,  -- Reload all battlefield data
    reloaddefaultactions    = 5,  -- Reload default action scripts
    reloadglobal            = 5,  -- Reload global Lua scripts
    reloadinteraction       = 5,  -- Reload NPC interaction scripts
    reloadmagians           = 5,  -- Reload magian trial listeners (LSB: 5)
    reloadnavmesh           = 5,  -- Reload zone navigation mesh
    reloadquest             = 5,  -- Reload quest scripts
    reloadrecipes           = 5,  -- Reload crafting recipe data
    sleep                   = 5,  -- Pause server execution (DANGEROUS)
}

-----------------------------------
-- Apply permissions: use our table if defined, otherwise default to 5 (admin only)
-- Runs at server start, after every module file (and so every module command) has loaded
-----------------------------------
local function applyCommandPermissions()
    for cmdName, cmd in pairs(xi.commands) do
        if cmd.cmdprops then
            local permission = commandPermissions[cmdName]
            if permission then
                cmd.cmdprops.permission = permission
            else
                cmd.cmdprops.permission = 5
            end
        end
    end
end

m:addOverride('xi.server.onServerStart', function()
    super()
    applyCommandPermissions()
end)

return m

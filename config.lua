Config = {}

-- [[ RAID SETTINGS ]] --
Config.MaxNPCs = 30 -- Maximum number of NPCs alive at the same time
Config.NPCArmor = 100 -- Extra armor for NPCs
Config.NPCHc = 200 -- Extra health for NPCs
Config.RaidCooldown = 60 * 60000 -- 1 hour cooldown in milliseconds
Config.StartCost = 5000 -- Cost to start the raid

-- [[ COORDINATES ]] --
Config.StartPed = {
    model = `s_m_m_marine_01`, 
    coords = vec4(756.06, -3192.15, 6.07, 180.0) -- Start Ped Location (Facing away from the wall)
}

-- The Carrier Zone (for ambient defense & distance checking)
Config.CarrierCenter = vec3(3052.1, -4709.05, 15.26)
Config.CarrierRadius = 500.0

-- NPC Spawn Points on the Carrier
Config.NPCSpawns = {
    vec3(3101.9, -4804.8, 2.04),
    vec3(3082.71, -4735.8, 6.08),
    vec3(3080.87, -4681.09, 15.26)
}

-- Loot Containers
Config.Containers = {
    {
        id = "container_1",
        label = "Cargo Crate (Weapons)",
        coords = vec3(3119.64, -4774.34, 14.27),
        size = vec3(2.5, 2.5, 2.5),
        looted = false
    },
    {
        id = "container_2",
        label = "Cargo Crate (Medical/Rare)",
        coords = vec3(3062.63, -4808.87, 14.23),
        size = vec3(2.5, 2.5, 2.5),
        looted = false
    },
    {
        id = "container_3",
        label = "Wooden Box (Random Weapon)",
        coords = vec3(3078.07, -4737.53, 5.07),
        size = vec3(2.5, 2.5, 2.5),
        looted = false
    },
    {
        id = "container_4",
        label = "Cargo Crate (Ammo)",
        coords = vec3(3064.95, -4773.63, 5.07),
        size = vec3(2.5, 2.5, 2.5),
        looted = false
    }
}

-- Captain's Deck
Config.Computer = {
    coords = vec3(3084.24, -4685.78, 26.94),
    size = vec3(2.0, 2.0, 2.0)
}

Config.Safe = {
    coords = vec3(3084.24, -4685.78, 26.94), -- Cabinet near laptop
    size = vec3(2.0, 2.0, 2.0)
}

-- [[ NPC SETTINGS ]] --
Config.NPCModels = {
    `s_m_y_blackops_01`,
    `s_m_y_blackops_02`,
    `s_m_m_marine_01`
}

Config.NPCWeapons = {
    `WEAPON_CARBINERIFLE`,
    `WEAPON_SNIPERRIFLE`,
    `WEAPON_COMBATMG`,
    `WEAPON_SPECIALCARBINE`
}

-- Loot Items (Adjust to your actual item names in qbx_core)
Config.LootPool = {
    container_1 = {
        { item = "weapon_assaultrifle", amount = 1 },
        { item = "weapon_pistol", amount = 1 },
    },
    container_2 = {
        { item = "bandage", amount = 10 },
        { item = "painkillers", amount = 5 },
        { item = "cryptostick", amount = 1 }, -- rare item example
    },
    container_3 = {
        -- Handled dynamically in server.lua to pick 1 random weapon
        "weapon_smg", "weapon_pumpshotgun", "weapon_microsmg"
    },
    container_4 = {
        { item = "pistol_ammo", amount = 100 },
        { item = "rifle_ammo", amount = 100 },
    },
    safe = {
        moneyAmount = 50000 -- 50k cash
    }
}

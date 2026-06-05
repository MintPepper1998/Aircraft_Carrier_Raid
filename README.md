# 🚢 Aircraft Carrier Raid — FiveM (Qbox / QBCore)

A custom FiveM raid script where players assault a heavily-guarded aircraft carrier, fight waves of military NPCs, loot cargo containers, hack the captain's terminal, and crack open the safe for a massive payout.

![FiveM](https://img.shields.io/badge/FiveM-Qbox%20%2F%20QBCore-blue)
![License](https://img.shields.io/badge/License-MIT-green)

---

## 🎮 How It Works

1. **Start the Raid** — A mission-giver NPC stands in the city. Players pay **$5,000** to activate the raid. A waypoint is set to the aircraft carrier.
2. **Perimeter Defense** — As soon as a player enters the 500m radius around the carrier, armed military NPCs begin spawning and engaging.
3. **Wave System** — NPCs spawn in controlled waves with cooldown timers (2 min normal, 5 min after large kills). One NPC always carries a Rocket Launcher.
4. **Loot 4 Containers** — Scattered across the carrier deck. Each contains different loot (weapons, medical supplies, ammo, random weapon).
5. **Hack the Captain's Laptop** — Requires a `trojan_usb` item. Triggers a **ps-ui Scrambler** hacking minigame.
6. **Crack the Captain's Safe** — Only unlockable after a successful hack. Contains **$50,000** in cash.
7. **Raid Complete** — Once all 4 containers and the safe are looted, the raid ends. A 1-hour cooldown prevents re-activation.

---

## ✨ Features

- ⚔️ Dynamic NPC wave spawning with configurable limits (default: 30 max)
- 🎯 NPCs use a custom relationship group — they **never** kill each other, only target players
- 🚀 One NPC per wave always carries an RPG
- 🔒 Hacking minigame via `ps-ui` Scrambler
- 🎒 Looting & hacking animations
- 💰 Configurable raid cost, loot tables, and cooldowns
- 📍 All coordinates are fully configurable in `config.lua`
- 🗺️ Auto-waypoint set to the carrier when the raid begins

---

## 📦 Dependencies

Make sure these resources are installed and running on your server:

| Resource | Purpose |
|----------|---------|
| [qbx_core](https://github.com/Qbox-project/qbx_core) | Core framework (player data, money, items) |
| [ox_lib](https://github.com/overextended/ox_lib) | Callbacks, notifications, progress circles |
| [ox_target](https://github.com/overextended/ox_target) | 3D interaction targets on peds, containers, etc. |
| [ps-ui](https://github.com/Project-Sloth/ps-ui) | Scrambler hacking minigame |

---

## 🛠️ Installation

### 1. Download the Script

```bash
cd /path/to/your/server/resources/[standalone]
git clone https://github.com/MintPepper1998/Aircraft_Carrier_Raid.git qbx_carrier_raid
```

Or download the ZIP and extract it into your `resources/[standalone]/` folder, renaming it to `qbx_carrier_raid`.

### 2. Install ps-ui (if you don't have it)

```bash
cd /path/to/your/server/resources/[standalone]
git clone https://github.com/Project-Sloth/ps-ui.git ps-ui
```

### 3. Add to server.cfg

```cfg
ensure ox_lib
ensure ox_target
ensure ps-ui
ensure qbx_carrier_raid
```

> ⚠️ Make sure `qbx_carrier_raid` starts **after** `qbx_core`, `ox_lib`, `ox_target`, and `ps-ui`.

### 4. Add Required Items to Your Inventory

Make sure the following items exist in your server's shared items configuration (e.g., `qbx_core/shared/items.lua` or `ox_inventory/data/items.lua`):

- `trojan_usb` — Required to hack the captain's laptop
- `cryptostick` — Rare loot from Container 2
- Any weapon/ammo item names used in `config.lua`

### 5. Restart Your Server

```
ensure qbx_carrier_raid
```

---

## ⚙️ Configuration (`config.lua`)

Everything is editable in a single file: **`config.lua`**

### Raid Settings

| Setting | Default | Description |
|---------|---------|-------------|
| `Config.MaxNPCs` | `30` | Maximum NPCs alive at once |
| `Config.NPCArmor` | `100` | Armor given to each NPC |
| `Config.NPCHc` | `200` | Health given to each NPC |
| `Config.RaidCooldown` | `3600000` (1 hour) | Cooldown between raids (in ms) |
| `Config.StartCost` | `5000` | Cost to start the raid |

### Coordinates

| Setting | Description |
|---------|-------------|
| `Config.StartPed.coords` | Location and heading of the mission-giver NPC |
| `Config.CarrierCenter` | Center of the aircraft carrier (for perimeter detection) |
| `Config.CarrierRadius` | Detection radius around the carrier (default: 500m) |
| `Config.NPCSpawns` | Table of `vec3` spawn locations for NPCs on the carrier |
| `Config.Containers[n].coords` | Location of each loot container |
| `Config.Computer.coords` | Location of the hackable laptop |
| `Config.Safe.coords` | Location of the captain's safe/cabinet |

### NPC Models & Weapons

```lua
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
```

You can add or remove any valid GTA V ped model or weapon hash.

### Loot Tables

```lua
Config.LootPool = {
    container_1 = {                                    -- 1 Rifle + 1 Pistol
        { item = "weapon_assaultrifle", amount = 1 },
        { item = "weapon_pistol", amount = 1 },
    },
    container_2 = {                                    -- Medical + Rare
        { item = "bandage", amount = 10 },
        { item = "painkillers", amount = 5 },
        { item = "cryptostick", amount = 1 },
    },
    container_3 = {                                    -- 1 Random weapon
        "weapon_smg", "weapon_pumpshotgun", "weapon_microsmg"
    },
    container_4 = {                                    -- Ammo
        { item = "pistol_ammo", amount = 100 },
        { item = "rifle_ammo", amount = 100 },
    },
    safe = {
        moneyAmount = 50000                            -- Cash payout
    }
}
```

> 💡 Change item names to match your server's actual inventory items.

---

## 🎯 Spawn Wave System

The NPC spawning uses a smart wave-based system:

| Condition | Behavior |
|-----------|----------|
| Less than 10 NPCs killed | Respawn with **2-minute** cooldown |
| 10+ NPCs killed at once | Spawn batch of 10, then **5-minute** cooldown |
| Captain's laptop hacked | **All spawning stops permanently** for that raid |
| Raid complete | 1-hour global cooldown before next raid |

---

## 📂 File Structure

```
qbx_carrier_raid/
├── fxmanifest.lua       # Resource manifest
├── config.lua           # All settings & coordinates
├── client/
│   └── main.lua         # Client-side logic (NPCs, targets, animations)
├── server/
│   └── main.lua         # Server-side logic (loot, state, money)
└── README.md            # This file
```

---

## 🐛 Troubleshooting

| Problem | Solution |
|---------|----------|
| NPCs killing each other | This is fixed — NPCs use a custom relationship group |
| Scrambler minigame not appearing | Make sure `ps-ui` is installed and started before this resource |
| "No such export" errors | Ensure `qbx_core` is the latest version |
| Items not being given | Check that item names in `config.lua` match your inventory system |
| NPC not facing correctly | Adjust the `w` (heading) value in `Config.StartPed.coords` |

---

## 📝 License

This project is open source under the [MIT License](LICENSE).

---

## 🤝 Credits

- **Qbox Project** — Framework
- **Overextended** — ox_lib & ox_target
- **Project Sloth** — ps-ui

---

Made with ❤️ for the FiveM community.

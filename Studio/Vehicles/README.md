# Vehicles: driving, upgrades, overloading, paint

All stats, prices, paint colours and the gamepass ID are in `VehicleConfig.luau`. Change numbers there only.

| File | Place in Studio |
|---|---|
| `VehicleConfig`, `VehicleStats` | `ReplicatedStorage.TimberVehicles` |
| `VehicleRig`, `VehicleData`, `VehicleService`, `VehicleServer` | `ServerScriptService.TimberVehicles` |
| `VehicleDriver` | `StarterPlayer.StarterPlayerScripts` |
| Truck models, named by vehicle ID | `ServerStorage.VehicleModels` |

`VehicleModels.PupPickup` is a plain block stand-in with the Pup's measurements until the real model is imported.

## Rules

- **Engine** raises top speed and acceleration. **Suspension** raises load capacity. Three levels each, bought with cash.
- A fully upgraded capacity vehicle stays slower than a stock speed vehicle of its category, and a fully upgraded speed vehicle carries less than a stock capacity one. The server prints a warning if the numbers break this.
- **Overloading is allowed.** A full load leaves 60% of top speed. At twice the capacity it is 25%, with slower and smaller steering, stiffer springs and a lower ride. It gets no worse after that.
- **Paint** needs the gamepass. Set `PaintGamepassId`. The colour is saved, but only shown while the player owns the pass.

## For other scripts

- Server: `VehicleService.grant(player, id)`, `.spawn(player, id, cframe)`, `.removeAll(player)`.
- Client: `TimberVehicles.Remotes` has `GetGarage`, `BuyUpgrade(id, "Engine" | "Suspension", level)`, `SetPaint(id, paintId)` and `GarageChanged`.
- Logs count as load when they are tagged `Log` and lie in the bed. Weight comes from a `LogWeight` attribute, or from `TreeType` (names as in `Config.Trees`).
- Vehicles are tagged `TimberVehicle` and carry attributes such as `Load`, `MaxLoad`, `Overloaded`, `TopSpeed` and `CurrentTopSpeed`.

## Model names the scripts need

`<Id>_Wheel_FL/FR/RL/RR` (and `ML/MR`), `<Id>_Bed` and `<Id>_SteeringWheel`. Paint goes on `<Id>_Body_Paint`, `_Hood`, `_Tailgate` and `_Door_*`, so those meshes should hold body paint only.

To test in Studio, set `StudioTestVehicle = "PupPickup"` in the config and press Play.

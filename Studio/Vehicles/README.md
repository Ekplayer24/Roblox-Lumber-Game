# Vehicles: driving, upgrades, overloading, paint

All stats, prices, paint colours and the gamepass ID are in `VehicleConfig.luau`. Change numbers there only.

| File | Place in Studio |
|---|---|
| `VehicleConfig`, `VehicleStats` | `ReplicatedStorage.TimberVehicles` |
| `VehicleRig`, `VehicleData`, `VehicleService`, `VehicleServer` | `ServerScriptService.TimberVehicles` |
| `VehicleDriver`, `PaintUI` | `StarterPlayer.StarterPlayerScripts` |
| Truck models, named by vehicle ID | `ServerStorage.VehicleModels` |

`VehicleModels.PupPickup` is the real model (asset 82558425968686). To add another truck: upload its `.fbx`, unlink the package, name it by its vehicle ID, and set every `TextureID` to `rbxassetid://134307799346963`, the palette all vehicles share (the importer drops it). Give glass a transparency of 0.55, and set `Color` on the paint parts to the factory colour, which the paint screen shows.

## Rules

- **Engine** raises top speed and acceleration. **Suspension** raises load capacity. Three levels each, bought with cash.
- A fully upgraded capacity vehicle stays slower than a stock speed vehicle of its category, and a fully upgraded speed vehicle carries less than a stock capacity one. The server prints a warning if the numbers break this.
- **Overloading is allowed.** A full load leaves 60% of top speed. At twice the capacity it is 25%, with slower and smaller steering, stiffer springs and a lower ride. It gets no worse after that.
- **Paint** needs the gamepass. The colour is saved, but only shown while the player owns the pass (`PaintGamepassId`). A paint ID is one of the quick picks in the config or any colour as `#RRGGBB`.

## For other scripts

- Server: `VehicleService.grant(player, id)`, `.spawn(player, id, cframe)`, `.removeAll(player)`.
- Client: `TimberVehicles.Remotes` has `GetGarage`, `BuyUpgrade(id, "Engine" | "Suspension", level)`, `SetPaint(id, paintId)` and `GarageChanged`.
- Paint screen: opens from the Paint prompt on the player's own truck (P), or with `TimberVehicles.OpenPaint:Fire(vehicleModel)` on the client.
- Logs count as load when they are tagged `Log` and lie in the bed. Weight comes from a `LogWeight` attribute, or from `TreeType` (names as in `Config.Trees`).
- Vehicles are tagged `TimberVehicle` and carry attributes such as `Load`, `MaxLoad`, `Overloaded`, `TopSpeed` and `CurrentTopSpeed`.

## Model names the scripts need

`<Id>_Wheel_FL/FR/RL/RR` (and `ML/MR`), `<Id>_Bed` and `<Id>_SteeringWheel`. `Wheel_M2L/M2R` is a second front axle and steers too, less than the first. `SnowChain_<wheel>` turns with its wheel. Paint goes on `<Id>_Body_Paint`, `_Hood`, `_Tailgate`, `_Tailgate_Accent`, `_Door_*` and `_DropSide_*`, so those meshes should hold body paint only. The other `_Accent` meshes are the second colour of two-tone trucks and keep it.

Each steering wheel has its own angle, so parts that turn with it (knuckles) should follow the attachment `Chassis.Steer_<wheel>`. The `SteerAngle` attribute is the inner front wheel. Fixed middle axles (`ML/MR`) only carry weight: they roll freely and do not drive or brake.

To test in Studio, set `StudioTestVehicle = "PupPickup"` in the config and press Play.

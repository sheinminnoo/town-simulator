# Town Simulator • Rojo 7.7.1

This project updates 53 scripts in an existing Studio place. A standalone build only checks the code structure. It lacks the map, terrain, vehicles, remotes and other Studio objects.

## First connection

1. Start in the repository root with Rojo 7.7.1. Save a separate copy of your current Studio place. Compare newer Studio edits with the source before connecting.
2. In PowerShell run `rojo build -o "$env:TEMP/TownSimulator-check.rbxl"` and then `rojo serve`. Keep that terminal open.
3. Open a disposable copy of the 1 January 2027 development export in Studio. Connect the plugin to localhost on the port shown. Review the proposed changes before accepting. Cancel if anything would be deleted, replaced, duplicated or unexpectedly edited. Matching source should need no code changes.
4. Check that StudioWalletTest remains disabled, the clock, phone, housing and shop work, and the HUD, parking, trees and café are present. Test in Play mode without enabling live data access. Stop the server with Ctrl+C. Keep the untouched original.
5. Once verified, edit mapped scripts in VS Code. Save map changes separately in Studio. Never publish the code-only build as your place.

## Ownership

Only src is mapped. Explicit paths and ignoreUnknownInstances protect unrelated siblings. Studio owns all nine scripts in studio-reference. These are read-only snapshots for review. Changes there do not sync. Refresh them after Studio edits. Five models share the Workspace/Scene path. GroveServer belongs to the one containing GroveFit. SunriseTrees85 has three MeshPart children. CafeLabels84 uses client RunContext. Leave these objects in place.

Five ServerStorage scripts and the empty placeholder are omitted from this package. They remain in your place. No meshes, local place files or saved player data are bundled. Review code and redistribution rights before publishing.

## Source inventory

| Studio path | File |
|---|---|
| `ReplicatedFirst/SunriseWelcome985` | `src/client/ReplicatedFirst/SunriseWelcome985.client.luau` |
| `ReplicatedStorage/DriveView` | `src/shared/DriveView.luau` |
| `ReplicatedStorage/GroveShop/Products` | `src/shared/GroveShop/Products.luau` |
| `ReplicatedStorage/GroveShop/Shelf` | `src/shared/GroveShop/Shelf.luau` |
| `ReplicatedStorage/ItemConfig` | `src/shared/ItemConfig.luau` |
| `ReplicatedStorage/SunrisePhone10/Looks` | `src/shared/SunrisePhone10/Looks.luau` |
| `ReplicatedStorage/UITheme` | `src/shared/UITheme.luau` |
| `ReplicatedStorage/VeloCabin` | `src/shared/VeloCabin.luau` |
| `ServerScriptService/Bootstrap` | `src/server/Bootstrap.server.luau` |
| `ServerScriptService/Config/CafeConfig` | `src/server/Config/CafeConfig.luau` |
| `ServerScriptService/Config/CareerConfig` | `src/server/Config/CareerConfig.luau` |
| `ServerScriptService/Config/CustomerConfig` | `src/server/Config/CustomerConfig.luau` |
| `ServerScriptService/Config/EconomyConfig` | `src/server/Config/EconomyConfig.luau` |
| `ServerScriptService/Config/JobConfig` | `src/server/Config/JobConfig.luau` |
| `ServerScriptService/Config/VehicleConfig` | `src/server/Config/VehicleConfig.luau` |
| `ServerScriptService/Config/VeloAudio` | `src/server/Config/VeloAudio.luau` |
| `ServerScriptService/MarketServer` | `src/server/MarketServer.server.luau` |
| `ServerScriptService/Services/CafeBuilder` | `src/server/Services/CafeBuilder.luau` |
| `ServerScriptService/Services/CafeService` | `src/server/Services/CafeService.luau` |
| `ServerScriptService/Services/CustomerRig` | `src/server/Services/CustomerRig.luau` |
| `ServerScriptService/Services/CustomerService` | `src/server/Services/CustomerService.luau` |
| `ServerScriptService/Services/GroveCustomers` | `src/server/Services/GroveCustomers.luau` |
| `ServerScriptService/Services/GroveRig` | `src/server/Services/GroveRig.luau` |
| `ServerScriptService/Services/MarketBuilder` | `src/server/Services/MarketBuilder.luau` |
| `ServerScriptService/Services/PlayerData` | `src/server/Services/PlayerData.luau` |
| `ServerScriptService/Services/ProfileStore` | `src/server/Services/ProfileStore.luau` |
| `ServerScriptService/Services/StockFloor` | `src/server/Services/StockFloor.luau` |
| `ServerScriptService/Services/TestRoad` | `src/server/Services/TestRoad.luau` |
| `ServerScriptService/Services/VehicleBuilder` | `src/server/Services/VehicleBuilder.luau` |
| `ServerScriptService/StockServer` | `src/server/StockServer.server.luau` |
| `ServerScriptService/StudioWalletTest` | `src/server/StudioWalletTest.server.luau` |
| `ServerScriptService/SunriseClock98` | `src/server/SunriseClock98.server.luau` |
| `ServerScriptService/SunriseHomes104` | `src/server/SunriseHomes104.server.luau` |
| `ServerScriptService/SunrisePhone10` | `src/server/SunrisePhone10.server.luau` |
| `ServerScriptService/SunriseTrees85` | `studio-reference/ServerScriptService/SunriseTrees85.server.luau` |
| `ServerScriptService/SunriseWeather99` | `src/server/SunriseWeather99.server.luau` |
| `ServerScriptService/TownEmoteServer86` | `src/server/TownEmoteServer86.server.luau` |
| `ServerScriptService/TownServer` | `src/server/TownServer.server.luau` |
| `ServerScriptService/VehicleServer` | `src/server/VehicleServer.server.luau` |
| `StarterPlayer/StarterPlayerScripts/GroveCamera33` | `src/client/GroveCamera33.client.luau` |
| `StarterPlayer/StarterPlayerScripts/GroveClient` | `src/client/GroveClient.client.luau` |
| `StarterPlayer/StarterPlayerScripts/MarketHUD` | `src/client/MarketHUD.client.luau` |
| `StarterPlayer/StarterPlayerScripts/ShiftHUD` | `src/client/ShiftHUD.client.luau` |
| `StarterPlayer/StarterPlayerScripts/SunriseArrival984` | `src/client/SunriseArrival984.client.luau` |
| `StarterPlayer/StarterPlayerScripts/SunriseClockHUD98` | `src/client/SunriseClockHUD98.client.luau` |
| `StarterPlayer/StarterPlayerScripts/SunriseLighting982` | `src/client/SunriseLighting982.client.luau` |
| `StarterPlayer/StarterPlayerScripts/SunriseParkingClient95` | `src/client/SunriseParkingClient95.client.luau` |
| `StarterPlayer/StarterPlayerScripts/SunrisePerformance102` | `src/client/SunrisePerformance102.client.luau` |
| `StarterPlayer/StarterPlayerScripts/SunrisePhone10` | `src/client/SunrisePhone10.client.luau` |
| `StarterPlayer/StarterPlayerScripts/SunriseWeather99` | `src/client/SunriseWeather99.client.luau` |
| `StarterPlayer/StarterPlayerScripts/SunriseWind853` | `src/client/SunriseWind853.client.luau` |
| `StarterPlayer/StarterPlayerScripts/TownEmoteHUD86` | `src/client/TownEmoteHUD86.client.luau` |
| `StarterPlayer/StarterPlayerScripts/VehicleHUD` | `src/client/VehicleHUD.client.luau` |
| `StarterPlayer/StarterPlayerScripts/WalletHUD` | `src/client/WalletHUD.client.luau` |
| `Workspace/Scene/GroveFit/GroveServer` | `studio-reference/Workspace/Scene/GroveFit/GroveServer.server.luau` |
| `Workspace/SunriseCafe/CafeEntry` | `studio-reference/Workspace/SunriseCafe/CafeEntry.server.luau` |
| `Workspace/SunriseCafe/CafeLabels84` | `studio-reference/Workspace/SunriseCafe/CafeLabels84.server.luau` |
| `Workspace/SunriseCafe/CafeSeating84` | `studio-reference/Workspace/SunriseCafe/CafeSeating84.server.luau` |
| `Workspace/SunriseCedar107/CedarFit/CedarEntry` | `studio-reference/Workspace/SunriseCedar107/CedarFit/CedarEntry.server.luau` |
| `Workspace/SunriseDistrict108/PorchLights` | `studio-reference/Workspace/SunriseDistrict108/PorchLights.server.luau` |
| `Workspace/SunriseParking95/ParkingManager95` | `studio-reference/Workspace/SunriseParking95/ParkingManager95.server.luau` |
| `Workspace/SunriseStreets93/StreetController` | `studio-reference/Workspace/SunriseStreets93/StreetController.server.luau` |

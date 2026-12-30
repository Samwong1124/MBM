# MBM v1.0 — Minecraft Bedrock Manager (starter)

This is a **starter project**, not a finished all-features modifier. It contains:
- Native Android Kotlin app shell with Minecraft package/version detection and SAF world-folder selection.
- Bedrock Behavior Pack with an in-game compass menu for player/coordinate/inventory inspection and basic time/weather controls.
- GitHub Actions workflow to build a debug APK and package the `.mcpack`.

## Important compatibility notes
- Minecraft Bedrock Script API versions are tied to Minecraft product versions. This pack targets stable `@minecraft/server` 2.11.0 and `@minecraft/server-ui` 2.4.0. If the installed Google Play version does not support these modules, the pack may fail to load; use the version check and adjust `manifest.json` to a supported stable API version.
- The Android app does **not** directly read or edit Minecraft's private database. It uses Android's Storage Access Framework (SAF) so the user explicitly chooses a folder.
- Root and LSPosed are not used for hooks, injection, or game-memory editing.
- Inventory is read-only in this starter. Destructive inventory editing, world database writes, and automatic backup/restore are not implemented.
- Use only in worlds and servers you own or administer. Make a copy of a world before testing any pack.

## Build on GitHub
1. Open **Actions** and enable workflows if GitHub asks.
2. Run **Build MBM** or push a commit.
3. Download the `MBM-v1.0-artifacts` artifact from the workflow run. It contains `app-debug.apk` and `MBM_Behavior.mcpack`.

## Install
- Install `app-debug.apk` on Android.
- Open MBM and select the Minecraft worlds folder when prompted. Android may restrict access to Minecraft private data; use Minecraft's in-game Export World feature if available.
- Open `MBM_Behavior.mcpack` with Minecraft to import it.
- In your own world settings, activate the Behavior Pack.
- Change `BehaviorPack/scripts/config.js` to your exact in-game name before use.
- Hold a compass and use it to open the MBM menu.

## Current v1 starter features
- Android: installed Minecraft/version display, SAF folder picker.
- Behavior Pack: admin-only compass menu, online player list, coordinates, read-only inventory listing, time presets, weather presets.

## Not yet implemented
- Automatic Minecraft version-to-API resolver.
- Direct live bridge between the Android app and an active Minecraft world.
- Inventory mutation, arbitrary player-property editing, map rendering/markers, automatic world backup/restore, Root/LSPosed module.

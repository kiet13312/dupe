# Gem Hub

This is a **game-owner/admin tool** for your own Roblox experience. It is not an executor cheat and cannot change currency in somebody else's game.

## Install

1. In Roblox Studio, open your own experience.
2. Create a **Script** inside `ServerScriptService` and paste the full contents of [GemHub.server.lua](./GemHub.server.lua).
3. Create a **LocalScript** inside `StarterPlayer > StarterPlayerScripts` and paste the full contents of [GemHub.client.lua](./GemHub.client.lua).
4. Press **Play** to test.

## Requirements

- The player's currency must be an `IntValue` or `NumberValue` named `Gems` or `Gem`, parented somewhere under the `Player` (the script checks `leaderstats` first).
- In Studio, all test players can open the panel.
- In a live user-owned experience, only the experience creator can use it. In a group-owned experience, only a player with group rank 255 can use it.
- The server validates permission, input, limits, and cooldown. The client never changes the currency directly.

If your game stores currency in a DataStore/ProfileService/custom data module instead of a player Value object, adapt `findGemValue` and the save logic to that data system.

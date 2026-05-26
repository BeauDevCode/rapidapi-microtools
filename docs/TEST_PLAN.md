# Test Plan

## Automated Studio Tests

The test modules are mapped into `ServerStorage.Tests` by `default.project.json`.

In Roblox Studio:

1. Open the place through Rojo.
2. Start a server test session.
3. In the command bar, run:

```lua
require(game.ServerScriptService.Services.TestService).RunAll()
```

Expected result: all `*Spec` modules print `PASS`.

## Solo Test Checklist

- Select each game from the lobby.
- Confirm HUD receives state updates.
- Sky Orchard Heist: plant three seeds, wait for growth, collect coins, place a trap.
- Night Shift Neighborhood: pick each job, complete job actions, upgrade house, verify night safety checks.
- Pet Arena Rivals: queue, run basic attack and ability actions with a test opponent.
- Runway Tycoon: create an outfit, collect store income, enter runway.
- Slime Stock Market: collect slime income, trigger market event, merge three matching slimes.

## Two-Player Test Checklist

- Sky Orchard Heist: player A raids player B, gets blocked when too far, steals one unshielded fruit-creature when in range, and gets blocked by traps.
- Pet Arena Rivals: two players queue into a match and damage resolves server-side.
- Runway Tycoon: one player enters an outfit, another votes once, duplicate vote is rejected.
- Slime Stock Market: propose a placeholder trade and verify invalid ownership is rejected.

## Exploit And Security Checklist

- Client cannot grant coins directly.
- Remote spam is rate-limited per player.
- Raid stealing checks active raid, distance, stun, shield, and one-steal limit.
- Combat damage resolves on the server.
- Runway votes are one per voter per round.
- Slime merge requires three matching owned slimes.
- Trade proposals validate both players and ownership.
- DataStore failures fall back for local testing without crashing player flow.
- Nil profile states return clean failure reasons instead of throwing.

## Full Studio QA

Use `docs/STUDIO_QA.md` for the complete playtest checklist covering solo flow, two-player raid, trap behavior, voting, pet combat, slime merge, save/load, and security verification.

## Monetization Test Checklist

- Product IDs are placeholders only.
- Purchase functions return placeholder responses until real MarketplaceService IDs are configured.
- Paid boosts should not override server validation.
- Competitive modes should avoid direct pay-to-win power.

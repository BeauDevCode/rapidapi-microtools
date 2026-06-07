# Studio QA Checklist

Use this checklist after syncing the Rojo project into Roblox Studio. These steps verify the MVP is playable with server-authoritative actions, simple ScreenGui controls, and script-created placeholder maps.

## Setup

1. Run `rojo serve default.project.json` from the repo root.
2. Open Roblox Studio and connect the Rojo plugin.
3. Start with a one-player Play session.
4. Open Output and keep it visible.
5. Run the Studio test runner:

```lua
require(game.ServerScriptService.Services.TestService).RunAll()
```

Expected result: each `*Spec` prints `PASS`.

## Solo Play

1. Confirm the lobby, Sky Orchard islands, town, arena, runway, and slime lab are visible in Workspace under `MoneyGameLabWorld`.
2. Confirm the left game selector appears.
3. Confirm the right HUD appears.
4. Select each prototype from the left selector.
5. Confirm the HUD title, state summary, and buttons change for the selected prototype.
6. Press Refresh through the built-in state refresh by reselecting a prototype if the HUD looks stale.

## Sky Orchard Heist Solo

1. Select Sky Orchard Heist.
2. Confirm your floating island exists and includes crop slots, a trap pad, a raid dock, and a sign.
3. Press `Plant Next Seed` three times with short pauses for remote cooldown.
4. Confirm coins, seeds, crop slots, and crop stages update in the HUD.
5. Wait for crops to reach `fruit-creature`.
6. Press `Collect Fruit Coins`.
7. Confirm coins increase and no client-only coin grant occurs.
8. Press `Place Trap`.
9. Confirm trap count decreases.
10. Press `Shield Fruit`.
11. Confirm the selected crop shows shielded and shield cooldown appears.
12. Press `Shield Fruit` again immediately.
13. Confirm the server blocks the second shield with a cooldown message.

## Sky Orchard Heist Two-Player Raid

1. Start a two-player local server session in Studio.
2. Player A and Player B both select Sky Orchard Heist.
3. Player B plants at least one crop and waits until it becomes `fruit-creature`.
4. Player B presses `Place Trap`.
5. Player A presses `Raid First Target`.
6. Confirm Player A is moved to Player B's island raid area.
7. Confirm Player A's HUD shows an active raid timer and available target crops.
8. Player A presses `Steal Raid Fruit`.
9. Confirm the first steal attempt triggers the defender trap and stuns Player A.
10. Confirm the crop is not stolen while stunned.
11. Wait at least three seconds.
12. Player A presses `Steal Raid Fruit` again while close enough to Player B.
13. Confirm one unshielded fruit-creature moves from Player B's crop list to Player A's crop list.
14. Press `Steal Raid Fruit` again.
15. Confirm the server blocks a second steal in the same raid.
16. Have Player B shield a fruit-creature and have Player A try to steal it.
17. Confirm shielded crops are blocked.
18. Walk Player A far away from Player B and try a steal with an active raid.
19. Confirm distance validation blocks the steal.

## Save, Load, And Offline Growth

1. Plant one Sky Orchard crop.
2. Wait until it reaches at least `sprout`.
3. Stop the session after a save interval or call `game.ServerScriptService.Services.DataService.SaveProfile(player)` from a controlled Studio test setup.
4. Rejoin with API Services enabled for true DataStore testing, or use the local fallback for a short session sanity check.
5. Confirm profile defaults reconcile without errors.
6. Confirm crops continue growth based on timestamps.
7. Confirm offline fruit coin gains are capped and added only server-side.

## Night Shift Neighborhood

1. Select Night Shift Neighborhood.
2. Press `Pick Delivery Job`.
3. Press `Complete Job Action`.
4. Confirm coins increase by server reward.
5. Press `Upgrade House`.
6. Confirm spending is validated and house level increases only when affordable.
7. Press `Night Safe Tick`.
8. Confirm the safe tick does not damage or punish the player.
9. Press `Claim Survive Reward`.
10. Confirm reward validation comes from the server service.

## Pet Arena Rivals

1. Start a two-player local server session.
2. Both players select Pet Arena Rivals.
3. Both press `Queue Match`.
4. Confirm a match appears in each HUD.
5. Player A presses `Basic Attack`.
6. Confirm enemy HP decreases on the server state.
7. Player B presses `Use Ability`.
8. Confirm cooldown behavior blocks repeated ability spam.
9. Finish the match.
10. Confirm only the winner receives match coins, egg points, and rank points.
11. Press `Hatch Egg` only after enough egg points exist.

## Runway Tycoon Voting

1. Start a two-player local server session.
2. Both players select Runway Tycoon.
3. Player A presses `Create Outfit`.
4. Player A presses `Enter Latest Outfit`.
5. Player B presses `Vote First Entry`.
6. Confirm Player B receives the vote reward.
7. Player B presses `Vote First Entry` again.
8. Confirm duplicate voting is blocked.
9. Confirm Player A cannot vote for self.
10. Press store and studio buttons to confirm income and spending validate on the server.

## Slime Stock Market

1. Select Slime Stock Market.
2. Press `Add Green Slime` until you have three green slimes.
3. Press `Merge Green Slimes`.
4. Confirm three owned green slimes merge into one upgraded slime.
5. Press `Collect Slime Coins`.
6. Confirm coins increase only from server-side collection.
7. Press `Trigger Market Event`.
8. Confirm market multipliers stay inside configured bounds and no real-money betting behavior is present.
9. In a two-player session, try a placeholder trade with invalid ownership from the command bar or service tests.
10. Confirm invalid ownership is rejected.

## Security Review

- Client never sends a raw coin amount to grant itself money.
- Remote actions are rate-limited per player.
- Sky Orchard steal requires active raid, one-steal limit, distance validation, unshielded fruit, and not stunned.
- Defender traps stun raiders and consume the armed trap before a steal succeeds.
- Shielding is server-side and cooldown-limited.
- Runway votes reject self-votes and duplicate votes.
- Slime merge requires three owned slimes of the same kind.
- Trade proposals validate both players and item ownership.
- DataStore errors warn and fall back without crashing local play.
- Nil profile states return clean failure reasons.
- Pet combat damage and rewards resolve on the server.

## Known Studio Verification Needed

- Confirm Rojo maps all modules into the expected Roblox services.
- Confirm the ScreenGui scales acceptably across common desktop resolutions.
- Confirm two-player raid positioning feels usable with real character movement.
- Confirm DataStore save/load with API Services enabled in a private Studio test place.
- Confirm placeholder map parts do not interfere with spawn or camera behavior.

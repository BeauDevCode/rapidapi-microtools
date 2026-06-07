# Security Review

## Reviewed Areas

- Client-side reward granting.
- Remote spam and cooldowns.
- Raid steal validation.
- Combat damage authority.
- Runway vote duplication.
- Invalid item ownership.
- DataStore failure handling.
- Nil player state behavior.
- Raid and trade race-condition surfaces.

## Findings

- Currency changes route through server services (`EconomyService`, game services, or profile-owned server modules).
- Client modules only send action requests through RemoteEvents.
- Remote handlers in `Main.server.lua` use `RateLimiter` before dispatch.
- Sky Orchard steal validation checks active raid, one-steal limit, stun state, shield state, fruit stage, and server-measured player distance.
- Trap stuns are server-side, consume an armed trap, and block the first valid steal attempt.
- Sky Orchard shield behavior is server-side and cooldown-limited.
- Server actions send a fresh authoritative state snapshot back to the client after success or failure.
- Night Shift safety checks use server-measured character distance when real characters are present.
- Pet Arena damage is resolved server-side in `CombatService`.
- Runway voting rejects self-votes and duplicate votes per voter per round.
- Slime merge requires three owned slimes of the same kind.
- Trade proposals validate both players and slime ownership before creating a pending trade.
- `DataService` uses `pcall` around DataStore calls and falls back to in-memory data for local Studio testing.

## Known Follow-Up Risks

- Full player-to-player trade acceptance is intentionally not built yet; add two-sided confirmation and locking before launch.
- Real Roblox distance checks need two-player Studio verification with character movement.
- Current ScreenGui controls are practical playtest controls; production UI should remove debug-like shortcuts before launch.
- Script-created maps are placeholders for validating loops before final Roblox Studio art and layout.
- Product IDs are placeholders and must remain disabled until MarketplaceService IDs and receipt processing are implemented.

# Roblox Money Game Lab Implementation Plan

## Repository Assessment

The repository is currently a personal FastAPI/RapidAPI monorepo with no Roblox or Rojo project structure. This change adds a Rojo-compatible Roblox project alongside the existing API folders instead of replacing them.

## Target Structure

- `default.project.json` maps Roblox services to `src`.
- `src/Shared` contains config, schema, rate limiting, signals, and shared types.
- `src/Server` contains bootstrap code, shared services, and five game-specific server modules.
- `src/Client` contains lightweight controllers and game-specific UI request wrappers.
- `src/ReplicatedStorage` contains remote definitions and game registry metadata.
- `tests` contains Studio-runnable test modules and a runner.
- `assets/previews` contains SVG preview thumbnails for all five prototypes.

## Implementation Phases

1. Add Rojo scaffold and future-agent instructions.
2. Build shared DataService, EconomyService, MonetizationService, QuestService, PreviewService, TestService, RateLimiter, and registry.
3. Build five server-authoritative game slices:
   - Sky Orchard Heist as the most complete retention/monetization prototype.
   - Night Shift Neighborhood as a job, upgrade, and night-survival loop.
   - Pet Arena Rivals as a compact server-authoritative pet combat loop.
   - Runway Tycoon as a store, outfit, and voting loop.
   - Slime Stock Market as a slime collection, merge, and market-event loop.
4. Add minimal client controllers for lobby selection, HUD state, notifications, previews, and action requests.
5. Add practical Studio tests, preview assets, and documentation.
6. Run available checks. If Roblox Studio, Rojo, or a Luau CLI is unavailable locally, document the manual Studio test path.

## Quality Priorities

- Real gameplay loops over decorative completeness.
- Clean server validation over client convenience.
- Expandable module boundaries.
- Ethical monetization placeholders.
- Practical QA and security checklists.


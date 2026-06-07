# AGENTS.md

## Project Context

This repository contains two product tracks:

- Existing FastAPI RapidAPI microtools.
- Roblox Money Game Lab, a Rojo-compatible Roblox MVP game pack under `src`, `tests`, `docs`, and `assets/previews`.

Keep both tracks working. Do not remove API folders while working on Roblox files.

## Roblox Engineering Rules

- Use Luau modules and Rojo-compatible file layout.
- Server code is authoritative for currency, inventory, combat, voting, stealing, collecting, trading, and purchases.
- Client code may request actions and display state, but must not grant rewards.
- Protect every RemoteEvent path with `RateLimiter`.
- Route persistence through `DataService`; do not call DataStoreService directly from game feature modules.
- Use schema defaults from `Shared/DataSchema.lua`.
- Use placeholder monetization IDs only. Do not commit real product IDs, secrets, cookies, API keys, or credentials.
- Keep game modules small enough to preview and expand. Sky Orchard Heist should remain the most polished prototype.

## Testing Rules

- Add or update Studio-runnable tests under `tests`.
- If no Luau CLI is available, document the Roblox Studio test path and run available static/local checks.
- Preserve existing Python API tests and GitHub Actions behavior.

## Public Repo Hygiene

- This is a personal project maintained by BeauDevCode.
- Do not add internal workspace paths, private project labels, or unrelated organization references to public docs.
- Public documentation should use product language: "RapidAPI Microtools" or "Roblox Money Game Lab."

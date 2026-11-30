# AGENTS.md — Roblox Game (Luau + Rojo)

High-profit Roblox experience built with **Luau** and **Rojo**. Code lives in `src/`, synced into Roblox Studio — never edit instances in Studio that Rojo manages.

## Project Layout (Rojo)

```
default.project.json      # Rojo project file — maps src/ into DataModel
src/
  server/   -> ServerScriptService   # .server.luau bootstraps + ModuleScripts
  client/   -> StarterPlayerScripts  # .client.luau bootstraps + ModuleScripts
  shared/   -> ReplicatedStorage     # shared modules, constants, remotes
```

- `rojo serve` syncs to Studio; `rojo build -o game.rbxlx` produces a place file.
- File conventions: `*.server.luau` → Script, `*.client.luau` → LocalScript, `*.luau` → ModuleScript, `init.luau` inside a folder → ModuleScript named for the folder.
- `.model.json` / `.meta.json` files declare non-script instances and properties.

## Luau Rules

- Typed Luau: annotate function signatures and public module APIs (`--!strict` on core modules).
- Use `task.*` library (`task.wait`, `task.spawn`, `task.defer`) — never deprecated `wait`/`spawn`/`delay`.
- Get services via `game:GetService("X")` at module top; never use `game.X` or `GetChildren` waits for services.
- `Instance.new` with property table? No — Roblox Lua: set properties after `Instance.new`, set `Parent` last.
- Clean up with `Instance:Destroy()` (not `Parent = nil`); disconnect connections or use janitor/trove-style cleanup.
- Modules return a table/class and have no side effects on `require`.

## Architecture Rules (non-negotiable)

### Server-authoritative model
- **Server is truth.** Clients request; the server validates and applies. All gameplay state (currency, health, inventory, purchases) mutates on the server only.
- Scripts only bootstrap — all logic lives in ModuleScripts. Server modules under `src/server`, client modules under `src/client`, shared under `src/shared`.

### Remotes
- RemoteEvents/RemoteFunctions declared once (e.g. `src/shared/Remotes`) — single source of truth, created on the server.
- Every `OnServerEvent` handler validates in order: **type → authority/cooldown → existence → range/invariants → apply → replicate**.
- Never `RemoteFunction:InvokeClient()` from the server — clients can yield the server thread forever.

### DataStore
- All calls wrapped in `pcall` + exponential-backoff retry; prefer `UpdateAsync` over `SetAsync`.
- Save on `Players.PlayerRemoving` **and** `game:BindToClose()`.
- Never write defaults over a failed load; version schemas (`data._version`) with migrations.
- Respect rate limits: no save more often than ~6s per key.

### Shared code
- Constants/config in `src/shared` — never duplicate a constant across files.
- UI theme tokens in a shared module; gameplay config tunables in one config module.

## Economy & Monetization Rules

- Every currency documented: purpose, sources, sinks, faucet/drain target, exploit surface.
- Game Passes: permanent benefits, gate via `MarketplaceService:UserOwnsGamePassAsync` (cached server-side).
- Developer Products: consumables; grant via `MarketplaceService.ProcessReceipt` — return `Enum.ProductPurchaseDecision.PurchaseGranted` only after the reward is applied and recorded.
- Free experience must be complete; no pay-to-win gates; no dark patterns (audience is 9–17).
- Simulate the economy per player archetype before tuning ships.

## Skills

Domain skills live in `.agents/skills/` — consult when working in that area:

| Skill | Use for |
|---|---|
| `roblox-systems-scripter` | Server/client code, remotes, DataStore, module architecture |
| `roblox-experience-designer` | Onboarding, retention loops, Game Passes, live ops |
| `roblox-avatar-creator` | UGC items, accessories, avatar customization |
| `economy-designer` | Currency design, sinks/faucets, monetization balance |
| `game-designer` | Core loops, mechanics specs, GDD, tuning |
| `ui-designer` | HUD/menus, design tokens, mobile-first UI |
| `tiktok-strategist` | Short-form viral marketing, launch content |

## Verification

- `rojo build -o game.rbxlx` must succeed before committing.
- Luau syntax check: `luau analyze src/` (or `stylua --check` for formatting if configured).
- Before shipping any remote handler: audit it with garbage input.

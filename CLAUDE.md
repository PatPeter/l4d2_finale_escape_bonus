# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a SourceMod plugin for Left 4 Dead / Left 4 Dead 2 written in SourcePawn. It awards configurable bonus points to the correct Survivor team in Versus Mode when survivors escape during a finale.

## Build

Compile with the SourcePawn compiler (`spcomp`), which ships with SourceMod:

```
spcomp l4d_finale_bonus.sp
```

Output is `l4d_finale_bonus.smx`, which is dropped into `addons/sourcemod/plugins/` on the game server.

The includes `<sourcemod>` and `<sdktools>` are provided by the SourceMod SDK — ensure the SourceMod include path is on the compiler's search path (typically via `-i path/to/addons/sourcemod/scripting/include`).

## Plugin Architecture

The plugin hooks two game events and uses a delayed timer to apply the score:

1. **`finale_vehicle_leaving`** — fires when the rescue vehicle departs. Reads `survivorcount` from the event and stores `g_FinalEscapeBonus = survivorCount * convar_value`. Also captures `g_SurvivorTeamIndex` (0 or 1) via `m_bInSecondHalfOfRound`.

2. **`round_end`** — fires at round end. Schedules a 5-second timer (`ApplyFinaleBonusScore`) to let the engine finish its own score calculations before the plugin writes the bonus.

3. **`ApplyFinaleBonusScore` (timer)** — applies the stored bonus to `m_iChapterScore` via `GameRules_SetProp`. The team index written to is the *opposite* of `g_SurvivorTeamIndex` due to how `m_iChapterScore` is indexed.

### Key ConVar

| ConVar | Default | Range | Purpose |
|---|---|---|---|
| `versus_finale_escape_bonus_pct` | `0.25` | 0.0–1.0 | Escape bonus per survivor as a fraction of the finale map's native score (0.25 = 25%; e.g. 800-pt map -> 200 pts/survivor; game adds 25 pts on top) |

### Debug Command

`debug_score <prop>` — prints raw `GameRules` property values to server console. Supports all major Versus/Scavenge score props (see the `Cmd_DebugScore` handler for the full list).

## SourcePawn Notes

- `#pragma semicolon 1` enforces semicolons — all statements must be terminated.
- `GameRules_GetProp` / `GameRules_SetProp` take `(propName, size, arrayIndex)`. For scalar props use `arrayIndex = 0`; for team-indexed arrays use `0` or `1`.
- **The plugin version string must be updated with every change.** SourceMod compares the version field when deciding whether to reload a plugin; if the version is unchanged, the server will not load the new binary. Increment the version (e.g. `"1.4"` -> `"1.5"`) as part of every edit session before handing the file back.
- **Never use non-ASCII (Unicode) characters anywhere in `.sp` files** — not in string literals, not in comments. The SourcePawn compiler on Linux does not handle multi-byte UTF-8 sequences reliably; em dashes, arrows, multiplication signs, and similar characters cause parse errors or silent corruption. Use only plain ASCII: `--` instead of `—`, `->` instead of `→`, `x` instead of `×`, etc.

# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a SourceMod plugin for Left 4 Dead 2 written in SourcePawn. It awards configurable bonus points to the correct Survivor team in Versus Mode when survivors escape during a finale.

## Repository Structure

The repository replicates a full SourceMod installation (as deployed on the game server) with left4dhooks included:

```
addons/
  sourcemod/
    plugins/          <- compiled .smx files live here
    scripting/
      include/        <- SourceMod SDK + left4dhooks .inc files
      l4d2_finale_escape_bonus.sp   <- the plugin source (the only tracked .sp file)
```

The left4dhooks include files (`left4dhooks.inc`, `left4dhooks_stocks.inc`, etc.) are already present in `addons/sourcemod/scripting/include/`, so no extra include path flags are needed when compiling.

## Build

**On the Linux game server machine**, use `./build.sh` from the repo root. It compiles with the
server's own `spcomp` (so the bytecode always matches the installed SourceMod), writes the `.smx`
to `addons/sourcemod/plugins/`, and copies it into the server's `plugins/` folder. Then it
sends `sm plugins reload l4d2_finale_escape_bonus` to the `left4dead2` screen session.
Reload only works once the server has loaded the plugin; the first time, run
`sm plugins load l4d2_finale_escape_bonus` or change map.

- `./build.sh --no-push` -- compile only, don't deploy.
- `./build.sh --no-reload` -- deploy without reloading.
- `SERVER_SM=/path/to/addons/sourcemod ./build.sh` -- target a server other than
  `~/left4dead2/left4dead2/addons/sourcemod`.

**On Windows**, a native `spcomp64.exe` is checked into the repo at `addons/sourcemod/scripting/`, so
compilation doesn't require the game server. Run it from that directory with the plugin filename
as the only argument:

```
./spcomp64.exe l4d2_finale_escape_bonus.sp
```

This produces `l4d2_finale_escape_bonus.smx` in the same directory. **Move it to `addons/sourcemod/plugins/` immediately after compilation.** Never leave an `.smx` file in the scripting folder.

**Compiler/server version must match.** The local `spcomp64.exe` emits bytecode for whatever
SourcePawn version it is; if the game server's installed SourceMod is older, the plugin fails to
load with `Unable to load plugin (unsupported feature set; code is too new)`. If that error shows
up, the server's SourceMod needs upgrading to match (or exceed) the local compiler's version --
don't assume it's a code bug first.

## Plugin Architecture

### Events and hooks

1. **`round_start`** -- fires when a round begins. On the first round of the first map in a
   campaign, immediately shows the campaign's maximum possible score via `ShowMessage` (follows `finale_escape_bonus_catchup_display`, client consoles only in mode 2; native map total +
   escape bonus total), guarded by `g_bCampaignIntroShown`. On a finale map, also
   schedules `Timer_FinaleIntro` (10 s, once per half via `g_iFinaleIntroShownRound`; also via `ShowMessage`) to explain
   the escape bonus and print the points earned per escaping survivor.

2. **`finale_vehicle_leaving`** -- fires when the rescue vehicle departs. Computes
   `bonusPerSurvivor = floor(finaleMapNativeMax * pct)` and stores the total bonus in
   `g_iBonusFirstHalf` or `g_iBonusSecondHalf` depending on `m_bInSecondHalfOfRound`.

3. **`L4D_OnSetCampaignScores`** (left4dhooks forward) -- fires 3 times per map: end of round 1,
   the round 1->2 transition, and end of round 2. The plugin:
   - Applies stored bonuses to `scoreA`/`scoreB` on the first firing that has both values set.
   - Uses `g_bRound2TransitionSeen` to distinguish the transition call (team B hasn't played yet)
     from the true end-of-round-2 call.
   - Calls `CheckUnderdogCatchup`, which logs catch-up status to the server console after each half but shows it to players only after the bottom half.
   - Calls `AnnounceWinner` on the last map of the campaign after round 2 is complete.

4. **Late load** (`AskPluginLoad2` sets `g_bLateLoad`) -- on a mid-map reload, `OnMapStart` reads
   `m_bInSecondHalfOfRound` and, if set, sets `g_iRoundsCompletedThisMap = 1` so the end of the
   second half is still recognized.

### Score calculation

- **`GetMaxRemainingScore(fromMapIdx, campaign)`** -- sums native map scores plus escape bonuses
  for all maps in the campaign starting at `fromMapIdx`. Used by `CheckUnderdogCatchup`.
- **`CheckUnderdogCatchup(scoreA, scoreB, teamBDoneWithCurrentMap)`** -- prints catchup status.
  When `teamBDoneWithCurrentMap` is false (team B still has the current map to play), the current
  map is included in the remaining score ceiling.
- **`IsFirstMapOfCampaign()` / `IsLastMapOfCampaign()`** -- derived from `g_iMapCampaign[]` data
  array; do not rely on left4dhooks natives for this.

### Key ConVars

All ConVars must use the `finale_escape_bonus_` prefix (derived from the plugin name). Keep this
table and the one in `README.md` in sync when adding or changing ConVars.

| ConVar | Default | Range | Purpose |
|---|---|---|---|
| `finale_escape_bonus_catchup_display` | `0` | 0-4 | Where the catch-up, campaign intro and finale intro messages show via `ShowMessage` (always logged to server console; intros and ties go to client consoles only in mode 2, so chat only ever reaches the losing team; `AnnounceWinner` ignores it and always uses all chat): 0 = nowhere, 1 = all chat, 2 = losing team's chat, prefixed like say_team with `(Survivors)`/`(Infected)` ("Your team can still catch up!") + winning team's client consoles, 3 = client consoles only, 4 = all chat + client consoles |
| `finale_escape_bonus_lobby_vote` | `1` | 0-1 | When a comeback becomes impossible (and the campaign isn't already over), call `callvote ReturnToLobby` via `FakeClientCommand` as a human on the trailing team, 5 s after the catch-up message. At most once per map (`g_bLobbyVoteCalled`) |
| `finale_escape_bonus_pct` | `0.25` | 0.0-1.0 | Escape bonus per survivor as a fraction of the finale map's native score (0.25 = 25%; e.g. 800-pt map -> 200 pts/survivor; game adds 25 pts on top) |

### Message routing decisions

These are deliberate design decisions made with the server owner; don't change them without asking.

- **Default for new plugins: player-facing messages go to the client console (`PrintToConsole`),
  not to chat: not all chat, not team chat, and not both.** Use chat only when the server owner
  explicitly asks for it for that message. **Why:** when players see server chat messages, they
  notice the server is modded and ragequit. This plugin's routing (below) predates the default
  and is kept as is.

- **Players only ever see the catch-up message at the end of a full round (after the bottom half
  of a map), in every display mode.** Between the top and bottom halves the second team hasn't
  played the map yet, so the deficit is misleading. After the top half it is only logged to the
  server console (the lobby-vote check still runs).
- **Mode 2 (`catchup_display 2`) only ever shows chat to the losing team, and only at the end of
  a round.** That is the whole point of the mode. Nothing a player sees in chat may reveal
  scores or score ceilings to the leading team, or show at round start. So in mode 2:
  - The campaign intro ("Max campaign score") and the finale intro go to client consoles only
    (`ShowMessage`), never chat.
  - Tie messages go to client consoles only, because there is no losing team.
  - The losing team's end-of-round catch-up message goes to their chat, prefixed like say_team
    with the team it was sent to: `(Survivors)` or `(Infected)` before `CHAT_TAG`. The winning
    team gets the plain message in their client consoles only.
- **Two messages always go to all chat, whatever `catchup_display` is:**
  - `AnnounceWinner` (end-of-campaign result). The escape bonus is applied in the same
    SetCampaignScores call that ends the campaign, so this is the only reliable announcement of
    who won.
  - The "Calling a vote to return to lobby" message in `Timer_LobbyVote`. Everyone gets the vote,
    so everyone needs to know why.

### Debug Command

`debug_score <prop>` -- prints raw `GameRules` property values to server console. Supports all
major Versus/Scavenge score props (see `Cmd_DebugScore` for the full list).

## SourcePawn Notes

- `#pragma semicolon 1` enforces semicolons -- all statements must be terminated.
- `GameRules_GetProp` / `GameRules_SetProp` take `(propName, size, arrayIndex)`. For scalar props
  use `arrayIndex = 0`; for team-indexed arrays use `0` or `1`.
- **The plugin version string must be updated with every change.** SourceMod compares the version
  field when deciding whether to reload a plugin; if the version is unchanged, the server will not
  load the new binary. Increment the version (e.g. `"3.4"` -> `"3.5"`) as part of every edit
  session before handing the file back. Bump the major version (e.g. `"5.1"` -> `"6.0"`) for
  significant changes -- breaking ConVar renames, new map/game support -- and the minor version
  otherwise. Add an entry for each committed version to the Changelog in `README.md` (required
  for publishing on AlliedModders).
- **Chat color codes (L4D2).** Embed these escape sequences in `PrintToChat*` strings. Start
  every chat message with the `CHAT_TAG` define (`"\x04[Finale Escape Bonus]\x01"`, an orange
  tag) as `PrintToChatAll("%s message", CHAT_TAG, ...)`. This matches the sibling plugins
  (`l4d2_kf_perks`, `l4d2_boomer_birth`). `ReplyToCommand`/`PrintToServer` output uses a plain
  `[Finale Escape Bonus]` prefix with no color codes.

  | Code | Color |
  |---|---|
  | `\x01` | Default (white/yellow) -- use to reset after a colored span |
  | `\x03` | Team color of the message author (light green when sent by the server) -- used for the deficit |
  | `\x04` | Orange -- used for the `CHAT_TAG` tag and highlighted numbers (max remaining score, bonus points) |
  | `\x05` | Olive green -- used for names of things in the sibling plugins (unused here) |

  There is no fixed red; don't try to fake it.
- **Never use non-ASCII (Unicode) characters anywhere in `.sp` files** -- not in string literals,
  not in comments. The SourcePawn compiler on Linux does not handle multi-byte UTF-8 sequences
  reliably. Use only plain ASCII: `--` for an em dash, `->` for an arrow, `x` for a
  multiplication sign, straight quotes instead of curly quotes, etc.

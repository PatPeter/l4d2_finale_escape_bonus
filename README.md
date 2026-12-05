# L4D2 Finale Escape Bonus

A SourceMod plugin for **Left 4 Dead 2 Versus** that makes escaping on a finale worth fighting for.

In vanilla Versus, getting survivors into the rescue vehicle is worth very little compared to the
distance points earned across a campaign, so a finale escape rarely changes the outcome. This
plugin awards an extra **escape bonus** for every survivor who escapes, sized as a percentage of
the finale map's own point value, and credits it to the correct team's campaign score.

## Features

- **Escape bonus.** When the rescue vehicle leaves, each escaping survivor earns
  `floor(finale map max score x finale_escape_bonus_pct)` bonus points (on top of the game's own
  escape points). With the default 25%, an 800-point finale is worth 200 extra points per survivor
  (800 for a full escape). The bonus is applied to the right team even though teams swap sides
  between halves.
- **Finale briefing.** At the start of each half of a finale map, chat explains the bonus and how
  many points each escaping survivor is worth.
- **Campaign intro.** On the first map of a campaign, chat shows the maximum possible campaign
  score (map points + escape bonuses).
- **Catch-up tracker.** After every round, the plugin reports whether the trailing team can still
  mathematically catch up, with the current deficit and the maximum points still available (or a
  tie notice). Where this appears is configurable.
- **Early lobby vote.** When a comeback becomes impossible, the plugin can call a
  `ReturnToLobby` vote so a decided campaign doesn't have to be played out.
- **Winner announcement.** At the end of the campaign, chat shows the final score and lists the
  winning players.

Supports all 14 official L4D2 campaigns (57 maps). The original L4D1 map filenames (including the
`l4d_vs_` Versus copies) are also recognized. Custom maps are ignored.

## Requirements

- Left 4 Dead 2 dedicated server
- [SourceMod](https://www.sourcemod.net/) 1.12 or newer (the plugin is compiled with 1.12; an older
  server fails with `unsupported feature set; code is too new`)
- [left4dhooks](https://forums.alliedmods.net/showthread.php?t=321696)

## Installation

1. Copy `addons/sourcemod/plugins/l4d2_finale_escape_bonus.smx` into your server's
   `addons/sourcemod/plugins/` folder.
2. Restart the server or run `sm plugins load l4d2_finale_escape_bonus`.
3. On first load the plugin creates `cfg/sourcemod/l4d2_finale_escape_bonus.cfg` with every
   ConVar at its default. Edit that file to change the settings; it is executed each time the
   plugin loads.

## ConVars

| ConVar | Default | Range | Description |
|---|---|---|---|
| `finale_escape_bonus_pct` | `0.25` | 0.0-1.0 | Escape bonus per survivor as a fraction of the finale map's max score. `0.25` on an 800-point finale = 200 points per escaping survivor. `0` disables the bonus. |
| `finale_escape_bonus_catchup_display` | `0` | 0-4 | Where the catch-up, campaign intro ("Max campaign score") and finale intro messages are shown (always logged to the server console; the end-of-campaign winner announcement always goes to all chat): `0` = nowhere, `1` = all chat, `2` = trailing team's chat at the end of each round, prefixed `(Survivors)` or `(Infected)` like team chat ("Your team can still catch up!") + leading team's player consoles (the intros and ties go to player consoles only), `3` = player consoles only, `4` = all chat + player consoles. |
| `finale_escape_bonus_lobby_vote` | `1` | 0-1 | `1` = when a comeback is no longer possible, call a `ReturnToLobby` vote on behalf of a player on the trailing team (at most once per map, not after the campaign has ended). `0` = disabled. |

## Commands

| Command | Description |
|---|---|
| `debug_score <prop>` | Prints a raw `GameRules` score property (e.g. `m_iCampaignScore`) to the server console. Intended for development. |

## Building

The repository mirrors a SourceMod install. A Windows `spcomp64.exe` and all required includes
(including left4dhooks) are checked in:

```
cd addons/sourcemod/scripting
./spcomp64.exe l4d2_finale_escape_bonus.sp
mv l4d2_finale_escape_bonus.smx ../plugins/
```

## Changelog

| Version | Date | Changes |
|---|---|---|
| v6.8 | 2026-12-05 | The catch-up message is no longer shown to players between the top and bottom halves of a map, only after the bottom half. The second team hasn't played the map yet at that point, so the deficit was misleading. It is still logged to the server console. |
| v6.7 | 2026-12-04 | With `finale_escape_bonus_catchup_display 2`, chat now only ever reaches the trailing team at the end of a round: the campaign intro ("Max campaign score"), the finale intro and tie messages go to player consoles instead of all chat. The trailing team's message is prefixed `(Survivors)` or `(Infected)`, like team chat. |
| v6.6 | 2026-11-29 | Reloading the plugin during the second half of a map no longer resets its round tracking, so the final catch-up message and the end-of-campaign winner announcement still appear. |
| v6.5 | 2026-11-29 | With `finale_escape_bonus_catchup_display 2`, the leading team now also gets the catch-up message in their player consoles. |
| v6.4 | 2026-11-28 | The campaign intro ("Max campaign score") and the finale intro now follow `finale_escape_bonus_catchup_display` instead of always printing to chat. The end-of-campaign winner announcement still always goes to all chat. |
| v6.3 | 2026-11-21 | Chat tag is now orange, matching other plugins on the server. |
| v6.2 | 2026-11-11 | `finale_escape_bonus_catchup_display` now defaults to `0` (catch-up message logged to the server console only). |
| v6.1 | 2026-11-11 | Generate and execute `cfg/sourcemod/l4d2_finale_escape_bonus.cfg` automatically. |
| v6.0 | 2026-11-08 | Recognize all original Left 4 Dead 1 map filenames, including the `l4d_vs_` Versus copies of No Mercy, Death Toll, Dead Air and Blood Harvest, plus Crash Course and The Sacrifice. Fix seven wrong L4D2 map filenames (Death Toll, Dead Air, Blood Harvest) that prevented the escape bonus and messages on those finales. |
| v5.0 | 2026-11-07 | **Breaking:** ConVars renamed to the `finale_escape_bonus_` prefix (`versus_finale_escape_bonus_pct` -> `finale_escape_bonus_pct`, `versus_finale_escape_catchup_display` -> `finale_escape_bonus_catchup_display`, `versus_finale_escape_lobby_vote` -> `finale_escape_bonus_lobby_vote`); update your `server.cfg`. Chat tag changed to `[Finale Escape Bonus]`. |
| v4.9 | 2026-11-07 | Added `versus_finale_escape_lobby_vote`: calls a `ReturnToLobby` vote when a comeback is no longer possible. |
| v4.8 | 2026-11-07 | Added `versus_finale_escape_catchup_display` to choose where the catch-up message appears. Catch-up message always logged to the server console. New tie message. New finale briefing explaining the bonus per escaping survivor. |
| v4.5 | 2026-11-07 | Colored chat output: olive tag, highlighted deficit and max remaining score. |
| v4.2 | 2026-08-08 | Chat messages when the plugin loads and unloads. |
| v4.1 | 2026-08-08 | Catch-up message now shown after every round, excludes already-played maps from the remaining score, and labels the map number and half. |
| v4.0 | 2026-06-20 | Escape bonus is now a percentage of the finale map's score instead of a fixed number of points. |
| v3.3 | 2026-06-20 | Fixed two messages appearing in the middle of a round. Added a proper version string so servers reload updated builds. |
| v3.2 | 2026-06-20 | Campaign max-score totals. Plugin renamed to `l4d2_finale_escape_bonus`. Removed non-ASCII characters from the source. |
| v3.1 | 2026-06-20 | Real point values for every map. Fixed the bonus calculation for the second half. Added a message explaining how the plugin works. Accounted for the game's own 25-point escape bonus. |
| v3.0 | 2026-06-09 | Campaign and map data for all official campaigns. Catch-up tracker showing whether the trailing team can still win. |
| v2.0 | 2026-06-08 | Bonus applied through left4dhooks' `L4D_OnSetCampaignScores` instead of a timer. Bonuses tracked separately for each half so both teams' escapes count. |
| v1.0 | 2025-04-27 | Initial release: escape bonus added to the chapter score after the round ends. |

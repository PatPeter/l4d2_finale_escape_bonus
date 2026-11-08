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

Supports all 14 official campaigns (62 maps). Custom maps are ignored.

## Requirements

- Left 4 Dead 2 dedicated server
- [SourceMod](https://www.sourcemod.net/) 1.12 or newer (the plugin is compiled with 1.12; an older
  server fails with `unsupported feature set; code is too new`)
- [left4dhooks](https://forums.alliedmods.net/showthread.php?t=321696)

## Installation

1. Copy `addons/sourcemod/plugins/l4d2_finale_escape_bonus.smx` into your server's
   `addons/sourcemod/plugins/` folder.
2. Restart the server or run `sm plugins load l4d2_finale_escape_bonus`.
3. Optionally set the ConVars below in `cfg/server.cfg`.

## ConVars

| ConVar | Default | Range | Description |
|---|---|---|---|
| `finale_escape_bonus_pct` | `0.25` | 0.0-1.0 | Escape bonus per survivor as a fraction of the finale map's max score. `0.25` on an 800-point finale = 200 points per escaping survivor. `0` disables the bonus. |
| `finale_escape_bonus_catchup_display` | `1` | 0-4 | Where the catch-up message is shown (it is always logged to the server console): `0` = nowhere, `1` = all chat, `2` = trailing team's chat only ("Your team can still catch up!"), `3` = player consoles only, `4` = all chat + player consoles. |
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

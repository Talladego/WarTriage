# WarTriage

Healer triage addon for [Return of Reckoning](https://www.returnofreckoning.com/).

WarTriage creates a hotbar macro that targets the ally most in need of healing, with optional auto-target for your own party, resurrection awareness, Terror debuff handling, and Ctrl+click enable/disable on the macro button.

## Commands

- `/wt` or `/wartriage` — open config
- Click the `[WarTriage]` chat link — open config
- `/wt help` — command list
- `/wt toggle` — enable or disable
- `/wt settings` — print current settings
- `/wt buffs` — list effects on friendly target and self

## Requirements

Place the `WarTriage` folder in `Interface/AddOns/` and reload UI (`/ui`).

Dependencies (stock UI modules): `EA_ActionBars`, `EASystem_Utils`, `EASystem_TargetInfo`, `EASystem_WindowUtils`, `EATemplate_DefaultWindowSkin`, `EA_SettingsWindow`, `LibSlash`.

## Smart triage (3.11)

Living targets are scored from current need, not configurable role ranks:

- **Need** — missing HP, recent damage rate, acceleration, sustained pressure, and projected HP over the next 1.5 s, reduced while a target is recovering or recently resurrected
- **Urgency bands** — Emergency, High, Normal, Maintenance
- **Stability** — the current recommendation is kept unless another ally is meaningfully worse or an emergency appears
- **Role** — used only as a last-resort tiebreak

Only players below **hurt threshold** HP% are considered. Resurrection waits until living allies are stable. Incoming damage raises the rez safety floor. Friend bias can influence living-target ranking, but it does not override emergencies and does not change rez safety. Manual Target Lock still holds a player you selected, including during emergencies.

**Melee DPS:** Slayer, Marauder, Choppa, Witch Elf, White Lion, Witch Hunter  
**Ranged DPS:** Engineer, Squig Herder, Bright Wizard, Magus, Sorcerer, Shadow Warrior

## Current release

**3.11** — Smart triage replaces configurable role ranks. The Triage tab keeps hurt and rez safety thresholds and shows a read-only Current Triage recommendation.

**3.10** — Settings window uses stock EA / CustomUI chrome instead of LibGUI / LibConfig.

**3.09** — Read-only `BuildFriendlyPlayersSnapshot(false)` (no history/global mutation); drop stale positive hit cache on roster living→0; resolve deploy `-Dest` via PowerShell path and refuse junctions/symlinks.

**3.08** — Only drop scenario hit cache on roster 0→living when the cached hit is still `<= 0`; `GetFriendlyPlayers` no longer mutates roster baseline; `deploy.ps1` requires an `AddOns\WarTriage` dest and refuses the git clone.

**3.07** — Drop a per-slot `hits=0` cache when scenario roster HP goes from 0 to living (rez without a hits/roster-refresh event). Guard `tools/deploy.ps1` so `-Dest` must end in `WarTriage`.

**3.06** — Fix stale scenario HP after death/rez: clear `m_scenarioHitHp` on roster/slot refresh events (`SCENARIO_PLAYERS_LIST_GROUPS_UPDATED`, reservations, group join/leave), matching CustomUI — prevents queueing full-HP allies who still had cached `hits=0`.

**3.05** — Fix #12/#13: rez readiness via hotbar `GetHotbarCooldown` scan (not `GetAbilityCooldown` duration); scenario hit events merge into snapshot HP (`m_scenarioHitHp`).

**3.04** — Correctness pass for issues #3–#11: rez CD via `GetAbilityCooldown` (no hotbar write), scenario/siege roster fallthrough + realm/health guards, empty friendly target no longer aliases self, refresh player name on load, Ctrl+click toggle returns without firing the button, config number clamp + `NormalizeSettings`, friend HP bias selection-only (not rez-safety), warband auto-target slots skip self, `SetPlayersLOS` nil-guards career LOS table.

**3.03** — Fix map-range name keys: use `fixString` (wstring, strip `^realm`) again so distance lookups match roster names. The 3.01 early-out incorrectly used `WStringToString`, which made everyone look OOR and blocked queueing/auto-target when range check was on.

**3.02** — OnUpdate: rez-cache / HP-history table walks run behind the 0.5 s decision gate (manual-override timer and clocks still every frame). Decay uses summed elapsed so hitch frames stay equivalent. Macro icon mute tint follows enabled+healer only (no longer grayed when no queued target).

**3.01** — `SetPlayersDistance` early-outs the overhead-map scan once every roster name has a distance. Skips the map loop entirely when range check is off.

**3.00** — Unified rank-based priority scoring (replaces per-role HP thresholds).

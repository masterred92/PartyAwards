# Party Awards

**Every dungeon has a story. Give it a trophy.**

MasterRed · WoW: Forever · Interface 16001 · v0.1.0-beta

Party Awards is a standalone, passive dungeon recorder and end-of-run awards ceremony inspired by hunt recap screens. It reads Blizzard's own `C_DamageMeter` after combat, rather than resetting meters, relying on legacy combat-log access or requiring Details!.

## Features
- Automatic recording when entering a five-player instance; manual start/finish/stop controls.
- Unique session identification, post-combat reads and duplicate protection. Unreadable or ambiguous sessions are omitted and flagged as partial data.
- 182 award definitions, including threshold tiers, per-player leaders, single-fight records, combined contributions and group milestones. A rotating selection of up to nine awards appears with class colours and icons.
- Recorded damage, combat DPS, healing, combat HPS, absorbs, interrupts, dispels, damage taken, avoidable damage, deaths, recorded contributing fights, local quest progress/turn-ins and loot messages. Optional spell-level overkill, distinct damaging spells and peak spell contribution, if exposed. Overkill is not killing blows.
- Trophy cabinet, full observed statistics, local run history (40 recent runs), settings and explicit share-to-party report.
- Account-wide trophies from personal/group awards in completed recaps; incomplete runs remain in history without granting trophies.

## Installation
Extract `PartyAwards` into `World of Warcraft/_forever_/Interface/AddOns/`. Restart WoW or `/reload`. Run `/pa`. No dependencies or account sign-in.

| Command | Action |
|---|---|
| `/pa` or `/partyawards` | Open/close awards and journal |
| `/pa start` | Start recording inside a dungeon |
| `/pa finish` | Confirm the dungeon is complete, after the last fight |
| `/pa stop` | Store incomplete recap |
| `/pa report` | Explicitly share up to three featured awards with party |
| `/pa help` | Commands |

Dungeon-finder completion can finalize automatically if the client emits `LFG_COMPLETION_REWARD`; manually entered instances require `/pa finish` unless that event fires. Leaving an instance stores an incomplete recap. A reload/logout interrupts the active recording; history and trophies remain. Recaps can contain observed lower bounds, not necessarily complete dungeon totals. A rank is highest *observed*, not a guaranteed whole-party ranking. DPS/HPS are calculated from readable session amounts divided by the corresponding recorded session durations, not wall-clock time. Quest and loot observations are local only. No chat messages are sent without pressing Report or typing `/pa report`.

## Validation before public release
1. Enter an instance, confirm recording starts, kill two trash groups and inspect recorded sessions; compare per-session totals against Blizzard's meter without resetting either meter.
2. Test rapid chained pulls, meter reset, secrets, party members joining/leaving, and a pet user. Check missing data stays unknown and no prior fight is duplicated.
3. Complete a quest objective and loot a corpse; inspect local counts. Test repeated events.
4. Kill a boss; confirm boss count if encounter event is available. Verify completion signal in dungeon finder; try `/pa finish` in a manually entered dungeon.
5. Review hero card, award grid, class colours, stats, trophy journal, history, settings and reload behavior. Test a smaller UI scale and long localized names.
6. Check reporting in a party and chat lockdown. Confirm incomplete/abandoned recaps do not award trophies.
7. Confirm all `C_DamageMeter` spell-level fields are readable on your Forever build; if not, expect those awards to remain unavailable.

## Development
`sh tests/run.sh` runs Lua 5.1 syntax and luacheck checks (the mock-client regression suite is not yet in this repository). The development package was exercised in a Lua 5.3 mock runtime, not the actual WoW client. CI runs Lua 5.1 on every push and PR. The release workflow creates a GitHub release only on a `v*` tag after tests pass. CurseForge project ID and publishing credentials must be configured separately before store publishing. No Wago setup is required.

MIT. Written for MasterRed; no third-party addon code or datasets required. Uses client icons only. No gameplay automation, no hidden-data workarounds, no telemetry.

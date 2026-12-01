# Changelog

## 0.1.0-beta - First public beta

First public release for WoW Forever.

### Fixed
- **Starting hate:** a new enemy now starts at 15 hate after their first kill, not 16. Seeing your killer right after the death no longer counts as a new sighting.

### Added
- **Foundation:** `.toc` for WoW Forever (Interface 16001), event dispatcher plus internal message bus, `NemesisForeverDB` SavedVariables with per-character ledgers, and faction detection.
- **Faction themes:** an Alliance theme (navy/gold/steel/parchment) and a Horde theme (deep red/charcoal/iron/bone). Views use semantic tokens from `UI/Theme.lua` only.
- **Ledger:** enemy records keyed by player GUID, manual add/remove, notes, pin, mute, search, sorting (hate/deaths/revenge/last seen/name), and filters (all/Nemesis+/pinned/this zone/class).
- **Hate Meter:** 0-100 score with ranks from Stranger to Blood Nemesis. Scoring rules live in `Constants.lua`. The automatic score and your manual adjustment are stored separately.
- **Death attribution:** evidence-based detection of enemy players who were targeting you just before death, with explicit confidence levels. HIGH-confidence killers are recorded automatically as "likely". When the evidence is uncertain, a "Who killed you?" prompt appears. Unknown deaths are never attributed.
- **Zone rules:** battlegrounds, arenas, PvE instances and sanctuaries are excluded. Special PvP zones are optional.
- **Nearby alerts:** known enemies are matched when their nameplate appears or when you target them. Alerts have a per-enemy cooldown, a minimum rank and a pinned override, and use faction-themed banners.
- **Nameplate markers:** a small rank marker sits above known enemies' nameplates. It does not interfere with other nameplate addons.
- **Revenge:** `PARTY_KILL` killing blows by you or your pet on known enemies are recorded.
- **Encounter history:** a per-enemy log, capped by a setting (default 50 entries).
- **UI:** the ledger window, the detail panel with the hate bar, the settings window, an AddOns settings entry, a minimap button and an addon compartment entry.
- **Debug tools:** an event recorder, death snapshots, nameplate diagnostics, an API availability report, and synthetic test commands whose records are marked `[TEST]`, excluded from totals and removable with `/nemesis debug purge`. `/nemesis debug theme horde | alliance | auto` previews either faction's theme.
- **Armory link:** an ARMORY button in the detail panel shows a copyable link to the enemy's Forever Armory profile for your region. When the surname is unknown, it links to an Armory search instead.
- **Localization:** a key-fallback `ns.L` table in `Locale.lua`.

### Changed
- **Full names:** names now show as "First Last" everywhere. On Forever the surname arrives in the client's realm slot. `/nemesis add "First Last"` stores names the same way, so manual entries link up when the player appears.
- **Sorting:** the list defaults to **Most recent**, by latest activity.
- **Enemy list:** each row shows the enemy's level instead of their hate score, and the rank label is right-aligned. The hate bar in the detail panel spans the full panel width.
- **Minimap button:** left-click opens the ledger. Right-click adds your current target without opening any window. Settings are no longer on the button. The button icon is now the Nemesis Forever helmet instead of the faction logo and raid skull.
- **Manual hate:** Hate More and Cool Off are uncapped and can move a score across the full 0-100 range. Forgive resets the enemy's whole hate score to 0 and keeps death and revenge counts and history.
- **Hate bar:** the side skulls and the glow are removed. Rank shows through bar color, border tint, icon and text.
- **Alerts:** the death banner moves below Blizzard popups such as Release Spirit. "Who killed you?" opens in the screen center. Added `/nemesis testprompt`.
- **Settings:** removed the Open Ledger button and added manual-add tips.
- **Naming:** the visible name is now "Nemesis Forever".
- **Group kills:** "Who killed you?" now lets you pick several players, then Confirm. Each one gets the death credited, the history says "group of N", and a single banner announces them all. "Killed you" in the footer and minimap counts your deaths, so a gank adds 1.
- **Quest-log visual style:** the windows now use the retail metal frame (NineSlice, with a dark dialog border as fallback) over a dark body. Content sits on aged-parchment pages with a dark vignette, Morpheus ink headings and unshadowed dark-brown text. Headers, the footer and Encounter History use dark "Rewards"-style sections with tan text. Buttons, input boxes and close buttons are the game's own red templates. Faction identity comes from the crest, faction icon, section tint and divider lines.

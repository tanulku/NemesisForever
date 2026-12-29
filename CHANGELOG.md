# Changelog

## 1.0.6 - Hot-Path Allocation Cleanup & CI (2026-12-29)

### Optimized
- **Nameplates, Detection & UI (`UI/Nameplates.lua`, `Detection/Proximity.lua`, `Database.lua`, `Detection/DeathAttribution.lua`, `UI/Alerts.lua`, `UI/EnemyList.lua`):** Eliminated per-nameplate `pcall` closures, reused pre-read `GUID`/`name`/`realm` in `InfoFromUnit`, memoized `unit .. "target"` tokens and static sort comparators, switched alert/prompt tokens to monotonic integers, pruned expired `alertAt` entries on `ENTERING_WORLD`, and switched `EnemyList.lua` to `Rankings:AtLeast`.

### Tooling
- Added `.luacheckrc`, pure-Lua `tests/run.lua`, `.github/workflows/ci.yml`, and updated `.pkgmeta` ignores.

## 1.0.5 - Sighting Cascade, UI & Detection Optimizations (2026-12-29)

### Optimized
- **Sighting Cascade & Nameplates (`Database.lua`, `Rivalry/HateMeter.lua`, `UI/Nameplates.lua`):** Returned a change flag from `Ledger:UpdateInfo`, fired `LEDGER_CHANGED` in `RecordSighting` only when info or the sighting bonus actually changed, and cached rank/pin state on nameplate markers to skip redundant visual writes.
- **Main Window & Dropdowns (`UI/MainFrame.lua`, `UI/Theme.lua`, `Database.lua`):** Throttled search input to `0.2 s`, added a non-SavedVariables `derivedCache` and decorate-sort-undecorate in `Sorted()`, cached `FilterOptions()` and `Ledger:Totals()`, and updated dropdown display text without regenerating menus when options are unchanged.
- **Detection & Lookup (`Detection/DeathAttribution.lua`, `Detection/Proximity.lua`, `Database.lua`):** Checked readable GUID cache before `IsEnemyPlayer` in `DA:Observe`, tracked visible plate counts in O(1) via `plateKeyCounts`, and seeded `Ledger:FindByName` from `byName` with fallback for multi-word/realm queries.

## 1.0.4 - Cleanup, Sort/Command Fixes & Hygiene (2026-12-29)

### Fixed & Cleaned Up
- **Commands & Sorting (`Commands.lua`, `UI/MainFrame.lua`, `UI/EnemyList.lua`):** Added unquoted multi-word name support for `/nemesis add`, `remove`, `pin`, and `testdeath`; fixed duplicate checks against formatted display names; aligned header clicks and tooltips with each column's natural default sort order; and updated paused `/nemesis` tooltip notes.
- **Dead Code & Docs (`Core.lua`, `Constants.lua`, `Database.lua`, `Events.lua`, `Detection/Proximity.lua`, `UI/Theme.lua`, `KNOWN_LIMITATIONS.md`, `README.md`):** Removed unused helpers, constants, and the unused `FACTION_CHANGED` event, updated `Theme.lua` and `KNOWN_LIMITATIONS.md` war-helm/star notes, and synced `README.md`.
- **Repo Hygiene:** Normalized tracked file modes to `100644` and upgraded CI to `actions/checkout@v5`.

## 1.0.3 - Hardening, Alert Polish & Performance Caches (2026-12-29)

### Fixed & Optimized
- **Nameplate & Disabled Guards (`Detection/Proximity.lua`, `UI/Nameplates.lua`, `Events.lua`):** Added `IsForbidden()` checks before indexing plates, `IsEnabled()` guards in `Proximity:Rescan` and `Nameplates:Mark`, `plateKeys` wipe cleanup, and `ZONE_CHANGED_INDOORS` handling.
- **Alerts & Killer Prompt (`UI/Alerts.lua`):** Bounded alert text widths with wrapping disabled and clamped `NemesisForeverKillerPrompt` with `UISpecialFrames` Escape-to-close support.
- **Safety, Caches & UI (`Core.lua`, `Database.lua`, `Debug.lua`, `Detection/Revenge.lua`, `Detection/ZoneRules.lua`, `UI/EnemyDetails.lua`, `UI/Settings.lua`, `UI/Minimap.lua`):** Added `Revenge` pruning, duplicate `DebugTap` skip, nil-safe `EnemyDetails` reads, `Database` `INFO_FIELDS` reuse, `Core` `ClassColor` cache, `ZoneRules` `ns.Safe`, `HideUIPanel` combat guard, and `Minimap` `DragOnUpdate`/`OnHide` plus paused Right-click guard.

## 1.0.2 - Transparent war-helm icons (2026-12-28)

### Changed
- **Transparent hi-res war-helm icons (`Media/icon.tga`, `Media/minimap.tga`, `UI/Theme.lua`, `UI/Alerts.lua`, `UI/Minimap.lua`, `UI/MainFrame.lua`):** Upgraded `icon.tga` and `minimap.tga` to `128×128` smooth transparent cutouts of the Nemesis Forever war-helm, replaced Blizzard's native raid skull (`UI-RaidTargetingIcon_8`) with the war-helm across Nemesis+ enemy list rows, hate bar rank icons, nameplate markers, and center-screen alert banners (sized `26×26`), and enabled `TRILINEAR` texture filtering.

## 1.0.1 - Test alert fix (2026-12-25)

### Fixed
- **Test alert hate score:** changed the hardcoded test alert banner `hateScore` in `UI/Alerts.lua` from `91` to `90` so it aligns with the 5-point Hate Meter increment.

## 1.0.0 - Standalone relaunch (2026-12-24)

Synchronized with all Nemesis fixes and polish from Arsenal Forever v1.3.0, refreshed branding assets, and zero-conflict coexistence.

### Fixed
- **Nameplate secret-value error:** measured rank label widths on an off-plate `FontString` with caching so WoW Forever's secret nameplate geometry can no longer taint `GetStringWidth()` arithmetic. Added secret-safe guards in marker creation/anchoring/icon state and forbidden-plate plus `pcall` guards across `Unmark`, `RefreshActive`, and `HideAll`.
- **Alert & prompt layering:** raised both center-screen banners (`SetFrameLevel(100)`) and the "Who killed you?" prompt (`SetToplevel(true)`) to `FULLSCREEN_DIALOG` so they stay readable above other interface frames.
- **Test commands faction lookup:** updated `Alerts:Test()` and `/nemesis testprompt` to read the player's faction directly instead of depending on the removed theme faction getter.

### Added
- **Arsenal Forever coexistence:** if Arsenal Forever is loaded alongside standalone Nemesis Forever, Nemesis Forever prints a one-time reminder, pauses tracking, alerts, and nameplate markers, skips `/nemesis` and `/nf` registration so Arsenal owns them cleanly, and shows a paused notice in the ledger, settings window, and minimap tooltip. SavedVariables (`NemesisForeverDB`), frame names, font objects, popup keys, and nameplate marker keys remain completely isolated.
- **Clickable Enemy List headers & sorting:** added `Name`, `Class`, `Level`, and `Hate` column headers with crisp 5×3 sort arrows, crimson active underlines, hover tooltips, `Class` and `Level` sort options (unknown values sorted last), a wider `34 px` `Level` column, and dynamic proportional scrollbars for both the Enemy List and Encounter History.

### Changed
- **Unified visual theme:** replaced the Alliance/Horde palette split with the unified dark-crimson, antique-gold, and aged-parchment theme (title `NEMESIS LEDGER`). Removed `/nemesis debug theme` and cleared any leftover `themeOverride` setting on load.
- **Branding assets:** installed finalized war-helm textures as `Media/icon.tga` and `Media/minimap.tga` (replacing `Media/helmet.tga`), updated `IconTexture` in `NemesisForever.toc` to the bundled icon, removed the inline skull icon from the addon title, and switched the minimap button backdrop to neutral dark charcoal.
- **Header minimap toggle:** moved the **Minimap button** checkbox into the top-right header of both the ledger and settings windows (matching Arsenal Forever and Range Forever), with both windows staying synced when toggled.
- **Event & runtime performance:** moved addon lifecycle onto a dedicated frame so gameplay events only register while active, registered the debug watcher frame's events only while debug mode is enabled (`Debug:SetActive`), cached zone trackability with a 10-second `observed[guid]` fast-path in death attribution, and added `Ledger:HasPotentialMatch` plus an empty-ledger fast-exit in proximity matching.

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

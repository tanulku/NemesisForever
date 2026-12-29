# Nemesis Forever

A world-PvP rivalry ledger for WoW Forever. It remembers the enemy players who kill you outside battlegrounds, rates each rivalry on a 0-100 Hate Meter, and warns you when the game shows you one of them again.

## Install
Install it with the CurseForge app, or download the zip and extract the `NemesisForever` folder into `World of Warcraft/_forever_/Interface/AddOns/`. Then restart the game or type `/reload`.

For development, symlink this repository folder into the same `AddOns` folder instead.

## Using with Arsenal Forever
Nemesis Forever uses its own folder, SavedVariables (`NemesisForeverDB`), frame names, font objects, popup dialogs, and nameplate marker keys so it never conflicts with **Arsenal Forever**. If both addons are enabled at the same time, standalone Nemesis Forever prints a one-time reminder, skips `/nemesis` and `/nf` registration, and pauses tracking, alerts, and nameplate markers so nothing is duplicated — your saved ledger remains viewable until you disable standalone Nemesis Forever.

## Commands (`/nemesis` or `/nf`)
Minimap button: left-click opens the ledger, right-click adds your current enemy target.

| Command | Effect |
|---|---|
| `/nemesis` | Toggle the ledger |
| `/nemesis show` / `hide` / `list` / `settings` | Window, chat list, settings |
| `/nemesis nearby` | Known enemies the game is currently showing you |
| `/nemesis target` | Add or show your current enemy target |
| `/nemesis add <Name-Realm>` | Manual add (supports spaces with or without quotes) |
| `/nemesis remove <name>` / `note <name> <text>` / `pin <name>` | Manage entries |
| `/nemesis debug on\|off\|events\|plates\|api\|deaths\|last\|purge` | Debug tools |
| `/nemesis testalert` / `testprompt` / `testdeath <name>` / `testhate <name> <score>` | Synthetic tests, marked `[TEST]` |

## Code layout
- `Core.lua`, `Locale.lua`, `Constants.lua`, `Events.lua`, `Database.lua`, `Debug.lua`: foundation, balancing constants, lifecycle/coexistence gating, SavedVariables, and the Ledger API.
- `Rivalry/`: ranks, Hate Meter scoring, and encounter history.
- `Detection/`: zone rules, zone-cached death attribution, fast-path proximity matching, and revenge. Forever API quirks are isolated here.
- `UI/`: the unified dark-crimson, gold, and parchment theme engine and views. Views only use semantic theme tokens.
- `Media/`: bundled `128×128` transparent war-helm `icon.tga` and `minimap.tga` textures (also used for Nemesis+ rank and alert icons).

See [KNOWN_LIMITATIONS.md](KNOWN_LIMITATIONS.md) for Forever API constraints and [CHANGELOG.md](CHANGELOG.md) for changes.

## Releasing
Releases are built and uploaded to CurseForge by [BigWigs' packager](https://github.com/BigWigsMods/packager) (`.github/workflows/release.yml`) whenever a `v*` tag is pushed. A tag containing `alpha` or `beta` publishes that release type; a tag like `v1.0.0` publishes a release. The tag also replaces `@project-version@` in the `.toc`.

## License & Support
- **License:** [MIT](LICENSE)
- **Source:** [https://github.com/tanulku/NemesisForever](https://github.com/tanulku/NemesisForever)
- **Support:** [Buy me a coffee on Ko-fi](https://ko-fi.com/tanulku)

## In-game checks
1. **Theme & icons:** `/nemesis` shows the unified dark-crimson, gold, and parchment **NEMESIS LEDGER** window with the war-helm emblem, and the addon list/minimap button display the war-helm icon.
2. **Sorting & scrolling:** click the **Name**, **Class**, **Level**, and **Hate** column headers to sort ascending/descending and verify the Sort dropdown stays in sync. Long lists and encounter histories show proportional scrollbars.
3. **Persistence:** target an enemy player and run `/nemesis target`, then `/reload`. The entry is unchanged.
4. **Hate Meter:** `/nemesis testhate Dummy 85` shows NEMESIS. `/nemesis testhate Dummy 100` shows BLOOD NEMESIS. `/nemesis debug purge` removes the test records.
5. **Alerts & nameplates:** `/nemesis testalert` shows the banner above normal frames. A known enemy's nameplate shows its marker without secret-value arithmetic errors and alerts once per cooldown.
6. **Death attribution:** with `/nemesis debug on`, die in the open world, then check `/nemesis debug last` and `/nemesis debug deaths`.

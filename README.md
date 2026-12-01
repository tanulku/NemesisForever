# Nemesis Forever

A world-PvP rivalry ledger for WoW Forever. It remembers the enemy players who kill you outside battlegrounds, rates each rivalry on a 0-100 Hate Meter, and warns you when the game shows you one of them again.

## Install
Install it with the CurseForge app, or download the zip and extract the `NemesisForever` folder into `World of Warcraft/_forever_/Interface/AddOns/`. Then restart the game or type `/reload`.

For development, symlink this repository folder into the same `AddOns` folder instead.

## Commands (`/nemesis` or `/nf`)
Minimap button: left-click opens the ledger, right-click adds your current enemy target.

| Command | Effect |
|---|---|
| `/nemesis` | Toggle the ledger |
| `/nemesis show` / `hide` / `list` / `settings` | Window, chat list, settings |
| `/nemesis nearby` | Known enemies the game is currently showing you |
| `/nemesis target` | Add or show your current enemy target |
| `/nemesis add <Name-Realm>` | Manual add (quote names with spaces) |
| `/nemesis remove <name>` / `note <name> <text>` / `pin <name>` | Manage entries |
| `/nemesis debug on\|off\|events\|plates\|api\|deaths\|last\|purge` | Debug tools |
| `/nemesis debug theme horde\|alliance\|auto` | Preview a faction theme (reloads the UI) |
| `/nemesis testalert` / `testprompt` / `testdeath <name>` / `testhate <name> <score>` | Synthetic tests, marked `[TEST]` |

## Code layout
- `Core.lua`, `Locale.lua`, `Constants.lua`, `Events.lua`, `Database.lua`, `Debug.lua`: foundation, balancing constants, SavedVariables and the Ledger API.
- `Rivalry/`: ranks, Hate Meter scoring and encounter history.
- `Detection/`: zone rules, death attribution, proximity and revenge. Forever API quirks are isolated here.
- `UI/`: the theme engine and the views. Views only use semantic theme tokens.

See [KNOWN_LIMITATIONS.md](KNOWN_LIMITATIONS.md) for Forever API constraints and [CHANGELOG.md](CHANGELOG.md) for changes.

## Releasing
Releases are built and uploaded to CurseForge by [BigWigs' packager](https://github.com/BigWigsMods/packager) (`.github/workflows/release.yml`) whenever a `v*` tag is pushed. A tag containing `alpha` or `beta` (for example `v0.1.0-beta`) publishes that release type. The tag also replaces `@project-version@` in the `.toc`.

## License
[MIT](LICENSE)

## In-game checks
1. **Theme:** on an Alliance character, `/nemesis` shows the blue and gold "ALLIANCE NEMESIS LEDGER". On a Horde character it shows the red and iron "HORDE NEMESIS LEDGER". To preview the other faction's theme, run `/nemesis debug theme horde` or `/nemesis debug theme alliance` (the UI reloads). `/nemesis debug theme auto` goes back to your character's faction.
2. **Persistence:** target an enemy player and run `/nemesis target`, then `/reload`. The entry is unchanged.
3. **Hate Meter:** `/nemesis testhate Dummy 85` shows NEMESIS. `/nemesis testhate Dummy 100` shows BLOOD NEMESIS. `/nemesis debug purge` removes the test records.
4. **Alerts:** `/nemesis testalert` shows the banner. A known enemy's nameplate alerts once, and does not alert again if the plate reappears within the cooldown.
5. **Death attribution:** with `/nemesis debug on`, die in the open world, then check `/nemesis debug last` and `/nemesis debug deaths`.

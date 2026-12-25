# Known limitations

These are discoveries and assumptions about the WoW Forever client (1.60.1, Interface 16001). Forever ships the retail (Midnight-era) addon API, so its combat restrictions and secret values apply. Entries marked *unverified* still need confirming in game.

## Killer attribution
- `COMBAT_LOG_EVENT_UNFILTERED` is not available to addons on Midnight-era clients. Registering it can trigger `ADDON_ACTION_BLOCKED`, so Nemesis Forever never registers it.
- `C_DeathRecap.GetRecapEvents` is protected for addon code and is not called. `/nemesis debug api` only reports whether it exists.
- Attribution uses only what the client shows: enemy players on nameplates, target, focus or mouseover, and whether they were targeting you (`UnitIsUnit(unit.."target", "player")`) within 10 seconds of death.
  - If exactly one enemy was targeting you and no other enemy was involved, confidence is **HIGH**. That enemy is recorded automatically and labelled "likely".
  - If several enemies were targeting you, or the only evidence is an enemy who was your own target, confidence is **UNCERTAIN** and a "Who killed you?" prompt appears.
  - With no enemy-player evidence, confidence is **UNKNOWN** and nothing is recorded.
- An NPC or environmental death while a single enemy player happens to be targeting you can still be recorded as a likely kill. Turn off "Auto-record likely killers" if you prefer to be asked every time.
- An enemy who kills you without a visible nameplate (for example a stealthed rogue whose plate never appeared, or nameplates switched off) cannot be attributed.
- Unit identity and target information may become secret in restricted contexts. Attribution then degrades to UNKNOWN rather than guessing.

## Revenge
- Revenge relies on `PARTY_KILL(attackerGUID, targetGUID)`. The event is marked *SecretWhenUnitIdentityRestricted*, so kills in restricted contexts are not recorded. *Unverified in open world.*
- Only killing blows by you or your pet count. Assists do not.

## Identity
- Realm names can be blank on Forever, and the realm slot of `UnitName`/`UnitFullName` may contain the character's surname. Records are therefore keyed by player GUID.
- A manually added enemy has no GUID until the game shows that player. It links to the first enemy player seen with the same name, but only when exactly one unlinked record has that name. If you typed a realm, the observed realm must match it.

## Nearby detection
- "Nearby" means the client created a nameplate for the enemy, or you targeted them. No distance or position is estimated.
- Nameplate detection needs enemy nameplates to be enabled (`V` key or interface options). Forever nameplates reportedly stop at about 45 yards.
- Nameplates are forbidden inside instances, so markers are skipped there.

## Nameplate markers
- The marker sits above the plate frame. With heavily customized nameplate addons the position may need adjusting.
- The marker is not mouse-enabled, so there is no hover tooltip. This keeps it from stealing clicks from the plate.

## Theme
- The addon uses a unified dark-crimson, antique-gold, and aged-parchment theme with bundled war-helm textures (`Media/icon.tga` and `Media/minimap.tga`). UI accents otherwise use native client textures (raid target skull, combat swords, rock background). A missing native texture shows as an empty area but does not cause errors.
- The window frame uses the `ButtonFrameTemplateNoPortrait` NineSlice layout when the client has it, and otherwise falls back to a dark dialog border.
- Parchment uses a native atlas only if `C_Texture.GetAtlasInfo` confirms it exists. Otherwise it is drawn as a parchment colour with darkened edges. `/nemesis debug api` reports which one is in use.

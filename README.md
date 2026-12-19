<p align="center">
  <img src="docs/images/etech-banner.png" alt="E-Tech: revert AAI recipe changes back to vanilla" width="420">
</p>

# E-Tech

[![lint](https://github.com/restjack/E-Tech/actions/workflows/luacheck.yml/badge.svg)](https://github.com/restjack/E-Tech/actions/workflows/luacheck.yml)
[![Mod portal](https://img.shields.io/badge/mod%20portal-E--Tech-orange)](https://mods.factorio.com/mod/E-Tech)
[![Release](https://img.shields.io/github/v/release/restjack/E-Tech)](https://github.com/restjack/E-Tech/releases/latest)

**Like [AAI Industry](https://mods.factorio.com/mod/aai-industry)'s new machines, but not its recipe rewrites?**

E-Tech is a Factorio 2.1 mod that restores **vanilla recipes** while keeping **everything AAI adds**. It has grown
into a box of quality-of-life features too, several of them revivals of good mods that stopped being updated.

Nearly everything is **on by default**: a toggle you never found is a feature you never got, and turning one off is a
single switch. Leaving it all on is safe:

- Every revived mod switches itself off if you still have the original installed.
- Anything that needs Space Age, Factorissimo or Jetpack does nothing without it.
- Four features stay off by default, listed [below](#off-by-default).

It is also a learning project, with the history and design notes left in the open. If any of it helps you build your
own mod, copy it, fork it, strip it for parts. It is public domain.

**Contents:** [Install](#install) · [Recipe restore](#recipe-restore) · [Factorissimo 3](#factorissimo-3-add-ons) ·
[Teleporters](#teleporter-pads) · [Resource markers](#resource-map-markers) · [More features](#more-features) ·
[Commands](#commands) · [Bugs](#reporting-a-bug) · [Building](#building-and-contributing) · [Credits](#credits) ·
[License](#license)

## Install

- **Mod portal (easiest):** search for *E-Tech* in the game's mod manager, or download from
  [mods.factorio.com/mod/E-Tech](https://mods.factorio.com/mod/E-Tech).
- **GitHub:** download `E-Tech_<version>.zip` from [Releases](https://github.com/restjack/E-Tech/releases) and put it,
  still zipped, in your Factorio `mods` folder. Each release is tagged `vX.Y.Z`, the same as the mod version.

| Mod | Needed? |
|---|---|
| Factorio | **2.1** |
| [AAI Industry](https://mods.factorio.com/mod/aai-industry) | Optional. The recipe restore only does something with it |
| Krastorio 2 / K2 Spaced Out | Optional. Recipes restore to K2's values instead of vanilla |
| Space Age | Optional. Turns on the [Space Age extras](#space-age-extras) |
| [Factorissimo 3](https://mods.factorio.com/mod/factorissimo-2-notnotmelon) | Optional. Turns on Mk4, factory logistics and the roboport fix |
| [Jetpack](https://mods.factorio.com/mod/jetpack) | Optional. Turns on the fuel HUD |

Settings are under **Settings > Mod settings**; the **Startup** tab needs a restart. Factorio only applies a default
the first time it sees a setting, so existing saves keep exactly what they had.

## Recipe restore

The core feature. Always on, no setting.

- **45+ vanilla recipes restored**: belts, inserters, drills, furnaces, assemblers, steam power, engine units,
  concrete, oil processing, labs, science packs, poles, roboport, radar, turrets, armor, vehicles and more.
- **Science packs are hand-craftable again.** AAI makes them assembler-only.
- **All AAI content stays**: burner machines, industrial furnace, area mining drill, fuel processor, wall and gate
  tiers, motors, glass, sand. Their own recipes are untouched.
- **Tech tree untouched.** Progression stays AAI's; only the ingredients go vanilla.

**Krastorio 2 aware.** With K2 (or K2 Spaced Out), recipes restore to *K2's* values, not raw vanilla: the exact state a
K2 game had before AAI was added. AAI's redundant duplicates (single-cylinder engine, wooden circuit) are hidden.

**It never fights another overhaul.** Every restore is fingerprint-guarded: a recipe is only touched if it still
matches AAI's version or contains an AAI-only item. If another mod already rewrote it, E-Tech leaves it alone. Every
decision is logged: search `factorio-current.log` for `[E-Tech]`.

## Factorissimo 3 add-ons

All on by default. Each needs [Factorissimo 3](https://mods.factorio.com/mod/factorissimo-2-notnotmelon) and does
nothing without it.

### Factory building Mk4

<p align="center">
  <img src="docs/images/mk4-hero.png" alt="A Factory building Mk3 and a Mk4 side by side: same footprint, one brown marked 03, one steel blue marked 04" width="640">
</p>

A fourth tier: **120x120 of interior behind an exterior that is still 16x16**, with the Mk3's 32 connection ports in
the same positions. A Mk4 drops straight into a slot you already built for a Mk3.

- Painted steel blue with "04" on the front, teal interior walls, its own map colour.
- Quality unlocks the same extra ports at the same levels: 46 at legendary.
- Works on space platforms too, as Space factory Mk4.

Worth knowing before you build one:

- **The ports did not grow with the floor.** 450 floor tiles per connection, against a Mk3's 112. Plan more internal
  bussing per port.
- **120x120 is the ceiling**: the largest interior Factorissimo can generate.
- **Turning the setting off later removes the buildings.** The interiors stay, but the building is the only way in.

<table>
  <tr>
    <td><img src="docs/images/mk4-exterior.png" alt="Mk4 exterior close-up, steel blue with 04 painted on the front"></td>
    <td><img src="docs/images/mk4-interior.png" alt="Inside a Mk4: a 120x120 floor with teal walls and the tier logo"></td>
  </tr>
  <tr>
    <td align="center">Mk4 outside</td>
    <td align="center">Mk4 inside: 120x120</td>
  </tr>
</table>

### Factory logistics: outlet, inlet and sensor

<p align="center">
  <img src="docs/images/factory-outlet.png" alt="The factory outlet panel: everything held inside the factories, with per-item totals and pull settings" width="720">
</p>

Robots can't fly in or out of factory buildings. These bridge the wall by teleporting items across.

- **Factory outlet**: offers everything made inside your factories to the outside logistic network. It fetches only
  what the network wants: requester and buffer chests, player and spidertron requests, **and construction ghosts**
  (module requests too), so blueprints build straight from factory stock.
- **Factory inlet**: the reverse. Fill it and it distributes into the requester and buffer chests inside.
- **Factory sensor**: interior stock as circuit signals; can also read what the interiors are short of.
- **Fluid outlet, inlet and sensor**: the same three for fluids.

The outlet panel shows everything inside your factories: search, per-factory breakdowns and naming, map pins,
shift-click a stack, item filters with quality matching, circuit control, a minimum quality to pull out (for upcycling
loops), and enter any factory straight from the list. **Per-factory export filters** decide what may leave each
factory, and **loop guards** stop an inlet and outlet passing the same items round in a circle.

Built for big bases: ghost demand is tracked by events, not by rescanning the map.

### Robots can finally charge inside factories

<img src="docs/images/factory-roboport.png" alt="The interior roboport with 30 robot slots and 30 material slots" width="240" align="right">

Factorissimo runs the interior roboport on a *void* energy source, and robot charging is paid out of a roboport's
stored energy. A void source stores none, so that roboport can never charge a robot: not slowly, never.

E-Tech gives it a real electric source, plus:

- Whole-floor logistics coverage, instead of the stock radius of 2.
- Slots for logistic robots and repair packs.
- A proper charging pad count and rate.
- Every value is a startup setting.

Charging then costs grid power like any roboport, roughly 1-2 MW per busy factory. Krastorio 2's logistic-mode and
construction-mode roboport variants are patched too.

<br clear="right">

## Teleporter pads

<p align="center">
  <img src="docs/images/teleporter-remote.png" alt="The teleporter remote: starred and named pads across Nauvis, Gleba, Vulcanus and space platforms" width="720">
</p>

Buildable teleporters, unlocked with chemical science. Walk onto a pad and pick a destination from a map list. A
revival of [Teleporters](https://mods.factorio.com/mod/Teleporters) by Klonan, updated for 2.1 and extended:

- Pads hold a 200 MJ buffer, and teleporting drains the **destination** pad. Map setting; 0 = free, like the original.
- Cross-surface teleporting, with a surface filter and custom surface display names.
- Wireless-remote toolbar shortcut, plus a free return jump with a live camera preview.
- Star pads, rename them, sort by recent, A-Z or nearest. Home pad with a recall hotkey, express pads.
- **Groups**: by surface, one flat list, or **your own custom groups** that can mix pads from any planet (0.33.0).
- Your team's online players at the top of the list, unpowered-pad map alerts, a teleport sound with volume setting.

<p align="center">
  <img src="docs/images/teleporter-groups.png" alt="Group: custom, with a custom group section above the Nauvis section" width="560">
</p>

**Coming from the original mod?** Run `/etech-migrate-teleporters` with both installed. Placed pads keep their names;
items and research carry over. Then remove the original.

## Resource map markers

<p align="center">
  <img src="docs/images/resource-markers.png" alt="Ore patches auto-tagged on the map with icons and totals" width="720">
</p>

Auto-tags every resource patch: one marker per patch, with the resource icon and total amount. Oil shows the well
count and average yield. Markers update as you chart and mine, and respect any you delete. Written from scratch for
2.1.

## More features

**Edit map settings in game.** A toolbar shortcut opens an editor for pollution, evolution, expansion,
peaceful/no-enemies, spoilage rate and per-surface map gen. Applying needs admin.

**Void chest and void pipe.** A cheap void chest destroys any item put in it; a void pipe destroys any fluid. A second
toggle adds a **filtered void chest** that destroys only the items you pick.

**Quality of life**

- **Copy modules with machine settings**: shift-click paste moves modules from your inventory, old ones handed back,
  with a bot request for anything missing.
- **Quality adds module slots to all machines** (needs Quality), modded machines included.
- **All modules in beacons**: every beacon accepts every module type. Beacon strength unchanged.
- **Pick up and re-place the crashed ship.**
- **Vanilla engine unit names and icons**: undoes AAI's "Multi-cylinder engine" reskin.
- **Jetpack fuel HUD** (needs Jetpack): fuel, burn bar and estimated flight time left.
- **Stack sizes** for nuclear fuel and artillery shells: 1 = vanilla, up to 1000.

### Space Age extras

Each does nothing without Space Age.

- **Uranium bacteria on Gleba**: jelly has a 1% chance of uranium bacteria, which spoils into uranium ore.
- **Colorful biochamber**: recolours each biochamber by recipe, so you can see what it makes.
- **FPS-friendly thrusters**: no animated exhaust plumes, the big FPS drain on large platforms.
- **Pass-through fusion generators**: plasma connections on all four sides.
- **Quality in asteroid crushing and reprocessing.**
- **Agricultural science pack spoils**: on = vanilla. Turn off to stop it spoiling.

### Off by default

- **Total productivity**: productivity modules on recipes the game normally forbids. A real balance change, so off.
- **Restore nuclear fuel crafting** under Krastorio 2, which hides it on purpose.
- **Teleport-to-player shortcut**: experimental, multiplayer.
- **Verbose recipe-restore logging**: a diagnostic, and noisy.

### Compatibility

**Legacy Cerys fix, always on.** Cerys below 4.24.5 redefined Krastorio 2's nitric acid below the temperature K2's
recipes need. E-Tech restores K2's definition when it sees that; with Cerys 4.24.5+ the fix stays dormant.

## Commands

- `/etech-migrate-teleporters`: move pads, items and research over from the original *Teleporters* mod.
- `/etech-markers-rebuild`: rescan every resource patch and redo the map markers.
- `/etech-markers-clean-legacy`: remove markers left by older versions.

## Reporting a bug

Use the [issue forms](https://github.com/restjack/E-Tech/issues/new/choose) or the
[mod portal discussion](https://mods.factorio.com/mod/E-Tech/discussion). Please give the E-Tech and Factorio
versions, your mod list, the steps, and `factorio-current.log` (`factorio-previous.log` after a crash). Try the latest
release first: it may be fixed already. Something that can break a server or reach another player's things: report it
privately, see [SECURITY.md](SECURITY.md).

Every version and what each fix actually fixed: [E-Tech/changelog.txt](E-Tech/changelog.txt) (the in-game mod manager
shows the same file).

## Building and contributing

- `powershell -File E-Tech\build.ps1` zips the mod into your Factorio `mods` folder.
- `powershell -File tools\verify.ps1` runs the lints, a data dump and a headless runtime test;
  `tools\verify-matrix.ps1` loads the mod under six mod combinations.
- Pull requests, ideas and the rules: [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

| Path | What it is |
|---|---|
| [`E-Tech/`](E-Tech/) | The mod itself: this folder is what gets zipped and shipped |
| [`E-Tech/README.md`](E-Tech/README.md) | Every feature and setting in detail |
| [`E-Tech/AAI-CHANGE-INVENTORY.md`](E-Tech/AAI-CHANGE-INVENTORY.md) | Audit of everything AAI Industry changes, by how hard it is to revert |
| [`absorbed-mods/`](absorbed-mods/) | Original zips of abandoned mods merged into E-Tech, kept for reference and the licence paper trail |
| [`tools/`](tools/) | Build checks, kept outside `E-Tech/` because the mod portal rejects zips that contain scripts |
| [`docs/`](docs/) | [Portal page source](docs/PORTAL-PAGE.md), [portal FAQ](docs/PORTAL-FAQ.md), images |

**Useful reading if you're here to learn:** [`data-final-fixes.lua`](E-Tech/data-final-fixes.lua) (recipe patching
with fingerprint guards), [`control.lua`](E-Tech/control.lua) (runtime events and GUI),
[`teleporters/control.lua`](E-Tech/teleporters/control.lua) (a large GUI rebuilt from storage).

## Credits

All credit for the original ideas and code of the revived mods goes to their authors:
[Teleporters](https://mods.factorio.com/mod/Teleporters) by Klonan,
[Total Productivity](https://mods.factorio.com/mod/Productivity) by AivanF,
[Puppy's Jetpack UI](https://mods.factorio.com/mod/puppy-jetpack-ui) by Puppy,
[Simple Gleba Uranium](https://mods.factorio.com/mod/simple-gleba-uranium) by cindersash,
[Easy Void](https://mods.factorio.com/mod/easyvoid) by zoryn,
[Edit Map Settings](https://mods.factorio.com/mod/EditMapSettings) by Morsk,
[FPS Friendly Thrusters](https://mods.factorio.com/mod/FPS_Friendly_Thrusters) by RockPaperKatana,
[pass-through-fusion-generator](https://mods.factorio.com/mod/pass-through-fusion-generator) by daahl,
[Colorful Biochamber](https://mods.factorio.com/mod/colorful_biochamber) by meifray,
[Copy Paste Modules](https://mods.factorio.com/mod/CopyPasteModules) by kajacx and
[factorissimo-roboport-buff](https://mods.factorio.com/mod/factorissimo-roboport-buff) by RandomBruh.
QualityEffectsFixed was reimplemented from scratch, no code reused. Resource markers were inspired by
[Resource Map Label Marker](https://mods.factorio.com/mod/resourceMarker) and rewritten from scratch.

Made by restjack.

## License

**Public domain** ([LICENSE.md](LICENSE.md), shipped in the mod as [LICENSE.txt](E-Tech/LICENSE.txt)): copy, modify,
redistribute, fork, sell, no attribution required, no warranty. Ported code keeps its original license (LGPLv3, MIT
or Unlicense): the texts and what was changed are in [LICENSE-third-party.txt](E-Tech/LICENSE-third-party.txt).

# E-Tech

[![lint](https://github.com/restjack/E-Tech/actions/workflows/luacheck.yml/badge.svg)](https://github.com/restjack/E-Tech/actions/workflows/luacheck.yml)
[![Mod portal](https://img.shields.io/badge/mod%20portal-E--Tech-orange)](https://mods.factorio.com/mod/E-Tech)
[![Release](https://img.shields.io/github/v/release/restjack/E-Tech)](https://github.com/restjack/E-Tech/releases/latest)

**A Factorio 2.1 mod that puts vanilla recipes back while keeping everything [AAI Industry](https://mods.factorio.com/mod/aai-industry)
adds**, plus a box of optional features: a fourth Factorissimo factory tier, factory logistics, teleporter pads,
resource map markers, void chests and more. Several are revivals of good mods that stopped being updated.

It is also a learning project: the history and design notes are left in the open on purpose. If any of it helps you
build your own mod, copy it, fork it, strip it for parts. It is public domain.

<table>
  <tr>
    <td><img src="docs/images/mk4-hero.png" alt="A Factory building Mk3 and Mk4 side by side"></td>
    <td><img src="docs/images/teleporter-groups.png" alt="Teleporter remote with a custom group above the Nauvis section"></td>
  </tr>
  <tr>
    <td align="center"><b>Factory building Mk4</b>: 120x120 inside, 16x16 outside</td>
    <td align="center"><b>Teleporter pads</b>: named, starred, grouped, across planets</td>
  </tr>
  <tr>
    <td><img src="docs/images/factory-outlet.png" alt="Factory outlet panel listing stock inside the factories"></td>
    <td><img src="docs/images/resource-markers.png" alt="Ore patches tagged on the map with totals"></td>
  </tr>
  <tr>
    <td align="center"><b>Factory outlet</b>: factory stock on your logistic network</td>
    <td align="center"><b>Resource markers</b>: every ore patch tagged with its total</td>
  </tr>
</table>

## Requirements

| Mod | Needed? |
|---|---|
| Factorio | **2.1** |
| [AAI Industry](https://mods.factorio.com/mod/aai-industry) | Optional. The recipe restore only does something with it |
| Krastorio 2 / K2 Spaced Out | Optional. Recipes restore to K2's values instead of vanilla |
| Space Age | Optional. Turns on the Space Age extras |
| [Factorissimo 3](https://mods.factorio.com/mod/factorissimo-2-notnotmelon) | Optional. Turns on Mk4, factory logistics and the roboport fix |
| [Jetpack](https://mods.factorio.com/mod/jetpack) | Optional. Turns on the fuel HUD |

Anything that needs a mod you don't have simply does nothing. Every revived mod switches itself off if you still have
the original installed.

## Install

- **Mod portal (easiest):** search for *E-Tech* in the game's mod manager, or download from
  [mods.factorio.com/mod/E-Tech](https://mods.factorio.com/mod/E-Tech).
- **GitHub:** download `E-Tech_<version>.zip` from [Releases](https://github.com/restjack/E-Tech/releases) and put it,
  still zipped, in your Factorio `mods` folder. Each release is tagged `vX.Y.Z`, the same as the mod version.

Settings are under **Settings > Mod settings**. Nearly every feature is on by default and is one switch away from off;
the **Startup** tab needs a game restart. Existing saves keep the settings they had.

## Features

One line each. The full list with every setting: [E-Tech/README.md](E-Tech/README.md). The portal page:
[docs/PORTAL-PAGE.md](docs/PORTAL-PAGE.md).

**Recipes**

- **45+ vanilla recipes restored** over AAI Industry's rewrites: belts, inserters, drills, furnaces, science packs and
  more. Science packs are hand-craftable again. AAI's machines and tech tree stay.
- **Krastorio 2 aware**: restores to K2's values when K2 is installed.
- **Never fights another overhaul**: a recipe is only touched if it still matches AAI's version. Every decision is
  logged (search `factorio-current.log` for `[E-Tech]`).

**Factorissimo 3**

- **Factory building Mk4**: a 120x120 interior behind the same 16x16 exterior and ports as a Mk3.
- **Factory outlet, inlet and sensor** (items and fluids): move items between factory interiors and your logistic
  network, including construction ghosts; per-factory export filters.
- **Robots charge inside factories**: the interior roboport gets real power, whole-floor coverage and charging pads.

**Teleporters** (revival of Klonan's *Teleporters*)

- Pads with a map-preview destination list, cross-surface jumps, energy cost, wireless remote, return slot.
- Star, rename, sort and **group** pads: by surface, flat, or your own custom groups (0.33.0).
- Home pad with a recall hotkey, express pads, team players in the list, unpowered-pad alerts.

**Quality of life**

- **Resource map markers**: every ore patch tagged with its icon and total.
- **Edit map settings in game**: pollution, evolution, expansion, spoilage and map gen (admin only).
- **Void chest, filtered void chest and void pipe.**
- **Copy modules with machine settings**, **quality adds module slots**, **all modules in beacons**.
- **Pick up the crashed ship**, **Jetpack fuel HUD**, nuclear fuel and artillery shell **stack sizes**.

**Space Age extras**

- Uranium bacteria on Gleba, colorful biochambers, FPS-friendly thrusters, pass-through fusion generators, quality in
  asteroid crushing, optional agricultural science spoilage.

**Off by default**

- Total productivity, restoring K2's hidden nuclear fuel, the experimental teleport-to-player shortcut, verbose
  logging.

## Commands

- `/etech-migrate-teleporters`: run once with both E-Tech and the original *Teleporters* installed. Pads keep their
  names; items and research carry over. Then remove the original.
- `/etech-markers-rebuild`: rescan every resource patch and redo the map markers.
- `/etech-markers-clean-legacy`: remove markers left by older versions.

## Reporting a bug

Use the [issue forms](https://github.com/restjack/E-Tech/issues/new/choose) or the
[mod portal discussion](https://mods.factorio.com/mod/E-Tech/discussion). Please give the E-Tech and Factorio
versions, your mod list, the steps, and `factorio-current.log` (`factorio-previous.log` after a crash). Try the latest
release first: it may be fixed already. Something that can break a server or reach another player's things: report it
privately, see [SECURITY.md](SECURITY.md).

## Changelog

Every version and what each fix actually fixed: [E-Tech/changelog.txt](E-Tech/changelog.txt). The in-game mod
manager shows the same file, and the [GitHub releases](https://github.com/restjack/E-Tech/releases) have the notes.

## Building and contributing

- `powershell -File E-Tech\build.ps1` zips the mod into your Factorio `mods` folder.
- `powershell -File tools\verify.ps1` runs the lints, a data dump and a headless runtime test;
  `tools\verify-matrix.ps1` loads the mod under six mod combinations.
- Pull requests, ideas and the rules: [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

### Repo layout

| Path | What it is |
|---|---|
| [`E-Tech/`](E-Tech/) | The mod itself: this folder is what gets zipped and shipped |
| [`E-Tech/AAI-CHANGE-INVENTORY.md`](E-Tech/AAI-CHANGE-INVENTORY.md) | Audit of everything AAI Industry changes, by how hard it is to revert |
| [`absorbed-mods/`](absorbed-mods/) | Original zips of abandoned mods merged into E-Tech, kept for reference and the licence paper trail |
| [`tools/`](tools/) | Build checks, kept outside `E-Tech/` because the mod portal rejects zips that contain scripts |
| [`docs/`](docs/) | [Portal page source](docs/PORTAL-PAGE.md), [portal FAQ](docs/PORTAL-FAQ.md), images; [`docs/archive/`](docs/archive/) holds older docs |

Release zips are not tracked; they are on the [mod portal](https://mods.factorio.com/mod/E-Tech) and in
[Releases](https://github.com/restjack/E-Tech/releases).

### Useful reading if you're here to learn

- [`E-Tech/data-final-fixes.lua`](E-Tech/data-final-fixes.lua): data-stage recipe patching with fingerprint guards
- [`E-Tech/control.lua`](E-Tech/control.lua): control-stage (runtime) code: events and GUI
- [`E-Tech/teleporters/control.lua`](E-Tech/teleporters/control.lua): a large GUI built and rebuilt from storage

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
Resource markers were inspired by [Resource Map Label Marker](https://mods.factorio.com/mod/resourceMarker) and
rewritten from scratch.

Made by restjack.

## License

**Public domain** ([LICENSE.md](LICENSE.md), shipped in the mod as [LICENSE.txt](E-Tech/LICENSE.txt)): copy, modify,
redistribute, fork, sell, no attribution required, no warranty. Ported code keeps its original license (LGPLv3, MIT
or Unlicense): the texts and what was changed are in [LICENSE-third-party.txt](E-Tech/LICENSE-third-party.txt).

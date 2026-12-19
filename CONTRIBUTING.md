# Contributing to E-Tech

Thanks for helping. E-Tech is a one-owner project, so every change goes through the owner's review.

## Bugs and ideas

- Use the issue forms ([new issue](https://github.com/restjack/E-Tech/issues/new/choose)) or the
  [mod portal discussion page](https://mods.factorio.com/mod/E-Tech/discussion). Both are read.
- Check the [changelog](E-Tech/changelog.txt) and the [FAQ](docs/PORTAL-FAQ.md) first: the answer, or a fix, may
  already be there.
- A way to crash a multiplayer server on purpose, or to reach another force's things, is not a normal bug. Report it
  privately: see [SECURITY.md](SECURITY.md).

## Building and checking

- The mod is the [`E-Tech/`](E-Tech/) folder. `powershell -File E-Tech\build.ps1` zips it into your Factorio
  `mods` folder as `E-Tech_<version>.zip`.
- `powershell -File tools\verify.ps1` runs the Lua syntax check, changelog and locale lints, and (when Factorio is
  installed) a data dump and a headless runtime test. Use `-SkipDump -SkipRuntime` for the quick lints only.
- `powershell -File tools\verify-matrix.ps1` loads the mod under six mod combinations. Run it before a release.
- CI runs luacheck and the lints on every push.

## Pull requests

Pull requests are welcome, but open an issue first for anything bigger than a small fix.

- Keep one change per pull request.
- Bump `E-Tech/info.json` and add a `changelog.txt` entry for anything a player can notice.
- A new feature gets its own setting in `settings.lua`, with its locale strings.
- Never stomp recipes other mods own: go through the guards in `recipe-guard.lua`.
- Never commit zips; release zips are built by `build.ps1`.
- No scripts inside `E-Tech/`: the mod portal rejects zips that contain them. Tooling goes in `tools/`.
- Write commits, comments and docs in plain English. Look at the recent history for the style.
- Art must be your own or made for this mod.

## License

E-Tech's own code is public domain (see [LICENSE.md](LICENSE.md)). By opening a pull request you agree that your
change is released the same way. Ported third-party code keeps its own license
([LICENSE-third-party.txt](E-Tech/LICENSE-third-party.txt)).

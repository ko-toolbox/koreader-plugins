# KOReader Plugins

> ⚠️ **Stability notice** — Tested on **Kobo** devices running KOReader. Other devices (Kindle, PocketBook, Android) may work but are untested.

A collection of 128 game and utility plugins for [KOReader](https://koreader.rocks/).

**→ Full documentation: [docs/README.md](docs/README.md)**
**→ Planned and delivered improvements: [docs/ROADMAP.md](docs/ROADMAP.md)**

---

## Screenshots

<sub>A sample of 14 plugins, games in progress — see each plugin's own repo for more, and the full catalogue with English and French screenshots at <a href="https://ko-toolbox.github.io">ko-toolbox.github.io</a>.</sub>

<table>
<tr>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/mahjong.koplugin"><img src="images/mahjong.png" width="160"></a><br><sub>Mahjong Solitaire</sub></td>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/havannah.koplugin"><img src="images/havannah.png" width="160"></a><br><sub>Havannah</sub></td>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/codewords.koplugin"><img src="images/codewords.png" width="160"></a><br><sub>Code Words</sub></td>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/netwalk.koplugin"><img src="images/netwalk.png" width="160"></a><br><sub>Net</sub></td>
</tr>
<tr>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/farkle.koplugin"><img src="images/farkle.png" width="160"></a><br><sub>Farkle</sub></td>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/sudokukiller.koplugin"><img src="images/sudokukiller.png" width="160"></a><br><sub>Killer Sudoku</sub></td>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/whoami.koplugin"><img src="images/whoami.png" width="160"></a><br><sub>Who Am I?</sub></td>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/defuser.koplugin"><img src="images/defuser.png" width="160"></a><br><sub>The Defuser</sub></td>
</tr>
<tr>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/chinesecheckers.koplugin"><img src="images/chinesecheckers.png" width="160"></a><br><sub>Chinese Checkers</sub></td>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/mosaic.koplugin"><img src="images/mosaic.png" width="160"></a><br><sub>Mosaic</sub></td>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/spellingbee.koplugin"><img src="images/spellingbee.png" width="160"></a><br><sub>Spelling Bee</sub></td>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/sokoban.koplugin"><img src="images/sokoban.png" width="160"></a><br><sub>Sokoban</sub></td>
</tr>
<tr>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/liarsdice.koplugin"><img src="images/liarsdice.png" width="160"></a><br><sub>Liar's Dice</sub></td>
<td align="center" width="25%"><a href="https://github.com/ko-toolbox/ygame.koplugin"><img src="images/ygame.png" width="160"></a><br><sub>Y</sub></td>
<td></td>
<td></td>
</tr>
</table>

---

## Quick install

1. Download a plugin zip from [`dist/`](dist/) (or [`koreader-games-full.zip`](dist/koreader-games-full.zip) for everything at once)
2. Extract into your KOReader `plugins/` directory
3. Restart KOReader

Or install the [Plugin Manager](dist/pluginmanager.zip) to browse and update plugins from the device.

## Build

```bash
./scripts/build_release.sh            # build all plugins → dist/
./scripts/build_release.sh fifteen    # build a single plugin
```

Release order: `manifest.json` names each plugin's `dist/<id>.zip` with its
sha256 and size (Plugin Manager 1.7.0+ installs from that one zip, falling
back to file-by-file downloads when it doesn't match), and every build
rewrites the zips, so regenerate the manifest on both sides of the build and
commit `manifest.json` and `dist/` together:

```bash
python3 .github/scripts/update_manifest.py   # versions, file lists, file hashes
./scripts/build_release.sh                   # zips from that manifest
python3 .github/scripts/update_manifest.py   # again: picks up the new zip hashes
```

## Scripts

| Script | Purpose |
|---|---|
| `scripts/build_release.sh` | Build distributable zips from `manifest.json` |
| `scripts/bump_versions.sh` | Bump versions in all submodules, tag and push |
| `scripts/check_shared_libs.sh` | Check whether game-common/sudoku-common have drifted past `manifest.json` |
| `scripts/check_sudoku_common_drift.sh` | Verify each sudoku variant still reaches `sudoku-common/` through a committed symlink, rather than a copy that can drift |
| `scripts/link_plugins.sh` | Symlink plugins into a local KOReader install for development |
| `scripts/new_plugin.sh` | Onboard a new plugin: create its GitHub repo, register the submodule, wire up CI |
| `scripts/sync_workflow.sh` | Sync the CI workflow template to all submodules |
| `scripts/sync_community_files.sh` | Sync issue/PR templates + CONTRIBUTING.md to all submodules |
| `scripts/trigger_packages.sh` | Trigger GHCR package publishing on all plugin repos |

## Keeping shared libraries fresh

`game-common` and `sudoku-common` are consumed by most plugins (see
`common_lib` in `manifest.json`), but nothing rebuilds a plugin's zip
automatically when only the shared library changes — release CI (both
per-plugin and this monorepo's) only fires on a plugin's own version bump.
After tagging a new `game-common`/`sudoku-common` release, run:

```bash
./scripts/check_shared_libs.sh   # reports drift, exit 1 if any found
./scripts/bump_versions.sh       # if drift was found, cascade a fresh release
```

## Language support

All plugins auto-detect the KOReader display language (French / English). See [docs/README.md](docs/README.md#-language-support) for details.

## Licence

Each plugin is released under its own licence. See the individual plugin repositories for details.

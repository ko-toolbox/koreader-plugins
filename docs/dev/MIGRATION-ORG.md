# Moving the KOReader repos to a GitHub organisation

Status: organisation `ko-toolbox` created (2026-12-14, free plan, owner is admin). Dry run on
2026-12-14: 140 repos, 0 conflict. The `koreader` fork (no own commit) was deleted on 2026-12-14
instead of being moved. Pilot done on 2026-12-14: `startmenu.koplugin` transferred
(still archived), results below. Phase 1 transfers done on 2026-12-14: 138 repos moved, all
130 manifest URLs answer 200 under `ko-toolbox`. Phase 2 done on 2026-12-15: `koreader-plugins` transferred (old raw URLs
still answer 200), Plugin Manager 1.9.1 reads the manifest from `ko-toolbox`.

## Pilot results (2026-12-14, `startmenu.koplugin`)

| Old URL (`t2ym5u/...`) | Answer |
| --- | --- |
| `raw.githubusercontent.com/.../main/<file>` and `.../HEAD/<file>` | **200**, live content (cache MISS, same hash as under `ko-toolbox`) |
| `api.github.com/repos/...` and `.../zipball` | 301 to `api.github.com/repositories/<id>/...` |
| `github.com/...` | 301 to `github.com/ko-toolbox/...` |
| `git ls-remote` | works |

LuaSec on KOReader does follow redirects: Discover zipballs always go through a 302 from
`api.github.com` to `codeload.github.com` (`tls.lua`), and the 301 target stays on an allowed
host. So old URLs keep working on devices as long as no repo with the same name is created
again under `t2ym5u`. The order below stays as a precaution, but nothing blocks phase 1.
Dry run: `scripts/transfer-to-org.sh <org> [pilot|1|2|all]` (read-only, no apply mode).

## Scope

140 repos: 135 `*.koplugin` (6 of them archived, `checkers` is a fork), `game-common`,
`sudoku-common`, `koreader-user-patches`, `koreader-dictionaries` (private), and this index
`koreader-plugins`.

GitHub redirects git and web URLs of a transferred repo, unless a repo with the same name is
created again under `t2ym5u`. No repo in scope uses GitHub Pages.

## URLs fetched by e-readers already in the field

`pluginmanager.koplugin` fetches with LuaSec (`ssl.https`) and checks for a final HTTP 200
(`pmutil.lua`, `fetch_url` / `fetch_to_file`). The pilot showed the old URLs keep working (see
above); this table lists what is baked into installed copies.

| Where | URL | Can be changed by a new manifest? |
| --- | --- | --- |
| `pluginmanager.koplugin/pmutil.lua:36` `MANIFEST_URL` | `raw.githubusercontent.com/t2ym5u/koreader-plugins/master/manifest.json` | **No**: hard-coded on each device |
| `manifest.json` `common.raw_base_url`, `sudoku_common.raw_base_url`, 128 × `plugins[].raw_base_url` | `raw.githubusercontent.com/t2ym5u/<repo>/main/` | Yes, devices re-read the manifest |
| `manifest.json` `repo`, `patch_repos` | `t2ym5u/koreader-plugins`, `t2ym5u/koreader-user-patches` | Yes |
| Plugins linked through Discover (`pmdiscover.lua:256`) | `api.github.com/repos/t2ym5u/<repo>/zipball` | No: owner/name stored on the device |

Order (kept as a precaution):

1. **Pilot**: transfer `startmenu.koplugin` (archived, not in the manifest), then
   `curl -sI` its raw and API URLs under the old owner.
2. **Phase 1**: all other repos except `koreader-plugins`. In the same session, point every
   `raw_base_url`, `repo` and `patch_repos` in `manifest.json` to the organisation and publish
   the manifest (the index stays under `t2ym5u`, so `MANIFEST_URL` keeps working).
3. Release a `pluginmanager.koplugin` whose `MANIFEST_URL` points to the organisation, ideally
   with the old URL as a fallback.
4. **Phase 2**: transfer `koreader-plugins` only once that release has had time to spread, or
   keep it under `t2ym5u` for good.

## Other references to update (after phase 1)

| Files | Count | Source of truth |
| --- | --- | --- |
| `.gitmodules` | 136 | edit directly, then `git submodule sync` |
| `<plugin>/CONTRIBUTING.md` | 396 lines | `templates/plugin-repo/CONTRIBUTING.md`, then `scripts/sync_community_files.sh` |
| `<plugin>/.github/workflows/release.yml` (checkout of `game-common`, `sudoku-common`) | 268 lines | `.github/workflows/release-plugin.yml`, then `sync_workflow.sh` |
| `README.md` (gallery links), `docs/README.md` | 13 + 129 | edit directly |
| `scripts/new_plugin.sh` (`OWNER=`), `.github/scripts/setup_releases.py`, `.github/scripts/patch_repos.json` | 3 | edit directly |
| `AGENTS.md`, `docs/dev/ARCHITECTURE.md`, `docs/dev/RELEASE.md` | 13 | edit directly |
| `pluginmanager.koplugin`: `pmdiscover.lua` and `i18n_fr.lua` examples, `README.md`, specs | ~100 | edit directly |
| A few plugin `README.md` | 18 | edit directly |

Outside this repo:

- `repo-radar`: add the organisation to `personalOwners`, otherwise the transferred submodules
  are no longer seen as own repos.
- `reading-pipeline/README.md`: 3 links to `opdsdir.koplugin`.
- `koreader-user-patches/2-dashboard-menu-tab.lua`: one comment.
- Local clones: `git remote set-url` on each clone (or rely on the redirect).

Ignored: `.handoff/` (git-ignored), `docs/audits/` (dated reports), `agent-kit/tests/guard.sh`
(examples of command shapes).

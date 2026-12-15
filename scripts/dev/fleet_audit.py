#!/usr/bin/env python3
"""Read-only health check of every plugin repo: sync, README, images, release, security.

    scripts/dev/fleet_audit.py                 # local checks + GitHub (needs gh)
    scripts/dev/fleet_audit.py --offline       # local checks only
    scripts/dev/fleet_audit.py --only sudoku chess --verbose
    scripts/dev/fleet_audit.py --json out.json # full results for a report

Checks each manifest.json plugin (and the shared libs where it applies):

  sync       _meta.lua = manifest = CHANGELOG top entry; tag v<version> on HEAD;
             clean tree; monorepo pointer = submodule HEAD; .gitmodules and origin
             under ko-toolbox; manifest raw_base_url on the right owner and branch;
             GitHub default-branch HEAD = local HEAD (online).
  readme     README.md with a title, the screenshot it shows, its _fr twin, every
             relative image link resolving, no old-owner link, a Release badge.
  images     README screenshots are PNG 1080x1440 (or 1072x1448), 8-bit greyscale.
  community  LICENSE (GPL-3.0); release.yml equal to the caller template
             .github/workflows/release-plugin.yml; no local CONTRIBUTING.md or
             issue/PR templates (the organisation's, in ko-toolbox/.github, apply).
  release    (online) latest release = v<version> with <dir>.zip; latest CI run of
             the default branch did not fail.
  github     (online) not archived, description, homepage, koreader-plugin and
             koreader-plugins topics, license detected by GitHub, default branch
             protected against force-push and deletion, active ruleset on v* tags.
  site       the site lists every plugin at the manifest's version (live page
             online, ../ko-toolbox.github.io/index.html offline).
  security   no credentials in tracked files; workflows: explicit permissions, no
             pull_request_target, actions from known owners; plugin code: plain
             http:// URLs, os.execute / io.popen, load / loadstring (listed, to review);
             (online) GitHub secret scanning and push protection enabled.

Nothing is changed. Exit 1 when a check fails ("warn" items do not fail).
"""
import argparse
import json
import re
import struct
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
ORG = "ko-toolbox"
TEMPLATE = REPO / ".github/workflows/release-plugin.yml"
OLD_OWNER = "t2ym5u"
# Repos moved to the organisation; t2ym5u/reading-pipeline and others stay personal.
OLD_LINK_RE = re.compile(OLD_OWNER + r"/(koreader-plugins|game-common|sudoku-common|koreader-user-patches|"
                         r"koreader-dictionaries|[A-Za-z0-9_-]+\.koplugin)\b")
SIZES = {(1080, 1440), (1072, 1448)}
SECRET_RE = re.compile(
    r"(ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{40,}|AKIA[0-9A-Z]{16}|"
    r"-----BEGIN [A-Z ]*PRIVATE KEY-----|xox[abp]-[A-Za-z0-9-]{10,}|"
    r"(?i:(password|passwd|secret|api_?key|token)\s*=\s*[\"'][^\"'\s]{8,}[\"']))")
TRUSTED_ACTIONS = ("actions/", "softprops/", "github/", "ko-toolbox/")
# Documented examples, not credentials: ghp_your_token_here, <token>, xxxx...
PLACEHOLDER_RE = re.compile(r"(?i)your|example|placeholder|<[^>]+>|xxxx")


def run(cmd, cwd=None):
    r = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)
    return r.returncode, r.stdout.strip()


def git(d, *a):
    return run(["git", "-C", str(d), *a])


class Result:
    def __init__(self, pid):
        self.id = pid
        self.items = []  # (level, check, message)

    def fail(self, check, msg):
        self.items.append(("fail", check, msg))

    def warn(self, check, msg):
        self.items.append(("warn", check, msg))


def png_info(path):
    """(width, height, bit depth, colour type) from the IHDR chunk."""
    with open(path, "rb") as f:
        head = f.read(26)
    if head[:8] != b"\x89PNG\r\n\x1a\n":
        return None
    w, h, depth, ctype = struct.unpack(">IIBB", head[16:26])
    return w, h, depth, ctype


def meta_version(d):
    m = re.search(r'version\s*=\s*"([^"]+)"', (d / "_meta.lua").read_text(encoding="utf-8"))
    return m.group(1) if m else None


def changelog_top(d):
    f = d / "CHANGELOG.md"
    if not f.exists():
        return None
    m = re.search(r"^## \[([^\]]+)\]", f.read_text(encoding="utf-8"), re.M)
    return m.group(1) if m else None


def readme_image(text):
    m = re.search(r"images/([A-Za-z0-9_.-]+)\.png", text)
    return m.group(1) if m else None


def tracked_files(d):
    _, out = git(d, "ls-files")
    return [d / f for f in out.splitlines() if f]


def check_local(p, pointers, gitmodules, template):
    d = REPO / p["dir"]
    r = Result(p["id"])
    # sync
    ver = meta_version(d)
    if ver != p["version"]:
        r.fail("sync", f"_meta.lua {ver} != manifest {p['version']}")
    top = changelog_top(d)
    if top != ver:
        r.fail("sync", f"CHANGELOG top entry {top} != _meta.lua {ver}")
    _, tags = git(d, "tag", "--points-at", "HEAD")
    _, desc = git(d, "describe", "--tags", "--abbrev=0")
    if f"v{ver}" not in tags.split() and desc != f"v{ver}":
        r.fail("sync", f"tag v{ver} is not the latest tag (latest: {desc or 'none'})")
    _, st = git(d, "status", "--porcelain")
    if st:
        r.fail("sync", f"uncommitted changes: {len(st.splitlines())} file(s)")
    _, ab = git(d, "rev-list", "--left-right", "--count", "@{u}...HEAD")
    if ab and ab.split() != ["0", "0"]:
        r.fail("sync", f"behind/ahead of origin (last fetch): {ab.replace(chr(9), '/')}")
    if pointers.get(p["dir"], " ") != " ":
        r.fail("sync", "monorepo pointer differs from the submodule HEAD (commit the pointer)")
    want = f"https://github.com/{ORG}/{p['dir']}.git"
    if gitmodules.get(p["dir"]) != want:
        r.fail("sync", f".gitmodules url {gitmodules.get(p['dir'])} != {want}")
    _, origin = git(d, "remote", "get-url", "origin")
    if origin.rstrip("/") not in (want, want[:-4]):
        r.fail("sync", f"origin is {origin}")
    _, branch = git(d, "rev-parse", "--abbrev-ref", "HEAD")
    want_raw = f"https://raw.githubusercontent.com/{ORG}/{p['dir']}/{branch}/"
    if p.get("raw_base_url") != want_raw:
        r.fail("sync", f"manifest raw_base_url {p.get('raw_base_url')} != {want_raw}")
    # readme + images
    readme = d / "README.md"
    if not readme.exists():
        r.fail("readme", "no README.md")
        text = ""
    else:
        text = readme.read_text(encoding="utf-8")
        if not re.search(r"^# \S", text, re.M):
            r.fail("readme", "no '# Title' line")
        for old in re.findall(OLD_LINK_RE, text):
            r.fail("readme", f"link to a moved repo under the old owner: {old}")
        if f"{ORG}/{p['dir']}/actions/workflows/release.yml/badge.svg" not in text:
            r.warn("readme", "no Release badge")
        for link in re.findall(r"\]\((?!https?:|#|mailto:)([^)\s]+)\)|src=\"(?!https?:)([^\"]+)\"", text):
            rel = link[0] or link[1]
            if rel.startswith("../../"):
                continue  # GitHub repo-relative link (../../releases, ../../issues)
            if not (d / rel.split("#")[0]).exists():
                r.fail("readme", f"broken relative link {rel}")
    name = readme_image(text)
    if not name:
        if p["id"] not in ("opdsdir", "pluginmanager"):
            r.fail("images", "README shows no screenshot")
        else:
            r.warn("images", "README shows no screenshot (tool without a game screen)")
    else:
        for f in (d / "images" / f"{name}.png", d / "images" / f"{name}_fr.png"):
            if not f.exists():
                level = r.warn if f.name.endswith("_fr.png") else r.fail
                level("images", f"missing {f.relative_to(d)}")
                continue
            info = png_info(f)
            if not info:
                r.fail("images", f"{f.name} is not a PNG")
            elif (info[0], info[1]) not in SIZES or info[2:] != (8, 0):
                r.warn("images", f"{f.name} is {info[0]}x{info[1]}, depth {info[2]}, colour type {info[3]}"
                                 " (expected 1080x1440 8-bit greyscale)")
    # community files
    lic = d / "LICENSE"
    if not lic.exists() or "GNU GENERAL PUBLIC LICENSE" not in lic.read_text(encoding="utf-8", errors="ignore")[:200]:
        r.fail("community", "LICENSE missing or not GPL")
    for local in ("CONTRIBUTING.md", ".github/ISSUE_TEMPLATE", ".github/PULL_REQUEST_TEMPLATE.md"):
        if (d / local).exists():
            r.warn("community", f"local {local} shadows the organisation's (ko-toolbox/.github)")
    wf = d / ".github/workflows/release.yml"
    if not wf.exists():
        r.fail("community", "no .github/workflows/release.yml")
    elif wf.read_text(encoding="utf-8") != template:
        r.fail("community", "release.yml differs from the caller template (scripts/sync_workflow.sh)")
    # security
    for f in tracked_files(d):
        if f.suffix.lower() in (".png", ".jpg", ".zip", ".ttf", ".otf", ".gz", ".bin", ".z5") or not f.is_file():
            continue
        try:
            body = f.read_text(encoding="utf-8")
        except (UnicodeDecodeError, OSError):
            continue
        rel = f.relative_to(d)
        for i, line in enumerate(body.splitlines(), 1):
            if SECRET_RE.search(line) and not str(rel).startswith("test_") and not PLACEHOLDER_RE.search(line):
                r.fail("security", f"possible credential {rel}:{i}")
        if f.suffix == ".lua" and not f.name.startswith("test_"):
            # A file that defines its own load() (level banks, AI) calls that one.
            own_load = re.search(r"local\s+function\s+load\s*\(|local\s+load\s*=", body)
            load_re = r"(?<![\w.:])loadstring\s*\(" if own_load else r"(?<![\w.:])(loadstring|load)\s*\("
            for i, line in enumerate(body.splitlines(), 1):
                code = line.split("--", 1)[0]
                if re.search(r"\bos\.execute\b|\bio\.popen\b", code):
                    r.warn("security", f"shell call {rel}:{i}")
                if re.search(load_re, code) and not re.search(r"local\s+function\s+load\s*\(", code):
                    r.warn("security", f"dynamic code load {rel}:{i}")
                if re.search(r"[\"']http://(?!localhost|127\.0\.0\.1)", code):
                    r.warn("security", f"plain http URL {rel}:{i}")
        if str(rel).startswith(".github/workflows/"):
            if "pull_request_target" in body:
                r.fail("security", f"pull_request_target in {rel}")
            if "permissions:" not in body:
                r.warn("security", f"no explicit permissions in {rel}")
            for act in re.findall(r"uses:\s*([^\s@]+)@", body):
                if not act.startswith(TRUSTED_ACTIONS):
                    r.warn("security", f"third-party action {act} in {rel}")
    return r


GQL = """query($q: String!) { search(query: $q, type: REPOSITORY, first: 100%s) {
  pageInfo { hasNextPage endCursor }
  nodes { ... on Repository { name isArchived description homepageUrl
    licenseInfo { spdxId } repositoryTopics(first: 30) { nodes { topic { name } } }
    defaultBranchRef { name target { oid } }
    branchProtectionRules(first: 10) { nodes { pattern allowsForcePushes allowsDeletions } }
    rulesets(first: 10) { nodes { name target enforcement } }
    latestRelease { tagName releaseAssets(first: 10) { nodes { name } } } } } } }"""


def github_repos():
    out, cursor = {}, None
    while True:
        after = ', after: "%s"' % cursor if cursor else ""
        code, body = run(["gh", "api", "graphql", "-f", f"query={GQL % after}",
                          "-f", f"q=org:{ORG} fork:true"])
        if code != 0:
            sys.exit(f"gh api graphql failed: {body}")
        s = json.loads(body)["data"]["search"]
        for n in s["nodes"]:
            out[n["name"]] = n
        if not s["pageInfo"]["hasNextPage"]:
            return out
        cursor = s["pageInfo"]["endCursor"]


def last_run(repo, branch):
    code, body = run(["gh", "api", f"repos/{ORG}/{repo}/actions/runs?branch={branch}&per_page=1",
                      "--jq", ".workflow_runs[0] | [.conclusion, .html_url] | @tsv"])
    return body.split("\t") if code == 0 and body else None


def check_github(p, gh, r, local_head):
    n = gh.get(p["dir"])
    if not n:
        r.fail("github", f"no repo {ORG}/{p['dir']}")
        return
    if n["isArchived"]:
        r.fail("github", "repo is archived but the plugin is in the manifest")
    if not n["description"]:
        r.warn("github", "no description")
    if not n["homepageUrl"]:
        r.warn("github", "no homepage")
    topics = {t["topic"]["name"] for t in n["repositoryTopics"]["nodes"]}
    if "koreader-plugin" not in topics:
        r.warn("github", "no koreader-plugin topic (Discover and appstore search it)")
    if "koreader-plugins" not in topics:
        r.warn("github", "no koreader-plugins topic (docs/dev/RELEASE.md convention)")
    branch = (n["defaultBranchRef"] or {}).get("name")
    rules = [b for b in n["branchProtectionRules"]["nodes"] if b["pattern"] == branch]
    if not rules:
        r.fail("github", f"default branch {branch} not protected (docs/dev/RELEASE.md: Branch protection)")
    elif rules[0]["allowsForcePushes"] or rules[0]["allowsDeletions"]:
        r.fail("github", f"protection of {branch} allows force-push or deletion")
    if not any(x["target"] == "TAG" and x["enforcement"] == "ACTIVE" for x in n["rulesets"]["nodes"]):
        r.fail("github", "no active tag ruleset (v* tags can be moved or deleted)")
    if not (n["licenseInfo"] or {}).get("spdxId", "").startswith("GPL"):
        r.warn("github", f"license not detected as GPL ({(n['licenseInfo'] or {}).get('spdxId')})")
    head = (n["defaultBranchRef"] or {}).get("target", {}).get("oid")
    if head and local_head and head != local_head:
        r.fail("sync", "GitHub default branch HEAD != local HEAD (push or pull)")
    rel = n["latestRelease"]
    if not rel:
        r.fail("release", "no release")
    else:
        if rel["tagName"] != f"v{p['version']}":
            r.fail("release", f"latest release {rel['tagName']} != v{p['version']}")
        assets = {a["name"] for a in rel["releaseAssets"]["nodes"]}
        if f"{p['dir']}.zip" not in assets:
            r.fail("release", f"latest release has no {p['dir']}.zip")
    code, sa = run(["gh", "api", f"repos/{ORG}/{p['dir']}", "--jq",
                    "[.security_and_analysis.secret_scanning.status, "
                    ".security_and_analysis.secret_scanning_push_protection.status] | @tsv"])
    if code == 0 and "disabled" in sa:
        r.warn("security", "GitHub secret scanning or push protection disabled (free on public repos)")
    lr = last_run(p["dir"], (n["defaultBranchRef"] or {}).get("name", "main"))
    if lr and lr[0] not in ("success", "skipped", ""):
        r.fail("release", f"last CI run on the default branch: {lr[0]} {lr[1] if len(lr) > 1 else ''}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--offline", action="store_true")
    ap.add_argument("--only", nargs="*", default=[])
    ap.add_argument("--json")
    ap.add_argument("--verbose", action="store_true", help="also print warn items per plugin")
    args = ap.parse_args()

    manifest = json.loads((REPO / "manifest.json").read_text(encoding="utf-8"))
    plugins = [p for p in manifest["plugins"] if not args.only or p["id"] in args.only]
    # Not through run(): its strip() would eat the status flag of the first line.
    sub = subprocess.run(["git", "-C", str(REPO), "submodule", "status"], capture_output=True, text=True).stdout
    pointers = {line[1:].split()[1]: line[0] for line in sub.splitlines() if line.strip()}
    gitmodules = {}
    for path, url in re.findall(r'path = (\S+)\s+url = (\S+)', (REPO / ".gitmodules").read_text()):
        gitmodules[path] = url
    template = TEMPLATE.read_text(encoding="utf-8")

    with ThreadPoolExecutor(8) as ex:
        results = list(ex.map(lambda p: check_local(p, pointers, gitmodules, template), plugins))

    if not args.offline:
        gh = github_repos()
        heads = {p["id"]: git(REPO / p["dir"], "rev-parse", "HEAD")[1] for p in plugins}
        with ThreadPoolExecutor(8) as ex:
            list(ex.map(lambda pr: check_github(pr[0], gh, pr[1], heads[pr[0]["id"]]), zip(plugins, results)))
        # The shared libraries: synced and tagged.
        for lib in ("game-common", "sudoku-common"):
            n = gh.get(lib)
            _, local = git(REPO / lib, "rev-parse", "HEAD")
            if n and n["defaultBranchRef"]["target"]["oid"] != local:
                print(f"FAIL {lib}: GitHub HEAD != local HEAD")

    # The site (https://ko-toolbox.github.io) shows each plugin's version: it must
    # match the manifest, or it needs `python3 build.py` and a push.
    by_id = {r.id: r for r in results}
    site = REPO.parent / "ko-toolbox.github.io" / "index.html"
    if not args.offline:
        code, html_live = run(["curl", "-s", "https://ko-toolbox.github.io/"])
        html = html_live if code == 0 and html_live else (site.read_text(encoding="utf-8") if site.exists() else "")
    else:
        html = site.read_text(encoding="utf-8") if site.exists() else ""
    if html:
        shown = dict(re.findall(r'<li class="card" id="([^"]+)".*?<span class="ver">v([^<]+)</span>', html, re.S))
        for p in plugins:
            if p["id"] not in shown:
                by_id[p["id"]].fail("site", "not on the site (rebuild ko-toolbox.github.io)")
            elif shown[p["id"]] != p["version"]:
                by_id[p["id"]].fail("site", f"site shows v{shown[p['id']]}, manifest {p['version']} (rebuild the site)")

    fails = [(r.id, c, m) for r in results for lvl, c, m in r.items if lvl == "fail"]
    warns = [(r.id, c, m) for r in results for lvl, c, m in r.items if lvl == "warn"]
    checks = ["sync", "readme", "images", "community", "release", "github", "site", "security"]
    print(f"{len(plugins)} plugins checked{' (offline)' if args.offline else ''}\n")
    print(f"{'check':<10} {'fail':>5} {'warn':>5}  plugins with a fail")
    for c in checks:
        f = sorted({i for i, cc, _ in fails if cc == c})
        w = sum(1 for _, cc, _ in warns if cc == c)
        print(f"{c:<10} {sum(1 for _, cc, _ in fails if cc == c):>5} {w:>5}  {', '.join(f[:12])}{' ...' if len(f) > 12 else ''}")
    if fails:
        print("\nFailures:")
        for i, c, m in fails:
            print(f"  {i:<16} {c:<9} {m}")
    if args.verbose and warns:
        print("\nWarnings:")
        for i, c, m in warns:
            print(f"  {i:<16} {c:<9} {m}")
    if args.json:
        Path(args.json).write_text(json.dumps(
            [{"id": r.id, "items": [{"level": l, "check": c, "message": m} for l, c, m in r.items]}
             for r in results], indent=1), encoding="utf-8")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())

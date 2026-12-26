#!/usr/bin/env python3
"""Writes one self-contained HTML page with the diff of a branch, to be read by a person.

  python3 diff-page.py <repo> <base> <head> <out.html> [--exclude PATH ...] [--only PATH ...] [--title TEXT] [--note FILE] [--open]

Shows what <head> changed since its last common version with <base>. "WORKTREE" as <head>: with the uncommitted changes
of tracked files. --exclude / --only: folders or files, relative to the repo. --note: a text file shown on top.
Works offline and uploads nothing.
"""
import argparse, html, pathlib, re, subprocess, sys, webbrowser

GROUPS = ["Code", "Build and scripts", "Docs", "Tests", "Data and resources"]
CODE = {"kt", "kts", "java", "swift", "py", "js", "ts", "tsx", "jsx", "go", "rs", "c", "h", "cpp", "cs", "rb", "php", "sql", "html", "css", "m", "mm", "dart", "vue"}
BUILD = re.compile(r"(^|/)(scripts?|\.github|gradle|ci|fastlane)/|(^|/)(Dockerfile|Makefile|package\.json|Podfile|Package\.swift|docker-compose[^/]*|[^/]*\.gradle(\.kts)?|[^/]*\.(sh|ya?ml|toml|properties))$")
TEST = re.compile(r"(^|/)((\w*[tT]ests?|__tests__|spec)/)|(Test|Tests|_test|\.test|\.spec)\.\w+$")
MOST_ROWS = 3000


def group(path):
    ending = path.rsplit(".", 1)[-1].lower()
    if TEST.search(path): return 3
    if ending in ("md", "txt", "adoc") and "/resources/" not in path or path.startswith("docs/"): return 2
    if BUILD.search(path): return 1
    return 0 if ending in CODE else 4


def parse(raw):
    files = []
    for part in re.split(r"(?m)^(?=diff --git )", raw)[1:]:
        lines = part.split("\n")
        if lines[-1] == "": lines.pop()
        start = next((i for i, line in enumerate(lines) if line.startswith("@@")), len(lines))
        head = lines[:start]
        find = lambda prefix: next((line[len(prefix):].strip().strip('"') for line in head if line.startswith(prefix)), None)
        new, old = find("+++ "), find("--- ")
        path = find("rename to ")
        if not path and new and new != "/dev/null": path = new.removeprefix("b/")
        if not path and old and old != "/dev/null": path = old.removeprefix("a/")
        if not path: path = lines[0].split(" b/")[-1].strip('"')
        status = "new" if find("new file") else "deleted" if find("deleted file") else f"moved from {find('rename from ')}" if find("rename from ") else "changed"
        if any(line.startswith(("Binary files", "GIT binary")) for line in head): status += ", binary"
        rows, added, removed, o, n = [], 0, 0, 0, 0
        for line in lines[start:]:
            if line.startswith("@@"):
                found = re.match(r"@@ -(\d+)(?:,\d+)? \+(\d+)(?:,\d+)? @@ ?(.*)", line)
                o, n = int(found[1]), int(found[2])
                rows.append(("h", "", "", found[3] or "…"))
            elif line.startswith("+"):
                rows.append(("a", "", n, line[1:])); n += 1; added += 1
            elif line.startswith("-"):
                rows.append(("d", o, "", line[1:])); o += 1; removed += 1
            elif not line.startswith("\\"):
                rows.append(("c", o, n, line[1:])); o += 1; n += 1
        files.append((path, status, added, removed, rows))
    return files


STYLE = """
:root{color-scheme:light dark;--bg:light-dark(#fff,#15181c);--fg:light-dark(#1d2329,#d8dee4);--mut:light-dark(#66707a,#8b96a1);--line:light-dark(#d9dee3,#2c3238);--pan:light-dark(#f5f7f8,#1b1f24);--ab:light-dark(#e3f6e7,#14301e);--db:light-dark(#fde8e6,#3a1c1c);--ag:light-dark(#1a7f37,#56c271);--dr:light-dark(#b42318,#f0857c)}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--fg);font:14px/1.45 system-ui,sans-serif;display:grid;grid-template-columns:290px minmax(0,1fr)}
nav{position:sticky;top:0;height:100vh;overflow:auto;background:var(--pan);border-right:1px solid var(--line);padding:14px}nav h2{font-size:13px;margin:16px 0 4px}nav small{color:var(--mut);font-weight:400}
nav a{display:flex;justify-content:space-between;gap:8px;color:inherit;text-decoration:none;padding:3px 6px;border-radius:4px;font-size:12.5px}nav a:hover{background:var(--line)}nav a>span{overflow:hidden;text-overflow:ellipsis;white-space:nowrap}nav i{font-style:normal;white-space:nowrap;font-size:11.5px}
main{padding:18px 22px 60px}h1{font-size:20px;margin:0 0 4px}.s{color:var(--mut);margin:0 0 12px}.note{white-space:pre-wrap;border:1px solid var(--line);border-radius:6px;padding:10px 12px;margin:0 0 12px}h2.g{font-size:16px;margin:26px 0 8px}button{font:inherit;padding:4px 10px;margin-right:6px}
details{border:1px solid var(--line);border-radius:6px;margin:0 0 10px;scroll-margin-top:8px}summary{padding:8px 12px;background:var(--pan);cursor:pointer;overflow-wrap:anywhere;border-radius:6px}em{color:var(--mut);font-style:normal;margin:0 6px}.p{color:var(--ag)}.m{color:var(--dr)}
table{border-collapse:collapse;width:100%;font:12px/1.5 ui-monospace,Menlo,Consolas,monospace}td{padding:0 8px;vertical-align:top}td:nth-child(-n+2){color:var(--mut);text-align:right;width:1%;user-select:none}pre{margin:0;font:inherit;white-space:pre-wrap;overflow-wrap:anywhere;tab-size:4}
.a{background:var(--ab)}.d{background:var(--db)}.h td{background:var(--pan);color:var(--mut);padding-top:3px;padding-bottom:3px}
@media(max-width:760px){body{display:block}nav{position:static;height:auto;max-height:45vh;border-right:0}main{padding:14px 10px}}
"""


def page(files, title, subtitle, note):
    esc = html.escape
    nav, body, number = "", "", 0
    for index, name in enumerate(GROUPS):
        members = [file for file in files if group(file[0]) == index]
        if not members: continue
        nav += f"<h2>{name} <small>{len(members)}</small></h2>"
        body += f'<h2 class="g">{name}</h2>'
        for path, status, added, removed, rows in members:
            number += 1
            count = f'<span class="p">+{added}</span> <span class="m">−{removed}</span>'
            nav += f'<a href="#f{number}" title="{esc(path)}"><span>{esc(path.rsplit("/", 1)[-1])}</span><i>{count}</i></a>'
            table = "".join(f'<tr class="{kind}"><td>{o}<td>{n}<td><pre>{esc(text) or " "}</pre>' for kind, o, n, text in rows[:MOST_ROWS])
            if len(rows) > MOST_ROWS: table += f'<tr class="h"><td><td><td>{len(rows) - MOST_ROWS} more lines are not shown, see git diff'
            is_open = " open" if len(rows) <= MOST_ROWS and (index == 0 or status == "changed" and index < 3) else ""
            body += f'<details id="f{number}"{is_open}><summary><b>{esc(path)}</b> <em>{esc(status)}</em> {count}</summary><table>{table}</table></details>'
    toggle = lambda text, value: f'<button onclick="document.querySelectorAll(\'details\').forEach(d=>d.open={value})">{text}</button>'
    script = "<script>addEventListener('hashchange',()=>{const d=document.querySelector(location.hash);if(d)d.open=true})</script>"
    return (f'<!DOCTYPE html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>{esc(title)}</title><style>{STYLE}</style>'
            f'<nav>{nav}</nav><main><h1>{esc(title)}</h1><p class="s">{esc(subtitle)}</p>' + (f'<div class="note">{esc(note)}</div>' if note else "")
            + toggle("Open all", "true") + toggle("Close all", "false") + body + f"</main>{script}</html>")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for name in ("repo", "base", "head", "out"): parser.add_argument(name)
    parser.add_argument("--exclude", nargs="*", default=[])
    parser.add_argument("--only", nargs="*", default=[])
    parser.add_argument("--title")
    parser.add_argument("--note")
    parser.add_argument("--open", action="store_true")
    args = parser.parse_args()
    git = lambda *rest: subprocess.run(["git", "-C", args.repo, "-c", "core.quotepath=off", *rest], check=True, capture_output=True).stdout.decode(errors="replace")
    is_worktree = args.head == "WORKTREE"
    common = git("merge-base", args.base, "HEAD" if is_worktree else args.head).strip()
    spec = [common] if is_worktree else [common, args.head]
    paths = ([f":(top){path}" for path in args.only] or [":/"]) + [f":(top,exclude){path}" for path in args.exclude]
    files = parse(git("diff", "--no-ext-diff", "--no-color", "-U6", "-M", *spec, "--", *paths))
    expected = len(git("diff", "--name-only", "-M", *spec, "--", *paths).splitlines())
    if not files: sys.exit("No changes found: check the branches and the paths")
    if len(files) != expected: sys.exit(f"{len(files)} files read, git says {expected}")
    head = "uncommitted" if is_worktree else git("rev-parse", "--short=8", args.head).strip()
    subtitle = f"{args.head} ({head}) since its last common version with {args.base} ({common[:8]}): {len(files)} files, +{sum(f[2] for f in files)} −{sum(f[3] for f in files)}."
    if args.only: subtitle += f" Only: {', '.join(args.only)}."
    if args.exclude: subtitle += f" Left out: {', '.join(args.exclude)}."
    name = pathlib.Path(args.repo).resolve().name
    out = pathlib.Path(args.out).resolve()
    out.write_text(page(files, args.title or f"{name}: what changed", subtitle, pathlib.Path(args.note).read_text() if args.note else ""), encoding="utf-8")
    print(out)
    print(subtitle)
    if args.open: webbrowser.open(out.as_uri())


if __name__ == "__main__":
    main()

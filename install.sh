#!/usr/bin/env bash
# Frame2web — design to website (the Figma plugin): checks the plugin and packs it.
# The plugin is plain JS (code.js + ui.html), there is nothing to compile.
#
#   ./install.sh                  checks, build/frame2web-figma-plugin/, dist/frame2web-figma-plugin-<version>.zip
#                                 and, with SALES_DIR=<dir>, <dir>/frame2web.figma.zip (the sales page of gomc.dev)
#   ./install.sh --server URL     the same for another server (http://localhost:8080 for development):
#                                 SERVER of ui.html and networkAccess of manifest.json are changed in the
#                                 copy only; the zip is dist/frame2web-figma-plugin-<version>-<host>.zip, not for the sales page
#   ./install.sh --open           then shows the manifest to import in Figma (macOS: Finder + the Figma app)
#
# Install in Figma (desktop app): Plugins → Development → Import plugin from manifest… →
# build/frame2web-figma-plugin/manifest.json (or manifest.json of the unpacked zip).
# Needs zip; node or python3 for the checks (both optional, python3 needed for --server).
set -euo pipefail

cd "$(dirname "$0")"
DEFAULT_SERVER="https://gomc.dev"
SERVER=""
OPEN=""
while [ $# -gt 0 ]; do
	case "$1" in
		--server) SERVER="${2:?--server needs a URL}"; shift ;;
		--server=*) SERVER="${1#--server=}" ;;
		--open) OPEN=1 ;;
		-h | --help) sed -n '2,15p' "$0"; exit 0 ;;
		*) echo "unknown option: $1" >&2; exit 2 ;;
	esac
	shift
done
SERVER="${SERVER%/}"
case "$SERVER" in
	"" | http://* | https://*) ;;
	*) echo "--server: a URL with http:// or https://" >&2; exit 2 ;;
esac

command -v zip >/dev/null || { echo "zip is needed" >&2; exit 1; }
JS=""
command -v node >/dev/null && JS=node
PY=""
command -v python3 >/dev/null && PY=python3

# ---- checks ----
for f in manifest.json code.js ui.html; do
	[ -s "$f" ] || { echo "$f is missing" >&2; exit 1; }
done

if [ -n "$PY" ]; then
	"$PY" - <<'PY'
import json, re, sys
m = json.load(open("manifest.json"))
for k in ("name", "id", "api", "main", "ui", "editorType"):
    if not m.get(k):
        sys.exit("manifest.json: no " + k)
for k in ("main", "ui"):
    try:
        open(m[k]).close()
    except OSError:
        sys.exit("manifest.json: %s %s is missing" % (k, m[k]))
server = re.search(r"const SERVER\s*=\s*'([^']+)'", open("ui.html").read())
if not server:
    sys.exit("ui.html: no const SERVER = '...'")
allowed = m.get("networkAccess", {}).get("allowedDomains", [])
if server.group(1) not in allowed:
    sys.exit("SERVER of ui.html (%s) is not in networkAccess.allowedDomains of manifest.json %s" % (server.group(1), allowed))
print("== manifest.json:", m["name"], "→", server.group(1))
PY
else
	echo "== no python3: manifest.json not checked"
fi

if [ "$JS" = node ]; then
	node --check code.js
	# the scripts of ui.html
	node -e '
		const html = require("fs").readFileSync("ui.html", "utf8");
		const js = [...html.matchAll(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/g)].map(m => m[1]);
		for (const [i, s] of js.entries()) {
			try { new Function(s); } catch (e) { console.error("ui.html, script " + (i + 1) + ": " + e.message); process.exit(1); }
		}
		console.log("== code.js and ui.html (" + js.length + " script" + (js.length === 1 ? "" : "s") + "): syntax ok");
	'
else
	echo "== no node: the JavaScript not checked"
fi

# ---- the copy ----
BUILD=build/frame2web-figma-plugin
rm -rf "$BUILD"
mkdir -p "$BUILD"
cp manifest.json code.js ui.html "$BUILD/"

HOST=""
if [ -n "$SERVER" ] && [ "$SERVER" != "$DEFAULT_SERVER" ]; then
	[ -n "$PY" ] || { echo "--server needs python3" >&2; exit 1; }
	HOST="$(printf '%s' "$SERVER" | sed -E 's#^https?://##; s#[^A-Za-z0-9.-]+#-#g')"
	SERVER="$SERVER" "$PY" - "$BUILD" <<'PY'
import json, os, re, sys
build, server = sys.argv[1], os.environ["SERVER"]
p = os.path.join(build, "ui.html")
html = open(p).read()
html = re.sub(r"const SERVER\s*=\s*'[^']+'", "const SERVER = '%s'" % server, html, count=1)
open(p, "w").write(html)
p = os.path.join(build, "manifest.json")
m = json.load(open(p))
net = m.setdefault("networkAccess", {})
if re.match(r"https?://(localhost|127\.0\.0\.1)(:|$)", server):
    # Figma takes local servers only as devAllowedDomains
    net["devAllowedDomains"] = sorted(set(net.get("devAllowedDomains", []) + [server]))
else:
    net["allowedDomains"] = [server]
open(p, "w").write(json.dumps(m, indent=2, ensure_ascii=False) + "\n")
print("== the copy talks to", server)
PY
fi

cat > "$BUILD/README.txt" <<'TXT'
Frame2web — design to website (Figma plugin)

Install (Figma desktop app; the browser version of Figma cannot import plugins):
  1. Unpack this zip into a folder you keep (Figma reads the plugin from it).
  2. Figma → Plugins → Development → Import plugin from manifest…
  3. Choose manifest.json of that folder.
  4. Open a design and run Plugins → Development → Frame2web — design to website.

The plugin reads the open file and sends it, with its images, to gomc.dev,
which makes the site. No file link or Figma token is needed.
Your API key: https://gomc.dev/figma/account (credits, keys).
Source: https://github.com/ruslanBik4/frame2web-figma-plugin
TXT

# ---- the zip ----
VERSION="${VERSION:-$(git describe --tags --always 2>/dev/null || date +%Y%m%d)}"
mkdir -p dist
ZIP="dist/frame2web-figma-plugin-$VERSION${HOST:+-$HOST}.zip"
rm -f "$ZIP"
(cd build && zip -qr -X "../$ZIP" frame2web-figma-plugin)
echo "== $ZIP ($(du -h "$ZIP" | cut -f1))"

# the sales page of gomc.dev (www/frame2web.html of gozaurus) gives this one; only the build for gomc.dev:
#   SALES_DIR=../gozaurus/www/download ./install.sh
if [ -z "$HOST" ] && [ -n "${SALES_DIR:-}" ]; then
	[ -d "$SALES_DIR" ] || { echo "SALES_DIR $SALES_DIR is not a folder" >&2; exit 1; }
	cp "$ZIP" "$SALES_DIR/frame2web.figma.zip"
	echo "== $SALES_DIR/frame2web.figma.zip"
fi

echo
echo "Install: Figma desktop → Plugins → Development → Import plugin from manifest… →"
echo "         $(pwd)/$BUILD/manifest.json"

if [ -n "$OPEN" ]; then
	case "$(uname -s)" in
		Darwin)
			open -R "$BUILD/manifest.json"
			open -a Figma 2>/dev/null || echo "the Figma desktop app is not installed: https://www.figma.com/downloads/"
			;;
		MINGW* | MSYS* | CYGWIN*) explorer "$(cygpath -w "$BUILD")" || true ;;
		*) command -v xdg-open >/dev/null && xdg-open "$BUILD" || true ;;
	esac
fi

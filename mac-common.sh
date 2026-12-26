# Shared by the .command files, the Mac versions of the .bat files. Not meant to be opened on its own.
cd "$(dirname "$0")" || exit 1
PORT="${PORT:-8081}"

pause() { echo; read -n 1 -s -r -p "${1:-Press any key to close this window.}"; echo; }
fail() { echo; echo "$1"; pause; exit 1; }

find_node() {
  # opened from Finder, the places Node is usually installed may not be on the PATH yet
  command -v node >/dev/null 2>&1 || export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
  if ! command -v node >/dev/null 2>&1 && [ -s "$HOME/.nvm/nvm.sh" ]; then . "$HOME/.nvm/nvm.sh" >/dev/null 2>&1; fi
  command -v node >/dev/null 2>&1 || fail "Node.js isn't installed on this Mac. Install the LTS version from https://nodejs.org, then double-click this file again."
  node -e 'process.exit(+process.versions.node.split(".")[0] >= 18 ? 0 : 1)' || fail "This Mac's Node.js is too old ($(node -v)). Install the LTS version from https://nodejs.org, then try again."
}

# The splat isn't in git (it's too big), so a new computer needs its own copy: from the folder above (where it sits on the PC),
# or else the online copy named in config.json. With "nodownload", only the first.
get_splat() {
  local name url
  name=$(node -e 'let s="";try{s=JSON.parse(require("fs").readFileSync("config.json","utf8")).splat||""}catch{}console.log(decodeURIComponent(s.split("?")[0].split("/").pop())||"kwong-home-merged.spz")')
  [ -s "$name" ] && return 0
  if [ -s "../$name" ]; then
    echo "Copying the splat into the site folder. This happens only once..."
    if cp "../$name" "$name.part" && mv "$name.part" "$name"; then return 0; fi
    rm -f "$name.part"
    fail "The copy did not finish. Check the free space on this disk, then try again."
  fi
  url=$(node -e 'try{const s=JSON.parse(require("fs").readFileSync("config.json","utf8")).splat||"";if(/^https?:\/\//.test(s))console.log(s)}catch{}')
  [ "$1" != "nodownload" ] && [ -n "$url" ] || fail "Could not find $name. Copy it into this folder from your PC, then try again."
  echo "There's no splat on this Mac yet, so this downloads the online copy (about 180 MB). This happens only once..."
  if curl -fL --progress-bar -o "$name.part" "$url" && mv "$name.part" "$name"; then return 0; fi
  rm -f "$name.part"
  fail "The download didn't work. Check that the splat is uploaded to Cloudflare, or copy $name into this folder from your PC."
}

# close an older copy of this server that still holds the port (only if it's Node), so this one is always the fresh one
free_port() {
  local pid
  for pid in $(lsof -nP -t -iTCP:"$PORT" -sTCP:LISTEN 2>/dev/null); do
    case "$(ps -p "$pid" -o comm= 2>/dev/null)" in *node*) kill "$pid" 2>/dev/null ;; esac
  done
  for _ in 1 2 3 4 5 6 7 8 9 10; do lsof -nP -t -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1 || return 0; sleep 0.2; done
}

# opens the page once the server answers: in Chrome if it's installed (what the site is tested in), otherwise the default browser
open_site() {
  local url="http://localhost:$PORT/$1"
  ( for _ in $(seq 1 75); do curl -s -o /dev/null "http://localhost:$PORT/" && break; sleep 0.2; done
    open -a "Google Chrome" "$url" 2>/dev/null || open "$url" ) &
}

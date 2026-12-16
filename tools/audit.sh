#!/usr/bin/env bash
# Safety checks for this repo. Run before every push; CI runs it too.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

REPO_RAW="https://raw.githubusercontent.com/dlir2404/shadow-config/"
MAIN_PREFIX="${REPO_RAW}main/"
HOMEPAGE="https://github.com/dlir2404/shadow-config"
# Vendored third-party scripts: may contain network code, but are locked by SHA-256 in UPSTREAM.md
VENDORED=("scripts/youtube-premium/override-response.js" "scripts/spotify-premium/override-response.js")

fail=0
err()  { echo "FAIL: $*"; fail=1; }
ok()   { echo "ok:   $*"; }
warn() { echo "WARN: $*"; }

# Which branch may script URLs point at, besides main?
# A test branch may point its own modules at itself (.../shadow-config/<branch>/...) so they can be tried on the phone
# before merging. On main, and in any pull request into main, every URL must point at main.
#   - pull request: the target branch (GITHUB_BASE_REF)
#   - push in CI:   the pushed branch (GITHUB_REF_NAME)
#   - locally:      the checked-out branch
if [[ -n "${GITHUB_BASE_REF:-}" ]]; then ref="$GITHUB_BASE_REF"
else ref="${GITHUB_REF_NAME:-$(git rev-parse --abbrev-ref HEAD 2>/dev/null || true)}"; fi
[[ -z "$ref" || "$ref" == "HEAD" ]] && ref="main"
BRANCH_PREFIX="${REPO_RAW}${ref}/"
[[ "$ref" == "main" ]] && echo "mode: main (every URL must point at main)" || echo "mode: test branch '$ref' (URLs may point at main or '$ref')"

# Strip the allowed raw prefix: https://raw.githubusercontent.com/.../<ref>/scripts/x.js -> scripts/x.js
repo_path() { local u="$1"; u="${u#"$BRANCH_PREFIX"}"; echo "${u#"$MAIN_PREFIX"}"; }

modules=(modules/*.module all.module)

# 1. Every URL in a module must point into this repo (regex patterns use "https:\/\/" so they don't match)
bad_urls=$(grep -HnoE 'https?://[^ ,"]+' "${modules[@]}" | grep -vF -e "$MAIN_PREFIX" -e "$BRANCH_PREFIX" | grep -vE ":${HOMEPAGE}\$" || true)
if [[ -n "$bad_urls" ]]; then
  if [[ $ref == main ]]; then err "URL points outside this repo, or at a test branch instead of main:"
  else err "URL points outside this repo, or at a branch other than main / $ref:"; fi; echo "$bad_urls" | sed 's/^/      /'
else ok "all URLs point into this repo"; fi

# 1b. On a test branch, list URLs that still point at the branch: they must point back at main before merging
if [[ "$ref" != "main" ]]; then
  test_urls=$(grep -HnoF "$BRANCH_PREFIX" modules/*.module | sort -u || true)
  if [[ -n "$test_urls" ]]; then
    warn "these modules point at branch '$ref', point them back at main before merging (a PR into main will FAIL):"
    echo "$test_urls" | sed 's/^/      /'
  fi
fi

# 2. Every script-path must exist in the repo
missing=0
for u in $(grep -hoE 'script-path=[^, ]+' "${modules[@]}" | sed 's#script-path=##' | sort -u); do
  p=$(repo_path "$u")
  [[ -f "$p" ]] || { err "script-path does not exist: $p"; missing=1; }
done
[[ $missing == 0 ]] && ok "every script-path has a file"

# 2b. Naming: label "<short>.<file>" must match the script file, and per-app modules must use scripts/<app>/
naming=0
for m in "${modules[@]}"; do
  app=$(basename "$m" .module)
  while IFS= read -r line; do
    label=${line%% =*}
    path=$(repo_path "$(grep -oE 'script-path=[^, ]+' <<<"$line" | sed 's#script-path=##')")
    file=$(basename "$path" .js)
    if [[ ! "$label" =~ ^[a-z]+\.[a-z]+(-[a-z]+)*$ || "${label#*.}" != "$file" ]]; then
      err "$m: label '$label' should be '<short app name>.$file'"; naming=1
    fi
    if [[ "$app" != "all" && "$path" != "scripts/$app/"* ]]; then
      err "$m: script-path '$path' should be under scripts/$app/"; naming=1
    fi
  done < <(grep -E '^[^#].*script-path=' "$m")
done
[[ $naming == 0 ]] && ok "script labels and folders follow the naming convention"

# 3. MITM hosts must be in allowed-hosts.txt
allowed=$(grep -vE '^[[:space:]]*(#|$)' tools/allowed-hosts.txt | tr -d '[:blank:]')
badhost=0
for h in $(grep -hE '^[[:space:]]*hostname[[:space:]]*=' "${modules[@]}" | sed 's/^[^=]*=//; s/%APPEND%//' | tr ',' '\n' | tr -d '[:blank:]' | sort -u); do
  [[ -z "$h" || "$h" == -* ]] && continue
  grep -qxF "$h" <<<"$allowed" || { err "unapproved MITM host: $h (add to tools/allowed-hosts.txt only if really needed)"; badhost=1; }
done
[[ $badhost == 0 ]] && ok "all MITM hosts are allowlisted"

# 4. No remote rules/modules (RULE-SET, #!include, policy-path, ...)
remote=$(grep -HniE '^(RULE-SET|DOMAIN-SET)|policy-path|#!include|external' "${modules[@]}" || true)
if [[ -n "$remote" ]]; then err "remote reference found:"; echo "$remote" | sed 's/^/      /'; else ok "no remote rule-set/include"; fi

# 4b. Every [Rule] in a module must REJECT: modules may block traffic, never route it (no DIRECT / PROXY / policy)
nonreject=$(awk '
  /^\[.*\][[:space:]]*$/ { sec = $0; next }
  sec ~ /^\[Rule\]/ && !/^[[:space:]]*(#|$)/ && toupper($0) !~ /,REJECT(-[A-Z0-9]+)?(,NO-RESOLVE)?[[:space:]]*$/ { print FILENAME ":" FNR ": " $0 }
' modules/*.module | head -10)
if [[ -n "$nonreject" ]]; then err "[Rule] that does not REJECT:"; echo "$nonreject" | sed 's/^/      /'; else ok "every [Rule] is a REJECT rule"; fi

# 4c. adblock.module is generated: its custom part must equal rules/adblock/custom.list, and its upstream part must
#     match the SHA-256 pinned in rules/adblock/UPSTREAM.md (so nobody edits the module by hand, or loses custom rules)
if [[ -f modules/adblock.module ]]; then
  ab=0
  custom_part=$(awk '/^# ===== END custom/{f=0} f; /^# ===== BEGIN custom/{f=1}' modules/adblock.module)
  [[ "$custom_part" == "$(cat rules/adblock/custom.list)" ]] || { err "modules/adblock.module is out of sync with rules/adblock/custom.list. Run: tools/update-adblock.sh"; ab=1; }
  want=$(grep -oE '[0-9a-f]{64}' rules/adblock/UPSTREAM.md 2>/dev/null | head -1)
  got=$(awk '/^# ===== END upstream/{f=0} f; /^# ===== BEGIN upstream/{f=1}' modules/adblock.module | shasum -a 256 | cut -d' ' -f1)
  [[ -n "$want" && "$got" == "$want" ]] || { err "upstream part of modules/adblock.module does not match rules/adblock/UPSTREAM.md (sha256 $got). Update only via tools/update-adblock.sh"; ab=1; }
  [[ $ab == 0 ]] && ok "adblock.module matches custom.list and the pinned upstream"
fi

# 5. Own scripts must not make network calls
is_vendored() { local f; for f in "${VENDORED[@]}"; do [[ "$1" == "$f" ]] && return 0; done; return 1; }
net=0
while IFS= read -r f; do
  is_vendored "$f" && continue
  if grep -nE '\$httpClient|\$task\.fetch|\bfetch\(|XMLHttpRequest|\beval\(|new Function' "$f" >/dev/null; then
    err "own script makes network calls / uses eval: $f"; grep -nE '\$httpClient|\$task\.fetch|\bfetch\(|XMLHttpRequest|\beval\(|new Function' "$f" | sed 's/^/      /'; net=1
  fi
done < <(find scripts -name '*.js' | sort)
[[ $net == 0 ]] && ok "own scripts make no network calls"

# 6. Vendored scripts must match the SHA-256 recorded in UPSTREAM.md next to them
for f in "${VENDORED[@]}"; do
  up="$(dirname "$f")/UPSTREAM.md"
  want=$(grep -oE '[0-9a-f]{64}' "$up" 2>/dev/null | head -1)
  got=$(shasum -a 256 "$f" | cut -d' ' -f1)
  if [[ -z "$want" ]]; then err "missing SHA-256 in $up"
  elif [[ "$want" != "$got" ]]; then err "$f was modified (sha256 $got, UPSTREAM.md says $want)"
  else ok "vendored sha256 matches: $f"; fi
done

# 7. JS syntax (if node is available)
if command -v node >/dev/null; then
  syn=0
  while IFS= read -r f; do node --check "$f" 2>/dev/null || { err "JS syntax error: $f"; syn=1; }; done < <(find scripts -name '*.js' | sort)
  [[ $syn == 0 ]] && ok "JS syntax valid"
else
  echo "skip: node not found, skipping JS syntax check"
fi

# 8. all.module must match a fresh build from modules/
if diff -q <(tools/build.sh --stdout) all.module >/dev/null; then ok "all.module is up to date"
else err "all.module is stale. Run: tools/build.sh"; fi

echo
if [[ $fail == 0 ]]; then echo "AUDIT PASSED"; else echo "AUDIT FAILED"; exit 1; fi

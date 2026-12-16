# Upstream: spotify-premium/override-response.js

This file is a **pinned, vendored copy** of a third-party script. It is not linked to upstream, so nothing upstream
changes can affect this repo. (`rewrite-request.js` next to it is our own rewrite, not vendored.)

| | |
|---|---|
| Source | https://github.com/app2smile/rules |
| Original file | `js/spotify-proto.js` |
| Commit | `e2c6f341eff294ce863658b95a490143183314b9` ("update", 2026-02-25) |
| Version header | `console.log(\`2026-02-25\`)` (line 4) |
| License | MIT (file kept unmodified) |
| SHA-256 | `2e6850e888d092905c766f0bbedc4b4afb9a712330970cc1265105d7fb4995d0` |

`tools/audit.sh` checks the SHA-256 above. If the file changes without updating this table, the audit fails.

## Review (2026-12-16)

- Line 1 is the minified protobuf.js library, line 2 the Spotify protobuf schema (JSON), lines 3+ the readable logic.
- Inside protobuf.js there is an `eval("require")` (its standard optional-module loader) and a `fetch` used only by
  `protobuf.load()`; the script never calls `load()`, it uses `Root.fromJSON`. No outbound requests.
- No URLs. Only uses `$request.url/method`, `$response.status/body`, `$notification.post` (local notification when
  the path doesn't match), `$done`.
- Logic: decodes `bootstrap/v1/bootstrap` and `user-customization-service/v1/customize` responses, overwrites
  `accountAttributes` with premium values (ads off, on-demand, offline, etc.), re-encodes.
- Known limitation (upstream): partial premium only; "Very high" audio quality can't be selected.

## Updating

1. Read the new upstream commits for `js/spotify-proto.js` and the diff (lines 3+ are readable).
2. Download **by commit SHA**:
   `curl -L -o /tmp/sp.js https://raw.githubusercontent.com/app2smile/rules/<SHA>/js/spotify-proto.js`
3. Review: `grep -oE 'https?://[^"\`]+' /tmp/sp.js | sort -u`, compare the readable part with the current file.
4. Overwrite, update Commit / Version header / SHA-256 / review date here, run `tools/audit.sh`.

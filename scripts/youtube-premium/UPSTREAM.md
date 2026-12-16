# Upstream: youtube-premium/override-response.js

This file is a **pinned, vendored copy** of a third-party script. It is not linked to upstream, so nothing upstream
changes can affect this repo.

| | |
|---|---|
| Source | https://github.com/Maasea/sgmodule |
| Original file | `Script/Youtube/youtube.response.js` |
| Commit | `65075cdb388fc5e3094afd7e7314c67b243f3525` ("#100 fix ad judgment", 2026-07-19) |
| Build header | `// Build: 2026/7/19 16:16:39` |
| License | Apache-2.0 (file kept unmodified) |
| SHA-256 | `f98483d5f5017514f82502253c0db5ce2d4ffb7839887aa2cadc22666f5a7f12` |

`tools/audit.sh` checks the SHA-256 above. If the file changes without updating this table, the audit fails.

## Review (2026-12-16)

- No hardcoded URLs/endpoints (the only URL is a protobuf-ts doc link inside an error message).
- The adapter class has a `fetch` helper (`$httpClient` / `$task.fetch`), but the main flow never calls it.
  With the current `argument` (`lyricLang`/`captionLang` = `off`) no outbound requests are made.
- It only decodes the protobuf responses from `youtubei.googleapis.com`, removes ads / Shorts / upload, and re-encodes them.
- It uses `$persistentStore` to cache config and ad state locally.

## Updating (only when YouTube breaks)

1. Look at the new upstream commits for the file and read the diff.
2. Download **by commit SHA**, not `master`:
   `curl -L -o /tmp/yt.js https://raw.githubusercontent.com/Maasea/sgmodule/<SHA>/Script/Youtube/youtube.response.js`
3. Review again: `grep -oE 'https?://[^"\`]+' /tmp/yt.js | sort -u`, and look for `$httpClient`, `$task`, `fetch(`, `eval(`.
4. Overwrite the file, update Commit / Build header / SHA-256 / review date here, then run `tools/audit.sh`.

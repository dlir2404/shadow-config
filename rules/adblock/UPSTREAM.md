# Upstream: Johnshall sr_ad_only (ad-block rule list)

The second part of `modules/adblock.module` is a pinned copy of this list. Our own rules live in
`custom.list` (first part) and are never touched by an upstream update.

| | |
|---|---|
| Repo | https://github.com/Johnshall/Shadowrocket-ADBlock-Rules-Forever |
| File | `sr_ad_only.conf` (branch `release`, nightly build) |
| Commit | `8c41bbc2600b905db4f668a8c2135cb18518cccd` (2026-12-15) |
| Rules | 57263, all `REJECT` |
| SHA-256 of the rule lines in the module | `ff6376ae065efcff36a2c2bf749422b5720e31153e6c240e15a5abd3cea1d526` |
| Reviewed | 2026-12-16 |

The SHA-256 covers the rule lines between the `BEGIN upstream` / `END upstream` markers of the module (comments
dropped, policy normalised to `REJECT`), not the raw upstream file. `tools/audit.sh` checks it.

## Update

```sh
tools/update-adblock.sh --latest   # or: tools/update-adblock.sh <commit sha>
git diff --stat; tools/audit.sh
```

The script refuses a list that contains anything but `REJECT` rules of type DOMAIN / DOMAIN-SUFFIX /
DOMAIN-KEYWORD / IP-CIDR / IP-CIDR6. Skim the diff for domains an app needs (false positives) before committing.

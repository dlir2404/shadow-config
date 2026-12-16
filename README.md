# shadow-config

Self-written, self-hosted Shadowrocket modules, collected in one place. **For learning, research and personal use only.**

## Install (one import for every app)

Shadowrocket → **Config** → **Modules** → **+**, paste:

```
https://raw.githubusercontent.com/dlir2404/shadow-config/main/all.module
```

Then enable **MITM**, generate and install the certificate, and trust it in iOS Settings → General → About →
Certificate Trust Settings.

Only want a single app (e.g. for debugging)? Import its module instead of `all.module`:

| App | What it does |
|---|---|
| Locket | Locket Gold (via RevenueCat) |
| Picsart | Picsart Pro |
| Spotify | Partial Premium: no ads, on-demand playback ("Very high" quality not available) |
| YouTube | YouTube Premium: ad blocking, background play, hides Shorts/upload |
| AdBlock | Blocks ads in every app, no MITM: our own rules (Meitu ad networks, Mintegral, Unity, ironSource, …) + the pinned [Johnshall](https://github.com/Johnshall/Shadowrocket-ADBlock-Rules-Forever) `sr_ad_only` list |

```
https://raw.githubusercontent.com/dlir2404/shadow-config/main/modules/locket-gold.module
https://raw.githubusercontent.com/dlir2404/shadow-config/main/modules/picsart-pro.module
https://raw.githubusercontent.com/dlir2404/shadow-config/main/modules/spotify-premium.module
https://raw.githubusercontent.com/dlir2404/shadow-config/main/modules/youtube-premium.module
https://raw.githubusercontent.com/dlir2404/shadow-config/main/modules/adblock.module
```

## Safety

- Every script lives in this repo. No module loads a script from another repo.
- The YouTube and Spotify response scripts come from [Maasea/sgmodule](https://github.com/Maasea/sgmodule) and
  [app2smile/rules](https://github.com/app2smile/rules), but are **pinned, vendored copies** locked by SHA-256. See
  [youtube-premium/UPSTREAM.md](scripts/youtube-premium/UPSTREAM.md) and
  [spotify-premium/UPSTREAM.md](scripts/spotify-premium/UPSTREAM.md).
- The ad-block rules are our own [custom.list](rules/adblock/custom.list) plus a **pinned copy** of the Johnshall
  `sr_ad_only` list (see [rules/adblock/UPSTREAM.md](rules/adblock/UPSTREAM.md)), never a remote rule-set. Every
  rule in every module is a REJECT rule: modules can block traffic, never route it.
- Only hosts listed in [tools/allowed-hosts.txt](tools/allowed-hosts.txt) can be MITM'd. CI runs `tools/audit.sh` on
  every push to block foreign URLs, unapproved hosts, scripts making network calls, and tampered vendored files.

Hosts currently MITM'd: `api.revenuecat.com`, `api.picsart.com`, `spclient.wg.spotify.com`, `*spclient.spotify.com`,
`*.googlevideo.com`, `www.youtube.com`, `s.youtube.com`, `youtubei.googleapis.com`.

## Development

```sh
tools/build.sh   # generate all.module from modules/*.module
tools/audit.sh   # safety checks, must PASS before pushing
tools/update-adblock.sh            # rebuild modules/adblock.module after editing rules/adblock/custom.list
tools/update-adblock.sh --latest   # pull the newest Johnshall ad-block list
git config core.hooksPath .githooks   # once per clone: audit after every merge, block push on FAIL
```

Conventions, adding an app and debugging: see [AGENTS.md](AGENTS.md).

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
| YouTube | Ad blocking, background play, hides Shorts/upload |

```
https://raw.githubusercontent.com/dlir2404/shadow-config/main/modules/locket-gold.module
https://raw.githubusercontent.com/dlir2404/shadow-config/main/modules/picsart-pro.module
https://raw.githubusercontent.com/dlir2404/shadow-config/main/modules/youtube-pro.module
```

## Safety

- Every script lives in this repo. No module loads a script from another repo.
- The YouTube script comes from [Maasea/sgmodule](https://github.com/Maasea/sgmodule) but is a **pinned, vendored copy**
  locked by SHA-256. See [scripts/youtube-pro/UPSTREAM.md](scripts/youtube-pro/UPSTREAM.md).
- Only hosts listed in [tools/allowed-hosts.txt](tools/allowed-hosts.txt) can be MITM'd. CI runs `tools/audit.sh` on
  every push to block foreign URLs, unapproved hosts, scripts making network calls, and tampered vendored files.

Hosts currently MITM'd: `api.revenuecat.com`, `api.picsart.com`, `*.googlevideo.com`, `www.youtube.com`,
`s.youtube.com`, `youtubei.googleapis.com`.

## Development

```sh
tools/build.sh   # generate all.module from modules/*.module
tools/audit.sh   # safety checks, must PASS before pushing
```

Conventions, adding an app and debugging: see [AGENTS.md](AGENTS.md).

# acreetion-chrome — AcreetionOS Fast Chrome

Strips stock Google Chrome down to an AcreetionOS "Fast" configuration and
dresses it in the Acreetion theme. Config-level only: no rebuild, no binary
patching — two files Chrome already knows how to read, plus a theme.

| Piece | Deployed to | Root? |
|---|---|---|
| `flags/chrome-flags.conf` | `~/.config/chrome-flags.conf` | no |
| `policies/acreetion-fast.json` | `/etc/opt/chrome/policies/managed/` | yes |
| `theme/` (packed to `theme.crx` at repo root) | installed once via `chrome://themes` | no |

## Install

```sh
./install.sh            # flags + pack theme
sudo ./install.sh       # also install the managed policy
```

Then restart Chrome and drag `theme.crx` into `chrome://themes`.

Verify:

- `chrome://version` → Command Line shows the flags
- `chrome://policy` → the `acreetion-fast` policies show as *Applied*

## What gets stripped, and why

**Flags** (`flags/chrome-flags.conf`, commented per group):

- first-run / default-browser nags — off
- background networking, component updates, domain-reliability, sync,
  crash reporter, client-side phishing checks, SB auto-update — off
- field-trial config — off (no A/B phone-home)
- `Translate`, `MediaRouter`, `OptimizationHints`,
  `OptimizationGuideModelDownloading`, `InterestFeedContentSuggestions`,
  `BackForwardCache`, `AutofillServerCommunication`,
  `CertificateTransparencyComponentUpdater`, `InferChromeLanguageFromNetwork`,
  `PrivacySandboxSettings4` — disabled as features

The Arch wrapper (`/usr/bin/google-chrome-stable`) sources the flags file and
every `.desktop` entry goes through that wrapper, so one file covers launches
from the menu, CLI, and app windows alike.

**Policy** (`policies/acreetion-fast.json`): metrics reporting, background
mode, translate, search suggestions, network prediction, browser signin,
autofill/payment server queries, default-browser registration, download-location
nag, shared calendar — all off.

> **Tradeoff — Safe Browsing is set to level 0 (off).** SB phones Google on
> navigations/downloads; `Acreetion Block` already does EasyList/EasyPrivacy
> blocking locally via declarativeNetRequest. Flip to `1` in the policy file
> if you'd rather keep standard Safe Browsing.

**Theme** (`theme/`): frame/toolbar `#0b0f0c`, text `#63ff9e` — the accent
from `acreetion-settings`. Icons are the Acreetion emblem, luminance-remapped
to the accent by `theme/make-icons.py`.

## Not touched

- The running Chrome profile — your six Acreetion extensions stay as installed.
- `acreetion-sync-lock.json` — this repo's policy is a separate file with no
  overlapping keys.
- The ungoogled-chromium drops (`~/helium-linux`, `~/titanium-browser-linux`).

## Uninstall

```sh
rm ~/.config/chrome-flags.conf
sudo rm /etc/opt/chrome/policies/managed/acreetion-fast.json
```

then remove the theme from `chrome://themes` and restart Chrome.

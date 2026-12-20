# ha-bleeding-edge - Home Assistant Bleeding Edge repository.
**Bleeding Edge Gentoo Overlay for Home Assistant**

https://www.home-assistant.io/ https://github.com/home-assistant/home-assistant

[![OS](https://img.shields.io/badge/OS-Gentoo%20Linux-blue)](https://www.gentoo.org/)
[![weekly commits](https://img.shields.io/github/commit-activity/w/tabascoz/ha-bleeding-edge)](https://github.com/tabascoz/ha-bleeding-edge/commits/)
[![pkgcheck](https://github.com/tabascoz/ha-bleeding-edge/actions/workflows/pkgcheck.yml/badge.svg)](https://github.com/tabascoz/ha-bleeding-edge/actions/workflows/pkgcheck.yml)
[![shellcheck](https://github.com/tabascoz/ha-bleeding-edge/actions/workflows/shellcheck.yml/badge.svg)](https://github.com/tabascoz/ha-bleeding-edge/actions/workflows/shellcheck.yml)
[![emerge-deps](https://github.com/tabascoz/ha-bleeding-edge/actions/workflows/emerge-deps.yml/badge.svg)](https://github.com/tabascoz/ha-bleeding-edge/actions/workflows/emerge-deps.yml)


This repository is based on the work of the excellent [HomeAssistantRepository](https://git.edevau.net/onkelbeh/HomeAssistantRepository) by onkelbeh.

## Goal

The primary goal of this overlay is to provide **bleeding-edge versions** of Home Assistant, with a strong focus on the `app-misc/homeassistant-full` package. This includes untested ebuilds that usually pull directly from the latest development branch or pre-release/beta versions of Home Assistant core and its dependencies, giving users access to the newest features and fixes as soon as they land upstream.

## Update #2 2026-11 

**⚠️ Important warning for all users of this overlay**

Home Assistant core has introduced a **hardcoded check** that prevents certain installation methods (including the type of OS-level / Core installations that this overlay maintains and supports) from running.

To keep this overlay functional, a **patch is applied** in the newer 2026.11* ebuilds that disables the relevant function in the Home Assistant code.

- This is a temporary workaround so that Gentoo / bleeding-edge Core installations continue to work.
- An upstream issue was raised here: https://github.com/home-assistant/core/issues/189454
- Please be aware that this is an unofficial patch. Future Home Assistant releases may break it again or change the check in ways that require further adjustments or may render Gentoo's method of installation totally useless. 
- The unsupported state was a decision HA dev took in 2025. At the time it was not clear that the goal would be to prevent non-supported installations from running. 
- Always keep backups of your configuration before updating.

## Update #3 2026-12 — `dev-python/orjson` is gone from this overlay

**⚠️ If you maintain your own venvs or ebuilds against this overlay, read this.**

`dev-python/orjson` carries four advisories published in December 2026 — CVE-2026-111182,
CVE-2026-111186, CVE-2026-111189 and CVE-2026-120506 — and **none of them is fixed in any
upstream release**: every one extends to 3.13.0, which is the newest version orjson has ever
published (Gentoo bug 988247). Gentoo has therefore masked `dev-python/orjson` *and its reverse
dependencies*, with removal scheduled for **2027-01-09**.

There is nothing to bump to, so this overlay stopped trying. I am now following the approach
Home Assistant core itself adopted
([home-assistant/core#197772](https://github.com/home-assistant/core/pull/197772)): replace the
library with [meteorjson](https://github.com/trailofbits/meteorjson), the Trail of Bits fork that
fixes these bugs, and keep pushing each package towards whatever its own upstream publishes —
either dropping the dependency or switching to meteorjson — as those releases land.

**What this means in practice, in two tiers:**

1. **Where upstream already acted, the package was updated.** A number of integration libraries
   now ship releases that removed orjson on their own; some switched to meteorjson, others to the
   stdlib `json` module, and one or two demoted it to an optional extra. Those are ordinary version
   bumps and are preferred over anything I could do by hand.
2. **Where upstream has not acted yet, the substitution is applied here.** Roughly sixty packages
   received an `-r1` revision that replaces `dev-python/orjson` with `dev-python/meteorjson` plus
   `dev-python/meteorjson-orjson`, the small compatibility shim that redirects every
   `import orjson` to meteorjson — including the imports inside dependencies that nobody has
   touched. The upstream package version is unchanged, which is exactly why these carry a revision
   instead of a bump: it is my decision, not an upstream release. meteorjson is a drop-in fork that
   keeps the orjson 3.13.0 API guarantee, so this should not bring problems, and it is the same move
   upstream projects such as `esphome-device-builder` have made themselves.

**Verified rather than assumed:** no ebuild in this repository requires `dev-python/orjson` in its
newest version; a from-scratch dependency resolve of `app-misc/homeassistant-full-2026.12.2-r3`
(675 packages) pulls **zero** orjson and does pull meteorjson and the shim; and every installed
module of the affected packages imports correctly with the original orjson **physically removed**
from the system, resolving to meteorjson.

**Things you should know:**

- **Keywording.** meteorjson is a Rust extension keyworded `~amd64 ~arm64` in Gentoo, so the
  affected packages can no longer be stable on `amd64`/`arm64`, and `arm`/`x86` support is dropped
  for them until meteorjson gains those architectures. On `~amd64` installs nothing changes.
- **Inside existing installs, wheel metadata still says `orjson`.** Ebuild dependencies cannot
  rewrite bytes inside a built wheel, so if you create venvs with `pip`/`uv` from
  `requirements.txt` you can still pull the real, vulnerable orjson back in. The fork documents the
  fix for this: `pip install "meteorjson[orjson]"`, and for uv a
  `[tool.uv] exclude-dependencies = ["orjson"]` entry in your project.
- **Older ebuilds in this repo still name orjson.** They are kept on purpose because older
  `homeassistant-full` versions pin them exactly; they will be cleaned up progressively.
- **This is a stopgap with an end date.** meteorjson is explicitly a temporary fork, maintained
  only until **2027-05-31**, and its own metadata still says *Alpha*. The long-term correct outcome
  is that every one of these libraries drops the dependency or stdlib-ises it; I would rather move
  packages onto their upstreams' own fixes than keep substituting here, and I will switch each one
  over the moment such a release exists.

If an update suddenly reports an unsatisfiable `dev-python/orjson` dependency, that is a package
whose substitution has not landed yet — please open an issue and I will handle it.

## Important Notes

- **Bleeding-edge means unstable**. These versions may introduce bugs, breaking changes, incomplete features, or dependency conflicts.
- **Testing is encouraged, use in production at your discretion **. Always create full backups of your Home Assistant configuration and database before installing or updating packages from this overlay.

## Maintenance

Most of the current HA components are translated in USE flags. I'll implement new flags **as time permits**. Contributions, bug reports, suggestions, and pull requests are very welcome!

## Current USE Flags (homeassistant-full)

The `homeassistant-full` ebuild includes an extensive set of USE flags for optional integrations. The list below represents the flags that are currently available and **tested** in my own setup:

aemet androidtv androidtv_remote apple_tv backup bluetooth bthome camera cast co2signal deluge ecowitt esphome ffmpeg forecast_solar frontend fully_kiosk go2rtc google google_assistant_sdk google_cloud google_generative_ai_conversation google_photos google_translate google_weather growatt_server home_connect html5 ibeacon influxdb inkbird iperf3 ipma ipp isal lg_soundbar lg_thinq luci marytts matter meteoalarm meteoclimatic mobile_app mqtt network notify_events ollama omie onvif open_meteo openai_conversation openexchangerates openweathermap otp ping profiler proxy pushover pvoutput python_script recorder rest roborock samsungtv shelly smartthings speedtestdotnet spotify sql stream systemd tasmota tesla_fleet teslemetry thread todoist tomorrowio tts tuya ubus upnp usb utility_meter version victron_ble weatherkit xiaomi_aqara xiaomi_ble xiaomi_miio zeroconf

> Homeassistant package is being maintained with all integrations and their correct dependency requests as per upstream. Some dependencies have been bumped or downgraded to either keep compatibility with Gentoo and/or to test new functionality. 
> 

Overlay is tested with Python 3.14 only. Should also work with 3.13.  

### The `test` flag

`USE=test` installs Home Assistant's development tooling (`pytest`, `mypy`, `syrupy`, `coverage`, …), so two things are worth knowing before you enable it:

- **It does not run the test suite.** HA's source tarball ships its `tests/` tree without `conftest.py`, so pytest cannot collect it from an sdist — upstream runs the suite from a git checkout instead. The ebuild installs the tools and prints that fact at merge time rather than pretending to run tests it cannot run.
- **`USE=test` needs only `::gentoo` and this overlay; running the suite needs `::guru`.** Upstream's `requirements_test.txt` asks for `pipdeptree` **4.x**, which is a Rust extension built with `meson-python` and the `nab` family — packaged in [`::guru`](https://github.com/gentoo/guru), not in `::gentoo` and not here. This overlay therefore carries `dev-python/pipdeptree-2.26.1`, the last pure-Python release. To work on HA the way upstream does, add `::guru` and use a git checkout of `core`.

The `test?` dependencies are deliberately **unpinned**. A pinned dev dependency that this overlay does not carry makes the entire package unsatisfiable — portage then skips the version silently instead of failing — and upstream's dev pins move every release.

## Installation

Add the overlay to your system:

1. run

```
eselect repository enable ha-bleeding-edge
```


2. Sync the overlay(s):

```
emaint sync -r ha-bleeding-edge
```
optionally (recommended) run:
```
emerge --sync
```

3. Install or upgrade Home Assistant:

```
emerge -av app-misc/homeassistant-full
```

> **Keyword note:** this overlay's packages are `~amd64` (testing) keyworded — a plain `emerge` will refuse masked keywords. Allow them first, per package:
>
> ```
> echo "app-misc/homeassistant-full ~amd64" > /etc/portage/package.accept_keywords/ha-bleeding-edge
> ```
>
> or overlay-wide: `echo "*/*::ha-bleeding-edge ~amd64" > /etc/portage/package.accept_keywords/ha-bleeding-edge`.

Stay on the cutting edge — but test thoroughly! This overlay is inspired by and heavily based on the outstanding work in [onkelbeh/HomeAssistantRepository](https://github.com/onkelbeh/HomeAssistantRepository). Full credit to the original maintainers and all contributors.

## Extra-ebuilds

Some ebuilds present are not direct dependency of HA or it's depenency chain. They are here to support popoular community-based extensions, such as: 

- Grott: https://github.com/johanmeijer/grott
- Ha-llmvision: https://github.com/valentinfrlch/ha-llmvision
- Midea-ac-py: https://github.com/mill1000/midea-ac-py
- Esphome: https://esphome.io/
- Solcast: https://github.com/BJReplay/ha-solcast-solar
- Neakasa: https://github.com/timniklas/hass-neakasa
- Tuya-local: https://github.com/make-all/tuya-local
- Frigate: https://github.com/blakeblackshear/frigate-hass-integration

( may do ebuilds for them) 



## Update #1 2026-05

- Heavily cleaned up and tested wider range of useflags and successfull installation, so expect more stuff to work. Mind that is virtually impossible for me to test all their functionality. 
- Synced useflags with 2026.5.1 version, removed old stuff and updated their dependencies.
- some packages are pinned to more updated versions than HA. 

Current all-tested flags are: aemet androidtv androidtv_remote apple_tv backup bluetooth bthome camera cast co2signal deluge ecowitt esphome ffmpeg forecast_solar frontend fully_kiosk go2rtc google google_assistant_sdk google_cloud google_generative_ai_conversation google_photos google_translate google_weather growatt_server home_connect html5 ibeacon influxdb inkbird iperf3 ipma ipp isal lg_soundbar lg_thinq luci marytts matter meteoalarm meteoclimatic mobile_app mqtt network notify_events ollama omie onvif open_meteo openai_conversation openexchangerates openweathermap otp ping profiler proxy pushover pvoutput python_script recorder rest roborock samsungtv shelly smartthings speedtestdotnet spotify sql stream systemd tasmota tesla_fleet teslemetry thread todoist tomorrowio tts tuya ubus upnp usb utility_meter version victron_ble weatherkit xiaomi_aqara xiaomi_ble xiaomi_miio zeroconf



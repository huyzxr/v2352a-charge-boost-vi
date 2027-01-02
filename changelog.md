## v4.4.2-z9turbo-80w (44200) — Glasmio iOS 27 Liquid Glass WebUI Redesign

- **Complete Glasmio (iOS 27 Liquid Glass) visual system (`webroot/index.html`)**:
  - Rebuilt palette, typography, and curvature directly from the **NEORUAA/Glasmio** design system: `#F2F2F6` Light / pure OLED `#000000` Dark grouped canvas, continuous `26px` cards, sentence-case section titles, Glasmio `#0088FF` / `#0091FF` accent, multi-rim optical Liquid Glass specular bevels, and a progressive scroll-edge top blur header with a floating `[EN | Theme]` glass toolbar pill and detached status orb.
- **Authentic Glasmio controls & lens interactions**:
  - **Glasmio Switch (`63×28px` track, `37×24px` elongated pill thumb)** and **Glasmio Slider (`38×24px` elongated thumb)** that lift and deform into clear refractive glass lenses on press/drag.
  - **Floating `62px` Liquid Glass Tab Bar** with a GPU-composited sliding glass lens pill (`translate3d`) supporting both spring tap pulses and continuous finger-drag tab switching.
  - **Capsule Glass & Glass Prominent buttons** (`50px` primary/Turbo actions), full-capsule segmented controls, `38px` floating Liquid Glass language sheets with grabber handle & circular close orb, and `34px` alert dialogs with capsule action buttons.
- **Preserved all hardware & 3D features**: keeps the inline transparent 360° 3D iQOO Z9 Turbo with `448×995` HD `INTER_AREA` live screen mirror, live GitHub author avatar, 4-language switching (`EN / VI / RU / ZH`), and fixed browser preview tab switching so demo mode never triggers connection errors.

## v4.4.1-z9turbo-80w (44100) — Razor-Sharp HD 3D Screen Mirror (448×995 INTER_AREA + 16× Anisotropic Mipmaps)

- **6.2× sharper native downsampling (`core/bin/scr_snap`, ~5 KB freestanding ARM64)**:
  - Upgraded from `180×400` nearest-neighbor to **exact 2D separable `INTER_AREA` box-filtered `448×995`** — an exact 1:1 pixel match to the `1024×1024` 3D OLED screen UV rect (`x=10..458, y=12..1007`), preserving crisp 1px borders and tiny status bar text in just **~17 ms** CPU/write while keeping FNV-1a unchanged-frame skipping (`exit 2`).
- **Full `1024×1024` WebGL texture with trilinear mipmaps, 16× anisotropy & zero-copy GPU upload**:
  - Restored `1024×1024` screen texture resolution and enabled **hardware trilinear mipmaps (`FILTER_LINEAR_MIPMAP_LINEAR`) + `16×` anisotropic filtering**, eliminating text shimmer and oblique-angle blur in both the inline Home card and fullscreen 360° view.
  - Added **zero-copy `gl.texSubImage2D` + `gl.generateMipmap`** directly from off-main-thread `createImageBitmap()` (`0.7–3.3 ms` on main thread, bypassing Canvas2D copy completely) plus latest-frame coalescing so 120Hz touch & scrolling remain silky smooth.

## v4.4.0-z9turbo-80w (44000) — Ultra-Fast Native 3KB 3D Screen Mirror (Zero UI Jank)

- **Native 3 KB freestanding ARM64 downsampler (`core/bin/scr_snap`)**:
  - Pipes raw `/system/bin/screencap` RGBA directly in RAM (`1 MB` pipe + `256 KB` buffer, completely eliminating `screencap -p` software zlib PNG compression) and writes an uncompressed `180×400` BMP atomically (`~122 ms` end-to-end vs `~1930 ms` before — over **10× faster**).
  - Built-in FNV-1a pixel-hash diffing (`exit 2` when unchanged) skips disk writes, WebView fetches, and GPU uploads completely while the screen is static.
- **Zero-jank WebGL & 120Hz touch optimization**:
  - Switched the 3D OLED screen texture from `1024×1024` (`4 MB`) to **`512×512` (`1 MB`, 4× faster GPU upload)** with off-main-thread decoding via `fetch()` + `createImageBitmap()`.
  - Adaptive burst cadence (`75 ms` right after interaction → `380 ms` idle) plus automatic capture deferral while actively scrolling or orbiting the 3D phone so 120Hz touch remains butter-smooth (with automatic fallback to `screencap -p` if needed).

## v4.3.9-z9turbo-80w (43900) — Live Real-Screen Mirror on 3D Phone & Clean Aura-Free Look

- **Live Real-Screen Mirroring on the 3D iQOO Z9 Turbo OLED display**:
  - Maps the real device screen directly onto the 3D phone's OLED display (`屏幕` UV, upright `flipY=false`, preserved across all 3 official colors) via KernelSU `screencap` (~320ms on Snapdragon 8s Gen 3, with automatic base64 fallback).
  - Auto-pauses completely (`0% CPU / 0% GPU`) when hidden, scrolled off-screen, or switching tabs; browser preview dynamically mirrors the active WebUI theme and live charging stats.
- **Clean transparent 3D presentation**: removed the charging aura effect for a clean, distraction-free iOS 18 Liquid Glass look while preserving English defaults across `module.prop`, GitHub Pages, and WebUI, plus the real-time GitHub author avatar (`huyzxr`).

## v4.3.8-z9turbo-80w (43800) — English Default for GitHub, Module Info & WebUI

- **English set as the default language everywhere**:
  - Updated module metadata (`module.prop` name, description, and release notes), Action menu (`action.sh`), diagnostic exporter (`logdump.sh`), GitHub `README.md`, `changelog.md`, GitHub Pages (`docs/index.html`), and WebUI (`webroot/index.html` / `docs/webui.html`) to default to **English**.
  - Full 4-language support (**EN / VI / RU / ZH**) remains instantly switchable on both GitHub Pages and the iOS 18 Liquid Glass WebUI.
- **Clean language persistence (`vfcs_ios_lang_v2`) & preview polish**:
  - Bumped WebUI/landing language storage key to `vfcs_ios_lang_v2` and stopped overwriting `localStorage` on default landing load so returning visitors cleanly receive the new English default unless they explicitly select another language.
  - Localized the WebUI browser-preview charging aura simulator button across all 4 languages and ensured switching languages in preview preserves the simulator control.
  - Completed English/Russian/Chinese translations for all remaining backend `why_inactive` and `health` diagnostic messages.

## v4.3.7-z9turbo-80w (43700) — Minimalist 3D Charging Aura + Live GitHub Author Avatar

- **Minimalist iOS 18 charging aura around the 3D iQOO Z9 Turbo model**:
  - Activates automatically upon plug-in (both on the Home card and in fullscreen view) with a soft breathing ambient glow and subtle rotating studio rim light.
  - Shifts color naturally based on live kernel wattage: **Ice Blue** (`Detecting`) → **Apple Battery Green** (`Fast Charging`) → **Emerald-Teal** (`Turbo 80W ≥ 45W`), and turns off completely (`0% GPU`) when unplugged.
- **Live GitHub author avatar (`huyzxr`)**:
  - The **About & Author** card dynamically loads the latest avatar from GitHub (`github.com/huyzxr.png?size=160`), auto-refreshing every 5 minutes and on foreground resume, with a smooth gradient `H` fallback offline.

## v4.3.6-z9turbo-80w (43600) — Inline Transparent 360° 3D Viewer on Home (PlayCanvas WebGL)

- **Official 360° 3D iQOO Z9 Turbo model embedded directly on Home**:
  - Compact `112 × 172px` interactive 3D phone sits next to the **iQOO Z9 Turbo** title on the device card — auto-loads and gently rotates on launch, drag to orbit 360° immediately.
  - **100% transparent background (`alpha: true` + `color-scheme: light dark`)**: hides the skybox background layer (`LAYERID_SKYBOX`) while keeping IBL cubemap reflections so metallic/glass PBR surfaces float cleanly over Liquid Glass cards in both Light and Dark themes.
  - **Quick inline controls**: 3 official colorway dots (**Mountain Green · `山野青`**, **Starburst White · `星芒白`**, **Midnight Black · `曜夜黑`**), **180° Flip**, and **Fullscreen Expand** (reuses a single WebGL session with no reload, adding a Live Wattage / SOC / Temp HUD).
- **Lightweight & battery/GPU-friendly**: streams directly from official Vivo CDN (30-day cache, ~240 KB `.zip`); automatically pauses WebGL (`autoRender = false` → `0% GPU`) when scrolled out of view, switching tabs, or backgrounded.

## v4.3.5-z9turbo-80w (43500) — Eliminated Stale % / Temp Ping-Pong

- **Blocked stale cached `status.json` from overwriting live readings (`100% / 34.0°C ↔ 55% / 39.9°C`)**:
  - Added a **monotonic timestamp (`ts`) guard** in both `fetchData()` and `applyData()` so older cached snapshots can never overwrite fresher live telemetry.
- **Auto-refresh `status.json` inside `vfcs_boost getjson`**: every `getjson` invocation atomically refreshes `status.json` so the cache never stays frozen for hours.
- **Zero-fork, zero-stderr `LIVE_SYSFS_CMD` & bogus `0°C` filtering**: pure builtin `for` + `read -r` loop with silent handling of missing optional nodes, throttled 60s background refresh while unplugged, instant `~20ms` live kernel overlay, and filtering of bogus `0` temperature readings in `_normTemp10()`.

## v4.3.4-z9turbo-80w (43400) — Zero-Flicker Debounce & Smooth "Detecting" UI State

- **Eliminated `"Charger Unplugged"` ↔ wattage flickering on plug-in**:
  - Added WebUI **Zero-Flicker Debounce (`stabilizeUiData`)**: requires **3 consecutive unplugged ticks** during the first `10s` of FlashCharge `5V → 9V/11V` handshaking (and **2 ticks** once steady), while preventing stale caches from reverting to unplugged.
  - Added a **`1s` re-confirmation check** in the `vfcs_boost` daemon before declaring unplug so brief handshake drops never write bogus `online: 0`.
- **Smooth iOS-style `"Detecting"` state (4 languages `EN` / `VI` / `RU` / `ZH`)**:
  - Displays a breathing **`Detecting`** indicator with a subtle blue banner while current is still ramping (`< 1.5W`), and holds the last valid wattage for up to `4s` across transient 1-tick sensor dips.
- **Fixed `readLiveSysfs()` for V2352A hardware**: reads `/sys/class/cms_class/fastchg_current_now` (instead of nonexistent `ibus`), raises timeout to `4.5s`, and never treats negative discharge current (`-0.48A`) as charging power.

## v4.3.3-z9turbo-80w (43300) — Instant Charger Detection (<1–2s) & 1s Live WebUI (~20ms)

- **Ended 5–25s wait times after plugging in**:
  - **Screen-aware adaptive idle polling** in `vfcs_boost`: sleeps **`2s`** when screen is ON (down from `20s`) and **`5s`** when screen is OFF, with early `usb/present=1` + `VBUS >= 3.5V` detection (OTG-safe).
  - **Fixed 20s sleep right after plug-in**: `rc=4` while plugged in and `rc=8` (protocol negotiating) now retry every **`1s`** to inject `DCHG_FCC` immediately.
  - **Immediate `status.json` flush on state changes**: removed the 5-cycle (`10s`) delay on plug/unplug or current/thermal transitions, and lowered steady flush interval from `10s` to `4s`.
  - **`<20ms` `SIGUSR1` wakeup + 0-fork optimizations**: trapped `SIGUSR1` to wake `sleep_wait` instantly, cached board `thermal_zone` path in `.tzcache`, and switched sysfs readers to shell builtin `read -r` (0-fork).
- **Direct 1-second kernel telemetry in WebUI (~20ms)**:
  - Lowered `CACHE_MAX_AGE` from `90s` to `12s` and added parallel `readLiveSysfs()`, displaying live Power / Voltage / Current / Temp in `<1s` in sync with Dynamic Island (auto-pauses at `0% CPU` when hidden).

## v4.3.2-z9turbo-80w (43200) — Fixed 6W ↔ 60W Sawtooth Oscillation

- **Fixed false unplugs in `read_online_fast()`**: checks `usb/online` & `wireless/online` (0-fork) before `battery/status`, preventing brief `DCHG_NTC_EVENT` `"Not charging"` blips at `46.8°C` from resetting `DCHG_FCC` and triggering a `20s` sleep loop.
- **Calibrated `Turbo 80W` battery thermal curve (`BATT_THERM_PROF=1`) below vivo's `46.8°C` NTC cliff**: gently steps down at `45.0°C` (`10500 mA`) and `46.2°C` (`8500 mA`), stops at `48.5°C`, and recovers in `10s` at `43.5°C` — sustaining steady **`45–60W`** instead of slamming into `46.8°C` and dropping to `6W`.

## v4.3.1-z9turbo-80w (43100) — Fixed V2352A Protocol Drop + Call Fast-Charge Bypass

- **Fixed `protocol_ready()` node read order (`rc=8`)**: reads `/sys/class/vfcs_class/chg_protocol_support` (`0x3f`) before `debug_chg_protocol_support` (`0x0`) and checks `cms_class/fastchg_is_ok=1`, preventing false `DCHG_FCC` releases during momentary USB voltage dips.
- **Fixed false `rc=4` ("Not charging") during Charge Pump switching**: cross-checks input wattage `>= 3W` and `fastchg_current_now >= 300 mA` before releasing `DCHG_FCC`.
- **Added `Keep Fast Charge During Calls` (`CALL_BYPASS`) toggle & `calling_state=1` warning**: alerts on Home when voice/VoIP calls cause OriginOS to throttle 80W down to `12–16W`, with an optional toggle that clears only `calling_state` while retaining 100% of hardware thermal/OVP/PMIC protections (off by default).
- **Fixed missing `confirm` translation key** in the Turbo 80W disable dialog across all 4 languages.

## v4.3-z9turbo-80w (43000) — Turbo 80W Unlock & 3 Battery Thermal Profiles

- **Solved early 41–42°C throttling with 3 selectable battery thermal profiles (`BATT_THERM_PROF`)**:
  - **Safe (Stock):** `40.5–43.0°C` (`CAP_A=9720 mA`, `CAP_B=5765 mA`)
  - **Turbo 80W (Default):** `45.0–49.5°C` (`CAP_A=13500 mA`, `CAP_B=10500 mA`, recovers at `43.5°C`)
  - **Cooler / Max:** `47.5–51.0°C` (`CAP_A=14100 mA`, `CAP_B=11720 mA`, recovers at `45.5°C`)
- **Unlocked Current Overclock (`CAL_OC`) up to `17500 mA`** in WebUI with quick-pick `15600 / 16500 / 17500 mA` chips for SOC segments.
- **1-tap `Turbo 80W Mode` preset card** on the **Charge** tab (`vfcs_boost turbo80 on|off`).
- **Fixed `set_cal()` validation order** to load `CAL_OC` before checking `cal_max`, allowing SOC segments > `14100 mA` to save properly.
- **Preserved 100% Play Integrity Clean** (`0` `/system` mounts, `unshare -m` private `debugfs` isolation) and iOS 18 Liquid Glass 4-language UI.

## v4.2-z9turbo-ios (42000) — Pure Dedicated iQOO Z9 Turbo (V2352A) Build

- **Dedicated V2352A engine (`Snapdragon 8s Gen 3`)**: removed generic multi-device HAL layers for maximum speed, lowest latency, and exact native `DCHG_FCC` + `14100 mA` DT alignment.
- **Hardened Play Integrity Clean `_dbg_mount()`**: full `busybox` and `toybox` support (`--make-rprivate` / `-o rprivate`) inside `unshare -m`, paired with `core/bin/vfcs_boost` + `skip_mount`.
- **iOS 18 Liquid Glass · 4-Language UI (`EN` / `VI` / `RU` / `ZH`)** with Author & GitHub card in WebUI.
- **Automatic cleanup** of legacy multi-device temp files (`.vivo_orig` / `.univ_orig`) during upgrade.

## v3578-vi-ios-ml3 (35786)

- Added Author (`huyzxr`) & GitHub links in WebUI, `action.sh`, and `module.prop`.
- Fixed WebUI freeze caused by local variable `var tr` shadowing `_tr()`.
- Built-in 4-language support (`VI` / `EN` / `RU` / `ZH`) in iOS 18 Liquid Glass UI.

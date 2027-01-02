<div align="center">

# ⚡ iQOO Z9 Turbo (V2352A) Charge Boost
### **Turbo 80W Edition · Pure V2352A Engine · Glasmio Liquid Glass UI · 4 Languages (EN / VI / RU / ZH) · Play Integrity Clean**

<p>
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/">
    <img src="https://img.shields.io/badge/Live%20Website-huyzxr.github.io-007AFF?style=for-the-badge&logo=apple&logoColor=white" alt="Live Website"/>
  </a>
  <a href="https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest">
    <img src="https://img.shields.io/badge/Release-v4.4.2--z9turbo--80w-FF9500?style=for-the-badge&logo=github&logoColor=white" alt="Latest Release"/>
  </a>
  <img src="https://img.shields.io/badge/Device-iQOO%20Z9%20Turbo%20(V2352A)-FFB800?style=for-the-badge" alt="iQOO Z9 Turbo"/>
  <img src="https://img.shields.io/badge/Play%20Integrity-Clean-30D158?style=for-the-badge&logo=googleplay&logoColor=white" alt="Play Integrity Clean"/>
</p>

<p>
  <b>English</b> · <b>Tiếng Việt</b> · <b>Русский</b> · <b>简体中文</b> · by <b>huyzxr (Huy)</b>
</p>

<p>
  Dedicated <b>Turbo 80W fast-charge boost module engineered exclusively for iQOO Z9 Turbo (V2352A · Snapdragon 8s Gen 3 · 80W FlashCharge)</b> on KernelSU / SukiSU / APatch / Magisk.<br/>
  Directly injects the native <code>DCHG_FCC</code> voter, unlocks <b><code>17500 mA</code> overclocking</b> + <b>3 battery thermal profiles (<code>43°C / 49.5°C / 51°C</code>)</b> + <b>1-tap Turbo 80W</b>, paired with an <b>iOS 18 Liquid Glass 4-language WebUI</b> and <b>100% Play Integrity Clean</b> architecture.
</p>

<p>
  <a href="https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest/download/v2352a_charge_boost_v4.4.2_z9turbo_80w.zip"><b>⬇️ Download Turbo 80W v4.4.2 (.zip)</b></a>
  &nbsp;·&nbsp;
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/"><b>🌐 Website &amp; Live iOS WebUI Preview</b></a>
  &nbsp;·&nbsp;
  <a href="https://huyzxr.github.io/v2352a-charge-boost-vi/webui.html"><b>📱 Open Fullscreen WebUI</b></a>
</p>

</div>

---

## ✨ Highlights in `v4.4.2-z9turbo-80w`

| Feature | Details |
|---|---|
| **Glasmio iOS 27 Liquid Glass UI (`v4.4.2`)** | Full WebUI redesign inspired by **NEORUAA/Glasmio**: `#F2F2F6` / OLED `#000000` grouped canvas, continuous `26px` cards, progressive scroll-edge top blur + floating glass toolbar pill, **`63×28` Glasmio switches & `38×24` lens-lift slider**, capsule Glass / Glass Prominent buttons, `38px` floating modal sheets, `34px` capsule-button alerts, and a **floating `62px` Liquid Glass tab bar** with spring-gliding & finger-draggable lens indicator. |
| **HD Native 3D Screen Mirror (`v4.4.1`)** | Freestanding **~5 KB ARM64 native helper (`core/bin/scr_snap`)** pipes raw `screencap` in RAM using exact 2D separable `INTER_AREA` downsampling to **`448×995`** (exact 1:1 match to the `1024×1024` 3D OLED UV rect, ~17 ms CPU/write, FNV-1a unchanged-frame skip) + **zero-copy `gl.texSubImage2D` (`<3.3 ms`)** + **hardware trilinear mipmaps & `16×` anisotropic filtering** + off-main-thread `createImageBitmap()` & scroll/drag deferral for crisp visuals at locked 120Hz fluidity. |
| **English Default & Live GitHub Avatar (`v4.3.8`)** | Default language is **English** across module name & metadata (`module.prop`, `action.sh`, `logdump.sh`), GitHub README/changelog, GitHub Pages, and WebUI (instant 4-language switch **EN / VI / RU / ZH**), plus live-synced **GitHub author avatar (`huyzxr`)**. |
| **Inline 360° 3D Model Viewer (`v4.3.6`)** | Displays an interactive transparent-background **360° 3D iQOO Z9 Turbo** model right on the Home device card (official Vivo PlayCanvas WebGL, cached 30 days, lightweight ~240 KB zip). Drag to spin 360°, switch **3 official colorways** (Mountain Green / Starburst White / Midnight Black), flip 180°, expand fullscreen with Live HUD, and auto-pause (`0% GPU`) when hidden. |
| **Instant Plug Detection & 1s WebUI (`v4.3.3–v4.3.5`)** | Detects plug-in within **`0.5–2s`** (smart `2s` screen-on / `5s` screen-off polling + `<20ms` `SIGUSR1` wakeup + `1s` handshake retry). WebUI polls live kernel sysfs every **`1 second`** (`~20ms`) with zero-flicker debounce and monotonic stale-cache protection. |
| **1-Tap Turbo 80W Mode** | Single-tap **Enable Turbo 80W** card on the **Charge** tab: switches to **Aggressive**, unlocks **`17500 mA` OC**, selects the **Turbo** battery thermal curve, and sets stop threshold to **`95%`** (1-tap revert to stock `14100 mA` DT anytime). |
| **3 Custom Battery Thermal Profiles** | Eliminates aggressive `41–42°C` stock throttling: pick directly in WebUI between **Safe (`40.5–43.0°C`)**, **Turbo 80W (`44.5–48.5°C`, default)**, and **Cooler (`47.5–51.0°C`)**. |
| **Current Ceiling Overclock (`CAL_OC` 17500 mA)** | WebUI `CAL_OC` switch lifts the limit from `14100 mA` (DT) up to **`17500 mA`** to approach **75–80W** real input at low SOC (<50%) with the genuine 80W FlashCharge charger & cable. |
| **Pure Native V2352A Core** | Injects directly into **`DCHG_FCC`** (`pmic-votable`) with zero multi-device abstraction overhead, keeping `9–11V` Charge Pump negotiation rock-solid. |
| **iOS 18 Liquid Glass UI** | Translucent glass header, Apple Battery Health-style Power & Thermal card, 2×2 real-time telemetry widgets, floating glass capsule tabs, iOS Slider, Dynamic Island toasts, **EN / VI / RU / ZH** instant switcher, and **Auto / OLED Dark / iOS Light** themes. |
| **100% Play Integrity Clean** | **Zero `system/` folder** (uses `core/bin/vfcs_boost` + `skip_mount` + `customize.sh`) → **0 `/system` overlay mounts**. Isolates `debugfs` inside a **private mount namespace** (`unshare -m` + `rprivate`) so `/sys/kernel/debug` never leaks to `/proc/1/mountinfo`. |

---

## 🔬 Calibrated Specs on iQOO Z9 Turbo (`V2352A`)

- **Target Device:** iQOO Z9 Turbo (`V2352A`) · Snapdragon 8s Gen 3 (`SM8635`) · 80W FlashCharge (`11V / 7.3A`)
- **Current Ceiling:** Stock DT **`14100 mA`** (`vivo,fchg-curr-max-ma`) · Overclock **`17500 mA`** (`CAL_OC=1`)
- **PMIC Voter Channel:** `DCHG_FCC` (`/sys/kernel/debug/pmic-votable/DCHG_FCC`)
- **Board Thermal Protection:** `65.0°C → 79.0°C` (configurable in WebUI)
- **Battery Thermal Protection (3 Profiles):**
  - `0` **Safe (Stock):** `40.5 / 41.0 / 42.0 / 43.0°C` (`CAP_A=9720 mA`, `CAP_B=5765 mA`)
  - `1` **Turbo 80W (Default):** `44.5 / 45.0 / 46.2 / 48.5°C` (`CAP_A=10500 mA`, `CAP_B=8500 mA`)
  - `2` **Cooler / Max:** `47.5 / 49.0 / 50.0 / 51.0°C` (`CAP_A=14100 mA`, `CAP_B=11720 mA`)
- **Stock Restore:** `force_active=0` + `fchg_fcc_ma=0`

---

## 📦 Installation & How to Reach Near-80W Charging

1. Download **[`v2352a_charge_boost_v4.4.2_z9turbo_80w.zip`](https://github.com/huyzxr/v2352a-charge-boost-vi/releases/latest/download/v2352a_charge_boost_v4.4.2_z9turbo_80w.zip)** (or tap **Update** directly via `updateJson`).
2. Open **KernelSU / SukiSU / APatch / Magisk** → **Modules** → flash the `.zip`.
3. **Reboot your device** (required).
4. Open **WebUI** → go to the **Charge** tab → tap **Enable Turbo 80W** (1-tap preset).
5. Plug in the genuine **80W FlashCharge charger & cable** at low battery (**10%–50% SOC**) to achieve near **75–80W** real input *(note: above ~65% SOC, cell voltage approaches `vfloat` and battery physics naturally taper current for cell safety)*.

---

## 🛠️ Quick CLI Commands (Root Terminal)

```sh
# Toggle Turbo 80W mode in one line
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost turbo80 on
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost turbo80 off

# Inspect status & PMIC Voter channel (DCHG_FCC)
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost status
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost votdiag

# Run health check & export diagnostic archive to /sdcard/Download
sh /data/adb/modules/v2352a_charge_boost/core/bin/vfcs_boost health
sh /data/adb/modules/v2352a_charge_boost/logdump.sh
```

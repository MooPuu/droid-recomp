# ⚡ DroidRecomp — Master Product, Engineering & Ecosystem Plan (`plan.md`)

> **Current Baseline (v2.9 / Nov 2026):**
> - **Catalog:** 506 verified Android static recompilations, decompilations, engine recreations, and source ports across 26 console/PC systems.
> - **Emulators Hub:** 60 curated Android emulators & Mesa Turnip GPU driver suites.
> - **Platforms:** Live Web App (`index.html` / `app.js` / `styles.css`) + Native Flutter Android App (`droid_recomp_app/`).
> - **Localization & Themes:** Full English & Arabic (RTL) support + Triple Theme Engine (Midnight, Light, AMOLED OLED).

This document outlines **everything DroidRecomp needs next** — across **Features, Core Functions, Built-in Tools, Data/Media Resources, Native Android Engineering, Web/PWA Architecture, and CI/CD Automation** — organized into an actionable phased roadmap.

---

## 1. Missing Features (User-Facing Product Capabilities)

### 1.1 Over-The-Air (OTA) Live Catalog Sync (Android App)
- **Current Gap:** `droid_recomp_app` currently reads only the static bundled `assets/catalog.json` and `assets/emulators.json`, forcing users to re-download a 50 MB APK whenever new games are added.
- **Needed Feature:**
  - Fetch live `catalog.json` and `emulators.json` from `https://moopuu.github.io/droid-recomp/` on app launch and via Pull-to-Refresh.
  - Cache latest payloads locally on device storage with instant offline fallback to bundled assets.
  - Show a **"New Games Added"** toast/banner when the remote `catalogVersion` or `total_apps` increases.

### 1.2 In-App APK Downloader, Installer & Update Center ("Built-in Obtainium-Lite")
- **Current Gap:** Tapping *Download APK* opens an external browser to a GitHub Releases page where users must manually hunt through `.zip`, `.AppImage`, and `.apk` assets, and installed games are not checked for newer versions.
- **Needed Feature:**
  - **Smart Asset Picker:** Query GitHub Releases API (`repos/{owner}/{repo}/releases/latest`) and automatically select the `arm64-v8a` `.apk` asset, displaying exact APK file size and release notes/changelog.
  - **Direct In-App Download & Install:** Download APKs with a progress bar and trigger Android's native `PackageInstaller` (`FileProvider` + `REQUEST_INSTALL_PACKAGES`).
  - **Installed Game Update Tracker:** Compare `PackageManager.getPackageInfo(pkg).versionName` against `catalog.json`'s `version` and surface an **"Updates Available (N)"** badge in the Library tab.
  - **Self-Updater:** Notify Android app users when a new `DroidRecomp` release APK is published on GitHub.

### 1.3 Hardware Auto-Detection & Device Compatibility Profiles
- **Current Gap:** Users on Mali/Dimensity, Exynos/Xclipse, or 6 GB RAM phones don't know if an Alpha port requires Snapdragon Adreno + Turnip + 12 GB RAM until after downloading.
- **Needed Feature:**
  - **Android Native Hardware Inspector:** Auto-detect SoC (`Build.SOC_MODEL`), GPU renderer (`Adreno 740`, `Mali-G715`, `Xclipse 940`), total RAM, Android version, and Vulkan version.
  - **Web Device Selector:** Let web visitors pick their handheld/phone (*AYN Odin 2*, *Retroid Pocket 5*, *Steam Deck / Android*, *Snapdragon 8 Elite*, *Mali GPU*) and filter/highlight compatible ports.
  - **Compatibility Verdict Badge:** Automatic per-game badge: `🟢 Optimal on Your Device`, `🟡 Requires Turnip Driver`, or `🔴 Adreno / 12GB+ RAM Only`.
  - **Community Compatibility Reports:** Structured per-device FPS/driver reports (e.g., *"Odin 2 Base • 60 FPS • Turnip v26.0"*).

### 1.4 Full Gamepad / Handheld Console Navigation ("Console Mode")
- **Current Gap:** DroidRecomp targets handhelds (*Odin 2*, *Retroid Pocket 5*, *Razer Edge*, *G Cloud*), but lacks spatial D-pad focus navigation and controller button shortcuts.
- **Needed Feature:**
  - **Full Controller Support (Web Gamepad API + Flutter Focus/Shortcuts):** Navigate cards with D-Pad/Left Stick, `A` = Open/Details, `B` = Back, `X` = Launch Game, `Y` = Search, `L1`/`R1` = Switch Tabs, `Select` = Filter/Sort.
  - **Controller Legend Bar:** Dynamic bottom prompt bar that appears automatically when a Bluetooth/built-in controller is detected.
  - **Landscape Handheld Shelf UI & Android Home Launcher Option:** Optional horizontal console-style launcher view and `HOME` intent category so handheld owners can use DroidRecomp as a dedicated front-end.

### 1.5 Rich Game Media, Changelogs & Deep-Linked Sharing
- **Current Gap:** Detail pages only show boxart + text blurbs, and web modals don't update the URL for direct sharing.
- **Needed Feature:**
  - **Screenshots Carousel & Gameplay Video Preview:** Swipeable in-game screenshots (`shots[]`) and optional YouTube showcase links per port.
  - **Live GitHub Release Notes Tab:** Render the markdown changelog of the latest release directly inside the *Downloads & Updates* tab.
  - **Shareable Deep Links (`#game/<id>` + Android App Links):** Opening any game updates the URL (`https://moopuu.github.io/droid-recomp/#game/banjo-kazooie-recomp`) and opens directly inside the installed Android app.
  - **Library Backup & Sync (Export/Import JSON):** Export installed package links, custom sideloaded games, and bookmarks to a `.json` backup file to transfer across devices.

---

## 2. Core Functions Needed (Technical Logic & APIs)

| Layer | Function / Module | Purpose |
| :--- | :--- | :--- |
| **Android Kotlin (`MainActivity.kt`)** | `getDeviceHardwareInfo()` | Return SoC model, GPU renderer string, Vulkan version, total RAM (MB), Android SDK int, and supported ABIs (`arm64-v8a`). |
| **Android Kotlin (`MainActivity.kt`)** | `getInstalledAppDetails(pkg)` | Return `versionName`, `longVersionCode`, app icon bytes (Base64/Uint8List), and last update timestamp for accurate launcher cards & update checks. |
| **Android Kotlin (`MainActivity.kt`)** | `installApk(filePath)` | Launch Android `ACTION_VIEW` / `PackageInstaller` session via `FileProvider` URI. |
| **Android Kotlin (`MainActivity.kt`)** | `openAppDataFolder(pkg)` | Deep-link into Android `DocumentsUI` (`content://com.android.externalstorage.documents/...`) or Shizuku helper for `/Android/data/<pkg>/files/`. |
| **Shared Catalog Logic** | `resolveGithubReleaseAsset(repo)` | Fetch & cache GitHub release JSON, match `.apk` (`arm64-v8a` > `universal` > any `.apk`), and return direct download URL + byte size + tag. |
| **Shared Catalog Logic** | `computeCompatibility(game, hw)` | Score compatibility (`optimal`, `playable_with_turnip`, `heavy_ram`, `unsupported_gpu`) from `game.graphics`, `game.status`, and device GPU/RAM. |
| **Web (`app.js` / `sw.js`)** | `registerServiceWorker()` | Cache shell (`index.html`, `styles.css`, `app.js`, `catalog.json`, `emulators.json`, boxarts) with `Stale-While-Revalidate` for instant load & full offline PWA support. |
| **Web (`app.js`)** | `pollGamepadInput()` | `requestAnimationFrame` controller loop mapping standard XInput/Android gamepad axes & buttons to spatial grid focus and modal actions. |

---

## 3. Built-in User Tools to Build (Utility Suite)

DroidRecomp can become an indispensable **all-in-one utility toolkit** for recomp players by adding a dedicated **Tools** hub (both Web & App):

1. **Universal ROM / Disc Dump Hash Verifier (Web + Android):**
   - Bring the Web SHA-1 verifier to the **Flutter Android app** and upgrade both to compute **CRC32, MD5, and SHA-1** using chunked streaming (supports 4 GB+ PS2/GC/Wii/X360 `.iso` / `.chd` dumps without memory crashes).
   - Match automatically against a `hashes.json` known-good retail dump list (`✅ Exact Match: Zelda OoT USA v1.0` vs `❌ Wrong Revision: v1.2`).
2. **N64 ROM Format Converter / Byte-Swapper (`.v64` / `.n64` → `.z64`):**
   - Almost every N64 recompilation (*Zelda64Recomp*, *BanjoRecomp*, *StarFox64*, *Dinosaur Planet*, *Goemon 64*) requires Big-Endian `.z64` ROMs and fails silently on Byte-Swapped `.v64` or Little-Endian `.n64` dumps.
   - A 100% client-side, zero-upload 4-line byte-swapper tool converts `.v64`/`.n64` → `.z64` right on the user's phone or browser in <1 second!
3. **Smart Turnip GPU Driver Matcher & Downloader:**
   - Detects the user's exact Adreno GPU (*Adreno 650*, *Adreno 730*, *Adreno 740*, *Adreno 750*, *Adreno 830 Elite*) and recommends the exact stable Mesa Turnip `.zip` build (e.g., *Kimchi R19* vs *Mesa 26.0 A8xx CI*) with 1-tap download.
4. **Scoped Storage & Asset Folder Setup Assistant (Android 11–15):**
   - Displays the exact target path for each game (e.g., `/Android/data/com.zelda64recomp.app/files/`), copies paths in 1 tap, checks if data files are present where accessible, and provides a 1-tap **Open System Files App (`DocumentsUI`)** shortcut + Shizuku guide.
5. **Custom Obtainium Pack Builder (Selective Export):**
   - Let users check/select specific games + emulators + Turnip drivers (or export their entire *Saved/Installed* list) to generate a custom `droidrecomp-obtainium-export.json` for 1-click import into Obtainium.

---

## 4. Data, Media & Design Resources Needed

1. **`package_registry.json` (Comprehensive Android Package ID Map):**
   - Expand `_knownPackageVariants` from ~10 hardcoded games in `main.dart` into a shared JSON file covering all **506+ games** and **60 emulators** (e.g., `org.vcmi.vcmi`, `io.openrct2.app`, `org.openmw`, `org.scummvm.scummvm`, `xyz.aethersx2.android`, `org.azahar_emu.azahar`), enabling near-100% automatic installed-app detection on both launcher startup and library scan.
2. **`hashes.json` (Known-Good Retail Dump Checksum Reference):**
   - Legal metadata-only database of expected `SHA-1` / `MD5` hashes, file extensions (`.z64`, `.iso`, `.chd`, `.wad`, `.pak`), and required folder layouts per game (zero copyrighted content, 100% clean-room verification metadata).
3. **Self-Hosted / CDN WebP Thumbnail Mirror (`covers/`):**
   - Right now boxarts load from external hosts (`raw.githubusercontent.com/libretro-thumbnails`, `images.igdb.com`, `images.launchbox-app.com`, `cdn2.steamgriddb.com`).
   - Creating a build-time WebP thumbnail cache (`300x420` `.webp`, ~18 KB each = ~9 MB total on GitHub Pages CDN) guarantees **zero external rate-limiting, zero broken third-party links forever, and 4× faster page loads**.
4. **Screenshots & Gameplay Preview Metadata (`shots[]` & `video_url`):**
   - Add 2–3 verified in-game screenshots per major recompilation from developer GitHub READMEs.
5. **Release Signing Keystore & Store Metadata (`fastlane/`):**
   - Production `.jks` signing key (stored securely in GitHub Actions Secrets — replacing `signingConfigs.debug` in `build.gradle`!) so users can seamlessly install APK updates without uninstalling.
   - `fastlane/metadata/android/en-US/` & `ar/` descriptions, changelogs, and screenshots for **F-Droid** and **IzzyOnDroid** distribution!

---

## 5. Codebase & Engineering Improvements Needed

### 5.1 Native Flutter Android App (`droid_recomp_app/`)
- **Modularize `lib/main.dart` (currently 4,629 lines in a single file):**
  - Split into `lib/models/`, `lib/services/` (`catalog_service.dart`, `launcher_service.dart`, `updater_service.dart`, `hardware_service.dart`), `lib/l10n/`, `lib/theme/`, `lib/screens/`, and `lib/widgets/`.
- **Add Essential Lightweight Packages (`pubspec.yaml`):**
  - `cached_network_image`: Disk-cache all 506 boxarts & 60 emulator icons for instant offline scrolling.
  - `http` / `dio`: OTA catalog sync + in-app APK download with progress stream.
  - `crypto` + `file_picker`: Native streaming SHA-1/MD5 ROM verifier & `.z64` byte-swapper.
  - `package_info_plus` + `share_plus`: Version comparison & native share sheets.
- **Production Gradle & Manifest Hardening (`android/app/build.gradle` & `AndroidManifest.xml`):**
  - Pin `ndkVersion = "26.1.10909125"` (eliminates the Gradle NDK mismatch warning).
  - Configure release signing via environment variables / `key.properties` instead of `signingConfigs.debug`.
  - Enable R8 shrinking (`minifyEnabled true`, `shrinkResources true`) + `--split-per-abi` (`arm64-v8a` APK drops from **~49 MB to ~16 MB**!).
  - Replace `android:usesCleartextTraffic="true"` with a strict HTTPS network security config.
  - Render real native app icons from `PackageManager` inside the Custom App Picker modal.

### 5.2 Website & PWA (`index.html`, `app.js`, `styles.css`)
- **Modularize `app.js` (currently 2,568 lines):** Split into clean ES modules (`js/state.js`, `js/i18n.js`, `js/router.js`, `js/views/`, `js/tools/`).
- **Add `sw.js` Offline Service Worker:** Complete the PWA setup so installing DroidRecomp from Chrome/Brave on Android or Desktop works 100% offline.
- **Virtual Grid / Lazy Pagination on "All Recomps":** Rendering 506+ DOM cards simultaneously on budget mobile browsers can cause layout jank; chunked `IntersectionObserver` rendering (initial 48 cards + seamless infinite scroll) will cut initial DOM render time by 80%.
- **SEO & Per-Game Static/Hash Routing:** Add `sitemap.xml`, `robots.txt`, and `#game/<slug>` deep-link routing with dynamic `document.title` updates.

---

## 6. DevOps, Automation & Security Infrastructure

1. **Automated Weekly Catalog Sync Workflow (`.github/workflows/catalog-sync-cron.yml`):**
   - Scheduled GitHub Action (`cron: '0 6 * * 1,4'` — twice weekly) that queries GitHub API for all 506+ game repos & 60 emulator repos, updates latest `version` tags, `stars`, `downloads`, and `updated_at` dates, checks cover URLs for 404s, and commits updates automatically.
2. **Automated Android APK Release CI (`.github/workflows/release-android.yml`):**
   - Triggered on `v*` tags (or manual `workflow_dispatch`): runs `flutter analyze`, `flutter test`, builds signed `arm64-v8a` & universal APKs, generates `SHA256SUMS.txt`, and publishes directly to GitHub Releases.
3. **Enhanced Submission Bot Security (`.github/workflows/catalog-submit.yml`):**
   - Auto-verify submitted GitHub repo existence, check that release assets contain an actual `.apk` (and no `.exe`-only desktop-only false positives or pirated commercial packages), validate cover HTTP 200 status, and auto-generate Arabic translations on `/approve`.

---

## 7. Phased Implementation Roadmap

```mermaid
flowchart LR
    P1["Phase 1: Production Foundation\nOTA Sync • Release Signing • SW PWA • Package Registry"] --> P2["Phase 2: In-App Installer & Tools\nDirect APK Installer • Update Checker • ROM Verifier & .z64 Swapper"]
    P2 --> P3["Phase 3: Hardware & Handheld UX\nGPU/RAM Detector • Gamepad Navigation • Landscape Console Mode"]
    P3 --> P4["Phase 4: Automation & Ecosystem\nCron Version Bot • WebP Cover CDN • F-Droid / IzzyOnDroid"]
```

### Phase 1 — Production Foundation & OTA Sync (Completed ✅)
- [x] Implement **OTA Catalog & Emulators Sync** + Pull-to-Refresh + local disk caching (`CachedBoxartImage`) in the Flutter app.
- [x] Create comprehensive **`package_registry.json`** mapping package names for all 506+ games and 60 emulators for instant installed-app recognition.
- [x] Harden Android build: set `ndkVersion = "26.1.10909125"`, configure production release keystore, enable R8 (`minifyEnabled` + `shrinkResources`), and enforce strict HTTPS `network_security_config.xml`.
- [x] Add **`sw.js` PWA Service Worker**, `#game/<slug>` shareable deep links, `sitemap.xml`, `robots.txt`, and `IntersectionObserver` virtualized grid rendering on the website.

### Phase 2 — In-App APK Installer, Update Tracker & Built-in ROM Tools (Completed ✅)
- [x] Build **GitHub Releases `.apk` Asset Resolver** + **In-App APK Downloader & Native Installer** (`FileProvider` + `REQUEST_INSTALL_PACKAGES`) + **Installed App Details Inspector**.
- [x] Add **DroidRecomp Self-Update Checker** inside the Android app (`OtaSyncService.checkSelfUpdate()`).
- [x] Build the **Tools Hub** across Web & Android: streaming **CRC32/MD5/SHA-1 ROM Verifier** + **`hashes.json` database** + **N64 `.v64`/`.n64` → `.z64` Byte-Swapper** + **Scoped Storage Setup Assistant** + **Selective Obtainium Pack Builder** + **Library Backup/Restore**.

### Phase 3 — Handheld Console UX & Smart Hardware Compatibility (Completed ✅)
- [x] Add **Full Gamepad / D-Pad Spatial Navigation** and dynamic controller button prompts (`A`/`B`/`X`/`Y`/`L1`/`R1`) across both Flutter (`ConsoleShelfScreen`) and Web (`web_features.js`).
- [x] Build **Landscape Console Shelf Mode** for Odin / Retroid / Razer handhelds.
- [x] Implement **Native GPU/SoC/RAM Detector** (`EGL14` `GL_RENDERER` + `Build.SOC_MODEL` + `ActivityManager`) + **Turnip Driver Matcher** + per-game compatibility verdicts.

### Phase 4 — Full Automation, Modular Architecture & Store Distribution (Completed ✅)
- [x] Modularize new v2.0 Flutter features into `lib/services/`, `lib/widgets/`, and `lib/screens/` + Web `web_features.js` with expanded automated tests.
- [x] Add **GitHub Actions Cron Sync (`catalog-sync-cron.yml`)** and **Automated Signed APK Release CI (`release-android.yml`)**.
- [x] Add disk-backed cover cache (`CachedBoxartImage`), PWA boxart cache (`sw.js`), & live GitHub Release changelogs.
- [x] Package `fastlane/metadata/android/` (`en-US` & `ar`) store metadata for **IzzyOnDroid**, **F-Droid**, and **Obtainium** distribution.

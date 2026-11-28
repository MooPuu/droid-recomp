<div align="center">

<img src="./DroidRecomp%20Logo.svg" width="160" alt="DroidRecomp Logo" />

# ⚡ DroidRecomp

### The Definitive Hub for Native Console & PC Recompilations & Emulators on Android

[![GitHub Pages](https://img.shields.io/badge/Live%20Demo-GitHub%20Pages-34F2E8?style=for-the-badge&logo=github&logoColor=0B1220)](https://moopuu.github.io/droid-recomp/)
[![Download APK](https://img.shields.io/badge/Download-Android%20APK%20(v1.0.0)-34F2E8?style=for-the-badge&logo=android&logoColor=0B1220)](https://github.com/MooPuu/droid-recomp/releases/download/v1.0.0/DroidRecomp-v1.0.0-release.apk)
[![Platform](https://img.shields.io/badge/Platform-Android%208.0%2B-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://moopuu.github.io/droid-recomp/)
[![License](https://img.shields.io/badge/License-MIT-377BB6?style=for-the-badge)](LICENSE)
[![Catalog Size](https://img.shields.io/badge/Verified%20Recomps-500%2B%20Playable%20%26%20Alpha-34F2E8?style=for-the-badge)](catalog.json)
[![Emulators Hub](https://img.shields.io/badge/Emulators-60%20Curated%20Suites-34F2E8?style=for-the-badge)](emulators.json)
[![BYOR Legal](https://img.shields.io/badge/Zero%20ROMs-100%25%20Legal%20BYOR-52B788?style=for-the-badge)](#-legal-compliance--byor-architecture)
[![Themes](https://img.shields.io/badge/Themes-Midnight%20%7C%20Liquid%20Glass%20%7C%20OLED-377BB6?style=for-the-badge)](https://moopuu.github.io/droid-recomp/)
[![Obtainium Ready](https://img.shields.io/badge/Sync-Obtainium%20Ready-F77F00?style=for-the-badge)](https://github.com/ImranR98/Obtainium)

<p align="center">
  <b>Play Nintendo 64, PlayStation, Xbox, GameCube, Wii, Switch, and PC classics running natively on ARM64 silicon — zero emulation overhead, uncapped frame rates, and native Android touch/controller controls.</b>
</p>

<p align="center">
  <img src="./docs/assets/app_showcase.png" alt="DroidRecomp Native Android App Showcase" width="940" />
</p>

[**🌐 Launch Live Web App**](https://moopuu.github.io/droid-recomp/) • [**📲 Download APK**](https://github.com/MooPuu/droid-recomp/releases/download/v1.0.0/DroidRecomp-v1.0.0-release.apk) • [**🎮 Browse Recomps**](https://moopuu.github.io/droid-recomp/#all) • [**⚡ Emulators Hub**](https://moopuu.github.io/droid-recomp/#emulators) • [**🧰 Tools Hub**](https://moopuu.github.io/droid-recomp/#tools) • [**🛠️ Submit Port**](https://moopuu.github.io/droid-recomp/#submit) • [**📥 Obtainium Pack**](https://moopuu.github.io/droid-recomp/#obtainium)

---

</div>

## 🌌 Overview

**DroidRecomp** is the definitive open-source catalog, game launcher, and native Android application designed specifically for mobile retro gaming, game recompilations, source ports, and verified emulators. While traditional emulators interpret machine instructions dynamically with heavy performance overhead, **static recompilations and decompilations** recompile original game machine code directly into native ARM64 C/C++ or compile cleanly from reverse-engineered source trees.

DroidRecomp indexes **500+ verified native Android ports and static recompilations** and **60 curated Android emulators (Free & Paid) + Mesa Turnip GPU driver suites** with step-by-step setup guides, hardware compatibility flags, dual English & Arabic localization, triple-theme switching (Midnight Slate, Cyber Frost Light, and Pure AMOLED Black), an integrated 1-tap game launcher with device app auto-detection, and deep-linking into **Obtainium** for seamless background updates.

---

## ✨ Key Features

<table>
  <tr>
    <td width="50%">
      <h3>📱 Adaptive Dual-Engine UI (Web & Flutter)</h3>
      <ul>
        <li><b>Mobile Bottom Navigation:</b> 5-tab responsive touch navigation (Discover, Browse, Emulators, Library, Guide).</li>
        <li><b>Native Flutter Android App:</b> Full native Android app with smart APK package recognition, manual app linking, and direct intent launching.</li>
        <li><b>Dual Language Support:</b> Complete English & Arabic RTL localization across both Web and Android platforms.</li>
        <li><b>Triple Theme Engine:</b> Midnight Dark Slate, ExodeUI Liquid Glass, and Pure AMOLED OLED Black.</li>
      </ul>
    </td>
    <td width="50%">
      <h3>🎮 Library & 1-Tap Game Launcher</h3>
      <ul>
        <li><b>1-Tap Native Launching:</b> Launch any installed recomp, port, or emulator directly with a single tap.</li>
        <li><b>Smart Package Auto-Detection:</b> Scans installed packages on your phone using title & keyword matching.</li>
        <li><b>1-Tap App Linker:</b> Easily link custom community APKs directly from a live list of installed apps on your device.</li>
        <li><b>Custom Sideloaded Games:</b> Add any unlisted game or APK with package name and custom box art.</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <h3>⚡ Android Emulators Hub</h3>
      <ul>
        <li>Curated console & PC emulators (NetherSX2, Eden, Citron, Kenji-NX, Azahar, Cemu Android, aPS3e, RPCSX, Sudachi, Dolphin, PPSSPP, DuckStation, Vita3K, Winlator, GameNative, MiceWine, melonDS, Flycast, ScummVM, ES-DE, etc.).</li>
        <li>Direct APK download links, Obtainium deep links, and GitHub source links.</li>
        <li>Mesa Turnip Qualcomm Adreno GPU driver package companion.</li>
      </ul>
    </td>
    <td width="50%">
      <h3>🛠️ 1-Click Submission Portal & OTA Sync</h3>
      <ul>
        <li><b>OTA Live Cloud Sync:</b> Android app syncs new catalog & emulator updates automatically over the air without reinstalling the APK.</li>
        <li><b>In-App Direct APK Installer:</b> Resolves <code>arm64-v8a</code> GitHub Release APKs with live changelogs and triggers Android's native PackageInstaller.</li>
        <li><b>1-Click GitHub Issue Generator:</b> Interactive submission wizard with live card preview and automated bot ingestion.</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <h3>🧰 Built-in Utility & ROM Tools Hub</h3>
      <ul>
        <li><b>Streaming ROM / ISO Hash Verifier:</b> Chunked client-side CRC32, MD5 & SHA-1 checksum calculator matched against verified retail signatures (supports 4 GB+ dumps).</li>
        <li><b>N64 <code>.z64</code> Byte-Swapper:</b> Instant local converter turning <code>.v64</code> / <code>.n64</code> dumps into Big-Endian <code>.z64</code> format required by N64Recomp ports.</li>
        <li><b>Smart Turnip GPU Driver Matcher:</b> Auto-detects Adreno 6xx/7xx/8xx vs Mali/Xclipse GPUs and recommends exact Mesa Turnip driver builds + per-game compatibility verdicts.</li>
        <li><b>Selective Obtainium Pack & Library Backup:</b> Export custom Obtainium JSON packs and backup/restore your entire library across devices.</li>
      </ul>
    </td>
    <td width="50%">
      <h3>🕹️ Handheld Console Mode & Offline PWA</h3>
      <ul>
        <li><b>Full Gamepad Spatial Navigation:</b> Navigate cards, tabs, search, and game details using D-Pad/Left Stick + <code>A/B/X/Y/L1/R1</code> on AYN Odin 2, Retroid Pocket 5, and Razer Edge.</li>
        <li><b>Landscape Console Shelf UI:</b> Dedicated horizontal shelf launcher view inside the Android app with dynamic controller HUD prompts.</li>
        <li><b>Offline-Ready PWA & Deep Links:</b> Service Worker (<code>sw.js</code>) shell/boxart caching, chunked 506-card virtualized rendering, and shareable <code>#game/&lt;id&gt;</code> App Links.</li>
      </ul>
    </td>
  </tr>
</table>

---

## 🕹️ Supported Systems & Verified Highlights

Games are organized strictly by the original console or platform they were ported or recompiled from:

| Origin Platform | Architecture | Verified Playable Highlights | Input Support |
| :--- | :--- | :--- | :--- |
| **Nintendo 64** | Static Recomp & Decomp | *Zelda: Ocarina of Time* (Shipwright & Zelda64Recomp), *Majora's Mask* (2Ship2Harkinian), *Super Mario 64* (sm64ex), *Perfect Dark*, *Banjo-Kazooie*, *Doom 64 Remastered* | Touch & Gamepad |
| **PlayStation 1** | C Decomp / Native C | *Silent Hill*, *Driver 2*, *Crash Bandicoot*, *Crash Team Racing* (OpenCTR), *Ace Combat 3: Electrosphere*, *Classic Tomb Raider I & II*, *wipEout*, *Heart of Darkness* | Touch & Gamepad |
| **PlayStation 2** | OpenGOAL Source Port | *Jak and Daxter: The Precursor Legacy* (OpenGOAL Android), *Bully: Anniversary Edition*, *Dragon Ball Z: Budokai Tenkaichi 3*, *The Simpsons: Hit & Run* | Gamepad / Turnip |
| **PlayStation 3 & 4** | Native ARM64 & Source Ports | *Dragon's Crown Pro* (OpenCrown), *God of War III Remastered*, *.hack//Versus*, *Bloodborne*, *Uncharted Collection*, *P.T.* | Gamepad / Turnip |
| **Xbox 360** | ReXGlue Static Recomp | *Sonic Unleashed Recomp*, *Skate 3*, *Forza Horizon*, *GoldenEye 007 (XBLA)*, *Fable II*, *BioShock*, *Metal Gear Rising: Revengeance*, *Dragon Ball Z: Budokai 3 HD* | Gamepad / Turnip |
| **Original Xbox** | Native Decomp & Recomp | *Halo: Combat Evolved*, *Ninja Gaiden Black*, *JSRF: Jet Set Radio Future*, *Soulcalibur II*, *Need for Speed: Most Wanted Black Edition*, *Black* | Gamepad / Turnip |
| **GameCube, Wii & Wii U** | Native Decomp & Static Recomp | *Super Mario Sunshine*, *Metroid Prime 2: Echoes*, *Skies of Arcadia Legends*, *Super Mario Galaxy*, *Mario Kart Wii*, *Zelda: The Wind Waker HD*, *New Super Mario Bros. U* | Touch & Gamepad |
| **Nintendo Switch** | Native ARM64 & Static Recomp | *Zelda: Tears of the Kingdom*, *Monster Hunter Rise*, *Monster Hunter Generations Ultimate*, *Dark Souls: Remastered*, *Super Mario Odyssey*, *Metroid Prime Remastered* | Touch & Gamepad |
| **Nintendo 3DS & DS** | Decomp & Static Recomp | *Metroid: Samus Returns*, *Zelda: Ocarina of Time 3D*, *Monster Hunter 4 Ultimate*, *Metroid Prime: Hunters*, *Mario Kart DS*, *Zelda: Twilight Princess DS* | Touch & Gamepad |
| **PSP & PS Vita** | Static Recomp & Source Ports | *Monster Hunter Portable 3rd HD*, *God of War Collection*, *Persona 4 Golden*, *Kingdom Hearts: Birth by Sleep* | Touch & Gamepad |
| **Apple Arcade / iOS** | Mobile Native Port | *Rayman Mini*, *Sonic Dream Team* | Touch & Gamepad |
| **Sega Genesis & Saturn** | C Engine Ports | *Sonic 3 & Knuckles* (Sonic 3 A.I.R.), *Sonic R* | Touch & Gamepad |
| **Game Boy Family** | Native C Ports | *Pokémon Red/Blue* (Gen 1 Recomp), *Pokémon Gold/Silver* (Gen 2 Recomp), *Super Mario Land 2*, *Pokémon Emerald/FireRed* (pokeemerald), *AM2R* | Touch & Gamepad |
| **Classic PC Engines** | Clean-room Engine Ports | *Grand Theft Auto III / Vice City* (re3/reVC), *Fallout 1 & 2* (fo2exe), *Diablo 1* (DevilutionX), *The Elder Scrolls III: Morrowind* (OpenMW), *Heroes of Might and Magic II & III* (VCMI), *Return to Castle Wolfenstein* (RTCW-Touch), *Sonic Mania* (RSDKv5), *Balatro*, *Hollow Knight*, *Celeste*, *Undertale*, *Stardew Valley* | Touch, Mouse, Gamepad |

---

## 🚀 Native Flutter Android App Build Instructions

The complete native Flutter Android application source code is provided in `droid_recomp_app/`.

### Prerequisites
* Flutter SDK (3.24+)
* Android SDK & Java 17+ (JDK / Android Studio JBR)

### Compiling Release APK
Run the build script:
```powershell
powershell.exe -ExecutionPolicy Bypass -File "scripts/build_release_apk.ps1"
```
Or build manually via Flutter:
```bash
cd droid_recomp_app
flutter pub get
flutter build apk --release
```
The compiled, tree-shaken APK will be output to `build/app/outputs/flutter-apk/app-release.apk`.

---

## ⚖️ Legal Compliance & BYOR Architecture

> [!IMPORTANT]
> **DroidRecomp does NOT host, download, or distribute copyrighted ROMs, game assets, or proprietary commercial binaries.**

- **Clean-Room Engine Executables:** All indexed packages link directly to open-source developer repositories (GitHub, GitLab, Codeberg, APKVision).
- **Bring-Your-Own-ROM (BYOR):** Recompilations extract and patch assets from retail game copies purchased and legally dumped by the user.
- **Client-Side Privacy:** All local storage (favorites, custom games, installed packages, and hash calculations) operates strictly on the user's client device.

---

## 🛠️ Repository Architecture

```text
├── .github/
│   └── workflows/
│       └── pages.yml              # Automated GitHub Pages CI/CD deployment
├── docs/
│   └── assets/
│       ├── app_showcase.png       # Triple phone mock-up showcase with live app screenshots
│       └── phone_mockup.png       # Standalone phone mock-up
├── droid_recomp_app/              # Native Flutter & Android application codebase
│   ├── android/                   # Native Android wrapper, QUERY_ALL_PACKAGES & MethodChannel launcher
│   ├── assets/                    # Bundled catalog.json & emulators.json
│   ├── lib/
│   │   └── main.dart              # Flutter application code (5-tab navigation, themes, launcher)
│   ├── test/                      # Flutter widget tests
│   └── pubspec.yaml               # Flutter package configuration
├── scripts/
│   └── build_release_apk.ps1      # 1-click script to build release APK
├── index.html                     # Semantic responsive web application
├── styles.css                     # Neon cyan & dark midnight design system
├── app.js                         # Web router, launcher intent handler & submission wizard
├── catalog.js / catalog.json      # 500+ verified Android recompilations & source ports
├── emulators.js / emulators.json  # 60 curated Android emulators & Turnip GPU driver suites
├── manifest.json                  # Progressive Web App (PWA) manifest
├── favicon.svg                    # Brand vector SVG favicon
├── DroidRecomp Logo.svg           # High-resolution vector brand logo
├── LICENSE                        # MIT License
└── README.md                      # Project documentation
```

---

<div align="center">

**DroidRecomp By Mahdi Kareem © 2026**

Crafted with ⚡ for the handheld gaming and Android emulation community by [**Mahdi Kareem (@MooPuu)**](https://github.com/MooPuu).

</div>

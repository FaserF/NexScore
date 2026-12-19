<!-- readme:header-start -->
<!-- ha-marketplace:exclude-start -->
<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=02569b&height=200&section=header&text=NexScore&fontSize=44&fontColor=ffffff&fontAlignY=40&desc=A%20cross-platform%20score%20tracker%20for%20your%20favourite%20card%20and%20board%20games.&descAlignY=68&descSize=18" alt="NexScore Banner" width="100%">
</p>
<!-- ha-marketplace:exclude-end -->

# NexScore

<!-- ha-marketplace:exclude-start -->
[![CI](https://github.com/FaserF/NexScore/actions/workflows/ci.yml/badge.svg)](https://github.com/FaserF/NexScore/actions/workflows/ci.yml)
[![GitHub Release](https://img.shields.io/github/v/release/FaserF/NexScore?style=flat-square)](https://github.com/FaserF/NexScore/releases)
[![License](https://img.shields.io/github/license/FaserF/NexScore.svg?style=flat-square)](LICENSE)
[![Hermes Agent](https://img.shields.io/badge/managed_by-Hermes_Fleet_AI-blue.svg)](https://github.com/apps/faserf-hermes-agent)
[![Documentation](https://img.shields.io/badge/docs-Astro_Starlight-blue.svg?style=flat-square)](https://faserf.github.io/NexScore/)
<!-- ha-marketplace:exclude-end -->

A cross-platform score tracker for your favourite card and board games.

## 🧭 Quick Links

| | | | |
| :--- | :--- | :--- | :--- |
| [📖 Docs](https://faserf.github.io/NexScore/) | [✨ Features](#-features) | [📦 Installation](#-installation) | [🐛 Issues](https://github.com/FaserF/NexScore/issues) |
| [🛡️ Security](SECURITY.md) | [🤝 Contributing](#-contributing) | [❤️ Support](#-support-this-project) | [📄 License](#-license) |
<!-- readme:header-end -->

<!-- readme:docs-start -->
## 📖 Documentation & Guides

> Browse the interactive documentation UI at **[https://faserf.github.io/NexScore/](https://faserf.github.io/NexScore/)** — featuring full-text search, dark/light mode, configuration guides, and FAQ.

[🛡️ Security](https://faserf.github.io/NexScore/security/) · [📄 Audio Credits](https://faserf.github.io/NexScore/audio-credits/) · [📄 Readme](https://faserf.github.io/NexScore/readme/) · [📄 Release Notes](https://faserf.github.io/NexScore/release-notes/)
<!-- readme:docs-end -->

<!-- readme:custom-start -->
<p align="center">
  <strong>A professional, high-performance cross-platform score tracker for your favorite card and board games.</strong><br>
  Available on <strong>Android</strong> · <strong>iOS</strong> · <strong><a href="https://faserf.github.io/NexScore/">Web (PWA)</a></strong>
</p>

<p align="center">
  <a href="https://github.com/FaserF/NexScore/actions/workflows/ci_orchestrator.yml"><img alt="Tests" src="https://github.com/FaserF/NexScore/actions/workflows/ci_orchestrator.yml/badge.svg"></a>
  <a href="https://github.com/FaserF/NexScore/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/FaserF/NexScore"></a>
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/badge/License-MIT-blue.svg"></a>
</p>

---

## 🚀 Overview

NexScore is built with a focus on **Efficiency, Clarity, and Robustness**. It's not just a score tracker; it's a premium gaming companion designed with a "Backend Profi" philosophy—standardized architecture, high-performance logic, and a stunning glassmorphism UI.

### Key Highlights
- **Clean Architecture**: Decoupled game logic using Riverpod Notifiers for reactive, predictable state management.
- **Profi Backend**: Unified `Result<T>` error handling, structured `AppLogger`, and optimized SQLite with database indexes.
- **Advanced CI/CD**: Fully automated semver versioning (`Stable`, `Beta`, `Dev`) for Android, iOS, Docker, and PWA.
- **18+ Content**: Dedicated support for drinking games like **SipDeck** with safety warnings and age-restricted content notices.

---

## 🎮 Supported Games

NexScore supports a wide variety of card, dice, strategy, and casual games. Games support traditional scorekeeping as well as interactive digital engines (where the game is played fully digitally within the app):

- **Sudoku**: Fully interactive digital gameplay featuring a learning tutorial, campaign levels, custom board creator, puzzle analyzer, board generator, session statistics, local/cloud save sync, and realtime multiplayer lobbies.
- **Wizard®**: Comprehensive trick bidding with multiple scoring variants (Standard/Lenient/Extreme). Features both scorekeeping and an interactive digital engine.
- **Qwixx®**: Digital scoresheet with locked-row logic and automated penalty calculation. Features both scorekeeping and an interactive digital engine.
- **Schafkopf**: Bavarian trick-taking with Sauspiel, Solo, and Wenz support. Features both scorekeeping and an interactive digital engine.
- **Kniffel®**: Full Yahtzee scoresheet with automated upper-section bonus calculation. Features both scorekeeping and an interactive digital engine.
- **Phase 10®**: Original, Masters, and Duel variants with phase tracking. Features both scorekeeping and an interactive digital engine.
- **Rommé**: Multi-round penalty tracking for 2–6 players. Features both scorekeeping and an interactive digital engine.
- **Arschloch / President**: Rank tracking with automated card exchange instructions. Supports 2–8 players. Features both scorekeeping and an interactive digital engine.
- **Darts X01**: Fast-pass scoring board for 301/501/701/1001 with bust detection.
- **SipDeck (18+)**: Dynamic drinking game with 50+ challenges and automated sip tracking.
- **BuzzTap (18+)**: High-energy, fast-paced tapping party game with automated sip tracking.
- **WayQuest**: Entertaining questions and road challenges for long car rides.
- **FactQuest**: True facts, "Dumb Ways to Die" stories, and detailed explanations with clickable source links – perfect for car rides.
- **Volleyball**: Advanced score tracker for indoor and beach volleyball with sets, side-out tracking, and automatic side switching. Includes PDF reports and referee signature.
- **Generic Score Tracker**: Flexible score tracking layout customizable for any arbitrary card or board game.

---

## 🛠️ Tech Stack & Architecture

- **Framework**: [Flutter 3.x](https://flutter.dev) (Multi-platform WASM, Mobile)
- **State Management**: [Riverpod](https://riverpod.dev) (AsyncNotifiers, Providers)
- **Storage**: [sqflite](https://pub.dev/packages/sqflite) (Offline-first, performance indexed)
- **Cloud**: [Firebase](https://firebase.google.com) (Auth, Firestore Sync)
- **Design System**: Glassmorphism with Material 3 & [FlexColorScheme](https://pub.dev/packages/flex_color_scheme)
- **CI/CD Orchestration**: Automated with Python semantic versioning and GitHub Actions

For deep technical details, see our **[Documentation Guide](docs/README.md)**.

---

## 📦 Deployment & Releases

### Release Channels
We maintain three release streams:
- **Stable**: For general use.
- **Beta**: Feature-complete previews of the next release.
- **Dev**: Bleeding-edge builds directly from the `main` branch.

### Manual Build (Local)
```bash
# Web (Docker)
docker build -t nexscore-web .
docker run -p 8080:80 nexscore-web

# Android
flutter build apk --release --dart-define=APP_VERSION=1.0.0

# iOS (Unsigned)
flutter build ipa --no-codesign --release
```

---

## 🤝 Contributing

We follow a high-standard "Clean Code" policy.
1. [Report a Bug](https://github.com/FaserF/NexScore/issues/new?template=bug_report.yml)
2. [Request a Feature](https://github.com/FaserF/NexScore/issues/new?template=feature_request.yml)
3. Check the **[Developer Guide](docs/README.md#contributing)** before submitting PRs.

---

## 📜 Legal & Attribution

**Created by [FaserF](https://fabiseitz.de)**

*NexScore is an independent project and is not affiliated with, authorized, or endorsed by the official publishers of Wizard®, Qwixx®, Kniffel®, or Phase 10® or any other mentioned game in here. All trademarks are property of their respective owners.*

Audio assets provided by researchers from the `rse/soundfx` collection and creators on FreeSound.org. See **[Audio Credits](docs/audio_credits.md)** for details.

Licensed under [MIT](LICENSE).
<!-- readme:custom-end -->

<!-- readme:install-start -->
## 📦 Installation

Download the latest release APK/build from [GitHub Releases](https://github.com/FaserF/NexScore/releases).
<!-- readme:install-end -->

<!-- readme:support-start -->
## ❤️ Support This Project

> I maintain this project in my **free time** — bug hunting, new features, and testing on real hardware. Every donation helps keep open-source projects independent and 100% free.

<div align="center">

[![GitHub Sponsors](https://img.shields.io/badge/Sponsor%20on-GitHub-%23EA4AAA?style=for-the-badge&logo=github-sponsors&logoColor=white)](https://github.com/sponsors/FaserF)&nbsp;&nbsp;
[![PayPal](https://img.shields.io/badge/Donate%20via-PayPal-%2300457C?style=for-the-badge&logo=paypal&logoColor=white)](https://paypal.me/FaserF)

</div>

More sponsorship options: [https://fabiseitz.de/sponsor.html](https://fabiseitz.de/sponsor.html)
<!-- readme:support-end -->

<!-- readme:footer-start -->
## 🤖 Autonomous Agent Commands

Interact with `faserf-hermes-agent[bot]` in issues and pull requests:

- `@faserf-hermes-agent review` — Request an on-demand automated code review.
- `@faserf-hermes-agent resolve` — Request autonomous investigation and bugfix PR generation.
- `@faserf-hermes-agent help` — Display supported commands and capabilities.

## 🤝 Contributing

Contributions, issues, and feature requests are welcome via the [issues page](https://github.com/FaserF/NexScore/issues).

## 📄 License

Distributed under the [MIT License](LICENSE).
<!-- readme:footer-end -->

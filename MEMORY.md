# Project memory

A running log of what has been done in this repo and what was decided, so work can pick up again after a context reset. Newest entries go at the top of the log. Keep entries short: what was done, what was decided, and what is still open.

## Current state (keep this section up to date)
- **Repo:** `manish50/skycadet`. Work branch for the current session: `ccr-ebc069e8-9whjtc`. No PR has been opened.
- **`Games/SkyCadet/`:** the full game (v4.12), imported unchanged from `MANISH50/SecretVaultApp`. It has a CI workflow (`.github/workflows/skycadet-android.yml`) that builds the APK and the Play AAB.
- **`SkyCadetLite/`:** SkyCadet Lite, a stripped copy of the full game. Package `com.skycadet.lite`, app name "SkyCadet Lite". CI: `.github/workflows/skycadet-lite-android.yml` (tests, the course bot, then a debug APK, artifact **SkyCadetLite-debug-apk**).
- **`ChaiTapriTycoon/`:** a separate browser idle game (chai stall → chain across Indian cities). Phase 1 roadmap is in `ChaiTapriTycoon/ROADMAP.md`, waiting for the owner's approval; Phase 2 (single-HTML MVP + free hosting steps) starts only after approval. Graphics style preview: `ChaiTapriTycoon/preview/style-preview.html`, published at https://claude.ai/artifact/Rwx3BngVA1DzqSxtxV82rg.
- **Roadmap doc (launch and earnings plan, both apps):** https://claude.ai/artifact/8pAALDsvDodztfStj1LJMD
- **SkyCadet Lite roadmap (animated page, Lite first):** https://claude.ai/artifact/7ERQxXwf2s2FLSBJCoSFxD

## Decisions
- **SkyCadet Lite:**
  - built by copying the full game and stripping it, not written from scratch;
  - training is a fly-only course of 7 lessons;
  - free flight is kept;
  - there is no Full Pilot purchase or Settings page, because neither was requested;
  - its CI builds only a debug APK: no billing plugin and no Play AAB job yet;
  - it is named "SkyCadet Lite", chosen over Simple, First Flight and Basics.
- **Earning money (roadmap doc):**
  - keep the Full Pilot one-time unlock in the full game;
  - add optional rewarded ads after free flights, with Full Pilot also removing the ads;
  - consider a subscription later.
- **Lite goes first (owner's request, 2026-12-08).** The plan, as recommended in the animated roadmap and not yet confirmed by the owner:
  - publish Lite free;
  - earn from optional rewarded ads after free flights (never during flights or lessons) and from a "Get the full SkyCadet" upgrade;
  - publish the full game a few weeks after Lite;
  - the 8 stops: Built (done) → Paperwork (wk 1) → Store listing (wk 1–2) → Test (wk 2–4) → Launch (wk 5) → Get seen (from launch) → Earn (wk 6 on) → Grow.
- **Launch order (roadmap doc):** set up the Play account → test (internal, then closed) → launch → ads and growth. Claude agents make the visual marketing in parallel: screenshots, feature graphic, trailer and clips.

## Open items
- [ ] **Chai Tapri Tycoon:** owner to say yes/changes on the style preview, and to approve or change `ChaiTapriTycoon/ROADMAP.md`, and answer its 4 decisions (the plan, in-game names Chillar/Elaichi/Saakh/Nayi Shuruaat, starting city, language). Then build the Phase 2 MVP.
- [ ] **Next step for Lite (stop 2, Paperwork):** the owner creates the Play account, the upload key and the secrets. Claude adds a signed AAB job to Lite's CI and drafts the privacy policy, content-rating and data-safety answers. Make store assets (stop 3) only when the owner asks: they stopped an early attempt.
- [ ] Owner to decide (from the Lite roadmap): ads in Lite yes/no, target age (13+ recommended), release order (Lite first), the Full Pilot price, and two social channels.
- [ ] SkyCadet Lite has no link to the full game yet. Players expect a "Lite" app to point to the full version. Add a "Get the full SkyCadet" button once the full game has a Play listing.
- [ ] SkyCadet Lite has no signed Play AAB job yet. Add one, modelled on `play-release` in `skycadet-android.yml`, when it's time to publish.
- [ ] Choose the SkyCadet Lite package ID for good before publishing (currently `com.skycadet.lite`); it can't change once the app is on Play.
- [ ] Owner tasks from the roadmap doc:
  - [ ] create the Play developer account;
  - [ ] create the upload key and add the 3 GitHub secrets;
  - [ ] create the Play Console app and the `full_pilot` product;
  - [ ] write a privacy policy;
  - [ ] fill in the content rating and data-safety forms.
- [ ] The owner still has to decide: ads or no ads, the target age group, the Full Pilot price, the developer account type, which social channels to use, and the ad budget.
- [ ] `Games/SkyCadet/HANDOFF.md` still names the old branch `ccr-bf2da875-ax0l4b`.
- [ ] Fact still to check in Play Console: the current target-API rule for new apps.
- **Play account facts (Google's help pages, checked 2026-12-08):**
  - a one-time US$25 fee, paid by credit or debit card (no prepaid cards);
  - you must be 18 or over, and may need a government ID in your legal name;
  - contact email and phone are verified with one-time codes;
  - personal accounts must prove they can access an Android device through the Play Console app;
  - personal accounts created after 2023-11-13 need a closed test with at least 12 testers, all opted in for 14 days in a row, before they can apply for production.

## Log
### 2026-12-11: Chai Tapri Tycoon graphics plan and style preview
- The owner wants good-looking graphics but has no art skills. Searched the connector directory: no connector makes game art. Suggested Canva for marketing only; Stewdio/Adobe/Figma optional.
- Decision (owner said "go ahead"): **game art is vector art drawn in code (SVG + CSS animation)**, ₹0, original, small file. No emoji in game art. Font Baloo 2 with fallback. MVP file-size limit raised to about 500 KB. ROADMAP sections 0, 5 and 6 updated.
- Built `ChaiTapriTycoon/preview/style-preview.html`: the tapri (tin roof, striped awning, Devanagari signboard), Ramu Kaka, steaming kettle, string lights, a customer who walks up and buys, an auto-rickshaw driving past, morning/evening/night switch, tap-to-earn with flying coins, sample item cards and a pretend Rush Hour ad button. Checked in a 390×844 phone render: no script errors.
### 2026-12-11: Chai Tapri Tycoon roadmap (Phase 1)
- The owner gave a new brief: a browser idle game "Chai Tapri Tycoon", budget ₹1,000–2,000, no Instagram, no real-money features, earn from ads and cosmetics. Roadmap first, code only after approval.
- Created `ChaiTapriTycoon/` with `README.md` (the brief) and `ROADMAP.md` (all 10 sections).
- Key choices in the roadmap:
  - own currencies (Chillar 🪙, Elaichi 💚), never "₹", and no cash-out, prizes or paid randomness (2025 online gaming law);
  - "Maggi" is a trademark, so the item is Masala Noodles; no brands, league or team names;
  - MVP: one city (Indore), 6 items, 6 staff, stall upgrades, away earnings, prestige (Nayi Shuruaat / Saakh ⭐), daily reward, 3 placeholder ad spots; no purchases in v1;
  - hosting on GitHub Pages / itch.io (₹0); optional domain; Play account reuse for the v3 Android app;
  - portals: Poki (50/50 on its traffic, 100% on yours, prefers web exclusive, selective) first, CrazyGames (Basic Launch has no ads/revenue; split not published) as the backup.
### 2026-12-08: animated roadmap for SkyCadet Lite
- The owner asked to monetize and market Lite first, and to show the roadmap as an animated flow.
- Published the animated page (link above):
  - a plane flies an 8-stop route, and each stop shows what Claude does and what the owner does;
  - an animated money flow: listing → free download → learn and fly → optional ad (many players, small amounts) or the full SkyCadet (fewer players, one-time);
  - a who-does-what table and 5 decisions.
- I had started making a trailer (a film script plus Movie Maker). The owner stopped it: they wanted the roadmap, not the assets yet. The film scripts were deleted and never committed.

### 2026-12-08: CI for SkyCadet Lite
- Added `.github/workflows/skycadet-lite-android.yml`. It runs on pushes to `SkyCadetLite/**` or the workflow file, and on manual dispatch.
- **`test` job:** the unit suite, then the lesson bot flies all 7 lessons and must report `7 passed`.
- **`android` job:** exports the debug APK, artifact **SkyCadetLite-debug-apk**.
- First run, green (about 4 minutes): https://github.com/MANISH50/SkyCadet/actions/runs/47965316640. Unit suite 173/173 and the course bot 7/7; the APK is about 24.6 MB.

### 2026-12-08: SkyCadet Lite and this memory file
- Created `SkyCadetLite/`, first named "SkyCadet Simple" and then renamed. Its `README.md` and `HANDOFF.md` list what was removed and how.
  - **The 7 lessons, in order:** L4_takeoff, S1_level, S2_climb, S3_turn, S6_descend, S8_glide, L7_landing. They are retitled 1–7, their steps are unchanged, and each one unlocks the next.
  - **Free flight:** SC-320 at SKC, day, clear weather. Starts: on the runway, on an ILS approach, or on short final.
  - **Removed:** missions, challenges and the daily challenge, the Hangar, the Settings and Logbook pages, Full Pilot with the store and billing plugin, and the other 13 lessons. `aircraft.json` is kept, because traffic uses the other planes.
- **Tests, run locally:**
  - full unit suite 173/173;
  - the lesson bot passed all 7 lessons with 3 stars each;
  - with `QA_DELAY=8`, all 7 still passed (a flap-speed penalty on take-off and a hard landing at 602 fpm, 2 stars);
  - free flight: the 3 starts and ABUSE=high, fueloff, stall and bank all landed and shut down.
- **Test changes:** the lesson count is now 7; the FD test uses a free-flight approach with an empty cabin; the menu-scroll test adds placeholder cards; tests for the removed features are gone; `screenshots.gd` was rewritten (groups `menu`, `lessons`, `free`).
- Added this `MEMORY.md`, and a rule in `CLAUDE.md` to read it at the start of each session and update it after each task.

### 2026-12-07: import, CLAUDE.md, roadmap
- Copied all the code from `MANISH50/SecretVaultApp` (commit 28932a2) into this repo, keeping this repo's `README.md`.
- Improved `CLAUDE.md`: the standard header, an architecture overview (flight.gd is the hub, the autoloads, data-driven JSON with `Expression` rules), how to run a single test, the screenshot command and the CI triggers.
- Wrote the launch and earnings roadmap as a Claude Doc (link above). It covers: where the game stands, the money options compared, a 4-phase roadmap, visual marketing by Claude agents, steps for this week, and the decisions needed from the owner.

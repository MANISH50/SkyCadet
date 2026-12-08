# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## SkyCadet project memory

This repo holds **SkyCadet** (`Games/SkyCadet/`), a beginner-friendly Android airliner flight sim.

It also holds **SkyCadet Lite** (`SkyCadetLite/`): a stripped copy of the game with only a 7-lesson fly-only training course (SC-320 only) and free flight. There are no missions, challenges, Hangar, Settings page or Full Pilot purchase. Its own `README.md` and `HANDOFF.md` say what was removed and how to run its tests. The notes below are written for the full game, but most apply to both. Its CI workflow is `.github/workflows/skycadet-lite-android.yml`: tests, the lesson bot over the whole course, then a debug APK (artifact **SkyCadetLite-debug-apk**).

**Tech stack:**
- Godot 4.3 and GDScript only.
- Everything is procedural: no imported models, textures or sounds.
- Every instruction is written in plain English.

Read these before starting work:
- `Games/SkyCadet/HANDOFF.md`: where every system lives, local commands and gotchas.
- `Games/SkyCadet/README.md`: what each feature does, as version sections (v2 … v4.12).
- `Games/SkyCadet/QA_REPORT.md`: the last full QA round, its fix status and the items still open.

## Working rules
- **Memory:** `MEMORY.md` at the repo root is the running log of this project: current state, decisions, open items and a dated log. Read it at the start of every session and after a context compaction. After each task, update it: add a log entry at the top and keep "Current state", "Decisions" and "Open items" up to date. Commit it with the task's changes.
- **Branch:** develop and push on the branch this session names. Earlier work (in the old SecretVaultApp repo) used `ccr-bf2da875-ax0l4b`; HANDOFF still names it. Open a PR only when asked.
- **Commit messages:** end every one with the attribution lines that the session supplies. Never put model names anywhere else: not in code, comments, docs or other commits.
- **Privacy:** keep the owner's personal details (email and so on) out of code, commits and external requests.
- **Definition of done:** a change is finished only when all four hold:
  1. the related unit tests pass;
  2. the play-through harness runs pass;
  3. README/HANDOFF are updated;
  4. it is committed and pushed, and the GitHub Actions run is green.

  Give the user the Actions run link. It carries the APK.
- **Ask first:** the user likes to approve big changes. When asked to "test independently", use subagents to test and report first; fix only after the user says yes.

## Architecture (big picture)
- **Scene flow:** `scenes/main_menu.tscn` (`main_menu.gd`: menus, Hangar, settings) fills `GameState.session`; `GameState` then changes to `scenes/flight.tscn`.
- **Autoloads:** `GameState` (settings, progress, current session, JSON data loading) and `Store` (Full Pilot purchase via the Play Billing plugin).
- **`flight.gd` is the hub.** It builds every subsystem in code with `ClassName.new()` (no scene tree wiring): `World`, `FlightModel`, `AircraftSystems`, `Autopilot`, `ATC`, `FlightMonitor`, `AircraftVisual`, `Effects`, `Traffic`, `Clouds`, `Guidance`, `SkyPath`, `Recorder`/`ReplayPlayer`, `CameraRig`, `CockpitUI`, `AudioManager`, `Coach`, `LessonRunner`. It steps them each physics frame and holds the glue: missions, ATC flow, callouts, crash, shutdown. Subsystems talk through `flight.gd`, not to each other.
- **Data-driven content.** Lessons, missions, challenges, coach rules, review text and plane definitions live in `data/*.json`. Coach rules and lesson step checks are strings evaluated with Godot `Expression` against `s`/`f`/`w`/`ap`, so a typo there fails at run time, not at compile time.
- Subsystem scripts use `class_name` (the scene and autoload scripts don't); after adding a new one, re-run `--import` or other scripts won't see it.
- `HANDOFF.md` has the file-by-file map of which script owns which feature.

## Build and delivery (CI)
The workflow is `.github/workflows/skycadet-android.yml`. Its jobs:
- Triggers: pushes that touch `Games/SkyCadet/**` or the workflow file, plus manual dispatch.
- `test`: the full suite, about 25–30 min.
- `android`: debug APK, artifact **SkyCadet-debug-apk**.
- `billing-plugin`: builds GodotGooglePlayBilling 2.0.0 from source into `.aar` files.
- `play-release`: signed AAB, artifact **SkyCadet-play-aab**.
  - It uses the secrets `SKYCADET_KEYSTORE_BASE64`, `SKYCADET_KEY_ALIAS` and `SKYCADET_KEY_PASSWORD`.
  - Without them it signs with a throwaway key and names the file `*-TEST-SIGNED.aab`.

Gotchas:
- Artifacts can't be downloaded inside a cloud session: the blob storage host is blocked. Send the user the run page link instead.
- There's no automatic upload to Google Play yet. It would need a service-account key as a secret.

## Local setup (cloud container)
```
mkdir -p ~/godot && cd ~/godot
curl -sL -o g.zip https://github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip && unzip -oq g.zip
G=~/godot/Godot_v4.3-stable_linux.x86_64
cd Games/SkyCadet && $G --headless --import --path .
```
Commands:
- **Compile check:** `$G --headless --path . res://tests/check_scripts.tscn`. Its "failed: game_state.gd / store.gd" result is a known false positive.
- **Selected tests:** `ONLY=test_a,test_b $G --headless --path . res://tests/run_tests.tscn > log 2>&1`. Always write to a file, because a parse error makes the run hang silently.
- **Full suite:** leave it to CI; it takes too long locally.
- **Unit tests** are the `test_*` functions in `tests/run_tests.gd`; `ONLY` takes their names. `ONLY_LESSON=<id>` limits the flying-school test to one lesson.
- **Screenshots:** `SHOTS=v49 VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 1920x1080x24" $G --path . res://tests/screenshots.tscn -- <outdir>` (groups v47, v48, v49…).
- **Log noise:** ignore `Parameter "m" is null` and `mesh_get_surface_count` spam.

## Play-through harnesses (`Games/SkyCadet/tests/qa/`)
The harnesses play the game obediently, like a beginner who follows the coach, and print one `RESULT OK|FAIL | …` line per run. They aren't exported (`tests/*` is excluded).

**Lessons:**
```
PLAY=lesson:ID[:PLANE],... $G --headless --path . -s res://tests/qa/boot_lesson.gd
```
Options:
- `QA_DELAY=8`: a hesitant pilot.
- `QA_DOIT_UI=1`: only DO IT FOR ME.
- `QA_AIR=5`: a trace line every 5 s.
- `QA_MAXT`: maximum sim time.

**Missions:**
```
PLAY=mission:ID[:PLANE] | challenge:ID | daily:x   with -s res://tests/qa/boot_mission.gd
```
Options:
- `TRAFFIC=0..2`;
- `BAD=goaround:<agl>|nogear|long|nogo|notoclr`;
- `EVENT_GA=<ft>`, `EVENT_ENG=<ft>`;
- `SKY_DEBUG=1`.

**Free flight and abuse:**
```
FREE=PLANE:START:AIRPORT:TIME:WEATHER:TRAFFIC   with -s res://tests/qa/boot_free.gd
```
Options:
- `ABUSE=stall|high|fueloff|gearup|bank|dive|random`, with `ABUSE_DUR` and `ABUSE_DELAY`;
- `MAXT`: maximum sim time (free flight uses `MAXT`, not `QA_MAXT`);
- `REAL=1`: real-time physics;
- `AIR_DBG=<t> AIR_EVERY=<frames>`: trace.

`ABUSE=gearup` is *expected* to end in a belly landing.

**Recommended regression set:**
- M1–M10;
- `lesson:` all 20, plus S4/S2/S6/E2 in `SC-T72`;
- `TRAFFIC=2` on M1/M7/M8;
- `ABUSE=high|fueloff|stall|bank`.

## Data and conventions
- **Mission IDs:** M1_first_revenue … M10_low_cloud.
- **Lesson IDs:** L1–L8, S1–S8, E1–E4. L8 is the shutdown lesson.
- **Planes:** SC-320 (default, free), SC-T72 turboprop, SC-190, SC-350 heavy.
- **Free version:** L1–L4, M1, the SC-320, day and clear weather, plus the daily challenge. Everything else comes with **Full Pilot**, a one-time Play Billing purchase (`full_pilot`).
- **`data/coach.json`:**
  - rules are checked in order (recover / step / wait / hint);
  - expressions use `s` = systems, `f` = flight model, `w` = flight scene, `ap` = autopilot;
  - save it with `json.dumps(indent=1, ensure_ascii=False) + "\n"`.
- **`data/lessons.json`:** save it with `indent=2`. Keep diffs small; don't re-format the whole file.
- **Per-plane numbers** (speeds, flap and gear limits, control names) come from `data/aircraft.json`. Never hard-code SC-320 speeds; see `_flap_spd()` and `deck_words()` in `flight.gd`.
- **`flight.gd`** is very large; grep for what you need. `coach_do()` holds every DO IT FOR ME action.

## Roadmap and open ideas
Open QA items (low impact):
- E1 lands 11–16 m off the centreline;
- the highlight arrow can cover text;
- long passive waits in some lessons;
- TCAS sense doesn't use the intruder's vertical speed.

Delivery:
- an automatic Google Play upload (internal track) from CI;
- the Play Console listing and the Full Pilot product set-up (see README "Free version and Full Pilot").

Add new plans here as they are agreed with the user.

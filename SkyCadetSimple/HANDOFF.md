# SkyCadet Simple – handoff notes

For what the game does, see `README.md`. For the full game this was cut from, see `Games/SkyCadet/HANDOFF.md`: the systems, file map, cockpit layout and "rules the tests depend on" there apply here too.

## How it was made
A copy of `Games/SkyCadet/` (v4.12), then stripped:
- `data/lessons.json`: only the 7 course lessons, retitled 1–7 with new summaries. Their steps are unchanged.
- `data/missions.json`, `data/challenges.json`, `scripts/core/store.gd` and `addons/GodotGooglePlayBilling/` deleted. The `Store` autoload and the editor plugin are gone from `project.godot`.
- `scripts/core/game_state.gd`: no missions, challenges, daily challenge, plane unlocks or Full Pilot. `lesson_unlocked()` is strictly one after another. `start_lesson()` and `start_free_flight()` always use the SC-320, and free flight is fixed to SKC, day, clear.
- `scripts/main_menu.gd`: only Home, Training and Free Flight pages.
- `scripts/flight.gd`: the mission and challenge set-up branches were removed from `_ready()`, and so was the "Taxi In & Shut Down" link after landing lessons. Other `mode == "mission"` checks are still there but are never true.
- `scripts/ui/cockpit_ui.gd`: an accident report only offers "Practise: <lesson>" when that lesson exists in this course.
- `data/aircraft.json` is unchanged: traffic and parked planes use the other types.

## Where things are
| Area | Files |
|---|---|
| Menu: Home, Training, Free Flight | `scripts/main_menu.gd` |
| Progress, unlock order, starting a session | `scripts/core/game_state.gd` |
| The course | `data/lessons.json` (save with `indent=2`) |
| Flight scene and everything in it | `scripts/flight.gd` and the subsystems it builds (see the full game's HANDOFF) |

## How to run things locally
```
G=<path to Godot_v4.3-stable_linux.x86_64>
cd SkyCadetSimple
$G --headless --import --path .
$G --headless --path . res://tests/check_scripts.tscn              # compile check; "failed: game_state.gd" is a known false positive
ONLY=test_a,test_b $G --headless --path . res://tests/run_tests.tscn > log 2>&1   # selected tests
$G --headless --path . res://tests/run_tests.tscn > full.log 2>&1   # full suite
PLAY=lesson:L4_takeoff,lesson:S1_level,lesson:S2_climb,lesson:S3_turn,lesson:S6_descend,lesson:S8_glide,lesson:L7_landing \
  $G --headless --path . -s res://tests/qa/boot_lesson.gd > lessons.log 2>&1      # the bot flies the whole course
FREE=SC-320:runway:SKC:day:clear:1 $G --headless --path . -s res://tests/qa/boot_free.gd > free.log 2>&1
SHOTS=menu VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 1920x1080x24" \
  $G --path . res://tests/screenshots.tscn -- <outdir>              # groups: menu, lessons, free
```
Always write test output to a file: a parse error makes the runner hang silently.

## Tests
- `tests/run_tests.gd` keeps the full game's tests for physics, coach, guidance, flight deck, landing guide, the Flying School lessons and the menu. Tests for missions, challenges, the shop, the Hangar, pushback, servicing, shutdown, traffic queues and the cold-and-dark lesson were removed with those features.
- `tests/qa/`: the lesson and free-flight play-through bots. The mission bot was removed.
- `tests/screenshots.gd` was rewritten for this version: menu, one shot per lesson, and the three free-flight starts.

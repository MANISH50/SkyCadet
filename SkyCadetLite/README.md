# SkyCadet Lite

A cut-down version of SkyCadet (`Games/SkyCadet/`) that keeps only the basic gameplay: learn to fly an airliner in a short, genuine training course, then practise in free flight.

It uses the same flight physics, cockpit, coach, hand gestures and 3D world as the full game. Everything else was removed.

## What you can do
- **Training:** 7 short lessons in the Cadet 320 (SC-320), in flying order. Each lesson opens when you pass the one before it.

  | # | Lesson | Starts | You learn |
  |---|---|---|---|
  | 1 | Take-off | At the runway holding point | Line up, set take-off thrust, rotate at VR, gear and flaps up |
  | 2 | Straight and Level | Flying at 5000 ft | Hold your height with the green ring |
  | 3 | Climb and Level Off | Flying at 5000 ft | Climb and stop exactly at 7000 ft |
  | 4 | Turns | Flying at 5000 ft | Bank to turn, roll out on a heading |
  | 5 | Go Down and Level Off | Flying at 7000 ft | Descend gently and level off at 3000 ft |
  | 6 | Follow the Glide Path | Far out on final | Stay on the 3-degree slope down to 500 ft |
  | 7 | Landing | On final | Flare at 30 ft, touch down in the zone, brake |

  The lessons are the full game's Take-off, Flying School (S1, S2, S3, S6, S8) and Landing lessons, unchanged apart from their titles and summaries.
- **Free flight:** the Cadet 320 at Cadet International, by day in clear weather, with no score. Start lined up on the runway, on an ILS approach, or on short final.

## What was removed (compared with the full game)
- Passenger flights (missions), challenges and the daily challenge.
- The Hangar: you only fly the Cadet 320. The other planes still appear as traffic and parked aircraft.
- The cold-and-dark start-up, taxi, cruise, ILS, shutdown and emergency lessons.
- The Settings page: every setting uses its default (Beginner assists, Medium graphics, right-handed).
- The Pilot Logbook page. Rank, XP, hours and landings still show on the main menu.
- The Full Pilot purchase, the shop and the Google Play Billing plugin. The game is entirely free.
- Free-flight choices of airport, time of day and weather.

The flight scene still contains the full game's code (`scripts/flight.gd` and the systems it builds). Only the ways into the removed modes were taken out, so that code is not reachable from the menus.

## Project
- Godot 4.3, GDScript only, everything procedural, as in the full game.
- Android package: `com.skycadet.lite` (the full game is `com.skycadet.flightacademy`), so both can be installed side by side.
- CI: `.github/workflows/skycadet-lite-android.yml` runs the tests and the lesson bot over the whole course, then builds a debug APK. Download it from the run page as the artifact **SkyCadetLite-debug-apk**.

See `HANDOFF.md` for where things are and how to run the tests.

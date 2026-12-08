extends Node
## Autoload: player progress, settings, and the session the flight scene should start.
## SkyCadet Simple: one plane (the Cadet 320), the fly-only training course and free flight.

const SAVE_PATH := "user://progress.json"
const RANKS := [
	{"name": "Cadet", "xp": 0},
	{"name": "Second Officer", "xp": 400},
	{"name": "First Officer", "xp": 1200},
	{"name": "Senior First Officer", "xp": 2600},
	{"name": "Captain", "xp": 4500},
	{"name": "Training Captain", "xp": 8000},
]

var progress := {
	"lessons": {},      # id -> best stars
	"missions": {},     # id -> best stars
	"xp": 0,
	"flights": 0,
	"landings": 0,
	"hours": 0.0,
	"best_landing_fpm": 0.0,
	"logbook": [],
	"badges": {},       # id -> date earned
	"reviews": {},      # id -> best after-flight review score
}
var settings := {
	"voice": true,
	"sound": true,
	"engine_sound": 0,          # 0 Simple, 1 Louder (higher, broader, speaker-safe)
	"head_motion": 1,           # 0 off, 1 normal, 2 strong: the pilot's body moves with the plane
	"glance_return": 1,         # 0 stay, 1 the view drifts back to the front after looking around
	"panel_light": 2,           # 0 night, 1 dim, 2 full: brightness of the instrument panel
	"left_hand": 0,             # 1 = stick on the right, thrust on the left (left-handed)
	"landing_guide": true,      # landing guide card on every approach (passenger and free flights)
	"crew_checklists": 1,       # 1 = the first officer can read the checklists with you
	"traffic": 1,               # 0 none, 1 less, 2 high (planes queue to take off and land)
	"invert_pitch": false,     # false = drag down to pull back (like a real stick)
	"sensitivity": 1.0,
	"auto_trim": true,
	"steady_stick": true,
	"easy_stick": true,         # Beginner: stick position = climb rate and bank (centre = hold height, wings level)
	"speed_helper": true,       # Beginner/Normal: autothrust looks after the speed after takeoff
	"aircraft": "SC-320",       # the only plane you fly (others appear as traffic)
	"surprises": false,
	"free_airport": "SKC",      # free flight: where to start
	"free_time": "day",         # day, sunset, night
	"free_weather": "clear",    # clear, rain, low_cloud, crosswind         # passenger flights: a random go-around or engine failure
	"show_guidance": true,      # green taxi chevrons
	"flight_guidance": true,    # flight director bars + sky-path hoops
	"assist": 0,                # 0 Beginner, 1 Normal, 2 Pro
	"quality": 1,               # 0 Low, 1 Medium, 2 High
	"haptics": true,
	"coach": true,              # step-by-step help in every mode
	"hand_hints": true,         # animated hand shows what to press
	"hint_delay": 2.0,          # seconds of hesitation before the hand appears
	"traffic_labels": true,     # name + distance tags on other aircraft and vehicles
}
const ASSIST_NAMES := ["Beginner", "Normal", "Pro"]
const QUALITY_NAMES := ["Low", "Medium", "High"]
const BADGES := {
	"first_solo": {"title": "First Solo", "desc": "Land any flight by yourself."},
	"landings_10": {"title": "Ten Landings", "desc": "Log 10 landings."},
	"butter": {"title": "Butter!", "desc": "Touch down softer than 100 ft/min."},
	"graduate": {"title": "Graduate", "desc": "Complete every lesson in the course."},
	"honours": {"title": "Honours Graduate", "desc": "3 stars in every lesson."},
	"captain": {"title": "Four Stripes", "desc": "Reach the rank of Captain."},
}
var session := {}
var persist := true   # tests switch this off so they never touch the player's save
var lessons: Array = []
var aircraft_types := {}       # id -> spec (data/aircraft.json)
var aircraft_order: Array = []


func _ready() -> void:
	lessons = _load_json("res://data/lessons.json")
	_load_aircraft()
	load_progress()


func _load_json(path: String) -> Array:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Missing data file " + path)
		return []
	var data = JSON.parse_string(f.get_as_text())
	return data if data is Array else []


func _load_aircraft() -> void:
	var f := FileAccess.open("res://data/aircraft.json", FileAccess.READ)
	if f == null:
		push_error("Missing data file aircraft.json")
		return
	var data = JSON.parse_string(f.get_as_text())
	if data is Dictionary:
		aircraft_types = data.get("types", {})
		aircraft_order = data.get("order", aircraft_types.keys())


## The spec of a plane (falls back to the SC-320).
func aircraft_spec(id: String = "") -> Dictionary:
	if aircraft_types.is_empty():
		_load_aircraft()
	if id == "":
		id = str(settings.get("aircraft", "SC-320"))
	return aircraft_types.get(id, aircraft_types.get("SC-320", {}))


func load_progress() -> void:
	if not persist:
		return
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text())
	if data is Dictionary:
		for k in data.get("progress", {}):
			progress[k] = data.progress[k]
		for k in data.get("settings", {}):
			settings[k] = data.settings[k]


func save_progress() -> void:
	if not persist:
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"progress": progress, "settings": settings}, "  "))


func lesson_by_id(id: String) -> Dictionary:
	for l in lessons:
		if l.id == id:
			return l
	return {}


## Wipes all progress (stars, XP, hours, logbook, badges, reviews...).
func reset_progress() -> void:
	for k in progress.keys():
		match typeof(progress[k]):
			TYPE_DICTIONARY: progress[k] = {}
			TYPE_ARRAY: progress[k] = []
			TYPE_INT: progress[k] = 0
			TYPE_FLOAT: progress[k] = 0.0
			TYPE_STRING: progress[k] = ""
			TYPE_BOOL: progress[k] = false
	save_progress()


func award_badge(id: String) -> bool:
	if not BADGES.has(id) or progress.badges.has(id):
		return false
	progress.badges[id] = Time.get_date_string_from_system()
	save_progress()
	return true


## The course opens one lesson at a time: each lesson unlocks when the one before it is passed.
func lesson_unlocked(index: int) -> bool:
	return index == 0 or progress.lessons.has(lessons[index].id) or progress.lessons.has(lessons[index - 1].id)


func rank_name() -> String:
	var name: String = RANKS[0].name
	for r in RANKS:
		if progress.xp >= r.xp:
			name = r.name
	return name


func next_rank_xp() -> int:
	for r in RANKS:
		if progress.xp < r.xp:
			return r.xp
	return progress.xp


func record_review(id: String, score: int) -> void:
	if id == "":
		return
	if not progress.has("reviews") or not progress.reviews is Dictionary:
		progress["reviews"] = {}
	progress.reviews[id] = maxi(int(progress.reviews.get(id, 0)), score)
	save_progress()


func best_review(id: String) -> int:
	return int(progress.get("reviews", {}).get(id, -1))


func record_result(kind: String, id: String, stars: int, xp: int, flight_seconds: float, landed: bool, landing_fpm: float) -> void:
	var table: Dictionary = progress.lessons
	if kind == "mission":
		table = progress.missions
	if stars > 0:
		table[id] = maxi(int(table.get(id, 0)), stars)
	progress.xp += xp
	progress.hours += flight_seconds / 3600.0
	if kind == "mission":
		progress.flights += 1
	if landed:
		progress.landings += 1
		if progress.best_landing_fpm == 0.0 or absf(landing_fpm) < absf(progress.best_landing_fpm):
			progress.best_landing_fpm = landing_fpm
	var log: Array = progress.logbook
	log.push_front({"kind": kind, "id": id, "stars": stars, "xp": xp, "date": Time.get_date_string_from_system()})
	if log.size() > 30:
		log.resize(30)
	save_progress()


func start_lesson(id: String) -> void:
	settings["aircraft"] = "SC-320"
	session = {"mode": "lesson", "id": id}
	get_tree().change_scene_to_file("res://scenes/flight.tscn")


## Free flight: the Cadet 320 at Cadet International, by day in clear weather.
func start_free_flight(start: String) -> void:
	settings["aircraft"] = "SC-320"
	session = {"mode": "free", "id": "free", "start": start, "airport": "SKC", "time": "day", "weather": "clear"}
	get_tree().change_scene_to_file("res://scenes/flight.tscn")


func go_to_menu() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

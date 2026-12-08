extends Node
## Renders screenshots of SkyCadet Simple for visual checks (needs a display / software GPU).
##   SHOTS=<group> xvfb-run godot --path . res://tests/screenshots.tscn -- <out_dir>
## Groups: menu (home, Training, Free Flight), lessons (one shot per lesson), free
## (the three free-flight starts). No SHOTS: all of them. QUALITY=0..2 sets the graphics quality.

var out_dir := "user://shots"


func _ready() -> void:
	GameState.persist = false
	if OS.has_environment("QUALITY"):
		GameState.settings.quality = int(OS.get_environment("QUALITY"))
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1920, 1080)
	var only := OS.get_environment("SHOTS")
	if only == "" or only == "menu":
		await _menu()
	if only == "" or only == "lessons":
		for l in GameState.lessons:
			await _scenario("lesson_" + str(l.id), {"mode": "lesson", "id": l.id}, "COCKPIT", func(f): pass, 2.0)
	if only == "" or only == "free":
		for st in ["runway", "approach", "final"]:
			await _scenario("free_" + st, {"mode": "free", "id": "free", "start": st, "airport": "SKC", "time": "day", "weather": "clear"}, "WIDE", func(f): pass, 2.0)
	get_tree().quit()


func _menu() -> void:
	var m: Node = load("res://scenes/main_menu.tscn").instantiate()
	add_child(m)
	await _frames(20)
	_save("menu_home")
	m.show_lessons()
	await _frames(10)
	_save("menu_training")
	m.show_free()
	await _frames(10)
	_save("menu_free_flight")
	m.queue_free()
	await _frames(2)


func _scenario(name: String, session: Dictionary, cam: String, setup: Callable, sim_seconds := 1.0) -> void:
	GameState.session = session
	var f: Node = load("res://scenes/flight.tscn").instantiate()
	add_child(f)
	await _frames(3)
	f.audio.enabled = false
	f.audio.voice_enabled = false
	f.camera.set_mode(cam)
	setup.call(f)
	await _frames(int(sim_seconds * 60))
	_save(name)
	f.queue_free()
	get_tree().paused = false
	await _frames(3)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _save(name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	print("saved ", name)

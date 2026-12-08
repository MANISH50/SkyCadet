extends Node
## Headless test suite. Run:
##   godot --headless --path . res://tests/run_tests.tscn
## Exits with code 0 when everything passes.

var failures := 0
var passes := 0


func check(cond: bool, name: String, detail := "") -> void:
	if cond:
		passes += 1
		print("  PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		failures += 1
		print("  FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _ready() -> void:
	if OS.has_environment("ONLY"):
		GameState.persist = false
		GameState.settings.assist = 1
		for n in OS.get_environment("ONLY").split(","):
			await call(n)
		print("== %d passed, %d failed ==" % [passes, failures])
		get_tree().quit(1 if failures > 0 else 0)
		return
	print("== SkyCadet Simple tests ==")
	GameState.persist = false
	GameState.settings.assist = 1
	test_atmosphere()
	test_vspeeds()
	test_takeoff_roll()
	test_stall()
	test_idle_glide()
	test_level_flight_hands_off()
	test_turn()
	test_taxi_handling()
	test_engine_start()
	test_apu_needed_for_start()
	test_lesson_conditions_parse()
	test_checklist_conditions_parse()
	test_ils_geometry()
	test_badges()
	test_beginner_assists()
	await test_flight_director()
	await test_rewind()
	await test_coach_rules()
	await test_coach_recovery()
	await test_hand_hint()
	await test_roads_and_traffic()
	test_single_action_steps()
	await test_steady_stick()
	await test_easy_stick()
	await test_flying_school()
	test_aircraft_types()
	await test_aircraft_level_speed()
	await test_v45_goaround_route()
	test_v46_engine_sound()
	await test_v48_flight_deck()
	await test_v49_realism()
	await test_landing_guide()
	await test_menu_scroll()
	await test_qa_fixes()
	print("== %d passed, %d failed ==" % [passes, failures])
	get_tree().quit(1 if failures > 0 else 0)


func new_fm(pax := 120) -> FlightModel:
	var fm := FlightModel.new()
	fm.payload_kg = pax * 100.0
	fm.fuel_kg = 7000.0
	return fm


func test_atmosphere() -> void:
	print("atmosphere")
	check(is_equal_approx(FlightModel.density(0.0), 1.225), "sea level density")
	check(absf(FlightModel.density(3048.0) - 0.905) < 0.01, "density at 10 000 ft", str(FlightModel.density(3048.0)))


func test_vspeeds() -> void:
	print("v-speeds")
	var fm := new_fm()
	var v := fm.v_speeds()
	check(v.vr > 125 and v.vr < 155, "VR plausible for a 61 t airliner", str(v))
	check(v.vapp > 120 and v.vapp < 150, "Vapp plausible", str(v.vapp))
	check(v.v1 < v.vr and v.vr < v.v2, "V1 < VR < V2")


func test_takeoff_roll() -> void:
	print("takeoff roll")
	var fm := new_fm()
	var sys := AircraftSystems.new()
	sys.set_engines_running()
	sys.parking_brake = false
	sys.flaps_lever = 2
	fm.flaps_deg = 5.0
	fm.place_on_ground(Vector3.ZERO, 90.0)
	sys.throttle = 1.0
	var v := fm.v_speeds()
	var t := 0.0
	var dist_vr := -1.0
	var lift_off_dist := -1.0
	while t < 90.0:
		if fm.ias_kt >= v.vr:
			if dist_vr < 0.0:
				dist_vr = fm.pos.x
			fm.elevator = 0.65 if fm.pitch_deg < 14.0 else 0.0
		sys.update(1.0 / 60.0, fm)
		fm.step(1.0 / 60.0)
		t += 1.0 / 60.0
		if not fm.on_ground and lift_off_dist < 0.0:
			lift_off_dist = fm.pos.x
		if fm.agl_ft > 400:
			break
	check(dist_vr > 900.0 and dist_vr < 2200.0, "ground roll to VR 900-2200 m", "%.0f m" % dist_vr)
	check(lift_off_dist > 0.0 and lift_off_dist < 2700.0, "lifts off before the end of a 3 km runway", "%.0f m" % lift_off_dist)
	check(fm.agl_ft > 400.0, "climbs to 400 ft", "%.0f ft after %.0f s, VS %.0f" % [fm.agl_ft, t, fm.vs_fpm])
	check(not fm.tail_strike, "no tail strike with a normal rotation")


func test_stall() -> void:
	print("stall")
	var fm := new_fm()
	fm.place_in_air(Vector3(0, 3000, 0), 90.0, 130.0, 0.0)
	var t := 0.0
	var warned := false
	var stalled := false
	while t < 30.0:
		fm.elevator = 1.0
		fm.step(1.0 / 60.0)
		warned = warned or fm.stall_warning
		stalled = stalled or fm.stalled
		t += 1.0 / 60.0
	check(warned, "stall warning when pulling at low speed")
	check(stalled, "aircraft stalls when the pull is held")


func test_idle_glide() -> void:
	print("idle glide")
	var fm := new_fm()
	fm.place_in_air(Vector3(0, 3000, 0), 90.0, 220.0, 0.0)
	for i in 60 * 60:
		fm.step(1.0 / 60.0)
	check(fm.pos.y < 3000.0 - 300.0, "aircraft descends with idle thrust", "%.0f m" % fm.pos.y)
	check(fm.ias_kt > 150.0 and fm.ias_kt < 320.0, "airspeed stays sane hands-off", "%.0f kt" % fm.ias_kt)
	check(absf(fm.roll_deg) < 5.0, "wings stay level", "%.1f deg" % fm.roll_deg)


func test_level_flight_hands_off() -> void:
	print("cruise thrust hands-off")
	var fm := new_fm()
	var sys := AircraftSystems.new()
	sys.set_airborne(0, false)
	sys.throttle = 0.62
	fm.gear_pos = 0.0
	fm.place_in_air(Vector3(0, 3000, 0), 90.0, 250.0, 0.0)
	var alt0 := fm.pos.y
	var max_dev := 0.0
	for i in 60 * 90:
		sys.update(1.0 / 60.0, fm)
		fm.step(1.0 / 60.0)
		max_dev = maxf(max_dev, absf(fm.pos.y - alt0))
	check(max_dev < 900.0, "phugoid stays bounded over 90 s", "max dev %.0f m, now %.0f kt" % [max_dev, fm.ias_kt])


func test_turn() -> void:
	print("banked turn")
	var fm := new_fm()
	var sys := AircraftSystems.new()
	sys.set_airborne(0, false)
	sys.throttle = 0.7
	fm.gear_pos = 0.0
	fm.place_in_air(Vector3(0, 3000, 0), 90.0, 250.0, 0.0)
	var h0 := fm.heading_deg
	for i in 60 * 30:
		fm.aileron = 0.5 if fm.roll_deg < 25.0 else 0.0
		fm.elevator = 0.15
		sys.update(1.0 / 60.0, fm)
		fm.step(1.0 / 60.0)
	var turned := wrapf(fm.heading_deg - h0, -180, 180)
	check(turned > 30.0, "right bank turns the aircraft right", "%.0f deg in 30 s, bank %.0f" % [turned, fm.roll_deg])


func test_taxi_handling() -> void:
	print("taxi handling")
	var fm := new_fm()
	var sys := AircraftSystems.new()
	sys.set_engines_running()
	sys.parking_brake = false
	fm.place_on_ground(Vector3.ZERO, 0.0)
	sys.throttle = 0.25
	_run(sys, fm, 12.0)
	sys.throttle = 0.0
	_run(sys, fm, 30.0)
	check(fm.gs_kt > 4.0 and fm.gs_kt < 30.0, "breakaway thrust then idle gives a taxi speed", "%.1f kt" % fm.gs_kt)
	var h0 := fm.heading_deg
	fm.rudder = 0.5
	_run(sys, fm, 2.0)
	var rate := wrapf(fm.heading_deg - h0, -180, 180) / 2.0
	check(rate > 1.0 and rate < 15.0, "half tiller turns gently", "%.1f deg/s at %.0f kt" % [rate, fm.gs_kt])
	fm.rudder = 0.0
	sys.parking_brake = false
	fm.brake = 1.0
	for i in 600:
		sys.update(1.0 / 60.0, fm)
		fm.brake = 1.0
		fm.step(1.0 / 60.0)
	check(fm.gs_kt < 0.5, "brakes stop the aircraft", "%.2f kt" % fm.gs_kt)


func test_engine_start() -> void:
	print("engine start sequence")
	var fm := new_fm()
	fm.place_on_ground(Vector3.ZERO, 0.0)
	var sys := AircraftSystems.new()
	sys.set_cold_and_dark()
	sys.battery = true
	sys.apu_master = true
	sys.apu_start = true
	_run(sys, fm, 40.0)
	check(sys.apu_running, "APU reaches AVAIL", "%.0f%%" % sys.apu_n)
	sys.apu_bleed = true
	sys.fuel_pumps = true
	sys.eng_mode_start = true
	sys.engines[1].start = true
	_run(sys, fm, 15.0)
	check(sys.engines[1].n2 > 20.0, "engine 2 cranks above 20% N2", "%.1f" % sys.engines[1].n2)
	sys.engines[1].fuel = true
	_run(sys, fm, 30.0)
	check(sys.engine_running(1), "engine 2 lights off and stabilises", sys.engine_state_name(1))
	check(not sys.engines[1].hot_start, "no hot start when fuel added after 20% N2")
	check(absf(sys.engines[1].n1 - 20.0) < 1.0, "idle N1 about 20%", "%.1f" % sys.engines[1].n1)


func test_apu_needed_for_start() -> void:
	print("no bleed air, no start")
	var fm := new_fm()
	fm.place_on_ground(Vector3.ZERO, 0.0)
	var sys := AircraftSystems.new()
	sys.set_cold_and_dark()
	sys.battery = true
	sys.eng_mode_start = true
	sys.engines[0].start = true
	_run(sys, fm, 10.0)
	check(sys.engines[0].n2 < 1.0, "engine does not crank without APU bleed")


func _run(sys: AircraftSystems, fm: FlightModel, seconds: float) -> void:
	for i in int(seconds * 60.0):
		sys.update(1.0 / 60.0, fm)
		fm.step(1.0 / 60.0)


func test_lesson_conditions_parse() -> void:
	print("lesson data")
	var bad := 0
	var count := 0
	for l in GameState.lessons:
		for st in l.steps:
			var c: String = st.get("cond", "")
			if c == "":
				continue
			count += 1
			var e := Expression.new()
			if e.parse(c, ["s", "f", "w", "ap"]) != OK:
				bad += 1
				print("    bad condition in ", l.id, ": ", c, " -> ", e.get_error_text())
	check(GameState.lessons.size() == 7, "7 course lessons loaded")
	check(bad == 0, "all %d lesson conditions parse" % count)


func test_checklist_conditions_parse() -> void:
	var bad := 0
	for cl in CockpitUI.CHECKLISTS:
		for item in cl.items:
			var e := Expression.new()
			if e.parse(item[2], ["s", "f", "w", "ap"]) != OK:
				bad += 1
				print("    bad checklist condition: ", item[2])
	check(bad == 0, "all checklist conditions parse")


func test_ils_geometry() -> void:
	print("ILS geometry")
	var appr := {"threshold": Vector3(-1500, 0, 0), "heading": 90.0, "length": 3000.0}
	var on := Autopilot.ils_deviation_for(appr, Vector3(-1500 - 5000, tan(deg_to_rad(3.0)) * 5300.0, 0))
	check(absf(on.gs_deg) < 0.05 and absf(on.loc_deg) < 0.05, "on the beam at 5 km", str(on))
	var right := Autopilot.ils_deviation_for(appr, Vector3(-6500, 280, 300))
	check(right.loc_deg > 0.0, "south of runway 09 course is right of course")


# ---------------------------------------------------------------- integration
func _spawn(session: Dictionary) -> Node:
	GameState.session = session
	var scene: PackedScene = load("res://scenes/flight.tscn")
	var f := scene.instantiate()
	add_child(f)
	await get_tree().process_frame
	return f


func test_badges() -> void:
	print("badges")
	GameState.progress.badges = {}
	check(GameState.award_badge("butter"), "a new badge is awarded")
	check(not GameState.award_badge("butter"), "a badge is only awarded once")
	check(not GameState.award_badge("no_such_badge"), "unknown badges are rejected")
	GameState.progress.badges = {}


func test_beginner_assists() -> void:
	print("beginner assists")
	var fm := new_fm()
	fm.place_in_air(Vector3(0, 3000, 0), 90.0, 220.0, 0.0)
	var fake := _AssistHost.new()
	fake.fm = fm
	GameState.settings.assist = 0
	var max_bank := 0.0
	var stalled := false
	for i in 60 * 25:
		fm.aileron = 1.0
		fm.elevator = 1.0
		fake.apply()
		fm.step(1.0 / 60.0)
		max_bank = maxf(max_bank, absf(fm.roll_deg))
		stalled = stalled or fm.stalled
	GameState.settings.assist = 1
	check(max_bank < 40.0, "bank protection holds the bank near 33 degrees", "%.0f deg" % max_bank)
	check(not stalled, "stall protection prevents a stall with full back stick")


class _AssistHost:
	## Runs the flight scene's Beginner assist logic against a bare FlightModel.
	var fm: FlightModel
	func apply() -> void:
		var crit := fm.critical_alpha()
		if fm.alpha > crit - deg_to_rad(3.0) and fm.elevator > -0.15:
			fm.elevator = minf(fm.elevator, -0.15)
		if absf(fm.roll_deg) > 33.0 and signf(fm.aileron) != -signf(fm.roll_deg):
			fm.aileron = -signf(fm.roll_deg) * 0.3


func _sim(f, seconds: float) -> void:
	for i in int(seconds * 60.0):
		f._sim_step(1.0 / 60.0)
		if f.finished:
			return


func test_flight_director() -> void:
	print("integration: hand-flying the ILS by following only the flight director bars")
	var f = await _spawn({"mode": "free", "id": "free", "start": "approach", "airport": "SKC", "time": "day", "weather": "clear"})
	f.set_physics_process(false)
	f.audio.enabled = false
	f.audio.voice_enabled = false
	f.fm.payload_kg = 0.0   # an empty cabin, as in the full game's ILS lesson this test was written for
	f.ap.disengage()
	f.ap.athr_on = true
	f.ap.spd_sel = 180
	f.sys.flaps_lever = 2
	var fm: FlightModel = f.fm
	var g: Guidance = f.guidance
	var worst_v := 0.0
	var worst_l := 0.0
	var approach_seen := false
	for i in 60 * 200:
		# A pilot who simply puts the aircraft symbol on the flight-director cross.
		var e := clampf((g.fd_pitch - fm.pitch_deg) * 0.12 - rad_to_deg(fm.q) * 0.05, -0.6, 0.6)
		var a := clampf((g.fd_roll - fm.roll_deg) * 0.05, -0.6, 0.6)
		f.ui.yoke.value = Vector2(a, e) if g.valid else Vector2.ZERO
		f.ui.refresh(1.0 / 60.0)
		f._sim_step(1.0 / 60.0)
		if g.mode == "APPROACH":
			approach_seen = true
			if f.ils.dist_m < 12000.0:
				worst_v = maxf(worst_v, absf(g.vertical_error_m))
				worst_l = maxf(worst_l, absf(g.lateral_error_m))
		if fm.agl_ft < 300.0:
			break
	check(approach_seen, "guidance switches to APPROACH mode")
	check(worst_l < 120.0, "following the FD keeps the localizer inside 12 km", "worst %.0f m" % worst_l)
	check(worst_v < 60.0, "following the FD keeps the glide path inside 12 km", "worst %.0f m" % worst_v)
	check(f.guidance.path.size() > 0, "sky-path hoops generated")
	f.queue_free()
	await get_tree().process_frame


func test_rewind() -> void:
	print("integration: rewind and crash recovery")
	var f = await _spawn({"mode": "lesson", "id": "L7_landing"})
	f.set_physics_process(false)
	f.audio.enabled = false
	f.audio.voice_enabled = false
	_sim(f, 12.0)
	var snaps: Array = f.recorder.snaps
	var expected: Vector3 = snaps[snaps.size() - 20].fm.pos
	var pos_now: Vector3 = f.fm.pos
	f.rewind(10.0)
	check(f.fm.pos.is_equal_approx(expected), "rewind restores the position from 10 s earlier", "%.0f m back" % pos_now.distance_to(f.fm.pos))
	_sim(f, 3.0)
	check(not f.finished and f.fm.alt_ft > 300.0, "simulation continues after rewind")
	f.monitor._crash("test crash")
	f.finish_flight(false)
	check(f.finished, "crash ends the flight")
	f.rewind(10.0)
	check(not f.finished and f.monitor.crash_reason == "" and not get_tree().paused, "rewind after a crash resumes flying")
	_sim(f, 2.0)
	f.queue_free()
	get_tree().paused = false
	await get_tree().process_frame


func test_coach_rules() -> void:
	print("coach rules")
	var f = await _spawn({"mode": "free", "id": "free", "start": "gate_cold"})
	f.set_physics_process(false)
	f.audio.enabled = false
	var bad := []
	var raw = JSON.parse_string(FileAccess.open("res://data/coach.json", FileAccess.READ).get_as_text())
	check(f.coach.rules.size() == raw.size(), "all %d coach rules parse" % raw.size())
	for r in f.coach.rules:
		f.coach._true(r)
		if r._expr.has_execute_failed():
			bad.append(r.id)
		var h: String = r.get("highlight", "")
		if h != "" and not f.ui.controls.has(h):
			bad.append(r.id + ":" + h)
	for l in GameState.lessons:
		for st in l.steps:
			var h: String = st.get("highlight", "")
			if h != "" and not f.ui.controls.has(h):
				bad.append(l.id + ":" + h)
	check(bad.is_empty(), "every rule evaluates and every highlight exists", str(bad))
	f.lesson_next()   # dismiss the brief
	for i in 30:
		f._update_help(0.1)
	check(str(f.coach.current.get("id", "")) == "s_bat", "cold & dark: first step is the battery", str(f.coach.current.get("id", "")))
	check(f.ui.instructor.visible and "BAT" in f.ui.instr_text.text, "coach text shown", f.ui.instr_text.text)
	f.queue_free()
	await get_tree().process_frame


func test_coach_recovery() -> void:
	print("coach recovery rules")
	var cases := [
		["bank 60 right", func(fm): fm.basis = Basis.from_euler(Vector3(fm.pitch, -fm.heading, -deg_to_rad(60.0)), EULER_ORDER_YXZ), "r_bank_right"],
		["dive", func(fm): fm.basis = Basis.from_euler(Vector3(-deg_to_rad(20.0), -fm.heading, 0), EULER_ORDER_YXZ), "r_dive"],
		["nose high", func(fm): fm.basis = Basis.from_euler(Vector3(deg_to_rad(28.0), -fm.heading, 0), EULER_ORDER_YXZ), "r_nose_high|r_stall"],
	]
	for c in cases:
		var f = await _spawn({"mode": "free", "id": "free", "start": "approach"})
		f.set_physics_process(false)
		f.audio.enabled = false
		f.lesson_next()
		f.ap.disengage()
		c[1].call(f.fm)
		f._sim_step(1.0 / 60.0)
		for i in 10:
			f._update_help(0.1)
		check(str(f.coach.current.get("id", "")) in str(c[2]).split("|"), "recovery for %s within 1 s" % c[0], str(f.coach.current.get("id", "")))
		check(f.ui.yoke.alarm == (str(f.coach.current.get("highlight", "")) == "yoke"), "stick pad glows for %s" % c[0])
		f.queue_free()
		await get_tree().process_frame


func test_hand_hint() -> void:
	print("hand hints")
	var f = await _spawn({"mode": "free", "id": "free", "start": "gate_cold"})
	f.set_physics_process(false)
	f.audio.enabled = false
	f.lesson_next()
	GameState.settings.hint_delay = 5.0
	for i in 40:
		f._update_help(0.1)
	check(not f.ui.hand.playing, "no hand before the delay")
	for i in 30:
		f._update_help(0.1)
	check(f.ui.hand.playing and f.ui.hand.target == f.ui.controls["btn.overhead"], "hand taps OVHD first (BAT is inside it)")
	for i in 160:
		f._update_help(0.1)
		f.ui.hand._process(0.1)
	check(f.ui.instr_doit.visible, "DO IT FOR ME offered when still stuck after the demonstration")
	f.coach_do_current()
	check(f.sys.battery, "DO IT FOR ME turns the battery on")
	GameState.settings.coach = false
	f.ui.hand.stop()
	for i in 200:
		f._update_help(0.1)
	check(not f.ui.hand.playing, "no hand when the Coach is switched off")
	GameState.settings.coach = true
	GameState.settings.hint_delay = 8.0
	f.queue_free()
	await get_tree().process_frame


func test_aircraft_types() -> void:
	print("planes: data, V-speeds, SC-320 unchanged")
	check(GameState.aircraft_order.size() == 4, "4 planes in the hangar", str(GameState.aircraft_order))
	var base := FlightModel.new()
	var f320 := FlightModel.new()
	f320.load_type(GameState.aircraft_spec("SC-320"))
	var same := true
	for k in ["wing_area", "wing_span", "empty_mass", "max_thrust_per_engine", "gear_height", "tail_strike_pitch", "cd0", "vmo_kt", "gear_limit_kt", "pitch_rate_deg", "roll_rate_deg", "thrust_speed_lapse"]:
		if not is_equal_approx(float(base.get(k)), float(f320.get(k))):
			same = false
			print("    SC-320 differs: ", k, " ", base.get(k), " vs ", f320.get(k))
	check(same and base.flap_limits == f320.flap_limits, "SC-320 numbers unchanged by the data file")
	for id in GameState.aircraft_order:
		var sp: Dictionary = GameState.aircraft_spec(id)
		var fm := FlightModel.new()
		fm.load_type(sp)
		fm.fuel_kg = float(sp.fuel_capacity_kg) * 0.3
		fm.payload_kg = float(sp.seats) * 0.8 * 95.0
		var v := fm.v_speeds()
		check(v.vapp < fm.flap_limits[-1] - 15.0 and v.v2 < fm.flap_limits[2] - 15.0 and v.green_dot < fm.vmo_kt - 60.0,
			"[%s] V-speeds fit the flap limits" % id, "vr %d v2 %d vapp %d green dot %d" % [v.vr, v.v2, v.vapp, v.green_dot])


func test_aircraft_level_speed() -> void:
	print("planes: climb thrust in level flight stays below top speed")
	for id in GameState.aircraft_order:
		var f = await _spawn({"mode": "free", "id": "free", "start": "approach", "aircraft": id})
		f.set_physics_process(false)
		f.audio.enabled = false
		f.ap.appr_armed = false
		f.ap.alt_sel = f.fm.alt_ft
		f.ap.athr_on = false
		f.ap.ap_on = true
		f.sys.gear_down = false
		f.sys.flaps_lever = 0
		f.sys.throttle = 0.82
		f.speed_helper_off = true
		var dt := 1.0 / 60.0
		var vmax := 0.0
		for i in 60 * 240:
			f._sim_step(dt)
			vmax = maxf(vmax, f.fm.ias_kt)
		check(vmax < f.fm.vmo_kt and f.fm.ias_kt > f.fm.v_speeds().green_dot, "[%s] climb thrust, level: %.0f kt (top speed %.0f)" % [id, f.fm.ias_kt, f.fm.vmo_kt], "max %.0f" % vmax)
		f.queue_free()
		await get_tree().process_frame


func test_roads_and_traffic() -> void:
	print("roads, cars and traffic liveries")
	var f = await _spawn({"mode": "free", "id": "free", "start": "gate_engines_running"})
	f.set_physics_process(false)
	f.audio.enabled = false
	var roads: Roads = f.world.roads
	check(roads.roads.size() > 20, "road network built", "%d roads" % roads.roads.size())
	# No road may touch the runway, taxiways, apron or the runway / approach-light corridor.
	var bad := 0
	for r in roads.roads:
		var ap: Airport = f.world.airports[r.airport]
		for p in r.pts:
			var l: Vector3 = ap.to_local(p)
			if ap.is_paved_local(l.x, l.z) or (absf(l.z) < 80.0 and absf(l.x) < 2500.0):
				bad += 1
	check(bad == 0, "roads stay clear of runway, taxiways, apron and approach corridor", "%d bad points" % bad)
	# Cars drive along their roads for a minute and stay on the road surface.
	for i in 3600:
		roads.update(1.0 / 60.0, f.world.airports["SKC"].global_position, false)
	var off := 0
	var checked := 0
	for i in roads.cars.size():
		var r: Dictionary = roads.roads[roads.cars[i].road]
		if r.airport != "SKC":
			continue
		checked += 1
		var tf: Transform3D = roads.car_pose(roads.cars[i])
		if not roads.on_road(tf.origin, 0.5):
			off += 1
	check(checked > 20 and off == 0, "cars stay on the roads after 60 s", "%d cars checked, %d off road" % [checked, off])
	# Other airliners never wear the player's colours.
	var ap: Airport = f.world.airports["SKC"]
	f.traffic._spawn_arrival(ap)
	f.traffic._spawn_departure(ap)
	var own := 0
	for tp in f.traffic.planes:
		if tp.visual.livery.name == "SkyCadet" or not tp.callsign.begins_with(tp.visual.livery.name):
			own += 1
	check(own == 0, "AI aircraft have their own airline livery and matching callsign")
	f.traffic._update_labels()
	var shown := 0
	for tp in f.traffic.planes:
		if tp.label.visible and tp.label.text != "":
			shown += 1
	check(shown >= 1, "traffic labels show name and distance", str(f.traffic.planes[0].label.text).replace("\n", " / "))
	f.queue_free()
	await get_tree().process_frame


func test_single_action_steps() -> void:
	print("guide steps ask for one thing at a time")
	var keys := ["s.battery", "s.apu_bleed", "s.apu_master", "s.fuel_pumps", "s.seatbelt_sign", "s.beacon", "s.nav_lights",
		"s.strobe", "s.landing_lights", "s.taxi_lights", "s.spoilers_armed", "s.autobrake", "s.transponder", "s.reverse",
		"s.flaps_lever", "ap.spd_sel", "ap.hdg_sel", "ap.alt_sel", "s.parking_brake", "s.gear_down"]
	var bad := []
	var no_hint := []
	for l in GameState.lessons:
		for i in l.steps.size():
			var st: Dictionary = l.steps[i]
			var c: String = st.get("cond", "")
			if c == "":
				continue
			var n := 0
			for k in keys:
				if k in c:
					n += 1
			if n > 1:
				bad.append("%s#%d" % [l.id, i])
			var h: String = st.get("highlight", "")
			if (h == "" or h in ["pfd", "nd", "ewd"]) and not st.has("eta") and not st.has("watch"):
				no_hint.append("%s#%d" % [l.id, i])
	check(bad.is_empty(), "no lesson step asks for two switches at once", str(bad))
	check(no_hint.is_empty(), "every lesson step has a hand gesture or a wait timer", str(no_hint))


func _trainee_action(f, h: String, cond: String) -> void:
	var sys: AircraftSystems = f.sys
	if f.eval_condition(cond):
		return
	match h:
		"btn.overhead": f.ui.open_panel("overhead")
		"btn.pedestal": f.ui.open_panel("pedestal")
		"ovh.battery": sys.battery = not sys.battery
		"ovh.nav": sys.nav_lights = true
		"ovh.apu_master": sys.apu_master = not sys.apu_master
		"ovh.apu_start": sys.apu_start = true
		"ovh.apu_bleed":
			if cond.begins_with("not"):
				sys.apu_bleed = false; sys.apu_master = false
			else:
				sys.apu_bleed = true
		"ovh.fuel_pumps": sys.fuel_pumps = true
		"ovh.seatbelt": sys.seatbelt_sign = true
		"ovh.beacon": sys.beacon = true
		"btn.atc": f.atc.request()
		"pbrake": sys.parking_brake = "s.parking_brake" in cond and not "not s.parking_brake" in cond
		"ped.eng_mode": sys.eng_mode_start = not sys.eng_mode_start
		"ped.eng1_start": f.press_engine_start(0)
		"ped.eng2_start": f.press_engine_start(1)
		"ped.eng1_fuel": sys.engines[0].fuel = true
		"ped.eng2_fuel": sys.engines[1].fuel = true


## Spawns a cruise at 8000 ft / 250 kt with the autopilot off and the autothrust on.
func _cruise_8000(assist: int):
	GameState.settings.assist = assist
	var f = await _spawn({"mode": "lesson", "id": "S1_level"})
	f.set_physics_process(false)
	f.audio.enabled = false
	f.ap.disengage()
	f.ap.spd_sel = 250
	f.ap.athr_on = true
	f.fm.place_in_air(Vector3(f.fm.pos.x, 8000.0 / FlightModel.M_TO_FT, f.fm.pos.z), 90.0, 250.0, 0.0)
	f.monitor.took_off = true
	f.ap.alt_sel = 8000
	f._hold_gamma = INF
	f._hold_alt = INF
	f._easy_alt = INF
	return f


func _stick(f, e: float, a: float = 0.0) -> void:
	f.ui.yoke.value = Vector2(a, e)
	f.ui.elevator = e
	f.ui.aileron = a


func test_steady_stick() -> void:
	print("steady stick: let go and the plane keeps flying straight")
	for assist in [0, 1]:
		var f = await _cruise_8000(assist)
		_stick(f, 0.0)
		var lo := 99999.0
		var hi := -99999.0
		for i in 60 * 60:
			f._sim_step(1.0 / 60.0)
			if OS.has_environment("SKY_DEBUG") and i % 120 == 0:
				print("t=%d alt=%.0f vs=%.0f hold=%s e=%.2f ias=%.0f ap=%s holdalt=%s g=%s easy=%s cmd=%.0f ealt=%s pitch=%.1f a=%.1f" % [i / 60, f.fm.alt_ft, f.fm.vs_fpm, f.path_hold_active, f.fm.elevator, f.fm.ias_kt, f.ap.ap_on, f._hold_alt, f._hold_gamma, f.easy_active, f.easy_vs_cmd, f._easy_alt, f.fm.pitch_deg, f.fm.alpha_deg])
			if i > 60 * 5:
				lo = minf(lo, f.fm.alt_ft)
				hi = maxf(hi, f.fm.alt_ft)
		check(hi - 8000.0 < 100.0 and 8000.0 - lo < 100.0, "hands-off at 8000 ft holds the height (%s)" % GameState.ASSIST_NAMES[assist], "%.0f..%.0f ft" % [lo, hi])
		check(absf(f.fm.roll_deg) < 3.0, "wings stay level hands-off", "%.1f deg" % f.fm.roll_deg)
		# A short pull, then let go: the plane settles into a steady climb without bouncing.
		f.ap.alt_sel = 12000
		_stick(f, 0.5)
		_sim(f, 2.0)
		_stick(f, 0.0)
		_sim(f, 3.0)
		var flips := 0
		var last := signf(f.fm.vs_fpm)
		var vs0: float = f.fm.vs_fpm
		for i in 60 * 20:
			f._sim_step(1.0 / 60.0)
			var sg := signf(f.fm.vs_fpm)
			if sg != last and absf(f.fm.vs_fpm) > 50.0:
				flips += 1
				last = sg
		if assist == 0:
			# Easy stick: let go = hold the height, so it levels off smoothly instead.
			check(flips <= 1 and absf(f.fm.vs_fpm) < 150.0, "Easy stick: after a short pull it levels off smoothly", "vs %.0f -> %.0f, flips %d" % [vs0, f.fm.vs_fpm, flips])
		else:
			check(flips <= 1 and f.fm.vs_fpm > 200.0, "after a short pull the climb stays steady", "vs %.0f -> %.0f, flips %d" % [vs0, f.fm.vs_fpm, flips])
		f.queue_free()
		await get_tree().process_frame
	# Pro: raw aircraft, no steady stick.
	var g = await _cruise_8000(2)
	_stick(g, 0.0)
	_sim(g, 2.0)
	check(not g.path_hold_active, "Pro flies the raw aircraft (no steady stick)")
	g.queue_free()
	await get_tree().process_frame
	GameState.settings.assist = 1


## A pilot who only does what the hint says: a short small drag the right way, then lets go.
func _follow_hint(f, t: float) -> void:
	var id: String = str(f.coach.current.get("id", ""))
	var inv: float = -1.0 if GameState.settings.get("invert_pitch", false) else 1.0
	var e := 0.0
	var a := 0.0
	if fmod(t, 4.0) < 0.8:
		if id.ends_with("_low"):
			e = 0.4 * inv
		elif id.ends_with("_high"):
			e = -0.4 * inv
		elif id.ends_with("_turn"):
			a = 0.35 * signf(f.turn_hint)
		elif id.ends_with("_level"):
			a = -0.3 * signf(f.fm.roll_deg)
	_stick(f, e, a)


## A beginner who only keeps the handle in the green ring, sets the levers to the green marks
## and taps NEXT can finish every Flying School lesson.
func test_flying_school() -> void:
	print("Flying School: a ring-following beginner completes every school lesson")
	GameState.settings.assist = 0
	for l in GameState.lessons:
		if not l.get("school", false) or (OS.has_environment("ONLY_LESSON") and l.id != OS.get_environment("ONLY_LESSON")):
			continue
		var f = await _spawn({"mode": "lesson", "id": l.id})
		f.set_physics_process(false)
		f.audio.enabled = false
		f.audio.voice_enabled = false
		var dt := 1.0 / 60.0
		var t := 0.0
		var max_dev := 0.0
		var emerg := str(l.get("section", "")) == "emergency"
		var do_steps: bool = emerg or str(l.id) == "L8_shutdown"
		var min_ias := 999.0
		var max_hdg_err := 0.0
		var last_do := -10.0
		while t < (720.0 if emerg else 420.0) and not f.lesson.done and f.monitor.crash_reason == "":
			var step: Dictionary = f.lesson.current()
			if f.lesson.needs_next_button():
				if f.lesson.step_time > 0.5:
					f.lesson_next()
			var h := str(step.get("highlight", ""))
			if h == "pbrake" and f.lesson.step_time > 1.0 and str(l.id) != "L8_shutdown":
				f.sys.parking_brake = false
			# Landing & Emergencies: the beginner also taps DO IT FOR ME on every step that has it.
			if do_steps and step.has("do") and f.lesson.step_time > 1.5 and t - last_do > 2.0:
				last_do = t
				f.coach_do(str(step.do))
			if emerg and f.monitor.took_off and not f.fm.on_ground and f.fm.agl_ft > 50.0:
				min_ias = minf(min_ias, f.fm.ias_kt - f.v2)
				if l.id == "E3_engfail":
					max_hdg_err = maxf(max_hdg_err, absf(wrapf(f.fm.heading_deg - 90.0, -180.0, 180.0)))
			if step.has("target") and f.lesson.step_time > 1.0:
				# Follow the green mark (it moves for speed targets like "spd:hi").
				var mark: float = f.ui.controls["throttle"].target if str(step.target).begins_with("spd:") else float(step.target)
				if h == "throttle" and mark > -1.0 and absf(f.sys.throttle - mark) > 0.01:
					f.on_throttle_moved(mark)
				elif h == "speedbrake":
					f.sys.speedbrake = float(step.target)
			var ring: Vector2 = f._stick_target()
			if ring == Vector2.INF:
				ring = Vector2.ZERO
			var e := YokePad._shape(ring.y)
			var ai := YokePad._shape(ring.x)
			# A step that asks for a stick move (and the ring says "let go"): do what the hand shows.
			var gd := str(step.get("gesture", {}).get("dir", ""))
			if ring == Vector2.ZERO and h == "yoke" and f.lesson.step_time > 2.0:
				if gd == "nose_up":
					e = 0.35
				elif gd == "nose_down":
					e = -0.35
			_stick(f, e, ai)
			f._sim_step(dt)
			if int(t * 60.0) % 6 == 0:
				f._update_help(0.1)
			if OS.has_environment("SKY_DEBUG") and int(t * 60.0) % 300 == 0:
				print("    t=%3.0f step=%d alt=%5.0f vs=%5.0f hdg=%3.0f ias=%3.0f thr=%.2f xtk=%5.0f loc=%.2f gs=%d ring=%s cmd=%.0f/%.0f" % [t, f.lesson.index, f.fm.alt_ft, f.fm.vs_fpm, f.fm.heading_deg, f.fm.ias_kt, f.sys.throttle, f.xtk_m, f.loc_dev, f.glide_state, ring, f.guidance.vs_cmd_fpm, f.guidance.bank_cmd])
			t += dt
		check(f.lesson.done and f.monitor.crash_reason == "", "Flying School '%s' completed by following the ring" % l.title, "step %d/%d after %.0f s %s" % [f.lesson.index, f.lesson.steps.size(), t, f.monitor.crash_reason])
		match str(l.id):
			"E1_circuit":
				check(f.landed and f.wpt_passed >= 4, "circuit: flew the legs and landed back on the runway", "wpts %d landed %s" % [f.wpt_passed, f.landed])
			"E2_goaround":
				check(not f.landed and not f.sys.gear_down and f.fm.alt_ft > 2800.0, "go-around: climbed to 3000 ft, gear up, no landing", "%.0f ft" % f.fm.alt_ft)
			"E3_engfail":
				check(f.sys.engines[0].state == AircraftSystems.Eng.FAILED, "engine failure happened")
				check(min_ias > -5.0 and max_hdg_err < 15.0, "engine out: speed stayed above V2-5 and heading within 15 degrees", "min V2%+.0f kt, heading off %.0f" % [min_ias, max_hdg_err])
			"L8_shutdown":
				check(f.atc.state == ATC.S.SECURED and f.sys.cold_and_dark and f.at_gate, "park & shut down: at the gate, cold & dark", "atc %s next '%s'" % [f.atc.state_name, f.shutdown_next()])
				check(f.shutdown_faults.is_empty(), "park & shut down: done in the right order (no warnings)", str(f.shutdown_faults))
			"E4_crosswind":
				check(f.touchdown_on_runway and absf(f.touchdown_cl) < 5.0, "crosswind: touched down within 5 m of the centre line", "%.1f m" % f.touchdown_cl)
		get_tree().paused = false
		f.queue_free()
		await get_tree().process_frame
	GameState.settings.assist = 1


## Easy stick: the stick position is a climb rate / bank command; no over-climb, no porpoising.
func test_easy_stick() -> void:
	print("Easy stick: stick position = climb rate and bank")
	var f = await _cruise_8000(0)
	_stick(f, 1.0)
	var max_pitch := 0.0
	for i in 60 * 20:
		f._sim_step(1.0 / 60.0)
		max_pitch = maxf(max_pitch, f.fm.pitch_deg)
	check(absf(f.fm.vs_fpm - 2000.0) < 300.0, "full stick held: climbs at about 2000 ft/min (not more and more)", "%.0f fpm" % f.fm.vs_fpm)
	check(max_pitch < 18.0, "nose stays below 18 degrees", "%.1f" % max_pitch)
	_stick(f, 0.0)
	var alt_release: float = f.fm.alt_ft
	_sim(f, 25.0)
	check(absf(f.fm.vs_fpm) < 150.0 and f.fm.alt_ft - alt_release < 400.0, "let go: levels off smoothly", "%.0f fpm, +%.0f ft" % [f.fm.vs_fpm, f.fm.alt_ft - alt_release])
	_stick(f, 0.0, 1.0)
	_sim(f, 10.0)
	check(absf(f.fm.roll_deg - 25.0) < 4.0, "full right stick: 25 degree bank, no more", "%.1f" % f.fm.roll_deg)
	_stick(f, 0.0, 0.0)
	_sim(f, 8.0)
	check(absf(f.fm.roll_deg) < 3.0, "let go: wings level", "%.1f" % f.fm.roll_deg)
	# The green ring is a command: it doesn't move when the handle moves.
	f.ap.alt_sel = 10000
	_sim(f, 1.0)
	var r0: Vector2 = f._stick_target()
	_stick(f, 0.3)
	_sim(f, 0.5)
	var r1: Vector2 = f._stick_target()
	check(r0 != Vector2.INF and r0.y > 0.2 and r0.distance_to(r1) < 0.03, "the green ring stays still while the handle moves", "%s -> %s" % [r0, r1])
	# A pilot who keeps the handle in the ring captures the new height.
	for i in 60 * 120:
		var g: Vector2 = f._stick_target()
		if g == Vector2.INF:
			g = Vector2.ZERO
		_stick(f, YokePad._shape(g.y), YokePad._shape(g.x))
		f._sim_step(1.0 / 60.0)
	check(absf(f.fm.alt_ft - 10000.0) < 150.0 and absf(f.fm.vs_fpm) < 300.0, "following the ring climbs to 10000 ft and levels off", "%.0f ft, %.0f fpm" % [f.fm.alt_ft, f.fm.vs_fpm])
	# Overspeed protection.
	f.sys.throttle = 1.0
	f.ap.athr_on = false
	_stick(f, -1.0)
	var max_kt := 0.0
	for i in 60 * 40:
		f._sim_step(1.0 / 60.0)
		max_kt = maxf(max_kt, f.fm.ias_kt)
	check(max_kt < f.fm.vmo_kt + 4.0, "full thrust and full dive: speed stays under the limit", "%.0f kt (VMO %d)" % [max_kt, int(f.fm.vmo_kt)])
	check(f.monitor.crash_reason == "", "no crash")
	f.queue_free()
	await get_tree().process_frame
	GameState.settings.assist = 1


func test_v45_goaround_route() -> void:
	print("v4.5: go-around on a flight brings you around the airport again; crosswind readout")
	var f = await _spawn({"mode": "free", "id": "free", "start": "final"})
	f.set_physics_process(false)
	f.audio.enabled = false
	f.audio.voice_enabled = false
	f.data = {"event": {"type": "go_around", "agl_ft": 600}}
	var dt := 1.0 / 60.0
	var t := 0.0
	var toga := false
	var max_alt := 0.0
	var legs := {}
	while t < 420.0 and not f.landed and f.monitor.crash_reason == "":
		if f.go_around_active and not toga:
			toga = true
			f.coach_do("toga")
		if toga and f.fm.agl_ft > 300 and f.sys.gear_down and not f.fm.on_ground:
			f.coach_do("gear_up")
		if toga and f.fm.agl_ft > 400 and f.sys.throttle > 0.9:
			f.coach_do("climb_thrust")
			f.coach_do("flaps_next_down")
		var ring: Vector2 = f._stick_target()
		if ring == Vector2.INF:
			ring = Vector2.ZERO
		_stick(f, YokePad._shape(ring.y), YokePad._shape(ring.x))
		f._sim_step(dt)
		if toga:
			max_alt = maxf(max_alt, f.fm.alt_ft)
			legs[f.circuit_leg()] = true
		t += dt
		if toga and legs.has("Downwind"):
			break
	check(toga and f.circuit_mode and f.route.size() == 6, "go-around call: TOGA and a circuit route back to the runway")
	check(not f.landed and f.monitor.crash_reason == "", "no landing straight after the go-around")
	check(legs.has("Crosswind") and legs.has("Downwind"), "the guide leads onto crosswind and downwind", str(legs.keys()))
	check(max_alt > 1300.0 and max_alt < 2300.0, "circuit height about 1500 ft", "%.0f ft" % max_alt)
	f.fm.wind_from_deg = 30.0
	f.fm.wind_kt = 15.0
	var xw: Dictionary = f.crosswind()
	check(absf(xw.cross_kt + 13.0) < 0.5 and xw.side == "left", "crosswind component: 15 kt from 030 on runway 09 = 13 kt from the left", "%.1f %s" % [xw.cross_kt, xw.side])
	f.queue_free()
	await get_tree().process_frame


## Engine sound setting: LOUDER is louder and wider than SIMPLE, its pitch drags down slowly
## after a thrust cut, and the output never goes past the speaker-safe ceiling.
func test_v46_engine_sound() -> void:
	print("v4.6: engine sound Simple / Louder, speaker-safe")
	var res := {}
	for mode in [0, 1]:
		var a := AudioManager.new()
		a.sound_mode = mode
		var peak := 0.0
		var sum := 0.0
		var diff := 0.0
		var n := 0
		# Worst case: full thrust outside, fast on the runway, warning chimes on top.
		a.chime("warning")
		a.chime("stall")
		for i in int(AudioManager.MIX_RATE * 2.0):
			a.set_mix(100.0, 100.0, 1.0, false, false, 160.0, 160.0, true)
			var fr: Vector2 = a.next_frame()
			peak = maxf(peak, maxf(absf(fr.x), absf(fr.y)))
			sum += fr.x * fr.x
			diff += absf(fr.x - fr.y)
			n += 1
		res[mode] = {"peak": peak, "rms": sqrt(sum / n), "width": diff / n, "a": a}
	check(res[1].peak <= AudioManager.PEAK_CEILING + 0.001, "LOUDER never goes above the speaker-safe peak", "peak %.3f" % res[1].peak)
	check(res[0].peak <= 1.0, "SIMPLE stays within full scale", "peak %.3f" % res[0].peak)
	check(res[1].rms > res[0].rms * 1.15, "LOUDER is louder than SIMPLE", "rms %.3f vs %.3f" % [res[1].rms, res[0].rms])
	check(res[1].width > 0.01 and res[0].width < 0.0001, "LOUDER is wider (stereo), SIMPLE unchanged (mono)", "%.4f / %.4f" % [res[1].width, res[0].width])
	check(AudioManager.LOUDER_DB <= 0.0, "player volume never boosted above 0 dB")
	# The drag: cut the thrust from full to idle; the whine pitch slides down over seconds.
	var a1: AudioManager = res[1].a
	var hi := a1.whine_hz_s
	for i in int(AudioManager.MIX_RATE * 1.0):
		a1.set_mix(20.0, 60.0, 0.0, false, false, 160.0, 160.0, true)
		a1.next_frame()
	var target := 520.0 + 60.0 * 34.0
	var frac := (a1.whine_hz_s - target) / (hi - target)
	check(frac > 0.5 and frac < 0.8, "LOUDER: after a thrust cut the pitch drags down slowly (still high after 1 s)", "%.0f%% of the way still to go" % (frac * 100.0))
	check(AudioManager.SOUND_NAMES == ["Simple", "Louder"] and int(GameState.settings.get("engine_sound", -1)) == 0, "setting: Simple (default) / Louder")
	for m in res:
		res[m].a.free()


# ============================================================ v4.8
func test_v48_flight_deck() -> void:
	print("v4.8: real flight deck per plane, hardware sounds, crew and radio wording")
	var seen := {}
	for id in ["SC-320", "SC-T72", "SC-190", "SC-350"]:
		var f = await _spawn({"mode": "free", "id": "free", "start": "gate_engines_running", "aircraft": id})
		f.set_physics_process(false)
		var d: Dictionary = f.spec.get("flight_deck", {})
		check(not d.is_empty() and f.visual.deck == d, "%s has its own flight_deck block" % id)
		var meshes := 0
		for n in f.visual._deck.find_children("*", "MeshInstance3D", true, false):
			meshes += 1
		check(meshes >= 12 and meshes <= 70, "%s: the flight deck is built (glareshield, frames, controls)" % id, "%d meshes" % meshes)
		check(f.visual._compass != null and f.visual._wipers.size() == 2, "%s: standby compass and two wipers" % id)
		check(f.ui.controls["throttle"].kind == "thrust" and f.ui.yoke.control == str(d.control), "%s: %s and a real thrust quadrant" % [id, d.control])
		seen[str(d.control) + "/" + str(d.thrust_name)] = true
		# Default look: the horizon sits in the window band, above the panel.
		var pitch: float = f.camera.default_pitch()
		check(pitch < 0.0 and pitch > -0.3, "%s: default look puts the horizon in the windscreen" % id, "%.1f deg" % rad_to_deg(pitch))
		f.queue_free()
		await get_tree().process_frame
	check(seen.size() >= 3, "planes differ: sidestick/yoke and THRUST/POWER levers", str(seen.keys()))
	# Hardware sounds: one-shots mix on top, stay speaker-safe and silent when sound is off.
	var a := AudioManager.new()
	a.sound_mode = 1
	a.chime("click")
	a.sfx("touchdown", 1.0)
	a.sfx("gear_thunk")
	a.radio_key(1.0)
	var peak := 0.0
	var energy := 0.0
	for i in int(AudioManager.MIX_RATE * 0.5):
		a.set_mix(0.0, 0.0, 0.0, true, false, 0.0, 0.0, true)
		var fr: Vector2 = a.next_frame()
		peak = maxf(peak, absf(fr.x))
		energy += fr.x * fr.x
	check(energy > 1.0 and peak <= AudioManager.PEAK_CEILING + 0.001, "touchdown thump, switch click and radio key are heard and stay speaker-safe", "peak %.2f" % peak)
	check(a._oneshots.size() > 0 and a._oneshots.size() <= AudioManager.MAX_ONESHOTS, "the radio squelch tail is still to come")
	a.enabled = false
	var before: int = a._oneshots.size()
	a.sfx("bump")
	check(a._oneshots.size() == before, "no hardware sounds when the sound is off")
	a.free()
	var hits := [0]
	Lever.on_detent = func() -> void: hits[0] += 1
	var lv := Lever.new("THRUST")
	lv.detents = [{"v": 0.0, "label": "IDLE"}, {"v": 0.82, "label": "CL"}]
	lv.set_value(0.5, true)
	lv.set_value(0.82, true)
	lv.set_value(0.82, true)
	check(hits[0] == 1, "a lever dropping into a gate clunks once")
	Lever.on_detent = Callable()
	lv.free()
	var src := FileAccess.get_file_as_string("res://scripts/core/atc.gd")
	check(src.contains("report ready for taxi") and src.contains("hold position, you are not cleared to taxi") and not src.contains("call me when"), "ATC speaks like real ATC")
	check(int(GameState.settings.get("head_motion", -1)) == 1, "Head movement setting (default Normal)")


func test_v49_realism() -> void:
	print("v4.9: overhead, glance, rain on glass, sun visor, crew checklist, callouts, sounds, wheels, beams")
	var f = await _spawn({"mode": "free", "id": "free", "start": "gate_engines_running", "aircraft": "SC-320"})
	f.set_physics_process(false)
	var v: AircraftVisual = f.visual
	# Overhead lights follow the switches.
	f.sys.beacon = true
	v.update_from(f.fm, f.sys, 0.016)
	var lit := false
	for o in v._ovhd:
		if o[0] == "beacon":
			lit = o[2].albedo_color.r > 0.5
	check(v._ovhd.size() == 12 and lit, "3D overhead panel: the BCN light comes on with the beacon")
	f.sys.beacon = false
	v.update_from(f.fm, f.sys, 0.016)
	var off := true
	for o in v._ovhd:
		if o[0] == "beacon":
			off = o[2].albedo_color.r < 0.2
	check(off, "...and goes dark when it is switched off")
	# Sun visor.
	f.ui.controls["ovh.visor"].pressed.emit()
	v.update_from(f.fm, f.sys, 0.016)
	check(v.visor_down and v._visor_down_mesh.visible, "OVHD > SUN VISOR pulls the visor down")
	# Wheels roll and the struts move.
	f.fm.on_ground = true
	f.fm.vel = Vector3(0, 0, -20)
	var r0: float = v._axles[1][0].rotation.x
	for i in 10:
		v.update_from(f.fm, f.sys, 0.016)
	check(absf(v._axles[1][0].rotation.x - r0) > 0.01, "the wheels turn when the plane rolls")
	# Wings bend with g.
	f.fm.on_ground = false
	f.fm.g_load = 2.0
	v.update_from(f.fm, f.sys, 0.016)
	check(absf(v._wings[0][0].rotation.z - float(v._wings[0][2])) > 0.005, "the wings flex under load")
	f.fm.g_load = 1.0
	# Landing lights at night.
	v.night = 1.0
	f.sys.landing_lights = true
	v.update_from(f.fm, f.sys, 0.016)
	check(v._landing[0].light_energy > 12.0, "landing lights shine brighter at night", "%.1f" % v._landing[0].light_energy)
	# Glance: look out at the wing, let go - the view comes back.
	f.camera.look_yaw = 1.2
	f.camera.look_pitch = 0.1
	f.camera._glance_t = 0.0
	for i in 240:
		f.camera.update_camera(1.0 / 60.0)
	check(absf(f.camera.look_yaw) < 0.05, "after a glance the view drifts back to straight ahead", "%.2f rad" % f.camera.look_yaw)
	# Rain on the glass, cleared by the wipers.
	var ws: WindscreenFx = f.ui.windscreen
	ws.band = Rect2(0, 80, 1920, 600)
	for i in 60:
		ws.step(1.0 / 30.0, true, true)
	var n_before := ws.drops.size()
	check(n_before > 10, "rain drops gather on the windscreen", str(n_before))
	v.rain = true
	for i in 120:
		v._update_deck(f.fm, 1.0 / 30.0)
		ws.step(1.0 / 30.0, true, false)
	check(ws.drops.size() < n_before, "the wipers sweep the drops away", "%d -> %d" % [n_before, ws.drops.size()])
	ws.step(0.016, false, true)
	check(ws.drops.is_empty(), "no drops in the outside views")
	# Crew checklist: the FO calls, you can only answer CHECKED when it is really done.
	f.ui.checklist_index = 0
	f.ui.start_crew_read()
	check(f.ui.crew_label.text.begins_with("FO:") and f.ui.crew_label.text.ends_with("?"), "the first officer reads the checklist", f.ui.crew_label.text)
	var item: Array = CockpitUI.CHECKLISTS[0].items[0]
	var ok: bool = f.eval_condition(item[2])
	f.ui.crew_answer()
	check((f.ui._read_idx == 1) == ok, "CHECKED moves on only when the item is really done", f.ui.crew_label.text)
	f.queue_free()
	await get_tree().process_frame
	# Height callouts are words, like the real synthetic voice.
	var m := FlightMonitor.new()
	var fm := FlightModel.new()
	fm.on_ground = false
	fm.vel = Vector3(0, -3.5, -70)
	m._prev_agl_ft = 60.0
	fm.agl = 49.0 / 3.28084
	var says := m.callout(fm)
	check(says == "Fifty", "radio altimeter calls \"Fifty\"", says)
	# Each plane sounds different.
	var res := {}
	for id in ["SC-190", "SC-350"]:
		var a := AudioManager.new()
		a.profile = GameState.aircraft_spec(id).get("sound", {})
		a.set_mix(80.0, 90.0, 0.0, true, false, 140.0, 0.0, false)
		res[id] = a.m_whine
		a.free()
	check(res["SC-350"] < res["SC-190"], "the heavy jet has a deeper engine note than the regional jet", str(res))
	check(int(GameState.settings.get("panel_light", -1)) == 2 and int(GameState.settings.get("left_hand", -1)) == 0 and int(GameState.settings.get("glance_return", -1)) == 1, "new settings: panel lights, hand, look-around")
	# Left-handed layout puts the stick on the right.
	GameState.settings.left_hand = 1
	var g = await _spawn({"mode": "free", "id": "free", "start": "gate_engines_running", "aircraft": "SC-320"})
	g.set_physics_process(false)
	g.ui._layout()
	check(g.ui.yoke.position.x > g.ui.throttle.position.x, "left-handed: the stick moves to the right, thrust to the left")
	GameState.settings.left_hand = 0
	g.queue_free()
	await get_tree().process_frame


## Landing guide card: shown on approaches outside the lessons, per-plane numbers, ticks steps off.
func test_landing_guide() -> void:
	print("Landing guide card (free and passenger flights)")
	var f = await _spawn({"mode": "free", "id": "free", "start": "final", "aircraft": "SC-T72"})
	f.set_physics_process(false)
	for i in 30:
		f._sim_step(1.0 / 60.0)
	f.ui.refresh(1.0 / 60.0)
	check(LandingGuide.wanted(f) and f.ui.landing_guide.visible, "the guide is on screen on a free-flight final")
	var list: Array = LandingGuide.steps(f)
	check(list.size() == 11 and str(list[1][0]).contains("180"), "steps use this plane's own flap limits (T72 flaps 1 below 180 kt)", str(list[1][0]))
	f.sys.flaps_lever = 0
	f.sys.gear_down = false
	list = LandingGuide.steps(f)
	check(LandingGuide.current(list) == 0 and not list[3][1], "with flaps and gear up, 'slow down' is the step to do now")
	f.sys.flaps_lever = 4
	f.sys.gear_down = true
	f.sys.spoilers_armed = true
	list = LandingGuide.steps(f)
	check(list[1][1] and list[3][1] and list[5][1] and list[6][1], "flaps, gear and spoilers are ticked off")
	var top: float = f.ui.landing_guide.position.y + f.ui.landing_guide.size.y
	check(top <= f.ui.trip_label.position.y and f.ui.landing_guide.position.y >= 74.0, "the card sits above the phase card, below the top bar")
	f.ui.landing_guide.gui_input.emit(_tap())
	f.ui.refresh(1.0 / 60.0)
	check(f.ui.landing_guide.collapsed and not f.ui.landing_guide.body.visible, "a tap folds it to one line")
	GameState.settings.landing_guide = false
	f.ui.refresh(1.0 / 60.0)
	check(not f.ui.landing_guide.visible, "it can be switched off in Settings")
	GameState.settings.landing_guide = true
	f.queue_free()
	await get_tree().process_frame
	var l = await _spawn({"mode": "lesson", "id": "L7_landing"})
	l.set_physics_process(false)
	l.ui.refresh(1.0 / 60.0)
	check(not LandingGuide.wanted(l) and not l.ui.landing_guide.visible, "not shown in the lessons (the instructor guides those)")
	l.queue_free()
	await get_tree().process_frame


func _tap() -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	return e


# ============================================================ v4.7
func _menu_mouse(p: Vector2, down := false, motion := false) -> void:
	var e: InputEvent
	if motion:
		e = InputEventMouseMotion.new()
	else:
		e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
	e.position = p
	e.global_position = p
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if (down or motion) else 0
	get_tree().root.push_input(e, true)   # menu (canvas) coordinates, whatever the window size


## Swipe the finger up by `dist` px; returns how far the list moved during the drag.
func _menu_swipe(menu, p: Vector2, dist: float, steps := 20) -> int:
	var v0: int = menu._scroll.scroll_vertical
	_menu_mouse(p, true)
	await get_tree().process_frame
	var q := p
	for i in steps:
		q.y -= dist / steps
		_menu_mouse(q, true, true)
		await get_tree().process_frame
	var moved: int = menu._scroll.scroll_vertical - v0
	_menu_mouse(q, false)
	for i in 5:
		await get_tree().process_frame
	return moved


func test_menu_scroll() -> void:
	print("Main menu touch scrolling (drag anywhere, taps still work)")
	var menu = load("res://scenes/main_menu.tscn").instantiate()
	add_child(menu)
	for i in 3:
		await get_tree().process_frame
	menu.show_lessons()
	# The 7-lesson list can fit on one screen: add placeholder cards so there is something to scroll.
	for i in 8:
		menu._card("Placeholder %d" % i, "Only here so the list is long enough to scroll.", -1, false, func(): pass)
	for i in 5:
		await get_tree().process_frame
	var fired := []
	var btn: Button = null
	for b in menu._content.find_children("*", "Button", true, false):
		b.pressed.connect(func(): fired.append(b.text))
		var c: Vector2 = b.get_global_rect().get_center()
		if btn == null and menu._scroll_rect().has_point(c) and menu._scroll_rect().has_point(c - Vector2(0, 300)):
			btn = b
	check(btn != null, "a card button on screen to drag from")
	if btn == null:
		menu.queue_free()
		return
	var moved: int = await _menu_swipe(menu, btn.get_global_rect().get_center(), 300)
	check(moved > 250, "a drag that starts on a card button scrolls the list", str(moved))
	check(fired.is_empty(), "...and does not press the button", str(fired))
	var card: Control = null
	for c in menu._content.get_children():
		if c is PanelContainer and menu._scroll_rect().has_point(c.get_global_rect().position + Vector2(40, 40)):
			card = c
			break
	var before: int = menu._scroll.scroll_vertical
	if card:
		await _menu_swipe(menu, card.get_global_rect().position + Vector2(40, 40), 200)
	check(card != null and menu._scroll.scroll_vertical > before + 150, "a drag on the card text scrolls too", str(menu._scroll.scroll_vertical - before))
	# A flick keeps gliding after the finger lifts.
	var v0: int = menu._scroll.scroll_vertical
	await _menu_swipe(menu, Vector2(menu._scroll_rect().get_center().x, menu._scroll_rect().end.y - 100), 240, 4)
	var at_lift: int = menu._scroll.scroll_vertical
	for i in 20:
		await get_tree().process_frame
	check(menu._scroll.scroll_vertical > at_lift + 20 or menu._scroll.scroll_vertical >= menu._scroll.get_v_scroll_bar().max_value - menu._scroll.size.y - 1, "a flick glides on after the finger lifts", "%d -> %d" % [at_lift, menu._scroll.scroll_vertical])
	# A new page opens at the top.
	menu.show_free()
	for i in 4:
		await get_tree().process_frame
	check(menu._scroll.scroll_vertical == 0, "a new page opens at the top", str(menu._scroll.scroll_vertical))
	# Lighter backdrop below High quality.
	check(not menu._sun.shadow_enabled or Quality.level() >= 2, "menu backdrop: no sun shadows below High quality")
	check(menu._scroll.get_v_scroll_bar().custom_minimum_size.x >= 20, "a finger-sized scrollbar")
	menu.queue_free()
	await get_tree().process_frame


## Fixes from the four-tester QA round (QA_REPORT.md): small checks for each one.
func test_qa_fixes() -> void:
	print("QA round fixes")
	# Reset progress wipes everything.
	var saved_p: Dictionary = GameState.progress.duplicate(true)
	var was_persist: bool = GameState.persist
	GameState.persist = false
	GameState.progress.xp = 900
	GameState.progress.hours = 3.5
	GameState.progress.flights = 4
	GameState.progress.reviews = {"S1_level": 90}
	GameState.reset_progress()
	check(GameState.progress.xp == 0 and GameState.progress.hours == 0.0 and GameState.progress.flights == 0 and GameState.progress.reviews.is_empty(), "reset progress clears everything except Full Pilot")
	GameState.progress = saved_p
	GameState.persist = was_persist
	check(FlightScene_classify("Flew into the ground at 2400 ft/min") == "terrain", "an impact away from the runway is reported as flight into terrain")
	var f = await _spawn({"mode": "free", "id": "free", "start": "approach", "airport": "SKC", "time": "day", "weather": "clear"})
	f.set_physics_process(false)
	f.audio.enabled = false
	f.audio.voice_enabled = false
	# Beyond the rendered map there is open sea, no invisible hills.
	check(f.world.ground_height(World.MAX_X + 5000.0, 0.0) < 0.0 and f.world.ground_height(0.0, World.MIN_Z - 5000.0) < 0.0, "no terrain beyond the rendered map")
	# Bank protection on Normal: the stick can't roll past about 67 degrees.
	var was_assist: int = int(GameState.settings.get("assist", 1))
	GameState.settings.assist = 1
	f.ap.disengage()
	f.easy_active = false
	var max_bank := 0.0
	for i in 60 * 25:
		f.fm.aileron = 1.0
		f._protections()
		f.fm.step(1.0 / 60.0)
		max_bank = maxf(max_bank, absf(f.fm.roll_deg))
	check(max_bank < 75.0, "Normal assist limits the bank (max %.0f deg)" % max_bank)
	GameState.settings.assist = was_assist
	# Coach speeds respect each plane's flap limits.
	check(f._flap_spd(2, 180.0) <= f.fm.flap_limit_kt(FlightModel.flap_detent_deg(2)) - 12.0, "coach flap speeds stay below the flap limit")
	# A failed challenge can't show a perfect review.
	f.goal_failed = "Land within 3 km"
	check(int(f.review().overall) <= 50, "a failed challenge caps the review score")
	f.queue_free()
	await get_tree().process_frame


func FlightScene_classify(reason: String) -> String:
	var scr: Script = load("res://scripts/flight.gd")
	return scr.classify_crash(reason)


extends Node3D
## Main menu: a slowly orbiting SC-320 on the apron, plus the Training course and Free Flight.

var _cam: Camera3D
var _plane: AircraftVisual
var _t := 0.0
var _content: VBoxContainer
var _ui: Control
var _fm := FlightModel.new()
var _sys := AircraftSystems.new()
var _sun: DirectionalLight3D
var _scroll: ScrollContainer
# Touch scrolling (see _input): drags anywhere on the list scroll it, even when
# they start on a card or button; a short tap still presses the button.
const DRAG_START_PX := 14.0
var _press := false
var _dragging := false
var _press_y := 0.0
var _press_scroll := 0.0
var _scroll_f := 0.0
var _fling := 0.0
var _last_y := 0.0
var _last_t := 0
var _last_header := ""
var _keep_scroll := -1
var _keep_frames := 0


func _ready() -> void:
	_build_backdrop()
	_build_ui()
	show_home()


func _build_backdrop() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.1, 0.3, 0.7)
	sm.sky_horizon_color = Color(0.95, 0.7, 0.5)
	sm.ground_horizon_color = Color(0.5, 0.45, 0.4)
	sm.ground_bottom_color = Color(0.15, 0.15, 0.15)
	sky.sky_material = sm
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-25, -40, 0)
	sun.light_color = Color(1.0, 0.85, 0.7)
	add_child(sun)
	_sun = sun
	_apply_quality()
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(2000, 2000)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.22, 0.22, 0.23)
	ground.material_override = gm
	ground.position.y = -3.3
	add_child(ground)
	_set_plane(str(GameState.settings.get("aircraft", "SC-320")))
	_sys.set_engines_running()
	_sys.strobe = false
	_sys.landing_lights = true
	_sys.taxi_lights = true
	_cam = Camera3D.new()
	_cam.fov = 50
	_cam.cull_mask = 0xFFFFF & ~AircraftVisual.LAYER_COCKPIT
	add_child(_cam)
	_cam.current = true


## The turntable backdrop is decoration: keep it light so the menu stays smooth
## on phones (no sun shadows below High, 3D resolution and AA from Settings).
func _apply_quality() -> void:
	Quality.apply_viewport(get_viewport())
	if _sun:
		_sun.shadow_enabled = Quality.level() >= 2


func _process(dt: float) -> void:
	_scroll_step(dt)
	_t += dt
	_plane.update_from(_fm, _sys, dt)
	var a := _t * 0.12 + 0.6
	var k := _plane.size_scale
	_cam.position = Vector3(sin(a) * 52.0 * k, 4.0 * k + sin(_t * 0.2) * 2.0, cos(a) * 52.0 * k)
	_cam.look_at(Vector3(0, 0, -2), Vector3.UP)
	_cam.h_offset = 14.0
	_cam.v_offset = 9.0


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_ui = Control.new()
	_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.theme = _theme()
	layer.add_child(_ui)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 36)
	_ui.add_child(margin)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 30)
	margin.add_child(hb)
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(520, 0)
	left.add_theme_constant_override("separation", 14)
	hb.add_child(left)
	var title := Label.new()
	title.text = "SKYCADET"
	title.add_theme_font_size_override("font_size", 84)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color(0.05, 0.15, 0.3))
	left.add_child(title)
	var sub := Label.new()
	sub.name = "Sub"
	sub.text = "SIMPLE  ·  " + str(GameState.aircraft_spec().get("name", "Cadet 320"))
	sub.add_theme_font_size_override("font_size", 28)
	sub.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	sub.add_theme_constant_override("outline_size", 6)
	sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	left.add_child(sub)
	var rank := Label.new()
	rank.name = "Rank"
	rank.add_theme_font_size_override("font_size", 24)
	rank.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	rank.add_theme_constant_override("outline_size", 6)
	rank.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	# Wrap instead of widening the column: a long rank line pushed the right panel off-screen.
	for l in [sub, rank]:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 520
	left.add_child(rank)
	for d in [["Training", show_lessons], ["Free Flight", show_free]]:
		var b := Button.new()
		b.text = d[0]
		b.custom_minimum_size = Vector2(480, 76)
		b.add_theme_font_size_override("font_size", 32)
		b.pressed.connect(d[1])
		left.add_child(b)
	var right := PanelContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(right)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	_scroll = scroll
	scroll.scroll_deadzone = 100000   # its own drag is replaced by _input below
	# A finger-sized scrollbar.
	var bar := scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 22
	var track := StyleBoxFlat.new()
	track.bg_color = Color(1, 1, 1, 0.06)
	track.set_corner_radius_all(11)
	bar.add_theme_stylebox_override("scroll", track)
	for st in ["grabber", "grabber_highlight", "grabber_pressed"]:
		var g := StyleBoxFlat.new()
		g.bg_color = Color(0.75, 0.82, 0.9, 0.55 if st == "grabber" else 0.8)
		g.set_corner_radius_all(11)
		bar.add_theme_stylebox_override(st, g)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 12)
	# Keep the cards clear of the finger-sized scrollbar.
	var gutter := MarginContainer.new()
	gutter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gutter.add_theme_constant_override("margin_right", 30)
	gutter.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(gutter)
	gutter.add_child(_content)
	_update_rank()


## Swap the turntable plane on the apron for another type.
func _set_plane(id: String) -> void:
	if _plane:
		_plane.queue_free()
	var spec := GameState.aircraft_spec(id)
	_plane = AircraftVisual.new()
	_plane.spec_visual = spec.get("visual", {})
	add_child(_plane)
	_fm.load_type(spec)
	_sys.load_type(spec)
	_fm.pos = Vector3(0, 3.3 * (float(_plane.spec_visual.get("scale", 1.0)) - 1.0), 0)


func _update_rank() -> void:
	var p: Dictionary = GameState.progress
	var r := _ui.find_child("Rank", true, false) as Label
	var nxt := GameState.next_rank_xp()
	var xp_txt := "%d XP (next rank %d)" % [p.xp, nxt] if nxt > int(p.xp) else "%d XP (top rank)" % int(p.xp)
	r.text = "%s  ·  %s  ·  %.1f h  ·  %d landings" % [GameState.rank_name(), xp_txt, p.hours, p.landings]


func _theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 26
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.06, 0.1, 0.86)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(22)
	t.set_stylebox("panel", "PanelContainer", sb)
	var bn := StyleBoxFlat.new()
	bn.bg_color = Color(0.1, 0.32, 0.6, 0.92)
	bn.set_corner_radius_all(12)
	bn.set_content_margin_all(12)
	var bh := bn.duplicate()
	bh.bg_color = Color(0.16, 0.42, 0.78)
	var bd := bn.duplicate()
	bd.bg_color = Color(0.25, 0.25, 0.28, 0.9)
	t.set_stylebox("normal", "Button", bn)
	t.set_stylebox("hover", "Button", bh)
	var bsel := bn.duplicate()
	bsel.bg_color = Color(0.15, 0.55, 0.35, 0.95)
	t.set_stylebox("pressed", "Button", bsel)
	t.set_stylebox("disabled", "Button", bd)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	return t


var _page := ""


func _clear(header: String, intro := "") -> void:
	_page = ""
	# Rebuilding the same page (an option tap) keeps the list where it was;
	# a new page opens at the top.
	_keep_scroll = _scroll.scroll_vertical if header == _last_header else 0
	_keep_frames = 3
	_last_header = header
	_fling = 0.0
	for c in _content.get_children():
		c.queue_free()
	var h := Label.new()
	h.text = header
	h.add_theme_font_size_override("font_size", 40)
	h.add_theme_color_override("font_color", Color(0.6, 0.85, 1.0))
	_content.add_child(h)
	if intro != "":
		var l := Label.new()
		l.text = intro
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
		_content.add_child(l)


func _card(title: String, body: String, stars: int, locked: bool, action: Callable, button := "FLY") -> void:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.13, 0.18, 0.95)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(16)
	pc.add_theme_stylebox_override("panel", sb)
	_content.add_child(pc)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 18)
	pc.add_child(hb)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(vb)
	var t := Label.new()
	t.text = title + ("    " + "★".repeat(stars) + "☆".repeat(3 - stars) if stars >= 0 else "")
	t.add_theme_font_size_override("font_size", 30)
	vb.add_child(t)
	var b := Label.new()
	b.text = body
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_color_override("font_color", Color(0.78, 0.8, 0.85))
	vb.add_child(b)
	var btn := Button.new()
	btn.text = "LOCKED" if locked else button
	btn.disabled = locked
	btn.custom_minimum_size = Vector2(170, 80)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(action)
	hb.add_child(btn)


## Android BACK button: back to the home page first, then leave the app.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree() and _content:
		if _last_header != "Welcome, Cadet":
			show_home()
		else:
			get_tree().quit()


func show_home() -> void:
	_clear("Welcome, Cadet", "Learn the basics of flying an airliner, one skill at a time.\n\nStart with TRAINING: seven short lessons, from take-off to landing. An instructor tells you what to do at every step, and a hand shows you how. Each lesson opens when you pass the one before it.\n\nThen practise on your own in FREE FLIGHT.")
	var tips := Label.new()
	tips.text = "Controls: drag the stick pad (down = nose up), slide the THRUST lever, and steer on the ground with the TILLER. CAM changes the view."
	tips.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tips.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	_content.add_child(tips)


func show_lessons() -> void:
	_clear("Training", "A short course in the Cadet 320, from take-off to landing. Each lesson teaches one real flying skill and opens when you pass the one before it. Repeat any lesson as often as you like.")
	for i in GameState.lessons.size():
		var l: Dictionary = GameState.lessons[i]
		var stars := int(GameState.progress.lessons.get(l.id, 0))
		var id: String = l.id
		_card(l.title, l.summary + _best_str(id), stars, not GameState.lesson_unlocked(i), func(): GameState.start_lesson(id), "START")


## "Best review 87/100" line for a lesson or flight card.
func _best_str(id: String) -> String:
	var b := GameState.best_review(id)
	return "" if b < 0 else "\nBest flight review: %d / 100" % b


func show_free() -> void:
	_clear("Free Flight", "Fly on your own, with no score: the Cadet 320 at Cadet International, by day in clear weather.")
	_card("Lined Up on Runway 09", "Cleared for take-off - push the thrust lever and go.", -1, false, func(): GameState.start_free_flight("runway"))
	_card("ILS Approach", "12 nm out, autopilot on. Practise approaches and landings.", -1, false, func(): GameState.start_free_flight("approach"))
	_card("Short Final", "4 nm from the runway, ready to land. Landing practice.", -1, false, func(): GameState.start_free_flight("final"))


func _scroll_rect() -> Rect2:
	var r := _scroll.get_global_rect()
	var bar := _scroll.get_v_scroll_bar()
	if bar.visible:
		r.size.x -= bar.size.x + 4.0   # leave the scrollbar to itself
	return r


func _input(event: InputEvent) -> void:
	if _scroll == null or not _scroll.is_visible_in_tree():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press = _scroll_rect().has_point(event.position)
			_dragging = false
			if _press:
				_fling = 0.0
				_press_y = event.position.y
				_press_scroll = _scroll.scroll_vertical
				_scroll_f = _press_scroll
				_last_y = event.position.y
				_last_t = Time.get_ticks_usec()
		else:
			if _dragging:
				# A drag is not a tap: move the release away so the button the
				# finger ended on does not fire, but still resets its look.
				event.position = Vector2(-10000, -10000)
				event.global_position = event.position
				if Time.get_ticks_usec() - _last_t > 80000:
					_fling = 0.0   # finger rested before lifting: no glide
			_press = false
			_dragging = false
	elif event is InputEventMouseMotion and _press:
		var y: float = event.position.y
		if not _dragging and absf(y - _press_y) > DRAG_START_PX:
			_dragging = true
			_press_y = y   # no jump when the drag kicks in
			_press_scroll = _scroll.scroll_vertical
			# Let this one motion through, far away, so a pressed button sees
			# the finger "leave" and will not fire on release.
			event.position = Vector2(-10000, -10000)
			event.global_position = event.position
			_last_y = y
			_last_t = Time.get_ticks_usec()
			return
		if _dragging:
			var now := Time.get_ticks_usec()
			var dt := maxf((now - _last_t) / 1000000.0, 0.001)
			var v := -(y - _last_y) / dt
			_fling = lerpf(_fling, v, 0.5) if dt < 0.1 else v
			_last_y = y
			_last_t = now
			_scroll_f = _press_scroll - (y - _press_y)
			_scroll.scroll_vertical = int(round(_scroll_f))
			get_viewport().set_input_as_handled()
	elif (event is InputEventScreenDrag) and _dragging:
		get_viewport().set_input_as_handled()   # the built-in drag must not scroll too


## Glide after a flick (frame-rate independent) and restore the scroll after a rebuild.
func _scroll_step(dt: float) -> void:
	if _scroll == null:
		return
	if _keep_frames > 0:
		_keep_frames -= 1
		_scroll.scroll_vertical = _keep_scroll
		_scroll_f = _keep_scroll
		return
	if _press or absf(_fling) < 20.0:
		_fling = 0.0 if not _press else _fling
		return
	_scroll_f += _fling * minf(dt, 0.1)
	var top := _scroll.get_v_scroll_bar().max_value - _scroll.size.y
	if _scroll_f <= 0.0 or _scroll_f >= top:
		_scroll_f = clampf(_scroll_f, 0.0, maxf(top, 0.0))
		_fling = 0.0
	_scroll.scroll_vertical = int(round(_scroll_f))
	_fling *= exp(-3.5 * minf(dt, 0.1))

# ---------------- курсор мыши и тач-индикатор ----------------

func build_cursors():
	cursor_img_spark = _make_cursor_image(0)
	cursor_img_grab = _make_cursor_image(1)
	cursor_tex_spark = ImageTexture.new()
	cursor_tex_spark.create_from_image(cursor_img_spark, 0)
	cursor_tex_grab = ImageTexture.new()
	cursor_tex_grab.create_from_image(cursor_img_grab, 0)
	# На Android/HTML5/сервере системный курсор не трогаем — там палец.
	cursor_enabled = OS.get_name() != "Android" and OS.get_name() != "HTML5" and OS.get_name() != "Server"
	cursor_state = ""


func _cursor_px(img, x, y, col):
	if x < 0 or y < 0 or x >= CURSOR_SIZE or y >= CURSOR_SIZE:
		return
	if col.a <= 0.01:
		return
	var dst = img.get_pixel(x, y)
	var a = col.a + dst.a * (1.0 - col.a)
	if a <= 0.001:
		return
	var r = (col.r * col.a + dst.r * dst.a * (1.0 - col.a)) / a
	var g = (col.g * col.a + dst.g * dst.a * (1.0 - col.a)) / a
	var b = (col.b * col.a + dst.b * dst.a * (1.0 - col.a)) / a
	img.set_pixel(x, y, Color(r, g, b, a))


func _cursor_rect(img, x0, y0, x1, y1, col):
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			_cursor_px(img, x, y, col)


func _cursor_disc(img, cx, cy, rad, col):
	for y in range(CURSOR_SIZE):
		for x in range(CURSOR_SIZE):
			var d = Vector2(float(x) + 0.5 - cx, float(y) + 0.5 - cy).length()
			if d <= rad:
				_cursor_px(img, x, y, col)


func _make_cursor_image(kind):
	var img = Image.new()
	img.create(CURSOR_SIZE, CURSOR_SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.lock()
	var ink = Color(0.07, 0.05, 0.10, 0.94)
	if kind == 0:
		# «Искра»: тёмная подложка, оранжевое ядро, жёлтый центр, блик и 4 луча.
		_cursor_disc(img, 16.0, 16.0, 13.2, ink)
		_cursor_disc(img, 16.0, 16.0, 10.6, Color(1.0, 0.60, 0.16, 0.98))
		_cursor_disc(img, 16.0, 16.0, 7.2, Color(1.0, 0.84, 0.34, 1.0))
		_cursor_disc(img, 14.2, 14.2, 3.0, Color(1.0, 0.97, 0.82, 1.0))
		_cursor_disc(img, 16.0, 2.2, 1.7, Color(1.0, 0.78, 0.30, 0.95))
		_cursor_disc(img, 16.0, 29.8, 1.7, Color(1.0, 0.78, 0.30, 0.95))
		_cursor_disc(img, 2.2, 16.0, 1.7, Color(1.0, 0.78, 0.30, 0.95))
		_cursor_disc(img, 29.8, 16.0, 1.7, Color(1.0, 0.78, 0.30, 0.95))
	else:
		# «Хвать»: тёплая ладонь с пальцами, тёмная обводка.
		_cursor_disc(img, 16.0, 21.5, 10.4, ink)
		_cursor_rect(img, 7, 15, 24, 28, ink)
		_cursor_rect(img, 7, 6, 12, 17, ink)
		_cursor_rect(img, 12, 3, 17, 17, ink)
		_cursor_rect(img, 17, 5, 22, 17, ink)
		_cursor_disc(img, 25.2, 19.6, 4.4, ink)
		_cursor_rect(img, 21, 17, 27, 23, ink)
		var skin = Color(1.0, 0.66, 0.24, 1.0)
		var skin_l = Color(1.0, 0.84, 0.48, 1.0)
		_cursor_disc(img, 16.0, 21.5, 8.6, skin)
		_cursor_rect(img, 8, 16, 23, 27, skin)
		_cursor_rect(img, 8, 7, 11, 17, skin)
		_cursor_rect(img, 13, 4, 16, 17, skin)
		_cursor_rect(img, 18, 6, 21, 17, skin)
		_cursor_disc(img, 25.2, 19.6, 3.0, skin)
		_cursor_rect(img, 22, 18, 26, 22, skin)
		# блики на кончиках пальцев и ладони
		_cursor_rect(img, 13, 4, 14, 6, skin_l)
		_cursor_rect(img, 8, 7, 9, 9, skin_l)
		_cursor_rect(img, 18, 6, 19, 8, skin_l)
		_cursor_disc(img, 13.4, 20.0, 2.2, skin_l)
	img.unlock()
	return img


func cursor_state_for(p):
	# "spark" — сцена, "grab" — цель для броска, "default" — системный курсор над UI.
	if app_screen == 0:
		if p.x < 0.0 or p.y < 0.0 or p.x > DW or p.y > DH:
			return "default"
		if R.has("hub_fire") and R["hub_fire"].has_point(p):
			return "grab"
		if R.has("hub_flies") and R["hub_flies"].has_point(p):
			return "grab"
		if R.has("hub_sound") and growr(R["hub_sound"], 6.0).has_point(p):
			return "grab"
		return "default"
	if app_screen == 2:
		if p.x < 0.0 or p.y < 0.0 or p.x > DW or p.y > DH:
			return "default"
		if R.has("flies_back") and R["flies_back"].has_point(p):
			return "grab"
		if flies_state == 2:
			if R.has("flies_again") and R["flies_again"].has_point(p):
				return "grab"
			if R.has("flies_hub") and R["flies_hub"].has_point(p):
				return "grab"
			return "default"
		if flies_state == 1 and R.has("flies_field") and R["flies_field"].has_point(p):
			if flies_find(p) >= 0:
				return "grab"
			return "spark"
		return "default"
	if tut_visible or mode != 0:
		return "default"
	if hold != null:
		return "grab"
	if p.x < 0.0 or p.y < 0.0 or p.x > DW or p.y > DH:
		return "default"
	if R.has("header") and R["header"].has_point(p):
		return "default"
	if R.has("slots_bar") and growr(R["slots_bar"], 2.0).has_point(p):
		var vis = visible_items()
		for i in range(R["slots"].size()):
			if R["slots"][i].has_point(p) and i < vis.size() and float(slot_cd[int(vis[i])]) <= 0.0:
				return "grab"
		return "default"
	# звёздный гость — касание приносит награду
	if star_guest != null and p.distance_to(star_pos()) <= STAR_GUEST_TAP:
		return "grab"
	# предмет, упавший рядом с костром, можно подобрать
	for r in resting:
		if p.distance_to(r["pos"]) <= PICKUP_RADIUS:
			return "grab"
	return "spark"


func apply_cursor(st):
	cursor_state = st
	if not cursor_enabled:
		return
	if st == "grab":
		Input.set_custom_mouse_cursor(cursor_tex_grab, Input.CURSOR_ARROW, Vector2(CURSOR_HOTSPOT, CURSOR_HOTSPOT))
	elif st == "spark":
		Input.set_custom_mouse_cursor(cursor_tex_spark, Input.CURSOR_ARROW, Vector2(CURSOR_HOTSPOT, CURSOR_HOTSPOT))
	else:
		Input.set_custom_mouse_cursor(null, Input.CURSOR_ARROW, Vector2(CURSOR_HOTSPOT, CURSOR_HOTSPOT))


func update_cursor():
	if not cursor_enabled:
		return
	var st = cursor_state_for(design_pos(get_viewport().get_mouse_position()))
	if st != cursor_state:
		apply_cursor(st)


# ---- тач-индикатор (Android): полупрозрачный круг под пальцем ----

func touch_show(p):
	touch_visible = true
	touch_pos = p
	touch_fade = 0.0


func touch_move(p):
	if touch_visible:
		touch_pos = p


func touch_hide():
	if touch_visible:
		touch_visible = false
		touch_fade = TOUCH_FADE


func touch_update(delta):
	if not touch_visible and touch_fade > 0.0:
		touch_fade = max(0.0, touch_fade - delta)


func draw_touch_ind():
	if not touch_visible and touch_fade <= 0.0:
		return
	if touch_visible:
		draw_circle(touch_pos, TOUCH_RADIUS, Color(1.0, 0.86, 0.50, 0.20))
		draw_arc(touch_pos, TOUCH_RADIUS, 0.0, TAU, 28, Color(1.0, 0.90, 0.62, 0.55), 2.5, true)
		draw_circle(touch_pos, 6.0, Color(1.0, 0.92, 0.70, 0.55))
	else:
		var k = touch_fade / TOUCH_FADE
		draw_circle(touch_pos, TOUCH_RADIUS * (0.70 + 0.30 * k), Color(1.0, 0.86, 0.50, 0.20 * k))
		draw_arc(touch_pos, TOUCH_RADIUS * (1.0 + 0.35 * (1.0 - k)), 0.0, TAU, 28, Color(1.0, 0.90, 0.62, 0.55 * k), 2.5, true)

extends SceneTree

# Дымовой тест ОГОНЬКА v1.0 для CI.
# Запуск: godot --headless -s tools/smoke_test.gd

const UP_KINDS_T = ["heat", "sparks", "burn", "hands", "cult", "income"]
const RELIC_IDS_T = ["soul", "gold", "hearth", "ash", "legacy"]

var fails = 0
var g = null
var C = {}


func check(cond, what):
	if cond:
		print("SMOKE ok: " + what)
	else:
		fails += 1
		print("SMOKE FAIL: " + what)


func _init():
	call_deferred("run")


func center(r):
	return r.position + r.size * 0.5


func rect_in(r, b):
	return r.position.x >= b.position.x - 0.01 and r.position.y >= b.position.y - 0.01 and r.end.x <= b.end.x + 0.01 and r.end.y <= b.end.y + 0.01


func rects_overlap(a, b):
	return a.position.x < b.end.x and a.end.x > b.position.x and a.position.y < b.end.y and a.end.y > b.position.y


func near(a, b, eps=0.001):
	return abs(float(a) - float(b)) <= eps


func reset_run():
	g.mode = 0
	g.pending_rebirth = false
	g.flying = []
	g.resting = []
	g.particles = []
	g.floaters = []
	g.combo = 0
	g.combo_armed = false
	g.combo_flash = 0.0
	g.hold = null
	g.pointer_down = false
	g.tut_visible = false
	g.tut_page = 0
	g.tut_done = true
	g.sparks = 0.0
	g.sparks_earned_run = 0.0
	g.heat = 12.0
	g.max_heat_run = 12.0
	g.phase = 0
	g.max_phase_run = 0
	g.embers = 0
	g.sun_done = false
	g.sun_active = false
	g.sun_cd = 0.0
	g.sun_k = 0.0
	g.rain_state = 0
	g.rain_cd = 999.0
	g.rain_t = 0.0
	g.rain_k = 0.0
	g.cult_t = 0.0
	g.cult_next = 0
	g.banner_t = 0.0
	g.banner_text = ""
	g.banner_sub = ""
	g.toast_t = 0.0
	g.toast_text = ""
	g.thrown_total = 0
	g.burns_total = 0
	g.shake_t = 0.0
	g.flash_t = 0.0
	for k in UP_KINDS_T:
		g.ups[k] = 0
	for r in RELIC_IDS_T:
		g.relics[r] = 0
	for i in range(g.ITEMS.size()):
		g.slot_cd[i] = 0.0


func check_layout(w, h, label):
	g.DW = w
	g.DH = h
	g.compute_layout()
	var full = Rect2(0, 0, w, h)
	var portrait = w < h
	check(g.portrait_mode == portrait, label + ": orientation flag")
	var hd = g.R["header"]
	var ok_head = rect_in(g.R["sparks_chip"], hd) and rect_in(g.R["sound"], hd) and rect_in(g.R["ember_chip"], hd)
	ok_head = ok_head and rect_in(g.R["phase_bar"], hd) and rect_in(g.R["btn_up"], hd) and rect_in(g.R["btn_reb"], hd)
	ok_head = ok_head and not rects_overlap(g.R["sparks_chip"], g.R["ember_chip"])
	ok_head = ok_head and not rects_overlap(g.R["ember_chip"], g.R["phase_bar"])
	ok_head = ok_head and not rects_overlap(g.R["sparks_chip"], g.R["phase_bar"])
	ok_head = ok_head and not rects_overlap(g.R["phase_bar"], g.R["btn_up"])
	ok_head = ok_head and not rects_overlap(g.R["btn_up"], g.R["btn_reb"])
	ok_head = ok_head and not rects_overlap(g.R["btn_reb"], g.R["sound"])
	if not portrait:
		ok_head = ok_head and g.R["btn_reb"].end.x <= g.R["sound"].position.x - 4.0
	else:
		ok_head = ok_head and g.R["ember_chip"].end.x <= g.R["sound"].position.x - 8.0
		ok_head = ok_head and g.R["phase_bar"].end.y <= g.R["btn_up"].position.y + 0.01
	check(ok_head, label + ": header chips and buttons fit without overlap")

	var gy = float(g.R["ground_y"])
	var bar = g.R["slots_bar"]
	var ok_game = rect_in(bar, full) and g.R["slots"].size() == 6
	for i in range(6):
		ok_game = ok_game and rect_in(g.R["slots"][i], bar)
		for j in range(i):
			ok_game = ok_game and not rects_overlap(g.R["slots"][i], g.R["slots"][j])
	ok_game = ok_game and bar.position.y >= gy + 10.0
	ok_game = ok_game and abs(g.R["fire_base"].y - gy) <= 12.0
	ok_game = ok_game and g.R["fire_pos"].y > hd.end.y + 120.0 and g.R["fire_pos"].y < bar.position.y - 40.0
	ok_game = ok_game and g.R["sun"].x < w and g.R["moon"].x < w and g.R["sun"].y > hd.end.y + 40.0
	check(ok_game, label + ": game field, fire and 6 slots fit")

	var up = g.R["panel"]
	var ok_up = rect_in(up, full) and rect_in(g.R["close"], up)
	ok_up = ok_up and g.R["up_cards"].size() == 6 and g.R["up_btns"].size() == 6
	for i in range(6):
		var c = g.R["up_cards"][i]
		var b = g.R["up_btns"][i]
		ok_up = ok_up and rect_in(c, up) and rect_in(b, c)
		for j in range(i):
			ok_up = ok_up and not rects_overlap(c, g.R["up_cards"][j])
		ok_up = ok_up and not rects_overlap(b, g.R["close"])
	check(ok_up, label + ": 6 upgrade cards and buttons fit")

	var rb = g.R["reb_panel"]
	var ok_rb = rect_in(rb, full) and rect_in(g.R["reb_close"], rb) and rect_in(g.R["reb_chip"], rb) and rect_in(g.R["rebirth_btn"], rb)
	ok_rb = ok_rb and not rects_overlap(g.R["reb_close"], g.R["reb_chip"])
	ok_rb = ok_rb and not rects_overlap(g.R["reb_chip"], g.R["rebirth_btn"]) and not rects_overlap(g.R["reb_close"], g.R["rebirth_btn"])
	ok_rb = ok_rb and g.R["reb_cards"].size() == 5 and g.R["reb_btns"].size() == 5
	for i in range(5):
		var rc = g.R["reb_cards"][i]
		var b2 = g.R["reb_btns"][i]
		ok_rb = ok_rb and rect_in(rc, rb) and rect_in(b2, rc)
		for j in range(i):
			ok_rb = ok_rb and not rects_overlap(rc, g.R["reb_cards"][j])
		ok_rb = ok_rb and not rects_overlap(rc, g.R["rebirth_btn"]) and not rects_overlap(rc, g.R["reb_chip"])
	check(ok_rb, label + ": rebirth summary, 5 relic cards and buttons fit")

	var tp = g.R["tut_panel"]
	var tb = g.R["tut_btn"]
	check(rect_in(tp, full) and rect_in(tb, tp), label + ": tutorial panel and button fit")


func run():
	var df = Directory.new()
	if df.file_exists("user://ogonyok.cfg"):
		df.remove("user://ogonyok.cfg")
	var scene = load("res://main.tscn")
	check(scene != null, "main.tscn loaded")
	if scene == null:
		quit(1)
		return
	g = scene.instance()
	get_root().add_child(g)
	yield(self, "idle_frame")
	yield(self, "idle_frame")

	check(g != null and g.has_method("buy_upgrade"), "game script attached")
	if g == null or not g.has_method("buy_upgrade"):
		print("SMOKE RESULT: " + str(fails) + " FAILED")
		quit(1)
		return
	C = g.get_script().get_script_constant_map()
	check(C.has("VERSION_TEXT") and String(C["VERSION_TEXT"]) == "v1.0", "version is v1.0")
	check(C.has("BASE_HEAT") and near(float(C["BASE_HEAT"]), 12.0) and C.has("SUN_GOAL") and near(float(C["SUN_GOAL"]), 16000.0), "core constants set")
	check(C.has("PHASE_NAMES") and C["PHASE_NAMES"].size() == 6 and String(C["PHASE_NAMES"][5]) == "Солнце", "six stages with the Sun finale")
	check(g.ITEMS.size() == 9 and g.RELICS.size() == 5, "9 fuels and 5 relics defined")
	check(g.has_font and g.fdata_body != null and g.fdata_title != null, "Alegreya Sans body and bold fonts imported")
	var ff = File.new()
	check(ff.file_exists("res://fonts/AlegreyaSans-Regular.ttf") and ff.file_exists("res://fonts/AlegreyaSans-Bold.ttf"), "font files live in res://fonts")
	check(C.has("FONT_SMALL") and C.has("FONT_MED") and C.has("FONT_BIG") and int(C["FONT_SMALL"]) == 14 and int(C["FONT_MED"]) == 19 and int(C["FONT_BIG"]) == 28, "three font sizes are defined")
	check(g.F(12).size == 14 and g.F(16).size == 14 and g.F(17).size == 19 and g.F(22).size == 19 and g.F(24).size == 28 and g.F(40).size == 28, "any size snaps to small / medium / big")
	check(g.F(g.FONT_BIG, true).font_data == g.fdata_title and g.F(g.FONT_MED, false).font_data == g.fdata_body, "bold text uses the bold face and body uses regular")
	check(g.tw("Огонёк", g.FONT_BIG, true) > 40.0 and g.tw("Огонёк", g.FONT_SMALL, false) < g.tw("Огонёк", g.FONT_BIG, false), "font metrics scale with size")
	check(g.fit_sz("нужен «Шторм»", 108.0, g.FONT_SMALL, 10, false) == 14 and g.fit_sz("Возрождение", 118.0, 19, 12, true) == 19 and g.fit_sz("012345678901234567890123456789012345678901234567890123456789", 200.0, 28, 12, true) == 14, "fit_sz picks the largest fitting tier")
	var tiers_ok = true
	for ts in [g.FONT_SMALL, g.FONT_MED, g.FONT_BIG]:
		if g.fsnap(ts) != ts:
			tiers_ok = false
	check(tiers_ok and g.fsnap(13) == 14 and g.fsnap(20) == 19 and g.fsnap(30) == 28, "fsnap maps into the three tiers")
	check(g.mode == 0 and g.tut_visible and g.tut_page == 0 and not g.tut_done, "new game starts on the fire with tutorial")
	check(near(g.heat, 12.0, 0.01) and near(g.sparks, 0.0, 0.01) and g.phase == 0, "fresh start values")
	check(g.visible_items().size() == 3 and g.item_unlocked(0) and g.item_unlocked(2) and not g.item_unlocked(3), "only three basic fuels are visible at start")

	# никаких внешних ссылок в исходнике игры
	var gf = File.new()
	var no_links = gf.open("res://game.gd", File.READ) == OK
	if no_links:
		var gsrc = gf.get_as_text().to_lower()
		no_links = gsrc.find("github") < 0 and gsrc.find("http") < 0 and gsrc.find("discord") < 0 and gsrc.find("t.me") < 0
		gf.close()
	check(no_links, "game source has no external links")

	# звук
	var sfx_keys = ["throw", "pick", "click", "burn0", "burn1", "burn2", "deny", "buy", "relic", "phase", "win", "rebirth", "sunrise", "thunder", "rain", "bgm"]
	var keys_ok = true
	for sk in sfx_keys:
		if not g.sfx.has(sk) or g.sfx[sk] == null or not (g.sfx[sk] is AudioStreamSample):
			keys_ok = false
			continue
		var st = g.sfx[sk]
		if int(st.data.size()) < 1000 or int(st.mix_rate) < 11025 or int(st.format) != AudioStreamSample.FORMAT_16_BITS:
			keys_ok = false
	check(keys_ok, "all 16 sfx and bgm streams are warm 16-bit synth")
	check(g.sfx.has("bgm") and g.music != null and g.music.stream == g.sfx["bgm"], "background music built and started")
	var bgm = g.sfx["bgm"]
	check(bgm != null and bgm is AudioStreamSample and bgm.loop_mode == AudioStreamSample.LOOP_FORWARD, "background music loops")
	check(bgm != null and int(bgm.loop_begin) == 0 and int(bgm.loop_end) * 2 == int(bgm.data.size()), "bgm loop covers the whole track")
	if bgm != null:
		var bd = bgm.data
		var bcount = int(bd.size() / 2)
		var bsum = 0.0
		var bpeak = 0
		for bi in range(bcount):
			var bv = int(bd[bi * 2]) | (int(bd[bi * 2 + 1]) << 8)
			if bv >= 32768:
				bv -= 65536
			if bv < 0:
				bv = -bv
			if bv > bpeak:
				bpeak = bv
			bsum += float(bv) * float(bv)
		var brms = sqrt(bsum / float(max(1, bcount)))
		check(brms > 1800.0 and brms < 12000.0 and bpeak <= 28500, "bgm is soft, audible and not clipped")
	check(g.music != null and g.music.volume_db <= -10.0, "music sits quietly under the fire")

	# обучение
	var cf0 = File.new()
	g._on_tut_next()
	check(g.tut_visible and g.tut_page == 1, "tutorial advances to page 2")
	g._on_tut_next()
	check(not g.tut_visible and g.tut_done and g.fire_ready(), "tutorial closes and enables the fire")
	check(cf0.file_exists("user://ogonyok.cfg"), "tutorial completion is saved")

	# раскладка
	check_layout(1280.0, 720.0, "landscape 1280x720")
	check_layout(720.0, 1280.0, "portrait 720x1280")
	g._resized()
	yield(self, "idle_frame")

	# курсор и тач-индикатор
	check(C.has("CURSOR_SIZE") and int(C["CURSOR_SIZE"]) == 32 and C.has("TOUCH_FADE") and float(C["TOUCH_FADE"]) > 0.0, "cursor and touch constants set")
	check(g.cursor_tex_spark != null and g.cursor_tex_grab != null, "spark and grab cursor textures built")
	var cok = g.cursor_img_spark.get_width() == 32 and g.cursor_img_spark.get_height() == 32 and g.cursor_img_grab.get_width() == 32
	cok = cok and g.cursor_img_spark.get_format() == Image.FORMAT_RGBA8 and g.cursor_img_spark.get_pixel(16, 16).a > 0.9
	cok = cok and g.cursor_img_grab.get_pixel(16, 16).a > 0.9 and g.cursor_img_spark.get_pixel(0, 0).a < 0.01
	cok = cok and g.cursor_img_spark.get_pixel(16, 16) != g.cursor_img_grab.get_pixel(16, 16)
	check(cok, "cursor sprites are 32x32 RGBA with transparent corners and distinct art")
	var p_scene = Vector2(g.DW * 0.5, (float(g.R["header"].end.y) + float(g.R["ground_y"])) * 0.5)
	check(g.cursor_state_for(center(g.R["slots"][0])) == "grab", "cursor becomes grab over a ready fuel slot")
	check(g.cursor_state_for(center(g.R["header"])) == "default", "cursor stays default over HUD")
	check(g.cursor_state_for(p_scene) == "spark", "cursor is a spark over the scene")
	g.slot_cd[0] = 1.0
	check(g.cursor_state_for(center(g.R["slots"][0])) == "default", "cooling slot uses the default cursor")
	g.slot_cd[0] = 0.0
	g.hold = {"id": 0, "pos": p_scene, "slot": 0, "t": 0.0, "moved": true, "from": center(g.R["slots"][0])}
	check(g.cursor_state_for(center(g.R["header"])) == "grab", "holding fuel keeps the grab cursor")
	g.hold = null
	g.tut_visible = true
	check(g.cursor_state_for(p_scene) == "default", "tutorial hides the custom cursor")
	g.tut_visible = false
	g.touch_show(p_scene)
	check(g.touch_visible and g.touch_fade == 0.0, "touch indicator appears under the finger")
	g.touch_move(p_scene + Vector2(12.0, 8.0))
	check(g.touch_pos == p_scene + Vector2(12.0, 8.0), "touch indicator follows a drag")
	g.touch_hide()
	check(not g.touch_visible and near(g.touch_fade, float(C["TOUCH_FADE"]), 0.001), "touch indicator starts fading on release")
	g.touch_update(0.05)
	check(g.touch_fade > 0.0 and g.touch_fade < float(C["TOUCH_FADE"]), "touch indicator fade is gradual")
	g.touch_update(0.5)
	check(near(g.touch_fade, 0.0, 0.0001), "touch indicator fully fades after 0.15s")

	# бросок из слота и попадание в огонь
	g.slot_cd[0] = 0.0
	var fly0 = g.flying.size()
	var burns0 = g.burns_total
	var thrown0 = g.thrown_total
	var ok_throw = g.throw_from_slot(0)
	check(ok_throw and g.thrown_total == thrown0 + 1 and g.flying.size() == fly0 + 1, "tapping a slot launches fuel")
	check(float(g.slot_cd[0]) > 0.0 and not g.throw_from_slot(0), "slot goes on cooldown and refuses double launch")
	var guard = 0
	while g.burns_total == burns0 and guard < 400:
		g._process(0.02)
		guard += 1
	check(g.burns_total == burns0 + 1, "thrown fuel reaches the fire and burns")
	check(g.heat > 12.0 and g.sparks > 0.0, "burning fuel adds heat and sparks")
	check(near(g.max_heat_run, g.heat, 0.001) and near(g.max_heat_ever, g.heat, 0.001), "heat record updates")
	check(g.flying.size() == 0, "burned fuel is removed from flight")

	# прямой сброс топлива
	var h0 = g.heat
	var s0 = g.sparks
	g.burn_fuel(2, g.fire_pos())
	check(near(g.heat, h0 + 14.0 * g.heat_mult(), 0.01) and near(g.sparks, s0 + 3.0 * g.spark_mult(), 0.01), "log adds its heat and sparks")
	var h1 = g.heat
	var s1 = g.sparks
	g.burn_fuel(-1, g.fire_pos())
	check(g.heat > h1 and g.sparks > s1, "unknown fuel still burns for small gain")

	# умный бросок: наведение, магнит, предпросмотр, отдых, комбо
	reset_run()
	g._resized()
	yield(self, "idle_frame")
	check(C.has("AIM_ANGLE_DEG") and near(float(C["AIM_ANGLE_DEG"]), 25.0, 0.01) and C.has("MAGNET_RADIUS") and near(float(C["MAGNET_RADIUS"]), 60.0, 0.01) and C.has("COMBO_HITS") and int(C["COMBO_HITS"]) == 3 and C.has("COMBO_MULT") and near(float(C["COMBO_MULT"]), 1.2, 0.001), "smart throw constants set")
	var fp = g.fire_pos()
	var pos_a = g.R["fire_pos"] + Vector2(-300.0, -200.0)
	var base_a = (fp - pos_a).angle()
	var raw_ok = Vector2(600.0 * cos(base_a + deg2rad(8.0)), 600.0 * sin(base_a + deg2rad(8.0)))
	var raw_sim = g.sim_throw(pos_a, raw_ok)
	check(not bool(raw_sim["hit"]), "an 8 degree off flick misses on raw physics")
	var fixed_v = g.aim_assist(pos_a, raw_ok)
	var fixed_sim = g.sim_throw(pos_a, fixed_v)
	check(fixed_v != raw_ok and bool(fixed_sim["hit"]), "aim assist turns a near miss inside the cone into a hit")
	var far_ang = base_a + deg2rad(40.0)
	var far_v = Vector2(600.0 * cos(far_ang), 600.0 * sin(far_ang))
	check(g.aim_assist(pos_a, far_v) == far_v, "aim assist ignores flicks outside the 25 degree cone")
	var slow_ang = base_a + deg2rad(5.0)
	var slow_v = Vector2(200.0 * cos(slow_ang), 200.0 * sin(slow_ang))
	check(g.aim_assist(pos_a, slow_v) == slow_v, "aim assist ignores weak flicks under min speed")
	var spot_v = Vector2(600.0 * cos(base_a), 600.0 * sin(base_a))
	var center_v = g.aim_assist(pos_a, spot_v)
	check(center_v != spot_v and bool(g.sim_throw(pos_a, center_v)["hit"]), "a flick straight at the fire is shaped into a guaranteed hit")
	check(raw_sim.has("points") and raw_sim.has("land") and raw_sim.has("hit") and raw_sim["points"].size() == 5, "trajectory preview returns 5 dots, landing point and hit flag")
	check(g.preview_land_color(fp + Vector2(10.0, 0.0), false) == g.GREEN and g.preview_land_color(fp + Vector2(10.0, 0.0), true) == g.GREEN, "landing marker is green inside the fire or magnet zone")
	check(g.preview_land_color(fp + Vector2(95.0, 0.0), false) == g.GOLD and g.preview_land_color(fp + Vector2(400.0, 0.0), false) == g.RED, "landing marker is gold near the fire and red far away")
	var mp = fp + Vector2(40.0, 0.0)
	var away_v = Vector2(500.0, 0.0)
	check(g.magnet_pull(mp, away_v, 0.02) == away_v, "magnet ignores items flying away from the fire")
	var near_v = Vector2(500.0 * cos(deg2rad(30.0)), 500.0 * sin(deg2rad(30.0)))
	var pulled = g.magnet_pull(mp, near_v, 0.02)
	check(pulled != near_v and abs(pulled.length() - near_v.length()) < 0.01, "magnet bends approaching items and keeps their speed")
	var far_from_fire = fp + Vector2(200.0, 0.0)
	var toward_v = Vector2(-500.0, 0.0)
	check(g.magnet_pull(far_from_fire, toward_v, 0.02) == toward_v, "magnet does nothing beyond its radius")
	var flip_pos = Vector2(420.0, 450.0)
	var flip_v = Vector2(543.78, -253.57)
	var raw_hit = false
	var p_manual = flip_pos
	var v_manual = flip_v
	var gy_m = float(g.R["ground_y"]) - 6.0
	for si in range(120):
		v_manual = Vector2(v_manual.x, v_manual.y + g.GRAV * 0.02)
		p_manual = p_manual + v_manual * 0.02
		if p_manual.distance_to(fp) < g.burn_radius():
			raw_hit = true
			break
		if p_manual.y >= gy_m and v_manual.y > 0.0:
			break
	check(not raw_hit and bool(g.sim_throw(flip_pos, flip_v)["hit"]), "magnet flips a near miss into a fire hit")

	# предметы, упавшие рядом с костром, отдыхают и подбираются
	reset_run()
	g._resized()
	yield(self, "idle_frame")
	g.heat = 12.0
	var gy = float(g.R["ground_y"])
	var rpos = Vector2(fp.x, gy - 6.0)
	g.flying.append({"item": 2, "pos": rpos, "vel": Vector2(0.0, 50.0), "rot": 0.0, "rot_v": 0.0, "mult": 1.0, "cult": false, "life": 0.0, "state": 0, "rest": 0.0, "combo": true})
	for si in range(8):
		g.update_flying(0.02)
	check(g.flying.size() == 0 and g.resting.size() == 1 and int(g.resting[0]["item"]) == 2, "a missed item landing near the fire rests on the ground")
	check(g.cursor_state_for(rpos) == "grab", "hovering a resting item shows the grab cursor")
	var rid = int(g.resting[0]["item"])
	var rpos2 = g.resting[0]["pos"]
	var th_rest = g.thrown_total
	g._press(rpos2)
	check(g.hold != null and bool(g.hold["rest"]) and int(g.hold["slot"]) == -1 and int(g.hold["id"]) == rid and g.resting.size() == 0, "tapping a resting item picks it up")
	g._release(rpos2)
	check(g.hold == null and g.flying.size() == 1 and g.thrown_total == th_rest + 1 and float(g.slot_cd[rid]) <= 0.0, "releasing a picked item throws it without touching slot cooldown")
	g.flying = []
	g.resting.append({"item": 0, "pos": Vector2(fp.x + 10.0, gy - 6.0), "life": 0.0, "fresh": 0.1})
	var rp3 = Vector2(fp.x + 10.0, gy - 6.0)
	g._press(rp3)
	g._drag(rp3 + Vector2(-80.0, -60.0))
	g._release(rp3 + Vector2(-80.0, -60.0))
	check(g.hold == null and g.flying.size() == 1 and float(g.slot_cd[0]) <= 0.0 and g.thrown_total == th_rest + 2, "resting item can be flicked away without cooldown")
	g.flying = []
	g.resting.append({"item": 1, "pos": rpos, "life": 0.0, "fresh": 0.0})
	g.update_resting(float(C["REST_LIFE"]) + 0.01)
	check(g.resting.size() == 0, "resting item disappears after its rest time")

	# комбо серии попаданий
	reset_run()
	g._resized()
	yield(self, "idle_frame")
	var s_c0 = g.sparks
	g.burn_fuel(2, g.fire_pos())
	check(g.combo == 1 and not g.combo_armed and near(g.sparks - s_c0, 3.0 * g.spark_mult(), 0.01), "first hit starts the combo at 1")
	g.burn_fuel(2, g.fire_pos())
	check(g.combo == 2 and not g.combo_armed, "second hit builds the combo")
	g.burn_fuel(2, g.fire_pos())
	check(g.combo == 3 and g.combo_armed and near(g.combo_flash, 1.0, 0.001), "third hit arms the spark bonus")
	var s_cult = g.sparks
	g.burn_fuel(2, g.fire_pos(), 1.0, false)
	check(g.combo_armed and near(g.sparks - s_cult, 3.0 * g.spark_mult(), 0.01), "cultist burn does not consume an armed combo")
	var s_c1 = g.sparks
	g.burn_fuel(2, g.fire_pos())
	check(g.combo == 0 and not g.combo_armed and near(g.sparks - s_c1, 3.0 * g.spark_mult() * 1.2, 0.01), "armed combo adds 20 percent sparks and resets")
	g.burn_fuel(2, g.fire_pos())
	g.burn_fuel(2, g.fire_pos())
	var s_c2 = g.sparks
	g.burn_fuel(2, g.fire_pos(), 1.0, false)
	check(g.combo == 2 and not g.combo_armed and near(g.sparks - s_c2, 3.0 * g.spark_mult(), 0.01), "cultist throws leave the combo untouched")
	var gy2 = float(g.R["ground_y"])
	g.flying.append({"item": 2, "pos": Vector2(120.0, gy2 - 6.0), "vel": Vector2(0.0, 50.0), "rot": 0.0, "rot_v": 0.0, "mult": 1.0, "cult": false, "life": 0.0, "state": 0, "rest": 0.0, "combo": true})
	for si in range(4):
		g.update_flying(0.02)
	check(g.combo == 0 and not g.combo_armed and g.flying.size() >= 1 and g.resting.size() == 0, "a missed throw resets the combo")
	g.flying = []
	g.combo = 2
	g.flying.append({"item": 2, "pos": Vector2(120.0, gy2 - 6.0), "vel": Vector2(0.0, 50.0), "rot": 0.0, "rot_v": 0.0, "mult": 1.0, "cult": true, "life": 0.0, "state": 0, "rest": 0.0, "combo": false})
	for si in range(4):
		g.update_flying(0.02)
	check(g.combo == 2, "cultist miss does not reset the player combo")
	g.flying = []
	g.launch_item(2, Vector2(300.0, 300.0), g.fire_pos())
	g.launch_item(2, Vector2(300.0, 300.0), g.fire_pos(), 1.0, true)
	g.launch_aimed(2, Vector2(300.0, 300.0), Vector2(100.0, -200.0))
	g.launch_aimed(2, Vector2(300.0, 300.0), Vector2(100.0, -200.0), 1.0, true)
	check(g.flying.size() == 4 and bool(g.flying[0]["combo"]) and not bool(g.flying[1]["combo"]) and bool(g.flying[2]["combo"]) and not bool(g.flying[3]["combo"]), "player throws count for combo, cultist throws do not")
	g.flying = []
	# дождь не притягивается магнитом и не создаёт лежащих предметов
	g.rain_k = 1.0
	g.rain_state = 2
	for si in range(10):
		g.update_rain_drops(0.05)
	check(g.flying.size() == 0 and g.resting.size() == 0 and g.rain_drops.size() > 0, "rain drops ignore the magnet and never become rest items")
	g.rain_k = 0.0
	g.rain_state = 0
	reset_run()
	g._resized()
	yield(self, "idle_frame")
	g._press(center(g.R["slots"][0]))
	g._drag(g.fire_pos())
	g._release(g.fire_pos())
	check(g.combo == 1 and g.burns_total == 1, "instant burn by dragging counts toward the combo")

	# этапы
	g.heat = 39.0
	g.update_phase()
	check(g.phase == 0, "heat 39 stays at campfire stage")
	g.heat = 45.0
	var sp_arr0 = g.sparks
	g.update_phase()
	check(g.phase == 1 and g.max_phase_run == 1, "heat 45 promotes to stage 1")
	check(near(g.sparks, sp_arr0 + 25.0, 0.01) and g.sparks_earned_run > 0.0, "stage reward pays sparks")
	check(g.visible_items().size() == 4 and g.item_unlocked(3), "stage 1 unlocks coal")
	g.heat = 200.0
	g.update_phase()
	check(g.phase == 2 and g.max_phase_run == 2 and g.visible_items().size() == 6, "stage 2 unlocks oil and firework, six slots full")
	g.heat = 900.0
	g.update_phase()
	check(g.phase == 3 and g.max_phase_run == 3 and g.visible_items().size() == 6, "stage 3 shows the last six fuels")
	var vis3 = g.visible_items()
	check(int(vis3[0]) == 2 and int(vis3[5]) == 7, "stage 3 slots show log..deadwood")
	g.heat = 3500.0
	g.update_phase()
	check(g.phase == 4 and g.max_phase_run == 4 and int(g.visible_items()[5]) == 8, "stage 4 unlocks comet in last slot")
	g.heat = 13000.0
	g.update_phase()
	check(g.phase == 5 and g.max_phase_run == 5, "heat 13000 reaches Sun stage")
	g.heat = 10.0
	g.update_phase()
	check(g.phase == 0 and g.max_phase_run == 5, "cooling down lowers current stage but keeps record")

	# улучшения
	reset_run()
	g.max_phase_run = 5
	g.sparks = 5000.0
	g.heat = 100.0
	var cost0 = g.up_cost(0)
	check(g.buy_upgrade(0) and g.up_lvl(0) == 1 and near(g.sparks, 5000.0 - float(cost0), 0.01), "buying an upgrade spends sparks and raises its level")
	check(g.up_cost(0) > cost0, "upgrade cost grows with level")
	check(near(g.heat_mult(), 1.15, 0.001) and near(g.spark_mult(), 1.0, 0.001) and near(g.burn_mult(), 1.0, 0.001), "heat upgrade multiplies only heat")
	check(g.buy_upgrade(1) and near(g.spark_mult(), 1.15, 0.001), "sparks upgrade multiplies sparks")
	check(g.buy_upgrade(2) and near(g.burn_mult(), 0.92, 0.001), "burn upgrade slows burn by 8%")
	check(g.buy_upgrade(3) and near(g.slot_cd_mult(), 0.93, 0.001), "hands upgrade speeds slots by 7%")
	check(g.buy_upgrade(5) and near(g.income_per_sec(), 0.025 * g.heat * g.spark_mult(), 0.01), "income upgrade adds passive sparks")
	var save_mpr = g.max_phase_run
	g.max_phase_run = 0
	g.ups["cult"] = 0
	check(g.up_locked(4) and not g.buy_upgrade(4), "cult is locked before stage 2")
	g.max_phase_run = save_mpr
	g.sparks = 5000.0
	check(g.buy_upgrade(4) and int(g.ups["cult"]) == 1 and g.cultist_count() == 1, "cult upgrade founds the cult")
	g.ups["cult"] = 4
	check(g.cultist_count() == 2, "cult size grows to 2 at level 4")
	g.ups["cult"] = 5
	check(g.cultist_count() == 3, "cult size grows to 3 at level 5")
	g.ups["cult"] = 8
	check(g.cultist_count() == 4, "cult caps at 4 cultists")
	g.ups["heat"] = int(g.UP_MAX[0])
	check(g.up_maxed(0) and not g.buy_upgrade(0), "maxed upgrade cannot be bought")
	g.flying = []
	g.cult_t = 0.0
	g.cult_next = 0
	g.tick_cult(5.0)
	check(g.flying.size() >= 1 and g.flying.size() <= 3, "cultists throw fuel on their own")
	var any_anim = false
	for k in range(g.cult_anim.size()):
		if float(g.cult_anim[k]) > 0.0:
			any_anim = true
	check(any_anim, "cultist throw animation triggers")

	# дождь
	g.max_phase_run = 3
	g.phase = 3
	g.rain_state = 0
	g.rain_cd = 0.1
	g.sun_active = false
	g.sun_done = false
	g.heat = 500.0
	g.tick_rain(0.5)
	check(g.rain_state == 1 and g.rain_t > 0.0, "rain clouds gather when cooldown expires")
	g.tick_rain(3.0)
	check(g.rain_state == 2 and near(g.rain_t, 16.0, 0.01), "rain starts after clouds and lasts 16 seconds")
	var h_r = g.heat
	g.tick_rain(1.0)
	check(g.heat < h_r, "rain drains heat")
	var rains0 = g.rains_survived
	var sp_r0 = g.sparks
	g.tick_rain(20.0)
	check(g.rain_state == 0 and g.rains_survived == rains0 + 1 and g.sparks > sp_r0 and g.rain_cd > 0.0, "surviving rain pays sparks and resets")
	g.stop_rain_sound()
	g.max_phase_run = 1
	g.rain_state = 0
	g.rain_cd = 0.01
	g.tick_rain(1.0)
	check(g.rain_state == 0, "rain never starts before stage 2")

	# солнце
	g.max_phase_run = 5
	g.phase = 5
	g.sun_done = false
	g.sun_active = false
	g.sun_cd = 0.0
	g.rain_state = 0
	g.heat = 12000.0
	g.tick_sun(0.1)
	check(g.sun_active and g.sun_cd <= 0.0, "Sun rises when heat reaches 12000")
	var h_s = g.heat
	g.tick_sun(1.0)
	check(g.sun_active and g.heat < h_s, "Sun drains heat while active")
	g.heat = 16500.0
	var sp_s0 = g.sparks
	var suns0 = g.suns_beaten
	g.tick_sun(0.1)
	check(not g.sun_active and g.sun_done and g.suns_beaten == suns0 + 1, "holding heat above 16000 defeats the Sun")
	check(g.sparks > sp_s0 and g.banner_text == "СОЛНЦЕ ПОБЕЖДЕНО!", "Sun victory pays sparks and shows banner")
	g.sun_done = false
	g.sun_active = false
	g.sun_cd = 0.0
	g.phase = 5
	g.heat = 12000.0
	g.tick_sun(0.1)
	check(g.sun_active, "Sun rises again after reset")
	g.heat = 6000.0
	g.tick_sun(0.1)
	check(not g.sun_active and g.sun_cd > 0.0 and not g.sun_done, "falling below 7000 makes the Sun set temporarily")

	# возрождение и реликвии
	g.sun_done = true
	g.max_heat_run = 1600.0
	check(g.embers_gain() == 10, "rebirth gain adds Sun bonus (+8) on top of heat record")
	g.sun_done = false
	check(g.embers_gain() == 2, "rebirth gain scales with heat record")
	g.max_heat_run = 100.0
	check(g.embers_gain() == 0 and not g.do_rebirth(), "rebirth refuses below 400 heat record")
	reset_run()
	g.max_heat_run = 1600.0
	g.sun_done = true
	g.heat = 900.0
	g.phase = 3
	g.ups["heat"] = 4
	g.ups["cult"] = 2
	g.relics["gold"] = 1
	g.sparks = 123.0
	g.slot_cd[0] = 1.0
	g.mode = 2
	var embers_before = g.embers
	var ok_reb = g.do_rebirth()
	check(ok_reb and g.embers == embers_before + 10 and g.embers_total >= 10, "rebirth converts heat record into embers")
	check(g.reborn_count == 1 and near(g.max_heat_run, 12.0, 0.01) and near(g.heat, 12.0, 0.01) and g.phase == 0 and g.max_phase_run == 0, "rebirth resets run progress")
	check(int(g.ups["heat"]) == 0 and int(g.ups["cult"]) == 0 and int(g.ups["sparks"]) == 0, "rebirth resets upgrades")
	check(g.relic_lvl("gold") == 1 and not g.sun_done and not g.sun_active and g.mode == 0, "rebirth keeps relics, clears Sun, returns to game")
	check(near(g.sparks, 0.0, 0.01), "rebirth without Legacy starts with zero sparks")
	var e0 = g.embers
	check(g.buy_relic(0) and g.embers == e0 - 1 and g.relic_lvl("soul") == 1, "buying a relic spends embers")
	check(near(g.heat_mult(), 1.30, 0.001), "soul relic multiplies heat")
	g.embers = 0
	check(not g.buy_relic(1), "relic purchase refused without embers")
	g.embers = 500
	g.relics["soul"] = 9
	check(g.relic_cost(0) == 50, "relic cost scales by level")
	g.relics["soul"] = 10
	check(g.relic_cost(0) == -1 and not g.buy_relic(0), "maxed relic has no price and cannot be bought")
	g.relics["soul"] = 0
	g.relics["legacy"] = 2
	g.max_heat_run = 800.0
	g.embers = 0
	g.do_rebirth()
	check(int(g.ups["heat"]) == 2 and near(g.sparks, 60.0, 0.01), "Legacy relic grants starting heat level and sparks")
	check(g.embers == 1, "second rebirth pays embers again")
	reset_run()
	g.combo = 2
	g.combo_armed = true
	g.combo_flash = 0.5
	g.resting.append({"item": 0, "pos": g.fire_pos() + Vector2(0.0, 50.0), "life": 0.0, "fresh": 0.0})
	g.max_heat_run = 800.0
	g.embers = 0
	check(g.do_rebirth() and g.combo == 0 and not g.combo_armed and near(g.combo_flash, 0.0, 0.0001) and g.resting.size() == 0, "rebirth clears combo and resting items")

	# сохранение и загрузка
	g.sparks = 12345.5
	g.heat = 950.0
	g.max_heat_run = 1500.0
	g.max_heat_ever = 5000.0
	g.phase = 3
	g.max_phase_run = 3
	g.embers = 7
	g.embers_total = 30
	g.reborn_count = 2
	g.muted = true
	g.tut_done = true
	g.thrown_total = 11
	g.burns_total = 22
	g.rains_survived = 1
	g.suns_beaten = 1
	g.sun_done = true
	g.play_time = 77.5
	g.best_gain = 9
	var set_ups = {"heat": 3, "sparks": 2, "burn": 1, "hands": 1, "cult": 2, "income": 4}
	for k in UP_KINDS_T:
		g.ups[k] = int(set_ups[k])
	var set_rel = {"soul": 2, "gold": 1, "hearth": 1, "ash": 1, "legacy": 2}
	for r in RELIC_IDS_T:
		g.relics[r] = int(set_rel[r])
	g.save_game()
	g.sparks = 0.0
	g.heat = 1.0
	g.max_heat_run = 1.0
	g.max_heat_ever = 1.0
	g.phase = 0
	g.max_phase_run = 0
	g.embers = 0
	g.embers_total = 0
	g.reborn_count = 0
	g.muted = false
	g.tut_done = false
	g.thrown_total = 0
	g.burns_total = 0
	g.rains_survived = 0
	g.suns_beaten = 0
	g.sun_done = false
	g.play_time = 0.0
	g.best_gain = 0
	for k in UP_KINDS_T:
		g.ups[k] = 0
	for r in RELIC_IDS_T:
		g.relics[r] = 0
	g.load_game()
	check(near(g.sparks, 12345.5, 0.01) and near(g.heat, 950.0, 0.01) and near(g.max_heat_run, 1500.0, 0.01) and near(g.max_heat_ever, 5000.0, 0.01), "save/load restores sparks and heat records")
	check(g.phase == 3 and g.max_phase_run == 3 and g.embers == 7 and g.embers_total == 30 and g.reborn_count == 2, "save/load restores stage, embers and rebirths")
	check(g.muted and g.tut_done and g.thrown_total == 11 and g.burns_total == 22 and g.rains_survived == 1 and g.suns_beaten == 1 and g.sun_done, "save/load restores flags and counters")
	check(near(g.play_time, 77.5, 0.01) and g.best_gain == 9, "save/load restores play time and best gain")
	var up_ok = true
	for k in UP_KINDS_T:
		if int(g.ups[k]) != int(set_ups[k]):
			up_ok = false
	check(up_ok, "save/load restores all six upgrade levels")
	var rel_ok = true
	for r in RELIC_IDS_T:
		if g.relic_lvl(r) != int(set_rel[r]):
			rel_ok = false
	check(rel_ok, "save/load restores relic levels")

	# загрузка с мусорными значениями
	var tcfg = ConfigFile.new()
	tcfg.set_value("game", "sparks", -50.0)
	tcfg.set_value("game", "heat", 200.0)
	tcfg.set_value("game", "phase", 5)
	tcfg.set_value("game", "max_phase_run", 9)
	tcfg.set_value("game", "embers", -3)
	tcfg.set_value("game", "tut", true)
	tcfg.set_value("game", "tut_v", 0)
	for k in UP_KINDS_T:
		tcfg.set_value("ups", k, 99)
	for r in RELIC_IDS_T:
		tcfg.set_value("relics", r, 99)
	tcfg.save("user://ogonyok.cfg")
	g.load_game()
	check(g.sparks >= 0.0 and g.embers >= 0 and g.max_phase_run == 5, "load clamps negative values and stage bounds")
	check(g.phase == 2 and g.max_phase_run == 5, "load reconciles current stage with actual heat")
	var ups_clamped = true
	for i in range(UP_KINDS_T.size()):
		if int(g.ups[UP_KINDS_T[i]]) != int(g.UP_MAX[i]):
			ups_clamped = false
	check(ups_clamped, "load clamps upgrade levels to max")
	var rel_clamped = true
	for i in range(RELIC_IDS_T.size()):
		if g.relic_lvl(RELIC_IDS_T[i]) != int(g.RELICS[i]["max"]):
			rel_clamped = false
	check(rel_clamped, "load clamps relic levels to max")
	check(not g.tut_done, "old tutorial version reopens the tutorial")

	# ввод: слоты, драг, смах, авто-бросок
	reset_run()
	g._resized()
	yield(self, "idle_frame")
	g.slot_cd[0] = 0.0
	var p_slot = center(g.R["slots"][0])
	g._press(p_slot)
	check(g.hold != null and int(g.hold["id"]) == 0, "pressing a ready slot picks up fuel")
	g._release(p_slot)
	check(g.hold == null and g.thrown_total == 1 and g.flying.size() == 1, "releasing on the same slot throws fuel automatically")
	g.flying = []
	var th1 = g.thrown_total
	g._press(p_slot)
	g._release(p_slot)
	check(g.thrown_total == th1 and g.flying.size() == 0 and g.hold == null, "tapping a cooling slot does not auto-throw")

	reset_run()
	var p_sky = Vector2(g.DW * 0.5, float(g.R["header"].end.y) + 90.0)
	g._press(p_sky)
	g._release(p_sky)
	check(g.thrown_total == 1 and g.flying.size() == 1, "tapping the scene throws a random ready fuel")
	check(g.hold == null and not g.pointer_down, "scene tap leaves no held item")
	g.flying = []
	reset_run()
	g.tut_visible = true
	check(not g.auto_throw_from(p_sky), "scene tap is ignored during tutorial")
	g.tut_visible = false
	g.mode = 1
	check(not g.auto_throw_from(p_sky), "scene tap is ignored while panel is open")
	g.mode = 0

	reset_run()
	var p_slot2 = center(g.R["slots"][0])
	g._press(p_slot2)
	g._drag(g.fire_pos())
	g._release(g.fire_pos())
	check(g.hold == null and g.burns_total == 1 and g.heat > 12.0, "dragging fuel onto the fire burns it instantly")

	reset_run()
	var p_slot3 = center(g.R["slots"][0])
	g._press(p_slot3)
	var p_far = p_slot3 + Vector2(-90.0, -70.0)
	g._drag(p_far)
	g._release(p_far)
	check(g.hold == null and g.flying.size() == 1 and g.thrown_total == 1, "flicking fuel launches it on a physics arc")
	if g.flying.size() == 1:
		check(g.flying[0]["vel"].length() > 200.0, "flick carries real velocity")

	reset_run()
	var m0 = g.muted
	var p_snd = center(g.R["sound"])
	g._press(p_snd)
	g._release(p_snd)
	check(g.muted != m0, "sound button toggles mute")
	g._press(p_snd)
	g._release(p_snd)
	check(g.muted == m0, "sound button toggles back")

	reset_run()
	g.sparks = 100.0
	g._press(center(g.R["btn_up"]))
	g._release(center(g.R["btn_up"]))
	check(g.mode == 1, "upgrades button opens upgrades panel")
	g._press(center(g.R["up_btns"][0]))
	g._release(center(g.R["up_btns"][0]))
	check(int(g.ups["heat"]) == 1 and near(g.sparks, 88.0, 0.01) and g.mode == 1, "tapping upgrade buy button buys an upgrade")
	g._press(center(g.R["close"]))
	g._release(center(g.R["close"]))
	check(g.mode == 0, "close button returns to the fire")

	g._press(center(g.R["btn_reb"]))
	g._release(center(g.R["btn_reb"]))
	check(g.mode == 2, "rebirth button opens rebirth panel")
	g.pending_rebirth = false
	g.max_heat_run = 100.0
	g._press(center(g.R["rebirth_btn"]))
	check(g.mode == 2 and not g.pending_rebirth, "rebirth button refuses below 400 heat record")
	g.max_heat_run = 1600.0
	g.sun_done = true
	g._press(center(g.R["rebirth_btn"]))
	check(g.pending_rebirth and g.reborn_count == 0, "first rebirth tap asks for confirmation")
	g._press(center(g.R["rebirth_btn"]))
	check(not g.pending_rebirth and g.reborn_count == 1 and g.mode == 0 and g.embers == 10, "second rebirth tap performs rebirth")
	g._release(center(g.R["rebirth_btn"]))
	g.mode = 2
	g.pending_rebirth = false
	g.embers = 3
	g.relics["soul"] = 0
	g._press(center(g.R["reb_btns"][0]))
	g._release(center(g.R["reb_btns"][0]))
	check(g.embers == 2 and g.relic_lvl("soul") == 1, "tapping relic buy button buys a relic")

	g.set_mode(1)
	check(g._go_back() and g.mode == 0, "back closes upgrades panel")
	g.open_tutorial()
	check(g.tut_visible and g.tut_page == 0, "tutorial can be reopened")
	g._go_back()
	check(g.tut_visible and g.tut_page == 1, "back advances tutorial page")
	g._go_back()
	check(not g.tut_visible, "back closes tutorial on last page")
	g.set_mode(0)
	check(not g._go_back(), "back on the game screen is not consumed")

	# прогон отрисовки в разных состояниях (на случай активного рендера)
	reset_run()
	g.mode = 1
	g.update()
	yield(self, "idle_frame")
	g.mode = 2
	g.update()
	yield(self, "idle_frame")
	g.mode = 0
	g.touch_show(Vector2(g.DW * 0.5, g.DH * 0.5))
	g.update()
	yield(self, "idle_frame")
	g.touch_hide()
	g.update()
	yield(self, "idle_frame")
	g.touch_update(1.0)
	g.open_tutorial()
	g.update()
	yield(self, "idle_frame")
	g.tut_page = 1
	g.update()
	yield(self, "idle_frame")
	g.tut_visible = false
	g.tut_done = true
	g.rain_k = 1.0
	g.rain_state = 2
	g.sun_k = 1.0
	g.sun_active = true
	g.phase = 5
	g.heat = 13000.0
	g.max_phase_run = 5
	g.embers = 5
	g.embers_total = 14
	g.ups["cult"] = 2
	g.show_banner("СОЛНЦЕ ПОБЕЖДЕНО!", "тестовая строка баннера")
	g.add_toast("тестовое уведомление")
	g.update()
	yield(self, "idle_frame")
	g.rain_state = 0
	g.rain_k = 0.0
	g.sun_active = false
	g.sun_k = 0.0
	g.phase = 0
	g.heat = 12.0
	g.max_phase_run = 0
	g.ups["cult"] = 0
	g.banner_t = 0.0
	g.toast_t = 0.0
	for i in range(20):
		g._process(0.02)
	g.hold = {"id": 2, "pos": Vector2(520.0, 380.0), "slot": 0, "t": 0.2, "moved": true, "from": Vector2(520.0, 380.0)}
	g.pointer_down = true
	g.drag_vel = Vector2(300.0, -500.0)
	g.combo = 2
	g.combo_armed = true
	g.combo_flash = 1.0
	g.resting.append({"item": 1, "pos": g.fire_pos() + Vector2(0.0, 56.0), "life": 0.6, "fresh": 0.2})
	g.update()
	yield(self, "idle_frame")
	g.hold = null
	g.pointer_down = false
	g.resting = []
	g.combo = 0
	g.combo_armed = false
	g.combo_flash = 0.0

	if df.file_exists("user://ogonyok.cfg"):
		df.remove("user://ogonyok.cfg")
	if fails == 0:
		print("SMOKE RESULT: OK")
		quit(0)
	else:
		print("SMOKE RESULT: " + str(fails) + " FAILED")
		quit(1)

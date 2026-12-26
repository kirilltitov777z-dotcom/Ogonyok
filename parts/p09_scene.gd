# ---------------- отрисовка: сцена ----------------

func _draw():
	var vw = max(1.0, vp.x)
	var vh = max(1.0, vp.y)
	draw_rect(Rect2(0, 0, vw, vh), NIGHT)
	var sh = Vector2(0, 0)
	if shake_t > 0.0:
		var k = min(1.0, shake_t / 0.25)
		sh = Vector2(sin(t * 71.0), cos(t * 63.0)) * 7.0 * k
	draw_set_transform(off + sh * ui_scale, 0.0, Vector2(ui_scale, ui_scale))
	if app_screen == 0:
		draw_hub()
		draw_touch_ind()
	elif app_screen == 2:
		draw_flies()
		draw_touch_ind()
	else:
		draw_sky()
		draw_backdrop()
		draw_star_guest()
		draw_cultists()
		draw_fire()
		draw_particles_layer()
		draw_flying_items()
		draw_resting()
		draw_rain_layer()
		draw_floaters()
		draw_hud()
		draw_slots()
		draw_hold()
		if mode == 1:
			draw_upgrades_panel()
		elif mode == 2:
			draw_rebirth_panel()
		elif mode == 3:
			draw_camp_panel()
		if tut_visible:
			draw_tutorial()
		draw_banner()
		draw_toast()
		draw_touch_ind()
		if flash_t > 0.0:
			draw_rect(Rect2(0, 0, DW, DH), Color(flash_col.r, flash_col.g, flash_col.b, min(0.5, flash_t * 1.1)))
	draw_set_transform(Vector2(0, 0), 0.0, Vector2(1, 1))


func draw_sky():
	var horizon = float(R.get("ground_y", DH - 130.0)) - 30.0
	var sky_top = SKY_TOP.linear_interpolate(SKY_SUN_TOP, sun_k)
	var sky_bot = SKY_BOT.linear_interpolate(SKY_SUN_BOT, sun_k)
	var rain_amt = rain_k * 0.65 * (1.0 - sun_k)
	sky_bot = sky_bot.linear_interpolate(Color(0.06, 0.08, 0.16), rain_amt)
	sky_top = sky_top.linear_interpolate(Color(0.03, 0.04, 0.09), rain_amt)
	var bands = 12
	for i in range(bands):
		var k0 = float(i) / float(bands)
		var k1 = float(i + 1) / float(bands)
		var col = sky_top.linear_interpolate(sky_bot, (k0 + k1) * 0.5)
		draw_rect(Rect2(0, horizon * k0, DW, horizon * (k1 - k0) + 1.5), col)
	# звёзды
	if sun_k < 0.95:
		for s in stars:
			var a = (0.35 + 0.45 * (0.5 + 0.5 * sin(t * float(s["sp"]) + float(s["ph"])))) * (1.0 - sun_k) * (1.0 - 0.7 * rain_k)
			if a > 0.03:
				var p = Vector2(float(s["x"]) * DW, float(s["y"]) * horizon)
				draw_circle(p, float(s["r"]), Color(1.0, 0.95, 0.82, a))
				if float(s["r"]) > 2.6:
					draw_line(p + Vector2(-5, 0), p + Vector2(5, 0), Color(1.0, 0.95, 0.82, a * 0.7), 1.2, true)
					draw_line(p + Vector2(0, -5), p + Vector2(0, 5), Color(1.0, 0.95, 0.82, a * 0.7), 1.2, true)
	# луна
	var ma = (1.0 - sun_k) * (1.0 - 0.6 * rain_k)
	if ma > 0.02:
		var mp = R["moon"]
		draw_circle(mp, 70.0, Color(1.0, 0.92, 0.75, 0.06 * ma))
		draw_circle(mp, 50.0, Color(1.0, 0.92, 0.75, 0.10 * ma))
		draw_circle(mp, 34.0, Color(1.0, 0.94, 0.80, 0.95 * ma))
		draw_circle(mp + Vector2(-10, -6), 6.0, Color(0.85, 0.78, 0.64, 0.55 * ma))
		draw_circle(mp + Vector2(12, 8), 4.5, Color(0.85, 0.78, 0.64, 0.55 * ma))
		draw_circle(mp + Vector2(4, -16), 3.0, Color(0.85, 0.78, 0.64, 0.5 * ma))
		draw_circle(mp + Vector2(-8, 14), 3.5, Color(0.85, 0.78, 0.64, 0.5 * ma))
	# солнце
	if sun_k > 0.02:
		var sp = R["sun"]
		var sr = 58.0
		draw_circle(sp, sr * 3.3, Color(1.0, 0.70, 0.26, 0.10 * sun_k))
		draw_circle(sp, sr * 2.3, Color(1.0, 0.76, 0.32, 0.16 * sun_k))
		draw_circle(sp, sr * 1.55, Color(1.0, 0.84, 0.44, 0.24 * sun_k))
		for i in range(12):
			var a = t * 0.22 + float(i) * TAU / 12.0
			var p1 = sp + Vector2(cos(a), sin(a)) * sr * 1.25
			var p2 = sp + Vector2(cos(a), sin(a)) * (sr * 1.72 + 10.0 * sin(t * 2.0 + float(i)))
			draw_line(p1, p2, Color(1.0, 0.82, 0.40, 0.55 * sun_k), 7.0, true)
		draw_circle(sp, sr, Color(1.0, 0.90, 0.52, sun_k))
		draw_circle(sp, sr * 0.78, Color(1.0, 0.97, 0.76, sun_k))
		if sun_k > 0.5:
			var fa = (sun_k - 0.5) * 2.0
			var fc = Color(0.48, 0.22, 0.10, fa)
			draw_circle(sp + Vector2(-17, -4), 5.5, fc)
			draw_circle(sp + Vector2(17, -4), 5.5, fc)
			draw_line(sp + Vector2(-28, -18), sp + Vector2(-8, -11), fc, 4.5, true)
			draw_line(sp + Vector2(28, -18), sp + Vector2(8, -11), fc, 4.5, true)
			draw_arc(sp + Vector2(0, 18), 11.0, PI * 1.12, PI * 1.88, 10, fc, 3.5, true)
	# тучи
	if rain_k > 0.02:
		var cl = rain_k * (1.0 - sun_k * 0.8)
		var cy = horizon * 0.18
		var cxs = [0.14, 0.34, 0.52, 0.72, 0.90]
		for i in range(cxs.size()):
			var cx = float(cxs[i]) * DW
			var sc = 1.0 + 0.22 * sin(t * 0.3 + float(i))
			draw_circle(Vector2(cx, cy), 64.0 * sc, Color(0.16, 0.17, 0.26, 0.88 * cl))
			draw_circle(Vector2(cx - 54.0 * sc, cy + 18.0), 46.0 * sc, Color(0.13, 0.14, 0.22, 0.88 * cl))
			draw_circle(Vector2(cx + 56.0 * sc, cy + 16.0), 50.0 * sc, Color(0.14, 0.15, 0.24, 0.88 * cl))
			draw_circle(Vector2(cx + 8.0 * sc, cy - 26.0), 44.0 * sc, Color(0.19, 0.20, 0.30, 0.88 * cl))


func draw_tree(x, base_y, h, col):
	draw_colored_polygon(PoolVector2Array([Vector2(x, base_y - h), Vector2(x + h * 0.30, base_y - h * 0.36), Vector2(x - h * 0.30, base_y - h * 0.36)]), col)
	draw_colored_polygon(PoolVector2Array([Vector2(x, base_y - h * 0.74), Vector2(x + h * 0.42, base_y - h * 0.14), Vector2(x - h * 0.42, base_y - h * 0.14)]), col)
	draw_colored_polygon(PoolVector2Array([Vector2(x, base_y - h * 0.46), Vector2(x + h * 0.52, base_y), Vector2(x - h * 0.52, base_y)]), col)
	draw_rect(Rect2(x - h * 0.05, base_y - 2.0, h * 0.10, h * 0.12), col)


func draw_backdrop():
	var gy = float(R.get("ground_y", DH - 130.0))
	var hill_col = HILL_FAR.linear_interpolate(Color(0.34, 0.19, 0.16), sun_k * 0.55)
	hill_col = hill_col.linear_interpolate(Color(0.07, 0.07, 0.14), rain_k * 0.4)
	var far = PoolVector2Array()
	far.push_back(Vector2(0, gy))
	var segs = 16
	for i in range(segs + 1):
		var x = DW * float(i) / float(segs)
		var y = gy - 54.0 - 34.0 * sin(float(i) * 0.75) - 18.0 * sin(float(i) * 1.7 + 1.0)
		far.push_back(Vector2(x, y))
	far.push_back(Vector2(DW, gy))
	draw_colored_polygon(far, hill_col)
	# ели на дальнем плане
	var pts_x = [0.04, 0.10, 0.16, 0.22, 0.30, 0.37, 0.63, 0.70, 0.78, 0.85, 0.92, 0.97]
	var tree_col = Color(0.075, 0.060, 0.15).linear_interpolate(Color(0.24, 0.13, 0.12), sun_k * 0.5)
	for i in range(pts_x.size()):
		var tx = float(pts_x[i]) * DW
		var th = 74.0 + 40.0 * sin(float(i) * 2.3)
		draw_tree(tx, gy - 6.0, th, tree_col)
	# земля
	var gcol = GROUND.linear_interpolate(Color(0.17, 0.09, 0.08), sun_k * 0.5)
	draw_rect(Rect2(0, gy, DW, DH - gy + 4.0), gcol)
	var gcol_l = GROUND_L.linear_interpolate(Color(0.32, 0.18, 0.12), sun_k * 0.5)
	draw_rect(Rect2(0, gy, DW, 5.0), gcol_l)
	for i in range(24):
		var gx = (float(i) * 0.043 + 0.013) * DW
		var gh = 6.0 + 5.0 * sin(float(i) * 1.9)
		draw_line(Vector2(gx, gy + 1.0), Vector2(gx + 4.0 * sin(float(i) * 3.1), gy - gh), gcol_l, 2.5, true)


func draw_star_guest():
	if star_guest == null:
		return
	var p = star_pos()
	var left = clamp(float(star_guest["life"]) / STAR_GUEST_LIFE, 0.0, 1.0)
	var rot = float(star_guest["rot"])
	var pulse = 0.5 + 0.5 * sin(t * 5.0)
	var pop = clamp(float(star_guest["fresh"]), 0.0, 1.0)
	# мягкое сияние, ореол и тень на земле
	draw_circle(p + Vector2(0.0, 24.0), 16.0, Color(0.0, 0.0, 0.0, 0.25))
	draw_circle(p, 48.0 + 6.0 * pulse, Color(1.0, 0.82, 0.40, 0.10 + 0.05 * pulse))
	draw_circle(p, 28.0 + 4.0 * pulse, Color(1.0, 0.90, 0.55, 0.16 + 0.08 * pulse))
	# тающая дуга-таймер
	draw_arc(p, 34.0, -PI * 0.5, -PI * 0.5 + TAU, 36, Color(0.0, 0.0, 0.0, 0.38), 5.0, true)
	draw_arc(p, 34.0, -PI * 0.5, -PI * 0.5 + TAU * left, 36, Color(1.0, 0.86, 0.42, 0.95), 4.0, true)
	# лучи-искорки
	for i in range(6):
		var a = rot * 0.6 + float(i) * TAU / 6.0
		var r0 = 20.0 + 2.0 * sin(t * 6.0 + float(i))
		var r1 = r0 + 6.0 + 4.0 * pulse
		draw_line(p + Vector2(cos(a), sin(a)) * r0, p + Vector2(cos(a), sin(a)) * r1, Color(1.0, 0.92, 0.60, 0.75), 3.0, true)
	# пятиконечная звезда
	var sr = 15.0 + 4.0 * pop + 1.5 * pulse
	draw_colored_polygon(star_pts(p.x, p.y, sr + 2.5, (sr + 2.5) * 0.46, 5, rot - PI * 0.5), Color(0.06, 0.05, 0.12))
	draw_colored_polygon(star_pts(p.x, p.y, sr, sr * 0.46, 5, rot - PI * 0.5), Color(1.0, 0.84, 0.34))
	draw_colored_polygon(star_pts(p.x, p.y, sr * 0.66, sr * 0.30, 5, rot - PI * 0.5), Color(1.0, 0.96, 0.72))
	draw_circle(p + Vector2(-3.5, -3.5), 2.4, Color(1.0, 1.0, 0.92, 0.9))
	# блёстки вокруг
	for i in range(3):
		var a5 = t * 1.5 + float(i) * TAU / 3.0
		var bp = p + Vector2(cos(a5), sin(a5) * 0.7) * (30.0 + 4.0 * sin(t * 4.0 + float(i) * 2.0))
		draw_circle(bp, 2.2 + 1.2 * pulse, Color(0.75, 0.88, 1.0, 0.85))


func draw_cultists():
	var cnt = cultist_count()
	if cnt <= 0:
		return
	for i in range(cnt):
		var p = cultist_pos(i)
		var raise_k = clamp(float(cult_anim[i]) / 0.5, 0.0, 1.0)
		var dirn = 1.0 if p.x < fire_base_pos().x else -1.0
		draw_cultist(p, -raise_k * 8.0, raise_k, dirn)


func draw_cultist(p, dy, raise_k, dirn):
	var bx = p.x
	var by = p.y + dy
	var robe = Color(0.17, 0.11, 0.24).linear_interpolate(Color(0.30, 0.17, 0.28), sun_k * 0.5)
	var robe_l = Color(0.28, 0.17, 0.36).linear_interpolate(Color(0.42, 0.25, 0.32), sun_k * 0.5)
	draw_circle(Vector2(bx, p.y + 3.0), 22.0, Color(0.0, 0.0, 0.0, 0.30))
	draw_colored_polygon(PoolVector2Array([Vector2(bx, by - 58.0), Vector2(bx + 24.0, by), Vector2(bx - 24.0, by)]), robe)
	draw_colored_polygon(PoolVector2Array([Vector2(bx, by - 58.0), Vector2(bx + 24.0, by), Vector2(bx + 8.0, by), Vector2(bx + 2.0, by - 30.0)]), robe_l)
	draw_circle(Vector2(bx, by - 62.0), 15.0, robe)
	draw_circle(Vector2(bx + dirn * 2.0, by - 60.0), 9.5, Color(0.05, 0.04, 0.08))
	draw_circle(Vector2(bx + dirn * 2.0 - 3.5, by - 60.0), 2.4, EMBER)
	draw_circle(Vector2(bx + dirn * 2.0 + 3.5, by - 60.0), 2.4, EMBER)
	if raise_k > 0.02:
		var hx = bx + dirn * (12.0 + 18.0 * raise_k)
		var hy = by - 44.0 - 32.0 * raise_k
		draw_line(Vector2(bx + dirn * 8.0, by - 42.0), Vector2(hx, hy), robe_l, 11.0, true)
		draw_circle(Vector2(hx, hy), 5.5, EMBER)


func draw_log(x0, y0, x1, y1, w, col):
	draw_line(Vector2(x0, y0), Vector2(x1, y1), Color(0.06, 0.035, 0.045), w + 5.0, true)
	draw_line(Vector2(x0, y0), Vector2(x1, y1), col, w, true)
	draw_line(Vector2(x0, y0 - w * 0.22), Vector2(x1, y1 - w * 0.22), Color(1.0, 0.72, 0.42, 0.32), w * 0.28, true)


func draw_fire():
	var base = fire_base_pos()
	var fr = fire_radius_for_heat()
	var ratio = fire_ratio()
	var pulse = 0.5 + 0.5 * sin(t * 2.3)
	var glow_a = 1.0 - 0.25 * rain_k
	for i in range(3):
		var rr_ = fr * (2.2 + 0.9 * float(i)) + 10.0 * pulse * float(i)
		var aa = (0.11 - 0.03 * float(i)) * glow_a
		draw_circle(fire_pos(), rr_, Color(1.0, 0.50, 0.16, aa))
	draw_circle(Vector2(base.x, base.y + 6.0), fr * 1.15, Color(0.0, 0.0, 0.0, 0.30))
	draw_log(base.x - 30.0, base.y + 2.0, base.x + 26.0, base.y - 10.0, 10.0, Color(0.34, 0.20, 0.12))
	draw_log(base.x + 30.0, base.y + 2.0, base.x - 26.0, base.y - 10.0, 10.0, Color(0.30, 0.18, 0.11))
	for i in range(7):
		var a = PI + float(i) * PI / 6.0
		var sx = base.x + cos(a) * fr * 1.25
		var sy = base.y + 8.0 + sin(a) * 12.0
		draw_circle(Vector2(sx, sy), 9.0 + 2.0 * sin(float(i) * 2.0), Color(0.16, 0.14, 0.18))
		draw_circle(Vector2(sx, sy - 1.5), 6.0, Color(0.26, 0.23, 0.27))
	var h = (58.0 + 128.0 * pow(ratio, 0.42)) * (1.0 + 0.05 * sin(t * 9.0) + 0.03 * sin(t * 14.3))
	h *= (1.0 - 0.12 * rain_k)
	var w = fr * (1.45 + 0.20 * sin(t * 6.1)) * (1.0 - 0.08 * rain_k)
	var sway = sin(t * 5.2) * (3.0 + 7.0 * ratio) + sin(t * 8.7 + 1.3) * 2.5
	var fy = base.y - 2.0
	draw_flame_layer(base.x, fy, w * 1.24, h * 1.12, sway * 1.15, Color(FLAME_RED.r, FLAME_RED.g, FLAME_RED.b, 0.86))
	draw_flame_layer(base.x, fy, w * 0.96, h * 0.93, -sway * 0.7, Color(FLAME_ORG.r, FLAME_ORG.g, FLAME_ORG.b, 0.92))
	draw_flame_layer(base.x, fy, w * 0.68, h * 0.70, sway * 0.9, Color(FLAME_YEL.r, FLAME_YEL.g, FLAME_YEL.b, 0.95))
	draw_flame_layer(base.x, fy, w * 0.40, h * 0.47, -sway * 0.5, Color(FLAME_CORE.r, FLAME_CORE.g, FLAME_CORE.b, 0.96))
	if ratio > 0.16:
		var side = 0.55 if sin(t * 1.7) > 0.0 else -0.55
		draw_flame_layer(base.x + side * w * 0.82, fy, w * 0.36, h * 0.44, side * 10.0 + sway * 0.5, Color(FLAME_ORG.r, FLAME_ORG.g, FLAME_ORG.b, 0.85), 8)
	draw_log(base.x - 34.0, base.y + 12.0, base.x + 30.0, base.y + 2.0, 11.0, Color(0.42, 0.25, 0.15))
	draw_log(base.x + 34.0, base.y + 12.0, base.x - 30.0, base.y + 2.0, 11.0, Color(0.36, 0.21, 0.13))
	for i in range(6):
		var ex = base.x + (float(i) - 2.5) * fr * 0.26
		var ey = base.y + 6.0 + 2.0 * sin(float(i) * 2.2)
		var ea = 0.55 + 0.35 * sin(t * 5.0 + float(i) * 1.7)
		draw_circle(Vector2(ex, ey), 4.0 + 1.5 * sin(float(i)), Color(1.0, 0.55, 0.18, clamp(ea, 0.2, 1.0)))
	if combo_armed:
		# заряженное комбо: золотое кольцо вокруг костра
		var cp = 0.5 + 0.5 * sin(t * 6.0)
		var cr = fr * 1.28 + 8.0 + 4.0 * cp
		draw_arc(fire_pos(), cr, 0.0, TAU, 40, Color(1.0, 0.86, 0.42, 0.45 + 0.35 * cp), 4.0, true)
		for ci in range(4):
			var ca = t * 1.8 + float(ci) * TAU / 4.0
			draw_circle(fire_pos() + Vector2(cos(ca), sin(ca)) * cr, 4.0, Color(1.0, 0.92, 0.55, 0.9))


func draw_particles_layer():
	for p in particles:
		if int(p["kind"]) == 2:
			var k = float(p["life"]) / float(p["max"])
			var a = 0.22 * (1.0 - k) * (1.0 - k)
			var c = p["col"]
			draw_circle(p["pos"], float(p["size"]), Color(c.r, c.g, c.b, a * 0.9))
	for p in particles:
		if int(p["kind"]) == 1:
			var k2 = float(p["life"]) / float(p["max"])
			var c2 = p["col"]
			draw_circle(p["pos"], float(p["size"]) * (1.0 - 0.4 * k2), Color(c2.r, c2.g, c2.b, 1.0 - k2))
	for p in particles:
		if int(p["kind"]) == 0:
			var k3 = float(p["life"]) / float(p["max"])
			var c3 = p["col"]
			var al = sin(PI * clamp(k3, 0.0, 1.0)) * 0.95
			var pos3 = p["pos"]
			draw_circle(pos3, float(p["size"]) * 1.9, Color(c3.r, c3.g * 0.8, c3.b * 0.5, 0.16 * al))
			draw_circle(pos3, float(p["size"]) * (1.0 - 0.35 * k3), Color(c3.r, c3.g, c3.b, al))


func draw_flying_items():
	for f in flying:
		var p = f["pos"]
		var st = int(f["state"])
		var gy = float(R.get("ground_y", DH - 140.0))
		# тень на земле
		var lift = clamp((gy - p.y) / 300.0, 0.0, 1.0)
		draw_circle(Vector2(p.x, gy + 4.0), 16.0 * (1.0 - 0.45 * lift), Color(0.0, 0.0, 0.0, 0.22 * (1.0 - 0.5 * lift)))
		if int(f["item"]) < 0:
			draw_item_shape(2, p, f["rot"], 0.58)
		else:
			draw_item_shape(int(f["item"]), p, float(f["rot"]), 0.62 if st == 1 else 0.92)


func draw_rain_layer():
	if rain_k <= 0.02:
		return
	var gy = float(R.get("ground_y", DH - 100.0))
	var a = 0.42 * rain_k
	for d in rain_drops:
		var px = float(d["x"]) * (DW + 60.0) - 30.0
		var py = float(d["y"]) * (gy + 20.0) - 20.0
		draw_line(Vector2(px, py), Vector2(px - 7.0, py + float(d["len"])), Color(0.72, 0.82, 1.0, a), 2.0, true)


func draw_floaters():
	for f in floaters:
		var k = float(f["t"]) / float(f["dur"])
		var a = 1.0 - max(0.0, (k - 0.6) / 0.4)
		var y = float(f["pos"].y) - 50.0 * k
		var c = f["col"]
		var sz = int(f["size"]) if int(f["size"]) > 0 else 22
		txtc(float(f["pos"].x), y, String(f["text"]), sz, Color(c.r, c.g, c.b, clamp(a, 0.0, 1.0)), true, 3)


func draw_resting():
	for r in resting:
		var p = r["pos"]
		var id = int(r["item"])
		var life = float(r["life"])
		var left = clamp(1.0 - life / REST_LIFE, 0.0, 1.0)
		var pop = clamp(float(r["fresh"]) / 0.18, 0.0, 1.0)
		var sc = 0.62 * (0.72 + 0.28 * pop)
		# тёплое свечение и тающая дуга-таймер
		var gl = 0.14 + 0.08 * sin(t * 4.0 + p.x * 0.03)
		draw_circle(p + Vector2(0.0, 2.0), 26.0 + 3.0 * sin(t * 5.0 + p.x * 0.05), Color(1.0, 0.66, 0.24, gl))
		draw_circle(p + Vector2(0.0, 4.0), 15.0, Color(0.0, 0.0, 0.0, 0.25))
		draw_arc(p + Vector2(0.0, 8.0), 22.0, -PI * 0.5, -PI * 0.5 + TAU, 28, Color(0.0, 0.0, 0.0, 0.35), 5.0, true)
		draw_arc(p + Vector2(0.0, 8.0), 22.0, -PI * 0.5, -PI * 0.5 + TAU * left, 28, Color(1.0, 0.82, 0.38, 0.85), 4.0, true)
		draw_item_shape(id, p + Vector2(0.0, -2.0), 0.0, sc)
		if left < 0.45:
			# искорка-подсказка: предмет скоро исчезнет
			var bl = 0.5 + 0.5 * sin(t * 8.0 + p.x * 0.1)
			draw_circle(p + Vector2(18.0, -22.0), 3.0, Color(1.0, 0.9, 0.55, 0.4 + 0.5 * bl))


func hold_velocity(p):
	var vel = drag_vel * 0.85
	if vel.length() > 1900.0:
		vel = vel.normalized() * 1900.0
	return aim_assist(p, vel)


func draw_trajectory_preview(p, vel):
	var sim = sim_throw(p, vel)
	var pts = sim["points"]
	var land = sim["land"]
	var hit = bool(sim["hit"])
	var col = preview_land_color(land, hit)
	for i in range(pts.size()):
		var k = float(i + 1) / float(pts.size())
		var q = pts[i]
		var rad = 3.0 + 2.5 * (1.0 - k)
		draw_circle(q, rad + 2.0, Color(0.05, 0.04, 0.08, 0.45))
		draw_circle(q, rad, Color(1.0, 0.88, 0.55, 0.35 + 0.45 * k))
	var pulse = 0.5 + 0.5 * sin(t * 9.0)
	draw_arc(land, 15.0 + 3.0 * pulse, 0.0, TAU, 24, Color(col.r, col.g, col.b, 0.85), 3.0, true)
	draw_circle(land, 6.0, Color(col.r, col.g, col.b, 0.9))
	if hit:
		draw_line(land + Vector2(-9.0, 0.0), land + Vector2(9.0, 0.0), Color(col.r, col.g, col.b, 0.9), 2.5, true)
		draw_line(land + Vector2(0.0, -9.0), land + Vector2(0.0, 9.0), Color(col.r, col.g, col.b, 0.9), 2.5, true)


func draw_hold():
	if hold == null:
		return
	var id = int(hold["id"])
	var p = hold["pos"]
	var fr = fire_radius_for_heat()
	var in_fire = p.distance_to(fire_pos()) < fr + 34.0
	if pointer_down and bool(hold["moved"]) and not in_fire:
		draw_trajectory_preview(p, hold_velocity(p))
	if in_fire:
		draw_circle(fire_pos(), fr * 1.15 + 6.0, Color(1.0, 0.82, 0.4, 0.18))
	draw_circle(p, 36.0, Color(0.0, 0.0, 0.0, 0.25))
	draw_item_shape(id, p, sin(t * 5.0) * 0.08, 1.2)

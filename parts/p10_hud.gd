# ---------------- отрисовка: HUD и слоты ----------------

func draw_hud():
	var hd = R["header"]
	draw_rect(Rect2(0, 0, DW, hd.size.y), Color(0.035, 0.028, 0.075, 0.80))
	draw_rect(Rect2(0, hd.size.y - 3.0, DW, 3.0), Color(1.0, 0.72, 0.32, 0.35))

	# искры
	var sc = R["sparks_chip"]
	rrb(sc.position.x, sc.position.y, sc.size.x, sc.size.y, sc.size.y * 0.5, Color(0.10, 0.075, 0.14, 0.94), Color(1.0, 0.80, 0.32, 0.85), 2.5)
	var cy = sc.position.y + sc.size.y * 0.5
	draw_spark(sc.position.x + 30.0, cy, 15.0, GOLD)
	draw_spark(sc.position.x + 30.0, cy, 8.0, CREAM)
	var s_txt = fmt_num(sparks)
	var inc = income_per_sec()
	var inc_s = ""
	if inc >= 0.05:
		inc_s = "+" + fmt_num(inc) + "/с"
	var inc_w = tw(inc_s, 13, false) + 12.0 if inc_s != "" else 0.0
	var avail = sc.size.x - 54.0 - 14.0 - inc_w
	var fs = fit_sz(s_txt, avail, 26, 13, true)
	txtl(sc.position.x + 54.0, cy - 1.0, s_txt, fs, CREAM, true)
	if inc_s != "":
		txtr(sc.end.x - 12.0, cy, inc_s, 13, GREEN, false)

	# угли
	if embers > 0 or embers_total > 0:
		var ec = R["ember_chip"]
		rrb(ec.position.x, ec.position.y, ec.size.x, ec.size.y, ec.size.y * 0.5, Color(0.12, 0.07, 0.08, 0.94), Color(1.0, 0.58, 0.26, 0.85), 2.5)
		var ecy = ec.position.y + ec.size.y * 0.5
		draw_ember_icon(ec.position.x + 24.0, ecy, 9.0, EMBER, FLAME_YEL)
		var et = str(embers)
		var efs = fit_sz(et, ec.size.x - 50.0, 21, 12, true)
		txtl(ec.position.x + 42.0, ecy - 1.0, et, efs, CREAM, true)

	# звук
	var sr = R["sound"]
	var srad = min(sr.size.y, sr.size.x) * 0.5
	rrb(sr.position.x, sr.position.y, sr.size.x, sr.size.y, srad, Color(0.12, 0.09, 0.17, 0.94), Color(1.0, 0.80, 0.32, 0.85), 2.5)
	draw_speaker(sr.position.x + sr.size.x * 0.5, sr.position.y + sr.size.y * 0.5, min(sr.size.x, sr.size.y) * 0.24, CREAM, muted)

	# кнопки
	draw_menu_btn(R["btn_up"], "Улучшения", 0, affordable_ups())
	draw_menu_btn(R["btn_reb"], "Возрождение", 1, embers_gain())

	draw_phase_bar()


func draw_menu_btn(rect, label, icon_kind, badge):
	var x = rect.position.x
	var y = rect.position.y
	var w = rect.size.x
	var h = rect.size.y
	var rad = h * 0.36
	rr(x, y + 3.0, w, h, rad, Color(0.05, 0.03, 0.06, 0.45))
	rrb(x, y, w, h, rad, GOLD.linear_interpolate(Color(1.0, 0.88, 0.52), 0.3 + 0.15 * sin(t * 2.0)), INK, 3.0)
	rr(x + 6.0, y + 4.0, w - 12.0, h * 0.34, rad * 0.6, Color(1.0, 0.97, 0.82, 0.30))
	var c = Vector2(x + h * 0.52, y + h * 0.5)
	if icon_kind == 0:
		# стрелка вверх
		draw_line(Vector2(c.x, c.y + 9.0), Vector2(c.x, c.y - 8.0), INK, 4.5, true)
		draw_polyline(PoolVector2Array([Vector2(c.x - 7.0, c.y - 1.0), Vector2(c.x, c.y - 9.0), Vector2(c.x + 7.0, c.y - 1.0)]), INK, 4.5, true)
	else:
		draw_ember_icon(c.x, c.y, 10.0, Color(0.75, 0.22, 0.12), INK)
		draw_circle(Vector2(c.x, c.y + 1.0), 3.2, GOLD)
	var tx = x + h * 0.92
	var fs = fit_sz(label, w - h * 0.92 - 12.0, 19, 12, true)
	txtl(tx, y + h * 0.5 - 1.0, label, fs, INK, true)
	if badge > 0:
		var bx = x + w - 8.0
		var by = y + 5.0
		draw_circle(Vector2(bx, by + 1.5), 14.0, Color(0.0, 0.0, 0.0, 0.35))
		draw_circle(Vector2(bx, by), 13.0, INK)
		draw_circle(Vector2(bx, by), 10.5, RED)
		txtc(bx, by - 1.0, str(badge), 14, CREAM, true)


func draw_phase_bar():
	var pb = R["phase_bar"]
	var x = pb.position.x
	var y = pb.position.y
	var w = pb.size.x
	var h = pb.size.y
	rrb(x, y, w, h, h * 0.42, Color(0.10, 0.075, 0.14, 0.94), Color(1.0, 0.80, 0.32, 0.55), 2.0)
	var p = phase
	var nm = PHASE_NAMES[p]
	var frac = 1.0
	var right_txt = ""
	var fill_col = FLAME_ORG.linear_interpolate(GOLD, 0.5)
	if p < 5:
		var lo = float(PHASE_LEVELS[p])
		var hi = float(PHASE_LEVELS[p + 1])
		frac = clamp((heat - lo) / max(1.0, hi - lo), 0.0, 1.0)
		right_txt = fmt_num(heat) + " / " + fmt_num(hi)
	else:
		if sun_done:
			frac = 1.0
			right_txt = "Солнце побеждено"
			fill_col = GOLD.linear_interpolate(CREAM, 0.4)
		elif sun_active:
			frac = clamp(heat / SUN_GOAL, 0.0, 1.0)
			right_txt = fmt_num(heat) + " / " + fmt_num(SUN_GOAL)
			fill_col = RED.linear_interpolate(FLAME_ORG, 0.4 + 0.3 * sin(t * 6.0))
		else:
			frac = clamp((heat - 12000.0) / 4000.0, 0.0, 1.0)
			right_txt = fmt_num(heat) + " / " + fmt_num(SUN_GOAL)
	var name_col = CREAM.linear_interpolate(GOLD, clamp(phase_pulse, 0.0, 1.0))
	var name_fs = 16 if h >= 46.0 else 14
	txtl(x + 16.0, y + h * 0.30, "Этап: " + nm, name_fs, name_col, true)
	txtr(x + w - 14.0, y + h * 0.30, right_txt, 13, Color(1.0, 0.93, 0.80, 0.78), false)
	var bx = x + 14.0
	var bw = w - 28.0
	var by = y + h * 0.60
	var bh = 10.0 if h >= 46.0 else 8.0
	rr(bx, by, bw, bh, bh * 0.5, Color(0.0, 0.0, 0.0, 0.5))
	if frac > 0.005:
		var fw = max(bh, bw * frac)
		rr(bx, by, fw, bh, bh * 0.5, fill_col)
		draw_circle(Vector2(bx + fw - bh * 0.5, by + bh * 0.5), bh * 0.42, Color(1.0, 0.96, 0.82, 0.9))


func draw_slots():
	var bar = R["slots_bar"]
	rrb(bar.position.x, bar.position.y, bar.size.x, bar.size.y, 24.0, Color(0.11, 0.08, 0.105, 0.95), Color(0.04, 0.03, 0.045, 0.95), 4.0)
	rr(bar.position.x + 10.0, bar.position.y + 5.0, bar.size.x - 20.0, 7.0, 3.5, Color(1.0, 0.80, 0.55, 0.10))
	var vis = visible_items()
	var unlocked_cnt = 0
	for k in range(ITEMS.size()):
		if item_unlocked(k):
			unlocked_cnt += 1
	for i in range(R["slots"].size()):
		if i < vis.size():
			draw_slot_filled(R["slots"][i], int(vis[i]))
		else:
			var next_id = unlocked_cnt + (i - vis.size())
			if next_id < ITEMS.size():
				draw_slot_locked(R["slots"][i], next_id)
	draw_combo_badge()


func draw_combo_badge():
	if combo <= 0 and not combo_armed and combo_flash <= 0.0:
		return
	var bar = R["slots_bar"]
	var w = 96.0
	var h = 36.0
	var x = bar.position.x
	var y = bar.position.y - 44.0
	var fl = clamp(combo_flash, 0.0, 1.0)
	var armed = combo_armed
	var bg = Color(0.10, 0.075, 0.14, 0.92).linear_interpolate(Color(0.46, 0.26, 0.08, 0.97), fl)
	var edge = Color(1.0, 0.80, 0.32, 0.55).linear_interpolate(Color(1.0, 0.94, 0.62, 1.0), fl)
	if armed:
		var bp = 0.5 + 0.5 * sin(t * 7.0)
		edge = edge.linear_interpolate(CREAM, 0.35 + 0.35 * bp)
	if fl > 0.0:
		draw_circle(Vector2(x + w * 0.5, y + h * 0.5), w * 0.5 + 14.0 * fl, Color(1.0, 0.86, 0.45, 0.16 * fl))
	rrb(x, y, w, h, h * 0.5, bg, edge, 2.5)
	var label = "КОМБО ×1,2" if armed else "СЕРИЯ " + str(combo) + "/" + str(combo_need())
	var fs = fit_sz(label, w - 14.0, FONT_SMALL, 10, true)
	txtc(x + w * 0.5, y + h * 0.5 - 1.0, label, fs, CREAM.linear_interpolate(GOLD, 0.45 + 0.55 * fl), true)


func draw_slot_filled(sl, id):
	var x = sl.position.x
	var y = sl.position.y
	var w = sl.size.x
	var h = sl.size.y
	var rad = 14.0
	var cd = float(slot_cd[id])
	var ready = cd <= 0.0
	var m = min(w, h)
	var isc = m / 112.0
	if ready:
		rrb(x, y, w, h, rad, Color(0.26, 0.17, 0.13), Color(1.0, 0.78, 0.36, 0.95), 3.0)
		rr(x + 6.0, y + 5.0, w - 12.0, h * 0.30, rad * 0.6, Color(1.0, 0.85, 0.6, 0.10))
	else:
		rrb(x, y, w, h, rad, Color(0.10, 0.075, 0.10), Color(0.38, 0.30, 0.28, 0.9), 3.0)
		var cd_total = max(0.01, item_cooldown(id))
		var frac = clamp(1.0 - cd / cd_total, 0.0, 1.0)
		var fh = max(4.0, (h - 6.0) * frac)
		rr(x + 3.0, y + h - fh - 3.0, w - 6.0, fh, rad * 0.7, Color(0.42, 0.30, 0.21, 0.55))
	draw_item_shape(id, Vector2(x + w * 0.5, y + h * 0.39), 0.0, isc)
	var nm = String(ITEMS[id]["name"])
	var nfs = fit_sz(nm, w - 10.0, int(clamp(round(13.0 * (m / 82.0)), 12.0, 21.0)), 11, false)
	if ready:
		txtc(x + w * 0.5, y + h * 0.80, nm, nfs, CREAM, false, 2)
	else:
		txtc(x + w * 0.5, y + h * 0.80, nm, nfs, Color(0.62, 0.55, 0.52), false, 2)
		var cs = str(stepify(cd, 0.1)).replace(".", ",") + "с"
		var cfs = int(clamp(round(19.0 * (m / 82.0)), 15.0, 34.0))
		txtc(x + w * 0.5, y + h * 0.39, cs, cfs, CREAM, true, 3)


func draw_slot_locked(sl, item_id):
	var x = sl.position.x
	var y = sl.position.y
	var w = sl.size.x
	var h = sl.size.y
	var m = min(w, h)
	rrb(x, y, w, h, 14.0, Color(0.075, 0.058, 0.085), Color(0.24, 0.19, 0.21, 0.9), 3.0)
	draw_item_shape(item_id, Vector2(x + w * 0.5, y + h * 0.42), 0.0, m / 150.0)
	rr(x + 3.0, y + 3.0, w - 6.0, h - 6.0, 11.0, Color(0.05, 0.04, 0.06, 0.62))
	var c = Vector2(x + w * 0.5, y + h * 0.34)
	draw_lock(c, 11.0 * (m / 82.0), Color(0.58, 0.50, 0.46, 0.9))
	var nm = String(ITEMS[item_id]["name"])
	var nfs = fit_sz(nm, w - 10.0, int(clamp(round(13.5 * (m / 82.0)), 12.0, 21.0)), 11, false)
	txtc(x + w * 0.5, y + h * 0.64, nm, nfs, Color(0.66, 0.58, 0.54), false, 2)
	var req = int(ITEMS[item_id]["unlock"])
	var hint = "нужен «" + String(PHASE_SHORT[req]) + "»"
	var lfs = fit_sz(hint, w - 8.0, FONT_SMALL, 10, false)
	txtc(x + w * 0.5, y + h * 0.83, hint, lfs, Color(0.52, 0.44, 0.42), false, 2)

# ---------------- мини-игра «Светлячки» ----------------

const FLIES_TIME = 40.0
const FLIES_BASE_SCORE = 10
const FLIES_MAX_COMBO = 5
const FLIES_GOLD_MULT = 3
const FLIES_GOLD_CHANCE = 0.10
const FLIES_CATCH_R = 38.0
const FLIES_CAP = 9
const FLIES_LIFE_MIN = 2.8
const FLIES_LIFE_MAX = 4.5
const FLIES_SPAWN_MIN = 0.40
const FLIES_SPAWN_MAX = 0.82


func flies_reset():
	flies_state = 0
	flies_time = FLIES_TIME
	flies_score = 0
	flies_combo = 0
	flies_best_combo = 0
	flies_caught = 0
	flies_spawn_t = 0.0
	flies_list = []
	flies_pops = []
	flies_new_best = false


func start_flies():
	flies_reset()
	app_screen = 2
	flies_state = 1
	flies_time = FLIES_TIME
	flies_spawn_t = 0.55
	tut_visible = false
	hold = null
	pointer_down = false
	feed_ok = false
	feed_t = 0.0
	compute_layout()
	play("click")
	for k in range(3):
		spawn_firefly(false)
	update()


func spawn_firefly(force_gold=false):
	var fld = R["flies_field"]
	var m = 34.0
	var x = fld.position.x + m + randf() * max(1.0, fld.size.x - m * 2.0)
	var y = fld.position.y + m + randf() * max(1.0, fld.size.y - m * 2.0)
	var ang = randf() * TAU
	var sp = 14.0 + randf() * 26.0
	var gold = force_gold or randf() < FLIES_GOLD_CHANCE
	var life = FLIES_LIFE_MIN + randf() * (FLIES_LIFE_MAX - FLIES_LIFE_MIN)
	if gold:
		life *= 0.72
	flies_list.append({
		"x": x, "y": y,
		"vx": cos(ang) * sp, "vy": sin(ang) * sp * 0.7,
		"ph": randf() * TAU, "amp": 10.0 + randf() * 12.0,
		"life": life, "max_life": life, "age": 0.0,
		"gold": gold, "r": 16.0 if gold else 12.0
	})


func flies_bounce(f, fld, margin):
	if float(f["x"]) < fld.position.x + margin:
		f["x"] = fld.position.x + margin
		f["vx"] = abs(float(f["vx"]))
	elif float(f["x"]) > fld.end.x - margin:
		f["x"] = fld.end.x - margin
		f["vx"] = -abs(float(f["vx"]))
	if float(f["y"]) < fld.position.y + margin:
		f["y"] = fld.position.y + margin
		f["vy"] = abs(float(f["vy"]))
	elif float(f["y"]) > fld.end.y - margin:
		f["y"] = fld.end.y - margin
		f["vy"] = -abs(float(f["vy"]))


func fly_pos(f):
	return Vector2(float(f["x"]) + sin(t * 1.9 + float(f["ph"])) * float(f["amp"]), float(f["y"]) + cos(t * 1.4 + float(f["ph"]) * 1.3) * float(f["amp"]) * 0.72)


func flies_find(p):
	var best = -1
	var bd = FLIES_CATCH_R
	for i in range(flies_list.size()):
		var d = p.distance_to(fly_pos(flies_list[i]))
		if d <= bd:
			bd = d
			best = i
	return best


func flies_tap(p):
	if flies_state != 1:
		return false
	var idx = flies_find(p)
	if idx < 0:
		return false
	var f = flies_list[idx]
	var gold = bool(f["gold"])
	flies_combo = min(FLIES_MAX_COMBO, flies_combo + 1)
	if flies_combo > flies_best_combo:
		flies_best_combo = flies_combo
	var gain = FLIES_BASE_SCORE * flies_combo * (FLIES_GOLD_MULT if gold else 1)
	flies_score += gain
	flies_caught += 1
	var fp2 = fly_pos(f)
	flies_pops.append({"x": fp2.x, "y": fp2.y - 8.0, "text": "+" + str(gain), "t": 0.85, "max": 0.85, "gold": gold})
	flies_list.remove(idx)
	if gold:
		play("relic")
	else:
		play("pick")
	return true


func update_flies(delta):
	for i in range(flies_pops.size() - 1, -1, -1):
		flies_pops[i]["t"] = float(flies_pops[i]["t"]) - delta
		if float(flies_pops[i]["t"]) <= 0.0:
			flies_pops.remove(i)
	if flies_state != 1:
		return
	flies_time = max(0.0, flies_time - delta)
	if flies_time <= 0.0:
		flies_finish()
		return
	var fld = R["flies_field"]
	flies_spawn_t -= delta
	var guard = 0
	while flies_spawn_t <= 0.0 and flies_list.size() < FLIES_CAP and guard < 4:
		spawn_firefly(false)
		flies_spawn_t += rand_range(FLIES_SPAWN_MIN, FLIES_SPAWN_MAX)
		guard += 1
	if flies_list.size() >= FLIES_CAP and flies_spawn_t < 0.25:
		flies_spawn_t = 0.25
	for i in range(flies_list.size() - 1, -1, -1):
		var f = flies_list[i]
		f["age"] = float(f["age"]) + delta
		f["life"] = float(f["life"]) - delta
		f["x"] = float(f["x"]) + float(f["vx"]) * delta
		f["y"] = float(f["y"]) + float(f["vy"]) * delta
		flies_bounce(f, fld, 30.0)
		if float(f["life"]) <= 0.0:
			flies_list.remove(i)
			flies_combo = 0


func flies_finish():
	flies_state = 2
	flies_combo = 0
	flies_time = 0.0
	flies_list = []
	if flies_score > flies_best:
		flies_best = flies_score
		flies_new_best = true
	else:
		flies_new_best = false
	play("win")
	save_game()
	compute_layout()
	update()


func draw_flies():
	# ночной луг: небо, звёзды, луна, холмы, трава
	for i in range(12):
		var k0 = float(i) / 12.0
		var k1 = float(i + 1) / 12.0
		var top = Color(0.030, 0.050, 0.120)
		var bot = Color(0.075, 0.150, 0.165)
		var col = top.linear_interpolate(bot, (k0 + k1) * 0.5)
		draw_rect(Rect2(0, DH * k0, DW, DH * (k1 - k0) + 1.5), col)
	for s in stars:
		var a = (0.25 + 0.40 * (0.5 + 0.5 * sin(t * float(s["sp"]) + float(s["ph"])))) * 0.8
		if a > 0.03:
			draw_circle(Vector2(float(s["x"]) * DW, float(s["y"]) * DH), float(s["r"]) * 0.8, Color(0.90, 0.96, 1.0, a))
	# луна
	var mp = Vector2(DW * 0.84, 118.0 if not portrait_mode else 232.0)
	draw_circle(mp, 58.0, Color(0.86, 0.90, 1.0, 0.06))
	draw_circle(mp, 34.0, Color(0.90, 0.93, 1.0, 0.78))
	draw_circle(mp + Vector2(-10.0, -6.0), 7.0, Color(0.80, 0.84, 0.95, 0.55))
	draw_circle(mp + Vector2(12.0, 9.0), 5.0, Color(0.80, 0.84, 0.95, 0.50))
	draw_circle(mp + Vector2(-4.0, 15.0), 4.0, Color(0.80, 0.84, 0.95, 0.45))
	var fg = float(R["flies_ground"])
	# дальние холмы
	draw_colored_polygon(PoolVector2Array([Vector2(0, fg - 34.0), Vector2(DW * 0.18, fg - 76.0), Vector2(DW * 0.40, fg - 30.0), Vector2(DW * 0.68, fg - 82.0), Vector2(DW, fg - 36.0), Vector2(DW, fg + 4.0), Vector2(0, fg + 4.0)]), Color(0.045, 0.085, 0.105))
	# ближние холмы
	draw_colored_polygon(PoolVector2Array([Vector2(0, fg - 8.0), Vector2(DW * 0.24, fg - 40.0), Vector2(DW * 0.52, fg - 10.0), Vector2(DW * 0.80, fg - 46.0), Vector2(DW, fg - 12.0), Vector2(DW, fg + 10.0), Vector2(0, fg + 10.0)]), Color(0.055, 0.110, 0.095))
	# земля
	draw_rect(Rect2(0, fg, DW, max(1.0, DH - fg + 2.0)), Color(0.030, 0.060, 0.058))
	# травинки
	for gi in range(46):
		var gx = (float(gi) + 0.5) / 46.0 * DW + sin(float(gi) * 7.3) * 9.0
		var gh = 16.0 + 16.0 * abs(sin(float(gi) * 2.7))
		var sway2 = sin(t * 1.4 + float(gi) * 0.6) * 4.0
		draw_line(Vector2(gx, fg + 6.0), Vector2(gx + sway2, fg + 6.0 - gh), Color(0.10, 0.22, 0.16, 0.85), 2.4, true)
	# тёплые пятна света на траве
	for gi2 in range(5):
		var lx = DW * (0.12 + 0.19 * float(gi2)) + sin(t * 0.7 + float(gi2) * 2.1) * 30.0
		draw_circle(Vector2(lx, fg + 22.0), 30.0, Color(0.65, 0.95, 0.45, 0.035))
	# мягкая рамка поля
	var fld = R["flies_field"]
	rrb(fld.position.x, fld.position.y, fld.size.x, fld.size.y, 22.0, Color(0.05, 0.11, 0.13, 0.10), Color(0.62, 0.95, 0.60, 0.16), 2.0)
	# светлячки
	for fi in range(flies_list.size()):
		var f = flies_list[fi]
		var p = fly_pos(f)
		var age = float(f["age"])
		var life = float(f["life"])
		var fade = clamp(age / 0.28, 0.0, 1.0) * clamp(life / 0.42, 0.0, 1.0)
		var gold = bool(f["gold"])
		var rr0 = float(f["r"]) * (0.86 + 0.14 * sin(t * 5.0 + float(f["ph"])))
		# след
		var tail = Vector2(float(f["vx"]), float(f["vy"])) * 0.55
		draw_line(p, p - tail, Color(1.0, 0.90, 0.45, 0.16 * fade), rr0 * 0.9, true)
		if gold:
			draw_circle(p, rr0 * 4.6, Color(1.0, 0.74, 0.22, 0.08 * fade))
			draw_circle(p, rr0 * 2.9, Color(1.0, 0.82, 0.34, 0.16 * fade))
			draw_circle(p, rr0 * 1.8, Color(1.0, 0.88, 0.46, 0.30 * fade))
			draw_circle(p, rr0 * 1.05, Color(1.0, 0.94, 0.64, 0.92 * fade))
			draw_spark(p.x, p.y, rr0 * 1.95, Color(1.0, 0.96, 0.74, 0.9 * fade))
		else:
			draw_circle(p, rr0 * 4.4, Color(0.72, 1.0, 0.50, 0.07 * fade))
			draw_circle(p, rr0 * 2.7, Color(0.78, 1.0, 0.56, 0.13 * fade))
			draw_circle(p, rr0 * 1.65, Color(0.86, 1.0, 0.62, 0.26 * fade))
			draw_circle(p, rr0 * 0.95, Color(0.95, 1.0, 0.74, 0.95 * fade))
			var wa = 0.35 + 0.55 * abs(sin(t * 15.0 + float(f["ph"])))
			draw_circle(p + Vector2(-rr0 * 0.95, -rr0 * 0.85), rr0 * 0.6 * wa, Color(0.84, 1.0, 0.82, 0.30 * fade))
			draw_circle(p + Vector2(rr0 * 0.95, -rr0 * 0.85), rr0 * 0.6 * wa, Color(0.84, 1.0, 0.82, 0.30 * fade))
		# тающая дуга жизни
		var lk = clamp(life / float(f["max_life"]), 0.0, 1.0)
		if lk < 0.985:
			draw_arc(p, rr0 * 2.1, -PI * 0.5, -PI * 0.5 + TAU * lk, 20, Color(0.90, 1.0, 0.66, 0.22 * fade), 2.0, true)
	# всплывающие очки
	for pi in range(flies_pops.size()):
		var pop = flies_pops[pi]
		var pk = clamp(float(pop["t"]) / float(pop["max"]), 0.0, 1.0)
		var pp = Vector2(float(pop["x"]), float(pop["y"]) - (1.0 - pk) * 46.0)
		var pcol = GOLD if bool(pop["gold"]) else Color(0.86, 1.0, 0.64)
		draw_arc(pp, 16.0 + (1.0 - pk) * 52.0, 0.0, TAU, 24, Color(pcol.r, pcol.g, pcol.b, 0.42 * pk), 3.0, true)
		var pl = String(pop["text"])
		var fs = fit_sz(pl, 300.0, 19, 14, true)
		txtc(pp.x + 1.5, pp.y + 1.5, pl, fs, Color(0.0, 0.0, 0.0, 0.5 * pk), true)
		txtc(pp.x, pp.y, pl, fs, Color(pcol.r, pcol.g, pcol.b, pk), true)
	# ---- HUD ----
	var hh = 72.0 if not portrait_mode else 160.0
	draw_rect(Rect2(0, 0, DW, hh), Color(0.025, 0.035, 0.070, 0.80))
	draw_line(Vector2(0, hh), Vector2(DW, hh), Color(0.62, 0.95, 0.60, 0.20), 2.0)
	# кнопка «назад» в ОЧАГ
	var bb = R["flies_back"]
	var bhot = growr(bb, 5.0).has_point(hover)
	rrb(bb.position.x, bb.position.y, bb.size.x, bb.size.y, 15.0, Color(0.10, 0.09, 0.16, 0.95), Color(1.0, 0.80, 0.32, 0.95 if bhot else 0.55), 2.5)
	var bcy = bb.position.y + bb.size.y * 0.5
	draw_line(Vector2(bb.position.x + 28.0, bcy), Vector2(bb.position.x + 16.0, bcy - 8.0), CREAM, 3.2, true)
	draw_line(Vector2(bb.position.x + 28.0, bcy), Vector2(bb.position.x + 16.0, bcy + 8.0), CREAM, 3.2, true)
	txtl(bb.position.x + 40.0, bcy, "ОЧАГ", FONT_MED, CREAM, true)
	# счёт
	var sc = R["flies_score_chip"]
	rrb(sc.position.x, sc.position.y, sc.size.x, sc.size.y, 15.0, Color(0.10, 0.09, 0.16, 0.95), Color(1.0, 0.80, 0.32, 0.55), 2.5)
	txtl(sc.position.x + 16.0, sc.position.y + sc.size.y * 0.5, "СЧЁТ", FONT_SMALL, Color(0.72, 0.66, 0.62), false)
	txtr(sc.end.x - 16.0, sc.position.y + sc.size.y * 0.5, fmt_int(flies_score), FONT_BIG, CREAM, true)
	# таймер
	var tr = R["flies_timer"]
	var tk = clamp(flies_time / FLIES_TIME, 0.0, 1.0)
	rr(tr.position.x, tr.position.y, tr.size.x, tr.size.y, tr.size.y * 0.5, Color(0.0, 0.0, 0.0, 0.42))
	var tcol = Color(0.56, 0.92, 0.52)
	if tk < 0.5:
		tcol = Color(1.0, 0.78, 0.32)
	if tk < 0.2:
		tcol = Color(0.94, 0.36, 0.28)
	var tw = max(0.0, (tr.size.x - 8.0) * tk)
	if tw > 1.0:
		rr(tr.position.x + 4.0, tr.position.y + 4.0, tw, tr.size.y - 8.0, (tr.size.y - 8.0) * 0.5, tcol)
	var tstr = str(int(ceil(flies_time))) + " с"
	txtc(tr.position.x + tr.size.x * 0.5 + 1.0, tr.position.y + tr.size.y * 0.5 + 1.0, tstr, FONT_SMALL, Color(0.0, 0.0, 0.0, 0.55), true)
	txtc(tr.position.x + tr.size.x * 0.5, tr.position.y + tr.size.y * 0.5, tstr, FONT_SMALL, CREAM, true)
	# серия
	if flies_combo >= 2 and flies_state == 1:
		var cr = R["flies_combo"]
		var cpl = 0.5 + 0.5 * sin(t * 7.0)
		rr(cr.position.x - 3.0, cr.position.y - 3.0, cr.size.x + 6.0, cr.size.y + 6.0, cr.size.y * 0.5 + 3.0, Color(1.0, 0.86, 0.45, 0.10 + 0.12 * cpl))
		rrb(cr.position.x, cr.position.y, cr.size.x, cr.size.y, cr.size.y * 0.5, Color(1.0, 0.76, 0.30, 0.96), INK, 2.5)
		txtc(cr.position.x + cr.size.x * 0.5, cr.position.y + cr.size.y * 0.5 - 1.0, "СЕРИЯ ×" + str(flies_combo), FONT_MED, INK, true)
	if flies_state == 2:
		draw_flies_results()


func draw_flies_results():
	draw_rect(Rect2(0, 0, DW, DH), Color(0.02, 0.03, 0.07, 0.74))
	var pr = R["flies_panel"]
	var px = pr.position.x
	var py = pr.position.y
	var pw = pr.size.x
	var ph = pr.size.y
	var cx = px + pw * 0.5
	rr(px - 8.0, py + 10.0, pw + 16.0, ph, 34.0, Color(0.0, 0.0, 0.0, 0.35))
	rrb(px, py, pw, ph, 28.0, Color(0.105, 0.080, 0.175, 0.98), Color(1.0, 0.80, 0.32, 0.92), 4.5)
	rr(px + 12.0, py + 12.0, pw - 24.0, ph * 0.40, 20.0, Color(1.0, 0.62, 0.24, 0.06))
	txtc(cx, py + 56.0, "РАУНД ОКОНЧЕН", FONT_BIG, GOLD, true)
	var sub = "Новый рекорд!" if flies_new_best else "Лучший счёт: " + fmt_int(flies_best)
	txtc(cx, py + 98.0, sub, FONT_MED, Color(0.86, 1.0, 0.64) if flies_new_best else Color(0.80, 0.73, 0.68), flies_new_best)
	txtc(cx, py + 140.0, "ОЧКОВ ЗА РАУНД", FONT_SMALL, Color(0.66, 0.60, 0.58), false)
	txtc(cx + 2.0, py + 180.0, fmt_int(flies_score), FONT_BIG, Color(0.0, 0.0, 0.0, 0.45), true)
	txtc(cx, py + 178.0, fmt_int(flies_score), FONT_BIG, CREAM, true)
	txtc(cx, py + 226.0, "Поймано светлячков: " + str(flies_caught), FONT_SMALL, Color(0.86, 0.80, 0.72), false)
	var comboline = "Лучшая серия: ×" + str(max(1, flies_best_combo)) if flies_caught > 0 else "Лучшая серия: —"
	txtc(cx, py + 252.0, comboline, FONT_SMALL, Color(0.86, 0.80, 0.72), false)
	txtc(cx, py + 278.0, "Лучший счёт: " + fmt_int(flies_best), FONT_SMALL, Color(1.0, 0.82, 0.38), true)
	draw_camp_take_btn(R["flies_again"], "ЕЩЁ РАЗ", growr(R["flies_again"], 6.0).has_point(hover))
	var hb = R["flies_hub"]
	var hhot = growr(hb, 6.0).has_point(hover)
	rrb(hb.position.x, hb.position.y, hb.size.x, hb.size.y, hb.size.y * 0.34, Color(0.14, 0.11, 0.20, 0.96), Color(1.0, 0.80, 0.32, 0.92 if hhot else 0.50), 3.0)
	txtc(hb.position.x + hb.size.x * 0.5, hb.position.y + hb.size.y * 0.5 - 1.0, "В ОЧАГ", FONT_MED, CREAM, true)

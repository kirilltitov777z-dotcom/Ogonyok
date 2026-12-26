# ---------------- лаунчер «ОЧАГ» ----------------

func start_fire():
	# Вход в «Огонёк»: при первом запуске открываем обучение, иначе — костёр (или привал).
	app_screen = 1
	hold = null
	pointer_down = false
	feed_ok = false
	feed_t = 0.0
	flies_list = []
	flies_pops = []
	flies_state = 0
	if not tut_done:
		tut_visible = true
		tut_page = 0
	else:
		tut_visible = false
	play("click")
	compute_layout()
	update()


func go_hub():
	save_game()
	app_screen = 0
	hold = null
	pointer_down = false
	feed_ok = false
	feed_t = 0.0
	tut_visible = false
	pending_rebirth = false
	flies_list = []
	flies_pops = []
	flies_state = 0
	play("click")
	compute_layout()
	update()


func draw_hub():
	# Ночной фон лаунчера: градиент, звёзды, тёплое зарево у земли.
	for i in range(12):
		var k0 = float(i) / 12.0
		var k1 = float(i + 1) / 12.0
		var c0 = Color(0.045, 0.035, 0.105).linear_interpolate(Color(0.135, 0.080, 0.210), (k0 + k1) * 0.5)
		draw_rect(Rect2(0, DH * k0, DW, DH * (k1 - k0) + 1.5), c0)
	for s in stars:
		var a = (0.30 + 0.40 * (0.5 + 0.5 * sin(t * float(s["sp"]) + float(s["ph"])))) * 0.85
		if a > 0.03:
			draw_circle(Vector2(float(s["x"]) * DW, float(s["y"]) * DH), float(s["r"]), Color(1.0, 0.95, 0.82, a))
	# тёплое зарево под карточками
	var glow_c = Vector2(DW * 0.5, DH * 0.86)
	for gi in range(4):
		var gr = min(DW, DH) * (0.22 + 0.13 * float(gi))
		draw_circle(glow_c, gr, Color(1.0, 0.48, 0.18, 0.045))
	# холмы внизу
	var hill_h = 96.0 if not portrait_mode else 140.0
	draw_colored_polygon(PoolVector2Array([
		Vector2(0, DH - hill_h * 0.55), Vector2(DW * 0.22, DH - hill_h),
		Vector2(DW * 0.46, DH - hill_h * 0.52), Vector2(DW * 0.72, DH - hill_h * 1.05),
		Vector2(DW, DH - hill_h * 0.6), Vector2(DW, DH), Vector2(0, DH)
	]), Color(0.060, 0.042, 0.110))
	# заголовок
	var title = "ОЧАГ"
	var ty = 56.0 if not portrait_mode else 116.0
	txtc(DW * 0.5 + 2.0, ty + 3.0, title, FONT_BIG, Color(0.0, 0.0, 0.0, 0.45), true)
	txtc(DW * 0.5, ty, title, FONT_BIG, CREAM, true)
	# орнамент под заголовком
	var oy = ty + 26.0
	var hw = 120.0
	draw_line(Vector2(DW * 0.5 - hw, oy), Vector2(DW * 0.5 - 16.0, oy), Color(1.0, 0.80, 0.32, 0.75), 2.0, true)
	draw_line(Vector2(DW * 0.5 + 16.0, oy), Vector2(DW * 0.5 + hw, oy), Color(1.0, 0.80, 0.32, 0.75), 2.0, true)
	draw_spark(DW * 0.5, oy, 9.0, GOLD)
	# подзаголовок
	var sy = oy + 22.0
	txtc(DW * 0.5, sy, "два тёплых огонька на ночь", FONT_SMALL, Color(0.80, 0.72, 0.68), false)
	# карточки игр
	draw_hub_card(R["hub_fire"], 0, R["hub_fire"].has_point(hover))
	draw_hub_card(R["hub_flies"], 1, R["hub_flies"].has_point(hover))
	# звук
	var sb = R["hub_sound"]
	var shov = growr(sb, 6.0).has_point(hover)
	rrb(sb.position.x, sb.position.y, sb.size.x, sb.size.y, 14.0, Color(0.10, 0.075, 0.14, 0.94), Color(1.0, 0.80, 0.32, 0.90 if shov else 0.55), 2.5)
	draw_speaker(sb.position.x + sb.size.x * 0.5, sb.position.y + sb.size.y * 0.5, 13.0, CREAM if not muted else MUTED, muted)
	# нижняя подсказка
	var fy = DH - 44.0 if not portrait_mode else DH - 96.0
	txtc(DW * 0.5, fy, "Выбери игру — прогресс и рекорды сохраняются", FONT_SMALL, Color(0.62, 0.55, 0.56), false)


func draw_hub_card(rect, kind, hot):
	var x = rect.position.x
	var y = rect.position.y
	var w = rect.size.x
	var h = rect.size.y
	if hot:
		rr(x - 7.0, y - 7.0, w + 14.0, h + 14.0, 29.0, Color(1.0, 0.82, 0.40, 0.16))
	rr(x, y + 6.0, w, h, 22.0, Color(0.0, 0.0, 0.0, 0.34))
	rrb(x, y, w, h, 22.0, Color(0.115, 0.082, 0.175) if kind == 0 else Color(0.075, 0.100, 0.170), Color(1.0, 0.80, 0.32) if hot else Color(0.42, 0.32, 0.46), 4.0 if hot else 2.5)
	# внутреннее свечение сверху
	rr(x + 8.0, y + 8.0, w - 16.0, h * 0.42, 16.0, Color(1.0, 0.60, 0.24, 0.07) if kind == 0 else Color(0.55, 0.95, 0.55, 0.06))
	var cx = x + w * 0.5
	var s = min(w, h) * 0.115
	var ic_y = y + h * 0.265
	draw_hub_icon(kind, Vector2(cx, ic_y), s)
	var nm = "ОГОНЁК" if kind == 0 else "СВЕТЛЯЧКИ"
	txtc(cx + 1.5, y + h * 0.515 + 2.0, nm, FONT_BIG, Color(0.0, 0.0, 0.0, 0.40), true)
	txtc(cx, y + h * 0.515, nm, FONT_BIG, CREAM if kind == 0 else Color(0.86, 1.0, 0.70), true)
	var desc = "Костёр, 12 видов топлива, дары привала и Солнце" if kind == 0 else "40 секунд, чтобы наловить светлячков и собрать серию"
	draw_wrapped(x + 26.0, y + h * 0.575, w - 52.0, desc, FONT_SMALL, Color(0.80, 0.72, 0.70), false, 20.0, 1)
	# рекорд
	var gy_s = y + h * 0.745
	if kind == 0:
		var rec = "Рекорд жары: " + fmt_int(int(floor(max_heat_ever)))
		var rec2 = "Возрождений: " + str(reborn_count) + "   ·   Звёзд поймано: " + str(stars_caught)
		rr(x + 26.0, gy_s - 30.0, w - 52.0, 58.0, 14.0, Color(0.0, 0.0, 0.0, 0.22))
		txtc(cx, gy_s - 13.0, rec, FONT_SMALL, GOLD, true)
		txtc(cx, gy_s + 13.0, rec2, FONT_SMALL, Color(0.78, 0.70, 0.68), false)
	else:
		var recf = "Лучший счёт: " + str(flies_best)
		rr(x + 26.0, gy_s - 30.0, w - 52.0, 58.0, 14.0, Color(0.0, 0.0, 0.0, 0.22))
		txtc(cx, gy_s - 13.0, recf, FONT_SMALL, Color(0.86, 1.0, 0.70), true)
		txtc(cx, gy_s + 13.0, "лови в воздухе · серия до ×5", FONT_SMALL, Color(0.78, 0.70, 0.68), false)
	# кнопка
	draw_camp_take_btn(Rect2(cx - 104.0, y + h - 78.0, 208.0, 50.0), "ИГРАТЬ", hot)


func draw_hub_icon(kind, c, s):
	if kind == 0:
		# маленький костёр: свечение, языки пламени, брёвна
		draw_circle(c + Vector2(0.0, s * 0.35), s * 1.75, Color(1.0, 0.50, 0.16, 0.10))
		draw_circle(c + Vector2(0.0, s * 0.35), s * 1.20, Color(1.0, 0.58, 0.20, 0.13))
		var by = c.y + s * 1.05
		var sway = sin(t * 3.1) * s * 0.16
		draw_flame_layer(c.x, by, s * 1.30, s * 2.05, sway * 1.1, FLAME_RED, 12)
		draw_flame_layer(c.x, by, s * 1.00, s * 1.68, -sway * 0.7, FLAME_ORG, 12)
		draw_flame_layer(c.x, by, s * 0.68, s * 1.26, sway * 0.9, FLAME_YEL, 10)
		draw_flame_layer(c.x, by, s * 0.40, s * 0.86, -sway * 0.5, FLAME_CORE, 10)
		# брёвна
		draw_line(c + Vector2(-s * 1.05, s * 1.12), c + Vector2(s * 0.92, s * 0.90), Color(0.09, 0.07, 0.10), s * 0.42, true)
		draw_line(c + Vector2(-s * 1.05, s * 1.12), c + Vector2(s * 0.92, s * 0.90), Color(0.50, 0.31, 0.19), s * 0.26, true)
		draw_line(c + Vector2(s * 1.05, s * 1.12), c + Vector2(-s * 0.92, s * 0.90), Color(0.09, 0.07, 0.10), s * 0.42, true)
		draw_line(c + Vector2(s * 1.05, s * 1.12), c + Vector2(-s * 0.92, s * 0.90), Color(0.44, 0.27, 0.16), s * 0.26, true)
		# искры
		for k in range(4):
			var ph = t * 1.3 + float(k) * 1.7
			var sx = c.x + sin(ph * 1.4 + float(k)) * s * (0.55 + 0.22 * float(k))
			var sy = c.y - s * (0.55 + 0.28 * float(k)) - fmod(t * s * 0.9 + float(k) * 17.0, s * 0.35)
			draw_circle(Vector2(sx, sy), s * 0.09, Color(1.0, 0.84, 0.36, 0.85))
	else:
		# светлячки: мягкие огоньки с ореолами и крыльями
		draw_circle(c, s * 1.8, Color(0.60, 1.0, 0.55, 0.07))
		draw_circle(c, s * 1.15, Color(0.72, 1.0, 0.60, 0.10))
		var fp = [Vector2(-0.72, -0.30), Vector2(0.62, -0.62), Vector2(0.10, 0.42), Vector2(-0.38, 0.86), Vector2(0.98, 0.30)]
		var fr = [0.34, 0.26, 0.30, 0.20, 0.16]
		var fg = [false, true, false, false, false]
		for k in range(fp.size()):
			var ph2 = t * 2.1 + float(k) * 1.9
			var pv = fp[k]
			var p = c + Vector2(pv.x * s + sin(ph2 * 0.7) * s * 0.10, pv.y * s + cos(ph2 * 0.9) * s * 0.12)
			var rr0 = s * float(fr[k]) * (1.15 + 0.12 * sin(ph2 * 2.0))
			if bool(fg[k]):
				draw_circle(p, rr0 * 3.2, Color(1.0, 0.82, 0.30, 0.10))
				draw_circle(p, rr0 * 2.1, Color(1.0, 0.86, 0.40, 0.20))
				draw_circle(p, rr0 * 1.5, Color(1.0, 0.90, 0.50, 0.34))
				draw_circle(p, rr0, Color(1.0, 0.94, 0.62, 0.98))
				draw_spark(p.x, p.y, rr0 * 1.7, Color(1.0, 0.96, 0.72, 0.9))
			else:
				draw_circle(p, rr0 * 3.4, Color(0.72, 1.0, 0.55, 0.09))
				draw_circle(p, rr0 * 2.0, Color(0.78, 1.0, 0.60, 0.17))
				draw_circle(p, rr0 * 1.35, Color(0.84, 1.0, 0.62, 0.32))
				draw_circle(p, rr0, Color(0.93, 1.0, 0.72, 0.98))
				var wa = sin(ph2 * 6.0) * 0.35 + 0.55
				draw_circle(p + Vector2(-rr0 * 1.0, -rr0 * 0.9), rr0 * 0.55 * wa, Color(0.80, 1.0, 0.80, 0.35))
				draw_circle(p + Vector2(rr0 * 1.0, -rr0 * 0.9), rr0 * 0.55 * wa, Color(0.80, 1.0, 0.80, 0.35))

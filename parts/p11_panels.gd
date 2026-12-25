# ---------------- отрисовка: панели, баннер, тост ----------------


func plural_sparks(n):
	var a = int(abs(int(n))) % 100
	if a >= 11 and a <= 14:
		return "искр"
	var b = int(abs(int(n))) % 10
	if b == 1:
		return "искра"
	if b >= 2 and b <= 4:
		return "искры"
	return "искр"


func plural_embers(n):
	var a = int(abs(int(n))) % 100
	if a >= 11 and a <= 14:
		return "углей"
	var b = int(abs(int(n))) % 10
	if b == 1:
		return "уголь"
	if b >= 2 and b <= 4:
		return "угля"
	return "углей"


func draw_small_chip(rect, icon_kind, label):
	var x = rect.position.x
	var y = rect.position.y
	var w = rect.size.x
	var h = rect.size.y
	rrb(x, y, w, h, h * 0.5, Color(0.10, 0.075, 0.14, 0.95), Color(1.0, 0.80, 0.32, 0.85), 2.0)
	var cy = y + h * 0.5
	if icon_kind == 0:
		draw_spark(x + 22.0, cy, 12.0, GOLD)
		draw_spark(x + 22.0, cy, 6.5, CREAM)
	else:
		draw_ember_icon(x + 22.0, cy, 8.5, EMBER, FLAME_YEL)
	var fs = fit_sz(String(label), w - 48.0, 20, 12, true)
	txtl(x + 42.0, cy - 1.0, String(label), fs, CREAM, true)


func draw_close_btn(rect, dark):
	var x = rect.position.x
	var y = rect.position.y
	var w = rect.size.x
	var h = rect.size.y
	if dark:
		rrb(x, y, w, h, 14.0, Color(0.20, 0.14, 0.26), GOLD, 3.0)
	else:
		rrb(x, y, w, h, 14.0, PANEL2, INK, 3.0)
	var c = center(rect)
	var col = CREAM if dark else INK
	var s = min(w, h) * 0.20
	draw_line(c + Vector2(-s, -s), c + Vector2(s, s), col, 4.5, true)
	draw_line(c + Vector2(s, -s), c + Vector2(-s, s), col, 4.5, true)


# icon_kind: -1 без иконки, 0 искра, 1 уголёк, 2 замок
func draw_cost_btn(rect, label, enabled, icon_kind, pulse=false):
	var x = rect.position.x
	var y = rect.position.y
	var w = rect.size.x
	var h = rect.size.y
	var rad = h * 0.32
	var fill = Color(1.0, 0.74, 0.28)
	var txt_col = INK
	if not enabled:
		fill = Color(0.70, 0.64, 0.58)
		txt_col = Color(0.36, 0.31, 0.28)
	if pulse:
		fill = Color(0.92, 0.34, 0.22)
		txt_col = CREAM
	rr(x, y + 3.0, w, h, rad, Color(0.0, 0.0, 0.0, 0.25))
	rrb(x, y, w, h, rad, fill, INK, 3.0)
	if enabled:
		rr(x + 5.0, y + 4.0, w - 10.0, h * 0.34, rad * 0.6, Color(1.0, 0.97, 0.82, 0.30))
	elif pulse:
		rr(x + 5.0, y + 4.0, w - 10.0, h * 0.34, rad * 0.6, Color(1.0, 0.85, 0.7, 0.22))
	var fs = fit_sz(String(label), w - 58.0, 19, 12, true)
	var lw = tw(String(label), fs, true)
	var iw = 26.0 if icon_kind >= 0 else 0.0
	var total = lw + iw
	var sx = x + (w - total) * 0.5
	var cy = y + h * 0.5
	if icon_kind == 0:
		draw_spark(sx + 10.0, cy, 10.0, INK if enabled else txt_col)
		draw_spark(sx + 10.0, cy, 5.5, fill if enabled else Color(0.84, 0.79, 0.73))
	elif icon_kind == 1:
		draw_ember_icon(sx + 10.0, cy, 8.0, INK if enabled else txt_col, fill if enabled else Color(0.84, 0.79, 0.73))
	elif icon_kind == 2:
		draw_lock(Vector2(sx + 10.0, cy), 9.0, txt_col)
	txtl(sx + iw, cy - 1.0, String(label), fs, txt_col, true)


func draw_bullets(bx, by, bw, items, sz, col, lh, gap, dot_col):
	var cy = by
	for s in items:
		draw_circle(Vector2(bx + 8.0, cy + lh * 0.5 + 1.0), 4.5, dot_col)
		var end_y = draw_wrapped(bx + 24.0, cy, bw - 24.0, String(s), sz, col, false, lh)
		cy = end_y + gap
	return cy


# ================= УЛУЧШЕНИЯ =================

func up_effect_text(idx):
	if idx == 0:
		return "Сейчас: +" + str(15 * int(ups["heat"])) + "% жары"
	if idx == 1:
		return "Сейчас: +" + str(15 * int(ups["sparks"])) + "% искр"
	if idx == 2:
		return "Сейчас: −" + str(int(round((1.0 - burn_mult()) * 100.0))) + "% прогорания"
	if idx == 3:
		return "Сейчас: −" + str(int(round((1.0 - slot_cd_mult()) * 100.0))) + "% перезарядка"
	if idx == 4:
		if int(ups["cult"]) <= 0:
			return "Сейчас: 0 культистов"
		var itv = CULT_BASE / (1.0 + 0.22 * float(ups["cult"]))
		return "Сейчас: " + str(cultist_count()) + " из 4, бросок каждые " + str(stepify(itv, 0.1)).replace(".", ",") + "с"
	return "Сейчас: +" + fmt_num(income_per_sec()) + " искр/с"


func draw_upgrades_panel():
	draw_rect(Rect2(0, 0, DW, DH), Color(0.02, 0.015, 0.05, 0.62))
	var p = R["panel"]
	var px = p.position.x
	var py = p.position.y
	var pw = p.size.x
	var ph = p.size.y
	rr(px, py + 8.0, pw, ph, 28.0, Color(0.0, 0.0, 0.0, 0.35))
	rrb(px, py, pw, ph, 28.0, PANEL, INK, 5.0)
	rr(px + 10.0, py + 10.0, pw - 20.0, 64.0, 22.0, Color(1.0, 0.86, 0.56, 0.22))
	txtl(px + 30.0, py + 36.0, "УЛУЧШЕНИЯ КОСТРА", 27, INK, true)
	var chip = R["close"]
	var schip = Rect2(chip.position.x - 16.0 - 190.0, py + 18.0, 190.0, 46.0)
	draw_small_chip(schip, 0, fmt_num(sparks))
	draw_close_btn(R["close"], false)
	var sub_max = schip.position.x - (px + 30.0) - 20.0
	var sub = "Каждое улучшение греет до конца забега. Возрождение сбрасывает улучшения, но угли и реликвии остаются навсегда."
	if portrait_mode:
		sub = "Улучшения сбрасываются при возрождении."
		draw_wrapped(px + 30.0, py + 54.0, sub_max, sub, 12, MUTED, false, 16.0)
	else:
		draw_wrapped(px + 30.0, py + 56.0, sub_max, sub, 14, MUTED, false, 18.0)
	for i in range(UP_KINDS.size()):
		draw_upgrade_card(i, R["up_cards"][i], R["up_btns"][i])


func draw_upgrade_card(idx, card, btn):
	var x = card.position.x
	var y = card.position.y
	var w = card.size.x
	var h = card.size.y
	var tall = h > 250.0
	rr(x, y + 4.0, w, h, 18.0, Color(0.0, 0.0, 0.0, 0.20))
	rrb(x, y, w, h, 18.0, Color(1.0, 0.972, 0.90), INK, 3.5)
	var locked = up_locked(idx)
	var maxed = up_maxed(idx)
	var lvl = up_lvl(idx)
	draw_up_icon(idx, Vector2(x + 44.0, y + 44.0), 24.0)
	var lvl_txt = "Ур. " + str(lvl) + " / " + str(int(UP_MAX[idx]))
	var lw = tw(lvl_txt, 13, false)
	txtr(x + w - 16.0, y + 34.0, lvl_txt, 13, MUTED, false)
	var name_w = (x + w - 16.0 - lw - 10.0) - (x + 82.0)
	var nm = String(UP_NAMES[idx])
	var nfs = fit_sz(nm, name_w, 19.0 if not tall else 20.0, 12, true)
	txtl(x + 82.0, y + 34.0, nm, nfs, INK, true)
	var desc_top = y + (84.0 if tall else 70.0)
	var desc_w = w - 36.0
	draw_wrapped(x + 18.0, desc_top, desc_w, String(UP_DESCS[idx]), 14, Color(0.30, 0.24, 0.21), false, 18.0)
	var eff_cy = y + (146.0 if tall else 128.0)
	if locked:
		var req = int(UP_REQ[idx])
		txtl(x + 18.0, eff_cy, "Откроется на этапе «" + String(PHASE_NAMES[req]) + "»", 13, RED, false)
	else:
		txtl(x + 18.0, eff_cy, up_effect_text(idx), 13, Color(0.62, 0.36, 0.16), false)
	var bar_y = y + (174.0 if tall else 154.0)
	var bar_h = 10.0 if tall else 8.0
	var bx = x + 18.0
	var bw = w - 36.0
	rr(bx, bar_y, bw, bar_h, bar_h * 0.5, Color(0.0, 0.0, 0.0, 0.12))
	if lvl > 0:
		var frac = clamp(float(lvl) / float(int(UP_MAX[idx])), 0.0, 1.0)
		var fw = max(bar_h, bw * frac)
		var bcol = FLAME_ORG.linear_interpolate(GOLD, 0.45)
		if maxed:
			bcol = GREEN
		rr(bx, bar_y, fw, bar_h, bar_h * 0.5, bcol)
		draw_circle(Vector2(bx + fw - bar_h * 0.5, bar_y + bar_h * 0.5), bar_h * 0.34, Color(1.0, 0.96, 0.82, 0.85))
	if locked:
		draw_cost_btn(btn, "НУЖЕН «" + String(PHASE_NAMES[int(UP_REQ[idx])]) + "»", false, 2)
	elif maxed:
		draw_cost_btn(btn, "МАКСИМУМ", false, -1)
	else:
		var cost = up_cost(idx)
		var can = sparks + 0.0001 >= float(cost)
		var clabel = fmt_int(int(cost)) + " " + plural_sparks(int(cost))
		draw_cost_btn(btn, clabel, can, 0)


# ================= ВОЗРОЖДЕНИЕ =================

func draw_rebirth_panel():
	draw_rect(Rect2(0, 0, DW, DH), Color(0.02, 0.015, 0.05, 0.66))
	var p = R["reb_panel"]
	var px = p.position.x
	var py = p.position.y
	var pw = p.size.x
	var ph = p.size.y
	rr(px, py + 8.0, pw, ph, 28.0, Color(0.0, 0.0, 0.0, 0.40))
	rrb(px, py, pw, ph, 28.0, Color(0.105, 0.078, 0.155), Color(0.98, 0.74, 0.34), 4.5)
	rr(px + 10.0, py + 9.0, pw - 20.0, 54.0, 22.0, Color(1.0, 0.72, 0.32, 0.07))
	txtl(px + 28.0, py + 36.0, "ВОЗРОЖДЕНИЕ", 27, GOLD, true)
	draw_small_chip(R["reb_chip"], 1, str(embers))
	draw_close_btn(R["reb_close"], true)

	var gain = embers_gain()
	var sub = "Сгори досладка, чтобы начать ярче. Угли, реликвии и рекорды остаются навсегда. Чем жарче был забег, тем больше углей при возрождении."
	var sub_w = 640.0
	draw_wrapped(px + 28.0, py + 54.0, sub_w, sub, 14, Color(0.86, 0.79, 0.72), false, 18.0)

	var gtxt = ""
	var gcol = GOLD
	if gain > 0:
		gtxt = "Награда за забег: +" + str(gain) + " " + plural_embers(gain)
	else:
		gtxt = "Нужно 400 жары за забег (рекорд: " + fmt_num(max_heat_run) + ")"
		gcol = Color(0.72, 0.64, 0.60)
	var gfs = fit_sz(gtxt, 640.0, 20, 13, true)
	txtl(px + 28.0, py + 114.0, gtxt, gfs, gcol, true)

	var st = "Рекорд жары: " + fmt_num(max_heat_ever) + "  •  Возрождений: " + str(reborn_count) + "  •  Углей всего: " + str(embers_total)
	if sun_done:
		st += "  •  Солнце побеждено (+" + str(EMBER_SUN_BONUS) + ")"
	var sfs = fit_sz(st, 640.0, 14, 11, false)
	txtl(px + 28.0, py + 138.0, st, sfs, Color(0.70, 0.63, 0.60), false)

	var btn = R["rebirth_btn"]
	if pending_rebirth:
		draw_cost_btn(btn, "ТОЧНО? ЖМИ ЕЩЁ РАЗ", false, -1, true)
	elif gain > 0:
		draw_cost_btn(btn, "ВОЗРОДИТЬСЯ: +" + str(gain) + " " + plural_embers(gain), true, -1)
	else:
		draw_cost_btn(btn, "НУЖЕН ЖАР 400", false, -1)

	for i in range(RELICS.size()):
		draw_relic_card(i, R["reb_cards"][i], R["reb_btns"][i])


func draw_relic_card(idx, card, btn):
	var x = card.position.x
	var y = card.position.y
	var w = card.size.x
	var h = card.size.y
	var tall = h > 140.0
	rr(x, y + 4.0, w, h, 18.0, Color(0.0, 0.0, 0.0, 0.25))
	rrb(x, y, w, h, 18.0, Color(1.0, 0.972, 0.90), INK, 3.5)
	var id = String(RELICS[idx]["id"])
	var lvl = relic_lvl(id)
	var maxl = int(RELICS[idx]["max"])
	var icon_c = Vector2(x + (52.0 if tall else 58.0), y + (56.0 if tall else h * 0.5))
	draw_relic_icon(idx, icon_c, 26.0 if tall else 28.0)
	var tx = x + (96.0 if tall else 104.0)
	var lvl_txt = "Ур. " + str(lvl) + " / " + str(maxl)
	var lw = tw(lvl_txt, 13, false)
	txtr(x + w - 16.0, y + 30.0, lvl_txt, 13, MUTED, false)
	var name_w = (x + w - 16.0 - lw - 10.0) - tx
	var nm = String(RELICS[idx]["name"])
	var nfs = fit_sz(nm, name_w, 20, 12, true)
	txtl(tx, y + 30.0, nm, nfs, INK, true)
	var desc_w = (w - 96.0 - 16.0 - 8.0) if tall else (btn.position.x - tx - 12.0)
	draw_wrapped(tx, y + (42.0 if tall else 46.0), desc_w, String(RELICS[idx]["desc"]), 14, Color(0.30, 0.24, 0.21), false, 18.0)
	var pips_y = y + (87.0 if tall else 108.0)
	for i in range(maxl):
		var pp = Vector2(tx + 5.0 + float(i) * 12.0, pips_y)
		draw_circle(pp, 5.2, INK)
		draw_circle(pp, 3.8, EMBER if i < lvl else Color(0.80, 0.74, 0.66))
	var cost = relic_cost(idx)
	if cost < 0:
		draw_cost_btn(btn, "МАКСИМУМ", false, -1)
	else:
		var can = embers >= cost
		draw_cost_btn(btn, str(cost) + " " + plural_embers(cost), can, 1)


# ================= ПРИВАЛ =================

func draw_camp_panel():
	draw_rect(Rect2(0, 0, DW, DH), Color(0.02, 0.015, 0.05, 0.70))
	var p = R["camp_panel"]
	var px = p.position.x
	var py = p.position.y
	var pw = p.size.x
	var ph = p.size.y
	rr(px, py + 8.0, pw, ph, 28.0, Color(0.0, 0.0, 0.0, 0.42))
	rrb(px, py, pw, ph, 28.0, Color(0.105, 0.078, 0.155), Color(0.98, 0.74, 0.34), 4.5)
	rr(px + 10.0, py + 9.0, pw - 20.0, 54.0, 22.0, Color(1.0, 0.72, 0.32, 0.07))
	var title = "ДАР ПРИВАЛА"
	var sub = "Выбери один дар — он останется до конца забега"
	if portrait_mode:
		txtc(px + pw * 0.5, py + 34.0, title, 27, GOLD, true)
		var sfs = fit_sz(sub, pw - 56.0, 15, 12, false)
		txtc(px + pw * 0.5, py + 68.0, sub, sfs, Color(0.86, 0.79, 0.72), false)
	else:
		txtl(px + 28.0, py + 36.0, title, 27, GOLD, true)
		txtr(px + pw - 28.0, py + 36.0, sub, 14, Color(0.86, 0.79, 0.72), false)
		txtc(px + pw * 0.5, py + 88.0, "Привал у костра: выбери, что укрепит пламя до конца забега.", 14, Color(0.72, 0.64, 0.60), false)
	for i in range(R["camp_cards"].size()):
		if i < camp_cards.size():
			draw_camp_card(String(camp_cards[i]), R["camp_cards"][i])


func draw_camp_take_btn(rect, label, hot):
	var x = rect.position.x
	var y = rect.position.y
	var w = rect.size.x
	var h = rect.size.y
	var fill = Color(1.0, 0.80, 0.36) if hot else Color(1.0, 0.74, 0.28)
	if hot:
		rr(x - 4.0, y - 4.0, w + 8.0, h + 8.0, h * 0.36 + 4.0, Color(1.0, 0.86, 0.45, 0.22))
	rr(x, y + 3.0, w, h, h * 0.32, Color(0.0, 0.0, 0.0, 0.22))
	rrb(x, y, w, h, h * 0.32, fill, INK, 3.0)
	rr(x + 5.0, y + 4.0, w - 10.0, h * 0.32, h * 0.18, Color(1.0, 0.97, 0.82, 0.32))
	var fs = fit_sz(label, w - 24.0, 19, 12, true)
	txtc(x + w * 0.5, y + h * 0.5 - 1.0, label, fs, INK, true)


func draw_camp_card(id, card):
	var x = card.position.x
	var y = card.position.y
	var w = card.size.x
	var h = card.size.y
	var tall = h > w
	var hov = card.has_point(hover)
	var info = null
	for c in CAMP_CARDS:
		if String(c["id"]) == id:
			info = c
	if info == null:
		return
	var lvl = boon_lvl(id)
	var nm = String(info["name"])
	var desc = String(info["desc"])
	var ic = int(info["icon"])
	var lvl_col = Color(0.62, 0.36, 0.16)
	var desc_col = Color(0.30, 0.24, 0.21)
	if hov:
		rr(x - 6.0, y - 6.0, w + 12.0, h + 12.0, 23.0, Color(1.0, 0.82, 0.40, 0.20))
	rr(x, y + 4.0, w, h, 18.0, Color(0.0, 0.0, 0.0, 0.25))
	rrb(x, y, w, h, 18.0, Color(1.0, 0.978, 0.91), GOLD if hov else INK, 4.0 if hov else 3.5)
	var btn_label = "ВЗЯТЬ"
	if lvl > 0:
		btn_label = "ВЗЯТЬ ЕЩЁ" if tall else "ЕЩЁ"
	if tall:
		draw_card_icon(ic, Vector2(x + w * 0.5, y + 86.0), 42.0)
		var nfs = fit_sz(nm, w - 30.0, 24, 12, true)
		txtc(x + w * 0.5, y + 154.0, nm, nfs, INK, true)
		draw_wrapped(x + 24.0, y + 172.0, w - 48.0, desc, 14, desc_col, false, 21.0, 1)
		if lvl > 0:
			txtc(x + w * 0.5, y + 276.0, "Уже взят: ур. " + str(lvl), 13, lvl_col, true)
		var br = Rect2(x + 26.0, y + h - 68.0, w - 52.0, 48.0)
		draw_camp_take_btn(br, btn_label, hov)
	else:
		var cy = y + h * 0.5
		draw_card_icon(ic, Vector2(x + 76.0, cy), 40.0)
		var tx = x + 140.0
		var btn = Rect2(x + w - 172.0, cy - 24.0, 148.0, 48.0)
		var text_w = btn.position.x - 12.0 - tx
		var nfs2 = fit_sz(nm, text_w, 19, 12, true)
		txtl(tx, y + 48.0, nm, nfs2, INK, true)
		draw_wrapped(tx, y + 64.0, text_w, desc, 14, desc_col, false, 19.0)
		if lvl > 0:
			txtl(tx, y + 128.0, "Уже взят: ур. " + str(lvl), 12, lvl_col, false)
		draw_camp_take_btn(btn, btn_label, hov)


# ================= ОБУЧЕНИЕ =================

func draw_tutorial():
	draw_rect(Rect2(0, 0, DW, DH), Color(0.02, 0.015, 0.05, 0.78))
	var p = R["tut_panel"]
	var x = p.position.x
	var y = p.position.y
	var w = p.size.x
	var h = p.size.y
	rr(x, y + 8.0, w, h, 28.0, Color(0.0, 0.0, 0.0, 0.40))
	rrb(x, y, w, h, 28.0, PANEL, INK, 5.0)
	rr(x + 10.0, y + 10.0, w - 20.0, 74.0, 20.0, Color(1.0, 0.86, 0.56, 0.35))
	var fx = x + 52.0
	var fy = y + 72.0
	var sw1 = sin(t * 5.0) * 3.0
	draw_flame_layer(fx, fy, 34.0, 48.0, sw1, FLAME_RED, 10)
	draw_flame_layer(fx, fy, 27.0, 37.0, sin(t * 5.0 + 1.0) * 2.6, FLAME_ORG, 10)
	draw_flame_layer(fx, fy, 18.0, 25.0, sin(t * 5.0 + 2.0) * 2.0, FLAME_YEL, 8)
	draw_flame_layer(fx, fy, 9.0, 14.0, 0.0, FLAME_CORE, 8)
	txtl(x + 86.0, y + 40.0, "ОГОНЁК", 32, INK, true)
	txtl(x + 86.0, y + 66.0, "Страница " + str(tut_page + 1) + " из 2", 14, MUTED, false)
	for i in range(2):
		var on = i == tut_page
		var dp = Vector2(x + w - 34.0 - float(1 - i) * 22.0, y + 40.0)
		draw_circle(dp, 6.5, INK)
		draw_circle(dp, 4.4, EMBER if on else Color(0.80, 0.74, 0.66))
	var top = y + 102.0
	var bx = x + 36.0
	var bw = w - 72.0
	var line_col = Color(0.24, 0.19, 0.17)
	if tut_page == 0:
		txtl(bx, top + 6.0, "Как раздуть костёр", 20, INK, true)
		draw_bullets(bx, top + 28.0, bw, [
			"Тапни по слоту внизу — топливо полетит в костёр. Тапни по небу — то же самое.",
			"Зажми палец на небе — топливо начнёт лететь само, пока палец держишь.",
			"Перетащи предмет из слота и отпусти над огнём — сгорит сразу. Резкий смах шлёт его в полёт, точки покажут, куда он упадёт.",
			"Три попадания подряд собирают серию: следующий бросок даёт +20% искр. Промах сбрасывает серию."
		], FONT_MED, line_col, 24.0, 7.0, EMBER)
	else:
		txtl(bx, top + 6.0, "Привал, звёзды и Солнце", 20, INK, true)
		draw_bullets(bx, top + 28.0, bw, [
			"На каждом новом этапе выбирай дар привала: 8 даров усиливают жар, искры, комбо и меткость до конца забега.",
			"Звёздный гость появляется у костра на несколько секунд — успей коснуться, пока горит его дуга.",
			"Солнце — финальный босс: раздуй огонь до 12 000 и держи 16 000, пока оно не отступит.",
			"На этапе «Инферно» (жар 800) открывается Возрождение: угли и реликвии остаются навсегда."
		], FONT_MED, line_col, 24.0, 7.0, EMBER)
	var tb = R["tut_btn"]
	if tut_page == 0:
		draw_cost_btn(tb, "ДАЛЕЕ", true, -1)
	else:
		draw_cost_btn(tb, "В ОГОНЬ!", true, -1)


# ================= БАННЕР И ТОСТ =================

func draw_banner():
	if banner_t <= 0.0:
		return
	var dur = 3.6
	var a_in = clamp((dur - banner_t) / 0.22, 0.0, 1.0)
	var a_out = clamp(banner_t / 0.45, 0.0, 1.0)
	var a = min(a_in, a_out)
	if a <= 0.0:
		return
	var hd = R["header"]
	var y = hd.end.y + 12.0 - (1.0 - a_in) * 14.0
	var max_w = DW - 48.0
	var title = banner_text
	var sub = banner_sub
	var t_sz = fit_sz(title, max_w - 96.0, 34, 20, true)
	var s_sz = fit_sz(sub, max_w - 80.0, 16, 11, false)
	var tw_ = max(tw(title, t_sz, true), tw(sub, s_sz, false)) + 110.0
	var w = min(max_w, max(360.0, tw_))
	var h = 88.0 if sub != "" else 60.0
	var x = (DW - w) * 0.5
	rr(x, y + 5.0, w, h, 22.0, Color(0.0, 0.0, 0.0, 0.35 * a))
	rrb(x, y, w, h, 22.0, Color(0.08, 0.055, 0.12, 0.94 * a), Color(1.0, 0.80, 0.32, 0.95 * a), 3.0)
	rr(x + 8.0, y + 6.0, w - 16.0, h * 0.36, 14.0, Color(1.0, 0.82, 0.45, 0.10 * a))
	draw_spark(x + 30.0, y + h * 0.5, 11.0, Color(GOLD.r, GOLD.g, GOLD.b, a))
	draw_spark(x + w - 30.0, y + h * 0.5, 11.0, Color(GOLD.r, GOLD.g, GOLD.b, a))
	if sub != "":
		txtc(DW * 0.5, y + 31.0, title, t_sz, Color(1.0, 0.86, 0.42, a), true, 2)
		txtc(DW * 0.5, y + 62.0, sub, s_sz, Color(1.0, 0.94, 0.84, 0.92 * a), false)
	else:
		txtc(DW * 0.5, y + h * 0.5, title, t_sz, Color(1.0, 0.86, 0.42, a), true, 2)


func draw_toast():
	if toast_t <= 0.0 or toast_text == "":
		return
	var dur = 2.8
	var a_in = clamp((dur - toast_t) / 0.15, 0.0, 1.0)
	var a_out = clamp(toast_t / 0.45, 0.0, 1.0)
	var a = min(a_in, a_out)
	if a <= 0.0:
		return
	var bar = R["slots_bar"]
	var max_w = DW - 40.0
	var fs = fit_sz(toast_text, max_w - 56.0, 17, 12, false)
	var w = min(max_w, tw(toast_text, fs, false) + 52.0)
	var h = 42.0
	var x = (DW - w) * 0.5
	var y = bar.position.y - h - 12.0 - (1.0 - a_in) * 8.0
	rr(x, y + 3.0, w, h, h * 0.5, Color(0.0, 0.0, 0.0, 0.28 * a))
	rrb(x, y, w, h, h * 0.5, Color(0.06, 0.045, 0.10, 0.92 * a), Color(1.0, 0.80, 0.32, 0.70 * a), 2.5)
	txtc(DW * 0.5, y + h * 0.5, toast_text, fs, Color(1.0, 0.95, 0.86, a), false)

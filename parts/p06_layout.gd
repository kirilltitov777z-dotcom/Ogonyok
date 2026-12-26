# ---------------- раскладка ----------------

func _resized():
	vp = get_viewport().size
	if vp.x >= vp.y:
		DW = DESIGN_L.x
		DH = DESIGN_L.y
	else:
		DW = DESIGN_P.x
		DH = DESIGN_P.y
	ui_scale = max(0.001, min(vp.x / DW, vp.y / DH))
	off = (vp - Vector2(DW, DH) * ui_scale) * 0.5
	compute_layout()


func center(r):
	return r.position + r.size * 0.5


func compute_layout():
	R = {}
	var portrait = DW < DH
	portrait_mode = portrait
	var i = 0
	var col = 0
	var row = 0

	if not portrait:
		# ---------- альбомная раскладка 1280x720 ----------
		R["header"] = Rect2(0, 0, DW, 72)
		R["sound"] = Rect2(DW - 62.0, 14.0, 48.0, 44.0)
		R["sparks_chip"] = Rect2(16.0, 12.0, 196.0, 48.0)
		R["ember_chip"] = Rect2(220.0, 12.0, 92.0, 48.0)
		R["btn_reb"] = Rect2(DW - 62.0 - 12.0 - 172.0, 13.0, 172.0, 46.0)
		R["btn_up"] = Rect2(R["btn_reb"].position.x - 10.0 - 172.0, 13.0, 172.0, 46.0)
		R["phase_bar"] = Rect2(326.0, 12.0, R["btn_up"].position.x - 14.0 - 326.0, 48.0)

		R["ground_y"] = 588.0
		R["fire_base"] = Vector2(DW * 0.5, R["ground_y"] - 6.0)
		R["fire_pos"] = R["fire_base"] + Vector2(0.0, -58.0)
		var fx = R["fire_base"].x
		var fy = R["ground_y"] + 2.0
		R["cultists"] = [Vector2(fx - 150.0, fy), Vector2(fx + 150.0, fy), Vector2(fx - 228.0, fy), Vector2(fx + 228.0, fy)]
		R["moon"] = Vector2(DW * 0.84, 124.0)
		R["sun"] = Vector2(DW * 0.80, 148.0)

		var sw = 116.0
		var gap = 8.0
		var pad = 9.0
		var bw = float(MAX_SLOTS) * sw + float(MAX_SLOTS - 1) * gap + pad * 2.0
		var bx = (DW - bw) * 0.5
		var by = DH - 108.0
		R["slots_bar"] = Rect2(bx, by, bw, 100.0)
		R["slots"] = []
		for k in range(MAX_SLOTS):
			R["slots"].append(Rect2(bx + pad + float(k) * (sw + gap), by + pad, sw, 82.0))

		# панель улучшений
		var up = Rect2(56.0, 56.0, 1168.0, 608.0)
		R["panel"] = up
		R["close"] = Rect2(up.end.x - 66.0, up.position.y + 16.0, 50.0, 50.0)
		R["up_cards"] = []
		R["up_btns"] = []
		var mcw = 361.33
		var mch = 236.0
		for k in range(6):
			col = k % 3
			row = int(k / 3)
			var cr = Rect2(84.0 + float(col) * (mcw + 14.0), 152.0 + float(row) * (mch + 14.0), mcw, mch)
			R["up_cards"].append(cr)
			R["up_btns"].append(Rect2(cr.position.x + 14.0, cr.end.y - 56.0, cr.size.x - 28.0, 44.0))

		# панель возрождения
		var rb = Rect2(64.0, 48.0, 1152.0, 624.0)
		R["reb_panel"] = rb
		R["reb_close"] = Rect2(rb.end.x - 66.0, rb.position.y + 16.0, 50.0, 50.0)
		R["reb_chip"] = Rect2(R["reb_close"].position.x - 16.0 - 150.0, rb.position.y + 18.0, 150.0, 46.0)
		R["rebirth_btn"] = Rect2(rb.end.x - 40.0 - 372.0, rb.position.y + 86.0, 372.0, 64.0)
		R["reb_cards"] = []
		R["reb_btns"] = []
		var rcw = 541.0
		var rch = 132.0
		for k in range(RELICS.size()):
			col = k % 2
			row = int(k / 2)
			var rc = Rect2(92.0 + float(col) * (rcw + 14.0), rb.position.y + 178.0 + float(row) * (rch + 10.0), rcw, rch)
			R["reb_cards"].append(rc)
			R["reb_btns"].append(Rect2(rc.end.x - 160.0, rc.position.y + rch * 0.5 - 24.0, 146.0, 48.0))

		# привал: три карточки даров
		var cp = Rect2(110.0, 64.0, 1060.0, 592.0)
		R["camp_panel"] = cp
		R["camp_cards"] = []
		var ccw = (1060.0 - 72.0 - 48.0) / 3.0
		for k in range(3):
			R["camp_cards"].append(Rect2(146.0 + float(k) * (ccw + 24.0), 206.0, ccw, 416.0))

		# обучение
		var tp = Rect2(DW * 0.5 - 320.0, DH * 0.5 - 252.0, 640.0, 504.0)
		R["tut_panel"] = tp
		R["tut_btn"] = Rect2(DW * 0.5 - 140.0, tp.end.y - 86.0, 280.0, 58.0)
	else:
		# ---------- портретная раскладка 720x1280 ----------
		R["header"] = Rect2(0, 0, DW, 172)
		R["sound"] = Rect2(DW - 62.0, 14.0, 48.0, 46.0)
		R["sparks_chip"] = Rect2(14.0, 12.0, 252.0, 50.0)
		R["ember_chip"] = Rect2(276.0, 12.0, 116.0, 50.0)
		R["phase_bar"] = Rect2(14.0, 70.0, DW - 28.0, 46.0)
		R["btn_up"] = Rect2(14.0, 122.0, (DW - 28.0 - 10.0) * 0.5, 44.0)
		R["btn_reb"] = Rect2(R["btn_up"].end.x + 10.0, 122.0, (DW - 28.0 - 10.0) * 0.5, 44.0)

		R["ground_y"] = 884.0
		R["fire_base"] = Vector2(DW * 0.5, R["ground_y"] - 6.0)
		R["fire_pos"] = R["fire_base"] + Vector2(0.0, -62.0)
		var fx2 = R["fire_base"].x
		var fy2 = R["ground_y"] + 2.0
		R["cultists"] = [Vector2(fx2 - 112.0, fy2), Vector2(fx2 + 112.0, fy2), Vector2(fx2 - 172.0, fy2), Vector2(fx2 + 172.0, fy2)]
		R["moon"] = Vector2(DW * 0.80, 274.0)
		R["sun"] = Vector2(DW * 0.76, 310.0)

		var sw2 = 216.0
		var gap2 = 8.0
		var pad2 = 12.0
		var bw2 = 3.0 * sw2 + 2.0 * gap2 + pad2 * 2.0
		var bx2 = (DW - bw2) * 0.5
		var by2 = DH - 14.0 - (2.0 * 144.0 + gap2 + pad2 * 2.0)
		R["slots_bar"] = Rect2(bx2, by2, bw2, 2.0 * 144.0 + gap2 + pad2 * 2.0)
		R["slots"] = []
		for k in range(MAX_SLOTS):
			col = k % 3
			row = int(k / 3)
			R["slots"].append(Rect2(bx2 + pad2 + float(col) * (sw2 + gap2), by2 + pad2 + float(row) * (144.0 + gap2), sw2, 144.0))

		# панель улучшений
		var up2 = Rect2(12.0, 146.0, 696.0, 980.0)
		R["panel"] = up2
		R["close"] = Rect2(up2.end.x - 62.0, up2.position.y + 14.0, 48.0, 48.0)
		R["up_cards"] = []
		R["up_btns"] = []
		var pcw = 327.0
		var pch = 286.0
		for k in range(6):
			col = k % 2
			row = int(k / 2)
			var cr2 = Rect2(28.0 + float(col) * (pcw + 10.0), 228.0 + float(row) * (pch + 10.0), pcw, pch)
			R["up_cards"].append(cr2)
			R["up_btns"].append(Rect2(cr2.position.x + 14.0, cr2.end.y - 60.0, cr2.size.x - 28.0, 46.0))

		# панель возрождения
		var rb2 = Rect2(12.0, 112.0, 696.0, 1056.0)
		R["reb_panel"] = rb2
		R["reb_close"] = Rect2(rb2.end.x - 62.0, rb2.position.y + 14.0, 48.0, 48.0)
		R["reb_chip"] = Rect2(rb2.end.x - 62.0 - 12.0 - 150.0, rb2.position.y + 16.0, 150.0, 44.0)
		R["rebirth_btn"] = Rect2(rb2.position.x + 28.0, rb2.position.y + 160.0, 640.0, 58.0)
		R["reb_cards"] = []
		R["reb_btns"] = []
		var prcw = 648.0
		var prch = 152.0
		for k in range(RELICS.size()):
			var rc2 = Rect2(36.0, rb2.position.y + 232.0 + float(k) * (prch + 8.0), prcw, prch)
			R["reb_cards"].append(rc2)
			R["reb_btns"].append(Rect2(rc2.position.x + 14.0, rc2.end.y - 56.0, rc2.size.x - 28.0, 44.0))

		# привал: три карточки даров
		var cp2 = Rect2(24.0, 216.0, 672.0, 704.0)
		R["camp_panel"] = cp2
		R["camp_cards"] = []
		for k in range(3):
			R["camp_cards"].append(Rect2(52.0, 324.0 + float(k) * 194.0, 616.0, 180.0))

		# обучение
		var tp2 = Rect2(24.0, 280.0, 672.0, 560.0)
		R["tut_panel"] = tp2
		R["tut_btn"] = Rect2(DW * 0.5 - 150.0, tp2.end.y - 88.0, 300.0, 60.0)

	# ---------- лаунчер «ОЧАГ» и мини-игра «Светлячки» ----------
	if not portrait:
		R["hub_sound"] = Rect2(DW - 72.0, 14.0, 52.0, 48.0)
		R["hub_fire"] = Rect2(200.0, 130.0, 420.0, 470.0)
		R["hub_flies"] = Rect2(660.0, 130.0, 420.0, 470.0)
		R["flies_ground"] = 604.0
		R["flies_field"] = Rect2(44.0, 104.0, DW - 88.0, 486.0)
		R["flies_back"] = Rect2(16.0, 14.0, 132.0, 48.0)
		R["flies_score_chip"] = Rect2(DW - 16.0 - 214.0, 14.0, 214.0, 48.0)
		R["flies_timer"] = Rect2(DW * 0.5 - 190.0, 24.0, 380.0, 28.0)
		R["flies_combo"] = Rect2(DW * 0.5 - 110.0, 62.0, 220.0, 36.0)
		var fp_ = Rect2(DW * 0.5 - 270.0, 120.0, 540.0, 480.0)
		R["flies_panel"] = fp_
		R["flies_again"] = Rect2(fp_.position.x + 70.0, fp_.end.y - 142.0, 400.0, 56.0)
		R["flies_hub"] = Rect2(fp_.position.x + 120.0, fp_.end.y - 74.0, 300.0, 48.0)
	else:
		R["hub_sound"] = Rect2(DW - 70.0, 26.0, 52.0, 48.0)
		R["hub_fire"] = Rect2(46.0, 200.0, 628.0, 440.0)
		R["hub_flies"] = Rect2(46.0, 664.0, 628.0, 440.0)
		R["flies_ground"] = 1142.0
		R["flies_field"] = Rect2(36.0, 162.0, DW - 72.0, 950.0)
		R["flies_back"] = Rect2(14.0, 16.0, 132.0, 48.0)
		R["flies_score_chip"] = Rect2(DW - 14.0 - 220.0, 16.0, 220.0, 48.0)
		R["flies_timer"] = Rect2(24.0, 82.0, DW - 48.0, 28.0)
		R["flies_combo"] = Rect2(DW * 0.5 - 110.0, 118.0, 220.0, 36.0)
		var fp2_ = Rect2(60.0, 380.0, 600.0, 520.0)
		R["flies_panel"] = fp2_
		R["flies_again"] = Rect2(fp2_.position.x + 50.0, fp2_.end.y - 152.0, 500.0, 58.0)
		R["flies_hub"] = Rect2(fp2_.position.x + 100.0, fp2_.end.y - 80.0, 400.0, 48.0)

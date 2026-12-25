# ---------------- иконки топлива, улучшений, реликвий ----------------

func draw_item_shape(item_id, cpos, rot=0.0, sc=1.0):
	tf(cpos, rot, Vector2(sc, sc))
	var ink = Color(0.09, 0.07, 0.10)
	if item_id == 0:
		# хворост
		var c1 = Color(0.60, 0.40, 0.22)
		var c2 = Color(0.78, 0.56, 0.32)
		draw_line(Vector2(-24, 16), Vector2(22, -14), ink, 11.0, true)
		draw_line(Vector2(-24, 16), Vector2(22, -14), c1, 7.0, true)
		draw_line(Vector2(-22, -12), Vector2(24, 14), ink, 11.0, true)
		draw_line(Vector2(-22, -12), Vector2(24, 14), c2, 7.0, true)
		draw_line(Vector2(-26, -2), Vector2(26, 2), ink, 10.0, true)
		draw_line(Vector2(-26, -2), Vector2(26, 2), c1, 6.0, true)
		draw_circle(Vector2(0, 1), 8.0, ink)
		draw_circle(Vector2(0, 1), 5.0, GOLD)
	elif item_id == 1:
		# бумага
		var sheet = PoolVector2Array([Vector2(-18, -24), Vector2(12, -24), Vector2(22, -14), Vector2(22, 24), Vector2(-18, 24)])
		draw_colored_polygon(sheet, CREAM)
		var outline = PoolVector2Array([Vector2(-18, -24), Vector2(12, -24), Vector2(22, -14), Vector2(22, 24), Vector2(-18, 24), Vector2(-18, -24)])
		draw_polyline(outline, ink, 4.0, true)
		draw_colored_polygon(PoolVector2Array([Vector2(12, -24), Vector2(12, -14), Vector2(22, -14)]), PANEL2)
		draw_line(Vector2(12, -24), Vector2(12, -14), ink, 2.5, true)
		draw_line(Vector2(12, -14), Vector2(22, -14), ink, 2.5, true)
		draw_line(Vector2(-10, -4), Vector2(12, -4), MUTED, 3.0, true)
		draw_line(Vector2(-10, 4), Vector2(14, 4), MUTED, 3.0, true)
		draw_line(Vector2(-10, 12), Vector2(6, 12), MUTED, 3.0, true)
	elif item_id == 2:
		# полено
		rr(-26, -13, 52, 26, 11, ink)
		rr(-24, -11, 48, 22, 9, Color(0.55, 0.34, 0.20))
		rr(-18, -8, 34, 5, 2, Color(0.70, 0.47, 0.28))
		draw_circle(Vector2(22, 0), 11.5, ink)
		draw_circle(Vector2(22, 0), 8.5, Color(0.86, 0.68, 0.44))
		draw_circle(Vector2(22, 0), 4.0, Color(0.66, 0.46, 0.26))
	elif item_id == 3:
		# уголь
		draw_colored_polygon(PoolVector2Array([Vector2(-24, 10), Vector2(-16, -12), Vector2(-4, -18), Vector2(4, -4), Vector2(-6, 14)]), ink)
		draw_colored_polygon(PoolVector2Array([Vector2(-21, 8), Vector2(-14, -10), Vector2(-5, -15), Vector2(1, -4), Vector2(-7, 11)]), Color(0.22, 0.21, 0.26))
		draw_colored_polygon(PoolVector2Array([Vector2(-2, 14), Vector2(4, -8), Vector2(16, -14), Vector2(24, 2), Vector2(16, 16)]), ink)
		draw_colored_polygon(PoolVector2Array([Vector2(1, 12), Vector2(6, -6), Vector2(15, -11), Vector2(21, 2), Vector2(15, 13)]), Color(0.27, 0.25, 0.30))
		draw_circle(Vector2(-10, 0), 3.0, EMBER)
		draw_circle(Vector2(11, 2), 3.4, EMBER)
		draw_line(Vector2(-10, 0), Vector2(-3, 5), EMBER, 2.5, true)
		draw_line(Vector2(11, 2), Vector2(6, -4), EMBER, 2.5, true)
	elif item_id == 4:
		# масло
		draw_line(Vector2(14, -10), Vector2(27, -23), ink, 10.0, true)
		draw_line(Vector2(14, -10), Vector2(27, -23), Color(0.88, 0.60, 0.18), 5.0, true)
		draw_arc(Vector2(-8, -16), 10.0, PI, TAU, 10, ink, 6.0, true)
		rr(-20, -16, 38, 38, 7, ink)
		rr(-17, -13, 32, 32, 5, Color(0.88, 0.60, 0.18))
		rr(-17, -13, 32, 9, 4, Color(1.0, 0.82, 0.40))
		rr(-7, -23, 12, 9, 3, ink)
		draw_circle(Vector2(-1, 5), 7.5, ink)
		draw_colored_polygon(PoolVector2Array([Vector2(-1, -8), Vector2(5, 2), Vector2(-1, 2)]), ink)
		draw_circle(Vector2(-1, 5), 4.2, Color(1.0, 0.86, 0.45))
	elif item_id == 5:
		# фейерверк
		draw_line(Vector2(8, -6), Vector2(18, 27), ink, 6.0, true)
		draw_line(Vector2(8, -6), Vector2(18, 27), Color(0.82, 0.66, 0.42), 3.0, true)
		rr(-10, -14, 20, 34, 6, ink)
		rr(-8, -12, 16, 30, 4, Color(0.92, 0.34, 0.38))
		rr(-8, -4, 16, 6, 2, CREAM)
		draw_colored_polygon(PoolVector2Array([Vector2(-8, -12), Vector2(0, -26), Vector2(8, -12)]), ink)
		draw_colored_polygon(PoolVector2Array([Vector2(-5, -12), Vector2(0, -21), Vector2(5, -12)]), GOLD)
		draw_spark(0, -30, 9, GOLD)
	elif item_id == 6:
		# пороховая бочка
		rr(-21, -21, 42, 42, 13, ink)
		rr(-18, -18, 36, 36, 10, Color(0.66, 0.43, 0.22))
		rr(-18, -12, 36, 6, 2, ink)
		rr(-18, 6, 36, 6, 2, ink)
		rr(-14, -16, 6, 32, 3, Color(0.82, 0.58, 0.33, 0.8))
		draw_ember_icon(0, 0, 8, EMBER, FLAME_YEL)
	elif item_id == 7:
		# сухостой
		draw_line(Vector2(0, 26), Vector2(0, -6), ink, 9.0, true)
		draw_line(Vector2(0, 26), Vector2(0, -6), Color(0.45, 0.30, 0.18), 5.0, true)
		draw_line(Vector2(0, 2), Vector2(-16, -10), ink, 7.0, true)
		draw_line(Vector2(0, 2), Vector2(-16, -10), Color(0.45, 0.30, 0.18), 3.5, true)
		draw_line(Vector2(0, 8), Vector2(16, -4), ink, 7.0, true)
		draw_line(Vector2(0, 8), Vector2(16, -4), Color(0.45, 0.30, 0.18), 3.5, true)
		draw_colored_polygon(PoolVector2Array([Vector2(-24, -6), Vector2(-16, -26), Vector2(-8, -6)]), Color(0.24, 0.46, 0.30))
		draw_colored_polygon(PoolVector2Array([Vector2(8, 0), Vector2(16, -24), Vector2(24, 0)]), Color(0.24, 0.46, 0.30))
		draw_colored_polygon(PoolVector2Array([Vector2(-10, -16), Vector2(0, -34), Vector2(10, -16)]), Color(0.20, 0.40, 0.26))
	elif item_id == 8:
		# комета
		draw_colored_polygon(PoolVector2Array([Vector2(-4, -8), Vector2(26, 20), Vector2(12, 26), Vector2(-14, 4)]), Color(0.65, 0.85, 1.0, 0.85))
		draw_colored_polygon(PoolVector2Array([Vector2(-6, -6), Vector2(20, 14), Vector2(10, 18), Vector2(-12, 2)]), Color(1.0, 0.92, 0.62, 0.9))
		draw_circle(Vector2(-12, -12), 17.0, Color(0.65, 0.85, 1.0, 0.30))
		draw_circle(Vector2(-12, -12), 12.5, ink)
		draw_circle(Vector2(-12, -12), 10.0, FLAME_CORE)
		draw_spark(-12, -12, 8, GOLD)
	elif item_id == 9:
		# торф: спрессованные бурые брикеты с мхом и тлеющими искрами
		draw_colored_polygon(PoolVector2Array([Vector2(-26, 4), Vector2(-20, -10), Vector2(2, -14), Vector2(14, -6), Vector2(8, 12), Vector2(-14, 16)]), ink)
		draw_colored_polygon(PoolVector2Array([Vector2(-22, 3), Vector2(-17, -7), Vector2(0, -10), Vector2(10, -5), Vector2(5, 9), Vector2(-12, 12)]), Color(0.40, 0.29, 0.19))
		draw_line(Vector2(-16, -4), Vector2(4, -6), Color(0.54, 0.40, 0.26), 3.0, true)
		draw_line(Vector2(-12, 6), Vector2(6, 3), Color(0.30, 0.21, 0.14), 2.5, true)
		draw_colored_polygon(PoolVector2Array([Vector2(2, 16), Vector2(4, 0), Vector2(20, -8), Vector2(28, 2), Vector2(22, 16)]), ink)
		draw_colored_polygon(PoolVector2Array([Vector2(5, 13), Vector2(7, 2), Vector2(19, -5), Vector2(25, 2), Vector2(20, 13)]), Color(0.46, 0.33, 0.21))
		draw_line(Vector2(8, 8), Vector2(22, 3), Color(0.60, 0.44, 0.28), 3.0, true)
		draw_circle(Vector2(-16, -5), 3.6, Color(0.34, 0.50, 0.28))
		draw_circle(Vector2(-10, -9), 2.8, Color(0.42, 0.58, 0.33))
		draw_circle(Vector2(20, -3), 3.0, Color(0.34, 0.50, 0.28))
		draw_circle(Vector2(-8, 4), 2.6, EMBER)
		draw_circle(Vector2(14, 8), 2.4, FLAME_YEL)
		draw_line(Vector2(-8, 4), Vector2(-3, 1), EMBER, 2.0, true)
		draw_line(Vector2(14, 8), Vector2(18, 5), EMBER, 2.0, true)
	elif item_id == 10:
		# смоляной факел: рукоять, пропитанная смолой голова и многослойное пламя
		draw_line(Vector2(2, 28), Vector2(-2, -2), ink, 10.0, true)
		draw_line(Vector2(2, 28), Vector2(-2, -2), Color(0.50, 0.32, 0.18), 5.5, true)
		rr(-11, -12, 18, 20, 5, ink)
		rr(-8, -10, 12, 16, 4, Color(0.24, 0.17, 0.15))
		draw_line(Vector2(-8, -4), Vector2(4, -6), ink, 3.0, true)
		draw_line(Vector2(-8, 2), Vector2(4, 0), ink, 3.0, true)
		draw_line(Vector2(-5, -8), Vector2(0, 2), Color(0.86, 0.52, 0.16), 2.5, true)
		draw_circle(Vector2(-2, -16), 12.0, Color(1.0, 0.52, 0.14, 0.35))
		draw_flame_layer(-2.0, -12.0, 20.0, 34.0, 2.0, FLAME_RED, 10)
		draw_flame_layer(-2.0, -12.0, 14.0, 26.0, -1.5, FLAME_ORG, 10)
		draw_flame_layer(-2.0, -12.0, 8.0, 17.0, 1.0, FLAME_YEL, 8)
		draw_flame_layer(-2.0, -12.0, 4.5, 10.0, 0.0, FLAME_CORE, 8)
	elif item_id == 11:
		# янтарь: огранённый золотой самоцвет с бликом
		draw_circle(Vector2(0, 2), 27.0, Color(1.0, 0.72, 0.26, 0.20))
		draw_colored_polygon(PoolVector2Array([Vector2(0, -26), Vector2(19, -13), Vector2(23, 6), Vector2(10, 23), Vector2(0, 27), Vector2(-12, 21), Vector2(-23, 5), Vector2(-18, -13)]), ink)
		draw_colored_polygon(PoolVector2Array([Vector2(0, -22), Vector2(16, -11), Vector2(19, 5), Vector2(8, 19), Vector2(0, 22), Vector2(-10, 17), Vector2(-19, 4), Vector2(-15, -11)]), Color(1.0, 0.68, 0.20))
		draw_colored_polygon(PoolVector2Array([Vector2(0, -22), Vector2(16, -11), Vector2(3, -3), Vector2(-15, -11)]), Color(1.0, 0.86, 0.46))
		draw_colored_polygon(PoolVector2Array([Vector2(3, -3), Vector2(19, 5), Vector2(8, 19), Vector2(0, 22)]), Color(0.92, 0.56, 0.14))
		draw_colored_polygon(PoolVector2Array([Vector2(-15, -11), Vector2(3, -3), Vector2(0, 22), Vector2(-19, 4)]), Color(0.98, 0.74, 0.28))
		draw_polyline(PoolVector2Array([Vector2(0, -22), Vector2(3, -3), Vector2(0, 22)]), Color(0.66, 0.40, 0.12, 0.7), 1.8, true)
		draw_polyline(PoolVector2Array([Vector2(-15, -11), Vector2(3, -3), Vector2(19, 5)]), Color(0.66, 0.40, 0.12, 0.6), 1.8, true)
		draw_spark(-3, -8, 9.0, Color(1.0, 1.0, 0.90, 0.92))
		draw_spark(12, 10, 5.5, Color(1.0, 0.96, 0.80, 0.8))
	base_tf()


func draw_card_icon(kind, c, s):
	# Круглая плашка дара привала с символом (8 видов).
	var cols = [
		Color(1.0, 0.74, 0.40),
		Color(1.0, 0.86, 0.46),
		Color(0.92, 0.66, 0.38),
		Color(0.56, 0.82, 0.82),
		Color(0.90, 0.44, 0.38),
		Color(0.66, 0.80, 0.96),
		Color(1.0, 0.90, 0.54),
		Color(0.94, 0.74, 0.30)
	]
	var base = cols[kind % cols.size()]
	draw_circle(c + Vector2(0.0, 2.0), s * 1.10, Color(0.10, 0.07, 0.09, 0.18))
	draw_circle(c, s * 1.12, INK)
	draw_circle(c, s, base)
	draw_circle(c + Vector2(-s * 0.28, -s * 0.30), s * 0.42, Color(1.0, 1.0, 0.94, 0.22))
	var dk = Color(0.16, 0.11, 0.10)
	if kind == 0:
		# пламя и линии ветра
		draw_flame_layer(c.x - s * 0.18, c.y + s * 0.62, s * 0.72, s * 1.05, 0.0, dk, 8)
		draw_flame_layer(c.x - s * 0.18, c.y + s * 0.62, s * 0.48, s * 0.68, 0.0, FLAME_YEL, 8)
		draw_arc(Vector2(c.x + s * 0.48, c.y - s * 0.42), s * 0.26, PI * 0.5, PI * 1.6, 8, dk, s * 0.16, true)
		draw_line(Vector2(c.x + s * 0.26, c.y - s * 0.16), Vector2(c.x + s * 0.92, c.y - s * 0.16), dk, s * 0.15, true)
		draw_line(Vector2(c.x + s * 0.10, c.y + s * 0.06), Vector2(c.x + s * 0.76, c.y + s * 0.06), dk, s * 0.15, true)
	elif kind == 1:
		draw_spark(c.x, c.y, s * 0.92, dk)
		draw_spark(c.x, c.y, s * 0.54, CREAM)
		draw_circle(c + Vector2(s * 0.62, -s * 0.58), s * 0.16, dk)
	elif kind == 2:
		# смоляная капля
		draw_colored_polygon(PoolVector2Array([Vector2(c.x, c.y - s * 0.92), Vector2(c.x + s * 0.56, c.y + s * 0.16), Vector2(c.x - s * 0.56, c.y + s * 0.16)]), dk)
		draw_circle(Vector2(c.x, c.y + s * 0.28), s * 0.60, dk)
		draw_colored_polygon(PoolVector2Array([Vector2(c.x, c.y - s * 0.62), Vector2(c.x + s * 0.36, c.y + s * 0.18), Vector2(c.x - s * 0.36, c.y + s * 0.18)]), Color(1.0, 0.78, 0.42))
		draw_circle(Vector2(c.x, c.y + s * 0.28), s * 0.42, Color(1.0, 0.78, 0.42))
		draw_circle(Vector2(c.x - s * 0.16, c.y + s * 0.16), s * 0.13, CREAM)
	elif kind == 3:
		# двойной шеврон «быстрее»
		for k in range(2):
			var ox = c.x - s * 0.30 + float(k) * s * 0.46
			draw_polyline(PoolVector2Array([Vector2(ox - s * 0.22, c.y - s * 0.44), Vector2(ox + s * 0.20, c.y), Vector2(ox - s * 0.22, c.y + s * 0.44)]), dk, s * 0.26, true)
	elif kind == 4:
		# подковообразный магнит
		draw_arc(Vector2(c.x, c.y), s * 0.54, PI, TAU, 16, dk, s * 0.36, true)
		draw_rect(Rect2(c.x - s * 0.72, c.y, s * 0.36, s * 0.52), dk)
		draw_rect(Rect2(c.x + s * 0.36, c.y, s * 0.36, s * 0.52), dk)
		draw_rect(Rect2(c.x - s * 0.72, c.y + s * 0.44, s * 0.36, s * 0.26), CREAM)
		draw_rect(Rect2(c.x + s * 0.36, c.y + s * 0.44, s * 0.36, s * 0.26), CREAM)
	elif kind == 5:
		# глаз
		draw_colored_polygon(PoolVector2Array([Vector2(c.x - s * 0.92, c.y), Vector2(c.x, c.y - s * 0.58), Vector2(c.x + s * 0.92, c.y), Vector2(c.x, c.y + s * 0.58)]), dk)
		draw_colored_polygon(PoolVector2Array([Vector2(c.x - s * 0.62, c.y), Vector2(c.x, c.y - s * 0.36), Vector2(c.x + s * 0.62, c.y), Vector2(c.x, c.y + s * 0.36)]), CREAM)
		draw_circle(c, s * 0.34, dk)
		draw_circle(c + Vector2(-s * 0.10, -s * 0.10), s * 0.12, CREAM)
	elif kind == 6:
		# молния
		draw_colored_polygon(PoolVector2Array([Vector2(c.x + s * 0.18, c.y - s * 0.92), Vector2(c.x - s * 0.52, c.y + s * 0.10), Vector2(c.x - s * 0.04, c.y + s * 0.10), Vector2(c.x - s * 0.22, c.y + s * 0.92), Vector2(c.x + s * 0.54, c.y - s * 0.14), Vector2(c.x + s * 0.06, c.y - s * 0.14)]), dk)
	elif kind == 7:
		# медовый родник: капля и блёстка
		draw_colored_polygon(PoolVector2Array([Vector2(c.x - s * 0.10, c.y - s * 0.86), Vector2(c.x + s * 0.42, c.y + s * 0.02), Vector2(c.x - s * 0.62, c.y + s * 0.02)]), dk)
		draw_circle(Vector2(c.x - s * 0.10, c.y + s * 0.20), s * 0.52, dk)
		draw_colored_polygon(PoolVector2Array([Vector2(c.x - s * 0.10, c.y - s * 0.54), Vector2(c.x + s * 0.24, c.y + s * 0.04), Vector2(c.x - s * 0.44, c.y + s * 0.04)]), Color(1.0, 0.84, 0.38))
		draw_circle(Vector2(c.x - s * 0.10, c.y + s * 0.20), s * 0.34, Color(1.0, 0.84, 0.38))
		draw_spark(c.x + s * 0.52, c.y - s * 0.52, s * 0.34, CREAM)


func draw_up_icon(idx, c, s):
	# Круглая тёплая плашка + символ
	var cols = [Color(1.0, 0.72, 0.42), Color(1.0, 0.86, 0.46), Color(0.92, 0.70, 0.52), Color(0.56, 0.82, 0.82), Color(0.74, 0.64, 0.95), Color(0.68, 0.88, 0.58)]
	draw_circle(c + Vector2(0, 2), s * 1.12, Color(0.1, 0.07, 0.09, 0.18))
	draw_circle(c, s * 1.12, INK)
	draw_circle(c, s, cols[idx % cols.size()])
	if idx == 0:
		draw_flame_layer(c.x, c.y + s * 0.72, s * 1.15, s * 1.45, 0.0, FLAME_RED, 8)
		draw_flame_layer(c.x, c.y + s * 0.72, s * 0.80, s * 1.05, 0.0, FLAME_YEL, 8)
		draw_flame_layer(c.x, c.y + s * 0.72, s * 0.42, s * 0.62, 0.0, FLAME_CORE, 6)
	elif idx == 1:
		draw_spark(c.x, c.y, s * 0.95, INK)
		draw_spark(c.x, c.y, s * 0.55, CREAM)
		draw_circle(c, s * 0.18, INK)
	elif idx == 2:
		rr(c.x - s * 1.0, c.y - s * 0.30, s * 1.85, s * 0.72, s * 0.28, INK)
		rr(c.x - s * 0.88, c.y - s * 0.18, s * 1.60, s * 0.46, s * 0.2, Color(0.62, 0.40, 0.24))
		draw_circle(Vector2(c.x + s * 0.72, c.y + s * 0.38), s * 0.64, INK)
		draw_circle(Vector2(c.x + s * 0.72, c.y + s * 0.38), s * 0.50, CREAM)
		draw_line(Vector2(c.x + s * 0.72, c.y + s * 0.38), Vector2(c.x + s * 0.72, c.y + s * 0.08), INK, 3.0, true)
		draw_line(Vector2(c.x + s * 0.72, c.y + s * 0.38), Vector2(c.x + s * 0.94, c.y + s * 0.50), INK, 3.0, true)
	elif idx == 3:
		for k in range(3):
			var x0 = c.x - s * 0.85 + float(k) * s * 0.56
			var pts = PoolVector2Array([Vector2(x0, c.y + s * 0.30), Vector2(x0 + s * 0.26, c.y - s * 0.30), Vector2(x0 + s * 0.52, c.y + s * 0.30)])
			draw_polyline(pts, INK, 5.0, true)
	elif idx == 4:
		draw_colored_polygon(PoolVector2Array([Vector2(c.x, c.y - s * 1.02), Vector2(c.x + s * 0.78, c.y + s * 0.98), Vector2(c.x - s * 0.78, c.y + s * 0.98)]), INK)
		draw_circle(Vector2(c.x, c.y - s * 0.30), s * 0.46, INK)
		draw_circle(Vector2(c.x, c.y - s * 0.26), s * 0.30, Color(0.22, 0.16, 0.24))
		draw_circle(Vector2(c.x - s * 0.12, c.y - s * 0.30), s * 0.07, EMBER)
		draw_circle(Vector2(c.x + s * 0.12, c.y - s * 0.30), s * 0.07, EMBER)
		draw_line(Vector2(c.x, c.y - s * 0.62), Vector2(c.x, c.y + s * 0.80), Color(1.0, 0.80, 0.32, 0.6), 2.5, true)
	else:
		draw_circle(c, s * 0.42, INK)
		draw_circle(c, s * 0.30, CREAM)
		for k in range(8):
			var a = float(k) * PI * 0.25
			draw_line(c + Vector2(cos(a), sin(a)) * s * 0.58, c + Vector2(cos(a), sin(a)) * s * 0.92, INK, 4.0, true)


func draw_relic_icon(idx, c, s):
	var cols = [Color(1.0, 0.62, 0.36), Color(1.0, 0.86, 0.44), Color(0.88, 0.72, 0.54), Color(0.58, 0.80, 0.95), Color(0.80, 0.70, 0.96)]
	draw_circle(c + Vector2(0, 2), s * 1.12, Color(0.1, 0.07, 0.09, 0.18))
	draw_circle(c, s * 1.12, INK)
	draw_circle(c, s, cols[idx % cols.size()])
	if idx == 0:
		draw_flame_layer(c.x, c.y + s * 0.72, s * 1.15, s * 1.45, 0.0, FLAME_RED, 8)
		draw_flame_layer(c.x, c.y + s * 0.72, s * 0.80, s * 1.05, 0.0, FLAME_YEL, 8)
		draw_flame_layer(c.x, c.y + s * 0.72, s * 0.42, s * 0.62, 0.0, FLAME_CORE, 6)
	elif idx == 1:
		draw_spark(c.x, c.y, s * 0.95, INK)
		draw_spark(c.x, c.y, s * 0.55, CREAM)
	elif idx == 2:
		draw_colored_polygon(PoolVector2Array([Vector2(c.x - s * 1.0, c.y - s * 0.05), Vector2(c.x, c.y - s * 0.95), Vector2(c.x + s * 1.0, c.y - s * 0.05)]), INK)
		rr(c.x - s * 0.70, c.y - s * 0.10, s * 1.40, s * 1.05, s * 0.10, INK)
		rr(c.x - s * 0.18, c.y + s * 0.28, s * 0.36, s * 0.67, s * 0.16, cols[idx])
		draw_circle(Vector2(c.x, c.y - s * 0.22), s * 0.24, cols[idx])
	elif idx == 3:
		draw_circle(Vector2(c.x, c.y + s * 0.25), s * 0.62, INK)
		draw_colored_polygon(PoolVector2Array([Vector2(c.x, c.y - s * 0.98), Vector2(c.x + s * 0.58, c.y + s * 0.10), Vector2(c.x - s * 0.58, c.y + s * 0.10)]), INK)
		draw_circle(Vector2(c.x, c.y + s * 0.25), s * 0.46, INK)
		draw_colored_polygon(PoolVector2Array([Vector2(c.x, c.y - s * 0.72), Vector2(c.x + s * 0.42, c.y + s * 0.14), Vector2(c.x - s * 0.42, c.y + s * 0.14)]), cols[idx])
		draw_circle(Vector2(c.x, c.y + s * 0.25), s * 0.34, cols[idx])
		draw_circle(Vector2(c.x - s * 0.2, c.y + s * 0.1), s * 0.12, CREAM)
	else:
		draw_flame_layer(c.x - s * 0.2, c.y + s * 0.72, s * 0.9, s * 1.15, 0.0, FLAME_RED, 8)
		draw_flame_layer(c.x - s * 0.2, c.y + s * 0.72, s * 0.6, s * 0.8, 0.0, FLAME_YEL, 8)
		draw_line(Vector2(c.x + s * 0.55, c.y - s * 0.55), Vector2(c.x + s * 0.55, c.y + s * 0.15), INK, 5.0, true)
		draw_line(Vector2(c.x + s * 0.20, c.y - s * 0.20), Vector2(c.x + s * 0.90, c.y - s * 0.20), INK, 5.0, true)


func draw_lock(c, s, col):
	draw_arc(c + Vector2(0, -s * 0.25), s * 0.48, PI, TAU, 10, col, s * 0.22, true)
	rr(c.x - s * 0.75, c.y - s * 0.20, s * 1.5, s * 1.15, s * 0.22, col)
	draw_circle(c + Vector2(0, s * 0.32), s * 0.16, INK)

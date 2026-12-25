# ---------------- шрифты, текст, примитивы ----------------

func fsnap(sz):
	# Любой запрошенный размер притягивается к одному из трёх: 14 / 19 / 28.
	if sz >= 24.0:
		return FONT_BIG
	if sz >= 17.0:
		return FONT_MED
	return FONT_SMALL


func F(sz, title=false, outline=0):
	var fs = fsnap(sz)
	var key = ("T" if title else "B") + "_" + str(fs) + "_" + str(int(outline))
	if font_cache.has(key):
		return font_cache[key]
	if not has_font:
		return null
	var data = fdata_title if title else fdata_body
	if data == null:
		return null
	var f = DynamicFont.new()
	f.font_data = data
	f.size = fs
	f.use_filter = true
	if outline > 0:
		f.outline_size = int(outline)
		f.outline_color = INK
	font_cache[key] = f
	return f


func tw(s, sz, title=false, outline=0):
	var f = F(sz, title, outline)
	if f == null:
		return 0.0
	return f.get_string_size(s).x


func txt(x, y, s, sz, col, align=0, title=false, outline=0):
	var f = F(sz, title, outline)
	if f == null:
		return
	var w = f.get_string_size(s).x
	var px = x
	if align == 1:
		px -= w * 0.5
	elif align == 2:
		px -= w
	draw_string(f, Vector2(px, y), s, col)


func txtc(cx, cy, s, sz, col, title=false, outline=0):
	var f = F(sz, title, outline)
	if f == null:
		return
	var w = f.get_string_size(s).x
	var by = cy + (f.get_ascent() - f.get_descent()) * 0.5
	draw_string(f, Vector2(cx - w * 0.5, by), s, col)


func txtl(x, cy, s, sz, col, title=false, outline=0):
	var f = F(sz, title, outline)
	if f == null:
		return
	var by = cy + (f.get_ascent() - f.get_descent()) * 0.5
	draw_string(f, Vector2(x, by), s, col)


func txtr(xr, cy, s, sz, col, title=false, outline=0):
	var f = F(sz, title, outline)
	if f == null:
		return
	var w = f.get_string_size(s).x
	var by = cy + (f.get_ascent() - f.get_descent()) * 0.5
	draw_string(f, Vector2(xr - w, by), s, col)


func fit_sz(s, max_w, start_sz, min_sz=12, title=true):
	# Подбирает самый крупный из трёх размеров, который влезает в max_w.
	var top = fsnap(start_sz)
	for t in [FONT_BIG, FONT_MED, FONT_SMALL]:
		if t <= top and tw(s, t, title) <= max_w:
			return t
	return FONT_SMALL


func wrap_lines(s, max_w, sz, title=false):
	var out = []
	for para in String(s).split("\n", false):
		var words = para.split(" ", false)
		var line = ""
		for w in words:
			var cand = w if line == "" else line + " " + w
			if line != "" and tw(cand, sz, title) > max_w:
				out.append(line)
				line = w
			else:
				line = cand
		if line != "":
			out.append(line)
	return out


func draw_wrapped(x, top_y, max_w, s, sz, col, title=false, line_h=0.0, align=0):
	var lines = wrap_lines(s, max_w, sz, title)
	var lh = line_h if line_h > 0.0 else float(sz) * 1.24
	for i in range(lines.size()):
		var cy = top_y + lh * (float(i) + 0.5)
		if align == 1:
			txtc(x + max_w * 0.5, cy, lines[i], sz, col, title)
		elif align == 2:
			txtr(x + max_w, cy, lines[i], sz, col, title)
		else:
			txtl(x, cy, lines[i], sz, col, title)
	return top_y + lh * float(lines.size())


func fmt_int(v):
	var neg = v < 0
	var s = str(int(abs(v)))
	var out = ""
	while s.length() > 3:
		out = " " + s.substr(s.length() - 3, 3) + out
		s = s.substr(0, s.length() - 3)
	out = s + out
	if neg:
		out = "-" + out
	return out


func fmt_num(n):
	var v = float(n)
	if v >= 1000000000.0:
		return str(stepify(v / 1000000000.0, 0.01)).replace(".", ",") + " млрд"
	if v >= 1000000.0:
		return str(stepify(v / 1000000.0, 0.01)).replace(".", ",") + " млн"
	if v >= 100000.0:
		return str(stepify(v / 1000.0, 0.1)).replace(".", ",") + " тыс"
	return fmt_int(int(floor(v)))


func fmt_signed(n):
	var v = int(round(n))
	if v >= 0:
		return "+" + fmt_int(v)
	return fmt_int(v)


func base_tf():
	draw_set_transform(off, 0.0, Vector2(ui_scale, ui_scale))


func tf(pos, rot=0.0, sc=Vector2(1, 1)):
	draw_set_transform(off + pos * ui_scale, rot, sc * ui_scale)


func growr(r, m):
	return Rect2(r.position.x - m, r.position.y - m, r.size.x + m * 2.0, r.size.y + m * 2.0)


func rr(x, y, w, h, rad, col):
	if w <= 0.0 or h <= 0.0:
		return
	var r = min(rad, min(w, h) * 0.5)
	if r <= 1.5:
		draw_rect(Rect2(x, y, w, h), col)
		return
	var pts = PoolVector2Array()
	var seg = 5
	for c in range(4):
		var cx = x + (r if c >= 2 else w - r)
		var cy = y + (r if c == 0 or c == 3 else h - r)
		var a0 = -PI * 0.5 + float(c) * PI * 0.5
		for i in range(seg + 1):
			var a = a0 + float(i) / float(seg) * PI * 0.5
			pts.push_back(Vector2(cx + cos(a) * r, cy + sin(a) * r))
	draw_colored_polygon(pts, col)


func rrb(x, y, w, h, rad, fill, border, bw=3.0):
	# Скруглённая плашка с обводкой.
	rr(x - bw, y - bw, w + bw * 2.0, h + bw * 2.0, rad + bw, border)
	rr(x, y, w, h, rad, fill)


func diamond(cx, cy, rx, ry, col):
	draw_colored_polygon(PoolVector2Array([
		Vector2(cx, cy - ry), Vector2(cx + rx, cy), Vector2(cx, cy + ry), Vector2(cx - rx, cy)
	]), col)


func star_pts(cx, cy, r_out, r_in, n=5, rot=-PI * 0.5):
	var pts = PoolVector2Array()
	for i in range(n * 2):
		var a = rot + float(i) * PI / float(n)
		var r = r_out if i % 2 == 0 else r_in
		pts.push_back(Vector2(cx + cos(a) * r, cy + sin(a) * r))
	return pts


func draw_spark(cx, cy, r, col):
	# Четырёхлучевая искра-звёздочка.
	draw_colored_polygon(star_pts(cx, cy, r, r * 0.34, 4, -PI * 0.5), col)


func draw_ember_icon(cx, cy, r, col, core=CREAM):
	# Капля-уголёк: ромб с мягким свечением.
	draw_circle(Vector2(cx, cy), r * 1.25, Color(col.r, col.g, col.b, 0.22))
	draw_colored_polygon(PoolVector2Array([
		Vector2(cx, cy - r * 1.15), Vector2(cx + r * 0.78, cy + r * 0.15),
		Vector2(cx, cy + r * 1.05), Vector2(cx - r * 0.78, cy + r * 0.15)
	]), col)
	draw_colored_polygon(PoolVector2Array([
		Vector2(cx, cy - r * 0.55), Vector2(cx + r * 0.34, cy + r * 0.16),
		Vector2(cx, cy + r * 0.55), Vector2(cx - r * 0.34, cy + r * 0.16)
	]), core)


func draw_speaker(cx, cy, s, col, is_muted):
	rr(cx - s * 0.95, cy - s * 0.32, s * 0.55, s * 0.64, 2.0, col)
	draw_colored_polygon(PoolVector2Array([
		Vector2(cx - s * 0.45, cy - s * 0.32), Vector2(cx - s * 0.05, cy - s * 0.85),
		Vector2(cx - s * 0.05, cy + s * 0.85), Vector2(cx - s * 0.45, cy + s * 0.32)
	]), col)
	if is_muted:
		draw_line(Vector2(cx + s * 0.22, cy - s * 0.5), Vector2(cx + s * 0.92, cy + s * 0.5), RED, 3.5, true)
		draw_line(Vector2(cx + s * 0.92, cy - s * 0.5), Vector2(cx + s * 0.22, cy + s * 0.5), RED, 3.5, true)
	else:
		draw_arc(Vector2(cx + s * 0.05, cy), s * 0.55, -PI * 0.28, PI * 0.28, 10, col, 3.0, true)
		draw_arc(Vector2(cx + s * 0.05, cy), s * 0.92, -PI * 0.28, PI * 0.28, 12, col, 3.0, true)


func flame_poly(cx, base_y, w, h, sway, steps=12):
	# Язык пламени: широкий низ, острый верх, лёгкое колыхание.
	var right = []
	var left = []
	for i in range(steps + 1):
		var s = float(i) / float(steps)
		var half = (w * 0.5) * sin(PI * pow(s, 0.62))
		var y = base_y - s * h
		var dx = sway * pow(s, 1.6)
		right.append(Vector2(cx + half + dx, y))
		left.append(Vector2(cx - half + dx, y))
	var pts = PoolVector2Array()
	for p in right:
		pts.push_back(p)
	for i in range(left.size() - 1, -1, -1):
		pts.push_back(left[i])
	return pts


func draw_flame_layer(cx, base_y, w, h, sway, col, steps=12):
	draw_colored_polygon(flame_poly(cx, base_y, w, h, sway, steps), col)

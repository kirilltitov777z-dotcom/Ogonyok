extends Node2D

# ===== ОГОНЁК / OGONYOK (Godot 3.5.2) =====
# v1.0 — инкрементальная игра про костёр: бросай топливо в огонь, копи искры,
# покупай улучшения, переживай дождь, побеждай Солнце и возрождайся из пепла.
# Жанр вдохновлён «My Fire Is Bigger Than Yours», но код, арт, тексты и звук — свои.

const DESIGN_L = Vector2(1280, 720)
const DESIGN_P = Vector2(720, 1280)
const VERSION_TEXT = "v1.1"
const SAVE_TUT_VERSION = 2
const SAVE_FILE = "user://ogonyok.cfg"

# Шрифт Alegreya Sans: три размера на весь интерфейс — мелкий, средний, крупный.
const FONT_SMALL = 14
const FONT_MED = 19
const FONT_BIG = 28
const FONT_BODY = "res://fonts/AlegreyaSans-Regular.ttf"
const FONT_TITLE = "res://fonts/AlegreyaSans-Bold.ttf"

const PHASE_SHORT = ["Костерок", "Костёр", "Пожар", "Инферно", "Шторм", "Солнце"]

const BASE_HEAT = 12.0
const BASE_BURN = 0.032
const SUN_GOAL = 16000.0
const SUN_FALL = 7000.0
const MAX_SLOTS = 6
const GRAV = 1500.0
const RAIN_TIME = 16.0
const CULT_BASE = 3.4
const EMBER_SUN_BONUS = 8
const HEAT_CAP = 999999.0

# удержание пальца на небе — авто-броски
const FEED_DELAY = 0.35
const FEED_INTERVAL = 0.26

# звёздный гость
const STAR_GUEST_LIFE = 7.0
const STAR_GUEST_TAP = 46.0
const STAR_GUEST_REWARD = 40.0

const PHASE_NAMES = ["Костерок", "Костёр", "Пожар", "Инферно", "Огненный шторм", "Солнце"]
const PHASE_LEVELS = [0.0, 40.0, 180.0, 800.0, 3200.0, 12000.0]
const PHASE_REWARD = [0.0, 25.0, 90.0, 350.0, 1200.0, 0.0]

# Палитра
const NIGHT = Color(0.055, 0.045, 0.125)
const SKY_TOP = Color(0.050, 0.042, 0.120)
const SKY_BOT = Color(0.165, 0.100, 0.250)
const SKY_SUN_TOP = Color(0.300, 0.180, 0.220)
const SKY_SUN_BOT = Color(0.780, 0.480, 0.240)
const HILL_FAR = Color(0.110, 0.085, 0.210)
const HILL_NEAR = Color(0.060, 0.045, 0.120)
const GROUND = Color(0.075, 0.050, 0.065)
const GROUND_L = Color(0.125, 0.080, 0.075)
const EMBER = Color(1.0, 0.62, 0.20)
const FLAME_RED = Color(0.95, 0.28, 0.12)
const FLAME_ORG = Color(1.0, 0.52, 0.12)
const FLAME_YEL = Color(1.0, 0.78, 0.26)
const FLAME_CORE = Color(1.0, 0.96, 0.78)
const GOLD = Color(1.0, 0.80, 0.32)
const GOLD_D = Color(0.82, 0.58, 0.20)
const CREAM = Color(1.0, 0.955, 0.86)
const INK = Color(0.10, 0.075, 0.11)
const PANEL = Color(0.965, 0.925, 0.85)
const PANEL2 = Color(0.895, 0.835, 0.735)
const MUTED = Color(0.45, 0.39, 0.37)
const GREEN = Color(0.42, 0.72, 0.42)
const RED = Color(0.88, 0.36, 0.30)
const BLUE = Color(0.45, 0.68, 0.95)
const VIOLET = Color(0.66, 0.50, 0.95)

# Топливо: unlock — минимальный этап забега, на котором открывается предмет.
# 12 видов: последние 6 открытых показываются в слотах.
var ITEMS = [
	{"id": "brush", "name": "Хворост", "heat": 8.0, "sparks": 2.0, "cd": 0.65, "unlock": 0, "shape": 0, "col": Color(0.78, 0.55, 0.30)},
	{"id": "paper", "name": "Бумага", "heat": 5.0, "sparks": 1.0, "cd": 0.45, "unlock": 0, "shape": 1, "col": Color(0.95, 0.92, 0.82)},
	{"id": "log", "name": "Полено", "heat": 20.0, "sparks": 4.0, "cd": 1.25, "unlock": 0, "shape": 2, "col": Color(0.55, 0.34, 0.20)},
	{"id": "coal", "name": "Уголь", "heat": 45.0, "sparks": 10.0, "cd": 1.8, "unlock": 1, "shape": 3, "col": Color(0.20, 0.19, 0.22)},
	{"id": "oil", "name": "Масло", "heat": 95.0, "sparks": 22.0, "cd": 2.4, "unlock": 2, "shape": 4, "col": Color(0.85, 0.58, 0.18)},
	{"id": "firework", "name": "Фейерверк", "heat": 70.0, "sparks": 85.0, "cd": 3.4, "unlock": 2, "shape": 5, "col": Color(0.92, 0.34, 0.38)},
	{"id": "keg", "name": "Порох", "heat": 210.0, "sparks": 48.0, "cd": 4.2, "unlock": 3, "shape": 6, "col": Color(0.65, 0.42, 0.22)},
	{"id": "tree", "name": "Сухостой", "heat": 420.0, "sparks": 95.0, "cd": 5.2, "unlock": 3, "shape": 7, "col": Color(0.22, 0.40, 0.28)},
	{"id": "peat", "name": "Торф", "heat": 780.0, "sparks": 170.0, "cd": 6.4, "unlock": 4, "shape": 9, "col": Color(0.38, 0.28, 0.19)},
	{"id": "comet", "name": "Комета", "heat": 1400.0, "sparks": 300.0, "cd": 8.5, "unlock": 4, "shape": 8, "col": Color(0.65, 0.85, 1.0)},
	{"id": "torch", "name": "Смоляной факел", "heat": 2600.0, "sparks": 520.0, "cd": 10.5, "unlock": 5, "shape": 10, "col": Color(0.95, 0.58, 0.22)},
	{"id": "amber", "name": "Янтарь", "heat": 5200.0, "sparks": 1050.0, "cd": 13.0, "unlock": 5, "shape": 11, "col": Color(1.0, 0.68, 0.20)}
]

# Дары привала: выбираются по одному на каждом новом этапе, действуют до конца забега.
# max: 1 — берётся один раз, 99 — можно копить уровни.
var CAMP_CARDS = [
	{"id": "dry", "name": "Сухой ветер", "desc": "+25% жары от каждого броска", "icon": 0, "max": 99},
	{"id": "birch", "name": "Берёзовые дрова", "desc": "+25% искр от каждого броска", "icon": 1, "max": 99},
	{"id": "resin", "name": "Смоляная кора", "desc": "Огонь прогорает на 12% медленнее", "icon": 2, "max": 99},
	{"id": "sleight", "name": "Ловкие руки", "desc": "Слоты перезаряжаются на 12% быстрее", "icon": 3, "max": 99},
	{"id": "wind", "name": "Попутный ветер", "desc": "Магнит у костра шире на 40%", "icon": 4, "max": 99},
	{"id": "eye", "name": "Верный глаз", "desc": "Автонаведение шире на 10°", "icon": 5, "max": 99},
	{"id": "spark", "name": "Искра в крови", "desc": "Комбо собирается из 2 попаданий", "icon": 6, "max": 1},
	{"id": "dew", "name": "Медвяная роса", "desc": "+30% к пассивному доходу искр", "icon": 7, "max": 99}
]

var UP_KINDS = ["heat", "sparks", "burn", "hands", "cult", "income"]
var UP_NAMES = ["Сухая растопка", "Жаркий уголь", "Медленное прогорание", "Липкие руки", "Культ огня", "Тёплый доход"]
var UP_DESCS = [
	"+15% жары от каждого броска",
	"+15% искр за каждый бросок",
	"−8% скорости прогорания",
	"+7% скорость перезарядки слотов",
	"Культисты сами бросают топливо в костёр",
	"+0.025 искры/сек за единицу жара"
]
var UP_BASE = [12.0, 16.0, 20.0, 28.0, 100.0, 70.0]
var UP_GROW = [1.55, 1.55, 1.60, 1.70, 1.70, 1.55]
var UP_MAX = [12, 12, 10, 8, 8, 10]
var UP_REQ = [0, 0, 0, 0, 1, 1]

var RELICS = [
	{"id": "soul", "name": "Пламя души", "desc": "+30% жары от каждого броска", "max": 10, "costs": [1, 2, 3, 5, 8, 12, 18, 25, 35, 50]},
	{"id": "gold", "name": "Золотая искра", "desc": "+25% искр отовсюду", "max": 10, "costs": [1, 2, 3, 5, 8, 12, 18, 25, 35, 50]},
	{"id": "hearth", "name": "Очаг", "desc": "+10% скорость слотов и −8% прогорание", "max": 6, "costs": [2, 3, 5, 8, 12, 18]},
	{"id": "ash", "name": "Холодный пепел", "desc": "Дождь и Солнце отнимают на 12% меньше жары", "max": 6, "costs": [2, 3, 5, 8, 12, 18]},
	{"id": "legacy", "name": "Наследие", "desc": "+1 уровень «Сухой растопки» и +30 искр на старте", "max": 5, "costs": [3, 5, 8, 12, 18]}
]

# ---- состояние ----
var sparks = 0.0
var sparks_earned_run = 0.0
var sparks_earned_total = 0.0
var heat = BASE_HEAT
var max_heat_run = BASE_HEAT
var max_heat_ever = BASE_HEAT
var phase = 0
var max_phase_run = 0
var embers = 0
var embers_total = 0
var reborn_count = 0
var muted = false
var tut_done = false
var tut_page = 0
var ups = {}
var relics = {}
var slot_cd = {}
var thrown_total = 0
var burns_total = 0
var rains_survived = 0
var suns_beaten = 0
var sun_done = false
var play_time = 0.0
var best_gain = 0

# события
var rain_state = 0          # 0 ясно, 1 тучи, 2 дождь
var rain_t = 0.0
var rain_cd = 32.0
var rain_drops = []
var rain_player = null
var sun_active = false
var sun_cd = 0.0
var sun_k = 0.0
var rain_k = 0.0

# экран
var mode = 0                # 0 игра, 1 улучшения, 2 возрождение, 3 привал
var vp = Vector2(1280, 720)
var DW = 1280.0
var DH = 720.0
var ui_scale = 1.0
var off = Vector2(0, 0)
var portrait_mode = false
var R = {}
var hover = Vector2(-9999, -9999)
var tut_visible = false
var autosave_t = 0.0

# ввод и полёт
var hold = null
var pointer_down = false
var press_pos = Vector2(0, 0)
var drag_vel = Vector2(0, 0)
var last_pointer = Vector2(0, 0)
var last_ms = 0
var flying = []
var particles = []
var floaters = []
var stars = []
var pending_rebirth = false
var toast_text = ""
var toast_t = 0.0
var banner_text = ""
var banner_sub = ""
var banner_t = 0.0
var shake_t = 0.0
var flash_t = 0.0
var flash_col = Color(1, 0.8, 0.4)
var ember_acc = 0.0
var smoke_acc = 0.0
var cult_t = 0.0
var cult_next = 0
var cult_anim = [0.0, 0.0, 0.0, 0.0]
var phase_pulse = 0.0

# звук и шрифты
var t = 0.0
var sfx = {}
var music = null
var font_cache = {}
var has_font = false
var fdata_body = null
var fdata_title = null
var _noise_seed = 123456789

# курсор мыши и тач-индикатор
const CURSOR_SIZE = 32
const CURSOR_HOTSPOT = 16.0
const TOUCH_FADE = 0.15
const TOUCH_RADIUS = 26.0
var cursor_enabled = false
var cursor_state = ""
var cursor_img_spark = null
var cursor_img_grab = null
var cursor_tex_spark = null
var cursor_tex_grab = null
var touch_visible = false
var touch_pos = Vector2(0, 0)
var touch_fade = 0.0

# умный бросок: автонаведение, магнит у костра, отдых предметов, комбо
const AIM_ANGLE_DEG = 25.0
const AIM_MIN_SPEED = 350.0
const AIM_CORRECTION = 0.55
const AIM_MIN_CORRECTION = 0.35
const MAGNET_RADIUS = 60.0
const MAGNET_STRENGTH = 12.0
const MAGNET_MAX_ANGLE_DEG = 60.0
const TRAJ_POINTS = 5
const TRAJ_DT = 0.02
const TRAJ_MAX = 120
const REST_LIFE = 2.4
const PICKUP_RADIUS = 46.0
const COMBO_HITS = 3
const COMBO_MULT = 1.2
var resting = []
var combo = 0
var combo_armed = false
var combo_flash = 0.0

# дары привала, подкормка удержанием, звёздный гость
var boons = {}
var camp_pending = 0
var camp_cards = []
var feed_ok = false
var feed_t = 0.0
var feed_pos = Vector2(0, 0)
var star_guest = null
var star_cd = 28.0
var stars_caught = 0

# лаунчер «ОЧАГ» и мини-игра «Светлячки»
var app_screen = 0          # 0 — лаунчер, 1 — «Огонёк», 2 — «Светлячки»
var flies_state = 0         # 0 — до старта, 1 — идёт раунд, 2 — итоги
var flies_time = 0.0
var flies_score = 0
var flies_combo = 0
var flies_best_combo = 0
var flies_caught = 0
var flies_spawn_t = 0.0
var flies_list = []
var flies_pops = []
var flies_new_best = false
var flies_best = 0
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
# ---------------- экономика и правила ----------------

func phase_for_heat(h):
	var p = 0
	for i in range(PHASE_LEVELS.size()):
		if h >= float(PHASE_LEVELS[i]):
			p = i
	return p


func boon_lvl(id):
	return int(boons.get(id, 0))


func heat_mult():
	return (1.0 + 0.15 * float(ups["heat"])) * (1.0 + 0.30 * float(relic_lvl("soul"))) * (1.0 + 0.25 * float(boon_lvl("dry")))


func spark_mult():
	return (1.0 + 0.15 * float(ups["sparks"])) * (1.0 + 0.25 * float(relic_lvl("gold"))) * (1.0 + 0.25 * float(boon_lvl("birch")))


func burn_mult():
	return max(0.12, (1.0 - 0.08 * float(ups["burn"])) * (1.0 - 0.08 * float(relic_lvl("hearth"))) * pow(0.88, float(boon_lvl("resin"))))


func slot_cd_mult():
	return max(0.25, (1.0 - 0.07 * float(ups["hands"])) * (1.0 - 0.10 * float(relic_lvl("hearth"))) * pow(0.88, float(boon_lvl("sleight"))))


func income_per_sec():
	return 0.025 * float(ups["income"]) * heat * spark_mult() * (1.0 + 0.30 * float(boon_lvl("dew")))


func item_cooldown(id):
	return max(0.18, float(ITEMS[id]["cd"]) * slot_cd_mult())


func relic_lvl(id):
	return int(relics.get(id, 0))


func item_unlocked(i):
	return int(ITEMS[i]["unlock"]) <= max_phase_run


func visible_items():
	var out = []
	for i in range(ITEMS.size()):
		if item_unlocked(i):
			out.append(i)
	if out.size() > MAX_SLOTS:
		out = out.slice(out.size() - MAX_SLOTS, out.size())
	return out


func up_lvl(idx):
	return int(ups[UP_KINDS[idx]])


func up_cost(idx):
	return floor(float(UP_BASE[idx]) * pow(float(UP_GROW[idx]), float(ups[UP_KINDS[idx]])))


func up_maxed(idx):
	return int(ups[UP_KINDS[idx]]) >= int(UP_MAX[idx])


func up_locked(idx):
	return max_phase_run < int(UP_REQ[idx])


func affordable_ups():
	var n = 0
	for i in range(UP_KINDS.size()):
		if not up_locked(i) and not up_maxed(i) and sparks + 0.0001 >= float(up_cost(i)):
			n += 1
	return n


func buy_upgrade(idx):
	var kind = UP_KINDS[idx]
	if up_locked(idx) or up_maxed(idx):
		play("deny")
		return false
	var cost = float(up_cost(idx))
	if sparks + 0.0001 < cost:
		play("deny")
		add_toast("Не хватает искр: нужно " + fmt_int(int(cost)))
		return false
	sparks -= cost
	ups[kind] = int(ups[kind]) + 1
	play("buy")
	if kind == "cult" and int(ups[kind]) == 1:
		add_toast("Культ огня основан! Культисты сами бросают топливо")
	else:
		add_toast(UP_NAMES[idx] + ": ур. " + str(int(ups[kind])))
	save_game()
	return true


func roll_camp_cards():
	var pool = []
	for c in CAMP_CARDS:
		if boon_lvl(String(c["id"])) < int(c["max"]):
			pool.append(String(c["id"]))
	var out = []
	while out.size() < 3 and pool.size() > 0:
		var k = randi() % pool.size()
		out.append(pool[k])
		pool.remove(k)
	return out


func open_camp(ph):
	# Привал: выбираем один из трёх даров; пока панель открыта, игра на паузе.
	camp_cards = roll_camp_cards()
	if camp_cards.size() == 0:
		on_new_phase(ph)
		return
	camp_pending = 1
	mode = 3
	pending_rebirth = false
	hold = null
	pointer_down = false
	feed_ok = false
	feed_t = 0.0
	phase_pulse = 1.0
	compute_layout()
	update()


func pick_camp(slot):
	if mode != 3 or slot < 0 or slot >= camp_cards.size():
		return false
	var id = String(camp_cards[slot])
	var maxl = 1
	var nm = id
	for c in CAMP_CARDS:
		if String(c["id"]) == id:
			maxl = int(c["max"])
			nm = String(c["name"])
	boons[id] = clamp(boon_lvl(id) + 1, 0, maxl)
	camp_pending = 0
	camp_cards = []
	mode = 0
	play("buy")
	add_toast("Дар привала: " + nm + " · ур. " + str(boon_lvl(id)))
	compute_layout()
	on_new_phase(phase)
	save_game()
	update()
	return true


func relic_cost(idx):
	var rel = RELICS[idx]
	var lvl = relic_lvl(rel["id"])
	if lvl >= int(rel["max"]):
		return -1
	return int(rel["costs"][lvl])


func buy_relic(idx):
	var id = String(RELICS[idx]["id"])
	var cost = relic_cost(idx)
	if cost < 0:
		play("deny")
		return false
	if embers < cost:
		play("deny")
		add_toast("Не хватает углей: нужно " + str(cost))
		return false
	embers -= cost
	relics[id] = relic_lvl(id) + 1
	play("relic")
	add_toast(String(RELICS[idx]["name"]) + ": ур. " + str(relic_lvl(id)))
	if id == "legacy" and mode == 2:
		pass
	save_game()
	return true


func embers_gain():
	if max_heat_run < 400.0:
		return 0
	var g = int(floor(pow(max_heat_run / 400.0, 0.65)))
	if sun_done:
		g += EMBER_SUN_BONUS
	return g


func do_rebirth():
	var gain = embers_gain()
	if gain <= 0:
		play("deny")
		return false
	embers += gain
	embers_total += gain
	reborn_count += 1
	if gain > best_gain:
		best_gain = gain
	var leg = relic_lvl("legacy")
	sparks = 30.0 * float(leg)
	sparks_earned_run = 0.0
	heat = BASE_HEAT
	max_heat_run = BASE_HEAT
	for k in UP_KINDS:
		ups[k] = 0
	ups["heat"] = min(int(UP_MAX[0]), leg)
	slot_cd = {}
	for i in range(ITEMS.size()):
		slot_cd[i] = 0.0
	phase = 0
	max_phase_run = 0
	sun_active = false
	sun_done = false
	sun_cd = 0.0
	sun_k = 0.0
	rain_state = 0
	rain_t = 0.0
	rain_cd = 32.0
	rain_k = 0.0
	stop_rain_sound()
	flying = []
	resting = []
	particles = []
	floaters = []
	combo = 0
	combo_armed = false
	combo_flash = 0.0
	boons = {}
	for c in CAMP_CARDS:
		boons[String(c["id"])] = 0
	camp_pending = 0
	camp_cards = []
	star_guest = null
	star_cd = 28.0
	feed_ok = false
	feed_t = 0.0
	hold = null
	pointer_down = false
	cult_t = 0.0
	cult_next = 0
	cult_anim = [0.0, 0.0, 0.0, 0.0]
	ember_acc = 0.0
	smoke_acc = 0.0
	pending_rebirth = false
	mode = 0
	play("rebirth")
	show_banner("ВОЗРОЖДЕНИЕ ИЗ ПЕПЛА", "Получено углей: " + str(gain) + ". Всё начинается с малого костерка.")
	spawn_ember_burst(fire_pos(), 60)
	save_game()
	compute_layout()
	return true


func update_phase():
	var np = phase_for_heat(heat)
	if sun_active or (sun_done and heat >= float(PHASE_LEVELS[5])):
		np = 5
	if np > phase:
		phase = np
		if phase > max_phase_run:
			max_phase_run = phase
			var rew = float(PHASE_REWARD[phase]) * (1.0 + 0.10 * float(ups["sparks"]))
			if rew > 0.0:
				sparks += rew
				sparks_earned_run += rew
				sparks_earned_total += rew
				add_floater("+" + fmt_num(rew) + " искр", fire_pos() + Vector2(0.0, -110.0), GOLD)
			open_camp(phase)
	elif np < phase and not sun_active:
		phase = np


func on_new_phase(p):
	phase_pulse = 1.0
	play("phase")
	if p == 1:
		show_banner("КОСТЁР", "Новое топливо: Уголь")
	elif p == 2:
		show_banner("ПОЖАР", "Новое топливо: Масло и Фейерверк. Скоро придёт дождь!")
	elif p == 3:
		show_banner("ИНФЕРНО", "Новое топливо: Порох и Сухостой. Возрождение открыто!")
	elif p == 4:
		show_banner("ОГНЕННЫЙ ШТОРМ", "Новое топливо: Торф и Комета. Совсем немного до Солнца!")
	elif p == 5:
		show_banner("СОЛНЦЕ", "Новое топливо: Смоляной факел и Янтарь. Держи жар выше 16 000 — и Солнце отступит!")


func tick_sun(delta):
	if sun_active:
		var drain = (0.022 * heat + 70.0) * (1.0 - 0.12 * float(relic_lvl("ash")))
		heat = max(1.0, heat - drain * delta)
		if heat >= SUN_GOAL:
			sun_active = false
			sun_done = true
			suns_beaten += 1
			play("win")
			flash_t = 0.5
			flash_col = Color(1.0, 0.92, 0.6)
			spawn_ember_burst(fire_pos(), 70)
			var rew = 2500.0 * spark_mult()
			sparks += rew
			sparks_earned_run += rew
			sparks_earned_total += rew
			show_banner("СОЛНЦЕ ПОБЕЖДЕНО!", "+" + fmt_num(rew) + " искр. Возродись из пепла: углей будет на " + str(EMBER_SUN_BONUS) + " больше!")
			save_game()
		elif heat < SUN_FALL:
			sun_active = false
			sun_cd = 18.0
			play("deny")
			add_toast("Солнце село... Раздуй огонь до 12 000 — и попробуй снова")
	elif phase == 5 and not sun_done:
		sun_cd = max(0.0, sun_cd - delta)
		if sun_cd <= 0.0 and heat >= float(PHASE_LEVELS[5]):
			sun_active = true
			play("sunrise")
			show_banner("СОЛНЦЕ ВЗОШЛО", "Держи жар выше 16 000 — и оно отступит!")
			save_game()


func tick_rain(delta):
	if rain_state == 0:
		if max_phase_run >= 2 and not sun_active and not sun_done:
			rain_cd -= delta
			if rain_cd <= 0.0:
				rain_state = 1
				rain_t = 2.6
				play("thunder")
				add_toast("Тучи собираются... Скоро дождь!")
	elif rain_state == 1:
		rain_t -= delta
		if rain_t <= 0.0:
			rain_state = 2
			rain_t = RAIN_TIME
			add_toast("Дождь! Бросай топливо чаще — он отнимает жар")
			start_rain_sound()
	else:
		rain_t -= delta
		var drain = (0.015 * heat + 18.0 + 8.0 * float(phase)) * (1.0 - 0.12 * float(relic_lvl("ash")))
		heat = max(1.0, heat - drain * delta)
		if rain_t <= 0.0:
			rain_state = 0
			rain_cd = 26.0 + randf() * 16.0
			rains_survived += 1
			var rew = 40.0 * float(phase + 1) * spark_mult()
			sparks += rew
			sparks_earned_run += rew
			sparks_earned_total += rew
			add_toast("Дождь пережидан! +" + fmt_num(rew) + " искр")
			play("win")
			stop_rain_sound()


func cultist_count():
	var lvl = int(ups["cult"])
	if lvl <= 0 or max_phase_run < 1:
		return 0
	return min(4, 1 + int((lvl - 1) / 2))


func tick_cult(delta):
	var cnt = cultist_count()
	if cnt <= 0:
		return
	cult_t += delta
	var interval = CULT_BASE / (1.0 + 0.22 * float(ups["cult"]))
	var guard = 0
	while cult_t >= interval and guard < 3:
		cult_t -= interval
		guard += 1
		cult_throw()


func cult_throw():
	var cnt = cultist_count()
	if cnt <= 0:
		return
	var ci = cult_next % cnt
	cult_next += 1
	cult_anim[ci] = 0.5
	var vis = visible_items()
	var id = -1
	if vis.size() > 0:
		id = int(vis[randi() % vis.size()])
	var from = cultist_pos(ci)
	var fr = fire_radius_for_heat()
	var target = fire_pos() + Vector2(randf() * 2.0 - 1.0, randf() * 2.0 - 1.0) * fr * 0.35
	launch_item(id, from, target, 1.0, true)
	play("throw", -5.0)


func fire_pos():
	if R.has("fire_pos"):
		return R["fire_pos"]
	return Vector2(DW * 0.5, DH * 0.70)


func fire_base_pos():
	if R.has("fire_base"):
		return R["fire_base"]
	return fire_pos() + Vector2(0.0, 70.0)


func cultist_pos(i):
	if R.has("cultists"):
		var arr = R["cultists"]
		if arr.size() > 0:
			return arr[i % arr.size()]
	return fire_base_pos() + Vector2(-130.0 if i % 2 == 0 else 130.0, 4.0)


func fire_radius_for_heat():
	var r = clamp(heat / 16000.0, 0.0, 1.0)
	return 26.0 + 62.0 * pow(r, 0.42)


func fire_ratio():
	return clamp(heat / 16000.0, 0.0, 1.0)


func burn_radius():
	return fire_radius_for_heat() * 0.9 + 12.0


func magnet_radius():
	return MAGNET_RADIUS * (1.0 + 0.40 * float(boon_lvl("wind")))


func aim_angle():
	return min(45.0, AIM_ANGLE_DEG + 10.0 * float(boon_lvl("eye")))


func combo_need():
	if boon_lvl("spark") > 0:
		return 2
	return COMBO_HITS


func combo_miss():
	combo = 0
	combo_armed = false


func star_pos():
	if star_guest == null:
		return Vector2(-9999.0, -9999.0)
	return Vector2(float(star_guest["x"]), float(star_guest["y"]))


func spawn_star_guest():
	# Звёздный гость садится на землю подальше от костра.
	var gy = float(R.get("ground_y", DH - 140.0))
	var fx = fire_pos().x
	var x = fx + 220.0
	if x > DW - 24.0:
		x = fx - 220.0
	for i in range(12):
		var cx = (0.12 + 0.76 * randf()) * DW
		if abs(cx - fx) > 180.0:
			x = cx
			break
	star_guest = {"x": x, "y": gy - 30.0, "life": STAR_GUEST_LIFE, "rot": 0.0, "fresh": 0.0}
	star_cd = 0.0
	play("relic", -8.0)
	add_toast("Звёздный гость! Успей коснуться — подарит искры")


func tick_star(delta):
	if star_guest != null:
		star_guest["life"] = float(star_guest["life"]) - delta
		star_guest["rot"] = float(star_guest["rot"]) + delta * 1.4
		star_guest["fresh"] = min(1.0, float(star_guest["fresh"]) + delta * 2.5)
		if float(star_guest["life"]) <= 0.0:
			star_guest = null
			star_cd = 26.0 + randf() * 14.0
		return
	if max_phase_run < 1:
		return
	star_cd -= delta
	if star_cd <= 0.0:
		spawn_star_guest()


func apply_burn(h, s, pos, combo_ok=true):
	if combo_ok:
		if combo_armed:
			# заряженное комбо тратится на этот бросок: +20% искр
			s *= COMBO_MULT
			combo = 0
			combo_armed = false
			combo_flash = 1.0
			add_floater("×1,2 искр", pos + Vector2(0.0, -52.0), GOLD)
			spawn_burst(pos, 6, [GOLD, CREAM], 140.0)
		else:
			combo += 1
			if combo >= combo_need():
				combo_armed = true
				combo_flash = 1.0
				add_floater("КОМБО ×1,2!", pos + Vector2(0.0, -52.0), GOLD)
				spawn_burst(pos, 6, [GOLD, CREAM], 140.0)
	heat = min(HEAT_CAP, heat + h)
	if heat > max_heat_run:
		max_heat_run = heat
	if heat > max_heat_ever:
		max_heat_ever = heat
	sparks += s
	sparks_earned_run += s
	sparks_earned_total += s
	burns_total += 1
	add_floater("+" + fmt_num(s) + " " + plural_sparks(int(round(s))), pos + Vector2(0.0, -26.0), GOLD)
	if h >= 40.0:
		add_floater("+" + fmt_num(h) + " жары", pos + Vector2(0.0, 4.0), EMBER)
	spawn_burst(pos, 8 + int(min(18.0, h / 30.0)), [EMBER, GOLD, FLAME_ORG, FLAME_YEL], 150.0 + min(240.0, h * 1.2))
	if h >= 200.0:
		shake_t = max(shake_t, 0.28)
		flash_t = max(flash_t, 0.22)
		flash_col = Color(1.0, 0.72, 0.35)
		spawn_smoke(pos, 5)
	play("burn" + str(randi() % 3))


func burn_fuel(item_idx, pos, mult=1.0, combo_ok=true):
	if item_idx < 0:
		var h = (7.0 + 7.0 * float(phase)) * mult * heat_mult()
		var s = (2.0 + 2.0 * float(phase)) * mult * spark_mult()
		apply_burn(h, s, pos, combo_ok)
		return
	var it = ITEMS[item_idx]
	var h2 = float(it["heat"]) * heat_mult() * mult
	var s2 = float(it["sparks"]) * spark_mult() * mult
	apply_burn(h2, s2, pos, combo_ok)


func launch_item(item_idx, from, target, mult=1.0, cult=false):
	var d = target - from
	var dist = max(40.0, d.length())
	var flight = clamp(dist / 760.0, 0.42, 0.95)
	var v = Vector2(d.x / flight, d.y / flight - 0.5 * GRAV * flight)
	flying.append({
		"item": item_idx, "pos": from, "vel": v,
		"rot": randf() * TAU, "rot_v": (randf() * 2.0 - 1.0) * 8.0,
		"mult": mult, "cult": cult, "life": 0.0, "state": 0, "rest": 0.0,
		"combo": not cult
	})


func launch_aimed(item_idx, from, vel, mult=1.0, cult=false):
	# Запуск с готовой скоростью — для смаха с автонаведением и подхвата с земли.
	flying.append({
		"item": item_idx, "pos": from, "vel": vel,
		"rot": randf() * TAU, "rot_v": (randf() * 2.0 - 1.0) * 9.0,
		"mult": mult, "cult": cult, "life": 0.0, "state": 0, "rest": 0.0,
		"combo": not cult
	})


func throw_from_slot(slot_index):
	var vis = visible_items()
	if slot_index < 0 or slot_index >= vis.size():
		return false
	var id = int(vis[slot_index])
	if float(slot_cd[id]) > 0.0:
		play("deny")
		return false
	var sl = R["slots"][slot_index]
	var from = sl.position + sl.size * 0.5
	var fr = fire_radius_for_heat()
	var target = fire_pos() + Vector2(randf() * 2.0 - 1.0, randf() * 2.0 - 1.0) * fr * 0.35
	slot_cd[id] = item_cooldown(id)
	thrown_total += 1
	launch_item(id, from, target)
	play("throw")
	return true


func auto_throw_from(p):
	if mode != 0 or tut_visible:
		return false
	if p.y < float(R["header"].end.y) - 2.0:
		return false
	var vis = visible_items()
	var ready = []
	for k in range(vis.size()):
		if float(slot_cd[int(vis[k])]) <= 0.0:
			ready.append(int(vis[k]))
	if ready.size() == 0:
		add_toast("Топливо восстанавливается...")
		play("deny")
		return false
	var id = int(ready[randi() % ready.size()])
	slot_cd[id] = item_cooldown(id)
	thrown_total += 1
	var fr = fire_radius_for_heat()
	var from = p
	if from.distance_to(fire_pos()) < fr + 40.0:
		from = fire_base_pos() + Vector2(randf() * 120.0 - 60.0, 92.0)
	from.x = clamp(from.x, 24.0, DW - 24.0)
	from.y = clamp(from.y, float(R["header"].end.y) + 12.0, float(R.get("ground_y", DH - 120.0)) + 24.0)
	var target = fire_pos() + Vector2(randf() * 2.0 - 1.0, randf() * 2.0 - 1.0) * fr * 0.3
	launch_item(id, from, target)
	play("throw")
	return true


func fire_ready() -> bool:
	return app_screen == 1 and mode == 0 and not tut_visible
# ---------------- запуск и звук ----------------

func _ready():
	if OS.get_name() != "Android" and OS.get_name() != "HTML5" and OS.get_name() != "Server":
		OS.set_window_fullscreen(true)
	get_tree().set_auto_accept_quit(false)
	randomize()
	var fl = File.new()
	has_font = fl.file_exists(FONT_BODY) and fl.file_exists(FONT_TITLE)
	if has_font:
		fdata_body = load(FONT_BODY)
		fdata_title = load(FONT_TITLE)
		if fdata_body == null or fdata_title == null:
			has_font = false
	init_state()
	build_cursors()
	build_audio()
	make_stars()
	load_game()
	if sfx.has("bgm"):
		music = AudioStreamPlayer.new()
		music.stream = sfx["bgm"]
		music.volume_db = -18.0
		add_child(music)
		music.play()
		music.stream_paused = muted
	# запуск всегда в лаунчере «ОЧАГ»; обучение откроется при входе в «Огонёк»
	app_screen = 0
	tut_visible = false
	flies_reset()
	_resized()


func init_state():
	ups = {}
	for k in UP_KINDS:
		ups[k] = 0
	relics = {}
	for r in RELICS:
		relics[String(r["id"])] = 0
	slot_cd = {}
	for i in range(ITEMS.size()):
		slot_cd[i] = 0.0
	boons = {}
	for c in CAMP_CARDS:
		boons[String(c["id"])] = 0
	camp_pending = 0
	camp_cards = []
	resting = []
	combo = 0
	combo_armed = false
	combo_flash = 0.0
	star_guest = null
	star_cd = 28.0
	stars_caught = 0
	feed_ok = false
	feed_t = 0.0
	feed_pos = Vector2(0, 0)
	app_screen = 0
	flies_best = 0
	flies_reset()


func make_stars():
	stars = []
	for i in range(54):
		stars.append({"x": randf(), "y": randf() * 0.60, "r": 1.0 + randf() * 2.2, "ph": randf() * TAU, "sp": 0.8 + randf() * 1.8})
	rain_drops = []
	for i in range(90):
		rain_drops.append({"x": randf(), "y": randf(), "len": 16.0 + randf() * 16.0, "sp": 0.75 + randf() * 0.5})


func _rnd():
	_noise_seed = (_noise_seed * 1103515245 + 12345) & 0x7fffffff
	return float(_noise_seed) / 1073741823.5 - 1.0


func _new_buf(samples):
	var buf = []
	buf.resize(samples)
	for i in range(samples):
		buf[i] = 0.0
	return buf


func _add_pluck(buf, sr, f, start_t, dur, amp, bright, wrap):
	var n = buf.size()
	var i0 = int(round(start_t * sr))
	var count = min(int(round(dur * sr)), n)
	if count <= 0:
		return
	var att = max(1, int(round(0.006 * sr)))
	var tau = dur * 0.26
	var d1 = exp(-1.0 / (tau * sr))
	var d2 = exp(-1.0 / (tau * 0.52 * sr))
	var d3 = exp(-1.0 / (tau * 0.30 * sr))
	var e1 = 1.0
	var e2 = 1.0
	var e3 = 1.0
	var w1 = TAU * f / float(sr)
	var w1b = TAU * (f * 1.0032) / float(sr)
	var w2 = TAU * (f * 2.0) / float(sr)
	var w3 = TAU * (f * 3.0) / float(sr)
	var a2 = 0.26 * bright
	var a3 = 0.09 * bright
	var fade_n = max(1, int(round(0.02 * sr)))
	for k in range(count):
		var pos = i0 + k
		if wrap:
			if pos >= n:
				pos -= n
		elif pos >= n:
			break
		var v = sin(w1 * k) * e1 + sin(w1b * k) * e1 * 0.30 + sin(w2 * k) * e2 * a2 + sin(w3 * k) * e3 * a3
		var env = 1.0
		if k < att:
			env = float(k) / float(att)
		if k > count - fade_n:
			env *= float(count - k) / float(fade_n)
		buf[pos] += v * amp * env
		e1 *= d1
		e2 *= d2
		e3 *= d3


func _add_pad(buf, sr, f, start_t, dur, amp, attack, release, wrap):
	var n = buf.size()
	var i0 = int(round(start_t * sr))
	var count = int(round(dur * sr))
	if count <= 0:
		return
	var att = max(1, int(round(attack * sr)))
	var rel = max(1, int(round(release * sr)))
	var w1 = TAU * f / float(sr)
	var w2 = TAU * (f * 1.0028) / float(sr)
	var peak = amp * 0.68
	for k in range(count):
		var pos = i0 + k
		if wrap:
			if pos >= n:
				pos -= n
		elif pos >= n:
			break
		var env = 1.0
		if k < att:
			env = 0.5 - 0.5 * cos(PI * float(k) / float(att))
		elif k > count - rel:
			env = 0.5 - 0.5 * cos(PI * float(count - k) / float(rel))
		buf[pos] += (sin(w1 * k) + sin(w2 * k) * 0.46) * peak * env


func _add_thump(buf, sr, f0, f1, start_t, dur, amp):
	var n = buf.size()
	var i0 = int(round(start_t * sr))
	var count = min(int(round(dur * sr)), n)
	if count <= 0:
		return
	var att = max(1, int(round(0.008 * sr)))
	var phase = 0.0
	var d = exp(-3.4 / float(count))
	var e = 1.0
	var fade_n = max(1, int(round(0.015 * sr)))
	for k in range(count):
		var pos = i0 + k
		if pos >= n:
			break
		var lt = float(k) / float(count)
		var f = f0 * pow(f1 / f0, lt)
		phase += TAU * f / float(sr)
		var env = e
		if k < att:
			env *= sin(0.5 * PI * float(k) / float(att))
		if k > count - fade_n:
			env *= float(count - k) / float(fade_n)
		buf[pos] += (sin(phase) + 0.18 * sin(phase * 2.0)) * amp * env
		e *= d


func _add_noise(buf, sr, start_t, dur, amp, cutoff, shape):
	var n = buf.size()
	var i0 = int(round(start_t * sr))
	var count = min(int(round(dur * sr)), n - i0)
	if count <= 0:
		return
	var coef = clamp(1.0 - exp(-TAU * cutoff / float(sr)), 0.001, 0.99)
	var lp = 0.0
	var att = max(1, int(round(0.004 * sr)))
	for k in range(count):
		lp += (float(_rnd()) - lp) * coef
		var env = 1.0
		if shape == 0:
			var lt = float(k) / float(count)
			env = (1.0 - lt) * (1.0 - lt)
		else:
			var sp = sin(PI * float(k) / float(count))
			env = sp * sp * 0.6 + sp * 0.4
		if k < att:
			env *= float(k) / float(att)
		buf[i0 + k] += lp * amp * env


func _echo(buf, sr, delay_s, gain, wrap):
	var n = buf.size()
	var d = int(round(delay_s * sr))
	if d <= 0 or d >= n:
		return
	if wrap:
		for pass_i in range(2):
			for i in range(n):
				var j = i - d
				if j < 0:
					j += n
				buf[i] += buf[j] * gain
	else:
		for i in range(d, n):
			buf[i] += buf[i - d] * gain


func _to_stream(buf, sr, loop, norm_peak):
	var n = buf.size()
	var gain = 1.0
	if norm_peak > 0.0:
		var peak = 0.0001
		for i in range(n):
			var a = abs(buf[i])
			if a > peak:
				peak = a
		gain = norm_peak / peak
	var data = PoolByteArray()
	data.resize(n * 2)
	for i in range(n):
		var s = clamp(buf[i] * gain, -0.94, 0.94)
		var v = int(s * 30000.0)
		data[i * 2] = v & 255
		data[i * 2 + 1] = (v >> 8) & 255
	var stream = AudioStreamSample.new()
	stream.format = AudioStreamSample.FORMAT_16_BITS
	stream.data = data
	stream.mix_rate = sr
	stream.stereo = false
	if loop:
		stream.loop_mode = AudioStreamSample.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = n
	return stream


func _mk_plucks(seq, total_dur, bright=0.62, echo_gain=0.18):
	var sr = 22050
	var buf = _new_buf(int(round(sr * total_dur)))
	for nt in seq:
		_add_pluck(buf, sr, float(nt[0]), float(nt[1]), float(nt[2]), float(nt[3]), bright, false)
	_echo(buf, sr, 0.085, echo_gain, false)
	return _to_stream(buf, sr, false, 0.0)


func make_bgm():
	# Ночной костёр: тёплый пэд, бас и редкие щипки калимбы. 4 аккорда по кругу.
	var sr = 11025
	var bpm = 66.0
	var beat = 60.0 / bpm
	var chord_dur = beat * 4.0
	var chords = [
		{"bass": 110.00, "pad": [220.00, 261.63, 329.63]},
		{"bass": 87.31, "pad": [174.61, 220.00, 261.63]},
		{"bass": 130.81, "pad": [261.63, 329.63, 392.00]},
		{"bass": 98.00, "pad": [196.00, 246.94, 293.66]}
	]
	var pattern = [0, 2, 1, 2, 0, 1, 2, 1]
	var vel = [0.26, 0.15, 0.20, 0.14, 0.22, 0.16, 0.18, 0.13]
	var total_dur = chord_dur * 4.0
	var size = int(round(sr * total_dur))
	var buf = _new_buf(size)
	var eighth = beat * 0.5
	_noise_seed = 13579
	for ci in range(4):
		var ch = chords[ci]
		var t0 = float(ci) * chord_dur
		_add_pad(buf, sr, float(ch["bass"]), t0, chord_dur + 0.15, 0.24, 0.08, 0.40, true)
		_add_pad(buf, sr, float(ch["bass"]) * 2.0, t0, chord_dur + 0.15, 0.07, 0.14, 0.45, true)
		for pf in ch["pad"]:
			_add_pad(buf, sr, float(pf), t0, chord_dur + 0.35, 0.055, 0.65, 0.85, true)
		var base = float(ch["bass"]) * 2.0
		for st in range(8):
			var nt = base * pow(2.0, [0, 3, 5, 7, 10, 12][int(pattern[st])] / 12.0)
			var jitter = _rnd() * 0.006
			_add_pluck(buf, sr, nt, t0 + float(st) * eighth + jitter, 1.15, float(vel[st]), 0.5, true)
		_add_pluck(buf, sr, base * 2.0, t0 + 4.0 * eighth, 1.2, 0.05, 0.9, true)
	_echo(buf, sr, 0.115, 0.22, true)
	_echo(buf, sr, 0.23, 0.12, true)
	return _to_stream(buf, sr, true, 0.72)


func build_audio():
	_noise_seed = 24681357
	var sw = 22050
	# бросок: мягкий «вжух»
	var wb = _new_buf(int(round(sw * 0.32)))
	_add_noise(wb, sw, 0.0, 0.22, 0.55, 1500.0, 1)
	_add_pluck(wb, sw, 329.63, 0.02, 0.22, 0.10, 0.3, false)
	sfx["throw"] = _to_stream(wb, sw, false, 0.0)
	# взять предмет
	var pk = _new_buf(int(round(sw * 0.10)))
	_add_noise(pk, sw, 0.0, 0.025, 0.5, 2600.0, 0)
	_add_pluck(pk, sw, 659.25, 0.0, 0.06, 0.10, 0.4, false)
	sfx["pick"] = _to_stream(pk, sw, false, 0.0)
	# клик по кнопке
	var cb = _new_buf(int(round(sw * 0.12)))
	_add_noise(cb, sw, 0.0, 0.028, 0.5, 2400.0, 0)
	_add_pluck(cb, sw, 880.0, 0.0, 0.06, 0.12, 0.4, false)
	sfx["click"] = _to_stream(cb, sw, false, 0.0)
	# вспышка топлива: «вух» и треск
	for i in range(3):
		var bb = _new_buf(int(round(sw * 0.52)))
		var base = 196.0 - 22.0 * float(i)
		_add_thump(bb, sw, base, base * 0.55, 0.0, 0.30, 0.58)
		_add_noise(bb, sw, 0.0, 0.28, 0.50, 700.0 + 260.0 * float(i), 1)
		_add_noise(bb, sw, 0.045, 0.10, 0.24, 3300.0, 0)
		sfx["burn" + str(i)] = _to_stream(bb, sw, false, 0.0)
	# отказ: мягкий низкий бум
	var db = _new_buf(int(round(sw * 0.32)))
	_add_thump(db, sw, 174.61, 110.0, 0.0, 0.24, 0.5)
	_add_noise(db, sw, 0.0, 0.025, 0.3, 900.0, 0)
	sfx["deny"] = _to_stream(db, sw, false, 0.0)
	# покупка, реликвия, этап, победа
	sfx["buy"] = _mk_plucks([[523.25, 0.0, 0.50, 0.34], [659.25, 0.075, 0.60, 0.34]], 0.95, 0.5, 0.15)
	sfx["relic"] = _mk_plucks([[440.0, 0.0, 0.58, 0.32], [554.37, 0.07, 0.60, 0.32], [659.25, 0.14, 0.70, 0.34]], 1.25, 0.55, 0.18)
	sfx["phase"] = _mk_plucks([[392.0, 0.0, 0.62, 0.30], [493.88, 0.08, 0.64, 0.30], [587.33, 0.16, 0.68, 0.31], [783.99, 0.24, 0.95, 0.34]], 1.65, 0.6, 0.2)
	var winb = _new_buf(int(round(sw * 1.75)))
	_add_pad(winb, sw, 196.00, 0.0, 1.45, 0.11, 0.25, 0.7, false)
	_add_pad(winb, sw, 293.66, 0.0, 1.45, 0.09, 0.3, 0.7, false)
	_add_pluck(winb, sw, 392.00, 0.0, 0.95, 0.24, 0.5, false)
	_add_pluck(winb, sw, 493.88, 0.09, 0.95, 0.25, 0.5, false)
	_add_pluck(winb, sw, 587.33, 0.18, 1.0, 0.25, 0.55, false)
	_add_pluck(winb, sw, 783.99, 0.27, 1.1, 0.27, 0.7, false)
	_add_pluck(winb, sw, 1174.66, 0.36, 1.0, 0.10, 0.8, false)
	_echo(winb, sw, 0.095, 0.2, false)
	sfx["win"] = _to_stream(winb, sw, false, 0.0)
	# возрождение: глубокий подъём и аккорд
	var rbb = _new_buf(int(round(sw * 2.2)))
	_add_pad(rbb, sw, 98.00, 0.0, 2.0, 0.28, 0.35, 0.9, false)
	_add_pad(rbb, sw, 146.83, 0.15, 1.85, 0.18, 0.4, 0.9, false)
	_add_pluck(rbb, sw, 293.66, 0.20, 1.0, 0.24, 0.5, false)
	_add_pluck(rbb, sw, 440.00, 0.32, 1.0, 0.26, 0.55, false)
	_add_pluck(rbb, sw, 587.33, 0.44, 1.1, 0.26, 0.6, false)
	_add_pluck(rbb, sw, 880.00, 0.56, 1.2, 0.20, 0.75, false)
	_echo(rbb, sw, 0.10, 0.2, false)
	sfx["rebirth"] = _to_stream(rbb, sw, false, 0.0)
	# восход Солнца: тревожный подъём
	var srb = _new_buf(int(round(sw * 1.6)))
	_add_pad(srb, sw, 130.81, 0.0, 1.4, 0.22, 0.25, 0.7, false)
	_add_pad(srb, sw, 196.00, 0.1, 1.3, 0.16, 0.3, 0.7, false)
	_add_pluck(srb, sw, 261.63, 0.0, 0.8, 0.22, 0.5, false)
	_add_pluck(srb, sw, 392.00, 0.18, 0.9, 0.22, 0.55, false)
	_add_pluck(srb, sw, 523.25, 0.36, 1.0, 0.22, 0.65, false)
	sfx["sunrise"] = _to_stream(srb, sw, false, 0.0)
	# гром
	var tb = _new_buf(int(round(sw * 1.8)))
	_add_noise(tb, sw, 0.0, 1.6, 0.7, 140.0, 0)
	_add_thump(tb, sw, 70.0, 42.0, 0.0, 1.2, 0.5)
	sfx["thunder"] = _to_stream(tb, sw, false, 0.0)
	# шум дождя (петля)
	var rnb = _new_buf(int(round(sw * 2.4)))
	_add_noise(rnb, sw, 0.0, 2.4, 0.30, 2200.0, 1)
	_add_noise(rnb, sw, 0.0, 2.4, 0.16, 520.0, 1)
	sfx["rain"] = _to_stream(rnb, sw, true, 0.35)
	sfx["bgm"] = make_bgm()


func play(key, vol_db=0.0):
	if muted or not sfx.has(key):
		return
	var p = AudioStreamPlayer.new()
	p.stream = sfx[key]
	p.volume_db = vol_db
	add_child(p)
	p.play()
	p.connect("finished", p, "queue_free")


func start_rain_sound():
	if muted or not sfx.has("rain"):
		return
	if rain_player == null:
		rain_player = AudioStreamPlayer.new()
		rain_player.stream = sfx["rain"]
		rain_player.volume_db = -14.0
		add_child(rain_player)
	if not rain_player.playing:
		rain_player.play()


func stop_rain_sound():
	if rain_player != null and rain_player.playing:
		rain_player.stop()


func toggle_mute():
	muted = not muted
	if music != null:
		music.stream_paused = muted
	if rain_player != null:
		if muted:
			rain_player.stop()
		elif rain_state == 2:
			rain_player.play()
	if not muted:
		play("click")
	save_game()
# ---------------- сохранение ----------------

func save_game():
	var cfg = ConfigFile.new()
	cfg.set_value("game", "sparks", sparks)
	cfg.set_value("game", "sparks_run", sparks_earned_run)
	cfg.set_value("game", "sparks_total", sparks_earned_total)
	cfg.set_value("game", "heat", heat)
	cfg.set_value("game", "max_heat_run", max_heat_run)
	cfg.set_value("game", "max_heat_ever", max_heat_ever)
	cfg.set_value("game", "phase", phase)
	cfg.set_value("game", "max_phase_run", max_phase_run)
	cfg.set_value("game", "embers", embers)
	cfg.set_value("game", "embers_total", embers_total)
	cfg.set_value("game", "reborn", reborn_count)
	cfg.set_value("game", "mute", muted)
	cfg.set_value("game", "tut", tut_done)
	cfg.set_value("game", "tut_v", SAVE_TUT_VERSION)
	cfg.set_value("game", "thrown", thrown_total)
	cfg.set_value("game", "burns", burns_total)
	cfg.set_value("game", "rains", rains_survived)
	cfg.set_value("game", "suns", suns_beaten)
	cfg.set_value("game", "sun_done", sun_done)
	cfg.set_value("game", "time", play_time)
	cfg.set_value("game", "best_gain", best_gain)
	for k in UP_KINDS:
		cfg.set_value("ups", k, int(ups[k]))
	for r in RELICS:
		cfg.set_value("relics", String(r["id"]), relic_lvl(String(r["id"])))
	for c in CAMP_CARDS:
		var bid = String(c["id"])
		cfg.set_value("boons", bid, boon_lvl(bid))
	cfg.set_value("game", "camp_pending", camp_pending)
	cfg.set_value("game", "stars", stars_caught)
	cfg.set_value("flies", "best", flies_best)
	cfg.save(SAVE_FILE)


func load_game():
	var cfg = ConfigFile.new()
	if cfg.load(SAVE_FILE) != OK:
		return
	sparks = max(0.0, float(cfg.get_value("game", "sparks", 0.0)))
	sparks_earned_run = max(0.0, float(cfg.get_value("game", "sparks_run", 0.0)))
	sparks_earned_total = max(0.0, float(cfg.get_value("game", "sparks_total", 0.0)))
	heat = clamp(float(cfg.get_value("game", "heat", BASE_HEAT)), 1.0, HEAT_CAP)
	max_heat_run = max(heat, float(cfg.get_value("game", "max_heat_run", heat)))
	max_heat_ever = max(max_heat_run, float(cfg.get_value("game", "max_heat_ever", max_heat_run)))
	max_phase_run = int(clamp(int(cfg.get_value("game", "max_phase_run", 0)), 0, 5))
	phase = int(clamp(int(cfg.get_value("game", "phase", 0)), 0, 5))
	# согласовать этап с фактическим жаром
	var np = phase_for_heat(heat)
	if max_phase_run < np:
		max_phase_run = np
	if phase > max_phase_run:
		phase = max_phase_run
	if phase > np and not (phase == 5 and bool(cfg.get_value("game", "sun_done", false))):
		phase = np
	embers = max(0, int(cfg.get_value("game", "embers", 0)))
	embers_total = max(embers, int(cfg.get_value("game", "embers_total", embers)))
	reborn_count = max(0, int(cfg.get_value("game", "reborn", 0)))
	muted = bool(cfg.get_value("game", "mute", false))
	var tv = int(cfg.get_value("game", "tut_v", 1))
	tut_done = bool(cfg.get_value("game", "tut", false)) and tv >= SAVE_TUT_VERSION
	thrown_total = max(0, int(cfg.get_value("game", "thrown", 0)))
	burns_total = max(0, int(cfg.get_value("game", "burns", 0)))
	rains_survived = max(0, int(cfg.get_value("game", "rains", 0)))
	suns_beaten = max(0, int(cfg.get_value("game", "suns", 0)))
	sun_done = bool(cfg.get_value("game", "sun_done", false))
	play_time = max(0.0, float(cfg.get_value("game", "time", 0.0)))
	best_gain = max(0, int(cfg.get_value("game", "best_gain", 0)))
	for i in range(UP_KINDS.size()):
		var k = UP_KINDS[i]
		ups[k] = int(clamp(int(cfg.get_value("ups", k, 0)), 0, int(UP_MAX[i])))
	for i in range(RELICS.size()):
		var id = String(RELICS[i]["id"])
		relics[id] = int(clamp(int(cfg.get_value("relics", id, 0)), 0, int(RELICS[i]["max"])))
	for c in CAMP_CARDS:
		var bid = String(c["id"])
		boons[bid] = int(clamp(int(cfg.get_value("boons", bid, 0)), 0, int(c["max"])))
	camp_pending = int(clamp(int(cfg.get_value("game", "camp_pending", 0)), 0, 1))
	stars_caught = max(0, int(cfg.get_value("game", "stars", 0)))
	flies_best = max(0, int(cfg.get_value("flies", "best", 0)))
	star_guest = null
	star_cd = 28.0
	resting = []
	camp_cards = []
	mode = 0
	feed_ok = false
	feed_t = 0.0
	for i in range(ITEMS.size()):
		slot_cd[i] = 0.0
	# солнечный финал: если Солнце уже побеждено, а жар просел — этап считаем по теплу
	if sun_done and heat < float(PHASE_LEVELS[5]) and phase == 5:
		phase = phase_for_heat(heat)
	# невыбранный дар привала после перезапуска ждёт своей карточки
	if camp_pending > 0 and tut_done:
		camp_cards = roll_camp_cards()
		if camp_cards.size() > 0:
			mode = 3
			compute_layout()
		else:
			camp_pending = 0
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
# ---------------- ввод ----------------

func design_pos(p):
	return (p - off) / max(0.001, ui_scale)


func set_mode(m):
	if mode == m:
		return
	mode = m
	pending_rebirth = false
	hold = null
	pointer_down = false
	play("click")
	compute_layout()
	update()


func open_tutorial():
	tut_visible = true
	tut_page = 0
	compute_layout()
	update()


func _on_tut_next():
	play("click")
	if tut_page == 0:
		tut_page = 1
		compute_layout()
		update()
		return
	tut_done = true
	tut_visible = false
	save_game()
	update()


func _press(p):
	if OS.get_name() == "Android":
		touch_show(p)
	press_pos = p
	pointer_down = true
	hover = p
	feed_ok = false
	feed_t = 0.0
	if app_screen == 0:
		# лаунчер «ОЧАГ»
		press_pos = Vector2(-9999, -9999)
		if R["hub_fire"].has_point(p):
			start_fire()
		elif R["hub_flies"].has_point(p):
			start_flies()
		elif growr(R["hub_sound"], 6.0).has_point(p):
			toggle_mute()
		return
	if app_screen == 2:
		# мини-игра «Светлячки»
		press_pos = Vector2(-9999, -9999)
		if R["flies_back"].has_point(p):
			go_hub()
			return
		if flies_state == 2:
			if R["flies_again"].has_point(p):
				start_flies()
			elif R["flies_hub"].has_point(p):
				go_hub()
			return
		if flies_state == 1:
			flies_tap(p)
		return
	if tut_visible:
		press_pos = Vector2(-9999, -9999)
		if growr(R["tut_btn"], 6.0).has_point(p):
			_on_tut_next()
		return
	if mode == 3:
		# привал: ждём выбора одной из трёх карточек дара
		press_pos = Vector2(-9999, -9999)
		for i in range(R["camp_cards"].size()):
			if R["camp_cards"][i].has_point(p):
				pick_camp(i)
				return
		return
	if mode == 1:
		press_pos = Vector2(-9999, -9999)
		if growr(R["close"], 8.0).has_point(p):
			set_mode(0)
			return
		for i in range(UP_KINDS.size()):
			if R["up_btns"][i].has_point(p):
				buy_upgrade(i)
				return
		return
	if mode == 2:
		press_pos = Vector2(-9999, -9999)
		if growr(R["reb_close"], 8.0).has_point(p):
			if pending_rebirth:
				pending_rebirth = false
				play("click")
			else:
				set_mode(0)
			return
		for i in range(RELICS.size()):
			if R["reb_btns"][i].has_point(p):
				buy_relic(i)
				return
		if R["rebirth_btn"].has_point(p):
			if pending_rebirth:
				do_rebirth()
			elif embers_gain() >= 1:
				pending_rebirth = true
				play("click")
			else:
				play("deny")
				add_toast("Возрождение откроется на этапе «Инферно» (жар 800)")
			return
		if pending_rebirth:
			pending_rebirth = false
		return
	# mode == 0
	if growr(R["sound"], 6.0).has_point(p):
		press_pos = Vector2(-9999, -9999)
		toggle_mute()
		return
	if R["btn_up"].has_point(p):
		press_pos = Vector2(-9999, -9999)
		set_mode(1)
		return
	if R["btn_reb"].has_point(p):
		press_pos = Vector2(-9999, -9999)
		set_mode(2)
		return
	var vis = visible_items()
	for i in range(R["slots"].size()):
		if R["slots"][i].has_point(p):
			if i < vis.size():
				var id = int(vis[i])
				if float(slot_cd[id]) <= 0.0:
					var sl = R["slots"][i]
					var c = sl.position + sl.size * 0.5
					hold = {"id": id, "pos": c, "slot": i, "t": 0.0, "moved": false, "from": c}
					drag_vel = Vector2(0, 0)
					last_pointer = p
					last_ms = OS.get_ticks_msec()
					play("pick")
				else:
					play("deny")
					press_pos = Vector2(-9999, -9999)
			else:
				press_pos = Vector2(-9999, -9999)
			return
	# звёздный гость: одно касание — и награда в кармане
	if star_guest != null and p.distance_to(star_pos()) <= STAR_GUEST_TAP:
		var rew = (STAR_GUEST_REWARD + 30.0 * float(phase)) * spark_mult()
		sparks += rew
		sparks_earned_run += rew
		sparks_earned_total += rew
		stars_caught += 1
		var sp = star_pos()
		add_floater("+" + fmt_num(rew) + " " + plural_sparks(int(round(rew))), sp + Vector2(0.0, -34.0), GOLD)
		spawn_burst(sp, 18, [GOLD, CREAM, BLUE], 220.0)
		flash_t = max(flash_t, 0.16)
		flash_col = Color(1.0, 0.86, 0.50)
		add_toast("Звёздный гость: +" + fmt_num(rew) + " " + plural_sparks(int(round(rew))))
		play("relic")
		star_guest = null
		star_cd = 40.0 + randf() * 35.0
		press_pos = Vector2(-9999, -9999)
		save_game()
		return
	# подхват предмета, который упал рядом с костром
	var near_i = -1
	var near_d = PICKUP_RADIUS
	for ri in range(resting.size()):
		var rd = p.distance_to(resting[ri]["pos"])
		if rd <= near_d:
			near_d = rd
			near_i = ri
	if near_i >= 0:
		var rr0 = resting[near_i]
		resting.remove(near_i)
		var rc = rr0["pos"]
		hold = {"id": int(rr0["item"]), "pos": rc, "slot": -1, "t": 0.0, "moved": false, "from": rc, "rest": true}
		drag_vel = Vector2(0, 0)
		last_pointer = p
		last_ms = OS.get_ticks_msec()
		play("pick")
		return
	# нажатие на небо (вне хедера и панели слотов) — начало подкормки удержанием
	if p.y >= float(R["header"].end.y) - 2.0 and not growr(R["slots_bar"], 2.0).has_point(p):
		feed_ok = true
		feed_pos = p


func _drag(p):
	hover = p
	if OS.get_name() == "Android":
		touch_move(p)
	if app_screen != 1:
		return
	if feed_ok:
		feed_pos = p
	if hold == null:
		return
	var now_ms = OS.get_ticks_msec()
	var dtm = clamp(float(now_ms - last_ms) / 1000.0, 0.004, 0.06)
	var d = p - last_pointer
	drag_vel = drag_vel * 0.45 + (d / dtm) * 0.55
	last_pointer = p
	last_ms = now_ms
	hold["pos"] = p
	if p.distance_to(hold["from"]) > 14.0:
		hold["moved"] = true


func _release(p):
	if OS.get_name() == "Android":
		touch_hide()
	var was_down = pointer_down
	pointer_down = false
	hover = p
	feed_ok = false
	feed_t = 0.0
	if app_screen != 1:
		return
	if hold != null:
		var h = hold
		hold = null
		if not was_down:
			return
		if mode != 0 or tut_visible:
			return
		var id = int(h["id"])
		var is_rest = bool(h.get("rest", false))
		var fr = fire_radius_for_heat()
		if p.distance_to(fire_pos()) < fr + 34.0:
			if not is_rest:
				slot_cd[id] = item_cooldown(id)
			thrown_total += 1
			burn_fuel(id, fire_pos() + (p - fire_pos()) * 0.3)
			play("throw")
			return
		if not bool(h["moved"]) or drag_vel.length() < 280.0:
			var from = h["from"]
			var target = fire_pos() + Vector2(randf() * 2.0 - 1.0, randf() * 2.0 - 1.0) * fr * 0.35
			if not is_rest:
				slot_cd[id] = item_cooldown(id)
			thrown_total += 1
			launch_item(id, from, target)
			play("throw")
			return
		var vel = hold_velocity(p)
		if not is_rest:
			slot_cd[id] = item_cooldown(id)
		thrown_total += 1
		launch_aimed(id, p, vel)
		play("throw")
		return
	if not was_down or mode != 0 or tut_visible:
		return
	if press_pos.distance_to(p) < 26.0:
		auto_throw_from(p)


func _go_back():
	if app_screen == 2:
		go_hub()
		return true
	if app_screen != 1:
		return false
	if tut_visible:
		_on_tut_next()
		return true
	if mode == 3:
		# дар привала обязателен: не даём закрыть панель кнопкой «назад»
		return true
	if mode != 0:
		set_mode(0)
		return true
	save_game()
	go_hub()
	return true


func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST:
		save_game()
		if OS.get_name() == "Android":
			if _go_back():
				return
		get_tree().quit()
	elif what == 1007:
		_go_back()


func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.scancode == KEY_F11:
			if OS.get_name() != "Android" and OS.get_name() != "HTML5" and OS.get_name() != "Server":
				OS.set_window_fullscreen(not OS.is_window_fullscreen())
				_resized()
			return
		if event.scancode == KEY_ESCAPE:
			_go_back()
			return
		if event.scancode == KEY_SPACE:
			if fire_ready() and pointer_down == false:
				auto_throw_from(Vector2(DW * 0.5 + randf() * 80.0 - 40.0, float(R["header"].end.y) + 120.0))
			return
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_press(design_pos(event.position))
		else:
			_release(design_pos(event.position))
	elif event is InputEventScreenDrag:
		_drag(design_pos(event.position))
	elif event is InputEventMouseButton and event.button_index == BUTTON_LEFT:
		if OS.get_name() != "Android":
			if event.pressed:
				_press(design_pos(event.position))
			else:
				_release(design_pos(event.position))
	elif event is InputEventMouseMotion:
		if OS.get_name() != "Android":
			_drag(design_pos(event.position))
# ---------------- кадр: логика ----------------

func _process(delta):
	t += delta
	if get_viewport().size != vp:
		_resized()
	update_cursor()
	touch_update(delta)
	if app_screen == 2:
		update_flies(delta)
	if app_screen == 1 and not tut_visible and mode != 3:
		play_time += delta
		autosave_t += delta
		for id in slot_cd.keys():
			slot_cd[id] = max(0.0, float(slot_cd[id]) - delta)
		if heat > 1.0:
			heat = max(1.0, heat - heat * BASE_BURN * burn_mult() * delta)
		if int(ups["income"]) > 0:
			var inc = income_per_sec() * delta
			sparks += inc
			sparks_earned_run += inc
			sparks_earned_total += inc
		tick_rain(delta)
		tick_sun(delta)
		tick_star(delta)
		tick_cult(delta)
		update_phase()
		update_feed(delta)
		emit_particles(delta)
		if autosave_t >= 5.0:
			autosave_t = 0.0
			save_game()
	if app_screen == 1:
		update_flying(delta)
		update_resting(delta)
		update_particles(delta)
		update_floaters(delta)
		update_rain_drops(delta)
	if toast_t > 0.0:
		toast_t = max(0.0, toast_t - delta)
	if banner_t > 0.0:
		banner_t = max(0.0, banner_t - delta)
	if shake_t > 0.0:
		shake_t = max(0.0, shake_t - delta)
	if flash_t > 0.0:
		flash_t = max(0.0, flash_t - delta)
	if combo_flash > 0.0:
		combo_flash = max(0.0, combo_flash - delta * 1.6)
	if phase_pulse > 0.0:
		phase_pulse = max(0.0, phase_pulse - delta * 1.4)
	var sk_target = 1.0 if sun_active else 0.0
	sun_k = sun_k + clamp(sk_target - sun_k, -delta * 0.7, delta * 0.7)
	var rk_target = 1.0 if rain_state == 2 else (0.55 if rain_state == 1 else 0.0)
	rain_k = rain_k + clamp(rk_target - rain_k, -delta * 0.9, delta * 0.9)
	for ci in range(cult_anim.size()):
		if float(cult_anim[ci]) > 0.0:
			cult_anim[ci] = max(0.0, float(cult_anim[ci]) - delta)
	if hold != null:
		hold["t"] = float(hold["t"]) + delta
	update()


func aim_assist(pos, vel):
	# Автонаведение: лёгкая поправка только внутри конуса и на достаточной скорости.
	var sp = vel.length()
	if sp < AIM_MIN_SPEED:
		return vel
	var to = fire_pos() - pos
	var dist = to.length()
	if dist < 20.0:
		return vel
	var cone = deg2rad(aim_angle())
	var ang = abs(vel.angle_to(to))
	if ang > cone:
		return vel
	var fl = clamp(dist / 760.0, 0.42, 0.95)
	var opt = Vector2(to.x / fl, to.y / fl - 0.5 * GRAV * fl)
	var k = clamp(1.0 - AIM_CORRECTION * (ang / cone), AIM_MIN_CORRECTION, 1.0)
	return vel.linear_interpolate(opt, k)


func magnet_pull(pos, vel, delta):
	# Мягкий магнит у костра: подтягивает только предметы, летящие к огню.
	var to = fire_pos() - pos
	var d = to.length()
	var rad = magnet_radius()
	if d < 1.0 or d >= rad:
		return vel
	var sp = vel.length()
	if sp < 1.0:
		return vel
	var dirv = to / d
	var ang = vel.angle_to(dirv)
	if abs(ang) > deg2rad(MAGNET_MAX_ANGLE_DEG):
		return vel
	var k = min(1.0, MAGNET_STRENGTH * (1.0 - d / rad) * delta)
	# поворачиваем вектор к костру, сохраняя скорость полёта
	return vel.rotated(ang * k)


func preview_land_color(land, hit):
	if hit:
		return GREEN
	var d = land.distance_to(fire_pos())
	if d <= magnet_radius():
		return GREEN
	if d <= magnet_radius() * 2.2:
		return GOLD
	return RED


func sim_throw(pos, vel):
	# Расчёт траектории для пунктирного предпросмотра: те же шаги, что в полёте.
	var path = [pos]
	var p = pos
	var v = vel
	var gy = float(R.get("ground_y", DH - 140.0))
	var br = burn_radius()
	var hit = false
	var land = pos
	for i in range(TRAJ_MAX):
		v = magnet_pull(p, v, TRAJ_DT)
		v.y += GRAV * TRAJ_DT
		p = p + v * TRAJ_DT
		path.append(p)
		if p.distance_to(fire_pos()) < br:
			hit = true
			land = p
			break
		if p.y >= gy - 6.0 and v.y > 0.0:
			land = Vector2(p.x, gy - 6.0)
			break
		if p.x < -140.0 or p.x > DW + 140.0 or p.y > DH + 220.0:
			land = p
			break
		land = p
	var pts = []
	var last = path.size() - 1
	for k in range(TRAJ_POINTS):
		var idx = int(round(float(k + 1) / float(TRAJ_POINTS + 1) * float(last)))
		idx = int(clamp(idx, 1, last))
		pts.append(path[idx])
	return {"points": pts, "land": land, "hit": hit}


func update_resting(delta):
	for i in range(resting.size() - 1, -1, -1):
		var r = resting[i]
		r["life"] = float(r["life"]) + delta
		r["fresh"] = min(0.25, float(r["fresh"]) + delta)
		if float(r["life"]) >= REST_LIFE:
			spawn_smoke(r["pos"], 2)
			resting.remove(i)


func any_fuel_ready():
	var vis = visible_items()
	for k in range(vis.size()):
		if float(slot_cd[int(vis[k])]) <= 0.0:
			return true
	return false


func update_feed(delta):
	# Удержание пальца на небе: после короткой задержки топливо летит в костёр само.
	if not feed_ok or not pointer_down or hold != null or mode != 0 or tut_visible:
		feed_t = 0.0
		return
	feed_t += delta
	if feed_t < FEED_DELAY:
		return
	if not any_fuel_ready():
		# всё на перезарядке — ждём молча, без спама «нельзя»
		feed_t = FEED_DELAY
		return
	auto_throw_from(feed_pos)
	feed_t = FEED_DELAY - FEED_INTERVAL
	press_pos = Vector2(-9999, -9999)


func update_flying(delta):
	var br = burn_radius()
	var gy = float(R.get("ground_y", DH - 140.0))
	var mr = magnet_radius()
	for i in range(flying.size() - 1, -1, -1):
		var f = flying[i]
		f["life"] = float(f["life"]) + delta
		var p = f["pos"]
		if int(f["state"]) == 0:
			var v = magnet_pull(p, f["vel"], delta)
			v.y += GRAV * delta
			f["vel"] = v
			p = p + v * delta
			f["pos"] = p
			f["rot"] = float(f["rot"]) + float(f["rot_v"]) * delta
			if p.distance_to(fire_pos()) < br:
				burn_fuel(int(f["item"]), p, float(f["mult"]), bool(f.get("combo", true)))
				flying.remove(i)
				continue
			if p.y >= gy - 6.0 and v.y > 0.0:
				f["pos"] = Vector2(p.x, gy - 6.0)
				v.y = -v.y * 0.32
				v.x = v.x * 0.55
				f["vel"] = v
				if abs(v.y) < 120.0:
					var cok = bool(f.get("combo", true))
					if cok:
						combo_miss()
					var it_id = int(f["item"])
					if it_id >= 0 and f["pos"].distance_to(fire_pos()) <= mr:
						# Упало рядом с костром — полежит и даст себя подобрать
						resting.append({"item": it_id, "pos": f["pos"], "life": 0.0, "fresh": 0.0})
						flying.remove(i)
						play("pick", -4.0)
						continue
					f["state"] = 1
					f["rest"] = 0.0
					f["vel"] = Vector2(0.0, 0.0)
			if p.x < -140.0 or p.x > DW + 140.0 or p.y > DH + 220.0:
				if bool(f.get("combo", true)):
					combo_miss()
				flying.remove(i)
				continue
		else:
			f["rest"] = float(f["rest"]) + delta
			if float(f["rest"]) > 1.7:
				flying.remove(i)
				continue


func update_particles(delta):
	for i in range(particles.size() - 1, -1, -1):
		var p = particles[i]
		var life = float(p["life"]) + delta
		p["life"] = life
		if life >= float(p["max"]):
			particles.remove(i)
			continue
		var v = p["vel"]
		var kind = int(p["kind"])
		v.y += GRAV * float(p["g"]) * delta
		if kind == 0:
			v.x += sin(t * 2.6 + life * 3.0 + float(p["size"]) * 1.7) * 34.0 * delta
		elif kind == 2:
			p["size"] = float(p["size"]) + 9.0 * delta
		p["vel"] = v
		p["pos"] = p["pos"] + v * delta


func update_floaters(delta):
	for i in range(floaters.size() - 1, -1, -1):
		var f = floaters[i]
		f["t"] = float(f["t"]) + delta
		if float(f["t"]) >= float(f["dur"]):
			floaters.remove(i)


func update_rain_drops(delta):
	if rain_k <= 0.01:
		return
	for i in range(rain_drops.size()):
		var d = rain_drops[i]
		d["y"] = float(d["y"]) + float(d["sp"]) * 1.55 * delta * rain_k
		if float(d["y"]) > 1.0:
			d["y"] = float(d["y"]) - 1.0
			d["x"] = randf()


func add_toast(msg):
	toast_text = String(msg)
	toast_t = 2.8


func show_banner(title, sub):
	banner_text = String(title)
	banner_sub = String(sub)
	banner_t = 3.6


func add_floater(text, pos, col, size=22):
	floaters.append({"text": String(text), "pos": pos, "col": col, "t": 0.0, "dur": 1.35, "size": size})


func spawn_burst(pos, n, cols, speed):
	for i in range(n):
		if particles.size() >= 260:
			break
		var a = randf() * TAU
		var sp = speed * (0.35 + randf() * 0.85)
		particles.append({
			"kind": 1, "pos": pos + Vector2(randf() * 20.0 - 10.0, randf() * 20.0 - 10.0),
			"vel": Vector2(cos(a) * sp, sin(a) * sp - 80.0),
			"life": 0.0, "max": 0.45 + randf() * 0.55,
			"size": 2.0 + randf() * 3.2, "col": cols[randi() % cols.size()], "g": 0.55
		})


func spawn_smoke(pos, n):
	for i in range(n):
		if particles.size() >= 260:
			break
		particles.append({
			"kind": 2, "pos": pos + Vector2(randf() * 24.0 - 12.0, randf() * 16.0 - 8.0),
			"vel": Vector2((randf() - 0.5) * 50.0, -40.0 - randf() * 40.0),
			"life": 0.0, "max": 1.2 + randf() * 0.9,
			"size": 12.0 + randf() * 10.0, "col": Color(0.50, 0.46, 0.52), "g": -0.04
		})


func spawn_ember_burst(pos, n):
	for i in range(n):
		if particles.size() >= 260:
			break
		var a = randf() * TAU
		var sp = 60.0 + randf() * 260.0
		var cols = [EMBER, GOLD, FLAME_YEL]
		particles.append({
			"kind": 0, "pos": pos + Vector2(randf() * 30.0 - 15.0, randf() * 30.0 - 15.0),
			"vel": Vector2(cos(a) * sp, sin(a) * sp - 120.0),
			"life": 0.0, "max": 1.2 + randf() * 1.2,
			"size": 2.2 + randf() * 3.0, "col": cols[randi() % cols.size()], "g": -0.08
		})


func emit_particles(delta):
	var ratio = fire_ratio()
	var fr = fire_radius_for_heat()
	var base = fire_base_pos()
	ember_acc += (2.0 + 20.0 * pow(ratio, 0.55)) * delta
	var guard = 0
	while ember_acc >= 1.0 and particles.size() < 260 and guard < 30:
		guard += 1
		ember_acc -= 1.0
		var px = base.x + (randf() * 2.0 - 1.0) * fr * 0.55
		var py = base.y - randf() * 30.0
		var cols = [EMBER, GOLD, FLAME_YEL]
		particles.append({
			"kind": 0, "pos": Vector2(px, py),
			"vel": Vector2((randf() - 0.5) * 70.0, -(90.0 + randf() * 170.0) - ratio * 110.0),
			"life": 0.0, "max": 1.1 + randf() * 1.3,
			"size": 1.8 + randf() * 2.8, "col": cols[randi() % cols.size()], "g": -0.12
		})
	if ember_acc > 6.0:
		ember_acc = 6.0
	smoke_acc += (0.8 + 3.5 * ratio) * delta
	guard = 0
	while smoke_acc >= 1.0 and particles.size() < 250 and guard < 10:
		guard += 1
		smoke_acc -= 1.0
		particles.append({
			"kind": 2, "pos": Vector2(base.x + (randf() * 2.0 - 1.0) * 18.0, base.y - fr * 1.4 - randf() * 30.0),
			"vel": Vector2((randf() - 0.5) * 26.0 - 8.0, -(46.0 + randf() * 42.0)),
			"life": 0.0, "max": 2.6 + randf() * 1.8,
			"size": 14.0 + randf() * 14.0, "col": Color(0.45, 0.44, 0.52), "g": -0.03
		})
	if smoke_acc > 3.0:
		smoke_acc = 3.0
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

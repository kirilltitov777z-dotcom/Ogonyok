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

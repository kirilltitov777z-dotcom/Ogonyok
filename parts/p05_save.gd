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

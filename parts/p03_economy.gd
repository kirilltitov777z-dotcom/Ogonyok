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

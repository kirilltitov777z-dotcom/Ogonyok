# ---------------- кадр: логика ----------------

func _process(delta):
	t += delta
	if get_viewport().size != vp:
		_resized()
	update_cursor()
	touch_update(delta)
	if not tut_visible:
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
		tick_cult(delta)
		update_phase()
		emit_particles(delta)
		if autosave_t >= 5.0:
			autosave_t = 0.0
			save_game()
	update_flying(delta)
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


func update_flying(delta):
	var fr = fire_radius_for_heat()
	var gy = float(R.get("ground_y", DH - 140.0))
	for i in range(flying.size() - 1, -1, -1):
		var f = flying[i]
		f["life"] = float(f["life"]) + delta
		var p = f["pos"]
		if int(f["state"]) == 0:
			var v = f["vel"]
			v.y += GRAV * delta
			f["vel"] = v
			p = p + v * delta
			f["pos"] = p
			f["rot"] = float(f["rot"]) + float(f["rot_v"]) * delta
			if p.distance_to(fire_pos()) < fr * 0.9 + 12.0:
				burn_fuel(int(f["item"]), p, float(f["mult"]))
				flying.remove(i)
				continue
			if p.y >= gy - 6.0 and v.y > 0.0:
				f["pos"] = Vector2(p.x, gy - 6.0)
				v.y = -v.y * 0.32
				v.x = v.x * 0.55
				f["vel"] = v
				if abs(v.y) < 120.0:
					f["state"] = 1
					f["rest"] = 0.0
					f["vel"] = Vector2(0.0, 0.0)
			if p.x < -140.0 or p.x > DW + 140.0 or p.y > DH + 220.0:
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

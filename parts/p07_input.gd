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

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

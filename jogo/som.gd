class_name Som
extends Node
## Música por época e ruídos do lugar para onde a câmera olha. Só escuta: nunca muda a partida.
## Os arquivos de som/ são calculados por ferramentas/som (nenhuma gravação de terceiros).
const PECAS := {1: ["povoado1", "povoado2"], 2: ["vila1", "vila2"], 3: ["cidade1", "cidade2"], 4: ["industria1", "industria2"], 5: ["metropole1", "metropole2"], 6: ["rede1", "rede2"]}
const LACOS := {"mata_dia": -5.0, "mata_noite": -7.0, "mar": -3.0, "rio": -8.0, "vento": -9.0, "chuva": -4.0, "gente": -7.0, "transito": -6.0, "cidade_longe": -12.0, "fabrica_vapor": -12.0, "fabrica_motor": -12.0, "obra": -9.0} # volume de cada lugar no máximo
const VARIAS := {"sabia": 3, "bemtevi": 2, "arara": 2, "galo": 2, "galinha": 3, "cao": 4, "boi": 3, "cabra": 2, "gaivota": 3, "carroca": 2, "trote": 2, "fala": 6, "fordinho": 2, "carro": 3, "martelo": 3, "tiro": 4, "grito": 4, "ferro": 3, "golpe": 2, "flecha": 2, "canhao": 3, "agua_bala": 2, "estilhaco": 2}
const FABRICAS := ["fabrica", "engenho", "usina", "fundicao", "madeireira", "matadouro", "ind"]
var jogo: Node3D; var vol := {"Música": 0.6, "Cidade": 0.8, "Menus": 0.7}; var mudo := false; var r := RandomNumberGenerator.new(); var ativo := true
var M := []; var qual := 0; var pede := ""; var peca := ""; var alvo_m := ""; var silencio := 0.0; var ultima := {}; var clima := 0; var nivel := 1
var L := {}; var G := {}; var soltos := []; var menus := []; var guarda := {}; var t_olha := 0.0; var t_ev := {}; var trem_s: AudioStreamPlayer3D; var trem_q := ""; var trem_para := 0.0; var gasto := 0.0; var lugar := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; r.randomize()
	for b in vol:
		if AudioServer.get_bus_index(b) < 0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	if AudioServer.get_bus_effect_count(0) == 0: var li := AudioEffectHardLimiter.new(); li.ceiling_db = -1.0; AudioServer.add_bus_effect(0, li)
	for k in 2: var p := AudioStreamPlayer.new(); p.bus = "Música"; p.volume_db = -80.0; add_child(p); M.append(p)
	for k in LACOS: G[k] = 0.0
	for k in 10: var p := AudioStreamPlayer3D.new(); p.bus = "Cidade"; p.unit_size = 26.0; p.max_distance = 650.0; p.attenuation_filter_cutoff_hz = 6500.0; p.attenuation_filter_db = -14.0; p.panning_strength = 0.8; p.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED; add_child(p); soltos.append(p)
	for k in 5: var p := AudioStreamPlayer.new(); p.bus = "Menus"; add_child(p); menus.append(p)
	trem_s = soltos.pop_back(); trem_s.unit_size = 34.0
	get_tree().node_added.connect(_botao); volumes(); for k in ["clique", "abre", "erro", "aviso", "constroi", "rua", "planta", "destroi", "janela", "bom", "ruim"]: som(k)
func _botao(n: Node) -> void: if n is BaseButton: n.pressed.connect(toca.bind("clique"))
func volumes() -> void:
	for b in vol: var i := AudioServer.get_bus_index(b); AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, pow(vol[b], 1.6)))); AudioServer.set_bus_mute(i, mudo or vol[b] < 0.01)
func som(n: String) -> AudioStream:
	if not guarda.has(n): var p := "res://som/ruidos/%s.ogg" % n; guarda[n] = load(p) if ResourceLoader.exists(p) else null; if guarda[n] == null: push_warning("som que falta: " + n)
	return guarda[n]
func pronto(n: String) -> bool: # pede o arquivo sem travar o quadro
	if guarda.has(n): return true
	var p := "res://som/ruidos/%s.ogg" % n; var e := ResourceLoader.load_threaded_get_status(p)
	if e == ResourceLoader.THREAD_LOAD_LOADED: guarda[n] = ResourceLoader.load_threaded_get(p); return true
	if e == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE: ResourceLoader.load_threaded_request(p)
	return false
func toca(n: String, db := 0.0) -> void: # menus e avisos
	if mudo or not ativo: return
	var s := som(n); if s == null: return
	for p in menus:
		if p.playing: continue
		p.stream = s; p.volume_db = db - 4.0; p.pitch_scale = r.randf_range(0.97, 1.03) if n in ["clique", "constroi", "rua", "planta", "destroi"] else 1.0; p.play(); return
func solta(n: String, p: Vector3, db := 0.0, agudo := 1.0) -> bool: # um ruído em um ponto do mapa
	if mudo or not ativo: return false
	var a := n + str(r.randi_range(1, VARIAS[n])) if VARIAS.has(n) else n; if not pronto(a): return false
	var s := som(a); if s == null: return false
	for q in soltos:
		if q.playing: continue
		q.stream = s; q.global_position = p + Vector3(0, 1.5, 0); q.volume_db = db + 4.0; q.pitch_scale = agudo * r.randf_range(0.94, 1.06); q.play(); return true
	return false

# ---------------------------------------------------------------- música
func epoca(n: int) -> void: nivel = n; toca("epoca", 2.0); alvo_m = ""; silencio = 7.0; _some(2.0)
func do_inicio() -> void: alvo_m = "menu"; pede = ""; silencio = 0.3; _some(0.25) # a abertura e o tema começam juntos
func _some(seg: float) -> void: for p in M: if p.playing: var t := create_tween(); t.tween_property(p, "volume_db", -60.0, seg).set_ease(Tween.EASE_IN); t.tween_callback(p.stop)
func _comeca(n: String, seg := 0.05) -> void:
	peca = n; pede = ""; _some(3.0); qual = 1 - qual; var p: AudioStreamPlayer = M[qual]; var s: AudioStreamOggVorbis = load("res://som/musica/%s.ogg" % n); s.loop = false; p.stream = s; p.volume_db = -40.0 if seg > 0.1 else 0.0; p.play()
	if seg > 0.1: create_tween().tween_property(p, "volume_db", 0.0, seg).set_ease(Tween.EASE_OUT)
func _musica(dt: float) -> void:
	var tipo := "menu" if not jogo.em_jogo else ("alerta" if clima == 2 else "epoca%d" % nivel) # só perigo à vista; apreensão pode durar anos
	var toc: bool = M[qual].playing
	if tipo != alvo_m:
		var antes := alvo_m; alvo_m = tipo; pede = ""
		if tipo == "menu": silencio = 0.4; _some(1.2); return
		if tipo == "alerta": _comeca(_nova(tipo), 1.5); return # perigo entra na hora; o resto espera a peça acabar
		if antes == "menu" or antes == "": _some(2.5); silencio = 3.5; return
		if not toc: silencio = minf(silencio, 4.0)
	if toc: return
	silencio -= dt
	if pede == "" and silencio < 2.0: pede = _nova(tipo); ResourceLoader.load_threaded_request("res://som/musica/%s.ogg" % pede)
	if silencio <= 0.0: _comeca(pede if pede != "" else _nova(tipo)); silencio = 10.0 if tipo == "menu" else (4.0 if tipo == "alerta" else r.randf_range(18.0, 45.0)) # respiro entre uma peça e outra
func _nova(tipo: String) -> String:
	if tipo == "menu": return "abertura"
	if tipo == "alerta": return "alerta_antigo" if nivel < 5 else "alerta_novo"
	var l: Array = PECAS[clampi(nivel, 1, 6)]; var i: int = ultima.get(nivel, r.randi() % 2); ultima[nivel] = 1 - i; return l[i]

# ---------------------------------------------------------------- o lugar para onde a câmera olha
func _process(dt: float) -> void:
	var t0 := Time.get_ticks_usec(); if not ativo or jogo == null: return
	if not mudo: _musica(dt)
	t_olha -= dt; if t_olha <= 0.0: t_olha = 0.4; _olha()
	for k in LACOS: _laco(k, dt)
	if jogo.em_jogo and jogo.fundada and not mudo and not jogo.medindo: _trem(dt); _acasos(dt)
	elif trem_s.playing: trem_s.stop()
	gasto = lerpf(gasto, (Time.get_ticks_usec() - t0) / 1000.0, 0.05)
func _laco(k: String, dt: float) -> void:
	var g: float = G[k]; var p: AudioStreamPlayer = L.get(k)
	if p == null:
		if g < 0.02 or not pronto(k): return
		p = AudioStreamPlayer.new(); p.bus = "Cidade"; var s: AudioStreamOggVorbis = som(k); s.loop = true; p.stream = s; p.set_meta("g", 0.0); add_child(p); L[k] = p
	var a: float = lerpf(p.get_meta("g"), g, 1.0 - exp(-dt * 1.4)); p.set_meta("g", a)
	if a > 0.012:
		p.volume_db = LACOS[k] + 4.0 + linear_to_db(a)
		if not p.playing: p.play(r.randf() * 10.0)
	elif p.playing: p.stop()
func _olha() -> void:
	for k in G: G[k] = 0.0
	if not jogo.em_jogo or Mapa.alt.is_empty() or jogo.cid.sab.is_empty(): return
	var cid: Cidade = jogo.cid; var ano: int = int(jogo.ultimo.get("ano", 1750)); var foco: Vector3 = jogo.cam._a; var d: float = jogo.cam._d; var c := Mapa.quadra(foco); if c < 0: return
	var R := clampi(int(d / 22.0), 3, 13); var passo := maxi(1, R / 4); var n := 0.0; var ma := 0.0; var mar := 0.0; var rio := 0.0; var casa := 0.0; var ob := 0.0; var fab := 0.0; var visto := {}
	for y in range(-R, R + 1, passo):
		for x in range(-R, R + 1, passo):
			var X := Mapa.X(c) + x; var Y := Mapa.Y(c) + y; if X < 0 or Y < 0 or X >= Mapa.W or Y >= Mapa.H: continue
			var i := Y * Mapa.W + X; var p := 1.0 / (1.0 + Vector2(x, y).length() * 1.6 / R); n += p; var t: int = Mapa.ter[i]
			if t == 0: mar += p
			elif t == 1: rio += p
			elif cid.ocupa.has(i):
				casa += p; var id: int = cid.ocupa[i]; var b: Dictionary = cid.pred.get(id, {}); if b.is_empty() or visto.has(id): continue
				visto[id] = 1
				if b.get("ob", 0) > 0: ob += p
				elif b.k in FABRICAS: fab += p
			elif cid.mata.size() > i and cid.mata[i] > 0: ma += p
	n = maxf(n, 0.1); ma /= n; mar /= n; rio /= n; casa /= n; var perto := clampf(1.15 - d / 420.0, 0.10, 1.0); var h: float = jogo.amb.hora; var dia := smoothstep(5.0, 6.5, h) * (1.0 - smoothstep(18.2, 19.6, h)); var chove: bool = jogo.amb.clima == 2; var moderna := clampf((ano - 1905) / 60.0, 0.0, 1.0)
	var gn := 0; var carros := 0; var fz := Vector2(foco.x, foco.z)
	for a in jogo.vida.ag:
		if a.pos == Vector3.INF or Vector2(a.pos.x, a.pos.z).distance_to(fz) > 75.0: continue
		if a.carro: carros += 1
		else: gn += 1
	lugar = {mata = ma, mar = mar, rio = rio, casa = casa, dia = dia, perto = perto, d = d, ano = ano, gente = gn}
	var ar := clampf(ma * 2.2 + (1.0 - casa) * 0.22 * (1.0 - moderna * 0.6), 0.0, 1.0) * perto * (0.35 if chove else 1.0); G.mata_dia = ar * dia; G.mata_noite = clampf(ar + (0.25 - 0.2 * moderna) * perto, 0.0, 1.0) * (1.0 - dia)
	G.mar = clampf(mar * 2.4, 0.0, 1.0) * lerpf(0.45, 1.0, perto); G.rio = clampf(rio * 3.5, 0.0, 1.0) * perto * perto; G.vento = clampf(0.12 + smoothstep(140.0, 700.0, d) * 0.75 + (0.6 if jogo.amb.clima == 1 else 0.0), 0.0, 1.0); G.chuva = jogo.amb.chuva * lerpf(0.5, 1.0, perto)
	G.gente = clampf(gn / 34.0, 0.0, 1.0) * perto * lerpf(0.35, 1.0, dia) * (0.5 if chove else 1.0); var ruas := clampf(carros / 12.0, 0.0, 1.0) if ano >= 1912 else 0.0; G.transito = ruas * clampf((ano - 1912) / 45.0, 0.25, 1.0) * perto
	G.cidade_longe = clampf(casa * 1.5, 0.0, 1.0) * moderna * smoothstep(60.0, 380.0, d); var fg := clampf(fab * 1.1, 0.0, 1.0) * perto * (0.4 if h < 6.0 or h > 19.0 else 1.0); G[("fabrica_vapor" if ano < 1935 else "fabrica_motor")] = fg if ano >= 1830 else 0.0; G.obra = clampf(ob * 1.8, 0.0, 1.0) * perto * dia

# ---------------------------------------------------------------- acasos: bichos, carros, sinos, navios
func _vez(k: String, dt: float, media: float) -> bool: # sorteia o intervalo; media em segundos
	if not t_ev.has(k): t_ev[k] = media * r.randf_range(0.2, 1.0)
	t_ev[k] -= dt; if t_ev[k] > 0.0: return false
	t_ev[k] = media * r.randf_range(0.6, 1.5); return true
func _acasos(dt: float) -> void:
	if lugar.is_empty(): return
	var foco: Vector3 = jogo.cam._a; var d: float = lugar.d; var ano: int = lugar.ano; var h: float = jogo.amb.hora; var chove: bool = jogo.amb.clima == 2; var vivo: float = lugar.dia
	if d < 210.0:
		if _vez("bicho", dt, 5.0) and not jogo.bichos.L.is_empty():
			var b: Dictionary = jogo.bichos.L[r.randi() % jogo.bichos.L.size()]; var n: String = b.t
			if n == "cavalo" and r.randf() < 0.7: n = ""
			if n in ["boi", "cavalo", "cabra", "galinha", "cao"] and (vivo > 0.3 or n == "cao") and b.p.distance_to(foco) < 120.0: solta(n, b.p, -5.0)
		if _vez("ave", dt, 7.0) and vivo > 0.4 and not chove and lugar.mata > 0.04: solta(["sabia", "bemtevi", "sabia", "arara" if ano < 1900 else "bemtevi"][r.randi() % 4], _volta(foco, 70.0, 9.0), -6.0)
		if _vez("rua", dt, 3.2): _rua(foco, ano)
		if _vez("fala", dt, 6.0) and lugar.gente > 0 and d < 90.0:
			var g: Array = jogo.vida.ag.filter(func(a): return not a.carro and a.pos != Vector3.INF and a.pos.distance_to(foco) < 40.0); if not g.is_empty(): solta("fala", g[r.randi() % g.size()].pos, -13.0)
	if _vez("galo", dt, 26.0 if h > 4.0 and h < 8.0 else 95.0) and h > 4.0 and h < 17.0 and lugar.casa > 0.03 and ano < 1960: solta("galo", _volta(foco, 90.0, 2.0), -4.0)
	if _vez("gaivota", dt, 13.0) and lugar.mar > 0.06 and vivo > 0.3 and not chove and d < 320.0: solta("gaivota", _volta(foco, 80.0, 18.0), -5.0)
	if _vez("sino", dt, 75.0) and h > 5.5 and h < 21.0:
		var S := []; for id in jogo.cid.pred: var b: Dictionary = jogo.cid.pred[id]; if b.k in ["igreja", "capela", "catedral", "convento"] and not b.get("ob", 0) > 0: var p := Mapa.meio(int(b.i)); if p.distance_to(foco) < 420.0: S.append([p.distance_to(foco), p, b.k])
		if not S.is_empty(): S.sort_custom(func(a, b): return a[0] < b[0]); solta("sino", S[0][1] + Vector3(0, 14, 0), -3.0, {"capela": 1.35, "catedral": 0.82}.get(S[0][2], 1.0))
	if ano >= 1870 and _vez("navio", dt, 80.0): for b in jogo.bichos.barcos: if b.gr and b.p.distance_to(foco) < 600.0: solta("navio", b.p + Vector3(0, 8, 0), 3.0, 1.0 if ano < 1955 else 0.85); break
	if clima == 2 and _vez("canhao", dt, 14.0): for a in jogo.ultimo.get("an", []): var p := Vector3(float(a[4]) * Mapa.L, 3.0, float(a[5]) * Mapa.L); if a[2] == "forca" and p.distance_to(foco) < 500.0: solta("canhao", p, 3.0); break
func _volta(o: Vector3, R: float, alto: float) -> Vector3: var a := r.randf() * TAU; var q := o + Vector3(cos(a), 0, sin(a)) * R * sqrt(r.randf_range(0.05, 1.0)); q.y = maxf(Mapa.altura(q.x, q.z), 0.0) + alto; return q
func _rua(foco: Vector3, ano: int) -> void: # o veículo mais perto do centro da vista
	var m := {}; var md := 85.0
	for a in jogo.vida.ag:
		if not a.carro or a.pos == Vector3.INF or a.get("ouvi", 0) > Time.get_ticks_msec(): continue
		var x: float = a.pos.distance_to(foco); if x < md: md = x; m = a
	if m.is_empty(): return
	m.ouvi = Time.get_ticks_msec() + 14000; var buz := r.randf() < 0.10; var n := ""
	match m.t:
		"cavaleiro", "tropa_mulas": n = "trote"
		"carro_boi", "carroca", "charrete": n = "carroca"
		"bonde": n = "bonde"
		"fordinho", "caminhao_velho": n = "buzina_velha" if buz else "fordinho"
		"onibus", "caminhao": n = "onibus"
		_: n = "buzina" if buz else "carro"
	if n != "": solta(n, m.pos, -7.0 if n not in ["buzina", "buzina_velha"] else -12.0)
func _trem(_dt: float) -> void:
	var t: Dictionary = jogo.vida.trem
	if t.is_empty() or t.carros.is_empty(): trem_s.stop(); return
	var p: Vector3 = t.carros[0].global_position; trem_s.global_position = p; var q := "trem_diesel" if t.get("novo", false) else "trem_vapor"; var v: float = t.v / (17.0 if t.get("novo", false) else 11.0); var longe := p.distance_to(jogo.cam._a) > 480.0
	if trem_para > 0.0 and t.para <= 0.0 and not longe: solta("trem_buzina" if t.get("novo", false) else "apito", p, 1.0)
	trem_para = t.para
	if v < 0.04 or longe: trem_s.stop()
	else:
		if trem_q != q or not trem_s.playing: trem_q = q; var s: AudioStreamOggVorbis = som(q); s.loop = true; trem_s.stream = s; trem_s.play()
		trem_s.pitch_scale = clampf(0.45 + v * 0.6, 0.45, 1.1); trem_s.volume_db = 1.0
func resumo() -> String: # para a conferência
	var o := []; for k in L: if L[k].playing: o.append("%s %.2f" % [k, L[k].get_meta("g")])
	return "música: %s%s, clima %d, vista a %d m, lugar: %s, gasto %.2f ms" % [peca, "" if M[qual].playing else " (silêncio %.0f s)" % silencio, clima, int(jogo.cam._d), ", ".join(o), gasto]
func trovoa() -> void: solta("trovao", _volta(jogo.cam._a, 260.0, 90.0), 5.0, r.randf_range(0.75, 1.05)) # chamado por tempo.gd, depois do clarão

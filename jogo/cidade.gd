class_name Cidade
extends Node3D
## Tudo o que a partida coloca no mapa: ruas, prédios, lavouras, mata, capim e quem anda.
## Prédios em blocos de 4 x 4 quadras, com três versões: perto, longe e caixa simples. As duas primeiras só existem em volta da câmera.
const L := Mapa.L
const B := 4
const LARG := [0.0, 1.5, 2.8, 5.4, 6.4, 7.2]
var pred := {}; var nos := {}; var blocos := {}; var via_nos := {}; var mata := PackedByteArray(); var sab := PackedByteArray(); var ocupa := {}; var road := PackedByteArray(); var muro := PackedByteArray(); var luz := PackedByteArray(); var dq := PackedByteArray()
var centro := -1; var praca := 0; var olho := Vector3.ZERO; var tarefas := []; var via_m := {}; var mata_m := {}; var mata_suja := {}; var via_suja := {}; var gente := {}; var capim := {}; var moitas := []; var mat_capim: ShaderMaterial; var arv := []; var raio_longe := 260.0; var raio_perto := 62.0; var raio_capim := 34.0; var selos := Node3D.new(); var lampadas := []; var ver_selos := true; var figuras := {}

func _ready() -> void: add_child(selos)
func limpa() -> void:
	espera()
	for c in get_children(): if c != selos: c.queue_free()
	pred = {}; blocos = {}; via_nos = {}; via_m = {}; mata_m = {}; gente = {}; capim = {}; ocupa = {}; mata_suja = {}; via_suja = {}; verdes = {}; ald_n = []; praca_n = null; praca_nv = 0; roca_m = {}; roca_s = {}; clareira = {}; mata = PackedByteArray(); sab = PackedByteArray(); mostra_selos(); lampadas = []
	if arv.is_empty(): prepara()
func espera() -> void:
	for t in tarefas: WorkerThreadPool.wait_for_task_completion(t.id)
	tarefas = []

func prepara() -> void: # árvores e moitas, feitas uma vez
	for k in Materiais.M: Materiais.de(k)
	for k in ["fachada", "guarda", "vidro", "vidro_alto", "vidro_loja", "vidro_antigo"]: Materiais.de(k)
	var J := []; for e in ["mangueira", "oiti", "ipe", "palmeira"]: for v in 2: for q in [0.3, 0.1]: J.append([e, v + 5, q])
	var R := []; R.resize(J.size()); var g := WorkerThreadPool.add_group_task(func(i): var m := Malha.new(); Arvore.constroi(m, J[i][0], J[i][1], J[i][2]); R[i] = m, J.size()); WorkerThreadPool.wait_for_group_task_completion(g)
	for i in range(0, J.size(), 2): arv.append([R[i].pronta(Materiais.de), R[i + 1].pronta(Materiais.de)])
	moitas = [Plantas.moita(10, 0.22, 0.0046, 0.18, 3, 0.0, 1), Plantas.moita(16, 0.8, 0.0064, 0.2, 3, 0.25, 2)]; mat_capim = ShaderMaterial.new(); mat_capim.shader = load("res://shaders/capim.gdshader")

static func bl(i: int) -> Vector2i: return Vector2i(Mapa.X(i) / B, Mapa.Y(i) / B)

# ---------------------------------------------------------------- novidades vindas das regras
func recebe(m: Dictionary) -> void:
	var W := Mapa.W
	for q in ["road", "muro", "luz", "dq"]:
		if m.has(q): set(q, Marshalls.base64_to_raw(m[q]))
	centro = int(m.cen); praca = int(m.pz)
	if m.has("sab"): var n := Marshalls.base64_to_raw(m.sab); _suja_mata(sab, n); sab = n
	_praca(int(m.get("pn", 1)))
	if m.has("mata"): var n := Marshalls.base64_to_raw(m.mata); _suja_mata(mata, n); mata = n
	if m.has("vias"): _vias(m.vias)
	elif m.has("muro") or m.has("luz") or m.has("dq"): for k in via_m: via_suja[k] = true
	for id in m.get("fora", []): _tira(int(id))
	for b in m.get("B", []): _tira(int(b.id)); _poe(b)
	if m.has("B") or m.has("fora"): mostra_selos()
	if m.has("B") or m.has("fora") or m.has("vias"): uso_sujo = true
	if m.has("sab"): for a in ald_n: a[1].visible = sab[a[0]] > 0
	_anda(m.get("an", []))

var praca_n: Node3D; var praca_nv := 0; var praca_f := 0
func _praca(nv: int) -> void: # refeita quando a praça sobe de nível
	if not praca or arv.is_empty() or (praca_n and praca_nv == nv): return
	if praca_n: praca_n.queue_free()
	praca_nv = nv; praca_n = Praca.faz(nv, Mapa.meio(centro), arv); add_child(praca_n); uso_sujo = true
var uso_sujo := false; var uso_t := 0; var mapa: Mapa
func _uso() -> void: # chão batido em volta das casas; calçamento onde a cidade é densa
	uso_sujo = false; uso_t = Time.get_ticks_msec(); var W := Mapa.W; var d := PackedByteArray(); d.resize(W * Mapa.H * 2)
	for j in ocupa:
		var b: Dictionary = pred[ocupa[j]]; if b.k == "roca" or VERDES.has(b.k): continue
		var l := int(b.get("l", 1)); d[j * 2] = clampi(70 + l * 22 + (30 if b.k != "casa" else 0), 0, 190); d[j * 2 + 1] = 0 if int(b.y) < 1860 else clampi((l - 2) * 60 + (120 if b.k == "venda" else 0), 0, 255)
	for i in via_nos: var t: int = via_nos[i].t; d[i * 2] = maxi(d[i * 2], [0, 40, 70, 110, 100, 90][t]); d[i * 2 + 1] = maxi(d[i * 2 + 1], [0, 0, 0, 0, 70, 130][t])
	if praca: # o largo: terra batida no começo, quase tudo calçado depois
		for y in range(-2, 3): for x in range(-2, 3): var j := centro + y * W + x; if j >= 0 and j < W * Mapa.H: d[j * 2] = maxi(d[j * 2], (225 if maxi(absi(x), absi(y)) < 2 else 95) if praca_nv < 2 else 60)
	mapa.uso(d)
func _suja_mata(a: PackedByteArray, b: PackedByteArray) -> void:
	for i in b.size(): if a.size() != b.size() or a[i] != b[i]: mata_suja[Vector2i(Mapa.X(i) / 16, Mapa.Y(i) / 16)] = true; _solta_capim(i)

func _vias(l: Array) -> void:
	var novo := {}
	for v in l: novo[int(v[0])] = {t = int(v[1]), p = Vector2(v[2], v[3]) * L, a = v[4]}
	for i in novo: if not via_nos.has(i) or via_nos[i].t != novo[i].t or via_nos[i].p != novo[i].p or via_nos[i].a != novo[i].a: _suja_via(i)
	for i in via_nos: if not novo.has(i): _suja_via(i)
	via_nos = novo
func _suja_via(i: int) -> void:
	via_suja[Vector2i(Mapa.X(i) / 16, Mapa.Y(i) / 16)] = true
	for y in range(-1, 2): for x in range(-1, 2): # prédios em volta voltam a procurar a frente
		var j := i + y * Mapa.W + x
		if ocupa.has(j): var b: Dictionary = pred.get(ocupa[j], {}); if not b.is_empty() and not b.has("c"): b.erase("lugar"); _suja(bl(int(b.i)))
		_solta_capim(j)

func _tira(id: int) -> void:
	if not pred.has(id): return
	var b: Dictionary = pred[id]; for j in b.get("c", [b.i]): if ocupa.get(int(j)) == id: ocupa.erase(int(j))
	var k := bl(int(b.i)); if blocos.has(k): blocos[k].ids.erase(id)
	_suja(k); pred.erase(id)
	if verdes.has(id): verdes[id].queue_free(); verdes.erase(id)
func _poe(b: Dictionary) -> void:
	var id := int(b.id); pred[id] = b
	for j in b.get("c", [b.i]): ocupa[int(j)] = id; _solta_capim(int(j))
	var k := bl(int(b.i)); if not blocos.has(k): blocos[k] = {ids = [], v = 0, feito = {}, nos = {}}
	blocos[k].ids.append(id); _suja(k); _verde(b)
	if b.k == "casa": mata_suja[Vector2i(Mapa.X(int(b.i)) / 16, Mapa.Y(int(b.i)) / 16)] = true
func _suja(k: Vector2i) -> void: if blocos.has(k): blocos[k].v += 1; roca_s[k] = true

# ---------------------------------------------------------------- lugar e receita de cada prédio
func lugar(b: Dictionary) -> Dictionary: # {t, tam}: posição da frente, giro e tamanho do lote
	if b.has("lugar"): return b.lugar
	var i := int(b.i); var o: Dictionary; var tam := Vector2(L, L)
	if b.has("c"):
		var x0 := 999; var x1 := -1; var y0 := 999; var y1 := -1; for j in b.c: x0 = mini(x0, Mapa.X(int(j))); x1 = maxi(x1, Mapa.X(int(j))); y0 = mini(y0, Mapa.Y(int(j))); y1 = maxi(y1, Mapa.Y(int(j)))
		var c := Vector2(x0 + x1 + 1, y0 + y1 + 1) * L / 2; var w := (x1 - x0 + 1) * L; var h := (y1 - y0 + 1) * L; var ang := 0.0
		if b.has("g"): c = (Vector2(b.g[0], b.g[1]) + Vector2(0.5, 0.5)) * L; ang = -float(b.g[2]); var ar := sqrt(b.c.size() * L * L); w = ar * 1.1; h = ar * 0.95
		else: # de frente para a rua mais próxima
			var f := _perto(c, maxf(w, h) / 2 + 26.0); var d: Vector2 = f.n if f.has("n") else Vector2(0, 1); if absf(d.x) > absf(d.y): ang = PI / 2 * signf(d.x); var q := w; w = h; h = q
			else: ang = 0.0 if d.y >= 0 else PI
		tam = Vector2(w, h) - Vector2(1.6, 1.6); var fr := Basis(Vector3.UP, ang) * Vector3(0, 0, tam.y / 2 - 0.4); o = {c = Vector3(c.x, 0, c.y) + fr, a = ang}
	else:
		var c := (Vector2(Mapa.X(i), Mapa.Y(i)) + Vector2(0.5, 0.5)) * L; var f := _perto(c, 27.0)
		if f.has("n"): var n: Vector2 = f.n; var av := clampf(f.d - LARG[f.t] / 2 - (1.9 if f.t > 3 else 0.7), 0.6, 6.4); o = {c = Vector3(c.x + n.x * av, 0, c.y + n.y * av), a = atan2(n.x, n.y)}; tam = Vector2(L - 0.1, minf(10.6, av + 5.8))
		else: var a := fmod(i * 1.618, 1.0) * TAU; o = {c = Vector3(c.x + sin(a) * 4.0, 0, c.y + cos(a) * 4.0), a = a}
	if b.k not in ["porto", "pesca", "fluvial", "estaleiro", "captacao", "fortemar", "barra", "eta", "lavadouro", "acude", "madeireira"]: # encolhe até os quatro cantos ficarem no seco
		var bb := Basis(Vector3.UP, o.a)
		for volta in 6:
			var seco := true; for q in [Vector3(-0.5, 0, 0), Vector3(0.5, 0, 0), Vector3(-0.5, 0, -1), Vector3(0.5, 0, -1)]: var p: Vector3 = o.c + bb * (q * Vector3(tam.x, 0, tam.y)); if Mapa.altura(p.x, p.z) < 0.28: seco = false
			if seco: break
			tam *= 0.93
	var ba := Basis(Vector3.UP, o.a); var y := -99.0 # assenta no ponto mais alto da frente; o alicerce cobre o resto
	for q in [Vector3(-tam.x * 0.35, 0, 0), Vector3(tam.x * 0.35, 0, 0), Vector3(0, 0, -tam.y * 0.5)]: var p: Vector3 = o.c + ba * q; y = maxf(y, Mapa.altura(p.x, p.z))
	b.lugar = {t = Transform3D(ba, Vector3(o.c.x, y + 0.12, o.c.z)), tam = tam}; return b.lugar

func _perto(c: Vector2, r: float) -> Dictionary: # via mais próxima de um ponto: direção, distância e tipo
	var m := {}; var dm := r; var x := int(c.x / L); var y := int(c.y / L); var R := int(ceil(r / L))
	for b in range(y - R, y + R + 1): for a in range(x - R, x + R + 1):
		var v: Dictionary = via_nos.get(b * Mapa.W + a, {}); if v.is_empty(): continue
		for j in (v.a if not v.a.is_empty() else [b * Mapa.W + a]):
			var w: Dictionary = via_nos.get(int(j), v); var p := Geometry2D.get_closest_point_to_segment(c, v.p, w.p); var d := p.distance_to(c) + (4.0 if v.t < 3 else 0.0)
			if d < dm and d > 0.5: dm = d; m = {n = (p - c).normalized(), d = p.distance_to(c), t = v.t}
	return m

func receita(b: Dictionary) -> Dictionary:
	if not b.has("rec"): b.rec = Familias.de(b, lugar(b).tam)
	return b.rec

static func borda(m: Malha, T: Transform3D, w: float, p: float, sem: int, lg: bool, piso: bool) -> void: # terra batida subindo de leve até a parede; nos prédios, passeio de pedra
	var g := T.origin; var P := []; var n := 2 if lg else 5; var W := w / 2 - 0.02; var F := -p + 0.02; var cantos := [Vector2(-W, 0.02), Vector2(W, 0.02), Vector2(W, F), Vector2(-W, F)]
	for c in 4: # volta completa: ponto na parede e direção para fora
		var a: Vector2 = cantos[c]; var b: Vector2 = cantos[(c + 1) % 4]; var fo: Vector2 = [Vector2(0, 1), Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0)][c]
		for k in n + 1: P.append([a.lerp(b, float(k) / n), fo])
		var fp: Vector2 = [Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0), Vector2(0, 1)][c]; P.append([b, (fo + fp).normalized()])
	var s := m._s("cais" if piso else "borda"); var k0 := s.v.size(); var N := P.size(); var an := [[0.0, 0.20, 1.5, 0.30], [0.35, 0.13, 1.35, 0.62], [1.25, 0.05, 0.95, 1.0], [2.5, 0.03, 0.0, 1.0]]
	if piso: an = [[0.0, 0.13, 1.0, 0.45], [0.5, 0.13, 1.0, 1.0], [1.5, 0.13, 1.0, 1.0], [1.54, -0.25, 1.0, 0.7]]
	for q in an:
		for i in N:
			var o: Vector2 = P[i][0]; var d: Vector2 = P[i][1]; var va: float = 1.0 if piso else 0.72 + 0.55 * absf(sin(float(sem * 7 + i * 13)))
			var l: Vector2 = o + d * q[0] * (va if q[0] > 0.5 else 1.0); var v := T * Vector3(l.x, 0, l.y); v.y = maxf(Mapa.altura(v.x, v.z), -0.7) + q[1]
			if q[0] < 0.4 and not piso: v.y = minf(v.y, maxf(g.y + 0.12, Mapa.altura(v.x, v.z) + 0.05))
			var c := Color(q[3], q[3], q[3], clampf(q[2], 0, 1)) if not piso else Color(q[3], q[3], q[3]); s.v.append(v); s.n.append((T.basis * Vector3(d.x, 2.6, d.y)).normalized()); s.c.append(c); s.t.append_array([1.0, 0.0, 0.0, 1.0]); s.uv.append(Vector2(v.x, v.z))
	for r in 3: for i in N: var a := k0 + r * N + i; var b := k0 + r * N + (i + 1) % N; s.i.append_array([a, b, b + N, a, b + N, a + N])

static func ergue(m: Malha, L2: Array, nivel: int) -> void: # nivel 2 perto, 1 longe, 0 caixa
	for q in L2:
		m.T = q.t
		var r: Dictionary = q.r
		if q.ob: Comum.obra(m, minf(r.w, 30.0), minf(r.p, 24.0), clampf(r.h * 0.6, 2.5, 14.0), q.id); continue
		if nivel == 0 and r.classe != Publicos and r.classe != Ranchos: Familias.simples(m, r, q.mod); continue
		var d: Dictionary = r.d.duplicate(true); if nivel == 1: d.longe = true; d.sombra = true
		if nivel == 0: d.longe = true; d.caixao = true
		m.caixa("pedra", Vector3(0, -2.6, -r.p / 2 + 0.05), Vector3(r.w * 0.98, 2.62, r.p * 0.97), Color.WHITE, "fdet"); r.classe.constroi(m, d); borda(m, q.t, r.w, r.p, q.id, nivel < 2, q.get("piso", false)) if nivel else null

func _lista(k: Vector2i) -> Array:
	var o := []
	for id in blocos[k].ids:
		var b: Dictionary = pred[id]
		if b.k == "roca": continue
		if b.k in ["jardim", "pracinha", "parque", "bosque", "horto", "parquelin", "lampiao", "rede", "encan"]: continue # áreas verdes: ver _verdes
		o.append({k = b.k, t = lugar(b).t, r = receita(b), ob = b.ob > 0, id = id, mod = int(b.y) > 1938, piso = int(b.y) >= 1900 and int(b.get("l", 1)) > 2})
	return o

# ---------------------------------------------------------------- a cada quadro: refaz o que mudou, começando pelo mais perto
func _process(_dt: float) -> void:
	var t1 := Time.get_ticks_usec(); var rot := ""
	for t in tarefas.duplicate(): if WorkerThreadPool.is_task_completed(t.id): WorkerThreadPool.wait_for_task_completion(t.id); tarefas.erase(t); t.fim.call(t); rot += str(t.nome)
	if Mapa.alt.is_empty(): return
	var n := 0
	while tarefas.size() < 3 and n < 3:
		n += 1; if not _proxima(): break
	if not roca_s.is_empty(): var k: Vector2i = roca_s.keys()[0]; roca_s.erase(k); _rocas(k)
	if Engine.get_process_frames() % 6 == 0: _capim()
	if uso_sujo and Time.get_ticks_msec() - uso_t > 700: _uso(); rot += " uso"
	if lento and OS.has_environment("LENTO") and Time.get_ticks_usec() - t1 > 25000: print("    lento: ", rot, " ", ultima, " ", (Time.get_ticks_usec() - t1) / 1000, " ms")

var ultima := ""; var lento := false
func _proxima() -> bool:
	var me := 1e9; var alvo := []; var em := {}; for t in tarefas: em[t.nome] = true
	for k in blocos:
		var b: Dictionary = blocos[k]; var c := Vector3((k.x + 0.5) * B * L, 0, (k.y + 0.5) * B * L); var d := Vector2(c.x - olho.x, c.z - olho.z).length(); var nivel := 2 if d < raio_perto + 60.0 else (1 if d < raio_longe + 40.0 else 0)
		for q in [0, 1, 2]:
			if q > nivel:
				if b.feito.has(q) and d > (raio_perto + 130.0 if q == 2 else raio_longe + 130.0): _larga(b, q)
				continue
			if b.feito.get(q, -1) != b.v and not em.has([k, q]): var p: float = d + [0.0, 30.0, 45.0][q] - (400.0 if not b.feito.has(q) and q == 0 else 0.0); if p < me: me = p; alvo = ["bloco", k, q]
	for k in via_suja: var d := Vector2((k.x + 0.5) * 16 * L - olho.x, (k.y + 0.5) * 16 * L - olho.z).length() - 500.0; if d < me and not em.has(["via", k]): me = d; alvo = ["via", k]
	for k in mata_suja: var d := Vector2((k.x + 0.5) * 16 * L - olho.x, (k.y + 0.5) * 16 * L - olho.z).length() - 60.0; if d < me and not em.has(["mata", k]): me = d; alvo = ["mata", k]
	if alvo.is_empty(): return false
	ultima = str(alvo)
	match alvo[0]:
		"bloco": var k: Vector2i = alvo[1]; var q: int = alvo[2]; var l := _lista(k); var m := Malha.new(); tarefas.append({nome = [k, q], v = blocos[k].v, m = m, id = WorkerThreadPool.add_task(func(): Cidade.ergue(m, l, q)), fim = _bloco_pronto})
		"via": var k: Vector2i = alvo[1]; via_suja.erase(k); var l := _trechos(k); var m := Malha.new(); tarefas.append({nome = ["via", k], k = k, m = m, id = WorkerThreadPool.add_task(func(): Cidade.ruas(m, l)), fim = _via_pronta})
		"mata": var k: Vector2i = alvo[1]; mata_suja.erase(k); _mata(k)
	return true

func _larga(b: Dictionary, q: int) -> void:
	for n in b.nos.get(q, []): n.queue_free()
	b.nos.erase(q); b.feito.erase(q); _faixas(b)
func _bloco_pronto(t: Dictionary) -> void:
	var k: Vector2i = t.nome[0]; var q: int = t.nome[1]; if not blocos.has(k): return
	var b: Dictionary = blocos[k]; for n in b.nos.get(q, []): n.queue_free()
	b.nos[q] = []; b.feito[q] = t.v; if t.m.sup.is_empty(): return
	var c := Vector3((k.x + 0.5) * B * L, 0, (k.y + 0.5) * B * L); var am: ArrayMesh = t.m.pronta(Materiais.de)
	for s in ([0, 1] if q == 1 else [0]):
		var n := MeshInstance3D.new(); n.mesh = am; n.set_meta("s", s); n.cast_shadow = [GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY][s]; if q == 0 or (q == 1 and s == 0): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(n); b.nos[q].append(n)
	_faixas(b)
func _faixas(b: Dictionary) -> void: # quem aparece em cada distância
	var p: bool = b.nos.has(2); var l: bool = b.nos.has(1)
	for n in b.nos.get(2, []): n.visibility_range_end = raio_perto + 34.0
	for n in b.nos.get(1, []): var s: int = n.get_meta("s"); n.visible = s == 0 or p; n.visibility_range_begin = (raio_perto + 34.0) if p and s == 0 else 0.0; n.visibility_range_end = raio_longe if s == 0 else raio_perto + 34.0
	for n in b.nos.get(0, []): n.visibility_range_begin = raio_longe if l else 0.0

# ---------------------------------------------------------------- lavouras: poucos desenhos, muitas cópias
var roca_m := {}; var roca_s := {}; static var ROCA := {}
static func roca(t: String, v: int, nv: int) -> ArrayMesh:
	var k := [t, v, nv]; if not ROCA.has(k): ROCA[k] = Lavouras.malha(t, v, nv).pronta(Materiais.de)
	return ROCA[k]
func _rocas(k: Vector2i) -> void:
	for n in roca_m.get(k, []): n.queue_free()
	roca_m[k] = []; if not blocos.has(k): return
	var D := {}
	for id in blocos[k].ids:
		var b: Dictionary = pred[id]; if b.k != "roca": continue
		var i := int(b.i); var p := Mapa.meio(i); var e := 5.0; var n := Vector3(Mapa.altura(p.x - e, p.z) - Mapa.altura(p.x + e, p.z), 2 * e, Mapa.altura(p.x, p.z - e) - Mapa.altura(p.x, p.z + e)).normalized(); var talhao := (Mapa.X(i) / 5) * 31 + Mapa.Y(i) / 4 * 17
		var c := [Lavouras.tipo(b.get("cul", "ali"), talhao), i % 2]; var T := Transform3D(Basis(Quaternion(Vector3.UP, n)) * Basis(Vector3.UP, PI / 2 * (talhao % 2) + PI * (i % 3 / 2)), p + Vector3(0, 0.04, 0)); if not D.has(c): D[c] = []
		D[c].append(T)
	for c in D: for q in [[2, 0.0, 78.0], [1, 78.0, 250.0], [0, 250.0, 0.0]]:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = roca(c[0], c[1], q[0]); mm.instance_count = D[c].size(); for i in D[c].size(): mm.set_instance_transform(i, D[c][i])
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.visibility_range_begin = q[1]; n.visibility_range_end = q[2]; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q[0] == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); roca_m[k].append(n)

# ---------------------------------------------------------------- ruas
func _trechos(k: Vector2i) -> Array:
	var o := []; var W := Mapa.W
	for y in 16: for x in 16:
		var i := (k.y * 16 + y) * W + k.x * 16 + x; if x + k.x * 16 >= W or i >= W * Mapa.H: continue
		if via_nos.has(i): var v: Dictionary = via_nos[i]; o.append({p = v.p, t = v.t, l = _vizinhos(v), luz = luz[i] if i < luz.size() else 0, i = i, nl = v.a.size(), pz = praca and maxi(absi(Mapa.X(i) - Mapa.X(centro)), absi(Mapa.Y(i) - Mapa.Y(centro))) <= 1})
		if i < muro.size() and (muro[i] or dq[i]): o.append({mu = muro[i], dq = dq[i], p = (Vector2(Mapa.X(i), Mapa.Y(i)) + Vector2(0.5, 0.5)) * L, v = [[1, 0], [0, 1], [1, 1], [-1, 1]].filter(func(q): var j: int = i + q[1] * W + q[0]; return j < muro.size() and (muro[j] if muro[i] else dq[j]))})
	if praca and Vector2i(Mapa.X(centro) / 16, Mapa.Y(centro) / 16) == k: o.append({praca = (Vector2(Mapa.X(centro), Mapa.Y(centro)) + Vector2(0.5, 0.5)) * L})
	return o
func via_livre(p: Vector3) -> bool: # longe do leito das ruas e fora d'água
	var x := int(p.x / L); var y := int(p.z / L); return Mapa.tipo(p.x, p.z) == 2 and Mapa.altura(p.x, p.z) > 0.6 and not _na_rua(Vector2(p.x, p.z), x, y)
func _vizinhos(v: Dictionary) -> Array:
	var l := []
	for j in v.a: if via_nos.has(int(j)): l.append([via_nos[int(j)].p, via_nos[int(j)].t])
	return l

const PISO := ["", "borda", "borda", "borda", "paralelo", "asfalto"]
static func faixa(m: Malha, mat: String, a: Vector2, b: Vector2, w: float, y: float, c: Color) -> void:
	var d := (b - a); var L2 := d.length(); if L2 < 0.05: return
	var n := maxi(1, int(ceil(L2 / 3.2))); var u := d / L2; var s := Vector2(-u.y, u.x) * w / 2
	if mat == "borda": # caminho de terra: a beirada some no capim
		var sp := m._s(mat); var k := sp.v.size(); var t := u.orthogonal() * (w / 2 + 0.7)
		for i in n + 1:
			for e in [[-1.0, 0.0], [-0.62, 1.0], [0.62, 1.0], [1.0, 0.0]]: var v: Vector2 = a + d * i / n + t * e[0]; sp.v.append(Vector3(v.x, Mapa.sobre(v.x, v.y) + y, v.y)); sp.n.append(Vector3.UP); sp.c.append(Color(1, 1, 1, e[1])); sp.t.append_array([1.0, 0.0, 0.0, 1.0]); sp.uv.append(v)
		for i in n: for q in 3: var g := k + i * 4 + q; sp.i.append_array([g, g + 1, g + 5, g, g + 5, g + 4])
		return
	for i in n:
		var p := a + d * i / n; var q := a + d * (i + 1) / n; var P := []
		for e in [[p, 1], [q, 1], [q, -1], [p, -1]]: var v: Vector2 = e[0] + s * e[1]; P.append(Vector3(v.x, Mapa.sobre(v.x, v.y) + y, v.y))
		if (P[1] - P[0]).cross(P[3] - P[0]).y < 0: P = [P[1], P[0], P[3], P[2]]
		var sp := m._s(mat); var k := sp.v.size(); var cc := c.srgb_to_linear()
		for v in P: sp.v.append(v); sp.n.append(Vector3.UP); sp.c.append(cc); sp.t.append_array([1.0, 0.0, 0.0, 1.0]); sp.uv.append(Vector2(v.x, v.z))
		sp.i.append_array([k, k + 3, k + 2, k, k + 2, k + 1])
static func roda(m: Malha, mat: String, p: Vector2, r: float, y: float, c: Color) -> void:
	var sp := m._s(mat); var k := sp.v.size(); var cc := c.srgb_to_linear()
	if mat == "borda": cc = Color(1, 1, 1, 0.75)
	for i in 13: var v := p if i == 12 else p + Vector2(cos(TAU * i / 12), sin(TAU * i / 12)) * r; sp.v.append(Vector3(v.x, Mapa.sobre(v.x, v.y) + y, v.y)); sp.n.append(Vector3.UP); sp.c.append(cc if i < 12 or mat != "borda" else Color.WHITE); sp.t.append_array([1.0, 0.0, 0.0, 1.0]); sp.uv.append(v)
	for i in 12: sp.i.append_array([k + 12, k + i, k + (i + 1) % 12])

static func ruas(m: Malha, l: Array) -> void:
	for q in l:
		if q.has("praca"):
			continue # o marco zero: ver praca.gd
		if q.has("mu"): _muro(m, q); continue
		if q.pz: continue
		var t: int = q.t; var w: float = LARG[t]; var c := Color(0.92, 0.86, 0.78) if t < 4 else Color.WHITE; var y: float = [0, 0.03, 0.05, 0.08, 0.11, 0.12][t]
		for v in q.l:
			var t2: int = mini(t, v[1]); var w2: float = LARG[t2]
			if t2 >= 4: faixa(m, "cais" if t2 == 4 else "concreto", q.p, v[0], w2 + 3.2, y - 0.045, Color.WHITE)
			faixa(m, PISO[t2], q.p, v[0], w2, [0, 0.03, 0.05, 0.08, 0.11, 0.12][t2], c)
			if t2 == 5: var d: Vector2 = (v[0] - q.p); faixa(m, "cal", q.p + d * 0.3, q.p + d * 0.62, 0.13, 0.13, Color(0.9, 0.7, 0.2))
			var me: Vector2 = (q.p + v[0]) / 2
			if Mapa.tipo(me.x, me.y) < 2 or Mapa.tipo(q.p.x, q.p.y) < 2: _ponte(m, q.p, v[0], w2 + 1.0, t2)
		roda(m, PISO[t], q.p, w / 2, y + 0.002, c)
		if q.luz: var o: Vector2 = q.p + Vector2(w / 2 + 1.0, w / 2 + 0.6).rotated(0.0); m.T = Transform3D(Basis(), Vector3(o.x, Mapa.sobre(o.x, o.y), o.y)); Cidade._poste(m, q.luz)
		m.T = Transform3D.IDENTITY

static func _poste(m: Malha, n: int) -> void:
	if n < 3: Ruas.poste_antigo(m, Vector3.ZERO)
	else: Ruas.poste_novo(m, Vector3.ZERO, Vector3(-0.7, 0, -0.7))
static func _ponte(m: Malha, a: Vector2, b: Vector2, w: float, t: int) -> void:
	var d := (b - a).normalized(); var s := Vector2(-d.y, d.x) * w / 2; var mat := "tabua" if t < 4 else "pedra"
	for l in [1, -1]:
		var p: Vector2 = a + s * l; var q: Vector2 = b + s * l; var A := Vector3(p.x, Mapa.sobre(a.x, a.y), p.y); var Q := Vector3(q.x, Mapa.sobre(b.x, b.y), q.y)
		m.barra(mat, A + Vector3(0, 0.0, 0), Q + Vector3(0, 0.0, 0), 0.4, Color.WHITE, 0.9); m.barra(mat, A + Vector3(0, 0.85, 0), Q + Vector3(0, 0.85, 0), 0.22 if t < 4 else 0.4, Color.WHITE, 0.2 if t < 4 else 0.5)
		if Mapa.tipo(p.x, p.y) < 2: m.caixa(mat, Vector3(p.x, -7.0, p.y), Vector3(0.6, 8.6, 0.6) if t < 4 else Vector3(1.5, 8.6, 1.5), Color.WHITE, "fdet")
static func _muro(m: Malha, q: Dictionary) -> void:
	var pal: bool = q.mu == 2; var h := 3.2 if pal else (5.0 if q.mu else 1.6); var e := 0.35 if pal else (1.4 if q.mu else 3.0); var mat := "tabua" if pal else ("pedra" if q.mu or q.dq == 2 else "terra"); var p: Vector2 = q.p; var y := Mapa.altura(p.x, p.y)
	m.caixa(mat, Vector3(p.x, y - 1.5, p.y), Vector3(e * 1.5, h + 1.7, e * 1.5), Color.WHITE, "fdetc")
	for v in q.v: var a := Vector2(v[0], v[1]) * L; var b := p + a; var y2 := Mapa.altura(b.x, b.y); _pano(m, mat, Vector3(p.x, y, p.y), Vector3(b.x, y2, b.y), h, e)
static func _pano(m: Malha, mat: String, a: Vector3, b: Vector3, h: float, e: float) -> void:
	var s := (b - a).cross(Vector3.UP).normalized() * e / 2; var u := Vector3(0, h, 0); var k := Vector3(0, -1.5, 0); m.quad(mat, a + s + k, b + s + k, b + s + u, a + s + u); m.quad(mat, b - s + k, a - s + k, a - s + u, b - s + u); m.quad(mat, a + s + u, b + s + u, b - s + u, a - s + u)

func _via_pronta(t: Dictionary) -> void:
	for n in via_m.get(t.k, []): n.queue_free()
	via_m[t.k] = []; if t.m.sup.is_empty(): return
	var n := MeshInstance3D.new(); n.mesh = t.m.pronta(Materiais.de); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); via_m[t.k].append(n)

# ---------------------------------------------------------------- mata: três árvores por quadra de perto, uma de muito longe
var clareira := {}
func clareiras(l: Array) -> void: # sem árvores em volta de um marco
	clareira = {}
	for e in l:
		if e[1] == "arv" or e[1] == "ninhal": continue
		for y in range(-1, 2): for x in range(-1, 2): var i := int(e[0]) + y * Mapa.W + x; clareira[i] = true; mata_suja[Vector2i(Mapa.X(i) / 16, Mapa.Y(i) / 16)] = true
func _mata(k: Vector2i) -> void:
	for n in mata_m.get(k, []): n.queue_free()
	mata_m[k] = []; var D := {}; var W := Mapa.W; if mata.is_empty(): return
	for y in 16: for x in 16:
		var a := k.x * 16 + x; var b := k.y * 16 + y; if a >= W or b >= Mapa.H: continue
		var i := b * W + a
		if ocupa.has(i) and sab[i]: # árvore de quintal
			var c: Dictionary = pred[ocupa[i]]; var h := absf(fmod(sin(i * 12.9898) * 43758.5453, 1.0)); if c.k != "casa" or h > 0.42 or int(c.get("l", 1)) > 4: continue
			var g: Transform3D = lugar(c).t; var p := g * Vector3((h - 0.2) * 14.0, 0, -11.5 - h * 4.0); if ocupa.has(Mapa.quadra(p)) and int(pred[ocupa[Mapa.quadra(p)]].get("l", 1)) > 2 or not via_livre(p): continue
			var s := 0.42 + h * 0.75; var T := Transform3D(Basis(Vector3.UP, h * 40.0).scaled(Vector3.ONE * s), Vector3(p.x, Mapa.altura(p.x, p.z) - 0.1, p.z)); var v: int = [0, 1, 2, 3, 6, 7, 0, 2, 4, 3][int(h * 1000) % 10]
			for f in 2: if not D.has([v, f]): D[[v, f]] = []
			D[[v, 0]].append(T); D[[v, 1]].append(T); continue
		if clareira.has(i) or not mata[i] or not sab[i] or Mapa.ter[i] < 2: continue
		for q in 3:
			var h1 := fmod(sin(i * 12.9898 + q * 78.233) * 43758.5453, 1.0); var h2 := fmod(sin(i * 39.346 + q * 11.135) * 24634.6345, 1.0); var px := (a + 0.5 + h1 * 0.46) * L; var pz := (b + 0.5 + h2 * 0.46) * L; var e: int = [0, 1, 1, 0, 1, 0, 2, 1, 0, 3][absi(int(h1 * 1000.0)) % 10] if absf(h2) > 0.12 else 1; var v := e * 2 + (i + q) % 2; var s := 0.85 + absf(h1) * 0.55
			var T := Transform3D(Basis(Vector3.UP, h2 * TAU).scaled(Vector3(s, s * 1.08, s)), Vector3(px, Mapa.altura(px, pz) - 0.15, pz)); for f in ([0, 1] if q == 0 else [0]): var c := [v, f]; if not D.has(c): D[c] = []
			D[[v, 0]].append(T); if q == 0: D[[v, 1]].append(T.scaled_local(Vector3(1.35, 1.0, 1.35)))
	for c in D:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.instance_count = D[c].size(); for i in D[c].size(): mm.set_instance_transform(i, D[c][i])
		for g in ([[0, 0.0, 190.0], [1, 190.0, 620.0]] if c[1] == 0 else [[1, 620.0, 0.0]]):
			var m2 := mm if g[0] == 1 else mm.duplicate() as MultiMesh; m2.mesh = arv[c[0]][g[0]]; var n := MultiMeshInstance3D.new(); n.multimesh = m2; n.visibility_range_begin = g[1]; n.visibility_range_end = g[2]; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if g[0] == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); mata_m[k].append(n)

# ---------------------------------------------------------------- capim só em volta da câmera
func _solta_capim(i: int) -> void:
	if capim.has(i): for n in capim[i]: n.queue_free()
	capim.erase(i)
func _capim() -> void:
	if sab.size() < Mapa.W * Mapa.H: return
	var c := get_viewport().get_camera_3d(); if c == null or moitas.is_empty(): return
	var p := c.global_position + -c.global_basis.z * 6.0; var alto := p.y - Mapa.altura(p.x, p.z); var R := raio_capim if alto < raio_capim * 1.3 else 0.0
	for i in capim.keys(): var m := Mapa.meio(i); if Vector2(m.x - p.x, m.z - p.z).length() > R + 26.0: _solta_capim(i)
	if R <= 0.0: return
	var n := 0; var e := int(ceil(R / L)); var x0 := int(p.x / L); var y0 := int(p.z / L)
	for y in range(y0 - e, y0 + e + 1): for x in range(x0 - e, x0 + e + 1):
		if x < 0 or y < 0 or x >= Mapa.W or y >= Mapa.H: continue
		var i := y * Mapa.W + x; if capim.has(i) or Vector2((x + 0.5) * L - p.x, (y + 0.5) * L - p.z).length() > R + 10.0: continue
		capim[i] = []; if Mapa.ter[i] != 2 and Mapa.ter[i] != 3 or ocupa.has(i) or via_nos.has(i) and via_nos[i].t > 2 or not sab[i]: continue
		var r := RandomNumberGenerator.new(); r.seed = i; var A := PackedFloat32Array(); var A2 := PackedFloat32Array(); var rua: Dictionary = _perto(Vector2(x + 0.5, y + 0.5) * L, 15.0)
		for q in 1500:
			var px := (x + r.randf()) * L; var pz := (y + r.randf()) * L; var h := Mapa.altura(px, pz); if h < 0.75 + r.randf() * 0.4: continue
			if not rua.is_empty() and _na_rua(Vector2(px, pz), x, y): continue
			var o := Relevo.rn.get_noise_2d(px * 9, pz * 9); if o < -0.36: continue
			var s := r.randf_range(0.7, 1.35); var a := r.randf() * TAU; var ca := cos(a) * s; var sa := sin(a) * s; var v := PackedFloat32Array([ca, 0, sa, px, 0, s, 0, h - 0.03, -sa, 0, ca, pz]); if o > 0.30 and q % 3 == 0: A2.append_array(v)
			else: A.append_array(v)
		for t in 2: var b2: PackedFloat32Array = [A, A2][t]; if not b2.is_empty(): var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = moitas[t]; mm.instance_count = b2.size() / 12; mm.buffer = b2; var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat_capim; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi); capim[i].append(mi)
		n += 1; if n >= 2: return
func _na_rua(p: Vector2, x: int, y: int) -> bool:
	for b in range(y - 1, y + 2): for a in range(x - 1, x + 2):
		var v: Dictionary = via_nos.get(b * Mapa.W + a, {}); if v.is_empty(): continue
		for q in _vizinhos(v): if Geometry2D.get_closest_point_to_segment(p, v.p, q[0]).distance_to(p) < LARG[v.t] / 2 + (1.7 if v.t > 3 else 0.2): return true
	return false

# ---------------------------------------------------------------- selos e quem se move
func mostra_selos() -> void:
	for s in selos.get_children(): s.queue_free()
	for id in pred: var b: Dictionary = pred[id]; if b.has("hs"): var s := Sprite3D.new(); s.texture = load("res://texturas/selo.png"); s.billboard = BaseMaterial3D.BILLBOARD_ENABLED; s.fixed_size = true; s.pixel_size = 0.00016; s.shaded = false; s.position = lugar(b).t.origin + Vector3(0, receita(b).h + 2.5, 0); selos.add_child(s)

const NOMES := {"fera": {"onca": "Onça", "queixada": "Queixadas", "ataque": "Guerreiros", "forca": "Invasores"}, "tropa": {"": "Tropa"}, "expedicao": {"": "Expedição"}, "visita": {"": "Visitantes"}, "nau": {"": "Navio"}, "marcha": {"": "Tropa em marcha"}}
func _anda(l: Array) -> void:
	var vi := {}
	for a in l:
		vi[a[0]] = true; var x := float(a[4]) * L; var z := float(a[5]) * L; var agua := Mapa.tipo(x, z) < 2; var p := Vector3(x, maxf(Mapa.altura(x, z), 0.0), z)
		if not gente.has(a[0]): var n := Node3D.new(); var mi := MeshInstance3D.new(); mi.mesh = _figura(a[1], int(a[3])); n.add_child(mi); var t := Label3D.new(); var d: Dictionary = NOMES.get(a[1], {}); t.text = d.get(a[2], d.get("", a[1])); t.billboard = BaseMaterial3D.BILLBOARD_ENABLED; t.fixed_size = true; t.pixel_size = 0.0007; t.font_size = 26; t.outline_size = 10; t.position.y = 14.0 if a[1] == "nau" else 4.0; t.no_depth_test = true; n.add_child(t); n.position = p; add_child(n); gente[a[0]] = {n = n, p = p}
		var g: Dictionary = gente[a[0]]; if g.p != p: g.n.rotation.y = atan2(-(p - g.p).z, (p - g.p).x); g.p = p
	for k in gente.keys(): if not vi.has(k): gente[k].n.queue_free(); gente.erase(k)
func move(dt: float) -> void: for k in gente: gente[k].n.position = gente[k].n.position.lerp(gente[k].p, 1.0 - exp(-dt * 1.6))
func _figura(t: String, n: int) -> ArrayMesh:
	var k := [t, mini(n, 12)]; if figuras.has(k): return figuras[k]
	var m := Malha.new()
	if t == "nau": m = Navios.faz("caravela" if n % 3 == 1 else "nau")
	elif t == "fera": m = Bichos.faz("onca")
	else:
		for i in mini(n, 12): var o := Vector3((i % 4) * -1.1, 0, (i / 4) * 0.9 - 0.9); var c := Color(["#7a4a34", "#3f5a78", "#8a7a4a", "#5a6a4a"][i % 4]); m.torno("cal", o, [Vector2(0.16, 0), Vector2(0.24, 0.9), Vector2(0.22, 1.35), Vector2(0.08, 1.45)], 7, c); m.torno("cal", o + Vector3(0, 1.45, 0), [Vector2(0.0, 0), Vector2(0.12, 0.08), Vector2(0.12, 0.2), Vector2(0, 0.28)], 7, Color("#b98a68"))
	figuras[k] = m.pronta(Materiais.de); return figuras[k]

# ---------------------------------------------------------------- aldeias, áreas verdes, escolha com o cursor
var ald_n := []
func aldeias(l: Array, _al: PackedByteArray) -> void:
	ald_n = []
	for a in l:
		var m := Malha.new(); var r := RandomNumberGenerator.new(); r.seed = int(a.i); var c := Mapa.meio(int(a.i)); var n := clampi(int(a.p) / 12, 4, 9)
		for k in n:
			var an := TAU * k / n; var p := c + Vector3(cos(an), 0, sin(an)) * (7.5 + n * 0.9); p.y = Mapa.altura(p.x, p.z) - 0.2
			if Mapa.tipo(p.x, p.z) < 2: continue
			var s := r.randf_range(2.3, 3.3); m.T = Transform3D(Basis(Vector3.UP, -an).scaled(Vector3(1.0, 1.0, 1.6)), p); m.torno("palha", Vector3.ZERO, [Vector2(s, 0), Vector2(s * 0.96, s * 0.45), Vector2(s * 0.72, s * 0.95), Vector2(s * 0.36, s * 1.28), Vector2(0, s * 1.4)], 14, Color(0.92, 0.86, 0.76))
		m.T = Transform3D.IDENTITY; var mi := MeshInstance3D.new(); if not m.sup.is_empty(): mi.mesh = m.pronta(Materiais.de)
		var t := Label3D.new(); t.text = a.n; t.billboard = BaseMaterial3D.BILLBOARD_ENABLED; t.fixed_size = true; t.pixel_size = 0.0007; t.font_size = 26; t.outline_size = 10; t.no_depth_test = true; t.position = c + Vector3(0, 9, 0); mi.add_child(t); t.top_level = true; add_child(mi); mi.visible = false; ald_n.append([int(a.i), mi])

const VERDES := {"jardim": 5, "pracinha": 2, "parque": 14, "bosque": 5, "horto": 16, "parquelin": 9}
var verdes := {}
func _verde(b: Dictionary) -> void:
	var id := int(b.id); if verdes.has(id): verdes[id].queue_free(); verdes.erase(id)
	if arv.is_empty() or not VERDES.has(b.k) or b.ob > 0: return
	var no := Node3D.new(); add_child(no); verdes[id] = no; var cel: Array = b.get("c", [b.i]); var r := RandomNumberGenerator.new(); r.seed = id; var c := Vector2.ZERO; for j in cel: c += Vector2(Mapa.X(int(j)) + 0.5, Mapa.Y(int(j)) + 0.5) * L / cel.size()
	var m := Malha.new(); var R := sqrt(cel.size()) * L * 0.5
	if b.k in ["jardim", "pracinha", "parque", "parquelin"]:
		for v in 4: var d := Vector2.from_angle(v * PI / 4); Cidade.faixa(m, "saibro" if Materiais.M.has("saibro") else "terra", c - d * R * 0.92, c + d * R * 0.92, 1.8, 0.07, Color(1.0, 0.94, 0.86))
		Cidade.roda(m, "cais", c, minf(R * 0.4, 6.0), 0.1, Color.WHITE); m.T = Transform3D(Basis(), Vector3(c.x, Mapa.altura(c.x, c.y) + 0.1, c.y)); m.torno("cantaria", Vector3.ZERO, [Vector2(1.7, 0), Vector2(1.7, 0.55), Vector2(1.45, 0.55), Vector2(1.45, 0.3), Vector2(0.3, 0.3), Vector2(0.22, 1.5), Vector2(0.7, 1.7), Vector2(0, 1.75)], 16, Color("#e8dfd0")); m.T = Transform3D.IDENTITY
		var mi := MeshInstance3D.new(); mi.mesh = m.pronta(Materiais.de); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 700.0; no.add_child(mi)
	for k in VERDES[b.k]:
		var j := int(cel[k % cel.size()]); var p := (Vector2(Mapa.X(j), Mapa.Y(j)) + Vector2(r.randf_range(0.12, 0.88), r.randf_range(0.12, 0.88))) * L; if p.distance_to(c) < 5.0: p = c + (p - c).normalized() * 5.5
		var v := r.randi() % arv.size()
		for g in [[0, 0.0, 190.0], [1, 190.0, 0.0]]: var t := MeshInstance3D.new(); t.mesh = arv[v][g[0]]; t.visibility_range_begin = g[1]; t.visibility_range_end = g[2]; t.position = Vector3(p.x, Mapa.altura(p.x, p.y) - 0.1, p.y); t.rotation.y = r.randf() * TAU; t.scale = Vector3.ONE * r.randf_range(0.8, 1.1); no.add_child(t)

func acha(o: Vector3, d: Vector3) -> int: # quadra do prédio que a linha de visão toca primeiro
	var t := maxf(0.0, (o.y - 150.0) / -d.y) if d.y < 0 else 0.0
	for k in 900:
		var p := o + d * t; var h := Mapa.altura(p.x, p.z); if p.y < h: return -1
		var i := Mapa.quadra(p); if i >= 0 and ocupa.has(i): var b: Dictionary = pred[ocupa[i]]; if b.k != "roca" and p.y - h < (receita(b).h if not VERDES.has(b.k) else 3.0): return i
		t += 1.4
	return -1
func refaz_faixas() -> void: for k in blocos: _faixas(blocos[k])
func trabalhando() -> bool:
	if not roca_s.is_empty() or not tarefas.is_empty() or not via_suja.is_empty() or not mata_suja.is_empty(): return true
	for k in blocos:
		var b: Dictionary = blocos[k]; var d := Vector2((k.x + 0.5) * B * L - olho.x, (k.y + 0.5) * B * L - olho.z).length(); if b.feito.get(0, -1) != b.v or (d < raio_longe + 40 and b.feito.get(1, -1) != b.v) or (d < raio_perto + 60 and b.feito.get(2, -1) != b.v): return true
	return false

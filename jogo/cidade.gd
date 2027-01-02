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
func _exit_tree() -> void: # sair com prédio pela metade prendia o programa aberto
	for t in tarefas: WorkerThreadPool.wait_for_task_completion(t.id)
	tarefas.clear()
func limpa() -> void:
	espera()
	for c in get_children(): if c != selos and c != bandos and c != naval: c.queue_free() # os dois servem a todas as partidas
	bandos.limpa(); naval.limpa(); santo = {}; monturo = {}; santo_n = []
	pred = {}; blocos = {}; via_nos = {}; via_m = {}; mata_m = {}; capim = {}; ocupa = {}; mata_suja = {}; via_suja = {}; verdes = {}; arb = {}; elev = {}; elev_c = {}; ald_n = []; com_n = []; praca_n = null; praca_nv = 0; roca_m = {}; roca_s = {}; clareira = {}; mata = PackedByteArray(); sab = PackedByteArray(); mostra_selos(); lampadas = []
	if arv.is_empty(): prepara()
func espera() -> void:
	for t in tarefas: WorkerThreadPool.wait_for_task_completion(t.id)
	tarefas = []

func prepara() -> void: # árvores e moitas, feitas uma vez
	for k in Materiais.M: Materiais.de(k)
	for k in ["fachada", "guarda", "vidro", "vidro_alto", "vidro_loja", "vidro_antigo"]: Materiais.de(k)
	var J := []; for e in ["mangueira", "oiti", "ipe", "palmeira", "poda_bola", "poda_sol", "poda_cubo"]: for v in 2: for q in [0.3, 0.1]: J.append([e, v + 5, q])
	var R := []; R.resize(J.size()); var g := WorkerThreadPool.add_group_task(func(i): var m := Malha.new(); Arvore.constroi(m, J[i][0], J[i][1], J[i][2]); R[i] = m, J.size()); WorkerThreadPool.wait_for_group_task_completion(g)
	for i in range(0, J.size(), 2): arv.append([R[i].pronta(Materiais.de), R[i + 1].pronta(Materiais.de)])
	moitas = [Plantas.moita(10, 0.22, 0.0046, 0.18, 3, 0.0, 1), Plantas.moita(16, 0.8, 0.0064, 0.2, 3, 0.25, 2)]; mat_capim = ShaderMaterial.new(); mat_capim.shader = load("res://shaders/capim.gdshader")

const SENT := [Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1)]
var aves := {}
var arb := {} # quadras de rua arborizada
var elev := {}; var elev_c := {} # viadutos de avenida, e a que viaduto pertence cada quadra
func _elevados(l: Array) -> void:
	var novo := {}
	for e in l: novo[int(e[0])] = {id = int(e[0]), h = int(e[1]) > 0, a = int(e[2]), b = int(e[3]), m = int(e[4]), f = int(e[5]), y = int(e[6]), x = e[7]}
	for k in elev.keys(): if str(novo.get(k, "")) != str(elev[k].v): _toca_elev(elev[k].v); elev[k].n.queue_free(); elev.erase(k)
	for k in novo: if not elev.has(k): var n := MeshInstance3D.new(); n.mesh = Elevado.faz(novo[k]).pronta(Materiais.de); add_child(n); elev[k] = {v = novo[k], n = n}; _toca_elev(novo[k])
	elev_c = {}; for k in elev: for i in _quadras_elev(elev[k].v): elev_c[i] = elev[k].v
func _quadras_elev(v: Dictionary) -> Array:
	var o := []
	for s in range(v.a, v.b + 1): for p in [v.m - 1, v.m]: o.append(p * Mapa.W + s if v.h else s * Mapa.W + p)
	return o
func _toca_elev(v: Dictionary) -> void: for i in _quadras_elev(v): _suja_ave(i)
func _suja_ave(i: int) -> void:
	_suja_via(i); for y in [-2, 0, 2]: for x in [-2, 0, 2]: var k := Vector2i((Mapa.X(i) + x) / 16, (Mapa.Y(i) + y) / 16); via_suja[k] = true; mata_suja[k] = true
func contramao(i: int, j: int) -> bool: # de i para j, na mesma avenida, contra o sentido da pista
	if not aves.has(i) or not aves.has(j) or aves[i].p == j: return false
	var v := Vector2(Mapa.X(j) - Mapa.X(i), Mapa.Y(j) - Mapa.Y(i)); return v.dot(SENT[aves[i].d]) < 0 or (aves[i].d % 2 == aves[j].d % 2 and v.dot(SENT[aves[j].d]) < 0)
func _miolo(i: int) -> bool: # o meio do cruzamento de duas avenidas é pista, não ilha
	var W := Mapa.W; for j in [i + 1, i + W, i + W + 1]: if not via_nos.has(j) or via_nos[j].t < 4 or aves.has(j): return false
	return aves.has(i - 1) or aves.has(i + 2) or aves.has(i - W) or aves.has(i + 2 * W)
static func _alto(p: Vector2, y: float) -> Vector3: return Vector3(p.x, Mapa.sobre(p.x, p.y) + y, p.y)
func _canteiro(i: int) -> Dictionary: # só a pista de número menor desenha, para não repetir
	var a: Dictionary = aves[i]; if i > a.p or elev_c.has(i): return {}
	var u: Vector2 = SENT[a.d]; var o := {c = a.c, u = u, m = (via_nos[i].p + via_nos[a.p].p) / 2, ab = a.ab, x = i, t = mini(via_nos[i].t, via_nos[a.p].t)}
	for s in [1, -1]: var j: int = i + int(u.x) * s + int(u.y) * s * Mapa.W; o["f%d" % s] = aves.has(j) and aves[j].d == a.d and not aves[j].ab; o["r%d" % s] = via_nos.has(j) and via_nos[j].t > 2
	if a.c: for k in [2, 3, 4]: # o corredor atravessa o cruzamento e continua do outro lado
		var j: int = i + (int(u.x) + int(u.y) * Mapa.W) * k; if not o.f1 and aves.has(j) and aves[j].d == a.d and aves[j].c == a.c: o.passa = k - 1; break
	o.par = posmod(Mapa.X(i) if a.d % 2 == 0 else Mapa.Y(i), 8); return o
var portoes := {}; var fossos := {} # vindos das regras: [quadra, 1 ou 2] e [quadra, direção de fora]
static func bl(i: int) -> Vector2i: return Vector2i(Mapa.X(i) / B, Mapa.Y(i) / B)

# ---------------------------------------------------------------- novidades vindas das regras
func recebe(m: Dictionary) -> void:
	var W := Mapa.W
	for q in ["road", "muro", "luz", "dq"]:
		if not m.has(q): continue
		var n := Marshalls.base64_to_raw(m[q]); var v: PackedByteArray = get(q); set(q, n); if q == "road": Mapa.rua = n
		if q == "road" or v == n: continue
		for i in n.size(): if n[i] != (v[i] if i < v.size() else 0): _suja_muro(i) # muro, luz e dique também existem longe das ruas
	for q in [["gat", portoes], ["fos", fossos]]:
		if not m.has(q[0]): continue
		var D: Dictionary = q[1]; var an := D.duplicate(); D.clear(); for e in m[q[0]]: D[int(e[0])] = e
		for i in an: if not D.has(i) or str(D[i]) != str(an[i]): _suja_muro(i)
		for i in D: if not an.has(i): _suja_muro(i)
		uso_sujo = true
	if m.has("ave"): # avenida: [quadra, sentido, par, canteiro, aberto]
		var an := aves.duplicate(); aves = {}; for e in m.ave: aves[int(e[0])] = {d = int(e[1]), p = int(e[2]), c = int(e[3]), ab = int(e[4]) > 0}
		for i in an: if str(aves.get(i, "")) != str(an[i]): _suja_ave(i)
		for i in aves: if not an.has(i): _suja_ave(i)
	if m.has("arb"):
		var an := arb; arb = {}; for e in m.arb: arb[int(e)] = true
		for i in an: if not arb.has(i): _suja_ave(i)
		for i in arb: if not an.has(i): _suja_ave(i)
	if m.has("vdt"): _elevados(m.vdt)
	centro = int(m.cen); praca = int(m.pz); quinas = []
	if praca: var c := (Vector2(Mapa.X(centro), Mapa.Y(centro)) + Vector2(0.5, 0.5)) * L; for q in [Vector2(-2, -2), Vector2(2, -2), Vector2(2, 2), Vector2(-2, 2)]: quinas.append(c + q * L)
	if m.has("sab"): var n := Marshalls.base64_to_raw(m.sab); _suja_mata(sab, n); sab = n
	_praca(int(m.get("pn", 1)))
	if m.has("mata"): var n := Marshalls.base64_to_raw(m.mata); _suja_mata(mata, n); mata = n
	if m.has("vias"): _vias(m.vias)
	for id in m.get("fora", []): _tira(int(id))
	for b in m.get("B", []): _tira(int(b.id)); _poe(b)
	if m.has("B") or m.has("fora"): mostra_selos()
	ano = int(m.ano); if m.has("B") or m.has("fora") or m.has("vias"): uso_sujo = true
	if m.has("alds"): aldeias(m.alds)
	if m.has("com"): comunidades(m.com)
	if m.has("sab"): for a in ald_n: a[1].visible = sab[a[0]] > 0
	_santo(m); _anda(m.get("an", []))

var praca_n: Node3D; var praca_nv := 0; var praca_f := 0
func _praca(nv: int) -> void: # refeita quando a praça sobe de nível
	if not praca or arv.is_empty() or (praca_n and praca_nv == nv): return
	if praca_n: praca_n.queue_free()
	praca_nv = nv; praca_n = Praca.faz(nv, Mapa.meio(centro), arv); add_child(praca_n); uso_sujo = true
var ano := 1750; var uso_sujo := false; var uso_t := 0; var mapa: Mapa
func _uso() -> void: # chão batido em volta das casas; calçamento onde a cidade é densa
	uso_sujo = false; uso_t = Time.get_ticks_msec(); var W := Mapa.W; var d := PackedByteArray(); d.resize(W * Mapa.H * 2)
	for j in ocupa:
		var b: Dictionary = pred[ocupa[j]]; if b.k == "roca" or VERDES.has(b.k): continue
		var l := int(b.get("l", 1)); d[j * 2] = clampi(70 + l * 22 + (30 if b.k != "casa" else 0), 0, 190); d[j * 2 + 1] = 0 if int(b.y) < 1860 else clampi((l - 2) * 60 + (120 if b.k == "venda" else 0), 0, 255)
		if ano >= 1890 and _rua_calcada(j): d[j * 2 + 1] = 255 # cidade moderna: calçada até a parede, sem beirada de grama
	for i in via_nos: var t: int = via_nos[i].t; d[i * 2] = maxi(d[i * 2], [0, 15, 25, 45, 80, 80][t]); d[i * 2 + 1] = maxi(d[i * 2 + 1], [0, 0, 0, 0, 255 if ano >= 1890 else 70, 255 if ano >= 1890 else 130][t])
	for i in fossos: d[i * 2] = maxi(d[i * 2], 150)
	if praca: # o largo: terra batida no começo, quase tudo calçado depois
		for y in range(-2, 3): for x in range(-2, 3): var j := centro + y * W + x; if j >= 0 and j < W * Mapa.H: d[j * 2] = maxi(d[j * 2], (225 if maxi(absi(x), absi(y)) < 2 else 95) if praca_nv < 2 else 60)
		if praca_nv > 2: for y in range(-3, 4): for x in range(-3, 4): var j := centro + y * W + x; if j >= 0 and j < W * Mapa.H and _rua_calcada(j): d[j * 2 + 1] = 255 # em volta do anel, calçada
	mapa.uso(d)
func _rua_calcada(i: int) -> bool:
	for y in range(-1, 2): for x in range(-1, 2): var j := i + y * Mapa.W + x; if via_nos.has(j) and via_nos[j].t > 3: return true
	return false
func _suja_mata(a: PackedByteArray, b: PackedByteArray) -> void:
	for i in b.size(): if a.size() != b.size() or a[i] != b[i]: mata_suja[Vector2i(Mapa.X(i) / 16, Mapa.Y(i) / 16)] = true; _solta_capim(i)

func _vias(l: Array) -> void:
	var novo := {}
	for v in l: novo[int(v[0])] = {t = int(v[1]), p = Vector2(v[2], v[3]) * L, a = v[4]}
	for i in novo: if not via_nos.has(i) or via_nos[i].t != novo[i].t or via_nos[i].p != novo[i].p or via_nos[i].a != novo[i].a: _suja_via(i)
	for i in via_nos: if not novo.has(i): _suja_via(i)
	via_nos = novo; via_viz = {}; if mapa: mapa.dono(novo, road)
	for i in novo: for j in novo[i].a: var k := int(j); if novo.has(k): via_viz.get_or_add(i, []).append(k); via_viz.get_or_add(k, []).append(i)
func _trapiche(t: Transform3D, tam: Vector2) -> Array: # do lote até a água mais próxima: começo e fim, no espaço do prédio
	var c := t * Vector3(0, 0, -tam.y / 2); var melhor := 60.0; var u := Vector2.ZERO
	for a in 32:
		var v := Vector2.from_angle(TAU * a / 32)
		for k in range(3, 24):
			var q := Vector2(c.x, c.z) + v * k * 1.5
			if Mapa.tipo(q.x, q.y) < 2 and Mapa.altura(q.x, q.y) < -0.35:
				if k * 1.5 < melhor: melhor = k * 1.5; u = v
				break
	if u == Vector2.ZERO: return []
	var a0 := Vector2(c.x, c.z) + u * maxf(melhor - 6.0, 2.0); var b0 := Vector2(c.x, c.z) + u * (melhor + 9.0); var inv := t.affine_inverse(); return [inv * Vector3(a0.x, 0.95, a0.y), inv * Vector3(b0.x, 0.95, b0.y)]
func _deque(t: Transform3D, tam: Vector2) -> Dictionary: # plataforma do porto fluvial: ao longo do lado do lote que dá para o rio. Tudo no espaço do prédio
	var melhor := {}; var nota := -INF
	for l in 4:
		var n: Vector2 = [Vector2(0, -1), Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1)][l]; var w: float = tam.x if l in [0, 3] else tam.y; var meia: float = tam.y / 2 if l in [0, 3] else tam.x / 2; var c := Vector2(0, -tam.y / 2) + n * meia; var s := Vector2(-n.y, n.x); var D := []
		for a in 9:
			for k in 40:
				var q := c + s * w * (a / 8.0 - 0.5) + n * (k * 0.5 - 3.0); var p := t * Vector3(q.x, 0, q.y)
				if Mapa.tipo(p.x, p.z) < 2 and Mapa.altura(p.x, p.z) < -0.35: D.append(k * 0.5 - 3.0); break
		if D.size() < 3: continue
		D.sort(); var d: float = D[D.size() / 2]; var v := D.size() * 3.0 - d - l * 0.5
		if v > nota: nota = v; melhor = {c = c, n = n, w = w, d = clampf(d, 0.8, 14.0), y = clampf(t.origin.y, 1.0, 1.7) - t.origin.y, fundo = -t.origin.y - 3.8}
	return melhor
func _suja_muro(i: int) -> void:
	for y in [-1, 1]: for x in [-1, 1]: via_suja[Vector2i((Mapa.X(i) + x) / 16, (Mapa.Y(i) + y) / 16)] = true
	_solta_capim(i)
func _suja_via(i: int) -> void:
	for y in [-1, 1]: for x in [-1, 1]: via_suja[Vector2i((Mapa.X(i) + x) / 16, (Mapa.Y(i) + y) / 16)] = true
	for y in range(-1, 2): for x in range(-1, 2): # prédios em volta voltam a procurar a frente
		var j := i + y * Mapa.W + x
		if ocupa.has(j): var b: Dictionary = pred.get(ocupa[j], {}); if not b.is_empty() and not b.has("c"): b.erase("lugar"); _suja(bl(int(b.i)))
		_solta_capim(j)

func _tira(id: int) -> void:
	if not pred.has(id): return
	var b: Dictionary = pred[id]; for j in b.get("c", [b.i]): if ocupa.get(int(j)) == id: ocupa.erase(int(j))
	var k := bl(int(b.i)); if blocos.has(k): blocos[k].ids.erase(id)
	_suja(k); pred.erase(id); _suja_quintal(int(b.i)); if b.k == "roca": _viz_roca(int(b.i))
	if verdes.has(id): verdes[id].queue_free(); verdes.erase(id)
func _poe(b: Dictionary) -> void:
	var id := int(b.id); pred[id] = b
	for j in b.get("c", [b.i]): ocupa[int(j)] = id; _solta_capim(int(j))
	var k := bl(int(b.i)); if not blocos.has(k): blocos[k] = {ids = [], v = 0, feito = {}, nos = {}}
	blocos[k].ids.append(id); _suja(k); _suja_quintal(int(b.i)); _verde(b)
	if b.k == "roca": _viz_roca(int(b.i))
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
		if b.k in ["fortemar", "barra", "bateria"] and not b.has("g") and not b.has("ga"): # sem giro escolhido, os canhões olham para a água
			var mr := Vector2.ZERO; var q0 := Mapa.quadra(Vector3(c.x, 0, c.y)); for y in range(-7, 8): for xx in range(-7, 8): var X := Mapa.X(q0) + xx; var Y := Mapa.Y(q0) + y; if X >= 0 and Y >= 0 and X < Mapa.W and Y < Mapa.H and Mapa.ter[Y * Mapa.W + X] == 0: mr += Vector2(xx, y).normalized()
			if mr.length() > 1.0: var na := PI / 2 * roundf(atan2(-mr.x, -mr.y) / (PI / 2)); if absf(sin(na - ang)) > 0.71: var q := w; w = h; h = q
			if mr.length() > 1.0: ang = PI / 2 * roundf(atan2(-mr.x, -mr.y) / (PI / 2))
		if b.has("ga"): # giro escolhido pelo jogador
			if absf(sin(float(b.ga) - ang)) > 0.71: var q := w; w = h; h = q
			ang = float(b.ga)
		tam = Vector2(w, h) - Vector2(1.6, 1.6); var fr := Basis(Vector3.UP, ang) * Vector3(0, 0, tam.y / 2 - 0.4); o = {c = Vector3(c.x, 0, c.y) + fr, a = ang}
	else:
		var c := (Vector2(Mapa.X(i), Mapa.Y(i)) + Vector2(0.5, 0.5)) * L; var f := _perto(c, 27.0)
		if b.has("ga"): var a := float(b.ga); o = {c = Vector3(c.x + sin(a) * 5.2, 0, c.y + cos(a) * 5.2), a = a}; tam = Vector2(L - 1.0, 10.6)
		elif f.has("n"): var n: Vector2 = f.n; var av := clampf(f.d - LARG[f.t] / 2 - (1.9 if f.t > 3 else 0.7), 0.6, 6.4); o = {c = Vector3(c.x + n.x * av, 0, c.y + n.y * av), a = atan2(n.x, n.y)}; tam = Vector2(L - 0.1, minf(10.6, av + 5.8))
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

const TELHAS := [Color(1.0, 0.92, 0.84), Color(1.12, 0.98, 0.86), Color(0.80, 0.74, 0.70), Color(0.60, 0.60, 0.56), Color(0.94, 0.72, 0.60), Color(1.02, 1.02, 0.94), Color(0.72, 0.62, 0.55), Color(0.86, 0.84, 0.74)] # telha nova, queimada, com limo, desbotada: uma cor por prédio
static func _tinge(m: Malha, k: String, de: int, c: Color) -> void:
	if not m.sup.has(k): return
	var s: Malha.Sup = m.sup[k]; for i in range(de, s.c.size()): var x := s.c[i]; s.c[i] = Color(x.r * c.r, x.g * c.g, x.b * c.b, x.a)
static func ergue(m: Malha, L2: Array, nivel: int) -> void: # nivel 2 perto, 1 longe, 0 caixa
	for q in L2: var n1: int = m.sup["telha"].c.size() if m.sup.has("telha") else 0; var n2: int = m.sup["telha_solta"].c.size() if m.sup.has("telha_solta") else 0; var n3: int = m.sup["palha"].c.size() if m.sup.has("palha") else 0; _ergue(m, q, nivel); var c: Color = TELHAS[int(absf(sin(float(q.id) * 12.9898)) * 9973.0) % TELHAS.size()]; _tinge(m, "telha", n1, c * Color(0.60, 0.70, 0.78)); _tinge(m, "telha_solta", n2, c); _tinge(m, "palha", n3, Color(1.0, 0.86, 0.62))
static func _ergue(m: Malha, q: Dictionary, nivel: int) -> void:
	m.T = q.t
	var r: Dictionary = q.r
	if q.ob: Comum.obra(m, minf(r.w, 30.0), minf(r.p, 24.0), clampf(r.h * 0.6, 2.5, 14.0), q.id); return
	if nivel == 0 and r.classe != Publicos and r.classe != Ranchos and r.classe != Colonia: Familias.simples(m, r, q.mod); return
	var d: Dictionary = r.d.duplicate(true); if nivel == 1: d.longe = true; d.sombra = true
	if nivel == 0: d.longe = true; d.caixao = true
	d.rm = q.get("rm", "")
	m.caixa("pedra", Vector3(0, -2.6, -r.p / 2 + 0.05), Vector3(r.w * 0.98, 2.62, r.p * 0.97), Color.WHITE, "fdet"); r.classe.constroi(m, d)
	if nivel and q.get("tp", "") != "": var rn := RandomNumberGenerator.new(); rn.seed = int(q.id) * 17; m.T = q.t; Oficio.coisas(m, q.tp, minf(r.w, 10.4), r.p, rn, nivel < 2) # quem vive da pesca ou da roça mostra isso no terreiro
	if nivel and q.get("rm", "") != "": var rr := RandomNumberGenerator.new(); rr.seed = int(q.id) * 29; m.T = q.t; Ramo.poe(m, q.rm, minf(r.w, 12.0), q.ano, rr, nivel < 2, r.classe == Casario)
	m.T = q.t; borda(m, q.t, r.w, r.p, q.id, nivel < 2, q.get("piso", false)) if nivel else null

static var lotes := true # quintais completos; dá para desligar em Gráficos
func _mora(i: int) -> Dictionary: # casa ou loja que tem quintal
	if not lotes or not ocupa.has(i): return {}
	var b: Dictionary = pred[ocupa[i]]; return b if b.k in ["casa", "venda"] and not b.has("c") and not b.has("et") and b.ob == 0 and int(b.y) >= Quintal.DESDE else {}
func _em_volta(k: Vector2i) -> Dictionary: # o que o quintal das casas deste bloco precisa saber: vizinhos, quadras livres e ruas
	var v := {casas = [], livre = {}, ruas = []}; var W := Mapa.W; var tem := false
	for id in blocos[k].ids: if not _mora(int(pred[id].i)).is_empty(): tem = true; break
	if not tem: return v
	for y in range(k.y * B - 4, k.y * B + B + 4): for x in range(k.x * B - 4, k.x * B + B + 4):
		if x < 1 or y < 1 or x >= W - 1 or y >= Mapa.H - 1: continue
		var i := y * W + x; var b := _mora(i)
		if not b.is_empty():
			var q := receita(b); var l: Dictionary = lugar(b); var so := 0; for d in [1, -1, W, -W]: if ocupa.has(i + d): so += 1
			var rd := int(b.get("rd", 1 if int(b.get("l", 1)) > 2 else 0)); v.casas.append({id = int(b.id), i = i, t = l.t, w = float(q.w), p = float(q.p), k = b.k, l = int(b.get("l", 1)), y = int(b.y), rd = rd, meu = bl(i) == k, lado = 5.0 if so == 0 else 3.2, fundo = [10.0, 13.0, 14.0][rd], frente = 4.6 if b.k == "casa" and int(b.y) >= 1850 and int(b.get("l", 1)) < 5 and fmod(absf(sin(float(b.id) * 7.13)) * 619.0, 1.0) < 0.7 else 0.3})
		elif via_nos.has(i):
			if via_nos[i].t < 3 and Mapa.ter[i] in [2, 3] and not (praca and maxi(absi(x - Mapa.X(centro)), absi(y - Mapa.Y(centro))) < 3): v.livre[i] = true # beira de trilha é fundo de quintal
			for j in via_nos[i].a: if via_nos.has(int(j)): v.ruas.append([via_nos[i].p, via_nos[int(j)].p, LARG[mini(via_nos[i].t, via_nos[int(j)].t)] / 2 + ((2.5 if arb.has(i) else 1.7) if via_nos[i].t > 3 else 0.3)])
		elif not ocupa.has(i) and Mapa.ter[i] in [2, 3] and sab[i] and not mata[i] and not muro[i] and not dq[i] and not fossos.has(i) and not santo.has(i) and not monturo.has(i) and not clareira.has(i) and not (praca and maxi(absi(x - Mapa.X(centro)), absi(y - Mapa.Y(centro))) < 3): v.livre[i] = true
	return v
func _suja_quintal(i: int) -> void: # o que muda numa quadra mexe no quintal das casas em volta, às vezes em outro bloco
	var k0 := bl(i); var f := {}
	for y in range(-3, 4): for x in range(-3, 4): var j := i + y * Mapa.W + x; var k := bl(j); if k != k0 and not f.has(k) and not _mora(j).is_empty(): f[k] = true; _suja(k)
func _lista(k: Vector2i) -> Array:
	var o := []
	for id in blocos[k].ids:
		var b: Dictionary = pred[id]
		if b.k == "roca": continue
		if b.k in ["jardim", "pracinha", "parque", "bosque", "horto", "parquelin", "lampiao", "rede", "encan"]: continue # áreas verdes: ver _verdes
		if b.k == "pesca" and not b.has("trap"): b.trap = true; var rc := receita(b); rc.d.trap = _trapiche(lugar(b).t, lugar(b).tam)
		if b.k == "fluvial" and not b.has("trap"): b.trap = true; var rf := receita(b); rf.d.deque = _deque(lugar(b).t, lugar(b).tam)
		o.append({tp = "" if b.k != "casa" or b.has("rs") else ("pesca" if b.has("pe") else ("roca" if b.has("ru") else "")), k = b.k, rm = str(b.get("rm", "")) if not b.has("rs") else "", ano = int(b.y), t = lugar(b).t, r = receita(b), ob = b.ob > 0, id = id, mod = int(b.y) > 1938, piso = int(b.y) >= 1900 and int(b.get("l", 1)) > 2})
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
		"bloco": var k: Vector2i = alvo[1]; var q: int = alvo[2]; var l := _lista(k); var viz := _em_volta(k); var m := Malha.new(); tarefas.append({nome = [k, q], v = blocos[k].v, m = m, id = WorkerThreadPool.add_task(func(): Cidade.ergue(m, l, q); Quintal.faz(m, viz, q)), fim = _bloco_pronto})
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
func _campo(i: int) -> Array: # até onde a roça ou o pasto desta quadra pode ir: x0, z0, x1, z1 a partir do meio. Rua larga, torta ou com calçada toma um pedaço
	var c := Mapa.meio(i); var R := [-6.0, -6.0, 6.0, 6.0]; var o := Vector2(c.x, c.z)
	for y in range(-1, 2): for x in range(-1, 2):
		var j := i + y * Mapa.W + x; if not via_nos.has(j): continue
		for v in via_viz.get(j, []):
			var t: int = mini(via_nos[j].t, via_nos[v].t); var h: float = LARG[t] / 2 + (0.2 if t < 3 else (0.7 if t == 3 else (2.55 if arb.has(j) and arb.has(v) else 1.75))); var a: Vector2 = via_nos[j].p - o; var b: Vector2 = via_nos[v].p - o; var n := 1 + int(a.distance_to(b) / 1.5)
			for e in n + 1:
				var p := a.lerp(b, e / float(n)); if p.x + h <= R[0] or p.x - h >= R[2] or p.y + h <= R[1] or p.y - h >= R[3]: continue
				var perde := [p.x + h - R[0], p.y + h - R[1], R[2] - p.x + h, R[3] - p.y + h]; var q := 0 # recua o lado que perde menos
				for g in range(1, 4): if perde[g] < perde[q]: q = g
				R[q] = [p.x + h, p.y + h, p.x - h, p.y - h][q]
	return R
func _rocas(k: Vector2i) -> void:
	for n in roca_m.get(k, []): n.queue_free()
	roca_m[k] = []; if not blocos.has(k): return
	var D := {}
	for id in blocos[k].ids:
		var b: Dictionary = pred[id]; if b.k != "roca": continue
		var i := int(b.i); var p := Mapa.meio(i); var e := 5.0; var R := _campo(i); if R[2] - R[0] < 3.6 or R[3] - R[1] < 3.6: continue # sobra estreita fica em grama
		var cx: float = p.x + (R[0] + R[2]) / 2; var cz: float = p.z + (R[1] + R[3]) / 2; var n := Vector3(Mapa.altura(p.x - e, p.z) - Mapa.altura(p.x + e, p.z), 2 * e, Mapa.altura(p.x, p.z - e) - Mapa.altura(p.x, p.z + e)).normalized(); var talhao := (Mapa.X(i) / 5) * 31 + Mapa.Y(i) / 4 * 17
		var c := [Lavouras.tipo(b.get("cul", "ali"), talhao), i % 2]; var T := Transform3D(Basis(Quaternion(Vector3.UP, n)) * Basis.from_scale(Vector3((R[2] - R[0]) / 12.0, 1, (R[3] - R[1]) / 12.0)) * Basis(Vector3.UP, PI / 2 * (talhao % 2) + PI * (i % 3 / 2)), Vector3(cx, Mapa.altura(cx, cz) + 0.04, cz)); if not D.has(c): D[c] = []
		D[c].append(T)
	for c in D: for q in [[2, 0.0, 78.0], [1, 78.0, 250.0], [0, 250.0, 0.0]]:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = roca(c[0], c[1], q[0]); mm.instance_count = D[c].size(); for i in D[c].size(): mm.set_instance_transform(i, D[c][i])
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.visibility_range_begin = q[1]; n.visibility_range_end = q[2]; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q[0] == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); roca_m[k].append(n)
	_cerca(k)

# ---------------------------------------------------------------- cerca do pasto: só na borda do conjunto, com uma porteira para a rua
func _pas(i: int) -> bool: return ocupa.has(i) and pred.has(ocupa[i]) and pred[ocupa[i]].get("cul", "") == "pas"
func _viz_roca(i: int) -> void: # a cerca do pedaço vizinho do mapa também muda
	for d in [1, -1, Mapa.W, -Mapa.W]: var k := bl(i + d); if k != bl(i) and blocos.has(k): roca_s[k] = true
func _porteira(i0: int, visto: Dictionary) -> Array: # [quadra, lado] do melhor lugar para a porteira deste pasto
	var g := [i0]; visto[i0] = true; var n := 0; var me := [-1, Vector2i.ZERO]; var nota := -INF
	while n < g.size():
		var i: int = g[n]; n += 1
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var j: int = i + d.x + d.y * Mapa.W
			if _pas(j): if not visto.has(j): visto[j] = true; g.append(j)
			else:
				var v := -float(i % 97) * 0.001; for q in [1, 2, 3]: if via_nos.has(i + (d.x + d.y * Mapa.W) * q): v += 4.0 - q; break
				if ocupa.has(j) and pred[ocupa[j]].k == "fazenda": v += 2.0
				if v > nota: nota = v; me = [i, d]
	return me
func _cerca(k: Vector2i) -> void:
	var cel := []; for id in blocos[k].ids: var b: Dictionary = pred[id]; if b.k == "roca" and b.get("cul", "") == "pas": cel.append(int(b.i))
	if cel.is_empty(): return
	var visto := {}; var por := {}; for i in cel: if not visto.has(i): var q := _porteira(i, visto); por[q[0]] = q[1]
	var m := Malha.new(); var arame := ano >= 1890; var pau := Color(0.66, 0.56, 0.46); var mat := "tora" if not arame else "madeira"
	for i in cel:
		var o := Mapa.meio(i); var R := _campo(i); var K := [R[0] + 0.3 if R[0] > -5.9 else -9.0, R[1] + 0.3 if R[1] > -5.9 else -9.0, R[2] - 0.3 if R[2] < 5.9 else 9.0, R[3] - 0.3 if R[3] < 5.9 else 9.0]; if R[2] - R[0] < 3.6 or R[3] - R[1] < 3.6: continue
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if _pas(i + d.x + d.y * Mapa.W): continue
			var s := Vector2i(-d.y, d.x); var P := func(a: float, y: float) -> Vector3: var x: float = o.x + clampf(d.x * 5.6 + s.x * a, K[0], K[2]); var z: float = o.z + clampf(d.y * 5.6 + s.y * a, K[1], K[3]); return Vector3(x, Mapa.altura(x, z) + y, z)
			var fim := []
			for l in [-1, 1]: var v: int = i + (s.x + s.y * Mapa.W) * l; fim.append((5.6 if not _pas(v) else (6.4 if _pas(v + d.x + d.y * Mapa.W) else 6.0)) * l)
			var porta: bool = por.has(i) and por[i] == d; var n := 4; var w: float = (fim[1] - fim[0]) / n
			for e in n + 1:
				if porta and e == 2: continue
				var mo: bool = porta and e in [1, 3]; var a: float = fim[0] + w * e; m.barra(mat, P.call(a, -0.4), P.call(a, 1.62 if mo else 1.28), 0.26 if mo else 0.15, pau)
			for e in n:
				if porta and e in [1, 2]: continue
				var a0: float = fim[0] + w * e
				for h in ([0.35, 0.62, 0.89, 1.14] if arame else [0.42, 0.78, 1.12]): m.barra("ferro" if arame else mat, P.call(a0, h), P.call(a0 + w, h), 0.022 if arame else 0.10, Color("#8d9396") if arame else pau * 1.08)
			if porta: # porteira de tábuas, entreaberta
				var a0: float = fim[0] + w + 0.15; var g0: Vector3 = P.call(a0, 0.0); var dir := (Vector3(s.x, 0, s.y) * 0.86 + Vector3(d.x, 0, d.y) * 0.5).normalized(); var L2 := w * 2.0 - 0.5; var cp := Color(0.86, 0.72, 0.56)
				for h in [0.3, 0.58, 0.86, 1.14, 1.38]: m.barra("tabua", g0 + Vector3(0, h, 0), g0 + dir * L2 + Vector3(0, h, 0), 0.10, cp)
				for u in [0.0, 1.0]: m.barra("tabua", g0 + dir * L2 * u + Vector3(0, 0.22, 0), g0 + dir * L2 * u + Vector3(0, 1.48, 0), 0.12, cp)
				m.barra("tabua", g0 + Vector3(0, 1.38, 0), g0 + dir * L2 + Vector3(0, 0.3, 0), 0.09, cp)
	var n := MeshInstance3D.new(); n.mesh = m.pronta(Materiais.de); n.visibility_range_end = 480.0; add_child(n); roca_m[k].append(n)

# ---------------------------------------------------------------- ruas
func _trechos(k: Vector2i) -> Array:
	var o := []; var W := Mapa.W
	for y in 16: for x in 16:
		var i := (k.y * 16 + y) * W + k.x * 16 + x; if x + k.x * 16 >= W or i >= W * Mapa.H: continue
		if via_nos.has(i): var v: Dictionary = via_nos[i]; var g := _graus(i); o.append({mu1 = aves.has(i) or g.any(func(j): return aves.has(j)), p = v.p, t = v.t, vz = g.filter(func(j): return via_nos[j].t > 2 and not _no_largo(j)).map(func(j): return [(via_nos[j].p - v.p).normalized(), mini(v.t, via_nos[j].t)]), l = _vizinhos(i), enc = _encontro(i), so = g.is_empty() and not via_viz.get(i, []).is_empty(), luz = luz[i] if i < luz.size() else 0, i = i, nl = v.a.size(), pz = praca and maxi(absi(Mapa.X(i) - Mapa.X(centro)), absi(Mapa.Y(i) - Mapa.Y(centro))) <= 1})
		if via_nos.has(i) and aves.has(i) and via_nos.has(aves[i].p): o[-1].fora = (via_nos[i].p - via_nos[aves[i].p].p).normalized(); var cq := _canteiro(i); if not cq.is_empty(): o.append({ave = cq})
		if via_nos.has(i) and not aves.has(i) and via_nos[i].t > 3 and _miolo(i): o.append({miolo = [via_nos[i].p, via_nos[i + 1].p, via_nos[i + W + 1].p, via_nos[i + W].p], t = via_nos[i].t})
		if i < muro.size() and (muro[i] or dq[i]):
			o.append({i = i, mu = muro[i], dq = dq[i], p = (Vector2(Mapa.X(i), Mapa.Y(i)) + Vector2(0.5, 0.5)) * L, v = _mur_viz(i)})
	for q in o: # onde a via oficial atravessa, o muro abre um portão
		if q.has("mu") and q.mu and via_nos.has(q.i) and via_nos[q.i].t > 2: q.por = _porta(q.i)
		if q.has("mu") and q.mu:
			q.gt = int(portoes[q.i][1]) if portoes.has(q.i) else 0
			if fossos.has(q.i): q.fo = Vector2(fossos[q.i][1], fossos[q.i][2])
			for v in q.v: var j: int = q.i + v[1] * W + v[0]; v.append(_porta(j)); v.append(Vector2(fossos[j][1], fossos[j][2]) if fossos.has(j) else Vector2.ZERO)
			for e in [[-1, 0], [0, -1], [1, 0], [0, 1], [-1, -1], [1, -1]]:
				var j: int = q.i + e[1] * W + e[0]
				if j >= 0 and j < muro.size() and muro[j]: q.ld = Vector2(e[0], e[1]).normalized(); break
	if praca and Vector2i(Mapa.X(centro) / 16, Mapa.Y(centro) / 16) == k: o.append({praca = (Vector2(Mapa.X(centro), Mapa.Y(centro)) + Vector2(0.5, 0.5)) * L})
	return o
func _mur_viz(i: int) -> Array: # para onde o muro ou dique segue; a diagonal só vale sem quina
	var W := Mapa.W; var A: PackedByteArray = muro if muro[i] else dq; var o := []
	for q in [[1, 0], [0, 1], [1, 1], [-1, 1]]:
		var j: int = i + q[1] * W + q[0]; if j < 0 or j >= A.size() or not A[j]: continue
		if q[0] and q[1] and (A[i + q[0]] or A[i + q[1] * W]): continue
		o.append(q)
	return o
func _porta(i: int) -> float: return LARG[via_nos[i].t] if muro[i] and via_nos.has(i) and via_nos[i].t > 2 else 0.0
func via_livre(p: Vector3) -> bool: # longe do leito das ruas e fora d'água
	var x := int(p.x / L); var y := int(p.z / L); return Mapa.tipo(p.x, p.z) == 2 and Mapa.altura(p.x, p.z) > 0.6 and not _na_rua(Vector2(p.x, p.z), x, y)
var via_viz := {} # vizinhos dos dois lados
func _oficial_perto(i: int) -> bool:
	for y in range(-1, 2): for x in range(-1, 2): if via_nos.has(i + y * Mapa.W + x) and via_nos[i + y * Mapa.W + x].t > 2: return true
	return false
func _graus(i: int) -> Array: # ligações que aparecem no chão: trilha colada em rua não se desenha
	var l: Array = via_viz.get(i, []); if via_nos[i].t > 2 or not _oficial_perto(i): return l
	return l.filter(func(j): return via_nos[j].t > 2 or not _oficial_perto(j))
func _rumo(i: int, j: int) -> Vector2: # direção da via em i, no sentido de j
	var g := _graus(i); if via_nos[i].t > 2 and via_nos[j].t > 2: g = g.filter(func(z): return via_nos[z].t > 2) # trilha que chega não desmancha a esquina
	var d: Vector2 = via_nos[j].p - via_nos[i].p; if g.size() != 2 or not j in g: return d
	return (via_nos[j].p - via_nos[g[0] if g[1] == j else g[1]].p) / 2
func _encontro(i: int) -> bool: # cruzamento ou ponta: trilha que chega à rua não conta
	var g := _graus(i); return (g.filter(func(j): return via_nos[j].t > 2) if via_nos[i].t > 2 else g).size() != 2
func _no_largo(i: int) -> bool: return praca and maxi(absi(Mapa.X(i) - Mapa.X(centro)), absi(Mapa.Y(i) - Mapa.Y(centro))) <= 1
func _vizinhos(i: int) -> Array:
	var l := []; var g := _graus(i)
	for j in g: if j > i and not _no_largo(j): l.append([via_nos[j].p, via_nos[j].t, _rumo(i, j), -_rumo(j, i), _encontro(j), arb.has(i) and arb.has(j) and Mapa.ter[i] > 1 and Mapa.ter[j] > 1])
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

static func _esquinas(m: Malha, p: Vector2, V: Array) -> void: # V: [direção, tipo] de cada rua que chega. Arredonda o encontro da rua com a calçada, como numa esquina de verdade
	V.sort_custom(func(x, z): return x[0].angle() < z[0].angle())
	for k in V.size():
		var a: Vector2 = V[k][0]; var b: Vector2 = V[(k + 1) % V.size()][0]; var an := fposmod(b.angle() - a.angle(), TAU); if an < 0.8 or an > 2.4: continue
		var ta: int = V[k][1]; var tb: int = V[(k + 1) % V.size()][1]; var t := maxi(ta, tb); var sn := sin(an)
		for capa in ([1.6, 0.0] if t > 3 else [0.0]): # primeiro a calçada, depois a pista
			var ha: float = LARG[ta] / 2 + capa - 0.12; var hb: float = LARG[tb] / 2 + capa - 0.12; var q := p + (a * hb + b * ha) / sn; var R := 3.4 if capa == 0.0 else 2.6; var tl := R / tan(an / 2); var C := q + (a + b).normalized() * R / sin(an / 2); var ini := q + a * tl; var fim := q + b * tl
			var a0 := (ini - C).angle(); var da := angle_difference(a0, (fim - C).angle()); var ant := ini; var y: float = ALT[t] + (0.010 if capa == 0.0 else -0.043); var mat: String = "estrada" if t < 4 else (PISO[t] if capa == 0.0 else ("cais" if t == 4 else "concreto"))
			for i in range(1, 9):
				var n := C + Vector2.from_angle(a0 + da * i / 8.0) * R; var P := []; for z in [q, ant, n]: P.append(Vector3(z.x, Mapa.sobre(z.x, z.y) + y, z.y))
				var s := m._s(mat); var j := s.v.size(); var cor := Color.WHITE if t > 3 else Color(0, 0, 0)
				for z in P: s.v.append(z); s.n.append(Vector3.UP); s.c.append(cor.srgb_to_linear()); s.t.append_array([1.0, 0.0, 0.0, 1.0]); s.uv.append(Vector2(z.x, z.z) if t > 3 else Vector2(0.5, z.z * 0.1))
				if (P[1] - P[0]).cross(P[2] - P[0]).y > 0: s.i.append_array([j, j + 2, j + 1])
				else: s.i.append_array([j, j + 1, j + 2])
				ant = n
static var quinas: Array = [] # as quatro esquinas da rua da praça, com raio maior
static func _raio(p: Vector2, d: float) -> float:
	for q in quinas: if p.distance_squared_to(q) < 1.0: return minf(6.6, d * 0.6)
	return minf(6.0, d * 0.48)
static func curva(a: Vector2, b: Vector2, ta: Vector2, tb: Vector2) -> PackedVector2Array: # trecho entre dois pontos que respeita o rumo dos vizinhos
	var d := (b - a).length(); var u := (b - a) / maxf(d, 0.01); var qa := ta.length() > 1.0 and ta.normalized().dot(u) < 0.80; var qb := tb.length() > 1.0 and tb.normalized().dot(u) < 0.80
	if (qa or qb) and d > 1.0: # esquina: a rua vai reta até a ponta, e só ela é arredondada. Cada trecho desenha a sua metade
		var Ra := _raio(a, d) if qa else 0.0; var Rb := _raio(b, d) if qb else 0.0; if Ra + Rb > d: Ra *= 0.5; Rb *= 0.5
		var R := Ra; var o2 := PackedVector2Array()
		if qa: var e := (b - ta * 2.0 - a).normalized() * R; for k in 6: var t := 0.5 + k / 10.0; o2.append((a + e) * (1 - t) * (1 - t) + a * 2.0 * t * (1 - t) + (a + u * R) * t * t)
		else: o2.append(a); o2.append(a + u * 2.0)
		R = Rb
		if qb and Ra + Rb < d * 0.6: o2.append((a + b) / 2)
		if qb: var e := (a + tb * 2.0 - b).normalized() * R; for k in 6: var t := k / 10.0; o2.append((b - u * R) * (1 - t) * (1 - t) + b * 2.0 * t * (1 - t) + (b + e) * t * t)
		else: if Ra < d * 0.45: o2.append((a + b) / 2)
		if not qb: o2.append(b - u * 0.8); o2.append(b)
		return o2
	if ta.normalized().dot((b - a) / maxf(d, 0.01)) > 0.9995 and tb.normalized().dot((b - a) / maxf(d, 0.01)) > 0.9995: return PackedVector2Array([a, a.lerp(b, 0.25), a.lerp(b, 0.5), a.lerp(b, 0.75), b])
	var o := PackedVector2Array()
	for k in 7: var t := k / 6.0; var t2 := t * t; var t3 := t2 * t; o.append(a * (2 * t3 - 3 * t2 + 1) + ta * (t3 - 2 * t2 + t) + b * (3 * t2 - 2 * t3) + tb * (t3 - t2))
	return o
static func liga(P: Array) -> PackedVector2Array: # vários pontos seguidos, na mesma curva da via pronta
	var o := PackedVector2Array(); if P.size() == 1: return PackedVector2Array([P[0]])
	for k in P.size() - 1:
		var a: Vector2 = P[k]; var b: Vector2 = P[k + 1]; var ta: Vector2 = (b - P[k - 1]) / 2 if k else b - a; var tb: Vector2 = (P[k + 2] - a) / 2 if k + 2 < P.size() else b - a
		var c := curva(a, b, ta, tb); if k: c = c.slice(1)
		o.append_array(c)
	return o
static func tira(m: Malha, mat: String, P: PackedVector2Array, w: float, y: float, c: Color, d0: Vector2, d1: Vector2, s0 := 0.0, r0 := 1.0, r1 := 1.0, forca := 1.0) -> void: # d0, d1: rumo nas pontas; r0, r1: marcas de roda nas pontas
	var sp := m._s(mat); var k := sp.v.size(); var n := P.size(); if n < 2: return
	var terra := mat == "estrada"; var s := s0; var E: Array = [[-1.0, 0.0], [-0.72, 1.0], [0.0, 1.0], [0.72, 1.0], [1.0, 0.0]] if terra else [[-1.0, 1.0], [0.0, 1.0], [1.0, 1.0]]; var q := E.size(); var cc := c.srgb_to_linear(); var h := w / 2 + (0.75 if terra else 0.0)
	for i in n:
		var d: Vector2 = d0 if i == 0 else (d1 if i == n - 1 else P[i + 1] - P[i - 1]); d = d.normalized(); var u := Vector2(-d.y, d.x) * h; if i: s += P[i].distance_to(P[i - 1])
		var f := float(i) / (n - 1); var cor := Color(minf(maxf(r0, smoothstep(0.1, 0.5, f)), maxf(r1, smoothstep(0.1, 0.5, 1.0 - f))) * c.r, c.g, c.b) if terra else cc
		for e in E: var v: Vector2 = P[i] + u * e[0]; sp.v.append(Vector3(v.x, Mapa.sobre(v.x, v.y) + y, v.y)); sp.n.append(Vector3.UP); sp.c.append(Color(cor, e[1] * forca) if terra else cor); sp.t.append_array([1.0, 0.0, 0.0, 1.0]); sp.uv.append(Vector2(e[0], s) if terra else v)
	for i in n - 1: for e in q - 1: var g := k + i * q + e; sp.i.append_array([g, g + q + 1, g + 1, g, g + q, g + q + 1])
static func disco(m: Malha, p: Vector2, r: float, y: float, pe: float) -> void: # encontro ou ponta de via de terra
	var sp := m._s("estrada"); var k := sp.v.size(); var R := [[0.0, 1.0], [r * 0.85, 1.0], [r + 0.75, 0.0]]
	for a in R: for i in 14: var v: Vector2 = p + Vector2.from_angle(TAU * i / 14) * a[0]; sp.v.append(Vector3(v.x, Mapa.sobre(v.x, v.y) + y, v.y)); sp.n.append(Vector3.UP); sp.c.append(Color(0, pe, 0, a[1])); sp.t.append_array([1.0, 0.0, 0.0, 1.0]); sp.uv.append(Vector2(0.0 if a[1] > 0 else 1.0, 0))
	for a in 2: for i in 14: var g := k + a * 14; var j := (i + 1) % 14; sp.i.append_array([g + i, g + 14 + j, g + j, g + i, g + 14 + i, g + 14 + j])
const ALT := [0.0, 0.035, 0.05, 0.08, 0.11, 0.12]
static func ruas(m: Malha, l: Array) -> void:
	for q in l:
		if q.has("praca"): continue # o marco zero: ver praca.gd
		if q.has("miolo"): for tr in [[0, 1, 2], [0, 2, 3]]: m.tri(PISO[q.t], _alto(q.miolo[tr[0]], 0.127), _alto(q.miolo[tr[1]], 0.127), _alto(q.miolo[tr[2]], 0.127), Vector3.UP, Color.WHITE)
		if q.has("miolo"): continue
		if q.has("ave"): Avenida.canteiro(m, q.ave); continue
		if q.has("mu"): _muro(m, q); continue
		if q.pz: continue
		var t: int = q.t; var w: float = LARG[t]; var y: float = ALT[t]
		for v in q.l: # v: posição, tipo, rumo daqui, rumo de lá, encontro lá
			var t2: int = mini(t, v[1]); var w2: float = LARG[t2]; var P := curva(q.p, v[0], v[2], v[3]); var y2: float = ALT[t2]
			if t2 >= 4: tira(m, "cais" if t2 == 4 else "concreto", P, w2 + 3.2, y2 - 0.045, Color.WHITE, v[2], v[3])
			if t2 < 3 and (Mapa.a_vau(q.p.x, q.p.y) or Mapa.a_vau(v[0].x, v[0].y)): continue # travessia a pé: pisa-se nas pedras
			if t2 < 4: tira(m, "estrada", P, w2, y2, Color(1, 0, 0) if t2 == 3 else Color(0, 1, 0), v[2], v[3], float((int(q.p.x) * 7 + int(q.p.y) * 13) % 97), 0.0 if q.enc else 1.0, 0.0 if v[4] else 1.0)
			else: tira(m, PISO[t2], P, w2, y2, Color.WHITE, v[2], v[3])
			if t2 == 5 and not (q.vz.size() > 2 and v[4]): var d: Vector2 = (v[0] - q.p); faixa(m, "cal", q.p + d * 0.3, q.p + d * 0.62, 0.13, 0.13, Color(0.92, 0.92, 0.9) if q.get("mu1", false) else Color(0.9, 0.7, 0.2))
			if t2 >= 4 and v[5]: _grama_rua(m, P, w2, q.enc, v[4], "cais" if t2 == 4 else "concreto", y2)
			var me: Vector2 = (q.p + v[0]) / 2
			if (Mapa.tipo(me.x, me.y) < 2 and not Mapa.a_vau(me.x, me.y)) or (Mapa.tipo(q.p.x, q.p.y) < 2 and not Mapa.a_vau(q.p.x, q.p.y)): _ponte(m, q.p, v[0], w2 + 1.0, t2)
		if q.enc and t > 2 and q.vz.size() > 1: _esquinas(m, q.p, q.vz)
		if q.enc and not q.so:
			if t < 4: disco(m, q.p, w / 2, y + 0.002, 0.0 if t == 3 else 1.0)
			else: roda(m, PISO[t], q.p, w / 2, y + 0.002, Color.WHITE)
		if q.luz: var o: Vector2 = q.p + (Vector2(w / 2 + 1.0, w / 2 + 0.6) if not q.has("fora") else q.fora * (w / 2 + 1.0)); m.T = Transform3D(Basis(), Vector3(o.x, Mapa.sobre(o.x, o.y), o.y)); Cidade._poste(m, q.luz)
		m.T = Transform3D.IDENTITY

static func _grama_rua(m: Malha, P: PackedVector2Array, w: float, e0: bool, e1: bool, piso: String, y: float) -> void: # canteiro corrido entre a pista e a calçada, que fica mais larga
	var a := P[0]; var b := P[-1]; var C := a.distance_to(b); var u := (b - a) / C; var s := Vector2(-u.y, u.x); var t0 := 5.6 if e0 else 0.0; var t1 := C - (5.6 if e1 else 0.0); if t1 - t0 < 2.0: return
	for l in [-1.0, 1.0]:
		var g: float = w / 2 + 0.78; var c: Vector2 = a + s * l * g; faixa(m, piso, a + u * t0 + s * l * (w / 2 + 1.95), a + u * t1 + s * l * (w / 2 + 1.95), 1.0, y - 0.047, Color.WHITE)
		faixa(m, "grama", c + u * t0, c + u * t1, 1.15, y + 0.06, Color(0.84, 0.93, 0.74))
		for k in [-0.62, 0.62]: var o: Vector2 = c + s * k; m.barra("cantaria", _alto(o + u * t0, y + 0.03), _alto(o + u * t1, y + 0.03), 0.1, Color(0.9, 0.88, 0.84), 0.14)
		for q in [[t0, e0], [t1, e1]]: if q[1]: var o: Vector2 = c + u * q[0]; m.barra("cantaria", _alto(o - s * 0.62, y + 0.03), _alto(o + s * 0.62, y + 0.03), 0.1, Color(0.9, 0.88, 0.84), 0.14)
static func _poste(m: Malha, n: int) -> void:
	if n == 1: Ruas.poste_oleo(m, Vector3.ZERO)
	elif n == 2: Ruas.poste_gas(m, Vector3.ZERO)
	else: Ruas.poste_novo(m, Vector3.ZERO, Vector3(-0.7, 0, -0.7))
static func _ponte(m: Malha, a: Vector2, b: Vector2, w: float, t: int) -> void:
	var d := (b - a).normalized(); var s := Vector2(-d.y, d.x) * w / 2; var mat := "tabua" if t < 4 else "pedra"
	for l in [1, -1]:
		var p: Vector2 = a + s * l; var q: Vector2 = b + s * l; var A := Vector3(p.x, Mapa.sobre(a.x, a.y), p.y); var Q := Vector3(q.x, Mapa.sobre(b.x, b.y), q.y)
		m.barra(mat, A + Vector3(0, 0.0, 0), Q + Vector3(0, 0.0, 0), 0.4, Color.WHITE, 0.9); m.barra(mat, A + Vector3(0, 0.85, 0), Q + Vector3(0, 0.85, 0), 0.22 if t < 4 else 0.4, Color.WHITE, 0.2 if t < 4 else 0.5)
		if Mapa.tipo(p.x, p.y) < 2: m.caixa(mat, Vector3(p.x, -7.0, p.y), Vector3(0.6, 8.6, 0.6) if t < 4 else Vector3(1.5, 8.6, 1.5), Color.WHITE, "fdet")
static func _muro(m: Malha, q: Dictionary) -> void:
	var p: Vector2 = q.p; var y := Mapa.altura(p.x, p.y); var L4: Array = q.v.map(func(v): return p + Vector2(v[0], v[1]) * L)
	if not q.mu: # dique e cais
		var mat := "pedra" if q.dq == 2 else "terra"; m.caixa(mat, Vector3(p.x, y - 1.5, p.y), Vector3(4.5, 3.3, 4.5), Color.WHITE, "fdetc")
		for b in L4: _pano(m, mat, Vector3(p.x, y, p.y), Vector3(b.x, Mapa.altura(b.x, b.y), b.y), 1.6, 3.0)
		return
	var pal: bool = q.mu == 2; var vao: float = q.get("por", 0.0) / 2 + 0.7 if q.has("por") else 0.0
	for v in q.v: # cada trecho vai do centro desta quadra ao da vizinha
		var a := p; var b: Vector2 = p + Vector2(v[0], v[1]) * L; var d: Vector2 = (b - a).normalized(); if vao > 0.0: a += d * vao
		if v[2] > 0.0: b -= d * (v[2] / 2 + 0.7)
		if pal: _toras(m, a, b)
		else: _pano(m, "pedra", Vector3(a.x, Mapa.altura(a.x, a.y), a.y), Vector3(b.x, Mapa.altura(b.x, b.y), b.y), 5.0, 1.4); _ameias(m, a, b)
	if q.has("fo"): _fosso(m, q, vao)
	if vao > 0.0: _portao(m, q, vao, pal)
	elif pal: m.barra("tora", Vector3(p.x, y - 0.6, p.y), Vector3(p.x, y + 4.0, p.y), 0.46, Color(0.72, 0.56, 0.40))
	else: m.caixa("pedra", Vector3(p.x, y - 1.5, p.y), Vector3(2.1, 7.0, 2.1), Color.WHITE, "fdetc")
static func _fosso(m: Malha, q: Dictionary, vao: float) -> void: # vala com água do lado de fora, com barranco dos dois lados
	var p: Vector2 = q.p
	for v in q.v:
		if v[3] == Vector2.ZERO: continue
		var b: Vector2 = p + Vector2(v[0], v[1]) * L; var d := (b - p).normalized(); var s := Vector2(-d.y, d.x); if s.dot(q.fo + v[3]) < 0: s = -s
		var n := 5; var k := p.distance_to(b) / n
		for e in n:
			var c := p + d * (k * (e + 0.5)) + s * 4.1; faixa(m, "terra", c - d * (k / 2 + 0.4), c + d * (k / 2 + 0.4), 5.0, 0.07, Color(0.78, 0.7, 0.6)); faixa(m, "fosso", c - d * (k / 2 + 0.4), c + d * (k / 2 + 0.4), 3.2, 0.10, Color.WHITE)
			for l in [-1.0, 1.0]: var A: Vector2 = c + s * 2.0 * l - d * (k / 2 + 0.1); var B: Vector2 = c + s * 2.0 * l + d * (k / 2 + 0.1); m.barra("terra", Vector3(A.x, Mapa.altura(A.x, A.y) + 0.10, A.y), Vector3(B.x, Mapa.altura(B.x, B.y) + 0.10, B.y), 0.8, Color(0.74, 0.66, 0.55), 0.55)
	if vao > 0.0: # ponte de tábuas em frente ao portão
		var f: Vector2 = q.fo; var d := Vector2.ZERO; for v in q.v: d = Vector2(v[0], v[1]).normalized()
		if d == Vector2.ZERO: d = q.get("ld", Vector2.RIGHT)
		var s := Vector2(-d.y, d.x); if s.dot(f) < 0: s = -s
		for k in 14: var c: Vector2 = p + s * (1.2 + k * 0.42); var y := Mapa.altura(c.x, c.y) + 0.42; var A: Vector2 = c - d * (vao + 0.2); var B: Vector2 = c + d * (vao + 0.2); m.barra("tabua", Vector3(A.x, y, A.y), Vector3(B.x, y, B.y), 0.38, Color(0.92, 0.8, 0.66).darkened(fmod(k * 0.37, 0.2)), 0.12)
static func _toras(m: Malha, a: Vector2, b: Vector2) -> void: # paliçada: toras fincadas lado a lado, com ponta, amarradas por duas travessas
	var n := maxi(1, int(a.distance_to(b) / 0.44)); var d := (b - a).normalized(); var s := Vector2(-d.y, d.x)
	for i in n + 1:
		var v := a.lerp(b, float(i) / n); var h := fposmod(sin(v.x * 12.9 + v.y * 78.2) * 43758.5, 1.0); var y := Mapa.altura(v.x, v.y); var al := 2.9 + h * 0.55; var r := 0.20 + h * 0.035; var c := Color(0.80, 0.62, 0.43).lerp(Color(0.56, 0.44, 0.33), fposmod(h * 7.3, 1.0))
		tora(m, Vector3(v.x, y - 0.5, v.y), al + 0.5, r, c)
	for hh in [0.9, 2.2]: var A := a + s * 0.26; var B := b + s * 0.26; m.barra("tora", Vector3(A.x, Mapa.altura(A.x, A.y) + hh, A.y), Vector3(B.x, Mapa.altura(B.x, B.y) + hh, B.y), 0.15, Color(0.62, 0.48, 0.34))
static func tora(m: Malha, p: Vector3, h: float, r: float, c: Color) -> void:
	var sp := m._s("tora"); var k := sp.v.size(); var cc := c.srgb_to_linear()
	for y in [[0.0, 1.0], [h - 0.42, 1.0], [h, 0.06]]:
		for i in 6: var n := Vector3(cos(TAU * i / 6), 0, sin(TAU * i / 6)); sp.v.append(p + n * r * y[1] + Vector3(0, y[0], 0)); sp.n.append(n if y[1] == 1.0 else (n + Vector3.UP * 0.5).normalized()); sp.c.append(cc if y[0] < h - 0.1 else cc.lightened(0.18)); sp.t.append_array([0.0, 1.0, 0.0, 1.0]); sp.uv.append(Vector2(y[0], i * 0.2))
	for a in 2: for i in 6: var g := k + a * 6; var j := (i + 1) % 6; sp.i.append_array([g + i, g + 6 + j, g + 6 + i, g + i, g + j, g + 6 + j])
static func _ameias(m: Malha, a: Vector2, b: Vector2) -> void:
	var n := maxi(1, int(a.distance_to(b) / 2.2)); var g := atan2(-(b - a).y, (b - a).x)
	for i in n: var v := a.lerp(b, (i + 0.5) / n); m.T = Transform3D(Basis(Vector3.UP, g), Vector3(v.x, Mapa.altura(v.x, v.y) + 4.9, v.y)); m.caixa("pedra", Vector3.ZERO, Vector3(1.15, 0.95, 1.4), Color.WHITE, "fdetc")
	m.T = Transform3D.IDENTITY
static func _portao(m: Malha, q: Dictionary, vao: float, pal: bool) -> void: # pilares, verga e duas folhas abertas
	var p: Vector2 = q.p; var d := Vector2.ZERO; for v in q.v: d = Vector2(v[0], v[1]).normalized()
	if d == Vector2.ZERO: d = q.get("ld", Vector2.RIGHT)
	var h := 4.4 if pal else 6.6; var s := Vector2(-d.y, d.x)
	for e in [-1.0, 1.0]:
		var v: Vector2 = p + d * vao * e; var y := Mapa.altura(v.x, v.y)
		if pal: m.barra("tora", Vector3(v.x, y - 0.6, v.y), Vector3(v.x, y + h, v.y), 0.52, Color(0.66, 0.50, 0.35))
		else: m.caixa("pedra", Vector3(v.x, y - 1.5, v.y), Vector3(2.3, h + 1.5, 2.3), Color.WHITE, "fdetc")
		var f := v + s * (vao * 0.9); m.quad("tora", Vector3(v.x, y + 0.1, v.y), Vector3(f.x, y + 0.1, f.y), Vector3(f.x, y + 2.9, f.y), Vector3(v.x, y + 2.9, v.y), Color(0.55, 0.40, 0.27)); m.quad("tora", Vector3(f.x, y + 0.1, f.y), Vector3(v.x, y + 0.1, v.y), Vector3(v.x, y + 2.9, v.y), Vector3(f.x, y + 2.9, f.y), Color(0.55, 0.40, 0.27))
	if int(q.get("gt", 0)) > 1: # duas torres
		for e in [-1.0, 1.0]:
			var v: Vector2 = p + d * (vao + (1.5 if pal else 2.2)) * e; var y := Mapa.altura(v.x, v.y); var o := Vector3(v.x, y, v.y)
			if pal:
				m.T = Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), o); var c := Color(0.74, 0.57, 0.40)
				for a in [-1.35, 1.35]: for b in [-1.35, 1.35]: m.barra("tora", Vector3(a, -0.8, b), Vector3(a, 8.4, b), 0.36, c)
				for h2 in [1.6, 3.4]: for a in [-1.35, 1.35]: m.barra("tora", Vector3(-1.35, h2, a), Vector3(1.35, h2 + 1.5, a), 0.14, c); m.barra("tora", Vector3(a, h2, -1.35), Vector3(a, h2 + 1.5, 1.35), 0.14, c)
				m.caixa("tabua", Vector3(0, 5.4, 0), Vector3(3.5, 0.18, 3.5), Color(0.9, 0.76, 0.6))
				for a in 4: m.T = Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x) + a * PI / 2), o); for x in 8: m.barra("tora", Vector3(-1.6 + x * 0.457, 5.5, 1.68), Vector3(-1.6 + x * 0.457, 6.55, 1.68), 0.30, c * Color(0.95, 0.95, 0.95))
				for a in 4: m.T = Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x) + a * PI / 2), o); m.tri("palha", Vector3(-2.2, 8.1, 2.2), Vector3(2.2, 8.1, 2.2), Vector3(0, 10.0, 0), Vector3(0, 0.75, 0.65), Color(0.85, 0.76, 0.58))
				m.T = Transform3D.IDENTITY
			else:
				m.torno("pedra", o + Vector3(0, -1.5, 0), [Vector2(2.6, 0), Vector2(2.35, 2.0), Vector2(2.2, 9.0), Vector2(2.6, 9.3), Vector2(2.6, 10.0), Vector2(0, 10.0)], 18, Color.WHITE)
				for a in 9: m.T = Transform3D(Basis(Vector3.UP, TAU * a / 9), o); m.caixa("pedra", Vector3(0, 8.4, 2.35), Vector3(0.95, 0.9, 0.5), Color.WHITE)
				m.T = Transform3D.IDENTITY; for a in 3: m.T = Transform3D(Basis(Vector3.UP, TAU * a / 3 + 0.4), o); m.caixa("tabua", Vector3(0, 4.4, 2.18), Vector3(0.22, 1.1, 0.2), Color(0.05, 0.05, 0.05))
				m.T = Transform3D.IDENTITY; m.barra("ferro", o + Vector3(0, 8.4, 0), o + Vector3(0, 12.0, 0), 0.08, Color(0.3, 0.3, 0.3)); m.caixa("vela", o + Vector3(0.75, 10.9, 0), Vector3(1.4, 0.9, 0.04), Color("#b8322a"))
	var y0 := maxf(Mapa.altura(p.x - d.x * vao, p.y - d.y * vao), Mapa.altura(p.x + d.x * vao, p.y + d.y * vao)); var A := p - d * (vao + 0.4); var B := p + d * (vao + 0.4)
	m.barra("tora", Vector3(A.x, y0 + 3.9, A.y), Vector3(B.x, y0 + 3.9, B.y), 0.42, Color(0.62, 0.47, 0.33))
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
		if e[1] == "arv": continue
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
		if aves.has(i) and i < aves[i].p and not elev_c.has(i) and aves[i].c == 0 and not aves[i].ab and via_nos.has(i) and via_nos.has(aves[i].p) and mini(via_nos[i].t, via_nos[aves[i].p].t) > 3: # árvores do canteiro: uma espécie por avenida, ornamental, podada e sempre verde, por decisão do João
			var ao: Vector2 = (via_nos[i].p + via_nos[aves[i].p].p) / 2; var linha: int = b if aves[i].d % 2 == 0 else a; var v: int = [8, 10, 12, 7][linha % 4]
			var T := Transform3D(Basis(Vector3.UP, 0.0 if linha % 4 == 2 else i * 1.7).scaled(Vector3.ONE * ([1.18, 1.18, 1.18, 0.60][linha % 4] + 0.04 * absf(sin(i * 3.1)))), Vector3(ao.x, Mapa.sobre(ao.x, ao.y) + 0.1, ao.y)); for f in 2:
				if not D.has([v, f]): D[[v, f]] = []
				D[[v, f]].append(T)
		if arb.has(i) and via_nos.has(i): # árvores da calçada, uma de cada lado, entre uma quadra e a próxima
			for j in [i + 1, i + Mapa.W]:
				if not arb.has(j) or Mapa.ter[i] < 2 or Mapa.ter[j] < 2 or not via_nos.has(j) or not (j in via_viz.get(i, [])) or mini(via_nos[i].t, via_nos[j].t) < 4: continue
				var pa: Vector2 = via_nos[i].p; var pb: Vector2 = via_nos[j].p; var ru := (pb - pa).normalized(); var la := Vector2(-ru.y, ru.x); var li: int = b if j == i + 1 else a; var ev: int = [8, 10, 12, 11, 6][li % 5]
				for z in [-1.0, 1.0]:
					var o: Vector2 = pa.lerp(pb, 0.5 + 0.09 * z) + la * z * (LARG[mini(via_nos[i].t, via_nos[j].t)] / 2 + 0.78); var T := Transform3D(Basis(Vector3.UP, 0.0 if ev == 12 else i * 2.3 + z).scaled(Vector3.ONE * (([1.0, 1.0, 1.0, 1.0, 0.50][li % 5] as float) + 0.03 * absf(sin(i * 1.7 + z)))), Vector3(o.x, Mapa.sobre(o.x, o.y) + 0.1, o.y))
					for f in 2:
						if not D.has([ev, f]): D[[ev, f]] = []
						D[[ev, f]].append(T)
		if clareira.has(i) or santo.has(i) or monturo.has(i) or not mata[i] or not sab[i] or Mapa.ter[i] < 2: continue
		for q in 3:
			var h1 := fmod(sin(i * 12.9898 + q * 78.233) * 43758.5453, 1.0); var h2 := fmod(sin(i * 39.346 + q * 11.135) * 24634.6345, 1.0); var px := (a + 0.5 + h1 * 0.46) * L; var pz := (b + 0.5 + h2 * 0.46) * L; var e: int = [0, 1, 1, 0, 1, 0, 2, 1, 0, 3][absi(int(h1 * 1000.0)) % 10] if absf(h2) > 0.12 else 1; var v := e * 2 + (i + q) % 2; var s := 0.85 + absf(h1) * 0.55
			var T := Transform3D(Basis(Vector3.UP, h2 * TAU).scaled(Vector3(s, s * 1.08, s)), Vector3(px, Mapa.altura(px, pz) - 0.15, pz)); for f in ([0, 1] if q == 0 else [0]): var c := [v, f]; if not D.has(c): D[c] = []
			D[[v, 0]].append(T); if q == 0: D[[v, 1]].append(T.scaled_local(Vector3(1.35, 1.0, 1.35)))
	for c in D:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.instance_count = D[c].size(); for i in D[c].size(): mm.set_instance_transform(i, D[c][i])
		for g in ([[0, 0.0, 190.0], [1, 190.0, 620.0]] if c[1] == 0 else [[1, 620.0, 0.0]]):
			var m2 := mm if g[0] == 1 else mm.duplicate() as MultiMesh; m2.mesh = arv[c[0]][g[0]]; var n := MultiMeshInstance3D.new(); n.multimesh = m2; n.visibility_range_begin = g[1]; n.visibility_range_end = g[2]; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if g[0] == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visible = copa; add_child(n); mata_m[k].append(n)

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
		capim[i] = []; if Mapa.ter[i] != 2 and Mapa.ter[i] != 3 or ocupa.has(i) or santo.has(i) or monturo.has(i) or via_nos.has(i) and via_nos[i].t > 2 or not sab[i]: continue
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
		for j in v.a: if via_nos.has(int(j)) and Geometry2D.get_closest_point_to_segment(p, v.p, via_nos[int(j)].p).distance_to(p) < LARG[v.t] / 2 + (1.7 if v.t > 3 else 0.2): return true
	return false

# ---------------------------------------------------------------- selos e quem se move
func mostra_selos() -> void:
	for s in selos.get_children(): s.queue_free()
	for id in pred: var b: Dictionary = pred[id]; if b.has("hs"): var s := Sprite3D.new(); s.texture = load("res://texturas/selo.png"); s.billboard = BaseMaterial3D.BILLBOARD_ENABLED; s.fixed_size = true; s.pixel_size = 0.00016; s.shaded = false; s.position = lugar(b).t.origin + Vector3(0, receita(b).h + 2.5, 0); selos.add_child(s)

var bandos := Bandos.new() # quem anda em terra
var naval := Naval.new() # navios das regras e batalha no mar
func _anda(l: Array) -> void:
	if bandos.get_parent() == null: bandos.cid = self; add_child(bandos)
	if naval.get_parent() == null: naval.cid = self; naval.luta = bandos.luta; add_child(naval)
	bandos.ano = ano; bandos.atualiza(l); naval.ano = ano; naval.atualiza(l)

# ---------------------------------------------------------------- cemitério e depósito de lixo (desenho em campo_santo.gd)
var santo := {}; var monturo := {}; var santo_n := []; var santo_a := 0
func _santo(m: Dictionary) -> void:
	if not (m.has("cem") or m.has("lix") or (m.has("vias") and not santo.is_empty()) or (ano != santo_a and not santo.is_empty())): return
	var antes := santo.keys() + monturo.keys()
	if m.has("cem"): santo = {}; for e in m.cem: santo[int(e[0])] = e[1]
	if m.has("lix"): monturo = {}; for e in m.lix: monturo[int(e[0])] = [float(e[1]), int(e[2])]
	santo_a = ano; for i in antes + santo.keys() + monturo.keys(): mata_suja[Vector2i(Mapa.X(i) / 16, Mapa.Y(i) / 16)] = true; _solta_capim(i)
	for n in santo_n: n.queue_free()
	santo_n = []; var chao := Malha.new(); var cv := Malha.new(); CampoSanto.constroi(chao, cv, santo, via_nos, ano); CampoSanto.lixo(chao, monturo)
	for q in [[chao, 1100.0], [cv, 420.0]]: if not q[0].sup.is_empty(): var n := MeshInstance3D.new(); n.mesh = q[0].pronta(Materiais.de); n.visibility_range_end = 0.0; add_child(n); santo_n.append(n)

# ---------------------------------------------------------------- aldeias, áreas verdes, escolha com o cursor
var copa := true
func copas(v: bool) -> void: # as árvores saem da frente enquanto se escolhe terra ou água
	if v == copa: return
	copa = v; for k in mata_m: for n in mata_m[k]: n.visible = v
var ald_n := []
func aldeias(l: Array) -> void: # [id, quadra, nome, moradores]: uma oca para cada quinze a vinte pessoas, em rodas em volta do terreiro
	for a in ald_n: a[1].queue_free()
	ald_n = []
	for a in l:
		var i := int(a[1]); var m := Malha.new(); var r := RandomNumberGenerator.new(); r.seed = i; var c := Mapa.meio(i); var n := clampi(roundi(float(a[3]) / 17.0), 4, 18); var fora := mini(n, 11); var q := 0
		for k in n:
			var roda := k >= fora; var nr := n - fora if roda else fora; var an := TAU * (k - (fora if roda else 0)) / nr + (0.3 if roda else 0.0); var p := c + Vector3(cos(an), 0, sin(an)) * ((8.5 if roda else 10.0 + fora * 0.62) + r.randf_range(-0.5, 0.5)); p.y = Mapa.altura(p.x, p.z) - 0.2
			if Mapa.tipo(p.x, p.z) < 2: continue
			q += 1; var s := r.randf_range(2.2, 3.1) * (0.85 if roda else 1.0); m.T = Transform3D(Basis(Vector3.UP, -an).scaled(Vector3(1.0, 1.0, 1.55)), p); m.torno("palha", Vector3.ZERO, [Vector2(s, 0), Vector2(s * 0.96, s * 0.45), Vector2(s * 0.72, s * 0.95), Vector2(s * 0.36, s * 1.28), Vector2(0, s * 1.4)], 14, Color(0.92, 0.86, 0.76) * r.randf_range(0.86, 1.04))
			m.T = Transform3D(Basis(Vector3.UP, -an), p); m.caixa("madeira", Vector3(-s * 0.93, 0.15, 0), Vector3(0.34, 1.35, 0.95), Color(0.22, 0.16, 0.12)) # entrada voltada para o terreiro
		m.T = Transform3D.IDENTITY; var po := c; po.y = Mapa.altura(c.x, c.z); for k in 5: var an := k * 1.257; m.barra("tora", po + Vector3(cos(an) * 0.75, 0.05, sin(an) * 0.75), po + Vector3(-cos(an) * 0.08, 0.5, -sin(an) * 0.08), 0.15, Color(0.45, 0.34, 0.26)) # fogueira
		for k in 9: var an := k * 0.698; Vida.pedra(m, "pedra", po + Vector3(cos(an) * 1.15, 0.02, sin(an) * 1.15), Vector3(0.3, 0.22, 0.3), i + k, Color(0.8, 0.77, 0.74))
		var mi := MeshInstance3D.new(); mi.mesh = m.pronta(Materiais.de)
		var t := _nome(str(a[2]), c + Vector3(0, 9, 0)); mi.add_child(t); t.top_level = true; add_child(mi); mi.visible = sab.size() > i and sab[i] > 0; ald_n.append([i, mi])
var com_n := []
func comunidades(l: Array) -> void: # nome das comunidades rurais e das que nasceram em volta de uma ermida
	for n in com_n: n.queue_free()
	com_n = []
	for a in l: var c := Mapa.meio(int(a[0])); c.y = Mapa.altura(c.x, c.z); var t := _nome(str(a[1]), c + Vector3(0, 11.0, 0)); t.modulate = Color("#fff0c4"); t.visibility_range_end = 900.0; add_child(t); com_n.append(t)
func _nome(x: String, p: Vector3) -> Label3D: var t := Label3D.new(); t.text = x; t.billboard = BaseMaterial3D.BILLBOARD_ENABLED; t.fixed_size = true; t.pixel_size = 0.0007; t.font_size = 26; t.outline_size = 10; t.no_depth_test = true; t.position = p; return t

const VERDES := {"jardim": 5, "pracinha": 2, "parque": 14, "bosque": 5, "horto": 16, "parquelin": 9}
var verdes := {}
func _verde(b: Dictionary) -> void:
	var id := int(b.id); if verdes.has(id): verdes[id].queue_free(); verdes.erase(id)
	if arv.is_empty() or not VERDES.has(b.k) or b.ob > 0: return
	var no := Node3D.new(); add_child(no); verdes[id] = no; var cel: Array = b.get("c", [b.i]); var r := RandomNumberGenerator.new(); r.seed = id; var c := Vector2.ZERO; for j in cel: c += Vector2(Mapa.X(int(j)) + 0.5, Mapa.Y(int(j)) + 0.5) * L / cel.size()
	var m := Malha.new(); var R := sqrt(cel.size()) * L * 0.5
	if b.k == "jardim" and int(b.get("m", 0)) > 0: # passeio público, com o portão virado para a rua
		var gv := 0.0; var mn := 99; var dt := [Vector2(0, 1), Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0)]
		for g in 4: for d in range(1, 4): var q: Vector2 = c + dt[g] * (R + d * L - L * 0.5); if d < mn and via_nos.has(Mapa.quadra(Vector3(q.x, 0, q.y))): mn = d; gv = g * PI / 2
		Passeio.faz(no, c, L * (2.0 if cel.size() > 1 else 1.0), gv, arv, id); return
	if b.k in ["jardim", "pracinha", "parque", "parquelin"]:
		for v in 4: var d := Vector2.from_angle(v * PI / 4); Cidade.faixa(m, "saibro" if Materiais.M.has("saibro") else "terra", c - d * R * 0.92, c + d * R * 0.92, 1.8, 0.07, Color(1.0, 0.94, 0.86))
		Cidade.roda(m, "cais", c, minf(R * 0.4, 6.0), 0.1, Color.WHITE); m.T = Transform3D(Basis(), Vector3(c.x, Mapa.altura(c.x, c.y) + 0.1, c.y)); m.torno("cantaria", Vector3.ZERO, [Vector2(1.7, 0), Vector2(1.7, 0.55), Vector2(1.45, 0.55), Vector2(1.45, 0.3), Vector2(0.3, 0.3), Vector2(0.22, 1.5), Vector2(0.7, 1.7), Vector2(0, 1.75)], 16, Color("#e8dfd0")); m.T = Transform3D.IDENTITY
		var mi := MeshInstance3D.new(); mi.mesh = m.pronta(Materiais.de); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 700.0; no.add_child(mi)
	for k in VERDES[b.k]:
		var j := int(cel[k % cel.size()]); var p := (Vector2(Mapa.X(j), Mapa.Y(j)) + Vector2(r.randf_range(0.12, 0.88), r.randf_range(0.12, 0.88))) * L; if p.distance_to(c) < 5.0: p = c + (p - c).normalized() * 5.5
		var v := r.randi() % 8
		for g in [[0, 0.0, 190.0], [1, 190.0, 0.0]]: var t := MeshInstance3D.new(); t.mesh = arv[v][g[0]]; t.visibility_range_begin = g[1]; t.visibility_range_end = g[2]; t.position = Vector3(p.x, Mapa.altura(p.x, p.y) - 0.1, p.y); t.rotation.y = r.randf() * TAU; t.scale = Vector3.ONE * r.randf_range(0.8, 1.1); no.add_child(t)

func acha(o: Vector3, d: Vector3) -> int: # quadra do prédio que a linha de visão toca primeiro
	var t := maxf(0.0, (o.y - 150.0) / -d.y) if d.y < 0 else 0.0
	for k in 900:
		var p := o + d * t; var h := Mapa.altura(p.x, p.z); if p.y < h: return -1
		var i := Mapa.quadra(p); if i >= 0 and ocupa.has(i): var b: Dictionary = pred[ocupa[i]]; if b.k != "roca" and p.y - h < (receita(b).h if not VERDES.has(b.k) else 3.0): return i
		t += 1.4
	return -1
func liga_lotes(v: bool) -> void:
	if v == lotes: return
	lotes = v; for k in blocos: _suja(k)
func refaz_faixas() -> void: for k in blocos: _faixas(blocos[k])
func trabalhando() -> bool:
	if not roca_s.is_empty() or not tarefas.is_empty() or not via_suja.is_empty() or not mata_suja.is_empty(): return true
	for k in blocos:
		var b: Dictionary = blocos[k]; var d := Vector2((k.x + 0.5) * B * L - olho.x, (k.y + 0.5) * B * L - olho.z).length(); if b.feito.get(0, -1) != b.v or (d < raio_longe + 40 and b.feito.get(1, -1) != b.v) or (d < raio_perto + 60 and b.feito.get(2, -1) != b.v): return true
	return false

class_name Bichos
extends Node3D
## Bichos de verdade em volta da câmera: criação perto das casas, caça na mata, aves no céu e na beira d'água, peixes e barcos.
## Só enfeite: nada aqui muda regra nenhuma.
var cid: Cidade; var ano := 1750; var hora := 16.0; var chuva := false; var nivel := 1; var ativo := true; var r := RandomNumberGenerator.new()
var L := []; var mm := {}; var figuras := {}; var t_n := 0.0; var barcos := []; var saltos := []; var agua_v := {}
# tipo: altura do quadril, velocidade, para quanto tempo, onde vive
const T := {
	"boi": {q = 1.0, v = 0.5, onde = "pasto", grupo = [3, 7]}, "cavalo": {q = 1.0, v = 0.9, onde = "pasto", grupo = [2, 4]}, "cabra": {q = 0.55, v = 0.7, onde = "casa", grupo = [2, 5]}, "porco": {q = 0.4, v = 0.45, onde = "casa", grupo = [2, 4]}, "galinha": {q = 0.2, v = 0.5, onde = "casa", grupo = [4, 8]}, "cao": {q = 0.42, v = 1.3, onde = "rua", grupo = [1, 2]},
	"capivara": {q = 0.38, v = 0.4, onde = "beira", grupo = [3, 6]}, "veado": {q = 0.8, v = 0.9, onde = "mata", grupo = [2, 4]}, "anta": {q = 0.7, v = 0.5, onde = "mata", grupo = [1, 2]}, "garca": {q = 0.5, v = 0.25, onde = "beira", grupo = [3, 7]}}
const CORES := {"boi": ["#e9e2d4", "#c9a47a", "#6a4230", "#ddd2be", "#3a2a22"], "cavalo": ["#6b4226", "#3c2618", "#a87848", "#d9d2c4"], "cabra": ["#d9d0c0", "#6a5038", "#3a332c"], "porco": ["#d8a08a", "#4a3a34", "#8a6a54"], "galinha": ["#a8522a", "#efe8da", "#2e2a28", "#c88a3a"], "cao": ["#b98a54", "#3a302a", "#d8cbb4", "#7a5434"], "capivara": ["#7a5634", "#8a6440"], "veado": ["#a8683a", "#96592f"], "anta": ["#4a4038"], "garca": ["#f4f3ee"]}

func limpa() -> void:
	for c in get_children(): c.queue_free()
	L = []; mm = {}; barcos = []; saltos = []; ceu = []; card = []; agua_v = {}

# ---------------------------------------------------------------- figuras
static func _t(m: Malha, p: Array, ra: Array, c: Color, n := 8, perna := 0.5) -> void:
	var k := []; var q := c.srgb_to_linear(); q.a = perna
	for i in p.size(): k.append(q)
	m.tubo("bicho", p, ra, n, k)
static func _f(m: Malha, a: Vector3, b: Vector3, c: Vector3, d: Vector3, cor: Color) -> void: var q := cor; q.a = 0.5; m.quad("bicho", a, b, c, d, q)
static func corpo(m: Malha, d: Dictionary) -> void: # quadrúpede: corpo em barril, pescoço, cabeça, quatro pernas que andam
	var h: float = d.h; var c: float = d.c; var g: float = d.g; var B: Color = d.get("cor", Color.WHITE); var E := B.darkened(0.35); var w := []
	_t(m, [Vector3(-c * 0.54, h + g * 0.35, 0), Vector3(-c * 0.47, h + g * 0.25, 0), Vector3(-c * 0.25, h, 0), Vector3(c * 0.1, h - g * float(d.get("barriga", 0.12)), 0), Vector3(c * 0.38, h + g * 0.12, 0), Vector3(c * 0.52, h + g * 0.3, 0)], [0.02, g * 0.72, g, g * 1.06, g * 0.94, g * 0.5], B, 10)
	var pe: Vector3 = Vector3(c * 0.42, h + g * 0.4, 0); var n: Vector2 = d.pesc; var ca := pe + Vector3(n.x, n.y, 0); var f: Vector2 = d.foc; var gp: float = d.get("gp", g * 0.55); _t(m, [pe - Vector3(0.05, 0.05, 0), pe.lerp(ca, 0.55), ca], [gp * 1.25, gp * 0.9, gp * 0.72], B)
	var gc: float = d.gc; _t(m, [ca - Vector3(gc * 0.7, -gc * 0.2, 0), ca, ca + Vector3(f.x * 0.55, f.y * 0.55, 0), ca + Vector3(f.x, f.y, 0), ca + Vector3(f.x * 1.04, f.y * 1.04, 0)], [gc * 0.5, gc, gc * 0.72, gc * 0.5, 0.01], B); _t(m, [ca + Vector3(f.x * 0.86, f.y * 0.86, 0), ca + Vector3(f.x * 1.06, f.y * 1.06, 0)], [gc * 0.55, gc * 0.36], E, 7)
	for s in [-1, 1]:
		var o := ca + Vector3(-gc * 0.25, gc * 0.65, s * gc * 0.62); var e: float = d.get("orelha", gc * 1.1); _f(m, o + Vector3(gc * 0.2, 0, 0), o - Vector3(gc * 0.2, 0, 0), o + Vector3(-gc * 0.1, e * 0.7, s * e * 0.55), o + Vector3(gc * 0.1, e * 0.7, s * e * 0.55), B.darkened(0.15)); _t(m, [ca + Vector3(gc * 0.35, gc * 0.32, s * gc * 0.74), ca + Vector3(gc * 0.35, gc * 0.32, s * gc * 0.92)], [gc * 0.16, 0.01], Color("#0c0a08"), 5)
		var pr: float = d.pr; var lz: float = g * 0.55
		for x in [-c * 0.40, c * 0.36]: var a := 0.0 if s * signf(x) > 0 else 1.0; var j: float = 0.05 * h if x < 0 else 0.0; _t(m, [Vector3(x, h + g * 0.1, s * lz), Vector3(x - j, h * 0.52, s * lz), Vector3(x + j * 0.3, h * 0.1, s * lz), Vector3(x + j * 0.3 + pr * 0.4, 0, s * lz)], [pr * 2.1, pr * 1.05, pr * 0.85, pr * 1.15], B if d.get("meia", true) else E, 6, a)
		if d.has("chifre"): var k: Array = d.chifre; _t(m, [ca + Vector3(-gc * 0.3, gc * 0.7, s * gc * 0.4), ca + Vector3(-gc * 0.3 + k[0] * 0.3, gc * 0.7 + k[1] * 0.4, s * (gc * 0.4 + k[2])), ca + Vector3(-gc * 0.3 + k[0], gc * 0.7 + k[1], s * (gc * 0.4 + k[2] * 1.1))], [gc * 0.17, gc * 0.13, 0.008], Color("#d9ccb0"), 5)
	var q: Array = d.get("cauda", [0.02, 0.4]); _t(m, [Vector3(-c * 0.52, h + g * 0.5, 0), Vector3(-c * 0.58, h + g * 0.3, 0), Vector3(-c * 0.6, h + g * 0.3 - float(q[1]), 0)], [q[0], q[0], float(q[0]) * float(q[2] if q.size() > 2 else 1.6)], E, 5)
	if d.get("crina", false): for k in 6: var p := pe.lerp(ca, k / 5.0) + Vector3(-gp * 0.75, gp * 0.4, 0); _f(m, p + Vector3(0.1, 0.05, 0.015), p + Vector3(-0.1, -0.05, 0.03), p + Vector3(-0.16, -0.16, 0.10), p + Vector3(0.04, -0.12, 0.10), Color("#2a1c12"))
static func ave(m: Malha, e: float, asa: float, corpo_c: Color, asa_c: Color, bico: Color, pesc := 0.0) -> void: # voando, para +x
	_t(m, [Vector3(-0.30, 0, 0) * e, Vector3(-0.12, 0, 0) * e, Vector3(0.08, 0.0, 0) * e, Vector3(0.24 + pesc * 0.6, 0.02, 0) * e, Vector3(0.32 + pesc, 0.04, 0) * e], [0.02 * e, 0.075 * e, 0.09 * e, 0.05 * e, 0.03 * e], corpo_c, 7); _t(m, [Vector3(0.31 + pesc, 0.04, 0) * e, Vector3(0.42 + pesc, 0.025, 0) * e], [0.025 * e, 0.004 * e], bico, 5)
	for s in [-1, 1]:
		var a := Vector3(0.12, 0.03, s * 0.05) * e; var b := Vector3(-0.12, 0.03, s * 0.05) * e; var c := Vector3(-0.10, 0.03, s * asa * 0.5) * e; var d := Vector3(0.15, 0.03, s * asa * 0.5) * e; var f := Vector3(-0.10, 0.03, s * asa) * e; var g := Vector3(-0.02, 0.03, s * asa * 0.98) * e; _f(m, a, b, c, d, asa_c); _f(m, d, c, f, g, asa_c.darkened(0.25))
	_f(m, Vector3(-0.26, 0.0, 0.05) * e, Vector3(-0.26, 0.0, -0.05) * e, Vector3(-0.44, 0.0, -0.09) * e, Vector3(-0.44, 0.0, 0.09) * e, asa_c)
static func faz(t: String) -> Malha:
	var m := Malha.new()
	match t:
		"boi": corpo(m, {h = 1.02, c = 1.75, g = 0.36, barriga = 0.3, pesc = Vector2(0.34, 0.16), foc = Vector2(0.36, -0.22), gc = 0.17, gp = 0.24, pr = 0.062, chifre = [0.1, 0.24, 0.24], cauda = [0.022, 0.62, 2.4], orelha = 0.2}); _t(m, [Vector3(0.42, 1.36, 0), Vector3(0.52, 1.48, 0), Vector3(0.68, 1.38, 0)], [0.1, 0.15, 0.1], Color.WHITE, 7)
		"cavalo": corpo(m, {h = 1.12, c = 1.65, g = 0.30, pesc = Vector2(0.42, 0.52), foc = Vector2(0.42, -0.24), gc = 0.125, gp = 0.19, pr = 0.05, crina = true, cauda = [0.05, 0.62, 1.5], orelha = 0.16})
		"cabra": corpo(m, {h = 0.56, c = 0.86, g = 0.165, pesc = Vector2(0.16, 0.24), foc = Vector2(0.19, -0.09), gc = 0.072, gp = 0.08, pr = 0.026, chifre = [-0.14, 0.12, 0.05], cauda = [0.025, -0.06, 0.6], orelha = 0.12})
		"porco": corpo(m, {h = 0.43, c = 0.98, g = 0.21, barriga = 0.25, pesc = Vector2(0.14, 0.0), foc = Vector2(0.24, -0.07), gc = 0.12, gp = 0.17, pr = 0.032, cauda = [0.012, -0.05], orelha = 0.12})
		"cao": corpo(m, {h = 0.44, c = 0.72, g = 0.115, barriga = -0.1, pesc = Vector2(0.13, 0.17), foc = Vector2(0.18, -0.035), gc = 0.066, gp = 0.068, pr = 0.021, cauda = [0.018, -0.24, 0.7], orelha = 0.09})
		"capivara": corpo(m, {h = 0.40, c = 0.98, g = 0.225, barriga = 0.25, pesc = Vector2(0.14, 0.10), foc = Vector2(0.23, -0.03), gc = 0.115, gp = 0.17, pr = 0.032, cauda = [0.01, 0.03], orelha = 0.06})
		"anta": corpo(m, {h = 0.72, c = 1.5, g = 0.32, barriga = 0.2, pesc = Vector2(0.24, 0.12), foc = Vector2(0.38, -0.20), gc = 0.14, gp = 0.24, pr = 0.05, cauda = [0.015, 0.08], orelha = 0.1})
		"veado": corpo(m, {h = 0.80, c = 1.08, g = 0.175, pesc = Vector2(0.20, 0.36), foc = Vector2(0.23, -0.08), gc = 0.075, gp = 0.08, pr = 0.026, chifre = [0.02, 0.24, 0.10], cauda = [0.03, 0.10, 0.6], orelha = 0.17})
		"queixada": # porco-do-mato: escuro, crina eriçada no lombo, queixo branco, tromba curta
			corpo(m, {h = 0.42, c = 0.92, g = 0.20, barriga = 0.12, pesc = Vector2(0.15, 0.02), foc = Vector2(0.27, -0.10), gc = 0.135, gp = 0.19, pr = 0.030, cauda = [0.012, 0.0], orelha = 0.09, cor = Color("#3a302a")})
			for k in 13: var x := -0.42 + k * 0.075; for s in [-1, 1]: _f(m, Vector3(x, 0.59, s * 0.012), Vector3(x + 0.07, 0.59, s * 0.012), Vector3(x - 0.01, 0.70 + (k % 3) * 0.015, s * 0.03), Vector3(x - 0.05, 0.69, s * 0.02), Color("#1c1612"))
			var qx := Vector3(0.386, 0.50, 0) + Vector3(0.15, 0.02, 0); for s in [-1, 1]: _t(m, [qx + Vector3(0.02, -0.10, s * 0.045), qx + Vector3(0.14, -0.13, s * 0.05), qx + Vector3(0.22, -0.125, s * 0.03)], [0.05, 0.055, 0.02], Color("#e4dccb"), 6); _t(m, [qx + Vector3(0.20, -0.12, s * 0.055), qx + Vector3(0.215, -0.055, s * 0.07)], [0.012, 0.002], Color("#f3eee0"), 4)
		"onca":
			corpo(m, {h = 0.62, c = 1.25, g = 0.20, pesc = Vector2(0.18, 0.10), foc = Vector2(0.19, -0.05), gc = 0.13, gp = 0.15, pr = 0.055, cauda = [0.035, 0.42, 1.0], orelha = 0.07, cor = Color("#cf9340")}); var r := RandomNumberGenerator.new(); r.seed = 2
			for k in 60: var a := r.randf_range(-1.1, 1.9); var x := r.randf_range(-0.55, 0.45); var s := 1.0 if k % 2 else -1.0; var o := Vector3(x, 0.62 + sin(a) * 0.207, s * cos(a) * 0.207); var u := Vector3(0, cos(a), -s * sin(a)) * 0.034; _f(m, o - u + Vector3(0.03, 0, 0), o - u - Vector3(0.03, 0, 0), o + u - Vector3(0.03, 0, 0), o + u + Vector3(0.03, 0, 0), Color("#2a1a0e"))
		"galinha":
			_t(m, [Vector3(-0.20, 0.36, 0), Vector3(-0.12, 0.28, 0), Vector3(0.0, 0.25, 0), Vector3(0.10, 0.29, 0), Vector3(0.14, 0.38, 0), Vector3(0.15, 0.44, 0), Vector3(0.15, 0.47, 0)], [0.03, 0.08, 0.105, 0.07, 0.035, 0.035, 0.005], Color.WHITE, 8); _t(m, [Vector3(0.17, 0.44, 0), Vector3(0.22, 0.43, 0)], [0.014, 0.002], Color("#e0a030"), 4); _f(m, Vector3(0.11, 0.46, 0), Vector3(0.18, 0.46, 0), Vector3(0.17, 0.52, 0), Vector3(0.11, 0.51, 0), Color("#c8281c"))
			for s in [-1, 1]: _t(m, [Vector3(0, 0.2, s * 0.04), Vector3(0.01, 0, s * 0.04), Vector3(0.05, 0.0, s * 0.04)], [0.012, 0.009, 0.006], Color("#d89a30"), 4, 0.0 if s > 0 else 1.0); _f(m, Vector3(0.06, 0.24, s * 0.105), Vector3(-0.16, 0.30, s * 0.07), Vector3(-0.10, 0.34, s * 0.06), Vector3(0.05, 0.33, s * 0.08), Color(0.8, 0.8, 0.8))
			for k in 3: _f(m, Vector3(-0.18, 0.33, (k - 1) * 0.02), Vector3(-0.20, 0.38, (k - 1) * 0.02), Vector3(-0.31, 0.50 - k * 0.04, (k - 1) * 0.05), Vector3(-0.27, 0.40 - k * 0.04, (k - 1) * 0.05), Color(0.6, 0.6, 0.6))
		"garca":
			_t(m, [Vector3(-0.30, 0.52, 0), Vector3(-0.14, 0.60, 0), Vector3(0.06, 0.68, 0), Vector3(0.16, 0.76, 0)], [0.015, 0.075, 0.08, 0.035], Color.WHITE, 8); _t(m, [Vector3(0.14, 0.74, 0), Vector3(0.24, 0.84, 0), Vector3(0.17, 0.96, 0), Vector3(0.21, 1.08, 0), Vector3(0.28, 1.10, 0)], [0.035, 0.024, 0.02, 0.024, 0.02], Color.WHITE, 6); _t(m, [Vector3(0.28, 1.10, 0), Vector3(0.44, 1.07, 0)], [0.016, 0.002], Color("#e0a828"), 4); for s in [-1, 1]: _t(m, [Vector3(0, 0.56, s * 0.03), Vector3(-0.02, 0.28, s * 0.03), Vector3(0.0, 0.0, s * 0.03)], [0.011, 0.012, 0.009], Color("#22201c"), 4, 0.0 if s > 0 else 1.0)
		"garca_voa": ave(m, 1.35, 0.66, Color("#f6f5f0"), Color("#f2f1ec"), Color("#e0a828"), 0.12)
		"urubu": ave(m, 1.75, 0.58, Color("#1c1a18"), Color("#262320"), Color("#5a4a40"))
		"gaivota": ave(m, 1.0, 0.66, Color("#f4f4f2"), Color("#b9c2c8"), Color("#e0a828"))
		"arara": ave(m, 0.95, 0.52, Color("#c8281c"), Color("#2a5aa8"), Color("#1c1a18"))
		"peixe": var c := Color("#54707a"); _t(m, [Vector3(-0.30, 0, 0), Vector3(-0.2, 0, 0), Vector3(0, 0, 0), Vector3(0.18, 0, 0), Vector3(0.30, 0, 0)], [0.012, 0.03, 0.085, 0.07, 0.01], c, 7); _f(m, Vector3(-0.26, 0, 0), Vector3(-0.27, 0.02, 0), Vector3(-0.42, 0.12, 0), Vector3(-0.36, 0, 0), c.darkened(0.2)); _f(m, Vector3(-0.26, 0, 0), Vector3(-0.27, -0.02, 0), Vector3(-0.42, -0.12, 0), Vector3(-0.36, 0, 0), c.darkened(0.2)); _f(m, Vector3(0.08, 0.07, 0), Vector3(-0.12, 0.06, 0), Vector3(-0.1, 0.13, 0), Vector3(0.02, 0.14, 0), c.darkened(0.3))
	return m
func _malha(t: String) -> ArrayMesh:
	if not figuras.has(t): figuras[t] = (faz(t) if t in T or t in ["garca_voa", "urubu", "gaivota", "arara", "peixe"] else Navios.faz(t, "reino" if ano < 1822 and t in ["nau", "caravela", "escuna"] else "")).pronta(Materiais.de)
	return figuras[t]
const SEM_SOMBRA := ["peixe", "garca", "garca_voa", "urubu", "gaivota", "arara"] # pássaro não projeta sombra, por decisão do João
func _mm(t: String) -> MultiMesh:
	if not mm.has(t): var q := MultiMesh.new(); q.transform_format = MultiMesh.TRANSFORM_3D; q.use_colors = true; q.use_custom_data = true; q.mesh = _malha(t); q.instance_count = 200; q.visible_instance_count = 0; var n := MultiMeshInstance3D.new(); n.multimesh = q; n.custom_aabb = AABB(Vector3(-20, -80, -20), Vector3(Mapa.W * Mapa.L + 40, 500, Mapa.H * Mapa.L + 40)); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if nivel > 0 and t not in SEM_SOMBRA else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); mm[t] = q
	return mm[t]

# ---------------------------------------------------------------- onde cada um vive
func _livre(p: Vector3) -> bool: var i := Mapa.quadra(p); return i >= 0 and not cid.ocupa.has(i) and i < cid.sab.size() and cid.sab[i] > 0 and Mapa.tipo(p.x, p.z) >= 2 and cid.via_livre(p) and not cid.santo.has(i) and not cid.monturo.has(i) and not (cid.praca and p.distance_to(Mapa.meio(cid.centro)) < 21.0)
func e_pasto(i: int) -> bool: return cid.ocupa.has(i) and cid.pred[cid.ocupa[i]].get("cul", "") == "pas"
func _livre_t(t: String, p: Vector3) -> bool: # vaca não atravessa a cerca do pasto
	if t != "boi": return _livre(p)
	for d in [Vector3(1.3, 0, 1.3), Vector3(-1.3, 0, 1.3), Vector3(1.3, 0, -1.3), Vector3(-1.3, 0, -1.3)]: if not e_pasto(Mapa.quadra(p + d)): return false
	return true
func _serve(t: String, i: int) -> bool:
	if t == "boi": return i >= 0 and i < cid.sab.size() and cid.sab[i] > 0 and e_pasto(i)
	if i < 0 or i >= cid.sab.size() or not cid.sab[i] or cid.ocupa.has(i) or cid.via_nos.has(i) or cid.santo.has(i) or cid.monturo.has(i): return false
	var W := Mapa.W; var ma := i < cid.mata.size() and cid.mata[i] > 0; var c := 0; var a := 0; var q := 0; var urb := 0
	for y in range(-2, 3): for x in range(-2, 3):
		var j := i + y * W + x; if j < 0 or j >= cid.sab.size(): continue
		if Mapa.ter[j] < 2: a += 1
		if j < cid.mata.size() and cid.mata[j]: q += 1
		if cid.ocupa.has(j): var b: Dictionary = cid.pred[cid.ocupa[j]]; c += 1; urb += 1 if int(b.get("l", 1)) > 2 else 0
	if Mapa.ter[i] != 2: return false
	match T[t].onde:
		"pasto": return not ma and c <= 3 and a == 0 and ano < 1980 and (c > 0 or q < 6)
		"casa": return not ma and c >= 1 and c <= 9 and urb == 0 and ano < 1945
		"rua": return not ma and c >= 2
		"beira": return a > 0 and a < 16 and c < 4
		"mata": return q > 5 and c == 0 and not ma
	return false
func _busca(foco: Vector3) -> void: # um grupo novo por vez, fora do centro da tela
	var K := T.keys(); var t: String = K[r.randi() % K.size()]; if ano > 1930 and t in ["veado", "anta"] and r.randf() < 0.8: return
	if L.filter(func(b): return b.t == t).size() >= [2, 4, 9, 14, 18][nivel]: return
	for v in 14:
		var a := r.randf() * TAU; var d := r.randf_range(14.0, 105.0); var p := foco + Vector3(cos(a), 0, sin(a)) * d; var i := Mapa.quadra(p); if i < 0 or not _serve(t, i): continue
		var g: Array = T[t].grupo; var o := Mapa.meio(i)
		if L.any(func(b): return b.o.distance_to(o) < (24.0 if t != "cao" else 9.0)): continue
		for k in r.randi_range(g[0], g[1]):
			var q := o + Vector3(r.randf_range(-5, 5), 0, r.randf_range(-5, 5)); if not _livre_t(t, q): continue
			var c := Color(CORES[t][r.randi() % CORES[t].size()] if t != "garca" else "#f4f3ee").srgb_to_linear(); L.append({t = t, p = q, o = o, g = r.randf() * TAU, alvo = q, para = r.randf() * 5.0, c = c, f = r.randf(), an = 0.0, e = r.randf_range(0.88, 1.1)})
		return

var ceu := []; var card := []; var t_c := 0.0; var t_b := 0.0; var t_s := 2.0
var gasto := 0.0
func _process(dt: float) -> void: var t0 := Time.get_ticks_usec(); _vive(dt); gasto = lerpf(gasto, (Time.get_ticks_usec() - t0) / 1000.0, 0.05)
func _vive(dt: float) -> void:
	if cid == null or not ativo or Mapa.alt.is_empty() or cid.sab.is_empty(): return
	dt = minf(dt, 0.1); var cam := get_viewport().get_camera_3d(); if cam == null: return
	var foco := cid.olho; var alto := cam.global_position.y - Mapa.altura(foco.x, foco.z); t_n -= dt; t_c -= dt; t_b -= dt; t_s -= dt; var N := {}; for t in mm: N[t] = 0
	if t_n <= 0.0 and alto < 230.0: t_n = 0.12; _busca(foco)
	var K := []
	for b in L:
		if b.p.distance_to(foco) > 150.0 or alto > 260.0: continue
		K.append(b); _pasta(b, dt); _poe(N, b.t, Transform3D(Basis(Vector3.UP, b.g).scaled(Vector3.ONE * b.e), b.p), b.c, Color(b.f, 0, b.an, T[b.t].q))
	L = K; _aves(foco, alto, dt, N); _peixes(foco, alto, dt, N); _barcos(foco, dt)
	for t in mm: mm[t].visible_instance_count = N.get(t, 0)
func _poe(N: Dictionary, t: String, x: Transform3D, c: Color, k: Color) -> void:
	var q := _mm(t); var i: int = N.get(t, 0); if i >= 200: return
	q.set_instance_transform(i, x); q.set_instance_color(i, Color(c.r, c.g, c.b, 1.0)); q.set_instance_custom_data(i, k); N[t] = i + 1
func _pasta(b: Dictionary, dt: float) -> void: # anda um pouco, para, pasta
	if b.para > 0.0: b.para -= dt; b.an = move_toward(b.an, 0.0, dt * 3.0); return
	var d := Vector2(b.alvo.x - b.p.x, b.alvo.z - b.p.z); var v: float = T[b.t].v
	if d.length() < 0.35:
		var a := r.randf() * TAU; var q: Vector3 = b.o + Vector3(cos(a), 0, sin(a)) * r.randf_range(1.0, 9.0 if b.t != "cao" else 22.0); b.para = r.randf_range(2.0, 11.0) if b.t not in ["cao", "galinha"] else r.randf_range(0.4, 4.0); if _livre_t(b.t, q): b.alvo = q
		return
	b.an = move_toward(b.an, 1.0, dt * 3.0); var g := atan2(-d.y, d.x); b.g = lerp_angle(b.g, g, 1.0 - exp(-dt * 3.0)); var p: Vector3 = b.p + Vector3(cos(b.g), 0, -sin(b.g)) * v * dt * b.an
	if not _livre_t(b.t, p): b.alvo = b.p; b.para = 1.0; if b.t == "boi" and not e_pasto(Mapa.quadra(b.p)): b.o = Vector3(1e6, 0, 0) # o pasto virou outra coisa
	if b.para == 1.0: return
	p.y = Mapa.altura(p.x, p.z) - 0.02; b.p = p

# ---------------------------------------------------------------- aves
func _aves(foco: Vector3, alto: float, dt: float, N: Dictionary) -> void:
	var dia := hora > 5.7 and hora < 18.8 and not chuva
	if t_c <= 0.0 and dia and alto < 420.0:
		t_c = r.randf_range(1.5, 4.0); if ceu.size() < [1, 1, 3, 4, 5][nivel]: _bando(foco)
	var K := []
	for g in ceu:
		g.u += dt; if not dia or g.o.distance_to(foco) > 420.0 or (g.t != "urubu" and g.u > g.fim): continue
		K.append(g); if g.t != "urubu": g.o += g.d * dt
		for a in g.a:
			var p: Vector3; var dir: Vector3; var bate := 0.0
			if g.t == "urubu": var w: float = g.u * a.v + a.f * TAU; p = g.o + Vector3(cos(w) * a.R, a.h + sin(g.u * 0.2 + a.f * 9.0) * 3.0, sin(w) * a.R); dir = Vector3(-sin(w), 0, cos(w)); bate = 1.0 if fmod(g.u * 0.13 + a.f, 1.0) > 0.86 else 0.0
			else: p = g.o + a.o + Vector3(0, sin(g.u * 1.3 + a.f * 9.0) * 0.5, 0); dir = g.d.normalized(); bate = 1.0 if g.t != "gaivota" or fmod(g.u * 0.21 + a.f, 1.0) > 0.45 else 0.15
			var z := dir.cross(Vector3.UP).normalized(); var ro := 0.35 if g.t == "urubu" else 0.0; var b := Basis(dir, Vector3.UP, z).rotated(dir, -ro); _poe(N, g.t, Transform3D(b, p), Color.WHITE, Color(a.f, 1, bate, 0))
	ceu = K
func _agua_perto(foco: Vector3, R: float) -> Vector3: # um ponto d'água sorteado
	for v in 20: var a := r.randf() * TAU; var p := foco + Vector3(cos(a), 0, sin(a)) * sqrt(r.randf()) * R; var i := Mapa.quadra(p); if i >= 0 and Mapa.ter[i] < 2 and i < cid.sab.size() and cid.sab[i]: return p
	return Vector3.INF
func _bando(foco: Vector3) -> void:
	var ag := _agua_perto(foco, 160.0); var t := "urubu"; var q := r.randf(); if ag != Vector3.INF and q < 0.62: t = "garca_voa" if Mapa.ter[Mapa.quadra(ag)] == 1 or q < 0.2 else "gaivota"
	elif q > 0.82 and ano < 1960: t = "arara"
	var A := []; var n: int = {"urubu": 5, "garca_voa": 7, "gaivota": 9, "arara": 4}[t]; n = r.randi_range(n - 2, n + 2)
	if t == "urubu":
		for k in n: A.append({f = r.randf(), R = r.randf_range(9.0, 26.0), h = r.randf_range(0, 14), v = r.randf_range(0.28, 0.42)})
		if ceu.any(func(g): return g.t == "urubu"): return
		var o := foco + Vector3(r.randf_range(-70, 70), 0, r.randf_range(-70, 70)); o.y = Mapa.sobre(o.x, o.z) + r.randf_range(30, 48); ceu.append({t = t, o = o, a = A, u = 0.0, d = Vector3.ZERO, fim = 1e9}); return
	var a := r.randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var l := d.cross(Vector3.UP); var v: float = {"garca_voa": 7.5, "gaivota": 6.5, "arara": 9.5}[t]; var c := (ag if ag != Vector3.INF and t != "arara" else foco) + Vector3(r.randf_range(-20, 20), 0, r.randf_range(-20, 20)); var o := c - d * 150.0; o.y = maxf(Mapa.sobre(c.x, c.z), Mapa.sobre(foco.x, foco.z)) + r.randf_range(9, 20)
	for k in n: var s := (k + 1) / 2 * (1 if k % 2 else -1); A.append({f = r.randf(), o = -d * absf(s) * 1.7 + l * s * 1.9 if t == "garca_voa" else Vector3(r.randf_range(-6, 6), r.randf_range(-2, 2), r.randf_range(-6, 6))})
	ceu.append({t = t, o = o, a = A, u = 0.0, d = d * v, fim = 300.0 / v})

# ---------------------------------------------------------------- peixes: cardumes logo abaixo da superfície e saltos
func _peixes(foco: Vector3, alto: float, dt: float, N: Dictionary) -> void:
	if alto > 46.0: card = []; return # peixes miúdos são enfeite: só de perto; os cardumes de pesca ficam em vida.gd
	if card.size() < [1, 2, 5, 7, 8][nivel] and Engine.get_process_frames() % 4 == 0:
		var p := _agua_perto(foco, clampf(alto * 1.4, 16.0, 60.0))
		if p != Vector3.INF and _largo(p, 5.0):
			var A := []
			for k in r.randi_range(9, 20): A.append({o = Vector3(r.randf_range(-3.4, 3.4), 0, r.randf_range(-2.4, 2.4)), f = r.randf(), e = r.randf_range(1.1, 2.1)})
			card.append({p = p, g = r.randf() * TAU, a = A, v = 0.6, u = 0.0})
	var K := []
	for c in card:
		if c.p.distance_to(foco) > clampf(alto * 2.2, 34.0, 90.0): continue
		K.append(c); c.u += dt; c.g += sin(c.u * 0.4 + c.a[0].f * 9.0) * dt * 0.5; var d := Vector3(cos(c.g), 0, -sin(c.g)); if not _largo(c.p + d * 5.0, 2.0): c.g += dt * 2.5
		var q: Vector3 = c.p + d * c.v * dt; if _largo(q, 1.0): c.p = q
		for a in c.a: var gi: float = c.g + sin(c.u * 7.0 + a.f * 30.0) * 0.16; var o: Vector3 = Basis(Vector3.UP, c.g) * a.o; _poe(N, "peixe", Transform3D(Basis(Vector3.UP, gi).scaled(Vector3.ONE * a.e), c.p * Vector3(1, 0, 1) + o + Vector3(sin(c.u + a.f * 9.0) * 0.3, -0.42 - 0.25 * a.f, 0)), Color.WHITE, Color(a.f, 0, 0, 0))
	card = K
	if t_s <= 0.0 and not card.is_empty(): # salto
		t_s = r.randf_range(0.7, 2.6); var c: Dictionary = card[r.randi() % card.size()]; saltos.append({p = c.p * Vector3(1, 0, 1) + Vector3(r.randf_range(-2, 2), 0, r.randf_range(-2, 2)), g = c.g + r.randf_range(-0.6, 0.6), u = 0.0, e = r.randf_range(1.8, 3.0)}); _espirra(saltos[-1].p)
	for s in saltos:
		s.u += dt / 0.75; var u: float = s.u; var h: float = (4.0 * u * (1.0 - u)) * 0.75 * s.e; var d := Vector3(cos(s.g), 0, -sin(s.g)); if u >= 1.0: _espirra(s.p + d * 1.3); continue
		_poe(N, "peixe", Transform3D((Basis(Vector3.UP, s.g) * Basis(Vector3.BACK, lerpf(1.0, -1.0, u))).scaled(Vector3.ONE * s.e), s.p + d * 1.3 * u + Vector3(0, h - 0.1, 0)), Color(1.3, 1.3, 1.3), Color(0, 0, 0, 0))
	saltos = saltos.filter(func(s): return s.u < 1.0)
func _largo(p: Vector3, R: float) -> bool: # água em toda a volta
	for k in 8: if Mapa.altura(p.x + cos(k * TAU / 8) * R, p.z + sin(k * TAU / 8) * R) > -0.45: return false
	return Mapa.altura(p.x, p.z) < -0.45
var gotas: CPUParticles3D
func _espirra(p: Vector3) -> void:
	var g := CPUParticles3D.new(); g.one_shot = true; g.explosiveness = 0.95; g.amount = 14; g.lifetime = 0.6; g.direction = Vector3.UP; g.spread = 38.0; g.initial_velocity_min = 1.0; g.initial_velocity_max = 2.4; g.gravity = Vector3(0, -9, 0); var q := QuadMesh.new(); q.size = Vector2(0.07, 0.07); var mt := StandardMaterial3D.new(); mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mt.albedo_color = Color(0.92, 0.96, 0.98); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; q.material = mt; g.mesh = q; g.position = p; add_child(g); g.emitting = true; g.finished.connect(g.queue_free)

# ---------------------------------------------------------------- barcos
func _tipos() -> Array:
	if ano < 1810: return ["canoa", "canoa", "saveiro"]
	if ano < 1920: return ["canoa", "saveiro", "saveiro"]
	if ano < 1960: return ["canoa", "pesqueiro", "saveiro"]
	return ["pesqueiro", "lancha", "lancha"]
func _grande() -> String: return "caravela" if ano < 1600 else ("nau" if ano < 1780 else ("escuna" if ano < 1880 else ("vapor" if ano < 1955 else "cargueiro")))
func _barcos(foco: Vector3, dt: float) -> void:
	if t_b <= 0.0:
		t_b = 1.0; var donos := {}; var novo := []
		for id in cid.pred:
			var q: Dictionary = cid.pred[id]; if q.ob > 0: continue
			if q.k in ["porto", "fluvial", "pesca"] or q.has("pe"): donos[int(id)] = q
		for b in barcos: # o barco some com o dono, com a época ou com a distância
			if donos.has(b.dono) and b.p.distance_to(foco) < 700.0 and (b.t in _tipos() or b.t == _grande() or b.faz == "margem"): novo.append(b)
			else: b.n.queue_free()
		barcos = novo; var n := {}; for b in barcos: n[b.dono] = n.get(b.dono, 0) + 1
		var ids := donos.keys(); ids.shuffle()
		for id in ids: # só há barco de quem tem onde atracar. Cardume é do cais de pescadores; a casinha do colono só tem uma canoa, na margem
			var q: Dictionary = donos[id]; var o := Mapa.meio(int(q.i)); if o.distance_to(foco) > 480.0 or barcos.size() > 16: continue
			var faz: String = "margem" if q.has("pe") else ("cardume" if q.k == "pesca" else ("carga" if q.k == "porto" else "rio")); if n.get(id, 0) >= {"margem": 1, "cardume": 3, "carga": 2, "rio": 1}[faz]: continue
			_solta(q, int(id), "canoa" if faz == "margem" else (_grande() if faz == "carga" else _tipos()[1 + r.randi() % 2]), faz); break
	for b in barcos:
		var d := Vector2(b.alvo.x - b.p.x, b.alvo.z - b.p.z); b.u += dt
		if b.para > 0.0: b.para -= dt; b.vv = move_toward(b.vv, 0.0, dt * 0.5)
		elif d.length() < 3.0: b.para = r.randf_range(14, 40) if b.get("pesca", false) else r.randf_range(6, 20); _rumo(b)
		else: b.g = lerp_angle(b.g, atan2(-d.y, d.x), 1.0 - exp(-dt * (0.35 if b.gr else 0.8))); var va: float = b.v * maxf(0.15, cos(angle_difference(b.g, atan2(-d.y, d.x)))); b.vv = move_toward(b.vv, va, dt * 0.5)
		var p: Vector3 = b.p + Vector3(cos(b.g), 0, -sin(b.g)) * b.vv * dt; if _largo(p, b.R * 0.6): b.p = p
		elif b.para <= 0.0: b.para = 3.0; b.vv = 0.0; _rumo(b)
		var s: float = 0.4 if b.gr else 1.0; b.n.transform = Transform3D(Basis(Vector3.UP, b.g) * Basis(Vector3.RIGHT, sin(b.u * 0.9) * 0.035 * s) * Basis(Vector3.BACK, sin(b.u * 0.63) * 0.02 * s), b.p + Vector3(0, sin(b.u * 1.1) * 0.06, 0))
func _solta(pr: Dictionary, dono: int, t: String, faz_: String) -> void:
	var gr := faz_ == "carga"; var perto := 30.0 if faz_ == "margem" else 190.0; var o := Mapa.meio(int(pr.i)); var R: float = {"caravela": 13.0, "nau": 17.0, "escuna": 15.0, "vapor": 25.0, "cargueiro": 36.0, "saveiro": 7.0, "pesqueiro": 7.5, "lancha": 6.0, "canoa": 3.0 if faz_ == "margem" else 4.0}[t]
	for v in 30:
		var a := r.randf() * TAU; var p := o + Vector3(cos(a), 0, sin(a)) * r.randf_range(8.0, perto); p.y = 0; if Mapa.quadra(p) < 0 or not _largo(p, R) or not _largo(p, R * 0.5): continue
		if barcos.any(func(b): return b.p.distance_to(p) < b.R + R): continue
		var n := MeshInstance3D.new(); n.mesh = _malha(t); n.visibility_range_end = 900.0 if gr else 380.0; add_child(n); var b := {n = n, dono = dono, faz = faz_, terra = o, t = t, gr = gr, p = p, o = p, casa = p, alvo = p, g = r.randf() * TAU, para = 0.0, R = R, v = 2.6 if gr else (3.2 if t == "lancha" else (1.2 if t != "canoa" else 0.7)), vv = 0.0, u = r.randf() * 20.0}; barcos.append(b); _rumo(b); return
var pesq := [] # cardumes de pesca, vindos das regras: posições
func _pesqueiro(b: Dictionary) -> bool: # vai ao cardume mais próximo, fica pescando e volta para a margem
	if b.faz != "cardume" or pesq.is_empty(): return false
	var o: Vector3 = b.casa; var alvo := Vector3.INF
	if b.get("pesca", false): b.pesca = false; alvo = o
	else:
		var m := 420.0
		for q in pesq: var d: float = q.distance_to(o) + r.randf() * 60.0; if d < m: m = d; alvo = q + Vector3(r.randf_range(-7, 7), 0, r.randf_range(-7, 7))
		if alvo == Vector3.INF: return false
		b.pesca = true
	if _reta(b, alvo): b.alvo = alvo; return true
	for v in 26: # contorna a margem por um ponto no meio
		var q: Vector3 = b.p.lerp(alvo, r.randf_range(0.2, 0.8)) + Vector3(r.randf_range(-90, 90), 0, r.randf_range(-90, 90)); q.y = 0
		if _reta(b, q) and q.distance_to(alvo) < b.p.distance_to(alvo) + 40.0: b.alvo = q; b.pesca = not b.pesca; return true
	b.pesca = false; return false
func _beira(p: Vector3) -> bool: # água com margem a até 15 m
	for k in 8: if Mapa.altura(p.x + cos(k * TAU / 8) * 15.0, p.z + sin(k * TAU / 8) * 15.0) > 0.3: return true
	return false
func _reta(b: Dictionary, q: Vector3) -> bool:
	if Mapa.quadra(q) < 0: return false
	var n := int(b.p.distance_to(q) / 7.0)
	for k in n + 1: if not _largo(b.p.lerp(q, float(k) / maxi(n, 1)), b.R * 0.8): return false
	return true
func _rumo(b: Dictionary) -> void:
	if b.faz == "margem": # a canoa do colono fica perto de casa, com terra por perto
		for v in 24:
			var a := r.randf() * TAU; var q: Vector3 = b.terra + Vector3(cos(a), 0, sin(a)) * r.randf_range(8, 42); q.y = 0
			if _beira(q) and _reta(b, q): b.alvo = q; b.pesca = true; return
		b.para = 20.0; return
	if _pesqueiro(b): return
	for v in 16:
		var a := r.randf() * TAU; var q: Vector3 = b.p + Vector3(cos(a), 0, sin(a)) * r.randf_range(20, 130); q.y = 0; var n := int(b.p.distance_to(q) / 8.0); var ok := Mapa.quadra(q) >= 0
		for k in n + 1:
			if not ok: break
			ok = _largo(b.p.lerp(q, float(k) / n), b.R)
		if ok: b.alvo = q; return
	b.para = 20.0

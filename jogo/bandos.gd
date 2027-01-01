class_name Bandos
extends Node3D
## Grupos com nome que atravessam o mapa: tropa, milícia, invasores, guerreiros, bichos do mato, expedições, visitantes, protestos e ocupação.
## A posição vem das regras a cada semana; aqui o grupo anda no ritmo certo até ela, com as pernas mexendo.
var cid: Cidade; var ano := 1750; var G := {}; var figuras := {}
const NOMES := {"fera": {"onca": "Onça", "queixada": "Bando de queixadas", "ataque": "Guerreiros", "forca": "Invasores"}, "tropa": {"": "Tropa"}, "expedicao": {"": "Expedição"}, "visita": {"": "Visitantes"}, "missao": {"": "Missionários"}, "marcha": {"": "Tropa em marcha"}}
const PELE := ["#8f5f42", "#c08a66", "#5a3826"]; const QUADRIL := 0.9
func limpa() -> void:
	for k in G: G[k].n.queue_free()
	G = {}

# ---------------------------------------------------------------- figuras
static func _gente(m: Malha, d: Dictionary) -> void: # olhando para +x. Pernas com alfa 0 e 1 andam no desenho dos bichos
	var pele := Color(d.pele); var cam := Color(d.camisa); var cal := Color(d.calca)
	for s in [-1, 1]:
		var a := 0.0 if s < 0 else 1.0
		Bichos._t(m, [Vector3(0, 0.92, s * 0.09), Vector3(0.01, 0.48, s * 0.10), Vector3(0, 0.12, s * 0.10)], [0.095, 0.07, 0.055], cal, 7, a); Bichos._t(m, [Vector3(-0.07, 0.07, s * 0.10), Vector3(0.05, 0.07, s * 0.10), Vector3(0.17, 0.04, s * 0.10)], [0.05, 0.065, 0.03], Color(d.get("bota", "#1d140e")), 6, a)
		var mao := Vector3(0.05, 0.86, s * 0.27) if s < 0 or d.arma == "" else Vector3(0.24, 1.10, s * 0.14)
		Bichos._t(m, [Vector3(0, 1.40, s * 0.18), Vector3(0.02, 1.12, s * 0.27), mao], [0.065, 0.055, 0.04], pele if d.get("nu", false) else cam, 6); Bichos._t(m, [mao, mao + Vector3(0.03, -0.07, 0)], [0.042, 0.03], pele, 5)
	Bichos._t(m, [Vector3(0, 0.84, 0), Vector3(0, 1.0, 0), Vector3(0.01, 1.28, 0), Vector3(0, 1.42, 0), Vector3(0, 1.49, 0)], [0.17, 0.155, 0.19, 0.16, 0.06], pele if d.get("nu", false) else cam, 9)
	Bichos._t(m, [Vector3(0.01, 1.46, 0), Vector3(0.02, 1.54, 0), Vector3(0.02, 1.64, 0), Vector3(0.01, 1.73, 0), Vector3(0, 1.77, 0)], [0.055, 0.075, 0.10, 0.075, 0.01], pele, 8); Bichos._t(m, [Vector3(-0.03, 1.55, 0), Vector3(-0.03, 1.66, 0), Vector3(-0.02, 1.75, 0), Vector3(-0.02, 1.785, 0)], [0.07, 0.108, 0.08, 0.01], Color("#17100b"), 8)
	if d.get("batina", false): Bichos._t(m, [Vector3(0, 0.10, 0), Vector3(0, 0.5, 0), Vector3(0, 0.98, 0)], [0.27, 0.22, 0.165], cam, 12, 0.5); Bichos._t(m, [Vector3(0, 0.96, 0), Vector3(0, 1.01, 0)], [0.172, 0.168], Color("#d8cfb8"), 10); Bichos._f(m, Vector3(0.178, 1.16, 0.02), Vector3(0.178, 1.16, -0.02), Vector3(0.186, 1.34, -0.02), Vector3(0.186, 1.34, 0.02), Color("#d8b04a")); Bichos._f(m, Vector3(0.184, 1.26, 0.06), Vector3(0.184, 1.26, -0.06), Vector3(0.186, 1.295, -0.06), Vector3(0.186, 1.295, 0.06), Color("#d8b04a")) # batina, cordão e cruz
	if d.has("cinto"): # correias cruzadas e cinturão
		var ci := Color(d.cinto); Bichos._t(m, [Vector3(0, 0.93, 0), Vector3(0, 0.99, 0)], [0.172, 0.166], ci, 9)
		for s in [-1, 1]: Bichos._f(m, Vector3(0.175, 1.0, s * 0.10), Vector3(0.175, 1.0, s * 0.05), Vector3(0.175, 1.38, -s * 0.13), Vector3(0.175, 1.38, -s * 0.08), ci)
	match str(d.get("chapeu", "")):
		"tricornio": Bichos._t(m, [Vector3(0, 1.71, 0), Vector3(0, 1.73, 0), Vector3(0, 1.80, 0)], [0.20, 0.21, 0.13], Color("#14110f"), 3); Bichos._t(m, [Vector3(0, 1.70, 0), Vector3(0, 1.84, 0), Vector3(0, 1.86, 0)], [0.11, 0.095, 0.01], Color("#14110f"), 8)
		"barretina": Bichos._t(m, [Vector3(0, 1.68, 0), Vector3(0, 1.93, 0), Vector3(0, 1.94, 0)], [0.108, 0.122, 0.01], Color("#14110f"), 9); Bichos._t(m, [Vector3(0.11, 1.84, 0), Vector3(0.125, 2.02, 0)], [0.022, 0.03], Color(d.get("pluma", "#c8301c")), 5)
		"quepe": Bichos._t(m, [Vector3(0, 1.68, 0), Vector3(0, 1.79, 0), Vector3(0, 1.80, 0)], [0.108, 0.098, 0.01], cam, 9); Bichos._f(m, Vector3(0.09, 1.69, 0.08), Vector3(0.09, 1.69, -0.08), Vector3(0.20, 1.66, -0.06), Vector3(0.20, 1.66, 0.06), Color("#14110f"))
		"capacete": Bichos._t(m, [Vector3(0, 1.64, 0), Vector3(0, 1.68, 0), Vector3(0, 1.77, 0), Vector3(0, 1.83, 0)], [0.145, 0.135, 0.11, 0.01], Color("#4a5236"), 10)
		"palha": Bichos._t(m, [Vector3(0, 1.69, 0), Vector3(0, 1.705, 0), Vector3(0, 1.71, 0), Vector3(0, 1.82, 0), Vector3(0, 1.84, 0)], [0.25, 0.24, 0.115, 0.10, 0.01], Color("#b59655"), 10)
		"couro": Bichos._t(m, [Vector3(0, 1.69, 0), Vector3(0, 1.71, 0), Vector3(0, 1.72, 0), Vector3(0, 1.83, 0), Vector3(0, 1.85, 0)], [0.22, 0.21, 0.115, 0.105, 0.01], Color("#5b3a20"), 10)
		"penas": 
			Bichos._t(m, [Vector3(0, 1.67, 0), Vector3(0, 1.71, 0)], [0.112, 0.108], Color("#a8281c"), 9)
			for k in 7: var a := (k - 3) * 0.36; var b := Vector3(-0.02, 1.70, sin(a) * 0.10); var t := Vector3(-0.10, 1.70 + cos(a) * 0.24, sin(a) * 0.24); Bichos._f(m, b + Vector3(0, 0, 0.018), b - Vector3(0, 0, 0.018), t - Vector3(0, 0, 0.026), t + Vector3(0, 0, 0.026), Color(["#c8281c", "#e0a828", "#2a5aa8"][k % 3]))
	match str(d.arma):
		"fuzil": Bichos._t(m, [Vector3(0.20, 0.92, 0.13), Vector3(0.16, 1.15, 0.14), Vector3(0.12, 1.42, 0.16)], [0.045, 0.034, 0.028], Color("#5b3a20"), 5); Bichos._t(m, [Vector3(0.12, 1.42, 0.16), Vector3(0.04, 2.02, 0.19)], [0.017, 0.013], Color("#2b2d30"), 5); Bichos._t(m, [Vector3(0.04, 2.02, 0.19), Vector3(0.01, 2.24, 0.20)], [0.010, 0.002], Color("#aeb4b8"), 4)
		"arma": Bichos._t(m, [Vector3(0.02, 0.98, 0.17), Vector3(0.24, 1.10, 0.13), Vector3(0.62, 1.22, 0.02)], [0.04, 0.032, 0.018], Color("#3a2c22"), 5)
		"foice": Bichos._t(m, [Vector3(0.26, 0.55, 0.14), Vector3(0.20, 1.95, 0.16)], [0.018, 0.016], Color("#7a5a3c"), 5); Bichos._f(m, Vector3(0.20, 1.95, 0.16), Vector3(0.20, 1.88, 0.16), Vector3(0.52, 1.92, 0.16), Vector3(0.46, 2.02, 0.16), Color("#9aa0a4"))
		"arco": for k in 8: var a0 := (k / 8.0 - 0.5) * 2.0; var a1 := ((k + 1) / 8.0 - 0.5) * 2.0; Bichos._t(m, [Vector3(0.12 + 0.20 * cos(a0 * 1.4), 1.15 + a0 * 0.75, 0.17), Vector3(0.12 + 0.20 * cos(a1 * 1.4), 1.15 + a1 * 0.75, 0.17)], [0.014, 0.014], Color("#5b3a20"), 4)
		"cajado": Bichos._t(m, [Vector3(0.28, 0.0, 0.16), Vector3(0.24, 1.65, 0.15)], [0.018, 0.022], Color("#7a5a3c"), 5)
		"placa": Bichos._t(m, [Vector3(0.22, 0.95, 0.12), Vector3(0.20, 2.10, 0.10)], [0.017, 0.017], Color("#8a6a48"), 4); for z in [0.0, 0.02]: Bichos._f(m, Vector3(0.21 + z, 2.05, 0.52), Vector3(0.21 + z, 2.05, -0.32), Vector3(0.20 + z, 2.55, -0.32), Vector3(0.20 + z, 2.55, 0.52), Color(d.get("pano", "#f2ede0")))
	if d.get("mochila", false): Bichos._t(m, [Vector3(-0.22, 1.02, 0), Vector3(-0.23, 1.10, 0), Vector3(-0.23, 1.38, 0), Vector3(-0.21, 1.44, 0)], [0.05, 0.13, 0.13, 0.05], Color("#6d5236"), 7)
func _traje(t: String, tipo: String, cor: Array, v: int) -> Dictionary: # v = 0, 1 ou 2: três pessoas diferentes por grupo
	var p: String = PELE[v]; var civil: String = ["#d9cdb0", "#8a5a3c", "#5d6f86"][v] if ano < 1900 else ["#d8d6cf", "#a8352a", "#2f5a8c"][v]
	if t == "fera" and tipo == "ataque" or t == "visita": return {pele = ["#a5683f", "#96603c", "#b07548"][v], camisa = "#a5683f", calca = "#8f3a22" if v % 2 else "#c9b48a", nu = true, bota = "#8a5636", chapeu = "penas" if v < 2 else "", arma = "arco" if t == "fera" else "", mochila = t == "visita" and v == 1}
	if tipo == "forca" or t == "ocupa":
		var c: Array = cor if cor.size() > 2 else ["#8a6a3a", "#5b4632", "#c9a860"]; var regular: bool = c[0] not in ["#8a6a3a", "#cbb98a", "#9c6a3a"]
		return {pele = p, camisa = c[0], calca = c[1], arma = "fuzil" if regular else ["arma", "foice", "arma"][v], chapeu = ("barretina" if ano < 1880 else "quepe" if ano < 1935 else "capacete") if regular else "couro", pluma = c[0]}.merged({cinto = "#efe8d8"} if regular and ano < 1900 else {})
	if cor.has("mil"): return {pele = p, camisa = civil, calca = ["#5b4632", "#3a4250", "#6d5f48"][v], arma = ["foice", "arma", "arma"][v], chapeu = "palha" if ano < 1930 else ""}
	if t in ["tropa", "marcha"]:
		if ano < 1822: return {pele = p, camisa = "#25477e", calca = "#e9e1cd", cinto = "#efe8d8", chapeu = "tricornio", arma = "fuzil"}
		if ano < 1889: return {pele = p, camisa = "#1f3560", calca = "#dcd6c6", cinto = "#efe8d8", chapeu = "barretina", arma = "fuzil", pluma = "#e0b43a"}
		if ano < 1935: return {pele = p, camisa = "#8a7a52", calca = "#8a7a52", cinto = "#5b3a20", chapeu = "quepe", arma = "fuzil"}
		return {pele = p, camisa = "#56603c", calca = "#4c5536", cinto = "#33301f", chapeu = "capacete", arma = "arma"}
	if t == "missao": return [{pele = p, camisa = "#2a2220", calca = "#2a2220", arma = "cajado", chapeu = "couro", batina = true}, {pele = p, camisa = "#5d4633", calca = "#5d4633", arma = "", batina = true}, {pele = "#a5683f", camisa = "#d9cdb0", calca = "#8a7a62", arma = "", mochila = true}][v]
	if t == "expedicao": return {pele = p, camisa = ["#c9b48a", "#8a7a52", "#d9cdb0"][v], calca = "#5b4632", chapeu = "palha", arma = ["cajado", "arma", "foice"][v], mochila = true}
	return {pele = p, camisa = civil, calca = ["#4a4238", "#2e3440", "#6d5f48"][v], chapeu = "palha" if ano < 1920 and v != 1 else "", arma = ["placa", "", "placa"][v] if ano > 1850 else ["foice", "", "cajado"][v], pano = ["#f2ede0", "#f2ede0", "#c8372a"][v]}
func _malha(t: String, tipo: String, cor: Array, v: int) -> ArrayMesh:
	var k := "%s|%s|%s|%d|%d" % [t, tipo, str(cor), v, 0 if ano < 1822 else 1 if ano < 1850 else 2 if ano < 1889 else 3 if ano < 1935 else 4]
	if not figuras.has(k):
		var m: Malha
		if t == "fera" and tipo in ["onca", "queixada"]: m = Bichos.faz(tipo)
		else: m = Malha.new(); _gente(m, _traje(t, tipo, cor, v))
		figuras[k] = m.pronta(Materiais.de)
	return figuras[k]

# ---------------------------------------------------------------- grupos
func _novo(a: Array) -> Dictionary:
	var t := str(a[1]); var tipo := str(a[2]); var n := clampi(int(a[3]), 1, 60); var cor: Array = a[8] if a.size() > 8 else []; var no := Node3D.new(); add_child(no); var bicho := t == "fera" and tipo in ["onca", "queixada"]; var r := RandomNumberGenerator.new(); r.seed = hash(str(a[0])); var L := []
	for i in n: # lugar de cada um, em relação ao meio do grupo
		var o: Vector2
		if t in ["protesto", "ocupa"] or tipo == "fica": o = Vector2.from_angle(i * 2.4) * (0.75 * sqrt(i + 0.5) * (1.0 if t == "protesto" else 1.9))
		elif bicho: o = Vector2(-i * 0.9 + r.randf_range(-0.4, 0.4), r.randf_range(-1.6, 1.6) if n > 1 else 0.0)
		elif t in ["tropa", "marcha"] and not cor.has("mil") or tipo == "forca": var fl := 2 if n < 9 else 3; o = Vector2(-(i / fl) * 1.35 + n / fl * 0.6, (i % fl - (fl - 1) / 2.0) * 1.05)
		else: o = Vector2(-(i / 2) * 1.25 + n * 0.3 + r.randf_range(-0.3, 0.3), (i % 2 - 0.5) * 1.3 + r.randf_range(-0.3, 0.3))
		L.append({o = o, g = r.randf_range(-0.5, 0.5) if t in ["protesto", "ocupa"] else 0.0, f = r.randf(), e = r.randf_range(0.93, 1.07)})
	var M := []; var nv := 1 if bicho else mini(3, n)
	for v in nv:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = _malha(t, tipo, cor, v); mm.instance_count = (n - v + nv - 1) / nv; var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.top_level = true; mi.custom_aabb = AABB(Vector3(-40, -60, -40), Vector3(Mapa.W * Mapa.L + 80, 400, Mapa.H * Mapa.L + 80)); no.add_child(mi); M.append(mm)
	var ca := []
	if not bicho and t not in ["protesto", "ocupa"]:
		for k in ceili(n / 5.0): var cm := Malha.new(); Ruas.canoa(cm, Vector3.ZERO, 0.0, 6.4); var c := MeshInstance3D.new(); c.mesh = cm.pronta(Materiais.de); c.visible = false; c.top_level = true; no.add_child(c); ca.append(c)
	if tipo == "fica": var cm := Malha.new(); cm.barra("tora", Vector3(0, -0.3, -2.2), Vector3(0, 3.6, -2.2), 0.24, Color(0.62, 0.48, 0.36)); cm.barra("tora", Vector3(-0.95, 2.7, -2.2), Vector3(0.95, 2.7, -2.2), 0.2, Color(0.62, 0.48, 0.36)); var cz := MeshInstance3D.new(); cz.mesh = cm.pronta(Materiais.de); no.add_child(cz) # cruz de madeira no terreiro
	if t == "ocupa": var bm := Malha.new(); bm.torno("ferro", Vector3.ZERO, [Vector2(0.09, 0), Vector2(0.06, 8.6), Vector2(0, 8.7)], 7, Color("#6a5238")); for f in [[0, 7.0], [1, 7.5], [2, 8.0]]: for s in [1.0, -1.0]: bm.quad("cal", Vector3(0.06, f[1], 0.01 * s), Vector3(2.3 * s, f[1], 0.01 * s) if s > 0 else Vector3(2.3, f[1], -0.01), Vector3(2.3, f[1] + 0.5, 0.01 * s), Vector3(0.06, f[1] + 0.5, 0.01 * s), Color(cor[f[0]] if cor.size() > 2 else "#c8301c")); var b := MeshInstance3D.new(); b.mesh = bm.pronta(Materiais.de); no.add_child(b)
	var x := Label3D.new(); x.billboard = BaseMaterial3D.BILLBOARD_ENABLED; x.fixed_size = true; x.pixel_size = 0.0007; x.font_size = 26; x.outline_size = 10; x.position.y = 9.6 if t == "ocupa" else 4.0; x.no_depth_test = true; no.add_child(x)
	if t == "fera" or t == "ocupa": x.modulate = Color("#ffc9b4")
	elif t in ["tropa", "marcha"]: x.modulate = Color("#cfe4ff")
	return {n = no, l = L, m = M, ca = ca, x = x, t = t, tipo = tipo, q = n, bicho = bicho, p = Vector2.INF, a = Vector2.ZERO, g = 0.0, v = 0.0, ms = 0}
func atualiza(l: Array) -> void:
	var vi := {}
	for a in l:
		if a[1] == "nau": continue
		var k: String = str(a[0]); vi[k] = true; var p := Vector2(float(a[4]), float(a[5])) * Mapa.L; var n := clampi(int(a[3]), 1, 60)
		if G.has(k) and (G[k].q != n or G[k].t != a[1]): var an: Dictionary = G[k]; an.n.queue_free(); var nv := _novo(a); nv.p = an.p; nv.g = an.g; nv.v = an.v; nv.a = an.a; nv.ms = an.ms; G[k] = nv
		elif not G.has(k): G[k] = _novo(a)
		var g: Dictionary = G[k]; var d: Dictionary = NOMES.get(a[1], {}); g.x.text = str(a[6]) if a.size() > 6 and a[6] != "" else d.get(a[2], d.get("", str(a[1]))); var ag := Time.get_ticks_msec()
		if g.p == Vector2.INF or g.p.distance_to(p) > 90.0: g.p = p; g.a = p; g.ms = ag
		elif g.a != p: g.v = maxf(1.2, g.p.distance_to(p) / clampf((ag - g.ms) / 1000.0, 0.25, 6.0)); g.a = p; g.ms = ag
	for k in G.keys(): if not vi.has(k): G[k].n.queue_free(); G.erase(k)
func _process(dt: float) -> void:
	if G.is_empty() or Mapa.alt.is_empty(): return
	for k in G:
		var g: Dictionary = G[k]; var d: Vector2 = g.a - g.p; var anda: bool = d.length() > 0.15
		if anda: g.p = g.p.move_toward(g.a, g.v * dt); g.g = lerp_angle(g.g, atan2(-d.y, d.x), 1.0 - exp(-dt * 5.0))
		var i0 := Mapa.quadra(Vector3(g.p.x, 0, g.p.y)); var barco: bool = not g.ca.is_empty() and Mapa.tipo(g.p.x, g.p.y) < 2 and not cid.via_nos.has(i0) and not Mapa.a_vau(g.p.x, g.p.y); var B := Basis(Vector3.UP, g.g); g.n.position = Vector3(g.p.x, maxf(Mapa.sobre(g.p.x, g.p.y), 0.0) if not barco else 0.0, g.p.y)
		for c in g.ca.size(): g.ca[c].visible = barco; g.ca[c].global_transform = Transform3D(B, g.n.position + B * Vector3(-(c / 2) * 7.4, 0.12, (c % 2) * 2.6))
		var nv: int = g.m.size()
		for i in g.l.size():
			var q: Dictionary = g.l[i]; var o: Vector3 = B * (Vector3(q.o.x, 0, q.o.y) if not barco else Vector3(-(i / 5 / 2) * 7.4 + (i % 5 - 2) * 0.95, 0, (i / 5 % 2) * 2.6)); var p: Vector3 = Vector3(g.p.x + o.x, 0, g.p.y + o.z); p.y = maxf(Mapa.sobre(p.x, p.z), 0.0) if not barco else -0.38
			if g.bicho and Mapa.tipo(p.x, p.z) < 2 and p.y < 0.4: p.y = -0.26 # a nado
			if g.t in ["protesto", "ocupa"]: p.y += 0.12
			var gi: float = g.g + q.g if g.t != "protesto" else atan2(-(Mapa.meio(cid.centro).z - p.z), Mapa.meio(cid.centro).x - p.x) + q.g if Vector2(p.x, p.z).distance_to(Vector2(Mapa.meio(cid.centro).x, Mapa.meio(cid.centro).z)) > 3.0 else q.g * 6.0
			var mm: MultiMesh = g.m[i % nv]; mm.set_instance_transform(i / nv, Transform3D(Basis(Vector3.UP, gi).scaled(Vector3.ONE * q.e * (1.0 if g.bicho else 1.12)), p)); mm.set_instance_color(i / nv, Color.WHITE)
			mm.set_instance_custom_data(i / nv, Color(q.f, 0.0, (1.0 if anda else 0.0) if not barco else 0.0, (0.62 if g.tipo == "onca" else 0.5) if g.bicho else QUADRIL))

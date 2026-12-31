class_name Fundo
extends Node3D
## O que há debaixo e na beira da água: pedras, capim-marinho, corais, troncos, juncos e aguapés. Só enfeite.
## Cada desenho é feito uma vez e repetido; só existe em volta da câmera.
const P := 8 # quadras por pedaço
var cid: Cidade; var nos := {}; var M := {}; var t := 0.0; var nivel := 2
const VERDES := [Color("#4f7a2e"), Color("#6b8a34"), Color("#3f6a3a"), Color("#7d7a35")]

static func _pedra(sem: int) -> Malha:
	var m := Malha.new(); var r := RandomNumberGenerator.new(); r.seed = sem; var s := m._s("rocha"); var n1 := 7; var n2 := 5; var R := Vector3(r.randf_range(0.5, 0.95), r.randf_range(0.32, 0.6), r.randf_range(0.45, 0.8)); var J := []
	for j in n2 + 1: for i in n1: J.append(r.randf_range(0.78, 1.16))
	for j in n2 + 1:
		for i in n1 + 1: var a := TAU * i / n1; var b := PI * j / n2; var n := Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a)); var v: Vector3 = n * R * J[j * n1 + i % n1] + Vector3(0, R.y * 0.3, 0); s.v.append(v); s.n.append(n); s.c.append(Color(0.8, 0.8, 0.74).srgb_to_linear() * (0.6 + 0.4 * (n.y * 0.5 + 0.5))); s.t.append_array([1.0, 0.0, 0.0, 1.0]); s.uv.append(Vector2(a, b) * 0.6)
	for j in n2: for i in n1: var a := j * (n1 + 1) + i; s.i.append_array([a, a + n1 + 2, a + 1, a, a + n1 + 1, a + n1 + 2])
	return m
static func _tufo(sem: int, alt0: float, alt1: float, nf: int, larg: float, raio: float, cor: Array, cai := 0.12) -> Malha: # folhas compridas saindo do chão
	var m := Malha.new(); var r := RandomNumberGenerator.new(); r.seed = sem; var s := m._s("planta")
	for k in nf:
		var a := r.randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var o := Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)) * raio; var h := r.randf_range(alt0, alt1); var c: Color = cor[r.randi() % cor.size()]; var i0 := s.v.size(); var lado := Vector3(-d.z, 0, d.x); var f := r.randf()
		for i in 5: var u := i / 4.0; var p := o + Vector3.UP * h * u + d * h * (0.18 * u + cai * u * u); var w := larg * (1.0 - 0.75 * u); var cc := c.srgb_to_linear(); cc.a = 0.5 + 0.5 * u; Lavouras.pt(s, p + lado * w, (d + Vector3.UP * 0.6).normalized(), cc, p.y, f); Lavouras.pt(s, p - lado * w, (d + Vector3.UP * 0.6).normalized(), cc, p.y, f)
		for i in 4: var q := i0 + i * 2; s.i.append_array([q, q + 1, q + 3, q, q + 3, q + 2])
	return m
static func _coral(sem: int) -> Malha:
	var m := Malha.new(); var r := RandomNumberGenerator.new(); r.seed = sem; var c := [Color("#c9826a"), Color("#d2a657"), Color("#a9677c"), Color("#b9b089")][sem % 4] as Color; var s := m._s("planta")
	for k in 7: var a := r.randf() * TAU; var p := Vector3(cos(a), 0, sin(a)) * r.randf_range(0.0, 0.4); var h := r.randf_range(0.25, 0.7); Lavouras.bola(s, p + Vector3(0, h * 0.45, 0), Vector3(r.randf_range(0.10, 0.2), h * 0.55, r.randf_range(0.10, 0.2)), (c * r.randf_range(0.75, 1.1)).srgb_to_linear(), 0.0, 4, 6, 0.12, sem + k)
	for i in s.uv.size(): s.uv[i] = Vector2(0, 0)
	return m
static func _tronco(sem: int) -> Malha:
	var m := Malha.new(); var r := RandomNumberGenerator.new(); r.seed = sem; var c := Color(0.42, 0.36, 0.28); m.tubo("tronco", [Vector3(-2.0, 0.12, 0), Vector3(-0.5, 0.22, 0.2), Vector3(1.0, 0.2, -0.1), Vector3(2.2, 0.42, 0.2)], [0.24, 0.22, 0.18, 0.09], 7, [c, c, c, c]); m.tubo("tronco", [Vector3(0.6, 0.25, 0), Vector3(1.0, 0.7, 0.5), Vector3(1.2, 1.0, 1.0)], [0.10, 0.07, 0.03], 5, [c, c, c]); return m
static func _aguape(sem: int) -> Malha: # folhas que boiam, com flor
	var m := Malha.new(); var r := RandomNumberGenerator.new(); r.seed = sem; var s := m._s("planta")
	for k in 11:
		var p := Vector3(r.randf_range(-1.1, 1.1), 0.03 + k * 0.004, r.randf_range(-1.1, 1.1)); var R := r.randf_range(0.16, 0.34); var c := (VERDES[r.randi() % 3] as Color).lightened(0.12).srgb_to_linear(); c.a = 0.95; var i0 := s.v.size(); Lavouras.pt(s, p, Vector3.UP, c, 0.0, 0.0)
		for i in 9: var a := TAU * (i * 0.94 / 8.0) + k; Lavouras.pt(s, p + Vector3(cos(a) * R, 0.012, sin(a) * R), Vector3.UP, c * Color(0.88, 0.95, 0.85, 1), 0.0, 0.0)
		for i in 8: s.i.append_array([i0, i0 + i + 1, i0 + i + 2])
	for k in 2: Lavouras.bola(s, Vector3(r.randf_range(-0.7, 0.7), 0.13, r.randf_range(-0.7, 0.7)), Vector3(0.08, 0.09, 0.08), Color("#d9b3e0").srgb_to_linear(), 0.0, 3, 6, 0.2, k)
	return m
func _malha(k: String) -> Mesh:
	if not M.has(k):
		var n := int(k.right(1)); var m: Malha
		match k.left(-1):
			"pedra": m = _pedra(n * 7 + 3)
			"alga": m = _tufo(n * 5 + 1, 0.45, 1.25, 16, 0.045, 0.5, VERDES)
			"rasteira": m = _tufo(n * 9 + 2, 0.15, 0.4, 22, 0.03, 0.7, [Color("#5c7a2e"), Color("#7a8a3a")], 0.3)
			"junco": m = _tufo(n * 3 + 4, 0.9, 1.9, 20, 0.035, 0.55, [Color("#7f9440"), Color("#94a04c"), Color("#6c7f36"), Color("#b0a45c")], 0.10)
			"coral": m = _coral(n)
			"tronco": m = _tronco(n)
			_: m = _aguape(n)
		M[k] = m.pronta(Materiais.de)
	return M[k]

func limpa() -> void:
	for k in nos: for n in nos[k]: n.queue_free()
	nos = {}
func _process(dt: float) -> void:
	t -= dt; if t > 0.0 or cid == null or Mapa.alt.is_empty() or cid.sab.is_empty(): return
	t = 0.2; var c := get_viewport().get_camera_3d(); if c == null: return
	var R: float = [0.0, 60.0, 110.0, 150.0, 190.0][nivel]; var o := cid.olho; var tl := P * Mapa.L
	if c.global_position.y > R * 1.6: R = 0.0
	for k in nos.keys(): if Vector2((k.x + 0.5) * tl - o.x, (k.y + 0.5) * tl - o.z).length() > R + 130.0: _solta(k)
	if R <= 0.0: return
	var me := R + 40.0; var al := Vector2i(-1, -1); var n := int(ceil((R + 40.0) / tl)); var cx := int(o.x / tl); var cy := int(o.z / tl)
	for y in range(cy - n, cy + n + 1): for x in range(cx - n, cx + n + 1):
		if x < 0 or y < 0 or x * P >= Mapa.W or y * P >= Mapa.H or nos.has(Vector2i(x, y)): continue
		var d := Vector2((x + 0.5) * tl - o.x, (y + 0.5) * tl - o.z).length(); if d < me: me = d; al = Vector2i(x, y)
	if al.x >= 0: _faz(al)
func _solta(k: Vector2i) -> void:
	for n in nos.get(k, []): n.queue_free()
	nos.erase(k)
func _faz(k: Vector2i) -> void:
	nos[k] = []; var D := {}; var r := RandomNumberGenerator.new(); r.seed = k.x * 7349 + k.y * 911
	for y in P: for x in P:
		var X := k.x * P + x; var Y := k.y * P + y; var i := Y * Mapa.W + X; if X >= Mapa.W or Y >= Mapa.H or Mapa.ter[i] >= 2 or i >= cid.sab.size() or not cid.sab[i]: continue
		var rio := Mapa.ter[i] == 1; var mancha := sin(X * 0.61 + Y * 0.23) + sin(Y * 0.47 - X * 0.17)
		for q in (26 if Mapa.vau[i] else 13):
			var p := Vector3((X + r.randf()) * Mapa.L, 0, (Y + r.randf()) * Mapa.L); var h := Mapa.altura(p.x, p.z); var u := r.randf(); var e := r.randf_range(0.7, 1.4); var tp := ""; p.y = h - 0.04
			if h > 0.30 or h < -6.5: continue
			if Mapa.vau[i] and h <= -0.05: # baixio: seixos no fundo raso
				tp = "pedra"; e *= r.randf_range(0.18, 0.5); p.y = h - 0.10 * e; var c0 := tp + str(r.randi() % 4); if not D.has(c0): D[c0] = []
				D[c0].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * e), p)); continue
			if h > -0.28: # beira: junco, pedra e tronco encalhado
				if (cid.ocupa.has(i) or cid.via_nos.has(i)): continue
				if u < (0.34 if rio else 0.05) and mancha > -0.6: tp = "junco"
				elif u < 0.42: tp = "pedra"; e *= 0.7
				elif u > 0.988: tp = "tronco"
			elif h > -4.6:
				if rio and h > -1.4 and u < 0.10 and mancha > 0.7: tp = "aguape"; p.y = 0.0; e *= 1.2
				elif u < 0.34 and mancha > -0.3: tp = "alga"; e = minf(e, (-h - 0.12) / 1.25)
				elif u < 0.50: tp = "rasteira"
				elif u < 0.74: tp = "pedra"; e *= r.randf_range(0.5, 1.5)
				elif u < 0.84 and not rio: tp = "coral"; e *= 1.1
				elif u > 0.982: tp = "tronco"
			elif u < 0.12: tp = "pedra"; e *= 1.8
			if tp == "": continue
			var c := tp + str(r.randi() % 4); if not D.has(c): D[c] = []
			D[c].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * e), p))
	for c in D:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = _malha(c); mm.instance_count = D[c].size(); for i in D[c].size(): mm.set_instance_transform(i, D[c][i])
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visibility_range_end = 210.0; add_child(n); nos[k].append(n)

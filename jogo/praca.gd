class_name Praca
## O marco zero em seis tempos: largo de terra, praça de pedra, jardim, praça iluminada, praça moderna e contemporânea.
## O marco nunca sai do centro: começa de madeira, vira pedra e atravessa todas as épocas.
const PEDRA := Color("#d8cfc0")
static func marco() -> Mesh: # o marco sozinho, para seguir o mouse antes da fundação
	var m := Malha.new(); m.T = Transform3D(Basis().scaled(Vector3.ONE * 1.7), Vector3.ZERO); _terra(m, Vector3.ZERO, 2.1, 0.55); m.caixa("tabua", Vector3(0, 0.3, 0), Vector3(0.34, 2.5, 0.34), Color(2.0, 1.7, 1.35)); m.caixa("tabua", Vector3(0, 2.8, 0), Vector3(0.46, 0.2, 0.46), Color(1.8, 1.5, 1.2)); m.caixa("tabua", Vector3(0, 1.72, 0.2), Vector3(0.95, 0.42, 0.06), Color(2.4, 2.0, 1.55))
	for k in 8: _pedra(m, Vector3(cos(TAU * k / 8) * 1.55, 0.05, sin(TAU * k / 8) * 1.55), 0.27, k)
	return m.pronta(Materiais.de)
static func faz(nv: int, c: Vector3, arv: Array) -> Node3D:
	var no := Node3D.new(); var m := Malha.new(); var y := c.y; no.set_meta("nv", nv); var P := func(x: float, z: float) -> Vector3: return Vector3(c.x + x, Mapa.sobre(c.x + x, c.z + z), c.z + z)
	var em := func(x: float, z: float, g := 0.0, h := 0.0) -> void: m.T = Transform3D(Basis(Vector3.UP, g), P.call(x, z) + Vector3(0, h, 0))
	if nv > 1: _piso(m, ["", "", "paralelo", "cais", "cais", "concreto", "granito"][mini(nv, 6)], c, 21.0, 0.045, [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color(1.12, 1.11, 1.08), Color(1.0, 1.0, 0.98), Color(1.2, 1.18, 1.15)][mini(nv, 6)]) # calçada até a rua, sem beirada de grama
	match nv:
		1:
			_chao(m, "borda", c, 17.0, 0.05); m.T = Transform3D(Basis(), c); var r := RandomNumberGenerator.new(); r.seed = 7
			_terra(m, Vector3.ZERO, 2.1, 0.55)
			for k in 11: var a := TAU * k / 11 + r.randf() * 0.3; _pedra(m, Vector3(cos(a) * 1.55, 0.05, sin(a) * 1.55), r.randf_range(0.2, 0.34), k)
			m.caixa("tabua", Vector3(0, 0.3, 0), Vector3(0.34, 2.5, 0.34), Color(2.0, 1.7, 1.35)); m.caixa("tabua", Vector3(0, 2.8, 0), Vector3(0.46, 0.12, 0.46), Color(1.8, 1.5, 1.2)); m.quad("tabua", Vector3(-0.23, 2.92, 0.23), Vector3(0.23, 2.92, 0.23), Vector3(0, 3.14, 0), Vector3(0, 3.14, 0), Color(1.8, 1.5, 1.2)); for g in 3: var t0 := m.T; m.T = m.T * Transform3D(Basis(Vector3.UP, PI / 2 * (g + 1)), Vector3.ZERO); m.quad("tabua", Vector3(-0.23, 2.92, 0.23), Vector3(0.23, 2.92, 0.23), Vector3(0, 3.14, 0), Vector3(0, 3.14, 0), Color(1.8, 1.5, 1.2)); m.T = t0
			m.caixa("tabua", Vector3(0, 1.72, 0.2), Vector3(0.95, 0.42, 0.06), Color(2.4, 2.0, 1.55))
			for q in [[-6.5, 3.0, 0.4], [6.0, -4.0, 1.9]]: em.call(q[0], q[1], q[2]); m.tubo("casca", [Vector3(-1.3, 0.24, 0), Vector3(1.3, 0.26, 0)], [0.24, 0.21], 9, [Color(0.7, 0.55, 0.42), Color(0.7, 0.55, 0.42)]) # troncos para sentar
			em.call(5.4, 5.8, 0.7); for x in [-1.6, 1.6]: m.barra("tabua", Vector3(x, 0, 0), Vector3(x, 1.15, 0), 0.14, Color(1.9, 1.6, 1.3))
			m.barra("tabua", Vector3(-1.9, 0.98, 0), Vector3(1.9, 1.0, 0), 0.11, Color(1.9, 1.6, 1.3)) # amarra dos cavalos
		2:
			_piso(m, "paralelo", c, 15.2, 0.12, Color.WHITE); _meio_fio(m, c, 15.4); _marco(m, c, 0.12)
			for q in [[-9.0, -9.0], [9.0, 9.0]]: em.call(q[0], q[1]); _bebedouro(m)
			for g in 4: var a := g * PI / 2; var b := Basis(Vector3.UP, a); for x in [-5.0, 5.0]: var o := b * Vector3(x, 0, 11.6); em.call(o.x, o.z, a, 0.12); _banco(m, "cantaria")
			for q in [[-12.5, 12.5], [12.5, -12.5]]: em.call(q[0], q[1], 0.0, 0.1); Ruas.poste_antigo(m, Vector3.ZERO)
			_arv(no, arv, 2, P.call(-11.0, 10.0), 0.62, 1.0); _arv(no, arv, 1, P.call(11.0, -10.0), 0.55, 2.0)
		3:
			_piso(m, "cais", c, 15.6, 0.12, Color.WHITE); _meio_fio(m, c, 15.8); _marco(m, c, 0.12)
			for s in 4: var b := Basis(Vector3.UP, s * PI / 2); _canteiro(m, c, b, 4.0, 13.2, s); var o := b * Vector3(8.6, 0, 8.6); _arv(no, arv, [2, 0, 3, 4][s], P.call(o.x, o.z) + Vector3(0, 0.2, 0), 0.74, s * 1.3); for q in [[5.6, 11.8], [11.8, 5.6]]: var o2 := b * Vector3(q[0], 0, q[1]); _arv(no, arv, [3, 2, 5, 3][s], P.call(o2.x, o2.z) + Vector3(0, 0.2, 0), 0.42, s + q[0])
			em.call(0.0, -10.4, 0.0, 0.12); _coreto(m)
			for s in 4: var b := Basis(Vector3.UP, s * PI / 2); for x in [-3.2, 3.2]: var o := b * Vector3(x, 0, 6.8 if s != 2 else 5.4); em.call(o.x, o.z, s * PI / 2 + (PI / 2 if x < 0 else -PI / 2), 0.12); _banco(m, "ferro")
			for s in 4: var o := Basis(Vector3.UP, s * PI / 2) * Vector3(14.2, 0, 3.2); em.call(o.x, o.z, 0.0, 0.12); Ruas.poste_antigo(m, Vector3.ZERO)
		4:
			_ondas(m, c, 15.6); _meio_fio(m, c, 15.8); _fonte(m, c, no); _marco(m, c, 0.5)
			for s in 4: var b := Basis(Vector3.UP, s * PI / 2); _canteiro(m, c, b, 6.4, 13.4, s + 4); for q in [[7.4, 12.4], [12.4, 7.4]]: var o := b * Vector3(q[0], 0, q[1]); _arv(no, arv, 6 + s % 2, P.call(o.x, o.z) + Vector3(0, 0.2, 0), 0.86, s + q[0])
			for s in 8: var a := s * TAU / 8 + PI / 8; em.call(cos(a) * 14.0, sin(a) * 14.0, -a, 0.12); _luminaria(m)
			for s in 4: var o := Basis(Vector3.UP, s * PI / 2) * Vector3(0, 0, 9.0); for x in [-2.6, 2.6]: var o2 := Basis(Vector3.UP, s * PI / 2) * Vector3(x, 0, 11.4); em.call(o2.x, o2.z, s * PI / 2 + (PI / 2 if x < 0 else -PI / 2), 0.12); _banco(m, "ferro")
		5:
			_piso(m, "concreto", c, 16.2, 0.12, Color(1.12, 1.12, 1.1)); _meio_fio(m, c, 16.4); _marco(m, c, 0.12)
			em.call(-8.6, 6.4, 0.0, 0.0); _lamina(m, 9.6, 12.0); em.call(8.2, -8.6, 0.0, 0.12); _marquise(m)
			for q in [[8.4, 5.0], [8.4, 11.4]]: em.call(q[0], q[1], 0.0, 0.12); m.caixa("concreto", Vector3.ZERO, Vector3(9.0, 0.5, 4.2), Color(1.2, 1.2, 1.18), "fdet"); m.caixa("grama", Vector3(0, 0.02, 0), Vector3(8.6, 0.46, 3.8), Color(0.85, 0.95, 0.75), "c"); _arv(no, arv, 4, P.call(q[0] - 2.4, q[1]) + Vector3(0, 0.55, 0), 0.6, q[1]); _arv(no, arv, 7, P.call(q[0] + 2.2, q[1]) + Vector3(0, 0.55, 0), 0.75, q[1] + 1)
			for q in [[-3.0, -5.0], [-3.0, -9.0], [-3.0, -13.0]]: em.call(q[0], q[1], 0.0, 0.12); m.caixa("concreto", Vector3(0, 0.36, 0), Vector3(3.2, 0.14, 0.6), Color(1.25, 1.25, 1.22)); m.caixa("concreto", Vector3(0, 0, 0), Vector3(1.4, 0.36, 0.4), Color(0.9, 0.9, 0.9))
			em.call(-10.5, -9.0, 0.5, 0.12); _escultura(m)
			for q in [[-15, -15], [15, 15], [-15, 15], [15, -15]]: em.call(q[0], q[1], 0.0, 0.1); Ruas.poste_novo(m, Vector3.ZERO, Vector3(-signf(q[0]) * 0.7, 0, -signf(q[1]) * 0.7))
		_:
			_piso(m, "granito", c, 16.2, 0.12, Color(1.35, 1.32, 1.28)); _meio_fio(m, c, 16.4); _marco(m, c, 0.12)
			for k in 5: var z := -13.2 + k * 6.6; if k != 2: em.call(-9.6, z, 0.0, 0.10); m.caixa("grama", Vector3.ZERO, Vector3(10.4, 0.16, 3.0), Color(0.85, 0.95, 0.75), "fdetc"); _moitas(m, 9.6, 2.4, k); _arv(no, arv, [2, 4, 0, 5, 3][k], P.call(-11.8, z) + Vector3(0, 0.2, 0), 0.72, k); _arv(no, arv, [5, 3, 0, 2, 4][k], P.call(-6.8, z) + Vector3(0, 0.2, 0), 0.6, k + 2.0); em.call(-9.6, z + 2.2, 0.0, 0.12); m.caixa("madeira", Vector3(0, 0.34, 0), Vector3(6.4, 0.12, 0.7), Color(1.3, 1.1, 0.9)); for x in [-2.6, 0.0, 2.6]: m.caixa("concreto", Vector3(x, 0, 0), Vector3(0.3, 0.34, 0.6), Color(0.9, 0.9, 0.9))
			for x in 4: for z in 3: em.call(5.6 + x * 2.3, 6.0 + z * 2.6, 0.0, 0.13); m.torno("aluminio", Vector3.ZERO, [Vector2(0.18, 0), Vector2(0.16, 0.02), Vector2(0, 0.02)], 10, Color("#8a9094")); _jato(no, P.call(5.6 + x * 2.3, 6.0 + z * 2.6) + Vector3(0, 0.15, 0), 1.5, 8)
			for x in 3: em.call(5.0 + x * 4.6, -9.4, 0.0, 0.12); _arvore_solar(m)
			em.call(4.5, 1.2, 0.0, 0.0); em.call(13.6, 1.5, PI / 2, 0.12); for k in 5: m.torno("aluminio", Vector3(-1.6 + k * 0.8, 0, 0), [Vector2(0.03, 0), Vector2(0.03, 0.8)], 6, Color("#b9bec2")); m.barra("aluminio", Vector3(-1.6 + k * 0.8, 0.8, -0.35), Vector3(-1.6 + k * 0.8, 0.8, 0.35), 0.06, Color("#b9bec2")); m.barra("aluminio", Vector3(-1.6 + k * 0.8, 0, 0.35), Vector3(-1.6 + k * 0.8, 0.8, 0.35), 0.06, Color("#b9bec2"))
	m.T = Transform3D.IDENTITY; var mi := MeshInstance3D.new(); mi.mesh = m.pronta(Materiais.de); no.add_child(mi); return no

# ---------------------------------------------------------------- pisos
static func _chao(m: Malha, mat: String, c: Vector3, R: float, dy: float) -> void: # mancha redonda que some na grama
	var s := m._s(mat); var k0 := s.v.size(); var A := 32; var F := [0.0, 0.35, 0.62, 0.85, 1.0]
	for q in F: for i in A: var a := TAU * i / A; var r: float = R * q * (1.0 + 0.07 * sin(a * 3.0 + 1.0) + 0.05 * sin(a * 5.0)); var x := c.x + cos(a) * r; var z := c.z + sin(a) * r; s.v.append(Vector3(x, Mapa.sobre(x, z) + dy, z)); s.n.append(Vector3.UP); s.c.append(Color(1, 1, 1, [1.0, 1.0, 0.95, 0.6, 0.0][F.find(q)])); s.t.append_array([1.0, 0.0, 0.0, 1.0]); s.uv.append(Vector2(x, z))
	for j in F.size() - 1: for i in A: var a := k0 + j * A + i; var b := k0 + j * A + (i + 1) % A; s.i.append_array([a, a + A, b + A, a, b + A, b])
static func _piso(m: Malha, mat: String, c: Vector3, e: float, dy: float, cor: Color) -> void: # quadrado de cantos redondos
	m.T = Transform3D.IDENTITY; var o := Vector2(c.x, c.z); var R := _canto(e); var n := int(e * 2 / 2.4); var w := e * 2 / n; var faixas := []
	for k in n: # perto dos cantos, faixas mais finas para a curva sair lisa
		var z0 := -e + w * k; var p := 5 if absf(z0 + w / 2) > e - R - w / 2 else 1
		for q in p: faixas.append([z0 + w * (q + 0.5) / p, w / p])
	for f in faixas: var t := maxf(0.0, absf(f[0]) - (e - R)); var x := e - R + sqrt(maxf(0.0, R * R - t * t)); var z := Vector2(0, f[0]); Cidade.faixa(m, mat, o + z - Vector2(x, 0), o + z + Vector2(x, 0), f[1] + 0.01, dy, cor)
static func _canto(e: float) -> float: return clampf(e - 11.0, 4.0, 8.0) # calçada maior, canto mais aberto
static func _meio_fio(m: Malha, c: Vector3, e: float) -> void:
	m.T = Transform3D.IDENTITY; var R := _canto(e); var P := []
	for g in 4:
		var b := Basis(Vector3.UP, g * PI / 2)
		for k in 11: P.append(c + b * Vector3(-(e - R) + 2 * (e - R) * k / 10.0, 0, e))
		for k in range(1, 8): var a := PI / 2 * k / 8.0; P.append(c + b * Vector3(e - R + sin(a) * R, 0, e - R + cos(a) * R))
	for k in P.size() + 1: var q: Vector3 = P[k % P.size()]; q.y = Mapa.sobre(q.x, q.z) + 0.02; P[k % P.size()] = q; if k: m.barra("cantaria", P[k - 1], q, 0.34, PEDRA, 0.32)
static func _ondas(m: Malha, c: Vector3, e: float) -> void: # calçada de pedra clara com faixas escuras em onda
	_piso(m, "cais", c, e, 0.12, Color(1.25, 1.24, 1.2)); var s := m._s("cais"); var N := 44
	for f in 7:
		var z0 := -e + 2.2 + f * 4.45; var k0 := s.v.size()
		for i in N + 1: var x := -e + 0.4 + (2 * e - 0.8) * i / N; var o := sin(x * 1.05) * 0.85; for d in [-0.55, 0.55]: var X: float = c.x + x; var Z: float = c.z + z0 + o + d; s.v.append(Vector3(X, Mapa.sobre(X, Z) + 0.135, Z)); s.n.append(Vector3.UP); s.c.append(Color(0.05, 0.05, 0.055)); s.t.append_array([1.0, 0.0, 0.0, 1.0]); s.uv.append(Vector2(X, Z))
		for i in N: var a := k0 + i * 2; s.i.append_array([a, a + 3, a + 1, a, a + 2, a + 3])
static func _canteiro(m: Malha, c: Vector3, b: Basis, a: float, z: float, s: int) -> void: # quarto de praça: gramado com borda, moitas aparadas e flores
	var o := c + b * Vector3((a + z) / 2, 0, (a + z) / 2); o.y = Mapa.sobre(o.x, o.z); m.T = Transform3D(b, o); var l := z - a; m.caixa("cantaria", Vector3(0, -0.4, 0), Vector3(l, 0.68, l), PEDRA, "fdetc"); m.caixa("grama", Vector3(0, 0.0, 0), Vector3(l - 0.4, 0.32, l - 0.4), Color(0.85, 0.95, 0.75), "c"); _moitas(m, l - 0.9, l - 0.9, s, true)
static func _moitas(m: Malha, w: float, p: float, sem: int, contorno := false) -> void:
	var s := m._s("planta"); var r := RandomNumberGenerator.new(); r.seed = sem * 17 + 3; var FL := ["#d8483a", "#e8b83a", "#e87aa0", "#f2f0e6", "#8a5ab8"]; var P := []
	if contorno:
		for k in 4: var b := Basis(Vector3.UP, k * PI / 2); for i in int(w / 0.62): P.append(b * Vector3(-w / 2 + 0.31 + i * 0.62, 0.32, w / 2))
	else:
		for i in int(w * 1.7): P.append(Vector3(r.randf_range(-w / 2, w / 2), 0.16, r.randf_range(-p / 2, p / 2)))
	for q in P: _bola(m, s, q + Vector3(0, 0.16, 0), Vector3(0.37, 0.3, 0.37) * r.randf_range(0.85, 1.15), Color("#3f6a2c").lerp(Color("#5d8a38"), r.randf()).srgb_to_linear(), r)
	for i in 26: var a := r.randf() * TAU; var ra := sqrt(r.randf()) * 1.4; _bola(m, s, Vector3(cos(a) * ra + w * 0.2, 0.42, sin(a) * ra + p * 0.1), Vector3.ONE * 0.09, Color(FL[(sem + i % 2) % 5]).srgb_to_linear(), r, 2, 5)
static func _bola(m: Malha, s: Malha.Sup, o: Vector3, t: Vector3, c: Color, r: RandomNumberGenerator, la := 4, lo := 8) -> void: # moita, na posição corrente
	var k := s.v.size(); Lavouras.bola(s, o, t, c, r.randf(), la, lo, 0.05, r.randi() % 99); for i in range(k, s.v.size()): s.v[i] = m.T * s.v[i]; s.n[i] = m.T.basis * s.n[i]; s.uv[i] = Vector2(s.uv[i].x, 0.15)

# ---------------------------------------------------------------- peças
static func _arv(no: Node3D, arv: Array, v: int, p: Vector3, e: float, g: float) -> void:
	for q in [[0, 0.0, 190.0], [1, 190.0, 0.0]]: var t := MeshInstance3D.new(); t.mesh = arv[v % arv.size()][q[0]]; t.visibility_range_begin = q[1]; t.visibility_range_end = q[2]; t.position = p - Vector3(0, 0.05, 0); t.scale = Vector3.ONE * e; t.rotation.y = g; no.add_child(t)
static func _pedra(m: Malha, o: Vector3, t: float, s: int) -> void: m.torno("rocha", o, [Vector2(t * 0.8, -0.2), Vector2(t, t * 0.35), Vector2(t * 0.62, t * 0.85), Vector2(0, t)], 5 + s % 3, Color(2.0, 1.95, 1.9))
static func _terra(m: Malha, o: Vector3, R: float, h: float) -> void: m.torno("terra", o, [Vector2(R, -0.15), Vector2(R * 0.82, h * 0.32), Vector2(R * 0.5, h * 0.78), Vector2(R * 0.22, h), Vector2(0, h)], 20, Color(1.0, 0.92, 0.84))
static func _marco(m: Malha, c: Vector3, dy: float) -> void: # o marco de pedra
	m.T = Transform3D(Basis(Vector3.UP, PI / 4), c + Vector3(0, dy, 0)); m.torno("cantaria", Vector3.ZERO, [Vector2(1.9, -0.4), Vector2(1.9, 0.2), Vector2(1.5, 0.2), Vector2(1.5, 0.4), Vector2(1.05, 0.4), Vector2(1.05, 0.62), Vector2(0.86, 0.68), Vector2(0.8, 1.5), Vector2(0.92, 1.56), Vector2(0.92, 1.7), Vector2(0.5, 1.8), Vector2(0.34, 4.5), Vector2(0, 5.0)], 4, Color("#e8dfd0")); m.T = Transform3D(Basis(), c + Vector3(0, dy, 0)); m.caixa("ferro", Vector3(0, 0.88, 0.585), Vector3(0.62, 0.4, 0.04), Color("#8a6a34"))
static func _banco(m: Malha, t: String) -> void: # assento para +z
	if t == "cantaria":
		m.caixa("cantaria", Vector3(0, 0.36, 0), Vector3(1.9, 0.13, 0.5), PEDRA)
		for x in [-0.7, 0.7]: m.caixa("cantaria", Vector3(x, 0, 0), Vector3(0.26, 0.36, 0.42), PEDRA, "fdet")
	else:
		for k in 4: m.barra("tabua_pintada", Vector3(-0.85, 0.44, -0.16 + k * 0.13), Vector3(0.85, 0.44, -0.16 + k * 0.13), 0.035, Color("#6a8a62"), 0.1); m.barra("tabua_pintada", Vector3(-0.85, 0.56 + k * 0.12, -0.24 - k * 0.03), Vector3(0.85, 0.56 + k * 0.12, -0.24 - k * 0.03), 0.09, Color("#6a8a62"), 0.035)
		for x in [-0.78, 0.78]: m.barra("ferro", Vector3(x, 0, 0.24), Vector3(x, 0.42, 0.2), 0.05, Color("#1c1e1c")); m.barra("ferro", Vector3(x, 0, -0.3), Vector3(x, 0.44, -0.18), 0.05, Color("#1c1e1c")); m.barra("ferro", Vector3(x, 0.42, -0.2), Vector3(x, 0.98, -0.36), 0.05, Color("#1c1e1c")); m.barra("ferro", Vector3(x, 0.62, -0.26), Vector3(x, 0.62, 0.22), 0.045, Color("#1c1e1c"))
static func _bebedouro(m: Malha) -> void: # chafariz de parede, com tanque
	m.caixa("cal", Vector3(0, 0, 0), Vector3(3.2, 2.5, 0.7), Color("#efe8d8"), "fdet"); m.caixa("cantaria", Vector3(0, 2.5, 0), Vector3(3.5, 0.2, 0.95), PEDRA); for x in [-1.62, 1.62]: m.caixa("cantaria", Vector3(x, 0, 0), Vector3(0.34, 2.5, 0.8), PEDRA, "fdet")
	m.tri("cal", Vector3(-1.5, 2.7, 0.3), Vector3(1.5, 2.7, 0.3), Vector3(0, 3.5, 0.3), Vector3.BACK, Color("#efe8d8")); m.tri("cal", Vector3(-1.5, 2.7, -0.3), Vector3(1.5, 2.7, -0.3), Vector3(0, 3.5, -0.3), Vector3.FORWARD, Color("#efe8d8")); for s in [-1, 1]: m.barra("cantaria", Vector3(s * 1.65, 2.72, 0), Vector3(0, 3.58, 0), 0.72, PEDRA, 0.16)
	for s in [1, -1]: m.caixa("cantaria", Vector3(0, 0, s * 0.95), Vector3(2.7, 0.62, 1.2), PEDRA, "fdet"); m.caixa("espelho", Vector3(0, 0.5, s * 0.95), Vector3(2.4, 0.03, 0.9), Color.WHITE, "c"); m.caixa("cantaria", Vector3(0, 0.6, s * 1.47), Vector3(2.7, 0.06, 0.18), PEDRA); m.caixa("cantaria", Vector3(0, 0.6, s * 0.43), Vector3(2.7, 0.06, 0.14), PEDRA); for x in [-1.27, 1.27]: m.caixa("cantaria", Vector3(x, 0.6, s * 0.95), Vector3(0.17, 0.06, 1.2), PEDRA)
static func _coreto(m: Malha) -> void: # oito colunas finas e telhado em bico
	var R := 2.9; m.torno("cantaria", Vector3.ZERO, [Vector2(R + 0.3, 0), Vector2(R + 0.3, 0.85), Vector2(0, 0.85)], 8, PEDRA)
	for k in 8:
		var a := TAU * k / 8; var b := TAU * (k + 1) / 8; var p := Vector3(cos(a), 0, -sin(a)) * R; var q := Vector3(cos(b), 0, -sin(b)) * R; m.torno("ferro", p + Vector3(0, 0.85, 0), [Vector2(0.12, 0), Vector2(0.07, 0.2), Vector2(0.06, 2.6), Vector2(0.14, 2.85)], 8, Color("#f0ede2")); m.barra("ferro", p + Vector3(0, 3.68, 0), q + Vector3(0, 3.68, 0), 0.14, Color("#f0ede2"), 0.24)
		if k != 6: m.barra("ferro", p + Vector3(0, 1.7, 0), q + Vector3(0, 1.7, 0), 0.07, Color("#2f6a4a")); for i in range(1, 7): var o := p.lerp(q, i / 7.0); m.barra("ferro", o + Vector3(0, 0.85, 0), o + Vector3(0, 1.7, 0), 0.03, Color("#2f6a4a"))
	m.torno("ferro", Vector3(0, 3.78, 0), [Vector2(R + 0.55, 0), Vector2(R + 0.55, 0.08), Vector2(R * 0.55, 0.85), Vector2(0.55, 1.5), Vector2(0.5, 1.75), Vector2(0.6, 1.8), Vector2(0, 2.7)], 8, Color("#5a7f6a")); for i in 3: m.caixa("cantaria", Vector3(0, 0, R + 0.5 + i * 0.32), Vector3(1.8, 0.64 - i * 0.21, 0.34), PEDRA, "fdetc")
static func _fonte(m: Malha, c: Vector3, no: Node3D) -> void:
	m.T = Transform3D(Basis(), c + Vector3(0, 0.1, 0)); m.torno("cantaria", Vector3.ZERO, [Vector2(5.3, -0.3), Vector2(5.3, 0.55), Vector2(5.45, 0.6), Vector2(5.45, 0.72), Vector2(4.95, 0.72), Vector2(4.95, 0.2)], 40, Color("#e4dccd")); m.torno("espelho", Vector3(0, 0.52, 0), [Vector2(4.96, 0), Vector2(0, 0.001)], 40); m.torno("cantaria", Vector3(0, 0, 0), [Vector2(2.2, 0), Vector2(2.2, 0.6), Vector2(0, 0.6)], 24, PEDRA)
	for k in 8: var a := TAU * k / 8; _jato(no, c + Vector3(cos(a) * 3.6, 0.62, sin(a) * 3.6), 1.7, 16, Vector3(-cos(a) * 0.55, 0, -sin(a) * 0.55))
static func _jato(no: Node3D, p: Vector3, h: float, n: int, lado := Vector3.ZERO) -> void:
	var g := CPUParticles3D.new(); g.amount = n * 2; g.lifetime = 2.0 * sqrt(2.0 * h / 9.8); g.preprocess = 2.0; g.direction = (Vector3.UP + lado).normalized(); g.spread = 2.5; var v := sqrt(2.0 * 9.8 * h) * (Vector3.UP + lado).length(); g.initial_velocity_min = v * 0.96; g.initial_velocity_max = v; g.gravity = Vector3(0, -9.8, 0); g.visibility_range_end = 150.0; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var q := SphereMesh.new(); q.radius = 0.05; q.height = 0.16; q.radial_segments = 5; q.rings = 2; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.86, 0.93, 0.97, 0.8); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.roughness = 0.1; q.material = mt; g.mesh = q; g.position = p; no.add_child(g)
static func _luminaria(m: Malha) -> void: # poste de ferro com três globos
	var c := Color("#1f3328"); m.torno("ferro", Vector3.ZERO, [Vector2(0.24, 0), Vector2(0.2, 0.5), Vector2(0.09, 0.62), Vector2(0.06, 3.5), Vector2(0.1, 3.6), Vector2(0, 3.6)], 10, c); m.barra("ferro", Vector3(0, 3.35, -0.6), Vector3(0, 3.35, 0.6), 0.06, c)
	for o in [Vector3(0, 3.6, 0), Vector3(0, 3.36, -0.6), Vector3(0, 3.36, 0.6)]: m.torno("luz", o, [Vector2(0.06, 0), Vector2(0.17, 0.12), Vector2(0.18, 0.24), Vector2(0.1, 0.38), Vector2(0, 0.4)], 12)
static func _lamina(m: Malha, w: float, p: float) -> void: # espelho d'água
	m.caixa("concreto", Vector3(0, -0.3, 0), Vector3(w, 0.62, p), Color(1.25, 1.25, 1.22), "fdetc"); m.caixa("espelho", Vector3(0, 0.0, 0), Vector3(w - 0.7, 0.335, p - 0.7), Color.WHITE, "c"); for k in 4: m.caixa("concreto", Vector3(w * 0.12, 0.3, -p * 0.36 + k * 1.5), Vector3(1.1, 0.16, 1.1), Color(1.3, 1.3, 1.28))
static func _marquise(m: Malha) -> void: # laje solta em curva, sobre colunas finas
	var N := 20; var A := []; for i in N + 1: var t := float(i) / N; var x := -6.4 + 12.8 * t; A.append([Vector3(x, 3.1, -3.0 + sin(t * 5.0) * 1.1), Vector3(x, 3.1, 2.6 + sin(t * 5.0 + 0.9) * 1.3)])
	var h := Vector3(0, 0.26, 0); var c := Color("#f4f3ee")
	for i in N: var a: Array = A[i]; var b: Array = A[i + 1]; m.quad("cal", a[1] + h, b[1] + h, b[0] + h, a[0] + h, c); m.quad("cal", a[0], b[0], b[1], a[1], c); m.quad("cal", a[1], b[1], b[1] + h, a[1] + h, c); m.quad("cal", b[0], a[0], a[0] + h, b[0] + h, c)
	m.quad("cal", A[0][0], A[0][1], A[0][1] + h, A[0][0] + h, c); m.quad("cal", A[N][1], A[N][0], A[N][0] + h, A[N][1] + h, c); for i in [2, 7, 12, 17]: for z in 2: var o: Vector3 = A[i][z]; m.torno("cal", Vector3(o.x, 0, o.z + (0.9 if z == 0 else -0.9)), [Vector2(0.13, 0), Vector2(0.13, 3.1)], 12, c)
static func _escultura(m: Malha) -> void: # forma livre, de criação própria
	m.caixa("concreto", Vector3.ZERO, Vector3(2.4, 0.5, 2.4), Color(1.2, 1.2, 1.18)); var P := []; var R := []; var C := []; for i in 25: var t := float(i) / 24; var a := t * TAU * 1.25; P.append(Vector3(cos(a) * (1.3 - t * 0.7), 0.4 + t * 4.4, sin(a) * (1.1 - t * 0.5))); R.append(0.26 - t * 0.17); C.append(Color("#c8452e").srgb_to_linear())
	m.tubo("ferro", P, R, 12, C)
static func _arvore_solar(m: Malha) -> void:
	m.torno("aluminio", Vector3.ZERO, [Vector2(0.24, 0), Vector2(0.12, 0.5), Vector2(0.1, 4.0)], 10, Color("#e4e6e6")); for k in 5: var a := TAU * k / 5; var o := Vector3(cos(a) * 1.25, 4.3 + 0.15 * (k % 2), sin(a) * 1.25); m.barra("aluminio", Vector3(0, 3.7, 0), o, 0.08, Color("#e4e6e6")); var t0 := m.T; m.T = m.T * Transform3D(Basis(Vector3.UP, -a) * Basis(Vector3.BACK, 0.22), o); m.torno("aluminio", Vector3.ZERO, [Vector2(0.95, 0), Vector2(0.98, 0.04), Vector2(0.95, 0.07)], 6, Color("#d0d4d6")); m.torno("vidro_carro", Vector3(0, 0.07, 0), [Vector2(0.93, 0), Vector2(0, 0.01)], 6); m.T = t0

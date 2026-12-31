class_name Avenida
## O meio da avenida, entre as duas pistas: canteiro com árvores, trilhos de bonde ou faixa de ônibus. Cada chamada desenha uma quadra (12 m).
## As árvores ficam em cidade.gd (_mata), junto das outras.
const MEIA := 2.45 ## metade da largura do canteiro
const TRILHO := 1.55 ## do meio da avenida ao meio de cada faixa do corredor
static func canteiro(m: Malha, q: Dictionary) -> void:
	var u: Vector2 = q.u; var s := Vector2(-u.y, u.x); var c: Vector2 = q.m
	var p := func(a: float, b: float, y: float) -> Vector3: var v: Vector2 = c + u * a + s * b; return Vector3(v.x, Mapa.sobre(v.x, v.y) + y, v.y)
	if q.c: _corredor(m, q, p); return
	if q.ab: return # aqui se cruza
	var a0 := -6.0 if q["f-1"] else -4.6; var a1 := 6.0 if q["f1"] else 4.6 # ponta redonda onde o canteiro acaba
	var P := []; var n0 := 0 if q["f-1"] else 6; var n1 := 0 if q["f1"] else 6
	P.append([a0, -MEIA]); P.append([a1, -MEIA]); for k in range(1, n1): var g := -PI / 2 + PI * k / n1; P.append([a1 + cos(g) * 1.4, sin(g) * MEIA])
	P.append([a1, MEIA]); P.append([a0, MEIA]); for k in range(1, n0): var g := PI / 2 + PI * k / n0; P.append([a0 + cos(g) * 1.4, sin(g) * MEIA])
	# meio-fio em volta, menos onde emenda no vizinho
	for k in P.size():
		var a: Array = P[k]; var b: Array = P[(k + 1) % P.size()]
		if absf(a[0] - b[0]) < 0.01 and absf(a[0]) > 5.9: continue
		var L := maxi(1, int(absf(a[0] - b[0]) / 3.0)); for i in L: m.barra("cantaria", p.call(lerpf(a[0], b[0], float(i) / L), lerpf(a[1], b[1], float(i) / L), 0.13), p.call(lerpf(a[0], b[0], float(i + 1) / L), lerpf(a[1], b[1], float(i + 1) / L), 0.13), 0.26, Color(0.92, 0.9, 0.86), 0.34)
	var n := 5; for i in n: # grama levemente abaulada
		var x0 := lerpf(a0, a1, float(i) / n); var x1 := lerpf(a0, a1, float(i + 1) / n)
		for l in [-1.0, 1.0]:
			var Q := [p.call(x0, 0.0, 0.34), p.call(x1, 0.0, 0.34), p.call(x1, MEIA * l, 0.25), p.call(x0, MEIA * l, 0.25)]
			_chao(m, "grama", Q, Color(0.86, 0.95, 0.76))
	for e in [[n0, a0, -1.0], [n1, a1, 1.0]]: # a ponta redonda também tem grama
		if e[0]: for k in int(e[0]): var g: float = -PI / 2 + PI * k / e[0]; var h: float = -PI / 2 + PI * (k + 1) / e[0]; m.tri("grama", p.call(e[1], 0.0, 0.33), p.call(e[1] + cos(g) * 1.4 * e[2], sin(g) * MEIA, 0.25), p.call(e[1] + cos(h) * 1.4 * e[2], sin(h) * MEIA, 0.25), Vector3.UP, Color(0.86, 0.95, 0.76))
	var r := RandomNumberGenerator.new(); r.seed = int(q.x) * 7 + 1; var cor: Color = [Color("#d8b23a"), Color("#c2452e"), Color("#e6e0d6"), Color("#b04a86")][int(q.x) / 256 % 4]
	for i in 9: # touceiras de flor
		var a := r.randf_range(a0 + 0.6, a1 - 0.6); if absf(a) < 0.9: continue
		var o: Vector3 = p.call(a, r.randf_range(-1.4, 1.4), 0.27); m.torno("planta" if false else "cal", o, [Vector2(0.24, 0), Vector2(0.30, 0.12), Vector2(0.18, 0.26), Vector2(0, 0.3)], 7, Color("#4d7a34") if i % 3 == 0 else cor.darkened(r.randf() * 0.2))
static func _chao(m: Malha, mat: String, Q: Array, c: Color) -> void: m.tri(mat, Q[0], Q[1], Q[2], Vector3.UP, c); m.tri(mat, Q[0], Q[2], Q[3], Vector3.UP, c)
static func _tira(m: Malha, mat: String, p: Callable, a0: float, a1: float, b0: float, b1: float, y: float, c: Color) -> void:
	for i in 4: var x0 := lerpf(a0, a1, i / 4.0); var x1 := lerpf(a0, a1, (i + 1) / 4.0); _chao(m, mat, [p.call(x0, b1, y), p.call(x1, b1, y), p.call(x1, b0, y), p.call(x0, b0, y)], c)
static func _corredor(m: Malha, q: Dictionary, p: Callable) -> void:
	if q.has("passa"): # trilhos rentes ao asfalto, ou faixa pintada, até o outro lado do cruzamento
		for k in q.passa: var x0: float = 6.0 + 12.0 * k; for f in [-TRILHO, TRILHO]:
			if q.c == 2: _tira(m, "concreto", p, x0, x0 + 12.0, f - 1.2, f + 1.2, 0.142, Color(0.9, 0.62, 0.52)); continue
			for t in [-0.5, 0.5]: for i in 4: m.barra("ferro", p.call(x0 + i * 3.0, f + t, 0.135), p.call(x0 + i * 3.0 + 3.0, f + t, 0.135), 0.09, Color("#8f9498"), 0.04)
			m.barra("ferro", p.call(x0, f, 5.7), p.call(x0 + 12.0, f, 5.7), 0.03, Color("#1c1f20"))
	var bonde: bool = q.c == 1; var a0 := -6.0; var a1 := 6.0; var ab: bool = q.ab; var W := MEIA + 0.35
	if bonde:
		if not ab: _tira(m, "grama", p, a0, a1, -W, W, 0.15, Color(0.84, 0.93, 0.74))
		else: _tira(m, "paralelo", p, a0, a1, -W, W, 0.135, Color.WHITE)
		for f in [-TRILHO, TRILHO]:
			if not ab: _tira(m, "paralelo", p, a0, a1, f - 0.85, f + 0.85, 0.165, Color(0.95, 0.94, 0.9))
			for t in [-0.5, 0.5]: for i in 4: m.barra("ferro", p.call(lerpf(a0, a1, i / 4.0), f + t, 0.17), p.call(lerpf(a0, a1, (i + 1) / 4.0), f + t, 0.17), 0.09, Color("#8f9498"), 0.05)
		if not ab: for l in [-W, W]: for i in 4: m.barra("cantaria", p.call(lerpf(a0, a1, i / 4.0), l, 0.12), p.call(lerpf(a0, a1, (i + 1) / 4.0), l, 0.12), 0.2, Color(0.9, 0.88, 0.84), 0.26)
		if q.par % 2 == 0: # poste central com braço dos dois lados
			var o: Vector3 = p.call(0.0, 0.0, 0.1); var F := Color("#23302c"); m.torno("ferro", o, [Vector2(0.2, 0), Vector2(0.2, 0.5), Vector2(0.1, 0.7), Vector2(0.07, 6.2), Vector2(0, 6.4)], 10, F); m.barra("ferro", p.call(0.0, -2.1, 5.9), p.call(0.0, 2.1, 5.9), 0.07, F); for l in [-1.0, 1.0]: m.barra("ferro", p.call(0.0, 0.0, 6.3), p.call(0.0, 1.9 * l, 5.95), 0.04, F); m.torno("luz", p.call(0.0, 2.1 * l, 5.55), [Vector2(0.05, 0), Vector2(0.17, 0.12), Vector2(0.05, 0.3)], 8, Color.WHITE)
		for f in [-TRILHO, TRILHO]: m.barra("ferro", p.call(a0, f, 5.7), p.call(a1, f, 5.7), 0.03, Color("#1c1f20"))
	else:
		_tira(m, "concreto", p, a0, a1, -W, W, 0.145, Color(0.95, 0.72, 0.62) if not ab else Color(0.9, 0.74, 0.66))
		if not ab: for l in [-W, W]: _tira(m, "cal", p, a0, a1, l - 0.08, l + 0.08, 0.16, Color(0.95, 0.95, 0.92)); for k in 8: m.torno("cal", p.call(-5.25 + k * 1.5, l, 0.15), [Vector2(0.14, 0), Vector2(0.09, 0.1), Vector2(0, 0.12)], 7, Color("#e2b52f"))
		if q.par % 2 == 0 and not ab and q.par != 4: var o: Vector3 = p.call(0.0, 0.0, 0.1); m.torno("ferro", o, [Vector2(0.12, 0), Vector2(0.07, 7.6), Vector2(0, 7.7)], 8, Color("#9aa0a2")); for l in [-1.0, 1.0]: m.barra("ferro", p.call(0.0, 0.0, 7.6), p.call(0.0, 1.9 * l, 7.9), 0.07, Color("#9aa0a2")); m.caixa("luz", p.call(0.0, 1.9 * l, 7.82), Vector3(0.5, 0.06, 0.5), Color.WHITE)
	if q.par == 4 and not ab: _parada(m, q, p, bonde)
static func _parada(m: Malha, q: Dictionary, p: Callable, bonde: bool) -> void: # plataforma estreita no meio, coberta
	var u: Vector2 = q.u; var B := Basis(Vector3.UP, atan2(-u.y, u.x)); var o: Vector3 = p.call(0.0, 0.0, 0.12); m.T = Transform3D(B, o); m.caixa("concreto", Vector3.ZERO, Vector3(9.6, 0.34, 0.92), Color(1.0, 0.98, 0.94)); for l in [-0.4, 0.4]: m.caixa("cal", Vector3(0, 0.345, l), Vector3(9.4, 0.02, 0.1), Color("#e2b52f"))
	if bonde:
		var v := Color("#27503f"); for x in [-3.6, -1.2, 1.2, 3.6]: m.caixa("ferro", Vector3(x, 0.34, 0), Vector3(0.12, 2.7, 0.12), v); for l in [-1.0, 1.0]: m.barra("ferro", Vector3(x, 2.4, 0), Vector3(x, 3.0, 0.8 * l), 0.06, v)
		for l in [-1.0, 1.0]: m.quad("zinco", Vector3(-4.6, 2.95, 1.0 * l) if l > 0 else Vector3(4.6, 2.95, -1.0), Vector3(4.6, 2.95, 1.0 * l) if l > 0 else Vector3(-4.6, 2.95, -1.0), Vector3(4.6 * l, 3.35, 0), Vector3(-4.6 * l, 3.35, 0), Color(0.62, 0.78, 0.68)); m.caixa("madeira", Vector3(2.4 * l, 0.72, 0), Vector3(1.6, 0.08, 0.4), Color(1.1, 0.95, 0.8))
	else:
		for x in [-4.4, -2.2, 0.0, 2.2, 4.4]: m.caixa("aluminio", Vector3(x, 0.34, 0), Vector3(0.1, 2.6, 0.8), Color("#b9bec2"))
		for l in [-0.41, 0.41]: for x in [-3.3, 1.1]: m.caixa("guarda", Vector3(x, 0.5, l), Vector3(2.1, 2.0, 0.03), Color.WHITE)
		m.caixa("aluminio", Vector3(0, 2.94, 0), Vector3(10.0, 0.16, 1.5), Color("#e8ebec")); m.caixa("cal", Vector3(0, 3.1, 0), Vector3(3.0, 0.42, 0.1), Color("#c2382c"))
	m.T = Transform3D.IDENTITY

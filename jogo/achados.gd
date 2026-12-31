class_name Achados
## O que as expedições encontram, com desenho que se reconhece de longe: gruta, pedra pintada e ninhal. Os outros ficam em vida.gd.
const POUSO := [Vector2(-4.2, -3.4), Vector2(3.6, -4.4), Vector2(0.4, 3.0)]
static func _chao(o: Vector3, x: float, z: float) -> Vector3: return Vector3(o.x + x, Mapa.altura(o.x + x, o.z + z), o.z + z)
static func gruta(m: Malha, o: Vector3, sem: int) -> void: # morrote de pedra com a boca escura voltada para a frente
	var r := RandomNumberGenerator.new(); r.seed = sem; var c := Color(0.92, 0.88, 0.82)
	for q in [[-3.9, -0.4, 2.3, 3.0], [3.9, -0.4, 2.3, 3.1], [-2.9, -3.2, 3.0, 4.2], [2.9, -3.2, 3.0, 4.0], [0.0, -4.6, 3.8, 5.2], [-5.4, -2.4, 1.9, 2.0], [5.5, -2.6, 2.0, 2.2], [0.0, -7.0, 3.2, 3.0], [-4.0, -6.0, 2.4, 2.4], [4.2, -6.2, 2.5, 2.2]]: Vida.pedra(m, "rocha", _chao(o, q[0], q[1]) + Vector3(0, q[3] * 0.25, 0), Vector3(q[2], q[3], q[2]), r.randi() % 999, c * r.randf_range(0.86, 1.05))
	for k in 5: var a := PI * (0.12 + 0.76 * k / 4.0); Vida.pedra(m, "rocha", o + Vector3(cos(a) * 3.0, 1.2 + sin(a) * 3.1, -0.5), Vector3(1.75, 1.5, 2.4), r.randi() % 999, c) # arco da boca
	var P := []; for k in 13: var a := PI * k / 12.0; P.append(o + Vector3(cos(a) * 2.45, -0.2 + sin(a) * 3.5, 0.75))
	for k in 12: m.tri("borracha", o + Vector3(0, -0.2, 0.75), P[k], P[k + 1], Vector3(0, 0, 1), Color(0.004, 0.004, 0.006))
	for k in 9: var x := -1.9 + k * 0.48; var al := r.randf_range(0.35, 1.1); var y := -0.2 + sqrt(maxf(0.0, 1.0 - pow(x / 2.45, 2))) * 3.5; m.tri("rocha", o + Vector3(x - 0.2, y + 0.1, 0.82), o + Vector3(x + 0.2, y + 0.1, 0.82), o + Vector3(x, y - al, 0.82), Vector3(0, 0, 1), c) # estalactites
	for k in 14: var a := r.randf() * TAU; var d := r.randf_range(3.2, 5.8); Vida.pedra(m, "cal" if k % 3 == 0 else "rocha", _chao(o, cos(a) * d, 2.6 + absf(sin(a)) * 2.6), Vector3.ONE * r.randf_range(0.18, 0.5), r.randi() % 999, Color("#ece8dc") if k % 3 == 0 else c) # salitre branco no chão
static func pedra_pintada(m: Malha, o: Vector3, sem: int) -> void: # paredão claro com figuras vermelhas grandes
	var r := RandomNumberGenerator.new(); r.seed = sem; var c := Color(1.0, 0.86, 0.72)
	for q in [[0.0, -2.6, 5.0, 7.6], [-4.4, -2.0, 2.6, 4.6], [4.6, -2.2, 2.8, 5.2], [2.4, 1.6, 0.8, 0.8], [-3.4, 1.8, 0.7, 0.6]]: Vida.pedra(m, "rocha", _chao(o, q[0], q[1]) + Vector3(0, q[3] * 0.2, 0), Vector3(q[2], q[3], q[2] * 0.55), r.randi() % 999, c)
	m.caixa("rocha", o + Vector3(0, -0.6, 0.1), Vector3(7.4, 5.6, 0.9), c, "fdetc"); var v := Color("#a8321c"); var z := 0.60
	var R := func(a: Vector2, b: Vector2, e := 0.17) -> void: m.barra("cal", o + Vector3(a.x, a.y, z), o + Vector3(b.x, b.y, z), e, v, 0.05)
	for x in [-2.7, -1.75]: R.call(Vector2(x, 1.2), Vector2(x, 2.3)); R.call(Vector2(x, 1.2), Vector2(x - 0.32, 0.5)); R.call(Vector2(x, 1.2), Vector2(x + 0.32, 0.5)); R.call(Vector2(x, 2.0), Vector2(x - 0.45, 2.6)); R.call(Vector2(x, 2.0), Vector2(x + 0.45, 1.6)); m.torno("cal", o + Vector3(x, 2.32, z), [Vector2(0.2, 0), Vector2(0.2, 0.34), Vector2(0, 0.36)], 8, v) # gente
	R.call(Vector2(-0.6, 1.7), Vector2(1.1, 1.8), 0.42); for x in [-0.5, -0.1, 0.7, 1.05]: R.call(Vector2(x, 1.7), Vector2(x - 0.08, 0.7)) # veado
	R.call(Vector2(1.1, 1.9), Vector2(1.5, 2.6), 0.26); for q in [[1.5, 2.6, 1.2, 3.4], [1.5, 2.6, 2.0, 3.3], [1.32, 3.05, 0.9, 3.2], [1.8, 3.0, 2.2, 2.85]]: R.call(Vector2(q[0], q[1]), Vector2(q[2], q[3]), 0.1)
	for k in 10: var a := TAU * k / 10; var b := TAU * (k + 1) / 10; R.call(Vector2(2.7 + cos(a) * 0.55, 3.6 + sin(a) * 0.55), Vector2(2.7 + cos(b) * 0.55, 3.6 + sin(b) * 0.55), 0.14); R.call(Vector2(2.7 + cos(a) * 0.75, 3.6 + sin(a) * 0.75), Vector2(2.7 + cos(a) * 1.02, 3.6 + sin(a) * 1.02), 0.1) # sol
	for k in 6: R.call(Vector2(-3.1 + k * 0.4, 3.7), Vector2(-2.95 + k * 0.4, 4.2), 0.11)
static func garca(m: Malha, p: Vector3, g: float, e := 1.0) -> void: # ave branca de pescoço comprido
	var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, g).scaled(Vector3.ONE * e), p); var b := Color("#fbfbf7"); m.tubo("cal", [Vector3(-0.62, 0.62, 0), Vector3(-0.2, 0.74, 0), Vector3(0.2, 0.84, 0), Vector3(0.36, 1.0, 0)], [0.03, 0.2, 0.19, 0.08], 6, [b, b, b, b])
	m.tubo("cal", [Vector3(0.34, 0.96, 0), Vector3(0.52, 1.16, 0), Vector3(0.40, 1.40, 0), Vector3(0.56, 1.58, 0)], [0.08, 0.06, 0.05, 0.075], 5, [b, b, b, b]); m.barra("cal", Vector3(0.58, 1.58, 0), Vector3(0.92, 1.52, 0), 0.045, Color("#e2a72e")); for s in [-0.06, 0.06]: m.barra("cal", Vector3(0.02, 0, s), Vector3(0.02, 0.68, s), 0.035, Color("#2a2a26"))
	m.T = t0
static func ninhal(m: Malha, o: Vector3, sem: int) -> void: # copas carregadas de ninhos e garças, e outras no chão
	var r := RandomNumberGenerator.new(); r.seed = sem
	for q in POUSO: # árvores secas e claras, com ninhos nas pontas dos galhos
		var b := _chao(o, q.x, q.y); var c := Color(1.5, 1.42, 1.3); var h := r.randf_range(6.0, 7.4); m.tubo("casca", [b - Vector3(0, 0.4, 0), b + Vector3(0.15, h * 0.5, 0.1), b + Vector3(0, h, 0)], [0.42, 0.28, 0.12], 8, [c, c, c])
		for k in 9:
			var a := TAU * k / 9.0 * 1.6 + r.randf() * 0.3; var y0 := h * (0.42 + 0.06 * k); var g := r.randf_range(1.7, 3.0) * (1.15 - k * 0.05); var p0 := b + Vector3(0.05, y0, 0.05); var p1 := p0 + Vector3(cos(a) * g, g * r.randf_range(0.45, 0.8), sin(a) * g); m.tubo("casca", [p0, p0.lerp(p1, 0.55) + Vector3(0, -0.12, 0), p1], [0.15, 0.10, 0.05], 5, [c, c, c])
			m.torno("tora", p1 - Vector3(0, 0.08, 0), [Vector2(0.2, 0), Vector2(0.6, 0.22), Vector2(0.48, 0.26), Vector2(0, 0.12)], 8, Color(0.62, 0.48, 0.34)); garca(m, p1 + Vector3(0, 0.1, 0), r.randf() * TAU, r.randf_range(1.15, 1.45)); if k % 3 == 0: garca(m, p0.lerp(p1, 0.5), r.randf() * TAU, 1.2)
	for k in 16: garca(m, _chao(o, r.randf_range(-6.5, 6.5), r.randf_range(-6.5, 7.0)), r.randf() * TAU, r.randf_range(0.95, 1.2))
	for k in 7: # em voo, de asas abertas
		var a := TAU * k / 7.0; var p := o + Vector3(cos(a) * 7.0, 10.5 + 1.6 * sin(k * 2.0), sin(a) * 7.0); var u := Vector3(-sin(a), 0, cos(a)); var s := Vector3(cos(a), 0.35, sin(a)); for l in [1.0, -1.0]: var w: Vector3 = p + Vector3(s.x * l, 0.35, s.z * l) * 1.0; m.tri("cal", p + u * 0.35, p - u * 0.3, w - u * 0.15, Vector3.UP, Color("#fbfbf7")); m.tri("cal", p - u * 0.3, p + u * 0.35, w - u * 0.15, Vector3.DOWN, Color("#fbfbf7"))
		m.barra("cal", p - u * 0.6, p + u * 0.6, 0.17, Color("#fbfbf7"))
static func estandarte(m: Malha, p: Vector3) -> void: # bandeirola do lugar ainda sem cuidado, para achar no meio da mata
	p.y = Mapa.altura(p.x, p.z); m.barra("tora", p - Vector3(0, 0.4, 0), p + Vector3(0, 6.2, 0), 0.16, Color(0.75, 0.6, 0.42)); for q in [[Vector3(0, 0, 1), 0.02], [Vector3(0, 0, -1), -0.02]]: m.tri("vela", p + Vector3(0.08, 6.1, q[1]), p + Vector3(0.08, 4.7, q[1]), p + Vector3(2.3, 5.4, q[1]), q[0], Color("#d79a22"))
	for k in 7: var a := TAU * k / 7; Vida.pedra(m, "rocha", p + Vector3(cos(a) * 0.55, 0, sin(a) * 0.55), Vector3.ONE * 0.28, k * 7, Color(1, 1, 1))

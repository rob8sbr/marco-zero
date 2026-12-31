class_name Lavouras
## Uma quadra de lavoura, com terra em leiras e plantas de verdade. Três versões: perto, longe e muito longe.
## Cada desenho é feito uma vez e repetido no mapa; por isso pode ter muitas folhas.
const TIPOS := ["milho", "mandioca", "feijao", "caf", "acu", "soja", "pasto"]
static func tipo(cul: String, id: int) -> String: return cul if cul in ["caf", "acu", "soja"] else ("milho" if cul == "mil" else ("pasto" if cul == "pas" else ["mandioca", "feijao", "mandioca", "milho"][absi(id * 7919) % 4]))

static func pt(s: Malha.Sup, v: Vector3, n: Vector3, c: Color, h: float, f: float) -> void: s.v.append(v); s.n.append(n); s.c.append(c); s.uv.append(Vector2(f, h)); s.t.append_array([1.0, 0.0, 0.0, 1.0])
static func folha(s: Malha.Sup, o: Vector3, d: Vector3, L: float, w: float, sobe: float, cai: float, seg: int, c: Color, f: float, luz0 := 0.55) -> void: # fita que sai do caule, sobe e pende
	var lado := d.cross(Vector3.UP).normalized(); var k := s.v.size()
	for i in seg + 1:
		var t := float(i) / seg; var p := o + d * L * (t - 0.12 * cai * t * t) + Vector3.UP * L * (sobe * t - cai * t * t); var ww := w * (sin(PI * minf(0.16 + t * 0.84, 1.0)) * 0.9 + 0.1 * (1.0 - t)); var tg := (d + Vector3.UP * (sobe - 2.0 * cai * t)).normalized(); var n := (lado.cross(tg) + Vector3.UP * 0.5).normalized(); var cc := c; cc.a = lerpf(luz0, 1.0, t)
		pt(s, p + lado * ww * 0.5, n, cc, p.y, f); pt(s, p - lado * ww * 0.5, n, cc, p.y, f)
	for i in seg: var a := k + i * 2; s.i.append_array([a, a + 1, a + 3, a, a + 3, a + 2])
static func caule(s: Malha.Sup, o: Vector3, p: Vector3, r: float, c: Color, f: float) -> void:
	var k := s.v.size()
	for q in 2: for i in 3: var a := TAU * i / 3; var n := Vector3(cos(a), 0, sin(a)); var v: Vector3 = (p if q else o) + n * r * (0.6 if q else 1.0); var cc := c; cc.a = 1.0 if q else 0.45; pt(s, v, n, cc, v.y, f)
	for i in 3: var j := (i + 1) % 3; s.i.append_array([k + i, k + j, k + 3 + j, k + i, k + 3 + j, k + 3 + i])
static func bola(s: Malha.Sup, o: Vector3, r: Vector3, c: Color, f: float, lat := 4, lon := 7, r0 := 0.0, sem := 0) -> void: # massa de folhas: dá corpo à moita
	var k := s.v.size(); var q := RandomNumberGenerator.new(); q.seed = sem
	for j in lat + 1: for i in lon + 1: var a := TAU * (i % lon) / lon; var b := PI * j / lat; var n := Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a)); var v := o + n * r * (1.0 + r0 * sin(float((i % lon) * 5 + j * 3 + sem))); var cc := c; cc.a = 0.25 + 0.75 * (n.y * 0.5 + 0.5); pt(s, v, n, cc, maxf(v.y, 0), f)
	for j in lat: for i in lon: var a := k + j * (lon + 1) + i; s.i.append_array([a, a + 1, a + lon + 2, a, a + lon + 2, a + lon + 1])

static func malha(t: String, sem: int, nv: int) -> Malha: # nv 2 perto, 1 longe, 0 muito longe
	var m := Malha.new(); var r := RandomNumberGenerator.new(); r.seed = sem * 31 + 5; var passo: float = {"milho": 1.15, "mandioca": 1.3, "feijao": 0.95, "caf": 2.3, "acu": 1.35, "soja": 0.62, "pasto": 1.0}[t]; if t == "pasto": return _pasto(m, r, nv)
	var nl := int(11.2 / passo)
	# leiras
	var cl := Color(0.92, 0.84, 0.75)
	for i in nl:
		var x := (i - (nl - 1) / 2.0) * passo; var h := 0.2 if t != "caf" else 0.1; var a := x - passo / 2; var b := x + passo / 2; var z := 5.7
		m.quad("terra", Vector3(a, 0.02, z), Vector3(x, h, z), Vector3(x, h, -z), Vector3(a, 0.02, -z), cl); m.quad("terra", Vector3(x, h, z), Vector3(b, 0.02, z), Vector3(b, 0.02, -z), Vector3(x, h, -z), cl * Color(0.93, 0.93, 0.93))
		for d in [1, -1]: m.tri("terra", Vector3(a, 0.02, z * d), Vector3(b, 0.02, z * d), Vector3(x, h, z * d), Vector3(0, 0, d), cl)
	var e := nl * passo / 2; m.caixa("terra", Vector3(0, -0.6, 0), Vector3(e * 2, 0.62, 11.4), cl, "fdet")
	var s := m._s("planta"); var tm: float = {"milho": 0.78, "mandioca": 1.0, "feijao": 0.62, "caf": 1.9, "acu": 1.05, "soja": 0.42}[t]
	if nv == 1: tm *= 1.55 if t != "caf" else 1.0
	for i in nl:
		var x := (i - (nl - 1) / 2.0) * passo
		if nv == 0: # leira de folhas, só o volume
			var hh: float = {"milho": 1.7, "mandioca": 0.95, "feijao": 0.42, "caf": 1.5, "acu": 2.4, "soja": 0.7}[t]; var c0: Color = {"milho": Color("#6f8f3a"), "mandioca": Color("#4f7a35"), "feijao": Color("#5f8a3a"), "caf": Color("#2c4a22"), "acu": Color("#8fa552"), "soja": Color("#7f9a3c")}[t]; c0 = c0.srgb_to_linear() * Color(0.8, 0.8, 0.8); var ant := []
			for k in 8:
				var z := -5.6 + 11.2 * k / 7; var h := hh * r.randf_range(0.8, 1.1); var w := passo * r.randf_range(0.30, 0.42); var P := [Vector3(x - w, 0.1, z), Vector3(x - w * 0.8, h * 0.75, z), Vector3(x, h, z), Vector3(x + w * 0.8, h * 0.75, z), Vector3(x + w, 0.1, z)]
				if k: _leira(s, ant, P, c0, r.randf())
				ant = P
			continue
		var z := -5.5 + r.randf() * 0.4
		while z < 5.5:
			var o := Vector3(x + r.randf_range(-0.08, 0.08), 0.16, z + r.randf_range(-0.12, 0.12)); planta(s, t, o, r, nv); z += tm * r.randf_range(0.88, 1.12)
	return m
static func _pasto(m: Malha, r: RandomNumberGenerator, nv: int) -> Malha: # capim baixo e vacas pastando
	var s := m._s("planta")
	if nv: for k in (420 if nv == 2 else 90): var o := Vector3(r.randf_range(-5.8, 5.8), 0.02, r.randf_range(-5.8, 5.8)); var a := r.randf() * TAU; folha(s, o, Vector3(cos(a), 0, sin(a)), r.randf_range(0.22, 0.5), 0.05 if nv == 2 else 0.16, 1.3, 0.7, 2, Color("#8a9a3e").lerp(Color("#b0a552"), r.randf()).srgb_to_linear(), r.randf(), 0.7)
	if nv: for k in r.randi_range(1, 3): # vacas deitadas ou de cabeça baixa; as que andam ficam em bichos.gd
		var v := Bichos.faz("boi"); var c := Color(Bichos.CORES.boi[r.randi() % 5]).srgb_to_linear(); var q: Malha.Sup = v.sup["bicho"]; for i in q.c.size(): q.c[i] = Color(q.c[i].r * c.r, q.c[i].g * c.g, q.c[i].b * c.b, 0.5)
		Publicos.junta(m, v, Transform3D(Basis(Vector3.UP, r.randf() * TAU), Vector3(r.randf_range(-4, 4), 0.0, r.randf_range(-4, 4))))
	return m
static func _leira(s: Malha.Sup, A: Array, Q: Array, c: Color, f: float) -> void:
	for j in 4:
		var n: Vector3 = [Vector3(-1, 0.2, 0), Vector3(-0.5, 0.9, 0), Vector3(0.5, 0.9, 0), Vector3(1, 0.2, 0)][j].normalized(); var k := s.v.size()
		for v in [A[j], A[j + 1], Q[j + 1], Q[j]]: var cc := c; cc.a = clampf(v.y * 0.9, 0.25, 1.0); pt(s, v, n, cc, v.y * 0.4, f)
		s.i.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
static func planta(s: Malha.Sup, t: String, o: Vector3, r: RandomNumberGenerator, nv: int) -> void:
	var f := r.randf(); var g := r.randf() * TAU; var perto := nv == 2
	match t:
		"milho":
			var h := r.randf_range(1.55, 2.15); var c := Color("#6d9436").lerp(Color("#93a548"), r.randf()).srgb_to_linear(); var topo := o + Vector3(r.randf_range(-0.08, 0.08), h, r.randf_range(-0.08, 0.08)); caule(s, o, topo, 0.026 if perto else 0.05, c.lightened(0.1), f); var n := 8 if perto else 4
			for k in n: var a := g + k * PI + r.randf_range(-0.4, 0.4); var y := lerpf(0.14, 0.88, float(k) / (n - 1)); folha(s, o.lerp(topo, y), Vector3(cos(a), 0, sin(a)), r.randf_range(0.62, 0.86) * (1.15 - 0.45 * absf(y - 0.45)), 0.095 if perto else 0.17, 0.75, 1.15, 4 if perto else 2, c, f, 0.4 + 0.5 * y)
			var cp := Color("#cdb06a").srgb_to_linear(); for k in (4 if perto else 1): var a := g + k * 1.7; folha(s, topo, Vector3(cos(a), 0, sin(a)), 0.26, 0.035 if perto else 0.09, 1.3, 0.5, 1, cp, f, 1.0)
			if perto and r.randf() < 0.6: folha(s, o.lerp(topo, 0.5), Vector3(cos(g), 0, sin(g)), 0.24, 0.10, 1.4, 0.2, 2, Color("#b8c070").srgb_to_linear(), f, 0.8)
		"acu":
			var c := Color("#8ea548").lerp(Color("#a9b35c"), r.randf()).srgb_to_linear(); var cc := Color("#9a8f4a").srgb_to_linear()
			for q in (4 if perto else 2):
				var a0 := g + q * 1.7; var topo := o + Vector3(cos(a0) * r.randf_range(0.15, 0.45), r.randf_range(1.9, 2.5), sin(a0) * r.randf_range(0.15, 0.45)); caule(s, o + Vector3(cos(a0), 0, sin(a0)) * 0.12, topo, 0.032 if perto else 0.06, cc, f); var n := 6 if perto else 4
				for k in n: var a := a0 + k * 2.4 + r.randf_range(-0.3, 0.3); folha(s, o.lerp(topo, 0.62 + 0.38 * k / (n - 1)), Vector3(cos(a), 0, sin(a)), r.randf_range(1.0, 1.4), 0.07 if perto else 0.14, 1.25, 1.35, 4 if perto else 2, c, f, 0.55)
		"mandioca":
			var h := r.randf_range(0.8, 1.15); var c := Color("#4c7d33").lerp(Color("#6f9a3e"), r.randf()).srgb_to_linear(); var n := 5 if perto else 3
			for k in n:
				var a := g + k * TAU / n; var p := o + Vector3(cos(a) * 0.28, h * r.randf_range(0.7, 1.0), sin(a) * 0.28); caule(s, o, p, 0.02 if perto else 0.03, Color("#8a5a3c").srgb_to_linear(), f)
				for q in (7 if perto else 4): var b := a + q * TAU / (7 if perto else 4); folha(s, p, Vector3(cos(b), 0, sin(b)), r.randf_range(0.24, 0.34), 0.075 if perto else 0.16, 0.25, 0.55, 2, c, f, 0.7)
		"soja":
			var c := Color("#6f9438").lerp(Color("#a3a746"), r.randf()).srgb_to_linear(); var h := r.randf_range(0.5, 0.75); var n := 12 if perto else 5
			for k in n: var a := g + k * 2.4; var y := h * (0.25 + 0.75 * float(k) / n); folha(s, o + Vector3(cos(a) * 0.05, y * 0.8, sin(a) * 0.05), Vector3(cos(a), 0, sin(a)), 0.24 if perto else 0.36, 0.15 if perto else 0.28, 0.5, 0.7, 2, c, f, 0.45 + 0.5 * float(k) / n)
		"feijao":
			var c := Color("#5b8f38").lerp(Color("#86a846"), r.randf()).srgb_to_linear(); var n := 13 if perto else 6
			for k in n: var a := g + k * 2.4; var q := 0.05 + 0.24 * float(k) / n; folha(s, o + Vector3(cos(a) * q * 0.6, 0.08 + 0.3 * (1.0 - float(k) / n), sin(a) * q * 0.6), Vector3(cos(a), 0, sin(a)), 0.24 if perto else 0.32, 0.17 if perto else 0.26, 0.45, 0.6, 2, c, f, 0.6)
		"caf":
			var h := r.randf_range(1.45, 1.9); var R := h * 0.42; var c := Color("#234a20").lerp(Color("#35602a"), r.randf()).srgb_to_linear(); bola(s, o + Vector3(0, h * 0.52, 0), Vector3(R * 0.86, h * 0.5, R * 0.86), c.darkened(0.35), f, 4, 7, 0.06, r.randi() % 99)
			for k in (110 if perto else 30):
				var b := acos(1.0 - 1.72 * (k + 0.5) / (110.0 if perto else 30.0)); var a := k * 2.39996 + g; var n := Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a)); var p := o + Vector3(0, h * 0.52, 0) + n * Vector3(R, h * 0.52, R) * r.randf_range(0.78, 0.98); var d := Vector3(n.x, 0, n.z).normalized().rotated(Vector3.UP, r.randf_range(-0.7, 0.7)); if d == Vector3.ZERO: d = Vector3.RIGHT
				folha(s, p, d, 0.26 if perto else 0.42, 0.11 if perto else 0.24, 0.35, 0.75, 2 if perto else 1, c.lerp(Color("#5d8a3a").srgb_to_linear(), r.randf() * 0.4), f, 0.45 + 0.5 * clampf(n.y + 0.4, 0.0, 1.0))
				if perto and k % 9 == 0: bola(s, p + n * 0.03, Vector3.ONE * 0.045, Color("#a8281c").srgb_to_linear(), f, 2, 4)

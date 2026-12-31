class_name CampoSanto
## Cemitério, quadra por quadra: muro só na borda do conjunto, portão para a rua, aleias em cruz, cruzeiro e covas que vão aparecendo com os anos.
## E o depósito de lixo: monturo cercado que cresce; depois de 1930, aterro coberto.
const M0 := 5.7
static func _p(o: Vector3, x: float, z: float, y := 0.0) -> Vector3: return Vector3(o.x + x, Mapa.altura(o.x + x, o.z + z) + y, o.z + z)
static func lugar(i: int, k: int) -> Vector2: # dezesseis covas em quatro canteiros, em ordem sorteada
	var r := RandomNumberGenerator.new(); r.seed = i * 31 + 7; var l := range(16); for a in range(15, 0, -1): var b := r.randi() % (a + 1); var t: int = l[a]; l[a] = l[b]; l[b] = t
	var q: int = l[k]; var cx := -1.0 if q % 2 else 1.0; var cz := -1.0 if q / 2 % 2 else 1.0; return Vector2(cx * (1.9 + (q / 4 % 2) * 1.75), cz * (2.1 + (q / 8) * 2.45))
static func cova(m: Malha, o: Vector3, i: int, k: int, ano: int, hoje: int) -> void: # o tipo depende do ano do enterro e não muda mais
	var v := lugar(i, k); var r := RandomNumberGenerator.new(); r.seed = i * 97 + k; var p := _p(o, v.x, v.y); var s := r.randf(); var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, r.randf_range(-0.05, 0.05)), p)
	var pedra := Color(["#d8d3c6", "#bdb8ac", "#e6e2d8"][r.randi() % 3]); var novo := hoje - ano < 3
	if novo or s < (0.55 if ano < 1850 else 0.2): # monte de terra com cruz de madeira
		m.torno("terra", Vector3(0, -0.05, 0), [Vector2(0.62, 0), Vector2(0.5, 0.2), Vector2(0.26, 0.32), Vector2(0, 0.36)], 9, Color(0.86, 0.66, 0.5)); m.torno("terra", Vector3(0, -0.05, 0.62), [Vector2(0.55, 0), Vector2(0.42, 0.18), Vector2(0, 0.3)], 9, Color(0.8, 0.62, 0.46))
		m.caixa("madeira", Vector3(0, 0, -0.95), Vector3(0.1, 1.15, 0.07), Color(0.72, 0.55, 0.4)); m.caixa("madeira", Vector3(0, 0.76, -0.95), Vector3(0.6, 0.1, 0.07), Color(0.72, 0.55, 0.4))
		if novo: for f in 4: m.torno("cal", Vector3(-0.2 + f * 0.13, 0.27, -0.2 + (f % 2) * 0.3), [Vector2(0.09, 0), Vector2(0.06, 0.09), Vector2(0, 0.11)], 6, Color(["#f0ece0", "#d8b23c", "#c04a5a"][f % 3]))
	elif s < 0.62 or ano >= 1960: # campa de pedra com cabeceira
		m.caixa("cantaria", Vector3(0, -0.1, 0), Vector3(0.95, 0.34, 2.0), pedra); m.caixa("marmore" if ano > 1900 else "cantaria", Vector3(0, 0.24, 0.05), Vector3(0.82, 0.07, 1.8), pedra.lightened(0.15))
		if ano < 1960: m.caixa("cantaria", Vector3(0, 0, -0.98), Vector3(0.7, 1.05, 0.13), pedra); m.torno("cantaria", Vector3(0, 1.0, -0.98), [Vector2(0.33, 0), Vector2(0.24, 0.17), Vector2(0, 0.27)], 10, pedra)
		else: m.caixa("granito", Vector3(0, 0.3, -0.72), Vector3(0.5, 0.28, 0.12), Color(0.7, 0.7, 0.72))
	elif s < 0.86: # cruz de pedra sobre degraus
		m.caixa("cantaria", Vector3(0, -0.1, 0), Vector3(0.95, 0.3, 2.0), pedra); m.caixa("cantaria", Vector3(0, 0.2, -0.6), Vector3(0.6, 0.28, 0.5), pedra); m.caixa("cantaria", Vector3(0, 0.48, -0.6), Vector3(0.15, 1.25, 0.14), pedra); m.caixa("cantaria", Vector3(0, 1.2, -0.6), Vector3(0.72, 0.15, 0.14), pedra)
	else: # jazigo de família
		var c := Color(["#efe8d6", "#e2d3b4", "#dcdcd6"][r.randi() % 3]); m.caixa("cantaria", Vector3(0, -0.15, 0), Vector3(1.5, 0.35, 2.1), pedra); m.caixa("cal", Vector3(0, 0.2, 0), Vector3(1.25, 1.75, 1.8), c); m.caixa("cantaria", Vector3(0, 1.95, 0), Vector3(1.45, 0.12, 2.0), pedra)
		for l in [-1.0, 1.0]: m.quad("cantaria", Vector3(l * 0.72, 2.07, 1.0 * l), Vector3(l * 0.72, 2.07, -1.0 * l), Vector3(0, 2.6, -1.0 * l), Vector3(0, 2.6, 1.0 * l), pedra)
		for l in [-1.0, 1.0]: m.tri("cal", Vector3(-0.72 * l, 2.07, 0.99 * l), Vector3(0.72 * l, 2.07, 0.99 * l), Vector3(0, 2.6, 0.99 * l), Vector3(0, 0, l), c)
		m.caixa("ferro", Vector3(0, 0.22, 0.91), Vector3(0.62, 1.3, 0.05), Color("#2c2f2c")); m.caixa("cantaria", Vector3(0, 2.55, 0.8), Vector3(0.09, 0.62, 0.09), pedra); m.caixa("cantaria", Vector3(0, 2.86, 0.8), Vector3(0.36, 0.09, 0.09), pedra)
	m.T = t0
static func borda(m: Malha, o: Vector3, d: Vector2, porta: bool) -> void: # um lado de muro caiado, com ou sem portão
	var s := Vector2(-d.y, d.x); var gi := atan2(-s.y, s.x); var t0 := m.T
	var P := func(a: float, y: float) -> Vector3: return _p(o, d.x * M0 + s.x * a, d.y * M0 + s.y * a, y)
	for k in 6:
		var a := -5.0 + k * 2.0
		if porta and k in [2, 3]: continue
		var y := minf((P.call(a - 1.0, 0.0) as Vector3).y, (P.call(a + 1.0, 0.0) as Vector3).y); var c: Vector3 = P.call(a, 0.0); c.y = y; m.T = t0 * Transform3D(Basis(Vector3.UP, gi), c)
		m.caixa("cal", Vector3(0, -0.6, 0), Vector3(2.06, 2.1, 0.3), Color("#efe9da")); m.caixa("telha" if Materiais.M.has("telha") else "cantaria", Vector3(0, 1.5, 0), Vector3(2.08, 0.13, 0.46), Color("#c9b8a0"))
	if porta:
		for e in [-1.0, 1.0]:
			m.T = t0 * Transform3D(Basis(Vector3.UP, gi), P.call(e * 1.85, 0.0)); m.caixa("cal", Vector3(0, -0.5, 0), Vector3(0.62, 3.4, 0.62), Color("#f4efe2")); m.caixa("cantaria", Vector3(0, 2.9, 0), Vector3(0.82, 0.16, 0.82), Color.WHITE); m.torno("cantaria", Vector3(0, 3.06, 0), [Vector2(0.2, 0), Vector2(0.26, 0.2), Vector2(0.16, 0.42), Vector2(0, 0.5)], 10, Color.WHITE)
			var f := Vector3(-e * 0.3, 0, 0); var g := f + Vector3(-e * 0.25, 0, -1.25); for k in 7: var q := f.lerp(g, k / 6.0); m.barra("ferro", q + Vector3(0, 0.08, 0), q + Vector3(0, 2.0 + 0.25 * sin(k / 6.0 * PI), 0), 0.045, Color("#23282a")) # folha aberta
			for y in [0.35, 1.7]: m.barra("ferro", f + Vector3(0, y, 0), g + Vector3(0, y, 0), 0.05, Color("#23282a"))
	m.T = t0
static func cruzeiro(m: Malha, p: Vector3) -> void:
	for k in 3: m.torno("cantaria", p + Vector3(0, k * 0.24 - 0.1, 0), [Vector2(1.25 - k * 0.32, 0), Vector2(1.25 - k * 0.32, 0.25), Vector2(0, 0.25)], 8, Color("#e2dccd"))
	m.caixa("cantaria", p + Vector3(0, 0.6, 0), Vector3(0.26, 3.1, 0.24), Color("#e8e2d4")); m.caixa("cantaria", p + Vector3(0, 2.65, 0), Vector3(1.6, 0.26, 0.24), Color("#e8e2d4"))
static func constroi(chao: Malha, covas: Malha, D: Dictionary, vias: Dictionary, ano: int) -> void: # D: quadra -> anos das covas
	var visto := {}
	for i0 in D:
		if visto.has(i0): continue
		var g := [i0]; visto[i0] = true; var k := 0
		while k < g.size():
			for d in [1, -1, Mapa.W, -Mapa.W]: var j: int = g[k] + d; if D.has(j) and not visto.has(j): visto[j] = true; g.append(j)
			k += 1
		var lados := [] # beiradas do conjunto; o portão fica nas que dão para a rua
		for i in g: for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			var j: int = i + int(d.x) + int(d.y) * Mapa.W; if D.has(j): continue
			var n := 0; for q in [1, 2, 3]: if n == 0 and vias.has(i + (int(d.x) + int(d.y) * Mapa.W) * q) and vias[i + (int(d.x) + int(d.y) * Mapa.W) * q].t > 2: n = 4 - q
			lados.append([i, d, n])
		var melhor := 0; for q in lados.size(): if lados[q][2] > lados[melhor][2]: melhor = q
		for q in lados.size(): borda(chao, Mapa.meio(lados[q][0]), lados[q][1], q == melhor)
		var pi: int = lados[melhor][0]; cruzeiro(chao, Mapa.meio(pi))
		for i in g:
			var o := Mapa.meio(i); var c := Vector2(o.x, o.z); for d in [Vector2(1, 0), Vector2(0, 1)]: Cidade.faixa(chao, "saibro" if Materiais.M.has("saibro") else "terra", c - d * (6.0 if D.has(i - int(d.x) - int(d.y) * Mapa.W) or lados[melhor][0] == i and lados[melhor][1] == -d else 5.4), c + d * (6.0 if D.has(i + int(d.x) + int(d.y) * Mapa.W) or lados[melhor][0] == i and lados[melhor][1] == d else 5.4), 1.7, 0.05, Color(1.0, 0.93, 0.82))
			var l: Array = D[i]; for e in mini(l.size(), 16): cova(covas, o, i, e, int(l[e]), ano)
static func lixo(m: Malha, D: Dictionary) -> void: # D: quadra -> [quanto cheio, aterro moderno]
	for i in D:
		var o := Mapa.meio(i); var cheio: float = D[i][0]; var mod: bool = D[i][1] > 0; var r := RandomNumberGenerator.new(); r.seed = i; var c := Vector2(o.x, o.z)
		for z in 3: Cidade.faixa(m, "terra", c + Vector2(-5.2, -3.6 + z * 3.6), c + Vector2(5.2, -3.6 + z * 3.6), 3.9, 0.03 + z * 0.008, Color(0.72, 0.62, 0.52))
		if mod: # monte coberto de terra, com respiros de gás
			var h := 0.8 + cheio * 3.2; m.torno("terra", _p(o, 0, 0, -0.1), [Vector2(5.0, 0), Vector2(4.2, h * 0.55), Vector2(2.6, h * 0.92), Vector2(0, h)], 18, Color(0.80, 0.78, 0.50)); for k in 2: m.torno("aluminio", _p(o, -1.4 + k * 2.8, 0.6, h * 0.7), [Vector2(0.09, 0), Vector2(0.09, 1.5), Vector2(0.2, 1.52), Vector2(0, 1.66)], 8, Color("#cfd4d6"))
		else:
			for k in 2 + int(cheio * 6.0): var t := r.randf_range(0.9, 1.7); Vida.pedra(m, "terra", _p(o, r.randf_range(-3.4, 3.4), r.randf_range(-3.4, 3.4), -0.1), Vector3(t * 1.5, t * 0.75, t * 1.3), i + k, Color(0.62, 0.54, 0.45))
		for k in (16 + int(cheio * 60.0) if not mod else 14): # restos: caixote, pano, louça, lata
			var a := r.randf() * TAU; var R := sqrt(r.randf()) * 4.8; var p := _p(o, cos(a) * R, sin(a) * R, r.randf_range(0.0, 0.5 + cheio * 0.6) if not mod else 0.0); var t0 := m.T; m.T = t0 * Transform3D(Basis.from_euler(Vector3(r.randf_range(-0.5, 0.5), a, r.randf_range(-0.5, 0.5))), p); m.caixa(["tabua", "cal", "cal", "metal"][k % 4], Vector3.ZERO, Vector3(r.randf_range(0.2, 0.7), r.randf_range(0.08, 0.35), r.randf_range(0.2, 0.6)), Color(["#8a6a48", "#c9c2b0", "#a8482f", "#8d9aa0", "#d9b04a", "#4f7f8c"][k % 6])); m.T = t0
		for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: # cerca de estacas na borda
			if D.has(i + int(d.x) + int(d.y) * Mapa.W): continue
			var s := Vector2(-d.y, d.x); for k in 5: var a := -5.6 + k * 2.8; var p := _p(o, d.x * 5.7 + s.x * a, d.y * 5.7 + s.y * a, -0.3); m.barra("madeira", p, p + Vector3(0, 1.6, 0), 0.13, Color(0.7, 0.6, 0.5)); if k < 4: var q := _p(o, d.x * 5.7 + s.x * (a + 2.8), d.y * 5.7 + s.y * (a + 2.8), -0.3); for y in [0.8, 1.35]: m.barra("madeira", p + Vector3(0, y, 0), q + Vector3(0, y, 0), 0.08, Color(0.76, 0.66, 0.54))

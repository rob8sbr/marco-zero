class_name Quintal
## Lote completo: o terreno de cada casa, com muro ou cerca, piso, horta, pomar, tanque, piscina, conforme a época e a renda.
## É só desenho: a quadra continua livre para construir, e o quintal encolhe quando alguém constrói nela.
## Corre em outra linha de execução: recebe uma cópia do que há em volta (Cidade._em_volta) e não consulta a cidade.
const DESDE := 1780 # marco temporal, por decisão do João: construção anterior fica em terreno aberto
const L := 12.0
const E := 3.0 # lado de cada pedaço de chão, o mesmo passo do relevo
const VERDE := [Color(0.80, 0.80, 0.50), Color(0.88, 0.86, 0.50), Color(0.70, 0.74, 0.44), Color(0.92, 0.84, 0.52)]
const FLOR := ["#d8483a", "#e8b83a", "#e87aa0", "#f2f0e6", "#8a5ab8", "#e0702c"]

## v: {casas: [{id, i, t, w, p, k, l, y, rd, meu}], livre: {quadra: true}, ruas: [[a, b, meia largura]], ano}
static func faz(m: Malha, v: Dictionary, nivel: int) -> void:
	var dono := {}; var por := {}; v.id = {}; v.lote = {}
	for h in v.casas: h.inv = (h.t as Transform3D).affine_inverse(); por[int(h.i)] = h; v.id[int(h.id)] = h
	for h in v.casas:
		if not h.meu: continue
		var P := _lote(h, v, por, dono); if P.size() < 7: continue
		_casa(m, h, P, v, por, dono, nivel)
	m.T = Transform3D.IDENTITY

static func _quadra(s: Vector2i) -> int: return (s.y >> 2) * Mapa.W + (s.x >> 2)
static func _meio(s: Vector2i) -> Vector3: return Vector3((s.x + 0.5) * E, 0, (s.y + 0.5) * E)
static func _de(s: Vector2i, v: Dictionary, por: Dictionary, dono: Dictionary) -> int: # de quem é este pedaço de chão: 0 se de ninguém
	if dono.has(s): return dono[s]
	var i := _quadra(s); var o := 0; var p := _meio(s)
	if por.has(i):
		o = int(por[i].id) if (por[i].inv * p).z <= por[i].frente else 0
	elif v.livre.has(i):
		var me := 1e9
		for y in range(-1, 2): for x in range(-1, 2):
			var h: Dictionary = por.get(i + y * Mapa.W + x, {}); if h.is_empty(): continue
			var q: Vector3 = h.inv * p; if q.z > (-2.0 if h.frente < 1.0 else h.frente): continue # quem tem jardim na frente avança um pouco
			var dx := maxf(absf(q.x) - 6.0, 0.0); var dz := maxf(-q.z - 10.5, 0.0); if dx > h.lado or dz > h.fundo: continue
			var d := dx * 1.8 + dz + maxf(q.z, 0.0) * 1.5 + float(int(h.id) % 97) * 0.002; if d < me: me = d; o = int(h.id)
	if o: for r in v.ruas:
		if Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), r[0], r[1]).distance_to(Vector2(p.x, p.z)) < r[2] + 1.0: o = 0; break
	if o and Mapa.altura(p.x, p.z) < 0.75: o = 0
	dono[s] = o; return o
## O lote é o maior retângulo que cabe no chão da casa: muro reto, sem dentes
static func _lote(h: Dictionary, v: Dictionary, por: Dictionary, dono: Dictionary) -> Dictionary:
	var id := int(h.id); if v.lote.has(id): return v.lote[id]
	var P0 := {}; var X := (int(h.i) % Mapa.W) * 4 - 4; var Y := (int(h.i) / Mapa.W) * 4 - 4; const N := 12; var S := PackedInt32Array(); S.resize((N + 1) * (N + 1))
	for y in N:
		var l := 0
		for x in N:
			if x + X >= 0 and y + Y >= 0 and _de(Vector2i(x + X, y + Y), v, por, dono) == id: l += 1; P0[Vector2i(x + X, y + Y)] = true
			S[(y + 1) * (N + 1) + x + 1] = S[y * (N + 1) + x + 1] + l
	var c: Vector3 = h.t * Vector3(0, 0, -float(h.p) * 0.55); var cx := clampi(floori(c.x / E) - X, 0, N - 1); var cy := clampi(floori(c.z / E) - Y, 0, N - 1); var me := 0.0; var R := Rect2i(); var P := {}
	for x0 in range(maxi(0, cx - 6), cx + 1): for x1 in range(cx, mini(N, cx + 7)): for y0 in range(maxi(0, cy - 6), cy + 1): for y1 in range(cy, mini(N, cy + 7)):
		var a := (x1 - x0 + 1) * (y1 - y0 + 1); if a <= me: continue
		if S[(y1 + 1) * (N + 1) + x1 + 1] - S[y0 * (N + 1) + x1 + 1] - S[(y1 + 1) * (N + 1) + x0] + S[y0 * (N + 1) + x0] == a: me = a; R = Rect2i(x0 + X, y0 + Y, x1 - x0 + 1, y1 - y0 + 1)
	for y in R.size.y: for x in R.size.x: P[R.position + Vector2i(x, y)] = true
	if R.size.x * R.size.y >= 9: # um anexo, encostado de ponta a ponta num dos lados: lote em L, sem dentes
		var mb := 5; var B := Rect2i()
		for lado in 4:
			var ho := lado < 2; var ini := R.position.y if ho else R.position.x; var fim := ini + (R.size.y if ho else R.size.x)
			for a0 in range(ini, fim - 1): for a1 in [fim, a0 + 2, a0 + 3, a0 + 4]:
				if a1 > fim or a1 - a0 < 2 or (a0 != ini and a1 != fim): continue
				var f := 0
				while f < 5:
					var cheio := true
					for u in range(a0, a1):
						var s: Vector2i = [Vector2i(R.end.x + f, u), Vector2i(R.position.x - 1 - f, u), Vector2i(u, R.end.y + f), Vector2i(u, R.position.y - 1 - f)][lado]
						if not P0.has(s): cheio = false; break
					if not cheio: break
					f += 1
				if f >= 2 and f * (a1 - a0) > mb: mb = f * (a1 - a0); B = [Rect2i(R.end.x, a0, f, a1 - a0), Rect2i(R.position.x - f, a0, f, a1 - a0), Rect2i(a0, R.end.y, a1 - a0, f), Rect2i(a0, R.position.y - f, a1 - a0, f)][lado]
		for y in B.size.y: for x in B.size.x: P[B.position + Vector2i(x, y)] = true
	v.lote[id] = P; return P
static func _viz(s: Vector2i, v: Dictionary, por: Dictionary, dono: Dictionary) -> int: # de quem é o lote ao lado, já recortado
	var o := _de(s, v, por, dono); if o == 0: return 0
	var P := _lote(v.id[o], v, por, dono); return o if P.size() >= 7 and P.has(s) else 0

static func _um(r: RandomNumberGenerator, a: Array) -> Variant: return a[r.randi() % a.size()]
static func _pe(x: float, z: float, y := 0.0) -> Vector3: return Vector3(x, Mapa.altura(x, z) + y, z)

static func _casa(m: Malha, h: Dictionary, P: Dictionary, v: Dictionary, por: Dictionary, dono: Dictionary, nivel: int) -> void:
	var r := RandomNumberGenerator.new(); r.seed = int(h.id) * 131 + 7; var y := int(h.y); var rd := int(h.rd); var ep := 0 if y < 1850 else (1 if y < 1930 else (2 if y < 1970 else 3)); var alto := int(h.l) >= 5; var loja: bool = h.k != "casa"; var lg := nivel < 2
	# chão
	var verde: Color = _um(r, VERDE); var base := "grama"
	if alto or loja: base = "calcada" if y >= 1900 else "terra"
	elif r.randf() < [0.62, 0.22, 0.06][rd]: base = "terra"
	var cb: Color = verde if base == "grama" else (Color(0.86, 0.76, 0.66) if base == "terra" else Color(0.80, 0.78, 0.74)); var al := [0.20, 0.09, 0.06][nivel] as float
	m.T = Transform3D.IDENTITY; var mb: String = {"grama": "grama_lote", "terra": "terra_lote"}.get(base, base)
	for s in P: var x0: float = s.x * E; var z0: float = s.y * E; var t := 0.94 + 0.12 * fmod(absf(sin(s.x * 12.9 + s.y * 78.2)) * 437.5, 1.0) if base == "terra" else 1.0; m.quad(mb, _pe(x0, z0 + E, al), _pe(x0 + E, z0 + E, al), _pe(x0 + E, z0, al), _pe(x0, z0, al), Color(cb.r * t, cb.g * t, cb.b * t), x0, -z0)
	# beiradas do terreno
	var R := {}
	for s in P:
		for k in 4:
			var d: Vector2i = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)][k]; if P.has(s + d): continue
			var o := _viz(s + d, v, por, dono); if o and o < int(h.id): continue # o vizinho já fez este muro
			var mx: Vector3 = _meio(s) + Vector3(d.x, 0, d.y) * E / 2; var q: Vector3 = h.inv * mx
			if absf(q.x) < h.w / 2 + 1.1 and q.z > -h.p - 0.6 and q.z < 0.6: continue # a parede da casa fecha este lado
			if o: # parede do vizinho colada aqui
				var viz: Dictionary = {}; for c in v.casas: if int(c.id) == o: viz = c; break
				if not viz.is_empty(): var q2: Vector3 = viz.inv * mx; if absf(q2.x) < viz.w / 2 + 1.1 and q2.z > -viz.p - 0.6 and q2.z < 0.6: continue
			var ch := [k, (s.x if k < 2 else s.y), 1 if q.z > 0.6 else 0]; R.get_or_add(ch, []).append(s.y if k < 2 else s.x)
	var est := _estilo(r, ep, rd, alto, loja); var portao := false; var baixo := est.duplicate(); baixo.h = minf(float(est.h), 1.0); baixo.telha = false; baixo.capa = est.get("capa", Color("#cbbfa8"))
	var chaves := R.keys(); chaves.sort_custom(_frente_antes) # frente primeiro: o portão é dela
	for ch in chaves:
		var l: Array = R[ch]; l.sort(); var i0 := 0
		for n in l.size(): if n == l.size() - 1 or l[n + 1] != l[n] + 1:
			var k: int = ch[0]; var c: float = (ch[1] + (1 if k in [0, 2] else 0)) * E + (-0.16 if k in [0, 2] else 0.16); var a0: float = l[i0] * E; var a1: float = (l[n] + 1) * E
			var A := Vector2(c, a0) if k < 2 else Vector2(a0, c); var B := Vector2(c, a1) if k < 2 else Vector2(a1, c); var abre := not portao and a1 - a0 > 5.0; portao = portao or abre; _fecha(m, A, B, baixo if ch[2] else est, r, nivel, abre); i0 = n + 1
	if nivel == 0 and not (ep > 1 and rd == 2): return
	_coisas(m, h, P, r, ep, rd, alto, loja, lg, nivel, base)

static func _frente_antes(a: Array, b: Array) -> bool: return a[2] > b[2]
static func _estilo(r: RandomNumberGenerator, ep: int, rd: int, alto: bool, loja: bool) -> Dictionary:
	if alto: return {t = "viva" if r.randf() < 0.5 else "muro", mat = "cal", c = Color("#e8e4da"), h = 1.1, e = 0.5 if r.randf() < 0.5 else 0.2, capa = Color("#cfcac0")}
	var t: String = _um(r, [["varas", "varas", "taipa"], ["varas", "taipa", "pedra"], ["pedra", "taipa", "caiado"]][rd] if ep == 0 else ([["ripa", "ripa", "tijolo"], ["tijolo", "caiado", "ripa"], ["caiado", "viva", "tijolo"]][rd] if ep == 1 else ([["ripa", "tijolo", "bloco"], ["caiado", "viva", "branca"], ["viva", "viva", "caiado"]][rd] if ep == 2 else [["bloco", "bloco", "tijolo"], ["muro", "muro", "viva"], ["viva", "muro", "viva"]][rd])))
	if loja and t in ["viva", "branca", "varas"]: t = "tijolo"
	match t:
		"varas": return {t = t, h = r.randf_range(1.1, 1.4)}
		"ripa": return {t = t, h = r.randf_range(1.05, 1.4), c = Color("#6b4f38") if r.randf() < 0.6 else Color("#8f8578")}
		"branca": return {t = "ripa", h = 1.0, c = Color("#f2efe6")}
		"taipa": return {t = "muro", mat = "taipa", c = Color(0.92, 0.86, 0.80), h = r.randf_range(1.3, 1.7), e = 0.38, telha = true}
		"pedra": return {t = "muro", mat = "pedra", c = Color(0.86, 0.84, 0.80), h = r.randf_range(1.1, 1.5), e = 0.46, capa = Color(0.8, 0.78, 0.74)}
		"tijolo": return {t = "muro", mat = "tijolo_velho", c = Color(0.92, 0.86, 0.82), h = r.randf_range(1.4, 1.8), e = 0.24, capa = Color(0.78, 0.68, 0.62)}
		"caiado": return {t = "muro", mat = "reboco_rustico", c = Color(Color(_um(r, ["#f0eadc", "#e9d9b4", "#dfe3dc", "#e8c9b0", "#d9b27a"])), r.randf_range(0.5, 0.85)), h = r.randf_range(1.4, 1.9), e = 0.26, telha = r.randf() < 0.5, capa = Color("#cbbfa8")}
		"bloco": return {t = "muro", mat = "bloco", c = Color(0.94, 0.90, 0.86), h = r.randf_range(1.6, 2.0), e = 0.16, capa = Color("#b9a796")}
		"muro": return {t = "muro", mat = "parede", c = Color(Color(_um(r, ["#f1ede2", "#e3d9c6", "#d7dcd8", "#e6cfa8", "#c9d3c4"])), 0.85), h = r.randf_range(1.6, 2.0), e = 0.18, capa = Color("#d8d3c8")}
	return {t = "viva", h = r.randf_range(1.0, 1.6), e = 0.62, c = Color(_um(r, ["#4d6b2f", "#5a7a34", "#466430", "#6a7f38"]))}

## Fecho entre dois pontos, acompanhando o terreno em pedaços de 3 m
static func _fecha(m: Malha, A: Vector2, B: Vector2, e: Dictionary, r: RandomNumberGenerator, nivel: int, abre: bool) -> void:
	m.T = Transform3D.IDENTITY; var C := A.distance_to(B); var u := (B - A) / C; var n := maxi(1, roundi(C / E)); var vao := n / 2 if abre else -1
	for i in n:
		var a := A + u * C * i / n; var b := A + u * C * (i + 1) / n
		if i == vao and nivel: # portão de pedestre: um vão de um metro
			var g := a + u * 1.05; _trecho(m, a + u * 1.0, a, e, r, nivel); _folha(m, a + u * 1.05, u, e, nivel); a = g + u * 1.0
		_trecho(m, a, b, e, r, nivel)
static func _folha(m: Malha, p: Vector2, u: Vector2, e: Dictionary, nivel: int) -> void:
	if nivel < 2: return
	var h := minf(float(e.h), 1.3); var a := _pe(p.x, p.y, 0.08); var b := _pe(p.x + u.x, p.y + u.y, 0.08); var c := Color("#4f6f5c") if e.t == "muro" else Color("#6b4f38")
	for q in [0.12, h * 0.86]: m.barra("pintada", a + Vector3(0, q, 0), b + Vector3(0, q, 0), 0.05, c)
	for k in 6: var x := a.lerp(b, (k + 0.5) / 6.0); m.barra("pintada", x, x + Vector3(0, h, 0), 0.07, c, 0.02)
static func _trecho(m: Malha, a2: Vector2, b2: Vector2, e: Dictionary, r: RandomNumberGenerator, nivel: int) -> void:
	if a2.distance_to(b2) < 0.15: return
	var a := _pe(a2.x, a2.y); var b := _pe(b2.x, b2.y); var h: float = e.h; var d := (b - a).normalized(); var alto := Vector3(0, h, 0)
	match e.t:
		"muro":
			var s := Vector3(-d.z, 0, d.x).normalized() * float(e.e) / 2; var k := Vector3(0, -0.5, 0); var u0 := (a.x + a.z)
			m.quad(e.mat, a + s + k, b + s + k, b + s + alto, a + s + alto, e.c, u0, -0.5); m.quad(e.mat, b - s + k, a - s + k, a - s + alto, b - s + alto, e.c, u0, -0.5)
			if nivel: m.quad(e.mat, b + s + k, b - s + k, b - s + alto, b + s + alto, e.c); m.quad(e.mat, a - s + k, a + s + k, a + s + alto, a - s + alto, e.c)
			if e.get("telha", false): # capa de telha em duas águas
				var f := s * 1.7; var y := alto + Vector3(0, 0.2, 0); var c := Color(0.62, 0.50, 0.46, 0.8); m.quad("telha", a + f + alto, b + f + alto, b + y, a + y, c); m.quad("telha", b - f + alto, a - f + alto, a + y, b + y, c)
			else:
				var f := s * 1.25; var y := alto + Vector3(0, 0.07, 0); m.quad("cal", a + f + y, b + f + y, b - f + y, a - f + y, e.capa); if nivel: m.quad("cal", a + f + alto, b + f + alto, b + f + y, a + f + y, e.capa); m.quad("cal", b - f + alto, a - f + alto, a - f + y, b - f + y, e.capa)
		"viva": # cerca viva aparada, com folhas soltas de perto
			var w: float = e.e / 2; var s := Vector3(-d.z, 0, d.x).normalized(); var c: Color = e.c; var Q := [[w * 0.9, 0.0], [w, h * 0.5], [w * 0.82, h * 0.92], [w * 0.3, h], [-w * 0.3, h], [-w * 0.82, h * 0.92], [-w, h * 0.5], [-w * 0.9, 0.0]]
			var t: float = r.randf_range(0.92, 1.08); c = Color(c.r * t, c.g * t, c.b * t); if nivel == 0: Q = [Q[0], Q[2], Q[5], Q[7]]
			for k in Q.size() - 1: var p: Array = Q[k]; var q: Array = Q[k + 1]; m.quad("musgo", a + s * p[0] + Vector3(0, p[1], 0), b + s * p[0] + Vector3(0, p[1], 0), b + s * q[0] + Vector3(0, q[1], 0), a + s * q[0] + Vector3(0, q[1], 0), c.darkened(0.35) if k in [0, Q.size() - 2] else c.lightened(0.12))
			if nivel > 1:
				var S := m._s("folha_miuda"); var L2 := a.distance_to(b)
				for k in int(L2 * 11): var g := r.randf() * L2; var z := r.randf_range(-1, 1); var ny := r.randf_range(0.3, 1.0); var o := a + d * g + s * w * z + Vector3(0, h * (1.0 if absf(z) < 0.7 else ny) - 0.16, 0); m.T = Transform3D(Basis(Vector3.UP, r.randf() * TAU) * Basis(Vector3.RIGHT, r.randf_range(-0.9, 0.9)), o); Casario.folha_quad(m, "folha_miuda", r.randf_range(0.26, 0.4), Color(0.0, r.randf(), 0.95, 0.2))
				m.T = Transform3D.IDENTITY
		_: # varas fincadas ou ripas
			var c: Color = e.get("c", Color("#7d6650")); var mat := "pintada" if c.get_luminance() > 0.5 else "tabua"; var L2 := a.distance_to(b)
			if nivel == 0: m.quad(mat, a, b, b + alto, a + alto, c); m.quad(mat, b, a, a + alto, b + alto, c); return
			for q in [0.3, 0.78]: m.barra(mat, a + alto * q, b + alto * q, 0.06, c)
			var ps := 0.5 if nivel == 1 else (0.16 if e.t == "varas" else 0.19); var k := 0.0
			while k < L2: var o := a + d * k; var v := r.randf_range(0.82, 1.1) if e.t == "varas" else 1.0; m.barra(mat, o, o + Vector3(r.randf_range(-0.04, 0.04) if e.t == "varas" else 0.0, h * v, 0), 0.06 if e.t == "varas" else 0.10, c.darkened(r.randf() * 0.2), 0.06 if e.t == "varas" else 0.025); k += ps

# ---------------------------------------------------------------- o que há no quintal
static func _coisas(m: Malha, h: Dictionary, P: Dictionary, r: RandomNumberGenerator, ep: int, rd: int, alto: bool, loja: bool, lg: bool, nivel: int, base: String) -> void:
	var T: Transform3D = h.t; var oc := []; var x := {m = m, r = r, lg = lg}; var hh := absf(fmod(sin(int(h.i) * 12.9898) * 43758.5453, 1.0))
	if hh <= 0.42 and int(h.l) <= 4 and not loja: oc.append([Vector2((hh - 0.2) * 14.0, -11.5 - hh * 4.0), 1.3]) # a árvore grande de _mata()
	var cabe := func(px: float, pz: float, a: float, b: float) -> bool: # retângulo de meia largura a e meio fundo b, no espaço da casa
		if pz + b > -h.p - 0.5: return false
		for q in [Vector2(-a, -b), Vector2(a, -b), Vector2(a, b), Vector2(-a, b), Vector2.ZERO]: var g := T * Vector3(px + q.x * 1.12, 0, pz + q.y * 1.12); if not P.has(Vector2i(floori(g.x / E), floori(g.z / E))): return false
		for o in oc: if absf(o[0].x - px) < a + o[1] and absf(o[0].y - pz) < b + o[1]: return false
		return true
	var poe := func(a: float, b: float, gira := false) -> Dictionary: # procura lugar; devolve {} quando não há
		for t in 14:
			var px := r.randf_range(-11.0, 11.0); var pz := -float(h.p) - r.randf_range(0.6 + b, 15.0); var vira := gira and r.randf() < 0.5; var aa := b if vira else a; var bb := a if vira else b
			if cabe.call(px, pz, aa, bb): oc.append([Vector2(px, pz), maxf(a, b) * 0.95]); var g := T * Vector3(px, 0, pz); m.T = Transform3D(T.basis * Basis(Vector3.UP, PI / 2 if vira else 0.0), _pe(g.x, g.z, 0.07)); return {x = px, z = pz}
		return {}
	if h.frente > 1.0 and not loja: # jardim da frente: caminho até a porta e canteiros
		for s in [-1, 1]:
			var px: float = s * float(h.w) * 0.27; var g := T * Vector3(px, 0, 1.9); if not P.has(Vector2i(floori(g.x / E), floori(g.z / E))): continue
			m.T = Transform3D(T.basis, _pe(g.x, g.z, 0.07)); if r.randf() < 0.75: _flores(x, r, 1.2, 0.5)
			else: _moita(x, r, 0.55)
		var g0 := T * Vector3(0, 0, 1.7); if P.has(Vector2i(floori(g0.x / E), floori(g0.z / E))): m.T = Transform3D(T.basis, _pe(g0.x, g0.z, -0.2)); m.caixa(["terra", "tijolo", "calcada", "calcada"][ep], Vector3.ZERO, Vector3(1.2, 0.33, 3.0), Color(0.9, 0.87, 0.82), "fdetc")
	# piso atrás da casa
	if not alto and not loja and (rd > 0 or r.randf() < 0.4) and ep > 0:
		var pw := float(h.w) * r.randf_range(0.5, 0.9); var pd := r.randf_range(1.6, 3.0)
		if cabe.call(0.0, -h.p - 0.55 - pd / 2, pw / 2, pd / 2):
			oc.append([Vector2(0, -h.p - 0.55 - pd / 2), pd / 2]); var g := T * Vector3(0, 0, -h.p - 0.3 - pd / 2); m.T = Transform3D(T.basis, _pe(g.x, g.z, -0.25)); var mt: String = ["cais", "tijolo", "calcada", "porcelanato" if rd == 2 else "calcada"][ep]; m.caixa(mt, Vector3.ZERO, Vector3(pw, 0.40, pd + 0.5), Color(0.9, 0.87, 0.82), "fdetc")
	if alto: _condominio(x, poe, r, ep); return
	if loja:
		for k in 1 + r.randi() % 3: if poe.call(0.9, 0.9): if lg: m.caixa("tabua", Vector3.ZERO, Vector3(1.2, 1.0, 1.2))
		else: Ruas.caixote(m, Vector3.ZERO); Ruas.barril(m, Vector3(0.95, 0, 0.2)) if ep < 3 else Ruas.caixote(m, Vector3(0.3, 0.82, 0.1))
		return
	if ep >= 2 and rd == 2 and r.randf() < (0.75 if ep == 3 else 0.25) and poe.call(1.9, 3.3, true): _piscina(x, r)
	if nivel == 0: return
	if rd < 2 and r.randf() < 0.62 and poe.call(1.9, 1.5, true): _horta(x, r)
	if ep < 2 and r.randf() < 0.34 and poe.call(0.9, 0.9): _poco(x)
	if ep < 3 and rd < 2 and r.randf() < 0.42 and poe.call(1.5, 1.1, true): _galinheiro(x, r)
	if ep < 2 and r.randf() < 0.28 and poe.call(0.9, 0.9): m.torno("taipa", Vector3.ZERO, [Vector2(0.85, 0), Vector2(0.85, 0.5), Vector2(0.8, 0.9), Vector2(0.5, 1.3), Vector2(0, 1.45)], 8 if lg else 14, Color(0.95, 0.88, 0.8)); m.caixa("ferro", Vector3(0, 0.5, 0.78), Vector3(0.42, 0.4, 0.1), Color("#1c1815"), "fc")
	if rd < 2 and r.randf() < 0.7 and poe.call(1.8, 0.5, true): Casas.varal(x, Vector3(-1.7, 1.7, 0), Vector3(1.7, 1.7, 0))
	if ep < 2 and r.randf() < 0.35 and poe.call(0.9, 0.5, true): for k in (3 if lg else 9): m.barra("tora", Vector3(-0.8, 0.12 + (k / 4) * 0.2, (k % 4) * 0.2 - 0.3), Vector3(0.8, 0.12 + (k / 4) * 0.2, (k % 4) * 0.2 - 0.3), 0.19, Color(0.8, 0.72, 0.66))
	if ep > 1 and rd > 0 and r.randf() < 0.4 and poe.call(0.7, 0.6): m.caixa("tijolo", Vector3.ZERO, Vector3(1.2, 0.9, 0.7)); m.caixa("tijolo", Vector3(0, 0.9, -0.1), Vector3(0.9, 0.7, 0.5)); m.caixa("tijolo", Vector3(0, 1.6, -0.1), Vector3(0.4, 0.9, 0.35))
	if ep > 1 and rd == 2 and r.randf() < 0.55 and poe.call(1.7, 1.5, true): _pergola(x, r)
	if ep == 3 and rd > 0 and r.randf() < 0.55 and poe.call(1.2, 1.2): Casas.mesa(x, Vector3.ZERO, Color("#e9e4d6"), true); if lg: m.torno("cal", Vector3(0, 2.0, 0), [Vector2(1.35, 0), Vector2(0.05, 0.5)], 6, Color(Comum.FORTES[r.randi() % 7]))
	if ep > 1 and rd == 1 and r.randf() < 0.3 and poe.call(1.3, 0.8): _balanco(x)
	if rd > 0 and r.randf() < 0.7 and poe.call(1.4, 0.7, true): _flores(x, r, 1.3, 0.55)
	for k in [1, 2, 2][rd] + r.randi() % 2: if poe.call(0.9, 0.9): _fruteira(x, r, r.randf_range(1.9, 3.1), base == "terra")
	for k in 2 + r.randi() % 3: if poe.call(0.45, 0.45): _moita(x, r, r.randf_range(0.4, 0.7))
	m.T = Transform3D.IDENTITY

static func _condominio(x: Dictionary, poe: Callable, r: RandomNumberGenerator, ep: int) -> void:
	var m: Malha = x.m
	if ep > 1: for k in 1 + r.randi() % 3: if poe.call(1.15, 2.5, true): m.T = m.T * Transform3D(Basis(Vector3.UP, PI / 2), Vector3.ZERO); _carro(x, r)
	if poe.call(2.2, 1.4, true): m.caixa("cal", Vector3(0, -0.1, 0), Vector3(4.2, 0.35, 2.6), Color("#d9d4c8"), "fdetc"); m.quad("grama", Vector3(-1.95, 0.27, 1.15), Vector3(1.95, 0.27, 1.15), Vector3(1.95, 0.27, -1.15), Vector3(-1.95, 0.27, -1.15), VERDE[2]); var t0 := m.T; for k in 3: m.T = t0 * Transform3D(Basis.IDENTITY, Vector3(-1.3 + k * 1.3, 0.25, r.randf_range(-0.4, 0.4))); _moita(x, r, 0.55)
	for k in 2: if poe.call(1.0, 1.0): _fruteira(x, r, 3.0, false)
	m.T = Transform3D.IDENTITY
static func _carro(x: Dictionary, r: RandomNumberGenerator) -> void:
	var m: Malha = x.m; var c := Color(_um(r, ["#8d2f2a", "#e6e3da", "#2f4f6b", "#3a3d40", "#b7bbbd", "#c9a23a", "#3f6a5a"])); if not x.lg: Ruas.carro(m, r.randi() % 3, c); return
	m.caixa("pintada", Vector3(0, 0.3, 0), Vector3(4.2, 0.6, 1.75), c, "fdetc"); m.caixa("vidro_carro", Vector3(-0.2, 0.9, 0), Vector3(2.2, 0.5, 1.5), Color.WHITE, "fdet"); m.caixa("pintada", Vector3(-0.2, 1.4, 0), Vector3(2.1, 0.05, 1.45), c, "c")
static func _bola(x: Dictionary, r: RandomNumberGenerator, o: Vector3, t: Vector3, c: Color) -> void: Praca._bola(x.m, x.m._s("planta"), o, t, c.srgb_to_linear(), r, 3 if x.lg else 5, 6 if x.lg else 9)
static func _verde(r: RandomNumberGenerator) -> Color: return Color("#3b6128").lerp(Color("#6a8a3a"), r.randf())
static func _moita(x: Dictionary, r: RandomNumberGenerator, t: float) -> void:
	var c := _verde(r); _bola(x, r, Vector3(0, t * 0.7, 0), Vector3(t, t * 0.85, t), c); if x.lg: return
	var t0: Transform3D = x.m.T; for k in 7: var a := k * 0.9; x.m.T = t0 * Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.5), Vector3(cos(a) * t * 0.5, t * 0.35, sin(a) * t * 0.5)); Casario.folha_quad(x.m, "folha_miuda", t * 1.1, Color(0.02, r.randf(), 0.9, 0.3))
	x.m.T = t0
static func _fruteira(x: Dictionary, r: RandomNumberGenerator, h: float, seca: bool) -> void: # laranjeira, goiabeira, jabuticabeira: árvore de quintal, baixa e de copa redonda
	var m: Malha = x.m; var R := h * r.randf_range(0.36, 0.46); var f := r.randf(); var c := _verde(r); if seca: c = c.lerp(Color("#8a8a42"), 0.3)
	m.tubo("tronco", [Vector3(0, -0.2, 0), Vector3(0.05, h * 0.35, 0.03), Vector3(0, h * 0.62, 0)], [0.13, 0.085, 0.05], 5, [Color(0, f, 1, 0), Color(0.01, f, 1, 0), Color(0.03, f, 0.7, 0)])
	var o := Vector3(0, h * 0.72, 0); _bola(x, r, o, Vector3(R, R * 0.82, R), c.darkened(0.25)); if x.lg: _bola(x, r, o + Vector3(R * 0.3, R * 0.25, 0), Vector3(R * 0.8, R * 0.7, R * 0.8), c); return
	var t0 := m.T; for k in 42:
		var y := 1.0 - 1.7 * (k + 0.5) / 42; var rr := sqrt(1.0 - y * y * 0.9); var a := k * 2.39996; var d := Vector3(cos(a) * rr, y, sin(a) * rr); m.T = t0 * Transform3D(Basis(Vector3.UP, -a + PI / 2) * Basis(Vector3.RIGHT, 0.9 - y * 0.8), o + d * R * 0.78 - Vector3(0, R * 0.2, 0)); Casario.folha_quad(m, "folha_miuda", R * 0.78, Color(0.03, fmod(f + k * 0.13, 1.0), clampf(0.72 + y * 0.3, 0.4, 1.0), 0.4))
	m.T = t0; if r.randf() < 0.5: var cf := Color(_um(r, ["#e8902c", "#d8483a", "#e8c83a"])); for k in 9: var a := k * 2.4; _bola(x, r, o + Vector3(cos(a) * R * 0.95, sin(k * 1.7) * R * 0.5, sin(a) * R * 0.95), Vector3.ONE * 0.075, cf)
static func _horta(x: Dictionary, r: RandomNumberGenerator) -> void:
	var m: Malha = x.m; for k in 3:
		var z := -1.0 + k * 1.0; m.perfil("terra", [Vector2(z + 0.4, 0.0), Vector2(z + 0.28, 0.16), Vector2(z - 0.28, 0.16), Vector2(z - 0.4, 0.0)], -1.75, 1.75, Color(0.72, 0.60, 0.50)); var c: Color = Color(_um(r, ["#5d8a38", "#7ba044", "#4a7040", "#8aa858", "#6a4a5a"])); var n := 4 if x.lg else 8
		for i in n: _bola(x, r, Vector3(-1.5 + 3.0 * i / (n - 1), 0.27, z), Vector3(0.19, 0.17, 0.19) * (1.3 if x.lg else 1.0) * r.randf_range(0.8, 1.15), c)
static func _flores(x: Dictionary, r: RandomNumberGenerator, a: float, b: float) -> void:
	var m: Malha = x.m; m.caixa("terra", Vector3(0, -0.1, 0), Vector3(a * 2, 0.22, b * 2), Color(0.7, 0.58, 0.48), "fdetc"); var c1 := Color(_um(r, FLOR)); var c2 := Color(_um(r, FLOR)); var n := 6 if x.lg else 16
	for k in n: var o := Vector3(r.randf_range(-a, a) * 0.85, 0.26, r.randf_range(-b, b) * 0.8); _bola(x, r, o, Vector3.ONE * 0.24, _verde(r)); _bola(x, r, o + Vector3(0, 0.2, 0), Vector3(0.17, 0.11, 0.17), c1 if k % 2 else c2)
static func _poco(x: Dictionary) -> void:
	var m: Malha = x.m; m.torno("pedra", Vector3.ZERO, [Vector2(0.72, -0.1), Vector2(0.72, 0.75), Vector2(0.52, 0.75), Vector2(0.52, 0.3), Vector2(0, 0.3)], 8 if x.lg else 14); for s in [-1, 1]: m.caixa("tabua", Vector3(s * 0.66, 0.6, 0), Vector3(0.1, 1.4, 0.1))
	m.barra("tora", Vector3(-0.7, 1.6, 0), Vector3(0.7, 1.6, 0), 0.12); var c := Color(0.6, 0.48, 0.44, 0.8); m.quad("telha", Vector3(-0.95, 1.9, 0.7), Vector3(0.95, 1.9, 0.7), Vector3(0.95, 2.4, 0), Vector3(-0.95, 2.4, 0), c); m.quad("telha", Vector3(0.95, 1.9, -0.7), Vector3(-0.95, 1.9, -0.7), Vector3(-0.95, 2.4, 0), Vector3(0.95, 2.4, 0), c)
static func _galinheiro(x: Dictionary, r: RandomNumberGenerator) -> void:
	var m: Malha = x.m; m.caixa("tabua", Vector3(-0.7, 0.35, 0), Vector3(1.3, 1.0, 1.6), Color(0.85, 0.78, 0.7), "fdet"); m.quad("zinco_velho" if r.randf() < 0.5 else "palha", Vector3(-1.5, 1.3, 1.0), Vector3(0.1, 1.3, 1.0), Vector3(0.1, 1.75, -1.0), Vector3(-1.5, 1.75, -1.0)); m.caixa("ferro", Vector3(-0.7, 0.35, 0.8), Vector3(0.4, 0.5, 0.04), Color("#1c1815"), "f")
	for s in [-1, 1]: for z in [-0.7, 0.7]: m.caixa("tabua", Vector3(-0.7 + s * 0.55, 0, z), Vector3(0.08, 0.4, 0.08))
	if x.lg: return
	for q in [[Vector3(0, 0, 0.95), Vector3(1.5, 0, 0.95)], [Vector3(1.5, 0, 0.95), Vector3(1.5, 0, -0.95)], [Vector3(1.5, 0, -0.95), Vector3(0, 0, -0.95)]]: for k in 7: var o: Vector3 = (q[0] as Vector3).lerp(q[1], k / 6.0); m.barra("tabua", o, o + Vector3(0, 0.9, 0), 0.04); if k == 0: m.barra("tabua", q[0] + Vector3(0, 0.85, 0), q[1] + Vector3(0, 0.85, 0), 0.04)
	for k in 3: _bola(x, r, Vector3(r.randf_range(0.2, 1.3), 0.2, r.randf_range(-0.7, 0.7)), Vector3(0.13, 0.12, 0.18), Color(_um(r, ["#efe8dc", "#8a4a2a", "#2c2622"])))
static func _pergola(x: Dictionary, r: RandomNumberGenerator) -> void:
	var m: Malha = x.m; var c := Color("#8a6a50") if r.randf() < 0.6 else Color("#efeae0"); var mt := "tabua" if c.get_luminance() < 0.5 else "pintada"; m.caixa("cais", Vector3(0, -0.15, 0), Vector3(3.4, 0.25, 2.9), Color(0.92, 0.88, 0.82), "fdetc")
	for a in [-1.5, 1.5]: for b in [-1.2, 1.2]: m.caixa(mt, Vector3(a, 0, b), Vector3(0.14, 2.3, 0.14), c, "fdet")
	for b in [-1.2, 1.2]: m.barra(mt, Vector3(-1.75, 2.35, b), Vector3(1.75, 2.35, b), 0.14, c)
	for k in (5 if x.lg else 10): var a := -1.6 + 3.2 * k / (4 if x.lg else 9); m.barra(mt, Vector3(a, 2.47, -1.5), Vector3(a, 2.47, 1.5), 0.07, c, 0.12)
	for k in 3 if x.lg else 9: _bola(x, r, Vector3(r.randf_range(-1.5, 1.5), 2.55, r.randf_range(-1.3, 1.3)), Vector3(0.5, 0.16, 0.45), _verde(r))
	m.caixa("tabua", Vector3(0, 0.1, 0), Vector3(1.5, 0.72, 0.8), Color(0.9, 0.82, 0.74), "fdetc")
static func _balanco(x: Dictionary) -> void:
	var m: Malha = x.m; var c := Color("#c8473a"); for s in [-1, 1]: for z in [-0.7, 0.7]: m.barra("pintada", Vector3(s * 1.2, 0, z), Vector3(s * 1.1, 2.1, 0), 0.07, c)
	m.barra("pintada", Vector3(-1.15, 2.1, 0), Vector3(1.15, 2.1, 0), 0.07, c); for s in [-0.5, 0.5]: m.caixa("tabua", Vector3(s, 0.45, 0), Vector3(0.45, 0.05, 0.22)); for q in [-0.2, 0.2]: m.barra("ferro", Vector3(s + q, 0.48, 0), Vector3(s + q, 2.1, 0), 0.02, Color("#8d9396"))
static func _piscina(x: Dictionary, r: RandomNumberGenerator) -> void: # meio comprimento 3,1 em z
	var m: Malha = x.m; var P := []; var tipo := r.randi() % 3; var n := 24
	if tipo == 0: for k in n: var a := TAU * k / n; P.append(Vector2(cos(a) * (1.45 + 0.28 * sin(a * 2.0 + 0.6)), sin(a) * 2.6)) # feijão
	else: for q in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]: for k in 6: var a := atan2(q.y, q.x) - PI / 4 + PI / 2 * k / 5.0; P.append(Vector2(q.x * 1.0, q.y * 2.15) + Vector2(cos(a), sin(a)) * 0.45)
	n = P.size(); var c := Color("#e9e2d2") if r.randf() < 0.6 else Color("#c9a98a")
	for k in n:
		var a: Vector2 = P[k]; var b: Vector2 = P[(k + 1) % n]; var A := a * (1.0 + 0.55 / a.length()); var B := b * (1.0 + 0.55 / b.length()); m.quad("cais", Vector3(A.x, 0.16, A.y), Vector3(a.x, 0.16, a.y), Vector3(b.x, 0.16, b.y), Vector3(B.x, 0.16, B.y), c); m.quad("cais", Vector3(B.x, -0.3, B.y), Vector3(A.x, -0.3, A.y), Vector3(A.x, 0.16, A.y), Vector3(B.x, 0.16, B.y), c.darkened(0.15))
		m.tri("piscina", Vector3(0, 0.10, 0), Vector3(a.x, 0.10, a.y), Vector3(b.x, 0.10, b.y), Vector3.UP)
	if x.lg: return
	for s in [-0.7, 0.7]: m.caixa("pintada", Vector3(2.15, 0.28, s), Vector3(1.6, 0.06, 0.55), Color("#f2efe6")); m.caixa("pintada", Vector3(2.75, 0.3, s), Vector3(0.5, 0.35, 0.55), Color("#f2efe6")); m.caixa("tabua", Vector3(2.15, 0.05, s), Vector3(1.3, 0.22, 0.4))

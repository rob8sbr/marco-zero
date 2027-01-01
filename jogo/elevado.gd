class_name Elevado
## Viaduto de avenida: duas pistas por cima do cruzamento, com rampas. Quem diz onde ele fica são as regras (`listaVd()` em regras/viaduto.js).
## v = {h, a, b, m, f (1 pilares, 2 tabuleiro sem acabamento, 3 pronto), y (ano da obra), x (cruzamentos)}. Medidas em metros ao longo da avenida.
const MEIA := 5.0; const ALTO := 6.3; const RAMPA := 48.0; const ABERTO := 3.3 ## daqui para cima não há parede até o chão
static func ini(v: Dictionary) -> float: return v.a * Mapa.L
static func fim(v: Dictionary) -> float: return (v.b + 1) * Mapa.L
static func ponto(v: Dictionary, s: float, l: float) -> Vector2: var p: float = v.m * Mapa.L + l; return Vector2(s, p) if v.h else Vector2(p, s)
static func sobe(v: Dictionary, s: float) -> float: # altura do tabuleiro sobre a linha das duas pontas
	var a := ini(v); var b := fim(v); return ALTO * smoothstep(0.0, 1.0, clampf((s - a) / RAMPA, 0.0, 1.0)) * smoothstep(0.0, 1.0, clampf((b - s) / RAMPA, 0.0, 1.0))
static func alto(v: Dictionary, s: float) -> float:
	var a := ini(v); var b := fim(v); var p := ponto(v, a, 0.0); var q := ponto(v, b, 0.0); var c := ponto(v, s, 0.0); var base := lerpf(Mapa.sobre(p.x, p.y), Mapa.sobre(q.x, q.y), clampf((s - a) / (b - a), 0.0, 1.0)); return maxf(base + sobe(v, s), Mapa.sobre(c.x, c.y)) + 0.14
static func faz(v: Dictionary) -> Malha:
	var m := Malha.new(); var a := ini(v); var b := fim(v); var n := int((b - a) / 3.0); var C := Color(1.0, 0.98, 0.94) if v.y < 1962 else Color(0.86, 0.87, 0.87); var velho: bool = v.y < 1962; var pronto: bool = v.f == 3
	var P := func(s: float, l: float, y: float) -> Vector3: var q := ponto(v, s, l); return Vector3(q.x, alto(v, s) + y, q.y)
	var chao := func(s: float, l: float) -> Vector3: var q := ponto(v, s, l); return Vector3(q.x, Mapa.sobre(q.x, q.y) + 0.1, q.y)
	var cruz: Array = v.x.map(func(z): return int(z))
	for k in n: # tabuleiro
		if v.f < 2: break
		var s0 := a + k * 3.0; var s1 := s0 + 3.0; var h0: float = P.call(s0, 0, 0).y - chao.call(s0, 0.0).y; var h1: float = P.call(s1, 0, 0).y - chao.call(s1, 0.0).y
		if pronto: _face(m, "asfalto", [P.call(s0, MEIA, 0), P.call(s1, MEIA, 0), P.call(s1, -MEIA, 0), P.call(s0, -MEIA, 0)], Vector3.UP, Color.WHITE)
		else: _face(m, "concreto", [P.call(s0, MEIA, 0), P.call(s1, MEIA, 0), P.call(s1, -MEIA, 0), P.call(s0, -MEIA, 0)], Vector3.UP, C)
		var livre := minf(h0, h1) > ABERTO; var gr := 1.15
		for l in [-1.0, 1.0]:
			var fora: Vector3 = P.call(s0, l, 0) - P.call(s0, 0.0, 0); fora.y = 0
			if livre: _face(m, "concreto", [P.call(s0, MEIA * l, 0), P.call(s1, MEIA * l, 0), P.call(s1, MEIA * l, -gr), P.call(s0, MEIA * l, -gr)], fora, C)
			else: _face(m, "concreto", [P.call(s0, MEIA * l, 0), P.call(s1, MEIA * l, 0), chao.call(s1, MEIA * l) - Vector3(0, 0.6, 0), chao.call(s0, MEIA * l) - Vector3(0, 0.6, 0)], fora, C * Color(0.96, 0.96, 0.96))
		if livre:
			_face(m, "concreto", [P.call(s0, MEIA, -gr), P.call(s1, MEIA, -gr), P.call(s1, -MEIA, -gr), P.call(s0, -MEIA, -gr)], Vector3.DOWN, C * Color(0.8, 0.8, 0.8))
			for l in [-2.6, 0.0, 2.6]: m.barra("concreto", P.call(s0, l, -gr - 0.25), P.call(s1, l, -gr - 0.25), 0.6, C, 0.6) # vigas
		var ant: float = P.call(s0 - 3.0, 0, 0).y - chao.call(s0 - 3.0, 0.0).y; var dep: float = P.call(s1 + 3.0, 0, 0).y - chao.call(s1 + 3.0, 0.0).y # encontro: a parede que fecha a rampa
		if livre and minf(ant, h0) <= ABERTO: _face(m, "concreto", [P.call(s0, MEIA, 0), P.call(s0, -MEIA, 0), chao.call(s0, -MEIA), chao.call(s0, MEIA)], P.call(s0 + 1, 0, 0) - P.call(s0, 0, 0), C)
		if livre and minf(dep, h1) <= ABERTO: _face(m, "concreto", [P.call(s1, MEIA, 0), P.call(s1, -MEIA, 0), chao.call(s1, -MEIA), chao.call(s1, MEIA)], P.call(s1 - 1, 0, 0) - P.call(s1, 0, 0), C)
		if not pronto: continue
		for l in [-1.0, 1.0]: # guarda: balaústres nos antigos, mureta inclinada nos modernos
			var e: float = (MEIA - 0.16) * l
			if velho:
				m.barra("concreto", P.call(s0, e, 0.12), P.call(s1, e, 0.12), 0.34, C, 0.24); m.barra("concreto", P.call(s0, e, 0.98), P.call(s1, e, 0.98), 0.36, C, 0.16); m.barra("concreto", P.call(s0, e, 0.1), P.call(s0, e, 1.12), 0.42, C)
				for j in range(1, 6): m.barra("concreto", P.call(s0 + j * 0.5, e, 0.2), P.call(s0 + j * 0.5, e, 0.92), 0.15, C)
			else: m.barra("concreto", P.call(s0, e, 0.4), P.call(s1, e, 0.4), 0.26, C, 0.86); m.barra("aluminio", P.call(s0, e, 1.02), P.call(s1, e, 1.02), 0.09, Color("#aab0b3")); m.barra("aluminio", P.call(s0, e, 0.8), P.call(s0, e, 1.02), 0.07, Color("#aab0b3"))
			m.barra("cal", P.call(s0, 4.55 * l, 0.012), P.call(s1, 4.55 * l, 0.012), 0.12, Color(0.94, 0.94, 0.9), 0.01)
		m.barra("concreto", P.call(s0, 0, 0.14), P.call(s1, 0, 0.14), 0.36, C, 0.34) # separador das duas mãos
		if k % 8 == 4: # postes no separador
			var o: Vector3 = P.call(s0, 0.0, 0.3); var d: Vector3 = (P.call(s0, 1.0, 0) - P.call(s0, 0.0, 0)) * 0.9
			if velho: Ruas.poste_antigo(m, o)
			else: for g in [1.0, -1.0]: Ruas.poste_novo(m, o, d * g)
	for s in range(int(v.a), int(v.b) + 1): # pilares no meio, longe da rua que passa embaixo
		var c := (s + 0.5) * Mapa.L
		for z in ([-4.6, 4.6] if cruz.has(s) else [0.0]):
			if z != 0.0 and (cruz.has(int(s + signf(z)))): continue
			if z == 0.0 and (cruz.has(s - 1) or cruz.has(s + 1)): continue
			var t := c + float(z) * 1.28; var g: Vector3 = chao.call(t, 0.0); var h: float = P.call(t, 0.0, -1.75).y - g.y
			if h < ABERTO - 1.4: continue
			for l in [-2.3, 2.3]: var q: Vector3 = chao.call(t, l); m.torno("concreto", q - Vector3(0, 0.5, 0), [Vector2(0.62, 0), Vector2(0.5, h - 0.2), Vector2(0.72, h + 0.1)], 14, C)
			var A: Vector3 = chao.call(t, -MEIA + 0.5); var B: Vector3 = chao.call(t, MEIA - 0.5); A.y = g.y + h; B.y = A.y; m.barra("concreto", A, B, 1.3, C, 0.7)
	if not pronto: # andaimes e cavaletes da obra
		for k in int((b - a) / 6.0):
			var s := a + k * 6.0 + 3.0; var h: float = P.call(s, 0, 0).y - chao.call(s, 0.0).y
			for l in [-3.6, 3.6]: var q: Vector3 = chao.call(s, l); m.barra("tabua", q, q + Vector3(0, maxf(h - 1.2, 0.9), 0), 0.14, Color(0.9, 0.78, 0.6)); var q2: Vector3 = chao.call(s + 6.0, l); m.barra("tabua", q + Vector3(0, 0.3, 0), q2 + Vector3(0, maxf(h - 1.4, 0.8), 0), 0.1, Color(0.9, 0.78, 0.6))
		for s in [a + 1.0, b - 1.0]: m.barra("tabua_pintada" if Materiais.M.has("tabua_pintada") else "tabua", chao.call(s, -MEIA) + Vector3(0, 1.0, 0), chao.call(s, MEIA) + Vector3(0, 1.0, 0), 0.08, Color("#d8452c"), 0.3)
	# o meio da avenida embaixo do vão é calçado
	for k in n: var s0 := a + k * 3.0; var i := int(s0 / Mapa.L); if not cruz.has(i) and P.call(s0, 0, 0).y - chao.call(s0, 0.0).y > ABERTO - 0.4: _face(m, "cais", [chao.call(s0, 2.7), chao.call(s0 + 3.0, 2.7), chao.call(s0 + 3.0, -2.7), chao.call(s0, -2.7)], Vector3.UP, Color.WHITE)
	return m
static func _face(m: Malha, mat: String, Q: Array, n: Vector3, c: Color) -> void: # quatro cantos em volta; a ordem é acertada pela direção de fora
	if (Q[1] - Q[0]).cross(Q[2] - Q[0]).dot(n) < 0.0: Q = [Q[3], Q[2], Q[1], Q[0]]
	m.quad(mat, Q[0], Q[1], Q[2], Q[3], c)

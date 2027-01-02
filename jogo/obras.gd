class_name Obras
## Fortes, portos, fábricas, minas, transporte, energia, água, roça, feiras e esportes: um desenho para cada construção.
## Usa as peças de publicos.gd. O lote vai de z = 0 (frente) a z = -P (fundo).
const T := Color(1.5, 1.28, 1.05)  ## madeira clara
const TM := Color(1.05, 0.88, 0.72)
const CON := Color(1.1, 1.1, 1.07)
const PEDRA := Color("#e2d8c6")
const BRANCO := Color("#f4efe3")
const FERRO := Color("#24292b")
const GRAMA := Color(0.85, 0.95, 0.75)
static func constroi(x: Dictionary, k: String) -> void: Callable(Obras, "_" + k).call(x)
static func bl(x: Dictionary, o: Vector3, w: float, p: float, h: float, f: Array, op := {}) -> void: Publicos.bl(x, o, w, p, h, f, op)
static func tel(x: Dictionary, o: Vector3, w: float, p: float, t: String, op := {}) -> void: Publicos.tel(x, o, w, p, t, op)
static func piso(x: Dictionary, mat: String, o: Vector3, w: float, p: float, c := Color.WHITE, y := 0.05) -> void: Publicos.piso(x, mat, o, w, p, c, y)

# ================================================================ peças
static func vira(a: Array, sim: bool) -> Array: # inverte a ordem dos cantos, para a face olhar para o outro lado
	if sim: a.reverse()
	return a
static func telheiro(x: Dictionary, o: Vector3, w: float, p: float, h: float, n: int, op := {}) -> void: # telhado sobre esteios, sem paredes
	var m: Malha = x.m; var mt: String = op.get("mat", "tabua"); var c: Color = op.get("cp", T); var e: float = op.get("e", 0.24); var np := maxi(2, int(p / 4.5) + 1)
	for i in n: for j in np: m.caixa(mt, o + Vector3(lerpf(-w / 2 + 0.3, w / 2 - 0.3, float(i) / (n - 1)), 0, lerpf(-0.3, -p + 0.3, float(j) / (np - 1))), Vector3(e, h, e), c, "fdet")
	for z in [-0.3, -p + 0.3]: m.barra(mt, o + Vector3(-w / 2, h - 0.1, z), o + Vector3(w / 2, h - 0.1, z), e, c)
	tel(x, o + Vector3(0, h, 0), w, p, op.get("teto", "duas"), op)
static func canhao(x: Dictionary, o: Vector3, giro := 0.0, e := 1.0) -> void: # boca para +x
	if x.cx: return
	var m: Malha = x.m; var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, giro).scaled(Vector3.ONE * e), o); var n := 6 if x.lg else 12; var c := Color("#24282a").srgb_to_linear(); m.tubo("ferro", [Vector3(-1.0, 0.72, 0), Vector3(-0.8, 0.74, 0), Vector3(0.2, 0.82, 0), Vector3(1.4, 0.92, 0), Vector3(1.5, 0.93, 0)], [0.12, 0.25, 0.21, 0.15, 0.19], n, [c, c, c, c, c])
	for s in [-1, 1]: m.caixa("tabua", Vector3(-0.2, 0.2, s * 0.32), Vector3(1.5, 0.5, 0.14), TM); if not x.lg: for X in [-0.7, 0.4]: Veiculos.roda(m, Vector3(X, 0.24, s * 0.44), 0.24, "tabua", Veiculos.TAB, 4)
	m.T = t0
static func agua(x: Dictionary, o: Vector3, w: float, p: float) -> void: x.m.quad("espelho", o + Vector3(-w / 2, 0, 0), o + Vector3(w / 2, 0, 0), o + Vector3(w / 2, 0, -p), o + Vector3(-w / 2, 0, -p))
static func tanque(x: Dictionary, o: Vector3, R: float, h: float, mat := "concreto", c := CON, cheio := true) -> void:
	var N := 12 if x.lg else 30; x.m.torno(mat, o, [Vector2(R, -0.3), Vector2(R, h), Vector2(R - 0.3, h), Vector2(R - 0.3, h - 0.5)], N, c); if cheio: x.m.torno("espelho", o + Vector3(0, h - 0.5, 0), [Vector2(R - 0.28, 0), Vector2(0, 0.001)], N)
static func roda_dagua(x: Dictionary, o: Vector3, R: float) -> void: # eixo em z
	var m: Malha = x.m; var n := 12
	for z in [-0.5, 0.5]: for k in n: var a := TAU * k / n; var b := TAU * (k + 1) / n; m.barra("tabua", o + Vector3(cos(a) * R, sin(a) * R, z), o + Vector3(cos(b) * R, sin(b) * R, z), 0.16, TM); if k % 2 == 0 and not x.cx: m.barra("tabua", o + Vector3(0, 0, z), o + Vector3(cos(a) * R, sin(a) * R, z), 0.13, TM)
	for k in n: var a := TAU * k / n; m.quad("tabua", o + Vector3(cos(a) * R * 1.08, sin(a) * R * 1.08, 0.5), o + Vector3(cos(a) * R * 1.08, sin(a) * R * 1.08, -0.5), o + Vector3(cos(a) * R * 0.82, sin(a) * R * 0.82, -0.5), o + Vector3(cos(a) * R * 0.82, sin(a) * R * 0.82, 0.5), TM); m.quad("tabua", o + Vector3(cos(a) * R * 0.82, sin(a) * R * 0.82, 0.5), o + Vector3(cos(a) * R * 0.82, sin(a) * R * 0.82, -0.5), o + Vector3(cos(a) * R * 1.08, sin(a) * R * 1.08, -0.5), o + Vector3(cos(a) * R * 1.08, sin(a) * R * 1.08, 0.5), TM)
	m.barra("tabua", o + Vector3(0, 0, -1.0), o + Vector3(0, 0, 1.0), 0.3, TM)
static func monte(x: Dictionary, o: Vector3, R: float, h: float, mat := "terra", c := Color.WHITE) -> void: x.m.torno(mat, o, [Vector2(R, -0.1), Vector2(R * 0.72, h * 0.36), Vector2(R * 0.4, h * 0.76), Vector2(R * 0.15, h), Vector2(0, h)], 9 if x.lg else 15, c)
static func trilho(x: Dictionary, a: Vector3, b: Vector3) -> void:
	var m: Malha = x.m; var u := (b - a).normalized(); var s := u.cross(Vector3.UP); var L := a.distance_to(b); m.quad("rocha", a - s * 1.7 + Vector3(0, 0.06, 0), a + s * 1.7 + Vector3(0, 0.06, 0), b + s * 1.7 + Vector3(0, 0.06, 0), b - s * 1.7 + Vector3(0, 0.06, 0), Color(0.85, 0.82, 0.78)); for q in [-0.72, 0.72]: m.barra("ferro", a + s * q + Vector3(0, 0.26, 0), b + s * q + Vector3(0, 0.26, 0), 0.08, Color("#8a7a70"), 0.14)
	if not x.lg: for i in int(L / 0.8): var o := a + u * (i * 0.8 + 0.4) + Vector3(0, 0.14, 0); m.barra("tabua", o - s * 1.1, o + s * 1.1, 0.2, TM, 0.12)
static func paus(x: Dictionary, a: Vector3, b: Vector3, h := 2.6) -> void: # paliçada
	var L := a.distance_to(b); var n := int(L / (0.9 if x.lg else 0.34)); for i in n + 1: var o := a.lerp(b, float(i) / maxi(1, n)); x.m.torno("tabua", o + Vector3(0, -0.3, 0), [Vector2(0.17 if not x.lg else 0.3, 0), Vector2(0.15 if not x.lg else 0.28, h + 0.1 + 0.12 * (i % 3)), Vector2(0, h + 0.5 + 0.12 * (i % 3))], 5, T)
static func grua(x: Dictionary, o: Vector3, h: float, L: float, giro: float, c := Color("#c99a3a")) -> void: # guindaste de lança
	var m: Malha = x.m; var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, giro), o); m.caixa("ferro", Vector3.ZERO, Vector3(2.4, 1.6, 2.4), FERRO); m.caixa("tabua_pintada", Vector3(-0.3, 1.6, 0), Vector3(2.6, 2.2, 2.0), c); var p := Vector3(L, h, 0); for z in [-0.6, 0.6]: m.barra("ferro", Vector3(0.9, 2.2, z), p, 0.2, c); if not x.cx: for k in 6: m.barra("ferro", Vector3(0.9, 2.2, z).lerp(p, k / 6.0), Vector3(0.9, 2.2, -z).lerp(p, (k + 1) / 6.0), 0.09, c)
	m.barra("ferro", Vector3(-1.2, 3.8, 0), p, 0.06, FERRO); m.barra("ferro", p, p - Vector3(0, h * 0.6, 0), 0.05, FERRO); m.caixa("tabua", p - Vector3(0, h * 0.6 + 1.0, 0), Vector3(1.2, 1.0, 1.2), T); m.T = t0
static func galp(x: Dictionary, o: Vector3, w: float, p: float, h: float, f: Array, op := {}) -> void: # galpão de empena para a frente
	Publicos.base(x, o, w, p, 0.35); bl(x, o, w, p, h, f, op); tel(x, o + Vector3(0, h, 0), w, p, op.get("teto", "frente"), op)
static func rodape(x: Dictionary, o: Vector3, w: float, p: float) -> void: x.m.caixa("tabua", o + Vector3(0, -0.6, -p / 2), Vector3(w, 0.9, p), T, "fdetc") # tablado de madeira
static func antigo(x: Dictionary) -> Dictionary: return {par = "tijolo_velho", c = Color.WHITE, arco = 0.5} if x.ano > 1845 else {par = "pedra", c = Color.WHITE, arco = 0.25}

# ================================================================ fortes
static func cortina(x: Dictionary, a: Vector3, b: Vector3, h: float, par := "pedra", porta := false, ameia := true) -> void: # muralha inclinada com passadiço; por fora fica à direita de quem vai de a para b
	var m: Malha = x.m; var L := a.distance_to(b); var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, atan2(-(b - a).z, (b - a).x)), (a + b) / 2)
	m.quad(par, Vector3(-L / 2, -1.6, 1.0), Vector3(L / 2, -1.6, 1.0), Vector3(L / 2, h, 0), Vector3(-L / 2, h, 0)); m.quad(par, Vector3(L / 2, -0.2, -2.6), Vector3(-L / 2, -0.2, -2.6), Vector3(-L / 2, h - 1.0, -2.6), Vector3(L / 2, h - 1.0, -2.6)); m.quad("cantaria", Vector3(-L / 2, h - 1.0, -0.8), Vector3(L / 2, h - 1.0, -0.8), Vector3(L / 2, h - 1.0, -2.6), Vector3(-L / 2, h - 1.0, -2.6), Color("#d8cfc0")); m.caixa(par, Vector3(0, h - 1.05, -0.45), Vector3(L, 1.05, 0.9), Color.WHITE, "tde"); m.caixa("cantaria", Vector3(0, h - 0.12, -0.4), Vector3(L, 0.2, 1.1), PEDRA)
	if ameia and not x.cx: var n := maxi(1, int(L / 2.6)); for i in n: m.caixa(par, Vector3(-L / 2 + L * (i + 0.5) / n, h, -0.45), Vector3(L / n * 0.58, 0.8, 0.8))
	if porta: m.caixa("cantaria", Vector3(0, 0, 0.7), Vector3(4.2, h + 0.9, 1.2), PEDRA); m.caixa("pintada", Vector3(0, 0, 1.28), Vector3(2.5, minf(3.3, h - 0.6), 0.1), Color("#4a2e1c")); Publicos.frontao(x, Vector3(0, h + 0.9, 1.3), 4.4, 1.0, PEDRA, "cantaria", 1.2)
	m.T = t0
static func muralha(x: Dictionary, pts: Array, h: float, par := "pedra", porta := -1) -> void: # polígono fechado, no sentido que deixa o lado de fora à direita
	for i in pts.size(): cortina(x, pts[i], pts[(i + 1) % pts.size()], h, par, i == porta)
static func estrela(x: Dictionary, c: Vector3, n: int, R: float, h: float, par := "pedra", fosso := false) -> void: # baluartes em ponta; a primeira cortina olha para a rua
	var pts := []
	for k in n:
		var a := PI / 2 + PI / n + TAU * k / n; var d := func(ang: float, r: float) -> Vector3: return c + Vector3(cos(ang), 0, sin(ang)) * r
		pts.append(d.call(a - 0.34 * 4.0 / n, R * 0.66)); pts.append(d.call(a - 0.26 * 4.0 / n, R * 0.80)); pts.append(d.call(a, R)); pts.append(d.call(a + 0.26 * 4.0 / n, R * 0.80)); pts.append(d.call(a + 0.34 * 4.0 / n, R * 0.66))
	pts.reverse()
	for i in pts.size(): var a: Vector3 = pts[i]; var b: Vector3 = pts[(i + 1) % pts.size()]; var me := (a + b) / 2; cortina(x, a, b, h, par, me.z > c.z + R * 0.3 and absf(me.x - c.x) < R * 0.12)
	for k in n: # guarita na ponta e canhões no baluarte
		var a := PI / 2 + PI / n + TAU * k / n; var u := Vector3(cos(a), 0, sin(a)); x.m.torno("cantaria", c + u * R * 0.985 + Vector3(0, h - 0.8, 0), [Vector2(0.2, -1.2), Vector2(0.85, 0), Vector2(0.85, 2.2), Vector2(1.05, 2.3), Vector2(0.5, 2.9), Vector2(0, 3.2)], 6 if x.lg else 10, BRANCO); x.m.torno(par, c + u * R * 0.78, [Vector2(R * 0.13, 0), Vector2(R * 0.13, h - 1.0), Vector2(0, h - 1.0)], 8, Color.WHITE)
		for s in [-1, 1]: canhao(x, c + u * R * 0.80 + Vector3(-u.z, 0, u.x) * s * R * 0.06 + Vector3(0, h - 1.0, 0), -a - s * 0.4)
	if fosso: var N := 40; for k in N: var a := TAU * k / N; var b := TAU * (k + 1) / N; var A := Vector3(cos(a), 0, sin(a)); var B := Vector3(cos(b), 0, sin(b)); x.m.quad("espelho", c + A * R * 1.0 + Vector3(0, 0.08, 0), c + A * R * 1.12 + Vector3(0, 0.08, 0), c + B * R * 1.12 + Vector3(0, 0.08, 0), c + B * R * 1.0 + Vector3(0, 0.08, 0))
static func quartinho(x: Dictionary, o: Vector3, w: float, p: float, giro := 0.0, h := 3.6) -> void: var t0 = x.m.T; x.m.T = t0 * Transform3D(Basis(Vector3.UP, giro), o); bl(x, Vector3.ZERO, w, p, h, [Publicos.lados(w, 2.6, "x", "p"), "x", ".", "x"], {par = "reboco_rustico", c = BRANCO}); tel(x, Vector3(0, h, 0), w, p, "duas", {cob = "telha"}); x.m.T = t0
static func _forte(x: Dictionary) -> void:
	piso(x, "terra", Vector3.ZERO, x.W, x.P); var c := Vector3(0, 0, -x.P / 2); var R: float = minf(x.W, x.P) * 0.66; estrela(x, c, 4, R, 5.2); piso(x, "paralelo", c + Vector3(0, 0, R * 0.42), R * 0.84, R * 0.84, Color.WHITE, 0.09); quartinho(x, c + Vector3(0, 0, -R * 0.20), R * 0.66, 5.0); quartinho(x, c + Vector3(-R * 0.36, 0, 0.0), 6.0, 4.0, PI / 2); Publicos.bandeira(x, c + Vector3(R * 0.25, 0, R * 0.2), 12.0, Color("#a63a2a"))
static func _fortaleza(x: Dictionary) -> void: # castelo: muralha quadrada, torres redondas e torre de menagem
	piso(x, "paralelo", Vector3.ZERO, x.W, x.P); var X: float = x.W / 2 - 3.0; var A: float = -3.0; var B: float = -x.P + 3.0; var pts := [Vector3(-X, 0, A), Vector3(X, 0, A), Vector3(X, 0, B), Vector3(-X, 0, B)]; muralha(x, pts, 6.6, "pedra", 0)
	for q in pts: x.m.torno("pedra", q, [Vector2(3.4, -1.0), Vector2(2.9, 9.0), Vector2(3.3, 9.4), Vector2(3.3, 10.4), Vector2(2.7, 10.4), Vector2(2.7, 9.6), Vector2(0, 9.6)], 8 if x.lg else 18, Color.WHITE); x.m.torno("telha", q + Vector3(0, 9.7, 0), [Vector2(2.6, 0), Vector2(0, 3.4)], 10, Color(0.92, 0.84, 0.8))
	var o := Vector3(0, 0, B + 13.0); for a in 3: bl(x, o + Vector3(0, a * 4.6, 0), 11.0, 10.0, 4.6, ["xpx" if a == 0 else "xxx", "xx", "xx", "xx"], {par = "pedra", c = Color.WHITE})
	Publicos.friso(x, o + Vector3(0, 13.8, 0), 11.0, 10.0, 0.4); piso(x, "cantaria", o + Vector3(0, 13.8, 0), 11.0, 10.0, PEDRA); if not x.cx: for k in 5: for z in [0.0, -9.3]: x.m.caixa("pedra", o + Vector3(-4.6 + k * 2.3, 13.8, z - 0.35), Vector3(1.3, 1.0, 0.7))
	Publicos.bandeira(x, o + Vector3(0, 13.8, -5.0), 7.0, Color("#a63a2a")); quartinho(x, Vector3(-X + 5.4, 0, -x.P * 0.42), 9.0, 4.4, PI / 2); for s in [-1, 1]: for k in 2: canhao(x, Vector3(s * (6.0 + k * 4.0), 5.6, A - 1.6), -PI / 2)
static func meialua(x: Dictionary, c: Vector3, R: float, h: float, par := "pedra", n := 5) -> void: # bateria curva virada para o fundo do lote
	var N := 10; var pts := []; for k in N + 1: var a := PI + PI * k / N; pts.append(c + Vector3(cos(a) * R, 0, sin(a) * R))
	pts.reverse(); for i in N: cortina(x, pts[i], pts[i + 1], h, par)
	for k in N: var a := PI + PI * k / N; var b := PI + PI * (k + 1) / N; x.m.tri("cantaria", c + Vector3(0, h - 1.04, 0), c + Vector3(cos(a) * R * 0.96, h - 1.04, sin(a) * R * 0.96), c + Vector3(cos(b) * R * 0.96, h - 1.04, sin(b) * R * 0.96), Vector3.UP, Color("#d8cfc0"))
	x.m.quad(par, c + Vector3(-R, -0.3, 0), c + Vector3(R, -0.3, 0), c + Vector3(R, h - 1.04, 0), c + Vector3(-R, h - 1.04, 0)); for k in n: var a := PI + PI * (k + 0.5) / n; canhao(x, c + Vector3(cos(a) * (R - 2.0), h - 1.0, sin(a) * (R - 2.0)), -a, 1.15)
static func _fortemar(x: Dictionary) -> void:
	piso(x, "terra", Vector3.ZERO, x.W, x.P); var R: float = minf(x.W * 0.46, x.P - 9.0); var c := Vector3(0, 0, -x.P + R + 0.8); meialua(x, c, R, 5.0); piso(x, "cantaria", c + Vector3(0, 3.9, 5.0), R * 2, 5.2, Color("#d8cfc0")); cortina(x, c + Vector3(-R, 0, 5.0), c + Vector3(R, 0, 5.0), 4.4, "pedra", true); for s in [-1, 1]: cortina(x, c + Vector3(s * R, 0, 5.0 if s > 0 else 0.0), c + Vector3(s * R, 0, 0.0 if s > 0 else 5.0), 4.8)
	quartinho(x, c + Vector3(0, 0, 2.6), R * 0.9, 4.4, 0.0, 6.2); Publicos.bandeira(x, c + Vector3(R * 0.6, 4.0, 1.0), 9.0, Color("#a63a2a"))
static func _bateria(x: Dictionary) -> void: # parapeito baixo com canhões
	piso(x, "terra", Vector3.ZERO, x.W, x.P); var z: float = -x.P + 1.8; x.m.caixa("pedra", Vector3(0, -0.4, z - 0.6), Vector3(x.W - 1.0, 1.7, 1.4)); x.m.caixa("cantaria", Vector3(0, 1.3, z - 0.6), Vector3(x.W - 0.8, 0.2, 1.6), PEDRA); piso(x, "cais", Vector3(0, 0, z + 5.0), x.W - 1.6, 5.0, Color.WHITE, 0.09); for k in 3: canhao(x, Vector3((k - 1) * 3.4, 0.9, z + 0.8), PI / 2, 1.2); x.m.caixa("tabua", Vector3((k - 1) * 3.4, 0.05, z + 1.0), Vector3(1.8, 0.85, 3.0), T, "fdetc")
	for k in 6:
		x.m.torno("ferro", Vector3(-x.W * 0.4 + (k % 3) * 0.5, 0.05 + (k / 3) * 0.36, -1.6), [Vector2(0.05, 0), Vector2(0.22, 0.12), Vector2(0.22, 0.3), Vector2(0, 0.42)], 8, FERRO)
	quartinho(x, Vector3(x.W * 0.26, 0, -0.5), 4.4, 2.8, 0.0, 2.6)
static func _fronteira(x: Dictionary) -> void: # cinco baluartes, fosso, dois quartéis e capela
	piso(x, "grama", Vector3.ZERO, x.W, x.P, GRAMA); var c := Vector3(0, 0, -x.P / 2); var R: float = minf(x.W, x.P) * 0.44; estrela(x, c, 5, R, 6.4, "pedra", true); piso(x, "paralelo", c + Vector3(0, 0, R * 0.46), R * 0.9, R * 0.9, Color.WHITE, 0.09); for s in [-1, 1]: quartinho(x, c + Vector3(s * R * 0.42, 0, 0), R * 0.55, 5.4, -s * PI / 2, 6.4)
	quartinho(x, c + Vector3(0, 0, -R * 0.26), 7.0, 8.0, 0.0, 6.0); Publicos.bandeira(x, c + Vector3(0, 0, R * 0.2), 15.0, Color("#a63a2a")); x.m.caixa("tabua", c + Vector3(0, 0.1, R * 0.96), Vector3(3.4, 0.3, R * 0.62), T)
static func _barra(x: Dictionary) -> void: # duas linhas de canhões e farol; depois, cúpulas de aço
	piso(x, "terra", Vector3.ZERO, x.W, x.P); var R: float = minf(x.W * 0.48, x.P * 0.5); var c := Vector3(0, 0, -x.P + R + 0.6); var par := "pedra" if x.nv == 0 else "concreto"; meialua(x, c, R, 4.6, par, 0 if x.nv else 7); meialua(x, c + Vector3(0, 0, 0.6), R * 0.62, 9.0, par, 0 if x.nv else 4)
	if x.nv: for q in [[-R * 0.74, 3.6], [R * 0.74, 3.6], [0.0, 8.0]]: var o := c + Vector3(q[0] * 0.8, q[1], -R * (0.44 if q[0] else 0.34)); x.m.torno("metal", o, [Vector2(3.0, 0), Vector2(2.9, 0.8), Vector2(2.0, 1.9), Vector2(0.8, 2.4), Vector2(0, 2.5)], 12 if x.lg else 26, Color("#7d8587")); for s in [-0.6, 0.6]: x.m.tubo("ferro", [o + Vector3(s, 1.2, -1.8), o + Vector3(s, 1.9, -7.0)], [0.34, 0.24], 8, [FERRO.srgb_to_linear(), FERRO.srgb_to_linear()])
	cortina(x, c + Vector3(-R, 0, 4.0), c + Vector3(R, 0, 4.0), 5.2, par, true); farol(x, Vector3(x.W * 0.40, 0, -6.0), 19.0); quartinho(x, Vector3(-x.W * 0.22, 0, -1.0), x.W * 0.4, 5.6, 0.0, 6.0)
static func farol(x: Dictionary, o: Vector3, h: float) -> void:
	var N := 10 if x.lg else 20; for k in 4: x.m.torno("cal", o + Vector3(0, h * k / 4, 0), [Vector2(2.3 - k * 0.28, 0), Vector2(2.3 - (k + 1) * 0.28, h / 4)], N, BRANCO if k % 2 else Color("#a83a2c"))
	x.m.torno("cal", o + Vector3(0, h, 0), [Vector2(1.9, 0), Vector2(1.9, 0.3), Vector2(1.0, 0.3)], N, BRANCO); x.m.torno("vidro_antigo", o + Vector3(0, h + 0.3, 0), [Vector2(0.9, 0), Vector2(0.9, 1.7)], 10, Color(0.4, 0.55, 0.5)); x.m.torno("luz", o + Vector3(0, h + 0.5, 0), [Vector2(0.4, 0), Vector2(0.4, 1.2), Vector2(0, 1.2)], 8); x.m.torno("metal", o + Vector3(0, h + 2.0, 0), [Vector2(1.2, 0), Vector2(0.3, 0.9), Vector2(0, 1.5)], 10, Color("#a83a2c")); if not x.cx: for k in 10: var a := TAU * k / 10; x.m.barra("ferro", o + Vector3(cos(a) * 1.8, h + 0.3, sin(a) * 1.8), o + Vector3(cos(a) * 1.8, h + 1.2, sin(a) * 1.8), 0.05, FERRO)
static func _casaforte(x: Dictionary) -> void:
	piso(x, "terra", Vector3.ZERO, x.W, x.P); var X: float = x.W / 2 - 0.6; for s in [-1, 1]: paus(x, Vector3(s * 1.8, 0, -0.6), Vector3(s * X, 0, -0.6)); paus(x, Vector3(s * X, 0, -0.6), Vector3(s * X, 0, -x.P + 0.6))
	paus(x, Vector3(-X, 0, -x.P + 0.6), Vector3(X, 0, -x.P + 0.6)); var o := Vector3(0, 0, -x.P * 0.34); Publicos.base(x, o, 11.0, 8.6, 0.8); bl(x, o, 11.0, 8.6, 3.8, ["xpx", "x", "x", "x"], {par = "pedra", c = Color.WHITE}); bl(x, o + Vector3(0, 3.8, 0.35), 11.8, 9.3, 2.8, ["mmmm", "mm", "mm", "mm"], {par = "tabua", c = Color.WHITE, antiga = false}); tel(x, o + Vector3(0, 6.6, 0.35), 11.8, 9.3, "quatro"); for s in [-1, 1]: canhao(x, Vector3(s * 5.4, 0.1, -3.0), -PI / 2, 0.9)
static func _torre(x: Dictionary) -> void:
	var c := Vector3(0, 0, -x.P * 0.55); piso(x, "terra", Vector3(0, 0, -0.4), x.W - 2.0, x.P - 0.8); var m: Malha = x.m
	if x.nv == 0: # vigia de madeira
		var h := 8.0; for a in [-1, 1]: for b in [-1, 1]: m.barra("tabua", c + Vector3(a * 1.9, -0.3, b * 1.9), c + Vector3(a * 1.25, h, b * 1.25), 0.28, T)
		for k in 3: for g in 4: var B := Basis(Vector3.UP, g * PI / 2); var e := 1.9 - k * 0.22; m.barra("tabua", c + B * Vector3(-e, k * 2.6 + 0.2, e), c + B * Vector3(e - 0.2, (k + 1) * 2.6, e - 0.2), 0.14, T); m.barra("tabua", c + B * Vector3(-e, (k + 1) * 2.6, e - 0.2), c + B * Vector3(e, (k + 1) * 2.6, e - 0.2), 0.16, T)
		m.caixa("tabua", c + Vector3(0, h, 0), Vector3(3.6, 0.2, 3.6), T); for g in 4: var B := Basis(Vector3.UP, g * PI / 2); m.barra("tabua", c + B * Vector3(-1.7, h + 1.0, 1.7), c + B * Vector3(1.7, h + 1.0, 1.7), 0.12, T); m.barra("tabua", c + B * Vector3(1.6, h, 1.6), c + B * Vector3(1.6, h + 2.3, 1.6), 0.18, T)
		tel(x, c + Vector3(0, h + 2.3, 1.9), 3.8, 3.8, "quatro", {cob = "palha", inc = 0.9}); Publicos.sino(x, c + Vector3(0, h + 1.5, 0), 0.25); for k in 12: m.barra("tabua", c + Vector3(-0.3, k * 0.66, 2.05 - k * 0.055), c + Vector3(0.3, k * 0.66, 2.05 - k * 0.055), 0.08, T)
	elif x.nv <= 3: # torre de pedra: arqueiros sob o telhado, mosqueteiros com um canhão, atiradores atrás de seteiras de tijolo
		var h: float = [0.0, 9.0, 12.5, 13.5][x.nv]; var par := "pedra" if x.nv < 3 else "tijolo_velho"
		m.torno(par, c, [Vector2(3.4, -0.6), Vector2(2.7, h), Vector2(3.3, h + 0.5), Vector2(3.3, h + 1.5), Vector2(2.8, h + 1.5), Vector2(2.8, h + 0.6), Vector2(0, h + 0.6)], 10 if x.lg else 22, Color.WHITE)
		m.caixa("cantaria", c + Vector3(0, 0, 3.05), Vector3(1.7, 2.7, 0.7), PEDRA)
		m.caixa("pintada", c + Vector3(0, 0, 3.38), Vector3(1.1, 2.2, 0.1), Color("#4a2e1c"))
		if x.nv == 3: for q in [0.34, 0.67, 1.0]: m.torno("cantaria", c + Vector3(0, h * q - 0.2, 0), [Vector2(3.4 - 0.7 * q + 0.12, 0), Vector2(3.4 - 0.7 * q + 0.12, 0.35), Vector2(0, 0.35)], 10 if x.lg else 22, PEDRA)
		if not x.cx:
			for k in 8:
				var a := TAU * k / 8
				for f in ([0.6] if x.nv < 3 else [0.45, 0.8]): m.caixa("cal", c + Vector3(cos(a) * (3.3 - 0.7 * f), h * f, sin(a) * (3.3 - 0.7 * f)), Vector3(0.36, 1.1, 0.36), Color(0.05, 0.05, 0.05))
			for k in 10:
				var a := TAU * k / 10
				m.caixa(par, c + Vector3(cos(a) * 3.05, h + 1.5, sin(a) * 3.05), Vector3(0.8, 0.8, 0.8))
		if x.nv == 2: canhao(x, c + Vector3(0.4, h + 0.6, 0), 0.6); Publicos.bandeira(x, c + Vector3(-1.4, h + 0.6, 0), 5.0, Color("#a63a2a"))
		else: tel(x, c + Vector3(0, h + 3.2, 2.6), 5.2, 5.2, "quatro", {inc = 0.8}); for a in [-1, 1]: for b in [-1, 1]: m.caixa("tabua", c + Vector3(a * 1.9, h + 0.6, b * 1.9), Vector3(0.2, 2.6, 0.2), T)
		sentinelas(x, c + Vector3(0, h + 0.6, 0), 2.25, [0, 5, 3, 4][x.nv])
	elif x.nv == 4: # concreto, sacos de areia, metralhadoras e holofote
		var h := 11.0; m.caixa("concreto", c + Vector3(0, -0.6, 0), Vector3(5.0, h + 0.6, 5.0), CON); m.caixa("concreto", c + Vector3(0, h, 0), Vector3(6.6, 0.5, 6.6), CON); m.caixa("metal", c + Vector3(0, 0, 2.52), Vector3(1.2, 2.3, 0.1), Color("#4a5148"))
		for g in 4:
			var B := Basis(Vector3.UP, g * PI / 2); for f in [0.35, 0.72]: m.T = Transform3D(B, c); m.caixa("cal", Vector3(0, h * f, 2.51), Vector3(2.2, 0.35, 0.06), Color(0.05, 0.05, 0.05)); m.T = Transform3D.IDENTITY
			if not x.cx: for v in 3: for k in 7: m.T = Transform3D(B, c); m.caixa("lona" if Materiais.M.has("lona") else "terra", Vector3(-2.75 + k * 0.92 + (0.3 if v % 2 else 0.0), h + 0.5 + v * 0.27, 2.95), Vector3(0.86, 0.26, 0.46), Color("#b5a27c") * (0.92 + 0.05 * ((k + v) % 3))); m.T = Transform3D.IDENTITY
		for g in 4: # uma arma em cada lado, com escudo
			m.T = Transform3D(Basis(Vector3.UP, g * PI / 2), c + Vector3(0, h + 0.5, 0)); var fe := Color("#24282a").srgb_to_linear(); m.caixa("metal", Vector3(0, 0.8, 2.5), Vector3(1.3, 0.7, 0.06), Color("#5a6350")); m.tubo("ferro", [Vector3(0, 1.1, 1.7), Vector3(0, 1.1, 2.6), Vector3(0, 1.1, 3.7)], [0.1, 0.1, 0.05], 7, [fe, fe, fe]); m.barra("ferro", Vector3(0, 0, 1.9), Vector3(0, 1.05, 2.1), 0.08, FERRO)
		m.T = Transform3D.IDENTITY; m.barra("ferro", c + Vector3(0, h + 0.5, 0), c + Vector3(0, h + 3.0, 0), 0.16, FERRO); m.torno("metal", c + Vector3(0, h + 3.0, 0), [Vector2(0.2, 0), Vector2(0.62, 0.2), Vector2(0.62, 0.85), Vector2(0, 1.0)], 12, Color("#5a6350")); m.caixa("luz", c + Vector3(0, h + 3.22, 0.6), Vector3(0.8, 0.5, 0.08), Color.WHITE); sentinelas(x, c + Vector3(0, h + 0.5, 0), 1.35, 4)
	else: # posto de vigilância: cabine de vidro, câmeras, antenas
		var h := 15.0; m.caixa("concreto", c + Vector3(0, -0.6, 0), Vector3(2.6, h + 0.6, 2.6), CON); m.torno("concreto", c + Vector3(0, h, 0), [Vector2(1.7, -1.4), Vector2(3.9, 0), Vector2(3.9, 0.9), Vector2(0, 0.9)], 8, CON); m.torno("vidro_antigo", c + Vector3(0, h + 0.9, 0), [Vector2(3.6, 0), Vector2(4.1, 2.1)], 8, Color(0.25, 0.42, 0.48)); m.torno("concreto", c + Vector3(0, h + 3.0, 0), [Vector2(0, 0), Vector2(4.5, 0), Vector2(4.5, 0.4), Vector2(0, 0.55)], 8, Color("#e4e6e4"))
		m.barra("metal", c + Vector3(0.8, h + 3.4, 0), c + Vector3(0.8, h + 9.0, 0), 0.14, Color("#c8ccd0")); m.barra("metal", c + Vector3(-1.2, h + 3.4, 0.6), c + Vector3(-1.2, h + 6.4, 0.6), 0.08, Color("#c8ccd0")); m.torno("metal", c + Vector3(-0.6, h + 3.5, -1.0), [Vector2(0.1, 0), Vector2(0.1, 0.9), Vector2(1.1, 1.5), Vector2(1.0, 1.5), Vector2(0, 1.0)], 14, Color("#e8eaec")); m.caixa("luz", c + Vector3(0.8, h + 9.0, 0), Vector3(0.24, 0.24, 0.24), Color("#ff6a4a"))
		if not x.cx: for k in 4: var a := PI / 4 + k * PI / 2; var q := c + Vector3(cos(a) * 3.9, h + 2.7, sin(a) * 3.9); m.barra("metal", q, q + Vector3(cos(a) * 0.5, -0.1, sin(a) * 0.5), 0.07, Color("#c8ccd0")); m.caixa("metal", q + Vector3(cos(a) * 0.7, -0.3, sin(a) * 0.7), Vector3(0.34, 0.28, 0.5), Color("#f0f2f2"))
		m.caixa("metal", c + Vector3(0, 0, 1.32), Vector3(1.1, 2.2, 0.08), Color("#3c4a58"))
static func avaria(x: Dictionary, k: String, n: int) -> void: # brechas enegrecidas no muro do mar e entulho ao pé delas; n de 1 a 3
	var m: Malha = x.m; var t0 := m.T; var r := RandomNumberGenerator.new(); r.seed = int(x.d.semente) + 77; var bs := bocas(k, x.W, x.P, 0); var par := "concreto" if x.nv else "pedra"
	for i in mini(n * 2, bs.size()):
		var q: Array = bs[(i * 3 + 1) % bs.size()]; var d: Vector3 = q[1]; var p := Vector3(q[0].x, 0, q[0].z) - d * 0.75; var h: float = q[0].y
		m.T = t0 * Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), p) # +z sai do muro
		for j in 5: # buraco irregular: placas escuras sobrepostas
			var w := r.randf_range(0.9, 2.3); var a := r.randf_range(0.8, 1.9); m.caixa("cal", Vector3(r.randf_range(-1.1, 1.1), maxf(0.2, h * r.randf_range(0.35, 0.72)), 0.34 + j * 0.02), Vector3(w, a, 0.3), Color(0.045, 0.04, 0.035).lightened(r.randf() * 0.05))
		if x.lg: continue
		for j in 9 + n * 4: # entulho
			var z := r.randf_range(0.5, 3.4); var e := r.randf_range(0.35, 1.05); m.T = t0 * Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), p) * Transform3D(Basis.from_euler(Vector3(r.randf() * 0.7, r.randf() * TAU, r.randf() * 0.7)), Vector3(r.randf_range(-2.3, 2.3), maxf(0.0, 1.5 - z * 0.45) * r.randf(), z)); m.caixa(par, Vector3(0, -0.15, 0), Vector3(e, e * 0.7, e * 0.85), Color.WHITE * r.randf_range(0.6, 0.9))
	m.T = t0
static func sentinelas(x: Dictionary, o: Vector3, R: float, n: int) -> void: # gente de guarda no alto, com a arma da época
	if x.cx or x.lg: return
	var m: Malha = x.m; var t0 := m.T; var tr: Dictionary = [{}, {pele = "#a5683f", camisa = "#8a5a3c", calca = "#5b4632", arma = "arco", chapeu = "couro"}, {pele = "#8f5f42", camisa = "#25477e", calca = "#e9e1cd", cinto = "#efe8d8", arma = "fuzil", chapeu = "tricornio"}, {pele = "#c08a66", camisa = "#1f3560", calca = "#dcd6c6", arma = "arma", chapeu = "quepe"}, {pele = "#8f5f42", camisa = "#56603c", calca = "#4c5536", cinto = "#33301f", arma = "", chapeu = "capacete"}][clampi(x.nv, 1, 4)]
	for k in n: var a := TAU * k / n + (0.5 if x.nv < 4 else PI / 2); m.T = t0 * Transform3D(Basis(Vector3.UP, -a).scaled(Vector3.ONE * 1.1), o + Vector3(cos(a), 0, sin(a)) * R); Bandos._gente(m, tr)
	m.T = t0
# De onde sai cada tiro de canhão: [posição, direção] no lote, para os fortes virados para o mar
static func bocas(k: String, W: float, P: float, nv: int) -> Array:
	var o := []
	if k == "fortemar": var R := minf(W * 0.46, P - 9.0); for i in 5: var a := PI + PI * (i + 0.5) / 5; var d := Vector3(cos(a), 0, sin(a)); o.append([Vector3(0, 5.1, -P + R + 0.8) + d * (R + 0.6), d])
	elif k == "barra":
		var R := minf(W * 0.48, P * 0.5); var c := Vector3(0, 0, -P + R + 0.6)
		if nv: for q in [[-R * 0.74, 3.6], [R * 0.74, 3.6], [0.0, 8.0]]: o.append([c + Vector3(q[0] * 0.8, q[1] + 1.9, -R * (0.44 if q[0] else 0.34) - 7.2), Vector3(0, 0, -1)])
		else: for l in [[R, 4.6, 7, 0.0], [R * 0.62, 9.0, 4, 0.6]]: for i in l[2]: var a: float = PI + PI * (i + 0.5) / l[2]; var d := Vector3(cos(a), 0, sin(a)); o.append([c + Vector3(0, l[1] + 0.1, l[3]) + d * (l[0] + 0.6), d])
	else: for i in 3: o.append([Vector3((i - 1) * 3.4, 2.1, -P - 0.4), Vector3(0, 0, -1)])
	return o
static func _guarda(x: Dictionary) -> void: # casa baixa com arcos e duas guaritas
	piso(x, "paralelo", Vector3.ZERO, x.W, x.P); var w: float = x.W - 6.0; var p: float = x.P - 2.4; var o := Vector3(0, 0, -1.8); Publicos.base(x, o, w, p, 0.5); bl(x, o, w, p, 4.0, ["xAAAx", "x", "xx", "x"], {fundo = 2.2}); tel(x, o + Vector3(0, 4.0, 0), w, p, "quatro")
	for s in [-1, 1]:
		var q := Vector3(s * (w / 2 + 1.7), 0, -1.6)
		x.m.caixa("tabua_pintada", q, Vector3(1.2, 2.3, 1.2), BRANCO, "fdet")
		for k in 3:
			x.m.caixa("tabua_pintada", q + Vector3(0, 0.2 + k * 0.75, 0), Vector3(1.23, 0.36, 1.23), Color("#a63a2a"), "det")
		x.m.caixa("cal", q + Vector3(0, 0, 0.61), Vector3(0.8, 2.0, 0.02), Color(0.06, 0.05, 0.05), "f")
		x.m.torno("telha_solta", q + Vector3(0, 2.3, 0), [Vector2(1.0, 0), Vector2(0, 0.8)], 4, Color("#a5664a"))
	Publicos.bandeira(x, Vector3(x.W * 0.46, 0, -0.8), 7.0, Color("#a63a2a")); canhao(x, Vector3(-x.W * 0.44, 0.1, -x.P * 0.7), -PI / 2, 0.9)

# ================================================================ porto e depósito
static func porticoC(x: Dictionary, o: Vector3, h: float, L: float, c := Color("#d9803a")) -> void: # guindaste de contêiner, lança para o fundo
	var m: Malha = x.m
	for a in [-1, 1]:
		for z in [0.0, -7.0]:
			m.barra("ferro", o + Vector3(a * 4.5, 0, z), o + Vector3(a * 4.5, h, z), 0.7, c)
		m.barra("ferro", o + Vector3(a * 4.5, h * 0.4, 0), o + Vector3(a * 4.5, h * 0.4, -7.0), 0.4, c)
		m.barra("ferro", o + Vector3(a * 4.5, 0.4, 0), o + Vector3(a * 4.5, h * 0.4, -7.0), 0.24, c)
	for a in [-1, 1]: m.barra("ferro", o + Vector3(a * 1.6, h, 4.0), o + Vector3(a * 1.6, h, -7.0 - L), 0.5, c); m.barra("ferro", o + Vector3(a * 1.6, h, -7.0), o + Vector3(0, h * 1.35, -5.0), 0.3, c); m.barra("ferro", o + Vector3(0, h * 1.35, -5.0), o + Vector3(a * 1.6, h, -7.0 - L * 0.85), 0.14, c)
	for z in [0.0, -7.0]: m.barra("ferro", o + Vector3(-4.5, h, z), o + Vector3(4.5, h, z), 0.6, c)
	m.caixa("tabua_pintada", o + Vector3(0, h - 2.0, -9.0), Vector3(2.0, 1.8, 2.0), BRANCO); m.barra("ferro", o + Vector3(0, h - 1.0, -11.0), o + Vector3(0, h * 0.45, -11.0), 0.08, FERRO); cont(x, o + Vector3(0, h * 0.45 - 2.5, -11.0), Color("#a83a2c"), PI / 2)
static func cont(x: Dictionary, o: Vector3, c: Color, giro := 0.0) -> void: var t0 = x.m.T; x.m.T = t0 * Transform3D(Basis(Vector3.UP, giro), o); x.m.caixa("zinco", Vector3.ZERO, Vector3(6.05, 2.5, 2.44), c * 1.3, "fdetc"); x.m.T = t0
const CONT := ["#a83a2c", "#2f6f9a", "#d8a23a", "#4a7a4a", "#8a8f92", "#c8602c", "#e2e0d8"]
static func _porto(x: Dictionary) -> void:
	var W: float = x.W; var P: float = x.P; var nv: int = x.nv; piso(x, ["terra", "paralelo", "paralelo", "concreto"][nv], Vector3.ZERO, W, P)
	match nv:
		0: # trapiches, armazém de pedra e guindaste de roda
			galp(x, Vector3(-W * 0.22, 0, -1.4), W * 0.46, P * 0.42, 4.4, ["jgj", "xx", "g", "xx"], {par = "pedra", c = Color.WHITE, teto = "duas"}); telheiro(x, Vector3(W * 0.27, 0, -2.0), W * 0.36, 7.0, 3.4, 4); Publicos.carga(x, Vector3(W * 0.27, 0, -5.0), 12); rodape(x, Vector3(0, 0.0, -P * 0.56), W * 0.96, P * 0.18)
			for k in 3: var X := (k - 1) * W * 0.32; x.m.caixa("tabua", Vector3(X, 0.05, -P * 0.86), Vector3(2.6, 0.24, P * 0.28), T); for j in 4: for s in [-1, 1]: x.m.torno("tabua", Vector3(X + s * 1.3, -1.6, -P * 0.74 - j * P * 0.075), [Vector2(0.18, 0), Vector2(0.18, 2.7), Vector2(0, 2.8)], 6, TM)
			var g := Vector3(W * 0.16, 0.3, -P * 0.62); x.m.barra("tabua", g, g + Vector3(0, 6.0, 0), 0.4, T); x.m.barra("tabua", g + Vector3(0, 5.6, 0), g + Vector3(3.6, 7.2, -3.0), 0.3, T); x.m.barra("tabua", g + Vector3(0, 2.6, 0), g + Vector3(2.2, 6.4, -1.8), 0.22, T); x.m.barra("ferro", g + Vector3(3.5, 7.1, -2.9), g + Vector3(3.5, 2.6, -2.9), 0.05, FERRO); x.m.caixa("tabua", g + Vector3(3.5, 1.7, -2.9), Vector3(0.9, 0.9, 0.9), T); roda_dagua(x, g + Vector3(-1.0, 1.4, 0.3), 1.2)
			Publicos.carga(x, Vector3(-W * 0.24, 0.3, -P * 0.62), 10)
		1, 2:
			var op := {par = "tijolo_velho", c = Color.WHITE, arco = 0.8}; for k in 3: var w := W / 3 - 0.8; galp(x, Vector3((k - 1) * W / 3, 0, -1.4), w, P * 0.46, 5.4 if nv == 1 else 6.6, ["jgj", "jjj", "jgj", "jjj"], op.merged({cob = "zinco"}, true)); x.m.torno("cantaria", Vector3((k - 1) * W / 3, 7.0 if nv == 1 else 8.2, -1.36), [Vector2(0.8, -0.04), Vector2(0.8, 0.04)], 14, PEDRA)
			piso(x, "cais", Vector3(0, 0, -P * 0.54), W, P * 0.46, Color.WHITE, 0.1); trilho(x, Vector3(-W / 2, 0.06, -P * 0.62), Vector3(W / 2, 0.06, -P * 0.62)); x.m.caixa("cantaria", Vector3(0, -1.6, -P + 0.5), Vector3(W, 1.9, 1.0), PEDRA)
			for k in 3: grua(x, Vector3((k - 1) * W * 0.31, 0.1, -P * 0.82), 9.0 if nv == 1 else 15.0, 6.0 if nv == 1 else 9.0, PI / 2 + (k - 1) * 0.5, Color("#5a5f52") if nv == 1 else Color("#d9a83f")); if nv == 2: for s in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: x.m.barra("ferro", Vector3((k - 1) * W * 0.31 + s[0] * 2.2, 0, -P * 0.82 + s[1] * 2.0), Vector3((k - 1) * W * 0.31 + s[0] * 1.2, 5.0, -P * 0.82 + s[1] * 1.2), 0.3, Color("#d9a83f"))
			if nv == 1: Publicos.chamine(x, Vector3(W * 0.44, 0, -P * 0.52), 14.0, 0.9)
			Publicos.carga(x, Vector3(-W * 0.16, 0.1, -P * 0.72), 12); Publicos.carga(x, Vector3(W * 0.17, 0.1, -P * 0.72), 9); for k in 6: x.m.torno("ferro", Vector3(-W * 0.44 + k * W * 0.176, 0.1, -P + 1.2), [Vector2(0.26, 0), Vector2(0.18, 0.4), Vector2(0.3, 0.55), Vector2(0, 0.62)], 8, FERRO)
		_: # pátio de contêineres
			for i in int((W - 3.0) / 6.5): for j in 5: for h in x.r.randi_range(0, 4): cont(x, Vector3(-W / 2 + 4.6 + i * 6.5, 0.05 + h * 2.5, -2.4 - j * 2.6), Color(CONT[x.r.randi() % 7]))
			for k in 2:
				porticoC(x, Vector3((k * 2 - 1) * W * 0.24, 0, -P * 0.60), 18.0, P * 0.34)
				bl(x, Vector3(W * 0.36, 0, -P * 0.5), 8.0, 5.0, 3.2, ["VVV", "V", "f", "V"], {par = "parede", c = BRANCO, antiga = false})
			for k in 2:
				Publicos.veic(x, "caminhao", Vector3(-W * 0.2 + k * 12.0, 0.1, -P * 0.5), 0.0, Color(CONT[k]))
static func _fluvial(x: Dictionary) -> void:
	var W: float = x.W; var P: float = x.P; var nv: int = x.nv; piso(x, ["terra", "paralelo", "concreto"][mini(nv, 2)], Vector3.ZERO, W, P); rodape(x, Vector3(0, 0.0, -P * 0.62), W * 0.94, P * 0.26) if nv == 0 else x.m.caixa("cantaria", Vector3(0, -0.9, -P * 0.8), Vector3(W * 0.96, 1.1, P * 0.36), PEDRA)
	if nv == 0: galp(x, Vector3(-W * 0.18, 0, -1.4), W * 0.54, P * 0.46, 3.8, ["jgj", "x", "g", "x"], {par = "tabua", c = Color.WHITE, teto = "duas"}); telheiro(x, Vector3(W * 0.3, 0, -2.0), W * 0.34, 6.0, 3.0, 3, {cob = "palha"}); Publicos.carga(x, Vector3(W * 0.3, 0, -5.0), 8)
	else: galp(x, Vector3(-W * 0.16, 0, -1.4), W * 0.62, P * 0.46, 5.0, ["jgj", "jj", "jgj", "jj"], {par = "tijolo_velho" if nv == 1 else "parede", c = Color.WHITE if nv == 1 else BRANCO, cob = "zinco", arco = 0.7}); grua(x, Vector3(W * 0.2, 0.2, -P * 0.78), 8.0 if nv == 1 else 11.0, 6.0, PI / 2 + 0.3, Color("#5a5f52") if nv == 1 else Color("#d9a83f")); Publicos.chamine(x, Vector3(W * 0.32, 0, -P * 0.36), 9.0, 0.7) if nv == 1 else null
	if nv == 2:
		for k in 5:
			x.m.barra("ferro", Vector3(W * 0.36, 0.3 + k * 1.3, -2.0 - k * 2.6), Vector3(W * 0.36, 1.6 + k * 1.3, -4.6 - k * 2.6), 1.0, Color("#7d8587"), 0.2)
			x.m.barra("ferro", Vector3(W * 0.36, 0, -4.6 - k * 2.6), Vector3(W * 0.36, 1.5 + k * 1.3, -4.6 - k * 2.6), 0.2, Color("#7d8587"))
		monte(x, Vector3(W * 0.36, 0, -2.0), 2.6, 1.8, "areia")
	Publicos.carga(x, Vector3(-W * 0.2, 0.3, -P * 0.72), 8); _palafita(x)
static func _palafita(x: Dictionary) -> void: # plataforma de madeira sobre estacas, ao longo do prédio, com as passarelas que a ligam à terra
	var q: Dictionary = x.d.get("deque", {}); if q.is_empty(): return
	var m: Malha = x.m; var t0 := m.T; var n: Vector2 = q.n; var C: float = q.w + 5.0; var F := 5.4; var d: float = q.d; var y: float = q.y; var fu: float = q.fundo; var r := RandomNumberGenerator.new(); r.seed = int(C * 977 + d * 31); var tb := Color(1.22, 1.06, 0.88); var tora := Color(0.62, 0.5, 0.38)
	m.T = t0 * Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(q.c.x, 0, q.c.y)) # +z sai para o rio
	var z0 := d - 0.6; var z1 := z0 + F
	if x.lg: m.caixa("tabua", Vector3(0, y - 0.16, (z0 + z1) / 2), Vector3(C, 0.18, F), tb)
	else:
		for k in int(C / 0.29): m.caixa("tabua", Vector3(-C / 2 + 0.29 * (k + 0.5), y - 0.07, (z0 + z1) / 2 + r.randf_range(-0.05, 0.05)), Vector3(0.25, 0.08, F), tb * r.randf_range(0.76, 1.08))
		for z in [z0 + 0.3, (z0 + z1) / 2, z1 - 0.3]: m.caixa("tabua", Vector3(0, y - 0.29, z), Vector3(C, 0.22, 0.16), TM)
	var np := maxi(4, roundi(C / 3.0)); for k in np + 1: # palafitas em três fileiras, travadas em X
		var px := -C / 2 + 0.25 + (C - 0.5) * k / np
		for f in 3:
			var pz: float = [z0 + 0.3, (z0 + z1) / 2, z1 - 0.3][f]; m.barra("tora", Vector3(px + r.randf_range(-0.06, 0.06), fu, pz), Vector3(px, y + (0.85 if f == 2 and k % 2 == 0 else -0.08), pz), 0.27, tora)
		if not x.lg and k < np: var pb := px + (C - 0.5) / np; m.barra("tora", Vector3(px, y - 1.7, z1 - 0.3), Vector3(pb, y - 0.4, z1 - 0.3), 0.12, tora); m.barra("tora", Vector3(px, y - 0.4, z1 - 0.22), Vector3(pb, y - 1.7, z1 - 0.22), 0.12, tora)
	for s in [-0.28, 0.28]: # passarelas até o terreiro
		var a := Vector3(q.w * s, 0.06, -1.2); var b := Vector3(q.w * s, y - 0.03, z0 + 0.3); var L2 := a.distance_to(b)
		if x.lg: m.barra("tabua", a, b, 2.3, tb, 0.14); continue
		for k in int(L2 / 0.29): var p := a.lerp(b, (k + 0.5) * 0.29 / L2); m.caixa("tabua", p - Vector3(0, 0.05, 0), Vector3(2.3, 0.08, 0.25), tb * r.randf_range(0.78, 1.06))
		for e in [-0.9, 0.9]: m.barra("tabua", a + Vector3(e, -0.2, 0), b + Vector3(e, -0.2, 0), 0.16, TM)
		for k in range(1, int(L2 / 2.6) + 1): for e in [-1.0, 1.0]: var p := a.lerp(b, k * 2.6 / L2); m.barra("tora", Vector3(p.x + e, fu, p.z), Vector3(p.x + e, p.y - 0.05, p.z), 0.2, tora)
	if x.cx: m.T = t0; return
	if not x.lg:
		m.barra("tabua", Vector3(C * 0.12, y - 1.9, z1 + 0.08), Vector3(C * 0.12, y + 0.5, z1 + 0.08), 0.08, TM); m.barra("tabua", Vector3(C * 0.12 + 0.6, y - 1.9, z1 + 0.08), Vector3(C * 0.12 + 0.6, y + 0.5, z1 + 0.08), 0.08, TM); for k in 6: m.barra("tabua", Vector3(C * 0.12, y - 1.7 + k * 0.34, z1 + 0.1), Vector3(C * 0.12 + 0.6, y - 1.7 + k * 0.34, z1 + 0.1), 0.06, TM) # escada para os barcos
		for s in [-0.42, 0.44]: m.barra("tabua", Vector3(C * s, y, z0 + 0.5), Vector3(C * s, y + 2.7, z0 + 0.5), 0.12, TM); m.barra("tabua", Vector3(C * s, y + 2.6, z0 + 0.5), Vector3(C * s, y + 2.6, z0 + 1.2), 0.07, TM); m.torno("vidro_antigo", Vector3(C * s, y + 2.15, z0 + 1.15), [Vector2(0.10, 0), Vector2(0.13, 0.28), Vector2(0, 0.36)], 6, Color(0.9, 0.9, 0.3))
		for k in 3: m.torno("ferro" if x.nv else "tora", Vector3(-C * 0.36 + k * C * 0.3, y, z1 - 0.7), [Vector2(0.17, 0), Vector2(0.13, 0.34), Vector2(0.21, 0.46), Vector2(0, 0.52)], 8, FERRO if x.nv else tora)
	Publicos.carga(x, Vector3(-C * 0.30, y, z0 + 1.6), 7); Publicos.carga(x, Vector3(C * 0.34, y, z0 + 1.5), 5)
	var ag: float = fu + 3.8 # nível do rio
	if x.nv == 0: Ruas.canoa(m, Vector3(-C * 0.16, ag + 0.12, z1 + 1.1), 0.05, 7.6, Color("#7a4a2c")); Ruas.canoa(m, Vector3(C * 0.34, ag + 0.12, z1 + 0.95), -0.06, 5.6, Color("#3f6f8a"))
	else: Ruas.canoa(m, Vector3(C * 0.34, ag + 0.12, z1 + 1.0), -0.04, 6.4, Color("#3f6f8a"))
	m.T = t0
static func rede(x: Dictionary, a: Vector3, b: Vector3) -> void: # rede de pesca secando
	if x.cx: return
	for q in [a, b]: x.m.barra("tabua", q - Vector3(0, 2.0, 0), q + Vector3(0, 0.1, 0), 0.12, TM)
	x.m.barra("tabua", a, b, 0.05, TM); if x.lg: return
	var n := 14
	for i in n + 1:
		var u := a.lerp(b, float(i) / n)
		x.m.barra("tabua", u, u - Vector3(0.12, 1.5 + 0.2 * sin(i * 1.3), 0), 0.018, Color("#cfc09a"))
	for j in range(1, 6):
		x.m.barra("tabua", a - Vector3(0, j * 0.28, 0), b - Vector3(0, j * 0.28, 0), 0.018, Color("#cfc09a"))
static func _pesca(x: Dictionary) -> void:
	_trap(x)
	var W: float = x.W; var P: float = x.P; piso(x, "areia", Vector3.ZERO, W, P)
	if x.nv == 0: rodape(x, Vector3(-W * 0.16, 0.2, -P * 0.34), W * 0.6, P * 0.42); bl(x, Vector3(-W * 0.16, 0.4, -P * 0.42), W * 0.52, P * 0.32, 2.6, ["jpj", "j", ".", "j"], {par = "tabua_pintada" if int(x.d.get("nc", 3)) > 2 else "tabua", c = Color(Casas.cor(x.r, ["#5b9ab0", "#d9b45a", "#c9765a", "#7fa37a"])) if int(x.d.get("nc", 3)) > 2 else Color.WHITE, antiga = false}); tel(x, Vector3(-W * 0.16, 3.0, -P * 0.42), W * 0.52, P * 0.32, "duas"); rede(x, Vector3(W * 0.2, 2.0, -1.2), Vector3(W * 0.46, 2.0, -1.2)); x.m.caixa("tabua", Vector3(W * 0.26, 0.1, -P * 0.74), Vector3(1.8, 0.2, P * 0.6), T); Ruas.canoa(x.m, Vector3(W * 0.40, 0.2, -P * 0.42), 1.3, 4.6, Color("#3f7a94"))
	else: Publicos.base(x, Vector3(0, 0, -0.8), W - 1.6, P * 0.56, 0.5); bl(x, Vector3(0, 0, -0.8), W - 1.6, P * 0.56, 4.0, ["AAAA", "j", "gjg", "j"], {par = "tijolo_velho", c = Color.WHITE, fundo = 1.8}); tel(x, Vector3(0, 4.0, -0.8), W - 1.6, P * 0.56, "duas"); x.m.caixa("tabua", Vector3(0, 0.0, -P * 0.82), Vector3(W * 0.9, 0.3, P * 0.32), T); rede(x, Vector3(-W * 0.4, 2.3, -P * 0.8), Vector3(-W * 0.12, 2.3, -P * 0.8)); Publicos.letreiro(x, Vector3(0, 3.5, -0.66), 3.6, 0.45, Color("#23506a"))
	if not x.lg: for k in 5: var q := Vector3(W * (0.06 + 0.07 * k) - 1.0, 0.3 if x.nv else 0.05, -P * 0.62 if x.nv else -P * 0.2); x.m.torno("tabua", q, [Vector2(0.26, 0), Vector2(0.34, 0.3), Vector2(0.3, 0.3), Vector2(0.26, 0.16), Vector2(0, 0.16)], 8, Color(1.7, 1.45, 1.1)); x.m.caixa("cal", q + Vector3(0, 0.17, 0), Vector3(0.36, 0.08, 0.3), Color("#a9bcc0"))
static func _trap(x: Dictionary) -> void: # trapiche de tábuas sobre estacas, com canoas amarradas
	var q: Array = x.d.get("trap", []); if q.is_empty(): return
	var m: Malha = x.m; var a: Vector3 = q[0]; var b: Vector3 = q[1]; var v := b - a; var n := v.length(); var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, atan2(-v.x, -v.z)), a); var c := Color(1.25, 1.08, 0.9); var r: RandomNumberGenerator = RandomNumberGenerator.new(); r.seed = int(n * 1000)
	if x.lg: m.caixa("tabua", Vector3(0, -0.12, -n / 2), Vector3(2.4, 0.16, n), c); m.caixa("tabua", Vector3(0, -0.12, -n + 1.2), Vector3(6.4, 0.16, 2.4), c)
	else:
		for k in int(n / 0.27): m.caixa("tabua", Vector3(r.randf_range(-0.05, 0.05), -0.05, -0.27 * (k + 0.5)), Vector3(2.4, 0.07, 0.235), c * r.randf_range(0.78, 1.08))
		for k in 9: m.caixa("tabua", Vector3(0, -0.04, -n - 1.2 + 0.27 * k), Vector3(6.4, 0.07, 0.235), c * r.randf_range(0.78, 1.08)) # cabeça em T
		for s in [-0.95, 0.95]: m.caixa("tabua", Vector3(s, -0.24, -n / 2), Vector3(0.14, 0.2, n), TM)
	for k in int(n / 2.4) + 1: for s in [-1.1, 1.1]: var alto := 0.75 if k % 2 == 0 else 0.1; m.barra("tora", Vector3(s, -3.4, -k * 2.4 - 0.2), Vector3(s, alto, -k * 2.4 - 0.2), 0.24, Color(0.62, 0.5, 0.38))
	for s in [-3.0, 3.0]: for z in [-n - 1.0, -n + 0.9]: m.barra("tora", Vector3(s, -3.6, z), Vector3(s, 0.9, z), 0.26, Color(0.62, 0.5, 0.38))
	if not x.lg:
		Ruas.canoa(m, Vector3(2.35, -0.95, -n + 4.2), PI / 2 + 0.06, 5.4, Color("#3f6f8a")); Ruas.canoa(m, Vector3(-2.3, -0.95, -n + 5.0), PI / 2 - 0.08, 5.0, Color("#8a5a3a")); m.barra("tabua", Vector3(-2.6, 0.0, -n + 0.2), Vector3(-2.6, 2.1, -n + 0.2), 0.1, TM); m.barra("tabua", Vector3(0.6, 0.0, -n + 0.2), Vector3(0.6, 2.1, -n + 0.2), 0.1, TM); rede(x, Vector3(-2.6, 2.0, -n + 0.2), Vector3(0.6, 2.0, -n + 0.2))
		for k in 3: m.torno("tabua", Vector3(2.2 - k * 0.7, 0.0, -n - 0.7 + 0.2 * (k % 2)), [Vector2(0.26, 0), Vector2(0.34, 0.3), Vector2(0.3, 0.3), Vector2(0.26, 0.16), Vector2(0, 0.16)], 8, Color(1.7, 1.45, 1.1))
	m.T = t0
static func _estaleiro(x: Dictionary) -> void: # casco no picadeiro, cavername à mostra
	piso(x, "terra", Vector3.ZERO, x.W, x.P); var m: Malha = x.m; var L: float = minf(x.W * 0.72, 17.0); var o := Vector3(x.W * 0.08, 2.0, -x.P * 0.66); var d := {L = L, B = L * 0.32, fundo = 1.4, meio = 1.3, popa = 2.4, proa = 2.6, chata = 0.6, amurada = 0.6, cheio = 2.4, lanca = 1.6, cai = 0.8, cor = Color(1.9, 1.5, 1.1), sob = Color(1.7, 1.35, 1.0)}; var t0 := m.T; m.T = t0 * Transform3D(Basis(), o); Navios.casco(m, d)
	if not x.cx: for k in 9: var X := -L * 0.40 + k * L * 0.1; for s in [-1, 1]: m.barra("tabua", Vector3(X, 0.6, s * L * 0.14), Vector3(X, 3.2 + 0.4 * absf(k - 4) * 0.4, s * L * 0.155), 0.18, T); m.barra("tabua", Vector3(X, -2.0, s * L * 0.22), Vector3(X, 1.0, s * L * 0.155), 0.2, TM)
	m.T = t0
	for k in 5:
		m.caixa("tabua", o + Vector3(-L * 0.36 + k * L * 0.18, -2.0, 0), Vector3(0.5, 0.75, L * 0.3), TM)
	telheiro(x, Vector3(-x.W * 0.22, 0, -1.2), x.W * 0.5, 6.0, 3.2, 4)
	Publicos.pilha(x, Vector3(x.W * 0.26, 0, -3.0), 6.0, 4)
	Publicos.pilha(x, Vector3(-x.W * 0.22, 0, -4.0), 5.0, 2)
	x.m.barra("tabua", o + Vector3(0, -2, -L * 0.24), o + Vector3(0, 7.0, -L * 0.22), 0.3, T)
	x.m.barra("tabua", o + Vector3(0, 6.4, -L * 0.22), o + Vector3(2.0, 7.4, 1.0), 0.22, T)
static func _armazem(x: Dictionary) -> void:
	var W: float = x.W; var P: float = x.P; piso(x, "terra" if x.nv == 0 else ("paralelo" if x.nv == 1 else "asfalto"), Vector3.ZERO, W, P)
	if x.nv == 0: galp(x, Vector3(0, 0, -2.0), W * 0.78, P - 5.0, 4.6, ["jgj", "xxx", "g", "xxx"], {par = "pedra", c = Color.WHITE}); x.m.barra("tabua", Vector3(0, 7.2, -2.2), Vector3(0, 7.2, 0.0), 0.24, T); x.m.barra("ferro", Vector3(0, 7.2, -0.2), Vector3(0, 4.4, -0.2), 0.05, FERRO); Publicos.carga(x, Vector3(-W * 0.38, 0, -1.4), 5); Publicos.carga(x, Vector3(W * 0.36, 0, -P * 0.5), 8)
	elif x.nv == 1: for s in [-1, 1]: galp(x, Vector3(s * W * 0.245, 0, -2.2), W * 0.47, P - 3.4, 6.4, ["jgj", "jjjj", "jgj", "jjjj"], {par = "tijolo_velho", c = Color.WHITE, cob = "zinco", arco = 0.8}); x.m.caixa("cantaria", Vector3(s * W * 0.245, 0, -1.2), Vector3(W * 0.44, 1.0, 2.0), PEDRA); x.m.barra("ferro", Vector3(s * W * 0.245, 8.4, -2.2), Vector3(s * W * 0.245, 8.4, 0.2), 0.24, FERRO); Publicos.carga(x, Vector3(s * W * 0.245, 1.0, -1.2), 6)
	else: # docas para caminhões
		var c := Color("#dfe3e4"); bl(x, Vector3(0, 0, -P * 0.30), W - 1.2, P * 0.68, 9.0, [".....", "..", ".....", ".."], {par = "metal", c = c, antiga = false}); Publicos.plat(x, Vector3(0, 9.0, -P * 0.30), W - 1.2, P * 0.68, 0.8, Color("#2f6f9a"), false); for k in 5: var X := -W * 0.38 + k * W * 0.19; x.m.caixa("aluminio", Vector3(X, 1.1, -P * 0.30), Vector3(2.8, 3.2, 0.2), Color("#8d9599")); x.m.caixa("borracha", Vector3(X, 0.6, -P * 0.30 + 0.1), Vector3(3.2, 0.5, 0.3), FERRO); if k % 2 == 0: Publicos.veic(x, "caminhao", Vector3(X, 0.1, -P * 0.30 + 4.0), -PI / 2, Color(CONT[(k + int(x.d.semente)) % 7]))
		Publicos.letreiro(x, Vector3(0, 6.4, -P * 0.30 + 0.12), W * 0.36, 1.5, Color("#2f6f9a"))
static func _silo(x: Dictionary) -> void: # cilindros de concreto e torre do elevador
	piso(x, "paralelo", Vector3.ZERO, x.W, x.P); var R: float = minf(x.P * 0.24, x.W * 0.11); var h := 15.0; for i in 4: for j in 2: x.m.torno("concreto", Vector3(-x.W * 0.36 + i * R * 2.04 + R * 0.4, 0, -x.P * 0.26 - j * R * 2.04), [Vector2(R, -0.3), Vector2(R, h), Vector2(0, h)], 10 if x.lg else 22, CON)
	var X: float = -x.W * 0.36 + 3.5 * R; x.m.caixa("concreto", Vector3(X, h, -x.P * 0.26 - R), Vector3(R * 8.4, 2.6, R * 2.0), CON, "fdetc"); bl(x, Vector3(x.W * 0.26, 0, -x.P * 0.18), 5.0, x.P * 0.62, h + 6.0, ["jjj" if false else "m", "m", ".", "m"], {par = "concreto", c = CON, antiga = false}); if not x.lg: for k in 6: x.m.caixa("vidro", Vector3(x.W * 0.26, 2.6 + k * 3.0, -x.P * 0.18), Vector3(1.0, 1.4, 0.1), Color(0.4, 0.55, 0.5), "f")
	telheiro(x, Vector3(x.W * 0.40, 0, -1.0), x.W * 0.18, x.P * 0.6, 4.2, 2, {cob = "zinco", mat = "ferro", cp = FERRO}); Publicos.veic(x, "carroca" if x.ano < 1915 else ("caminhao_velho" if x.ano < 1957 else "caminhao"), Vector3(x.W * 0.40, 0.1, -x.P * 0.4), -PI / 2)
static func _celeiro(x: Dictionary) -> void: # suspenso em pilares de pedra, contra os ratos
	piso(x, "terra", Vector3.ZERO, x.W, x.P); var w: float = x.W * 0.66; var p: float = x.P - 2.6; var o := Vector3(-x.W * 0.1, 0, -1.8); for i in 5: for j in 2: x.m.torno("pedra", o + Vector3(-w / 2 + 0.6 + (w - 1.2) * i / 4, 0, -0.6 - j * (p - 1.2)), [Vector2(0.42, -0.3), Vector2(0.3, 0.9), Vector2(0.62, 0.95), Vector2(0.62, 1.1), Vector2(0, 1.1)], 8, Color.WHITE)
	x.m.caixa("tabua", o + Vector3(0, 1.1, -p / 2), Vector3(w + 0.4, 0.24, p + 0.4), T)
	bl(x, o + Vector3(0, 1.3, 0), w, p, 3.4, [".g.", ".", ".", "."], {par = "tabua", c = Color.WHITE, antiga = false, portao = Color("#7a3a24")})
	tel(x, o + Vector3(0, 4.7, 0), w, p, "duas", {inc = 0.8})
	for k in 6:
		x.m.caixa("tabua", o + Vector3(0, 0.0, 1.6 - k * 0.27), Vector3(1.8, 0.2 + k * 0.2, 0.28), T)
	monte(x, Vector3(x.W * 0.38, 0, -x.P * 0.5), 2.0, 2.6, "palha", Color("#f0dca0"))
	Publicos.carga(x, Vector3(x.W * 0.32, 0, -1.4), 5)
static func _bondes(x: Dictionary) -> void: # quatro portões, trilhos e bondes à vista
	piso(x, "paralelo", Vector3.ZERO, x.W, x.P); var w: float = x.W - 1.6; var o := Vector3(0, 0, -7.0); var p: float = x.P - 7.8; for k in 2: galp(x, o + Vector3((k * 2 - 1) * w / 4, 0, 0), w / 2 - 0.1, p, 6.0, ["gg", "jjjj", "jj", "jjjj"], {par = "tijolo_velho", c = Color.WHITE, cob = "zinco", portao = Color("#2f5a4a"), arco = 1.0}); Publicos.relogio(x, o + Vector3((k * 2 - 1) * w / 4, 7.6, 0.1), 0.9) if k == 0 else null
	for k in 4: var X := -w / 2 + w * (k + 0.5) / 4; trilho(x, Vector3(X, 0.02, 0), Vector3(X, 0.02, -7.0)); if k in [0, 2]: Publicos.veic(x, "bonde", Vector3(X, 0.2, -4.2), PI / 2)
static func _yv(t: float) -> float: return 6.4 + sin(t * PI) * 2.0 + t * 0.6
static func _ya(t: float) -> float: return 7.0 + 3.4 * pow(sin(t * PI * 0.75), 1.4)
static func _vlt(x: Dictionary) -> void:
	piso(x, "concreto", Vector3.ZERO, x.W, x.P, CON); var w: float = x.W - 2.0; var o := Vector3(0, 0, -8.0); var p: float = x.P - 9.0; bl(x, o, w, p, 6.4, ["VVVVVV", "VV", "ffffff", "VV"], {par = "metal", c = Color("#e4e8ea"), antiga = false}); var N := 10; for k in N: var a := float(k) / N; var b := float(k + 1) / N; x.m.quad("metal", o + Vector3(-w / 2 - 0.8, _yv(a), 1.4 - (p + 2.4) * a), o + Vector3(w / 2 + 0.8, _yv(a), 1.4 - (p + 2.4) * a), o + Vector3(w / 2 + 0.8, _yv(b), 1.4 - (p + 2.4) * b), o + Vector3(-w / 2 - 0.8, _yv(b), 1.4 - (p + 2.4) * b), Color("#cfd6d8"))
	for s in [-1, 1]: for k in N: var a := float(k) / N; var b := float(k + 1) / N; x.m.quad("vidro_alto", o + Vector3(s * w / 2, 6.3, -p * (a if s < 0 else b)), o + Vector3(s * w / 2, 6.3, -p * (b if s < 0 else a)), o + Vector3(s * w / 2, 6.4 + sin((b if s < 0 else a) * PI) * 1.9, -p * (b if s < 0 else a)), o + Vector3(s * w / 2, 6.4 + sin((a if s < 0 else b) * PI) * 1.9, -p * (a if s < 0 else b)), Color(0.4, 0.55, 0.5))
	for k in 2: var z := -2.4 - k * 3.6; trilho(x, Vector3(-x.W / 2, 0.02, z), Vector3(x.W / 2, 0.02, z)); if not x.cx: for j in 3: var q := Vector3(-x.W * 0.26 + j * 8.4 + k * 5.0, 0.35, z); x.m.caixa("lataria", q + Vector3(0, 0.0, 0), Vector3(8.0, 1.1, 2.4), Color("#f2f4f4"), "fdet"); x.m.caixa("vidro_carro", q + Vector3(0, 1.1, 0), Vector3(7.9, 1.3, 2.3), Color.WHITE, "fdet"); x.m.caixa("lataria", q + Vector3(0, 2.4, 0), Vector3(8.0, 0.5, 2.4), Color("#3f8a7a"))
	for k in 5: x.m.barra("ferro", Vector3(-x.W * 0.4 + k * x.W * 0.2, 0, -6.2), Vector3(-x.W * 0.4 + k * x.W * 0.2, 6.0, -6.2), 0.14, Color("#8d9396")); x.m.barra("ferro", Vector3(-x.W * 0.4 + k * x.W * 0.2, 5.6, -6.2), Vector3(-x.W * 0.4 + k * x.W * 0.2, 5.6, -1.4), 0.08, Color("#8d9396"))
static func _coleta(x: Dictionary) -> void: # telheiro com carroças ou caminhões, cocheira e vassouras
	piso(x, "paralelo" if x.ano < 1950 else "asfalto", Vector3.ZERO, x.W, x.P); var w: float = x.W * 0.6; telheiro(x, Vector3(x.W * 0.17, 0, -1.4), w, x.P - 2.4, 4.0, 4, {cob = "zinco"}); bl(x, Vector3(-x.W * 0.33, 0, -1.2), x.W * 0.28, x.P - 2.2, 3.6, ["jp", "j", "j", "j"], {par = "tijolo_velho" if x.ano < 1950 else "parede", c = Color.WHITE if x.ano < 1950 else BRANCO}); tel(x, Vector3(-x.W * 0.33, 3.6, -1.2), x.W * 0.28, x.P - 2.2, "duas")
	for k in 3: Publicos.veic(x, "carroca" if x.ano < 1918 else ("caminhao_velho" if x.ano < 1957 else "caminhao"), Vector3(x.W * 0.17 + (k - 1) * 4.4, 0.1, -x.P * 0.5), -PI / 2, Color("#d9803a") if x.ano >= 1957 else Color.WHITE)
static func _matadouro(x: Dictionary) -> void: # curral, dois galpões e lanternim
	piso(x, "paralelo", Vector3.ZERO, x.W, x.P); for k in 2: var o := Vector3(-x.W * 0.30 + k * x.W * 0.30, 0, -2.0); var w: float = x.W * 0.27; galp(x, o, w, x.P - 4.0, 5.0, ["jgj", "jjjj", "jgj", "jjjj"], {par = "tijolo_velho", c = Color.WHITE, arco = 0.6}); x.m.caixa("tabua_pintada", o + Vector3(0, 5.0 + w * 0.17, -x.P * 0.4), Vector3(w * 0.3, 1.7, x.P * 0.6), BRANCO, "fdet"); tel(x, o + Vector3(0, 6.6 + w * 0.17, -x.P * 0.1), w * 0.3, x.P * 0.6, "frente")
	var X0: float = x.W * 0.20
	var X1: float = x.W / 2 - 0.5
	for z in [-0.8, -x.P * 0.5, -x.P + 0.8]:
		cerca(x, Vector3(X0, 0, z), Vector3(X1, 0, z))
	for X in [X0, X1]:
		cerca(x, Vector3(X, 0, -0.8), Vector3(X, 0, -x.P + 0.8))
	gado(x, Vector3((X0 + X1) / 2, 0, -x.P * 0.3), 4, 3.0)
	gado(x, Vector3((X0 + X1) / 2, 0, -x.P * 0.75), 3, 3.0)
static func cerca(x: Dictionary, a: Vector3, b: Vector3, h := 1.3) -> void:
	var L := a.distance_to(b)
	var n := maxi(1, int(L / 2.4))
	for i in n + 1:
		x.m.caixa("tabua", a.lerp(b, float(i) / n) - Vector3(0, 0.3, 0), Vector3(0.2, h + 0.45, 0.2), T, "fdetc")
	for y in [0.4, 0.85, 1.25]:
		x.m.barra("tabua", a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.11, T)
static func gado(x: Dictionary, o: Vector3, n: int, R: float, t := "boi") -> void:
	if x.lg: return
	for k in n:
		var a := k * 2.4
		var v := Bichos.faz(t)
		var c := Color(Bichos.CORES[t][(k + int(x.d.semente)) % Bichos.CORES[t].size()]).srgb_to_linear()
		var s: Malha.Sup = v.sup["bicho"]
		for i in s.c.size():
			s.c[i] = Color(s.c[i].r * c.r, s.c[i].g * c.g, s.c[i].b * c.b, 0.5)
		Publicos.junta(x.m, v, Transform3D(Basis(Vector3.UP, a * 1.7), o + Vector3(cos(a), 0, sin(a)) * R * sqrt((k + 0.5) / n)))

# ================================================================ indústria e minas
static func _usina(x: Dictionary) -> void: # casa de máquinas com janelões e duas chaminés
	piso(x, "paralelo", Vector3.ZERO, x.W, x.P); var w: float = x.W * 0.62; var p: float = x.P - 5.0; var o := Vector3(-x.W * 0.16, 0, -2.6); var op := {par = "tijolo_velho", c = Color.WHITE, arco = 1.0, cob = "zinco"}; Publicos.base(x, o, w, p, 1.0, "cantaria"); bl(x, o, w, p, 9.0, ["JJPJJ", "JJJJ", "JJJJ", "JJJJ"], op); Publicos.friso(x, o + Vector3(0, 9.0, 0), w, p, 0.45); tel(x, o + Vector3(0, 9.0, 0), w, p, "duas", op)
	bl(x, Vector3(x.W * 0.32, 0, -6.0), x.W * 0.3, x.P - 9.0, 5.6, ["gg", "jj", "jj", "."], op)
	tel(x, Vector3(x.W * 0.32, 5.6, -6.0), x.W * 0.3, x.P - 9.0, "frente", op)
	for k in 2:
		Publicos.chamine(x, Vector3(x.W * (0.24 + 0.16 * k), 0, -x.P + 3.0), 25.0, 1.3)
		monte(x, Vector3(x.W * 0.32, 0, -3.0), 3.2, 1.8, "asfalto", Color(0.35, 0.35, 0.36))
		Publicos.letreiro(x, o + Vector3(0, 7.8, 0.1), 7.0, 0.9, Color("#23404a"))
	for k in 3:
		x.m.barra("ferro", o + Vector3(-w * 0.3 + k * 1.4, 9.4, -p * 0.3), o + Vector3(-w * 0.3 + k * 1.4, 13.0, -p * 0.3), 0.14, FERRO)
static func fornalha(x: Dictionary, o: Vector3, R: float) -> void: x.m.torno("tijolo_velho", o, [Vector2(R, -0.2), Vector2(R * 1.02, R * 0.7), Vector2(R * 0.8, R * 1.3), Vector2(R * 0.3, R * 1.7), Vector2(R * 0.3, R * 2.1), Vector2(0, R * 2.1)], 10 if x.lg else 20, Color.WHITE); x.m.caixa("tijolo_velho", o + Vector3(0, 0, R * 0.86), Vector3(R * 0.9, R * 0.9, R * 0.5)); x.m.caixa("cal", o + Vector3(0, 0, R * 1.12), Vector3(R * 0.55, R * 0.62, 0.05), Color(0.06, 0.04, 0.03), "f")
static func cavalete(x: Dictionary, o: Vector3, h: float, c := T, mat := "tabua") -> void: # torre do poço, com a roda no alto
	var m: Malha = x.m
	for a in [-1, 1]:
		for b in [-1, 1]:
			m.barra(mat, o + Vector3(a * 1.7, 0, b * 1.7), o + Vector3(a * 0.8, h, b * 0.8), 0.26, c)
		m.barra(mat, o + Vector3(a * 0.8, h * 0.96, 0.4), o + Vector3(a * 0.9, 0, 5.4), 0.24, c)
	for k in range(1, 4): var r := lerpf(1.7, 0.8, k / 4.0); for g in 4: var B := Basis(Vector3.UP, g * PI / 2); m.barra(mat, o + B * Vector3(-r, h * k / 4, r), o + B * Vector3(r, h * k / 4, r), 0.16, c)
	for k in 14: var a := TAU * k / 14; var b := TAU * (k + 1) / 14; m.barra("ferro", o + Vector3(0, h + 0.9 + sin(a) * 1.1, cos(a) * 1.1), o + Vector3(0, h + 0.9 + sin(b) * 1.1, cos(b) * 1.1), 0.14, FERRO); if k % 3 == 0: m.barra("ferro", o + Vector3(0, h + 0.9, 0), o + Vector3(0, h + 0.9 + sin(a) * 1.1, cos(a) * 1.1), 0.07, FERRO)
	m.barra("ferro", o + Vector3(0, h + 0.9, 1.1), o + Vector3(0, 1.6, 6.0), 0.05, FERRO)
static func _ouro(x: Dictionary) -> void: # calha de lavagem, roda-d'água e monte de cascalho
	piso(x, "terra", Vector3.ZERO, x.W, x.P)
	for k in 4:
		var a := Vector3(x.W * 0.38 - k * 2.4, 2.4 - k * 0.55, -x.P * 0.36)
		var b := a + Vector3(-2.5, -0.5, 0)
		for s in [-0.4, 0.4]:
			x.m.barra("tabua", a + Vector3(0, 0.2, s), b + Vector3(0, 0.2, s), 0.1, T, 0.4)
		x.m.barra("tabua", a, b, 0.8, T, 0.08)
		x.m.barra("tabua", Vector3(a.x, 0, a.z - 0.4), a, 0.16, TM)
		x.m.barra("tabua", Vector3(a.x, 0, a.z + 0.4), a, 0.16, TM)
	roda_dagua(x, Vector3(x.W * 0.36, 2.0, -x.P * 0.68), 1.8); x.m.torno("espelho", Vector3(-x.W * 0.26, 0.09, -x.P * 0.34), [Vector2(2.2, 0), Vector2(0, 0.01)], 14); monte(x, Vector3(-x.W * 0.3, 0, -x.P * 0.78), 2.4, 1.7, "areia", Color(1.0, 0.86, 0.6)); quartinho(x, Vector3(0, 0, -x.P * 0.6), 4.6, 3.0, 0.0, 2.6)
static func _pedra_mina(x: Dictionary) -> void: # frente de corte em degraus, blocos e pau de carga
	piso(x, "terra", Vector3.ZERO, x.W, x.P)
	for k in 3:
		x.m.caixa("rocha", Vector3(-x.W * 0.10 + k * 0.8, -0.4, -x.P + 1.2 + (2 - k) * 1.4), Vector3(x.W * 0.76 - k * 1.8, 1.7 + k * 1.5, 1.8), Color(1.9, 1.85, 1.75))
	for k in 7:
		x.m.caixa("cantaria", Vector3(-x.W * 0.38 + (k % 4) * 1.7, (k / 4) * 0.8, -1.8 - (k / 4) * 0.2), Vector3(1.4, 0.8, 1.0), PEDRA)
	var g := Vector3(x.W * 0.30, 0, -x.P * 0.4); x.m.barra("tabua", g, g + Vector3(0, 6.0, 0), 0.36, T); x.m.barra("tabua", g + Vector3(0, 0.8, 0), g + Vector3(-4.4, 5.4, 0.6), 0.28, T); x.m.barra("ferro", g + Vector3(0, 5.9, 0), g + Vector3(-4.4, 5.4, 0.6), 0.06, FERRO); x.m.barra("ferro", g + Vector3(-4.4, 5.4, 0.6), g + Vector3(-4.4, 2.6, 0.6), 0.05, FERRO); x.m.caixa("cantaria", g + Vector3(-4.4, 1.8, 0.6), Vector3(1.3, 0.8, 0.9), PEDRA); monte(x, Vector3(x.W * 0.36, 0, -x.P * 0.8), 1.8, 1.2, "rocha", Color(1.8, 1.8, 1.7))
static func _argila(x: Dictionary) -> void: # dois fornos, telheiro de secagem e pilhas de telha
	piso(x, "terra", Vector3.ZERO, x.W, x.P)
	fornalha(x, Vector3(-x.W * 0.30, 0, -x.P * 0.62), 2.0)
	fornalha(x, Vector3(-x.W * 0.02, 0, -x.P * 0.74), 1.6)
	telheiro(x, Vector3(x.W * 0.27, 0, -x.P * 0.22), x.W * 0.40, x.P * 0.6, 2.7, 3)
	for k in 8:
		x.m.caixa("telha_solta" if k % 2 else "tijolo", Vector3(-x.W * 0.40 + (k % 4) * 1.3, (k / 4) * 0.55, -1.2), Vector3(1.1, 0.55, 0.7), Color("#c9764a") if k % 2 else Color.WHITE)
	if not x.cx:
		for k in 9:
			x.m.caixa("tijolo", Vector3(x.W * 0.14 + (k % 3) * 1.4, 0.05 + (k / 3) * 0.42, -x.P * 0.5), Vector3(1.2, 0.4, 2.2))
		monte(x, Vector3(x.W * 0.08, 0, -1.8), 1.3, 1.0, "terra", Color(1.2, 0.8, 0.6))
static func _ferro(x: Dictionary) -> void: # forno alto, forja e roda-d'água
	piso(x, "terra", Vector3.ZERO, x.W, x.P); var o := Vector3(-x.W * 0.24, 0, -x.P * 0.62); x.m.torno("pedra", o, [Vector2(2.7, -0.3), Vector2(2.0, 5.4), Vector2(1.5, 5.4), Vector2(1.5, 7.4), Vector2(1.0, 7.4)], 4 if x.lg else 4, Color.WHITE); x.m.caixa("cal", o + Vector3(0, 0, 1.75), Vector3(1.3, 1.6, 0.3), Color(0.06, 0.04, 0.03)); telheiro(x, Vector3(x.W * 0.2, 0, -1.4), x.W * 0.52, x.P * 0.6, 3.2, 3); x.m.caixa("tijolo_velho", Vector3(x.W * 0.3, 0, -x.P * 0.5), Vector3(1.6, 1.0, 1.4)); x.m.caixa("tijolo_velho", Vector3(x.W * 0.3, 1.0, -x.P * 0.56), Vector3(0.9, 5.0, 0.8)); x.m.caixa("ferro", Vector3(x.W * 0.12, 0.6, -x.P * 0.42), Vector3(0.8, 0.3, 0.3), FERRO); x.m.torno("tabua", Vector3(x.W * 0.12, 0, -x.P * 0.42), [Vector2(0.3, 0), Vector2(0.3, 0.6), Vector2(0, 0.6)], 8, TM)
	monte(x, Vector3(-x.W * 0.32, 0, -1.8), 1.7, 1.1, "terra", Color(0.75, 0.42, 0.34)); monte(x, Vector3(-x.W * 0.02, 0, -x.P * 0.84), 1.4, 0.9, "asfalto", Color(0.35, 0.35, 0.36)); if x.ano < 1880: roda_dagua(x, Vector3(x.W * 0.42, 1.8, -x.P * 0.82), 1.7)
static func _carvao(x: Dictionary) -> void: # torre do poço, casa da máquina, vagonete e pilha preta
	piso(x, "terra", Vector3.ZERO, x.W, x.P, Color(0.6, 0.57, 0.55)); cavalete(x, Vector3(-x.W * 0.22, 0, -x.P * 0.76), 8.5, T if x.ano < 1920 else Color("#5a4038"), "tabua" if x.ano < 1920 else "ferro"); bl(x, Vector3(x.W * 0.24, 0, -x.P * 0.42), x.W * 0.42, x.P * 0.48, 3.4, ["jgj", "j", ".", "j"], {par = "tijolo_velho", c = Color.WHITE, arco = 0.4}); tel(x, Vector3(x.W * 0.24, 3.4, -x.P * 0.42), x.W * 0.42, x.P * 0.48, "duas", {cob = "zinco"}); Publicos.chamine(x, Vector3(x.W * 0.42, 0, -x.P * 0.84), 9.0, 0.7); monte(x, Vector3(x.W * 0.28, 0, -1.9), 2.3, 1.6, "asfalto", Color(0.25, 0.25, 0.26)); trilho(x, Vector3(-x.W * 0.45, 0.0, -1.6), Vector3(x.W * 0.1, 0.0, -1.6))
	if not x.lg: for k in 2: var o := Vector3(-x.W * 0.3 + k * 2.0, 0.4, -1.6); x.m.caixa("ferro", o, Vector3(1.5, 0.9, 1.2), Color("#5a4038"), "fdet"); monte(x, o + Vector3(0, 0.75, 0), 0.7, 0.4, "asfalto", Color(0.25, 0.25, 0.26))
static func cavalinho(x: Dictionary, o: Vector3, giro := 0.0) -> void: # bomba de balancim
	var m: Malha = x.m
	var t0 := m.T
	m.T = t0 * Transform3D(Basis(Vector3.UP, giro), o)
	var c := Color("#c8602c")
	m.caixa("concreto", Vector3(0.4, 0, 0), Vector3(6.0, 0.3, 1.8), CON)
	for s in [-0.6, 0.6]:
		for a in [-0.9, 0.9]:
			m.barra("ferro", Vector3(a, 0.3, s), Vector3(0, 3.6, s * 0.4), 0.2, c)
	m.barra("ferro", Vector3(-2.6, 4.2, 0), Vector3(2.6, 3.2, 0), 0.4, c, 0.6)
	m.tubo("ferro", [Vector3(-2.5, 4.9, 0), Vector3(-3.0, 4.2, 0), Vector3(-2.8, 3.3, 0)], [0.32, 0.42, 0.3], 8, [c.srgb_to_linear(), c.srgb_to_linear(), c.srgb_to_linear()])
	m.barra("ferro", Vector3(-3.0, 3.4, 0), Vector3(-3.0, 0, 0), 0.07, FERRO)
	m.caixa("ferro", Vector3(2.6, 0.5, 0), Vector3(1.2, 1.4, 1.0), FERRO)
	m.barra("ferro", Vector3(2.4, 3.2, 0), Vector3(2.2, 1.4, 0), 0.16, c)
	m.T = t0
static func _petroleo(x: Dictionary) -> void: # torre de sonda, bomba, alambique e tanques
	piso(x, "terra", Vector3.ZERO, x.W, x.P, Color(0.7, 0.66, 0.62)); if x.ano < 1930: cavalete(x, Vector3(-x.W * 0.26, 0, -x.P * 0.74), 10.0)
	else: Publicos.mastro_ferro(x, Vector3(-x.W * 0.26, 0, -x.P * 0.72), 15.0, 1.6, Color("#7d8587"), false)
	cavalinho(x, Vector3(-x.W * 0.14, 0, -x.P * 0.26), 0.2)
	var mt := "tabua" if x.ano < 1900 else "cal"
	for k in 2:
		x.m.torno(mt, Vector3(x.W * 0.22 + k * 3.0 - 0.8, 0, -x.P * 0.66), [Vector2(1.45, 0), Vector2(1.45, 3.2), Vector2(0.3, 3.8), Vector2(0, 3.8)], 10 if x.lg else 20, T if x.ano < 1900 else Color("#d4d8d8"))
	x.m.torno("tijolo_velho", Vector3(x.W * 0.34, 0, -2.0), [Vector2(1.1, 0), Vector2(1.1, 1.2), Vector2(0.9, 1.2)], 12)
	x.m.torno("aluminio", Vector3(x.W * 0.34, 1.2, -2.0), [Vector2(0.95, 0), Vector2(0.95, 0.7), Vector2(0.4, 1.4), Vector2(0.16, 2.2), Vector2(0, 2.2)], 14, Color("#b8763a"))
	x.m.barra("aluminio", Vector3(x.W * 0.34, 3.3, -2.0), Vector3(x.W * 0.20, 1.2, -1.4), 0.16, Color("#b8763a"))
	Publicos.carga(x, Vector3(x.W * 0.10, 0, -1.2), 4)
static func _madeira_mina(x: Dictionary) -> void: _madeireira(x)
static func _fabrica(x: Dictionary) -> void:
	var W: float = x.W; var P: float = x.P; var gr := W > 13.0; var v: int = x.r.randi() % 3
	if x.ano < 1955: # tijolo, telhado de serra e chaminé
		piso(x, "paralelo", Vector3.ZERO, W, P); var w := W - (4.6 if gr else 1.0); var p := P - (3.6 if gr else 1.2); var o := Vector3(-2.0 if gr else 0.0, 0, -2.2 if gr else -0.6); var h := 5.4 if gr else 4.2; var op := {par = ["tijolo_velho", "tijolo_velho", "reboco"][v], c = Color.WHITE if v < 2 else x.c, arco = 0.7, cob = "zinco" if x.ano > 1862 else "telha"}; Publicos.base(x, o, w, p, 0.6)
		if x.ano > 1868: bl(x, o, w, p, h, [Publicos.lados(w, 3.2, "J", "g"), Publicos.lados(p, 3.2, "J"), Publicos.lados(w, 3.2, "J"), Publicos.lados(p, 3.2, "J")], op); serra(x, o + Vector3(0, h, 0), w, p, op)
		else: bl(x, o, w, p, h, [Publicos.lados(w, 3.0, "j", "g"), "jj", "jj", "jj"], op); tel(x, o + Vector3(0, h, 0), w, p, "duas", op)
		Publicos.chamine(x, Vector3(W / 2 - 1.9 if gr else W * 0.3, 0, -P + 2.2), 19.0 if gr else 10.0, 1.1 if gr else 0.7); if gr: Publicos.letreiro(x, o + Vector3(0, h - 0.7, 0.14), minf(w * 0.4, 7.0), 0.7, Casas.cor(x.r, ["#23404a", "#7a2a20", "#2f4a30"])); Publicos.carga(x, Vector3(W / 2 - 2.2, 0, -2.4), 6); x.m.torno("tabua", Vector3(W / 2 - 1.9, 0, -P * 0.5), [Vector2(1.3, 0), Vector2(1.3, 2.6), Vector2(0, 3.2)], 14, T)
	else: # galpão metálico, escritório de vidro e docas
		piso(x, "asfalto", Vector3.ZERO, W, P); var c := Casas.cor(x.r, ["#dfe3e4", "#c9d4da", "#e6e0d2", "#b9c4c0"]); var fx := Casas.cor(x.r, ["#2f6f9a", "#b8322a", "#3f8a5a", "#d9803a"]); var w := W - 1.0; var p := P * 0.72; var o := Vector3(0, 0, -P * 0.24); var h := 7.0 if gr else 5.0; var op := {par = "metal", c = c, antiga = false, cob = "metal", portao = fx, inc = 0.18}; bl(x, o, w, p, h, [".g.g." if gr else ".g", "f.f", "..", "f.f"], op); tel(x, o + Vector3(0, h, 0), w, p, "duas", op); x.m.caixa("cal", o + Vector3(0, h - 1.0, 0.04), Vector3(w + 0.06, 0.7, 0.06), fx); Publicos.letreiro(x, o + Vector3(-w * 0.28, h - 2.0, 0.1), minf(5.0, w * 0.4), 0.9, fx)
		if gr: bl(x, Vector3(W * 0.33, 0, -P * 0.10), W * 0.3, P * 0.2, 6.4, ["VVV", "V", ".", "V"], {par = "parede", c = BRANCO, antiga = false}); Publicos.plat(x, Vector3(W * 0.33, 6.4, -P * 0.10), W * 0.3, P * 0.2, 0.5, BRANCO, false); Publicos.veic(x, "caminhao", Vector3(-W * 0.2, 0.1, -P * 0.12), 0.0, fx); for k in 2: x.m.torno("metal", Vector3(-W * 0.36 + k * 3.4, h * 0.0, -P + 1.8), [Vector2(1.4, 0), Vector2(1.4, 8.6), Vector2(0.3, 9.6), Vector2(0, 9.6)], 10 if x.lg else 20, Color("#d4d8d8"))
static func serra(x: Dictionary, o: Vector3, w: float, p: float, op: Dictionary) -> void: # telhado de dentes, com vidro virado para um lado só
	var m: Malha = x.m; var n := maxi(2, int(w / 5.0)); var s := w / n; var h := s * 0.42; var par: String = op.par; var c: Color = op.c
	for i in n: var a := -w / 2 + s * i; var b := a + s; m.quad(op.cob, o + Vector3(a, 0.05, 0.3), o + Vector3(b, h, 0.3), o + Vector3(b, h, -p - 0.3), o + Vector3(a, 0.05, -p - 0.3)); m.quad("vidro_antigo", o + Vector3(b, 0, 0), o + Vector3(b, 0, -p), o + Vector3(b, h, -p), o + Vector3(b, h, 0), Color(0.4, 0.55, 0.5)); m.tri(par, o + Vector3(a, 0, 0), o + Vector3(b, 0, 0), o + Vector3(b, h, 0), Vector3.BACK, c); m.tri(par, o + Vector3(a, 0, -p), o + Vector3(b, 0, -p), o + Vector3(b, h, -p), Vector3.FORWARD, c); if not x.lg: for k in int(p / 1.4) + 1: m.barra("ferro", o + Vector3(b + 0.03, 0, -k * 1.4), o + Vector3(b + 0.03, h, -k * 1.4), 0.07, FERRO)
static func _oficina(x: Dictionary) -> void: # oficinas pequenas: ferraria, carpintaria, olaria, mecânica, tijolo, ateliê
	var W: float = minf(x.W, 11.6); var P: float = x.P; var o := Vector3(0, 0, -0.5); var p := P - 1.2; var n: String = x.d.get("mod", ""); var op := {arco = 0.3}; var w := W - 0.8
	match n:
		"Ferraria": bl(x, o + Vector3(-W * 0.2, 0, 0), W * 0.52, p, 3.5, ["pj", "j", "j", "."], op.merged({par = "pedra", c = Color.WHITE}, true)); tel(x, o + Vector3(-W * 0.2, 3.5, 0), W * 0.52, p, "duas"); telheiro(x, o + Vector3(W * 0.27, 0, 0), W * 0.42, p * 0.8, 3.0, 2); x.m.caixa("tijolo_velho", Vector3(W * 0.3, 0, -p * 0.66), Vector3(1.6, 0.9, 1.3)); x.m.caixa("tijolo_velho", Vector3(W * 0.3, 0.9, -p * 0.72), Vector3(0.9, 4.6, 0.8)); x.m.torno("tabua", Vector3(W * 0.2, 0, -p * 0.36), [Vector2(0.3, 0), Vector2(0.3, 0.55), Vector2(0, 0.55)], 8, TM); x.m.caixa("ferro", Vector3(W * 0.2, 0.55, -p * 0.36), Vector3(0.8, 0.28, 0.28), FERRO); if not x.lg: Veiculos.roda(x.m, Vector3(W * 0.42, 0.6, -0.5), 0.58)
		"Carpintaria": galp(x, o, w * 0.76, p, 3.8, ["gj", "jj", "j", "jj"], op.merged({par = "tabua", c = Color.WHITE}, true)); Publicos.pilha(x, Vector3(W * 0.42, 0, -p * 0.5), 4.6, 3, PI / 2); for k in 5: x.m.barra("tabua", Vector3(-W * 0.44 + k * 0.16, 0, -0.3), Vector3(-W * 0.40 + k * 0.16, 3.0, -0.52), 0.12, T)
		"Olaria pequena": telheiro(x, o + Vector3(W * 0.16, 0, 0), W * 0.62, p * 0.62, 2.8, 3); fornalha(x, Vector3(-W * 0.30, 0, -p * 0.66), 1.7); for k in 12: x.m.torno("telha_solta", Vector3(-W * 0.06 + (k % 6) * 0.72, 0.05, -1.0 - (k / 6) * 0.8), [Vector2(0.14, 0), Vector2(0.26, 0.26), Vector2(0.14, 0.52), Vector2(0.17, 0.58), Vector2(0, 0.5)], 8, Color("#c9764a"))
		"Oficina mecânica": bl(x, o + Vector3(0, 0, -1.0), w, p - 1.0, 4.0, ["ggp", ".", ".", "."], {par = "bloco_concreto", c = x.c, antiga = false, portao = Color("#5a6468")}); Publicos.plat(x, o + Vector3(0, 4.0, -1.0), w, p - 1.0, 0.8, Color(x.c), false); Publicos.letreiro(x, o + Vector3(0, 3.7, -0.86), w * 0.7, 0.8, Casas.cor(x.r, ["#b8322a", "#2f6f9a", "#d9a83f"])); Publicos.veic(x, "fordinho" if x.ano < 1950 else "carro1", Vector3(-W * 0.24, 0.05, 0.3), PI / 2, Casas.cor(x.r, Vida.CARROS)); for k in 4: Veiculos.pneu(x.m, Vector3(W * 0.42, 0.12 + k * 0.22, -0.6), 0.34) if not x.lg else null
		"Ateliê e oficina criativa": bl(x, o, w, p, 4.6, ["VgV" if W > 9 else "Vg", "f", "f", "f"], {par = "tijolo", c = Color.WHITE, antiga = false, portao = Color("#2f3a3e")}); serra(x, o + Vector3(0, 4.6, 0), w, p, {par = "metal", c = Color("#4a5254"), cob = "metal"}); Publicos.letreiro(x, o + Vector3(0, 4.0, 0.1), w * 0.4, 0.5, Color("#d9803a")); Casas.planta(x, Vector3(-W * 0.44, 0.1, 0.1), 0.9)
		_: galp(x, o, w * 0.86, p, 4.2, ["jgj", "jj", "jj", "jj"], op.merged({par = "tijolo_velho", c = Color.WHITE, arco = 0.5}, true)); Publicos.chamine(x, Vector3(W * 0.36, 0, -p * 0.8), 8.0, 0.55); Publicos.carga(x, Vector3(-W * 0.36, 0, 0.0), 2)

# ================================================================ transporte
static func _estacao(x: Dictionary) -> void: # prédio com relógio, plataforma coberta e trem ao fundo
	var W: float = x.W; var P: float = x.P; piso(x, "cais", Vector3.ZERO, W, P); var op := {par = "tijolo_velho", c = Color.WHITE, arco = 0.7}; var w := W - 3.0; var p := 7.0; var o := Vector3(0, 0, -3.0)
	if x.ano < 1955: Publicos.base(x, o, w, p, 0.6, "cantaria"); bl(x, o, w, p, 5.0, [Publicos.lados(w, 2.9, "j", "P"), "jj", Publicos.lados(w, 3.4, "p"), "jj"], op); Publicos.friso(x, o + Vector3(0, 5.0, 0), w, p, 0.35); tel(x, o + Vector3(0, 5.0, 0), w, p, "quatro", {cob = "telha"}); var q := o + Vector3(0, 0, 0.8); Publicos.torre(x, q, 6.4, 6.4, 2, 4.6, [["P", ".", "-", "."], ["jj", "j", "j", "j"]], op); Publicos.torrao(x, q + Vector3(0, 9.2, -3.2), 4.0, 6.0, "bico", {par = "tijolo_velho", c = Color.WHITE})
	else: bl(x, o, w, p, 6.0, ["VVVPVVV", "VV", "VVVVV", "VV"], {par = "concreto", c = CON, antiga = false}); x.m.caixa("concreto", o + Vector3(0, 6.0, -p / 2 + 0.6), Vector3(w + 3.0, 0.5, p + 4.0), CON); x.m.caixa("concreto", o + Vector3(w * 0.36, 0, 1.2), Vector3(1.6, 15.0, 1.6), CON, "fdetc"); Publicos.relogio(x, o + Vector3(w * 0.36, 13.0, 2.02), 1.2)
	var z := o.z - p; x.m.caixa("cantaria", Vector3(0, -0.1, z - 2.6), Vector3(W, 0.95, 5.2), PEDRA); var n := int(W / 4.6); for i in n + 1: var X := -W / 2 + 0.6 + (W - 1.2) * i / n; x.m.torno("ferro", Vector3(X, 0.85, z - 4.0), [Vector2(0.18, 0), Vector2(0.09, 0.4), Vector2(0.08, 3.0), Vector2(0.16, 3.3)], 7, Color("#2f5a4a")); if not x.cx: for s in [-1, 1]: x.m.barra("ferro", Vector3(X, 3.2, z - 4.0), Vector3(X + s * 1.1, 4.1, z - 4.0), 0.08, Color("#2f5a4a"))
	x.m.quad("zinco", Vector3(-W / 2, 4.0, z - 5.6), Vector3(W / 2, 4.0, z - 5.6), Vector3(W / 2, 4.7, z + 0.1), Vector3(-W / 2, 4.7, z + 0.1)) if false else null; x.m.caixa("zinco", Vector3(0, 4.1, z - 2.8), Vector3(W, 0.12, 5.8)); if not x.lg: for i in int(W / 0.4): x.m.caixa("tabua_pintada", Vector3(-W / 2 + i * 0.4, 3.78, z - 5.7), Vector3(0.24, 0.36, 0.05), BRANCO)
	var zt := z - 7.2; if -zt < P + 1.0: trilho(x, Vector3(-W / 2, 0, zt), Vector3(W / 2, 0, zt)); for k in 3: Publicos.veic(x, "vagao" if x.ano < 1955 else "vagao_novo", Vector3(W * 0.3 - k * 11.0, 0.3, zt), 0.0) if absf(W * 0.3 - k * 11.0) < W / 2 - 4.0 else null
static func _terminal(x: Dictionary) -> void: # plataformas cobertas em asa e ônibus encostados
	piso(x, "asfalto", Vector3.ZERO, x.W, x.P); var n := 3; for k in n: var z: float = -3.6 - k * (x.P - 5.0) / n; x.m.caixa("concreto", Vector3(0, 0, z), Vector3(x.W - 5.0, 0.3, 2.2), CON); for i in 6: var X: float = -x.W * 0.38 + i * x.W * 0.152; x.m.barra("concreto", Vector3(X, 0.3, z), Vector3(X, 4.0, z), 0.4, CON); for s in [-1, 1]: x.m.barra("concreto", Vector3(X, 3.6, z), Vector3(X, 4.5, z + s * 2.8), 0.22, CON)
	for k in n: var z: float = -3.6 - k * (x.P - 5.0) / n; for s in [-1, 1]: x.m.quad("concreto", Vector3(-x.W / 2 + 2.0, 3.95 if s < 0 else 4.65, z if s < 0 else z + 3.0), Vector3(x.W / 2 - 2.0, 3.95 if s < 0 else 4.65, z if s < 0 else z + 3.0), Vector3(x.W / 2 - 2.0, 4.65 if s < 0 else 3.95, z - 3.0 if s < 0 else z), Vector3(-x.W / 2 + 2.0, 4.65 if s < 0 else 3.95, z - 3.0 if s < 0 else z), Color(1.2, 1.2, 1.18)); x.m.quad("concreto", Vector3(x.W / 2 - 2.0, 3.8 if s < 0 else 4.5, z if s < 0 else z + 3.0), Vector3(-x.W / 2 + 2.0, 3.8 if s < 0 else 4.5, z if s < 0 else z + 3.0), Vector3(-x.W / 2 + 2.0, 4.5 if s < 0 else 3.8, z - 3.0 if s < 0 else z), Vector3(x.W / 2 - 2.0, 4.5 if s < 0 else 3.8, z - 3.0 if s < 0 else z), CON)
	for k in n: for i in 3: if x.r.randf() < 0.75: Publicos.veic(x, "onibus", Vector3(-x.W * 0.28 + i * x.W * 0.28, 0.1, -3.6 - k * (x.P - 5.0) / n + 2.6), 0.0, Casas.cor(x.r, ["#c23b2e", "#2f6f9a", "#e0a83a", "#3f8a5a"]))
	x.m.barra("ferro", Vector3(-x.W * 0.47, 0, -1.0), Vector3(-x.W * 0.47, 6.6, -1.0), 0.3, Color("#8d9396")); Publicos.letreiro(x, Vector3(-x.W * 0.47 + 1.2, 5.2, -0.9), 3.6, 1.3, Color("#1f4f8a"))
static func _metro(x: Dictionary) -> void: # praça com boca de escada, cobertura curva de vidro e totem
	piso(x, "granito", Vector3.ZERO, x.W, x.P, Color(1.25, 1.24, 1.2))
	var o := Vector3(0, 0, -x.P * 0.24)
	var L: float = x.W * 0.62
	var w: float = x.P * 0.5
	x.m.quad("cal", o + Vector3(-L / 2, 0.09, 0), o + Vector3(L / 2, 0.09, 0), o + Vector3(L / 2, 0.09, -w), o + Vector3(-L / 2, 0.09, -w), Color(0.05, 0.05, 0.06))
	for k in 14:
		x.m.caixa("concreto", o + Vector3(L / 2 - 0.4 - k * L * 0.062, 0.1, -w * 0.5), Vector3(L * 0.058, maxf(0.02, 0.32 - k * 0.022), w - 0.5), CON.darkened(k * 0.06))
	for z in [0.0, -w]:
		x.m.caixa("granito", o + Vector3(0, 0, z), Vector3(L, 1.1, 0.24), Color(0.9, 0.9, 0.9))
	x.m.caixa("granito", o + Vector3(-L / 2, 0, -w / 2), Vector3(0.24, 1.1, w), Color(0.9, 0.9, 0.9)); var N := 8; for k in N: var a := PI * k / N; var b := PI * (k + 1) / N; var A := Vector3(0, 1.1 + sin(a) * 2.9, -w / 2 + cos(a) * w * 0.52); var B := Vector3(0, 1.1 + sin(b) * 2.9, -w / 2 + cos(b) * w * 0.52); x.m.quad("vidro_alto", o + A + Vector3(-L / 2, 0, 0), o + A + Vector3(L / 2 + 0.8, 0, 0), o + B + Vector3(L / 2 + 0.8, 0, 0), o + B + Vector3(-L / 2, 0, 0), Color(0.3, 0.55, 0.5)); if not x.cx: for i in 7: var X := -L / 2 + (L + 0.8) * i / 6.0; x.m.barra("ferro", o + A + Vector3(X, 0, 0), o + B + Vector3(X, 0, 0), 0.12, BRANCO)
	x.m.caixa("lataria", Vector3(x.W * 0.40, 0, -1.4), Vector3(1.5, 5.4, 0.5), Color("#1f4f8a")); x.m.torno("cal", Vector3(x.W * 0.40, 4.3, -1.1), [Vector2(0.0, 0)], 4); for s in [-1, 1]: x.m.barra("cal", Vector3(x.W * 0.40 + s * 0.42, 3.9, -1.12), Vector3(x.W * 0.40 + s * 0.42, 4.8, -1.12), 0.14, BRANCO); x.m.barra("cal", Vector3(x.W * 0.40 + s * 0.42, 4.8, -1.12), Vector3(x.W * 0.40, 4.3, -1.12), 0.14, BRANCO)
	Publicos.arvo(x, Vector3(-x.W * 0.42, 0, -1.6), 4.0); Publicos.arvo(x, Vector3(x.W * 0.42, 0, -x.P + 1.6), 4.4)
static func aviao(x: Dictionary, o: Vector3, giro: float, t: int, c := Color("#e9ecee")) -> void: # 0 de pano, 1 a hélice, 2 a jato
	if x.cx: return
	var m: Malha = x.m; var t0 := m.T; var e: float = [0.8, 1.0, 1.7][t]; m.T = t0 * Transform3D(Basis(Vector3.UP, giro).scaled(Vector3.ONE * e), o); var cl := c.srgb_to_linear(); var y := [1.3, 1.9, 1.9][t] as float; var mt := "lataria"; var L: float = [3.4, 8.0, 9.6][t]; var R: float = [0.45, 0.95, 1.0][t]
	m.tubo(mt, [Vector3(-L, y + 0.5, 0), Vector3(-L * 0.6, y + 0.15, 0), Vector3(-L * 0.1, y, 0), Vector3(L * 0.6, y, 0), Vector3(L * 0.86, y - 0.1, 0), Vector3(L, y - 0.15, 0)], [R * 0.16, R * 0.6, R, R, R * 0.68, 0.06], 8 if x.lg else 16, [cl, cl, cl, cl, cl, cl]); var asa: float = [4.6, 11.0, 9.6][t]; var co: float = [1.5, 2.6, 3.0][t]; var fl: float = [0.0, 0.8, 5.2][t]
	for s in [-1, 1]:
		for yy in ([y + 1.1, y - 0.35] if t == 0 else [y - R * 0.5]): for f in [1, -1]: var A := [Vector3(co * 0.6, yy, s * 0.2), Vector3(co * 0.2 - fl, yy + 0.3, s * asa), Vector3(-co * 0.3 - fl, yy + 0.3, s * asa), Vector3(-co * 0.6, yy, s * 0.2)]; A = vira(A, f * s < 0); m.quad(mt, A[0], A[1], A[2], A[3], c)
		for f in [1, -1]: var A := [Vector3(-L * 0.8, y + 0.4, 0), Vector3(-L * 0.92 - fl * 0.2, y + 0.5, s * asa * 0.36), Vector3(-L * 1.02 - fl * 0.2, y + 0.5, s * asa * 0.36), Vector3(-L * 0.98, y + 0.4, 0)]; A = vira(A, f * s < 0); m.quad(mt, A[0], A[1], A[2], A[3], c)
		if t: var z: float = s * asa * 0.36; var mo := cl.darkened(0.3); m.tubo(mt, [Vector3(co * 0.9 - fl * 0.2, y - R * 0.9, z), Vector3(co * 0.8 - fl * 0.2, y - R * 0.9, z), Vector3(-co * 0.3 - fl * 0.2, y - R * 0.8, z), Vector3(-co * 0.7 - fl * 0.2, y - R * 0.7, z)], [0.1, 0.5, 0.5, 0.2], 10, [mo, mo, mo, mo]); if t == 1: for k in 3: var a := k * TAU / 3; m.barra("ferro", Vector3(co * 0.95, y - R * 0.9, z), Vector3(co * 0.95, y - R * 0.9 + sin(a) * 1.3, z + cos(a) * 1.3), 0.12, FERRO)
		m.barra("ferro", Vector3(0.2, y - R * 0.8, s * 1.4 if t else s * 0.7), Vector3(0.2, 0.3, s * 1.4 if t else s * 0.7), 0.12, FERRO); Veiculos.pneu(m, Vector3(0.2, 0.36, s * 1.4 if t else s * 0.7), 0.36)
	for f in [1, -1]: var A := [Vector3(-L * 0.76, y + 0.4, 0), Vector3(-L * 1.0, y + 0.5, 0), Vector3(-L * 1.08, y + [1.2, 2.6, 3.4][t], 0), Vector3(-L * 0.94, y + [1.2, 2.6, 3.4][t], 0)]; A = vira(A, f < 0); m.quad(mt, A[0], A[1], A[2], A[3], Color("#b8322a") if t < 2 else Color("#2f6f9a"))
	if t and not x.lg: for s in [-1, 1]: for k in int(L * 1.1): m.caixa("vidro_carro", Vector3(-L * 0.4 + k * 0.95, y + 0.12, s * R * 0.97), Vector3(0.36, 0.34, 0.06), Color.WHITE, "ft")
	m.T = t0
static func _aeroporto(x: Dictionary) -> void:
	var W: float = x.W
	var P: float = x.P
	var nv: int = x.nv
	piso(x, "grama", Vector3.ZERO, W, P, GRAMA)
	var zp := -P + 6.4
	piso(x, "terra" if nv == 0 else "asfalto", Vector3(0, 0, zp + 4.6), W, 10.0, Color.WHITE, 0.08)
	if nv and not x.cx:
		for k in int(W / 6.0):
			x.m.caixa("cal", Vector3(-W / 2 + 3.0 + k * 6.0, 0.085, zp - 0.4), Vector3(3.0, 0.01, 0.35), BRANCO, "c")
		for s in [-1, 1]:
			for k in 5:
				x.m.caixa("cal", Vector3(s * (W / 2 - 3.0), 0.085, zp - 4.0 + k * 1.8), Vector3(4.0, 0.01, 0.7), BRANCO, "c")
	if nv == 0: # campo de aviação: hangar, biplanos e biruta
		var o := Vector3(-W * 0.26, 0, -2.0); hangar(x, o, 17.0, 13.0, 6.0); aviao(x, Vector3(-W * 0.02, 0, -P * 0.42), -0.5, 0, Color("#d9c28a")); aviao(x, Vector3(W * 0.14, 0, -P * 0.52), -0.9, 0, Color("#b8574a")); aviao(x, Vector3(W * 0.30, 0, zp), 0.0, 0, Color("#d9dcdd")); bl(x, Vector3(W * 0.16, 0, -1.6), 9.0, 5.0, 3.2, ["jpj", "j", "j", "j"], {par = "tabua_pintada", c = Color("#e6dcc0"), antiga = false}); tel(x, Vector3(W * 0.16, 3.2, -1.6), 9.0, 5.0, "duas", {cob = "zinco"})
		x.m.barra("ferro", Vector3(W * 0.38, 0, -3.0), Vector3(W * 0.38, 7.0, -3.0), 0.12, BRANCO); x.m.tubo("cal", [Vector3(W * 0.38, 6.8, -3.0), Vector3(W * 0.38 + 1.4, 6.6, -3.0), Vector3(W * 0.38 + 2.6, 6.2, -3.0)], [0.42, 0.32, 0.2], 10, [Color("#c8502c").srgb_to_linear(), BRANCO.srgb_to_linear(), Color("#c8502c").srgb_to_linear()])
	else:
		piso(x, "concreto", Vector3(0, 0, -P * 0.42), W * 0.8, P * 0.28, CON, 0.09); var o := Vector3(-W * 0.12, 0, -3.0)
		if nv == 1: var w := W * 0.42; bl(x, o, w, 9.0, 4.6, ["VVVPVVV", "VV", "VVVVVV", "VV"], {par = "parede", c = Color("#efe6d2"), antiga = false}); Publicos.plat(x, o + Vector3(0, 4.6, 0), w, 9.0, 0.7, Color("#efe6d2"), false); x.m.torno("parede", o + Vector3(0, 0, -4.4), [Vector2(4.4, 0), Vector2(4.4, 9.6), Vector2(0, 9.6)], 12 if x.lg else 26, Color("#efe6d2")); x.m.torno("vidro_alto", o + Vector3(0, 9.6, -4.4), [Vector2(3.0, 0), Vector2(3.5, 2.6)], 10, Color(0.4, 0.55, 0.5)); x.m.torno("cal", o + Vector3(0, 12.2, -4.4), [Vector2(3.9, 0), Vector2(3.9, 0.4), Vector2(0, 0.7)], 16, BRANCO); hangar(x, Vector3(W * 0.33, 0, -2.0), 18.0, 13.0, 7.0); aviao(x, Vector3(-W * 0.10, 0, -P * 0.58), -PI / 2, 1); aviao(x, Vector3(W * 0.12, 0, zp - 0.4), 0.0, 1)
		else: # terminal internacional: asa curva, torre alta e jatos nas pontes
			var w := W * 0.74; bl(x, o, w, 10.0, 7.0, ["VVVVVVVV", "VV", "VVVVVVVV", "VV"], {par = "concreto", c = CON, antiga = false}); var N := 12; for k in N: var a := float(k) / N; var b := float(k + 1) / N; x.m.quad("metal", o + Vector3(-w / 2 - 1.0, _ya(a), 3.6 - 16.0 * a), o + Vector3(w / 2 + 1.0, _ya(a), 3.6 - 16.0 * a), o + Vector3(w / 2 + 1.0, _ya(b), 3.6 - 16.0 * b), o + Vector3(-w / 2 - 1.0, _ya(b), 3.6 - 16.0 * b), Color("#dfe4e6")); x.m.quad("cal", o + Vector3(w / 2 + 1.0, _ya(a) - 0.4, 3.6 - 16.0 * a), o + Vector3(-w / 2 - 1.0, _ya(a) - 0.4, 3.6 - 16.0 * a), o + Vector3(-w / 2 - 1.0, _ya(b) - 0.4, 3.6 - 16.0 * b), o + Vector3(w / 2 + 1.0, _ya(b) - 0.4, 3.6 - 16.0 * b), BRANCO)
			for k in 3: var X := o.x - w * 0.34 + k * w * 0.34; x.m.caixa("aluminio", Vector3(X, 2.4, o.z - 12.4), Vector3(2.0, 2.2, 5.0), Color("#c9ced0"), "fdetcb"); aviao(x, Vector3(X + 2.6, 0, -P * 0.62), PI / 2, 2, BRANCO)
			var t := Vector3(W * 0.42, 0, -P * 0.22); x.m.torno("concreto", t, [Vector2(2.0, 0), Vector2(1.5, 22.0), Vector2(3.4, 24.0)], 10 if x.lg else 20, CON); x.m.torno("vidro_alto", t + Vector3(0, 24.0, 0), [Vector2(3.4, 0), Vector2(4.0, 3.0)], 12, Color(0.4, 0.55, 0.5)); x.m.torno("cal", t + Vector3(0, 27.0, 0), [Vector2(4.3, 0), Vector2(4.3, 0.5), Vector2(0, 0.8)], 16, BRANCO); x.m.barra("ferro", t + Vector3(0, 27.8, 0), t + Vector3(0, 32.0, 0), 0.16, Color("#c0392b")); aviao(x, Vector3(W * 0.18, 0, zp - 0.4), 0.0, 2, BRANCO)
static func hangar(x: Dictionary, o: Vector3, w: float, p: float, h: float) -> void: # abóbada de zinco, porta aberta
	var N := 10; for k in N: var a := PI * k / N; var b := PI * (k + 1) / N; var A := Vector3(cos(a) * w / 2, sin(a) * h, 0); var B := Vector3(cos(b) * w / 2, sin(b) * h, 0); x.m.quad("zinco", o + A, o + A + Vector3(0, 0, -p), o + B + Vector3(0, 0, -p), o + B); x.m.quad("zinco", o + A + Vector3(0, 0, -p), o + A, o + B, o + B + Vector3(0, 0, -p), Color(0.6, 0.6, 0.6)); x.m.tri("zinco", o + Vector3(0, 0, -p), o + A + Vector3(0, 0, -p), o + B + Vector3(0, 0, -p), Vector3.FORWARD, Color.WHITE); x.m.tri("zinco", o + Vector3(0, 0, -p + 0.05), o + A + Vector3(0, 0, -p + 0.05), o + B + Vector3(0, 0, -p + 0.05), Vector3.BACK, Color(0.45, 0.45, 0.45)); x.m.barra("ferro", o + A, o + B, 0.24, Color("#7d8587"))
	piso(x, "concreto", o, w, p, CON, 0.09); aviao(x, o + Vector3(0, 0, -p * 0.55), -PI / 2, 0, Color("#c9a85a"))

# ================================================================ água, energia e obras
static func _viaduto(x: Dictionary) -> void: # pista elevada com rampas, pilares em T e carros
	var W: float = x.W; var P: float = x.P; piso(x, "asfalto", Vector3.ZERO, W, P); piso(x, "grama", Vector3(0, 0, -P * 0.36), W * 0.5, P * 0.28, GRAMA, 0.1); var lg: float = minf(9.4, P * 0.5); var z := -P / 2; var N := 26; var H := func(t: float) -> float: return 6.4 * Navios._liso(0.0, 0.30, t) * (1.0 - Navios._liso(0.70, 1.0, t))
	for k in N:
		var a := float(k) / N; var b := float(k + 1) / N; var A := Vector3(-W / 2 + W * a, H.call(a) + 0.1, z); var B := Vector3(-W / 2 + W * b, H.call(b) + 0.1, z); var l := Vector3(0, 0, lg / 2); var g := Vector3(0, 1.0, 0); x.m.quad("asfalto", A + l, B + l, B - l, A - l)
		if A.y > 1.6 and B.y > 1.6: x.m.quad("concreto", B + l - g, A + l - g, A - l - g, B - l - g, CON)
		else: for s in [1, -1]: var c := [Vector3(A.x, -0.2, z + s * lg / 2), Vector3(B.x, -0.2, z + s * lg / 2), B + l * s, A + l * s]; c = vira(c, s < 0); x.m.quad("concreto", c[0], c[1], c[2], c[3], CON)
		for s in [1, -1]:
			x.m.barra("concreto", A + l * s + Vector3(0, 0.3, 0), B + l * s + Vector3(0, 0.3, 0), 0.26, CON, 1.2)
		if k % 2 == 0 and not x.cx:
			x.m.caixa("cal", (A + B) / 2 + Vector3(0, 0.02, 0), Vector3(1.4, 0.01, 0.16), Color("#e0b43a"), "c")
	for k in 5: var t := 0.30 + 0.10 * k; var o := Vector3(-W / 2 + W * t, 0, z); var h: float = H.call(t) - 0.9; x.m.torno("concreto", o, [Vector2(0.9, 0), Vector2(0.75, h - 1.2)], 12, CON); x.m.caixa("concreto", o + Vector3(0, h - 1.2, 0), Vector3(1.6, 1.2, lg * 0.9), CON)
	for k in 4: var t := 0.2 + k * 0.19; Publicos.veic(x, "carro%d" % (k % 3) if x.ano > 1957 else "fordinho", Vector3(-W / 2 + W * t, H.call(t) + 0.12, z + (2.2 if k % 2 else -2.2)), 0.0 if k % 2 else PI, Casas.cor(x.r, Vida.CARROS))
	for s in [-1, 1]: for k in 3: Ruas.poste_novo(x.m, Vector3(-W * 0.3 + k * W * 0.3, 0.05, z + s * (lg / 2 + 1.0)), Vector3(0, 0, -s * 0.9)) if not x.lg else null
static func _subest(x: Dictionary) -> void: # pórticos treliçados, transformadores e isoladores
	piso(x, "rocha", Vector3.ZERO, x.W, x.P, Color(1.7, 1.7, 1.65))
	var c := Color("#a4abae")
	for k in 3:
		var z: float = -4.0 - k * (x.P - 7.0) / 2
		for s in [-1, 1]:
			Publicos.mastro_ferro(x, Vector3(s * x.W * 0.38, 0, z), 9.0, 0.5, c, false)
		x.m.barra("ferro", Vector3(-x.W * 0.38, 8.4, z), Vector3(x.W * 0.38, 8.4, z), 0.3, c)
		if not x.cx:
			for j in 6:
				var X: float = -x.W * 0.30 + j * x.W * 0.12
				x.m.torno("cal", Vector3(X, 7.0, z), [Vector2(0.06, 0), Vector2(0.16, 0.2), Vector2(0.06, 0.4), Vector2(0.16, 0.6), Vector2(0.06, 0.8), Vector2(0.16, 1.0), Vector2(0.05, 1.3)], 6, Color("#8a4a34"))
				if k < 2:
					x.m.barra("ferro", Vector3(X, 7.0, z), Vector3(X, 7.0, z - (x.P - 7.0) / 2), 0.035, FERRO)
	for k in 3:
		var o := Vector3(-x.W * 0.26 + k * x.W * 0.26, 0, -x.P * 0.42)
		x.m.caixa("concreto", o, Vector3(3.8, 0.4, 3.0), CON)
		x.m.caixa("ferro", o + Vector3(0, 0.4, 0), Vector3(2.6, 2.4, 1.8), Color("#8d979b"))
		for s in [-1, 1]:
			x.m.caixa("aluminio", o + Vector3(s * 1.6, 0.6, 0), Vector3(0.5, 1.9, 1.6), Color("#7d878b"))
		for j in 3:
			x.m.torno("cal", o + Vector3((j - 1) * 0.8, 2.8, 0), [Vector2(0.18, 0), Vector2(0.1, 0.3), Vector2(0.18, 0.5), Vector2(0.1, 0.8), Vector2(0.05, 1.3), Vector2(0, 1.3)], 7, Color("#8a4a34"))
	Publicos.grade(x, Vector3(-x.W / 2 + 0.3, 0, -0.4), Vector3(x.W / 2 - 0.3, 0, -0.4), 2.4, Color("#8d9396"))
	Publicos.grade(x, Vector3(-x.W / 2 + 0.3, 0, -x.P + 0.4), Vector3(x.W / 2 - 0.3, 0, -x.P + 0.4), 2.4, Color("#8d9396"))
	for s in [-1, 1]:
		Publicos.grade(x, Vector3(s * (x.W / 2 - 0.3), 0, -0.4), Vector3(s * (x.W / 2 - 0.3), 0, -x.P + 0.4), 2.4, Color("#8d9396"))
	bl(x, Vector3(x.W * 0.32, 0, -x.P + 5.0), 6.0, 4.0, 3.0, ["pf", ".", ".", "f"], {par = "bloco_concreto", c = BRANCO, antiga = false})
	Publicos.plat(x, Vector3(x.W * 0.32, 3.0, -x.P + 5.0), 6.0, 4.0, 0.3, BRANCO, false)
static func _eolico(x: Dictionary) -> void: # três torres brancas de três pás
	piso(x, "grama", Vector3.ZERO, x.W, x.P, GRAMA); piso(x, "terra", Vector3(0, 0, -x.P * 0.62), x.W, 3.2, Color.WHITE, 0.08); for k in 3: var o := Vector3((k - 1) * x.W * 0.34, 0, -x.P * (0.40 if k == 1 else 0.60)); var h := 42.0 + k * 3.0; x.m.torno("cal", o, [Vector2(1.7, 0), Vector2(1.1, h * 0.6), Vector2(0.8, h)], 10 if x.lg else 20, Color("#f6f7f7")); x.m.caixa("cal", o + Vector3(0, h, -0.6), Vector3(1.8, 1.9, 4.6), Color("#f6f7f7")); var c := o + Vector3(0, h + 0.95, 2.0); x.m.torno("cal", c, [Vector2(0.0, -0.8), Vector2(0.9, -0.3), Vector2(0.9, 0.4), Vector2(0, 0.9)], 10, Color("#f6f7f7")); pas(x, c, 17.0, k * 0.7); x.m.caixa("concreto", o + Vector3(3.2, 0, 1.0), Vector3(1.8, 2.0, 1.4), CON)
static func pas(x: Dictionary, c: Vector3, L: float, a0: float) -> void:
	for j in 3: var a := a0 + TAU * j / 3; var u := Vector3(cos(a), sin(a), 0); var v := Vector3(-u.y, u.x, 0); var P := [[0.02, 0.45], [0.16, 1.05], [0.5, 0.62], [1.0, 0.12]]; for i in 3: var A: Vector3 = c + u * L * P[i][0] + Vector3(0, 0, 0.5); var B: Vector3 = c + u * L * P[i + 1][0] + Vector3(0, 0, 0.5); var va: Vector3 = v * P[i][1]; var vb: Vector3 = v * P[i + 1][1]; x.m.quad("cal", A - va * 0.4, B - vb * 0.4, B + vb, A + va, Color("#f6f7f7")); x.m.quad("cal", A + va - Vector3(0, 0, 0.2), B + vb - Vector3(0, 0, 0.1), B - vb * 0.4 - Vector3(0, 0, 0.1), A - va * 0.4 - Vector3(0, 0, 0.2), Color("#e2e6e6"))
static func _solar(x: Dictionary) -> void: # fileiras de painéis inclinados
	piso(x, "grama", Vector3.ZERO, x.W, x.P, GRAMA); var n := int((x.P - 3.0) / 4.4); for j in n: var z: float = -2.6 - j * 4.4; var w: float = x.W - 2.4; var A := Vector3(-w / 2, 0.8, z + 1.3); var B := Vector3(w / 2, 0.8, z + 1.3); var C := Vector3(w / 2, 2.4, z - 1.3); var D := Vector3(-w / 2, 2.4, z - 1.3); x.m.quad("vidro_carro", A, B, C, D); x.m.quad("aluminio", B - Vector3(0, 0.08, 0), A - Vector3(0, 0.08, 0), D - Vector3(0, 0.08, 0), C - Vector3(0, 0.08, 0), Color("#b9bec2")); var nk := int(w / (6.0 if x.lg else 2.0)); for k in nk + 1: var t := float(k) / nk; if not x.cx: x.m.barra("aluminio", A.lerp(B, t) + Vector3(0, 0.02, 0), D.lerp(C, t) + Vector3(0, 0.02, 0), 0.07, Color("#dfe3e4")); if k % 3 == 0: x.m.barra("ferro", Vector3(lerpf(-w / 2, w / 2, t), 0, z), Vector3(lerpf(-w / 2, w / 2, t), 1.6, z), 0.12, Color("#8d9396"))
	bl(x, Vector3(x.W * 0.42, 0, -0.4), 4.0, 2.4, 2.6, ["p", ".", ".", "."], {par = "parede", c = BRANCO, antiga = false}); Publicos.plat(x, Vector3(x.W * 0.42, 2.6, -0.4), 4.0, 2.4, 0.2, BRANCO, false)
static func _tvtorre(x: Dictionary) -> void: # torre treliçada de 80 metros e estúdio
	piso(x, "concreto", Vector3.ZERO, x.W, x.P, CON)
	Publicos.mastro_ferro(x, Vector3(x.W * 0.12, 0, -x.P * 0.62), 78.0, 4.6, Color("#c0392b"))
	for k in 4:
		var a := k * PI / 2
		x.m.torno("cal", Vector3(x.W * 0.12 + cos(a) * 1.8, 44.0 + k * 2.0, -x.P * 0.62 + sin(a) * 1.8), [Vector2(0.9, 0), Vector2(0.9, 1.6), Vector2(0, 1.6)], 10, BRANCO)
	var o := Vector3(-x.W * 0.10, 0, -1.8)
	bl(x, o, x.W * 0.72, x.P * 0.30, 4.4, ["VVPVV", "ff", "ff", "ff"], {par = "parede", c = BRANCO, antiga = false})
	Publicos.plat(x, o + Vector3(0, 4.4, 0), x.W * 0.72, x.P * 0.30, 0.7, Color("#3f6f8a"), false)
	Publicos.letreiro(x, o + Vector3(0, 4.6, 0.3), 5.0, 1.2, Color("#b8322a"))
	for k in 2: var q := o + Vector3(-x.W * 0.24 + k * 5.0, 5.0, -3.0); x.m.barra("ferro", q, q + Vector3(0, 1.2, 0), 0.2, Color("#8d9396")); var t0 = x.m.T; x.m.T = t0 * Transform3D(Basis(Vector3.RIGHT, 0.8), q + Vector3(0, 1.5, 0)); x.m.torno("cal", Vector3.ZERO, [Vector2(0, 0), Vector2(1.0, 0.25), Vector2(1.6, 0.8)], 18, BRANCO); x.m.torno("cal", Vector3.ZERO, [Vector2(1.6, 0.8), Vector2(1.0, 0.2), Vector2(0, -0.05)], 18, Color("#c9ced0")); x.m.T = t0
static func _esgoto(x: Dictionary) -> void: # tanques redondos com ponte raspadora
	piso(x, "grama", Vector3.ZERO, x.W, x.P, GRAMA); piso(x, "cais", Vector3.ZERO, x.W, 3.0, Color.WHITE, 0.08); var R: float = minf(x.W * 0.22, x.P * 0.23); var L := [Vector3(-x.W * 0.25, 0, -x.P * 0.72), Vector3(x.W * 0.25, 0, -x.P * 0.72)]; if x.nv: L.append(Vector3(x.W * 0.25, 0, -x.P * 0.30))
	for o in L: tanque(x, o, R, 1.3 if x.nv == 0 else 2.0, "tijolo_velho" if x.nv == 0 else "concreto", Color.WHITE if x.nv == 0 else CON); x.m.barra("ferro", o + Vector3(-R, 1.7 if x.nv == 0 else 2.4, 0), o + Vector3(R, 1.7 if x.nv == 0 else 2.4, 0), 0.5, Color("#8d9396"), 0.14); x.m.torno("concreto", o, [Vector2(0.4, 0), Vector2(0.4, 1.8), Vector2(0, 1.8)], 10, CON)
	bl(x, Vector3(-x.W * 0.24, 0, -2.0), x.W * 0.42, 5.4, 4.0, ["jpj", "j", "jj", "j"] if x.nv == 0 else ["fpf", "f", "ff", "f"], {par = "tijolo_velho" if x.nv == 0 else "parede", c = Color.WHITE if x.nv == 0 else BRANCO, antiga = x.nv == 0, arco = 0.4}); if x.nv == 0: tel(x, Vector3(-x.W * 0.24, 4.0, -2.0), x.W * 0.42, 5.4, "quatro")
	else: Publicos.plat(x, Vector3(-x.W * 0.24, 4.0, -2.0), x.W * 0.42, 5.4, 0.5, BRANCO, false); x.m.torno("metal", Vector3(-x.W * 0.02, 0, -x.P * 0.38), [Vector2(2.2, 0), Vector2(2.2, 5.0), Vector2(1.4, 6.6), Vector2(0, 7.2)], 20, Color("#3f8a7a"))
static func _eta(x: Dictionary) -> void: # filtros em série e casa de química
	piso(x, "grama", Vector3.ZERO, x.W, x.P, GRAMA); var novo: bool = x.nv > 0; var n := 4 if not novo else 6; var w: float = x.W * 0.62; for k in n: var o := Vector3(x.W * 0.16, 0, -2.6 - k * (x.P - 4.6) / n); var p: float = (x.P - 4.6) / n - 0.6; x.m.caixa("concreto", o + Vector3(0, -0.2, -p / 2), Vector3(w, 1.5, p), CON, "fdetc"); x.m.caixa("espelho", o + Vector3(0, 1.3, -p / 2), Vector3(w - 0.7, 0.03, p - 0.7), Color.WHITE, "c"); for s in [-1, 1]: x.m.barra("ferro", o + Vector3(s * w * 0.5, 1.35, 0), o + Vector3(s * w * 0.5, 1.35, -p), 0.06, FERRO)
	var o := Vector3(-x.W * 0.33, 0, -1.8); if not novo: Publicos.torre(x, o, x.W * 0.28, x.P * 0.5, 2, 4.0, [["jPj", "jjj", "jj", "jjj"], ["jjj", "jjj", "jj", "jjj"]], {arco = 0.4}); tel(x, o + Vector3(0, 8.0, 0), x.W * 0.28, x.P * 0.5, "quatro"); Publicos.torrao(x, o + Vector3(0, 7.8, -3.0), 3.0, 3.6, "cupula", {relogio = false})
	else: Publicos.torre(x, o, x.W * 0.28, x.P * 0.5, 3, 3.4, [["fPf", "ff", "f", "ff"], ["fff", "ff", "f", "ff"]], {par = "parede", c = BRANCO, antiga = false}); Publicos.plat(x, o + Vector3(0, 10.2, 0), x.W * 0.28, x.P * 0.5, 0.6, Color("#3f7f9a"), false)
	x.m.torno("concreto", Vector3(-x.W * 0.33, 0, -x.P * 0.80), [Vector2(3.0, 0), Vector2(3.0, 4.4), Vector2(0, 5.0)], 12 if x.lg else 26, CON); for k in 2: x.m.barra("ferro", Vector3(-x.W * 0.2, 0.5, -x.P * 0.7 - k * 1.4), Vector3(-x.W * 0.14, 0.5, -x.P * 0.7 - k * 1.4), 0.5, Color("#3f7f9a"))
static func _reservat(x: Dictionary) -> void: # caixa de pedra coberta de grama, com fachada nobre
	piso(x, "grama", Vector3.ZERO, x.W, x.P, GRAMA); var w: float = x.W - 3.0; var p: float = x.P - 6.0; var o := Vector3(0, 0, -4.4); x.m.caixa("pedra", o + Vector3(0, -0.3, -p / 2), Vector3(w, 4.3, p), Color.WHITE, "fdet"); Publicos.friso(x, o + Vector3(0, 4.1, 0), w, p, 0.4); piso(x, "grama", o + Vector3(0, 4.3, 0), w - 0.6, p, GRAMA); for k in int(w / 4.0) + 1: var X := -w / 2 + k * w / int(w / 4.0); for s in [0.15, -p - 0.15]: x.m.caixa("cantaria", o + Vector3(X, 0, s), Vector3(0.9, 4.0, 0.5), PEDRA)
	for i in 3:
		for j in 2:
			x.m.torno("cantaria", o + Vector3((i - 1) * w * 0.3, 4.0, -p * (0.3 + 0.4 * j)), [Vector2(0.6, 0), Vector2(0.6, 1.0), Vector2(0.8, 1.1), Vector2(0, 1.7)], 8, PEDRA)
	bl(x, o + Vector3(0, 0, 1.4), 6.0, 1.8, 5.4, [".P.", ".", "-", "."], {par = "cantaria", c = Color.WHITE, arco = 0.8})
	Publicos.frontao(x, o + Vector3(0, 5.4, 1.5), 6.4, 1.6, PEDRA, "cantaria", 2.0)
	Publicos.escada(x, o + Vector3(0, 0, 1.4), 3.4, 0.5)
	for s in [-1, 1]:
		Publicos.arvo(x, Vector3(s * w * 0.36, 0, -1.8), 4.4)
static func _recicla(x: Dictionary) -> void: # galpão aberto, fardos coloridos, esteira e caçambas
	piso(x, "concreto", Vector3.ZERO, x.W, x.P, Color(0.95, 0.95, 0.93)); telheiro(x, Vector3(-x.W * 0.12, 0, -x.P * 0.26), x.W * 0.66, x.P * 0.62, 7.0, 5, {cob = "metal", mat = "ferro", cp = Color("#3f8a5a"), e = 0.36, inc = 0.22, par = "metal", c = Color("#dfe3e4")}); var C := ["#2f6f9a", "#d9a83f", "#b8322a", "#3f8a5a", "#c9ced0"]; for k in 26: x.m.caixa("cal", Vector3(-x.W * 0.38 + (k % 9) * 1.75, 0.05 + (k / 9) * 1.25, -x.P * 0.70 - (k % 2) * 0.1), Vector3(1.6, 1.2, 1.3), Color(C[(k * 7 + k / 9) % 5]))
	for k in 5:
		x.m.barra("ferro", Vector3(-x.W * 0.2 + k * 2.0, 0.8 + k * 0.62, -x.P * 0.42), Vector3(-x.W * 0.2 + (k + 1) * 2.0, 1.42 + k * 0.62, -x.P * 0.42), 1.2, Color("#5a6468"), 0.2)
		monte(x, Vector3(-x.W * 0.30, 0, -x.P * 0.42), 2.2, 1.4, "cal", Color("#a9b4a0"))
	for k in 4:
		var o := Vector3(x.W * 0.32, 0.05, -2.6 - k * 4.4)
		x.m.caixa("ferro", o, Vector3(4.6, 1.7, 2.2), Color(C[k]), "fdet")
		monte(x, o + Vector3(0, 1.1, 0), 1.4, 1.0, "cal", Color(C[k]).lightened(0.3))
	Publicos.veic(x, "caminhao", Vector3(-x.W * 0.1, 0.1, -2.4), 0.0, Color("#3f8a5a"))
static func _captacao(x: Dictionary) -> void: # casa de bombas de tijolo, chaminé e canos
	piso(x, "cais", Vector3.ZERO, x.W, x.P); var w: float = x.W * 0.56; var p: float = x.P - 2.6; var o := Vector3(-x.W * 0.12, 0, -1.6); var ant: bool = x.ano < 1950; var op := {par = "tijolo_velho" if ant else "parede", c = Color.WHITE if ant else BRANCO, antiga = ant, arco = 0.8}; Publicos.base(x, o, w, p, 0.6); bl(x, o, w, p, 5.0, ["JPJ", "J", "JJ", "J"], op); Publicos.friso(x, o + Vector3(0, 5.0, 0), w, p, 0.35); tel(x, o + Vector3(0, 5.0, 0), w, p, "quatro"); Publicos.chamine(x, Vector3(x.W * 0.30, 0, -x.P * 0.66), 13.0, 0.9) if ant else null
	var c := Color("#3f6f8a") if not ant else Color("#5a4038"); for k in 2: x.m.tubo("ferro", [Vector3(x.W * 0.12, 0.7, -2.4 - k * 1.8), Vector3(x.W * 0.40, 0.7, -2.4 - k * 1.8), Vector3(x.W * 0.43, 0.5, -2.8 - k * 1.8), Vector3(x.W * 0.44, 0.5, -x.P)], [0.4, 0.4, 0.4, 0.4], 7 if x.lg else 14, [c.srgb_to_linear(), c.srgb_to_linear(), c.srgb_to_linear(), c.srgb_to_linear()]); x.m.torno("ferro", Vector3(x.W * 0.26, 1.0, -2.4 - k * 1.8), [Vector2(0.5, 0), Vector2(0.5, 0.2), Vector2(0.1, 0.2), Vector2(0.1, 0.8), Vector2(0.45, 0.8), Vector2(0.45, 0.9), Vector2(0, 0.9)], 12, Color("#b8322a"))

# ================================================================ roça
static func _madeireira(x: Dictionary) -> void:
	var W: float = x.W; var P: float = x.P; var gr := W > 14.0; piso(x, "terra", Vector3.ZERO, W, P); telheiro(x, Vector3(-W * 0.12, 0, -P * 0.22), W * 0.6, P * 0.42, 3.6, 4 if gr else 3); var o := Vector3(-W * 0.12, 0, -P * 0.42); x.m.caixa("tabua", o + Vector3(0, 0.5, 0), Vector3(W * 0.42, 0.24, 1.1), T); Publicos.pilha(x, o + Vector3(W * 0.05, 0.74, 0), W * 0.24, 1); x.m.torno("aluminio", Vector3.ZERO, [Vector2(0, 0)], 3)
	for k in 16: var a := TAU * k / 16; x.m.barra("aluminio", o + Vector3(-W * 0.06, 0.8, 0), o + Vector3(-W * 0.06 + cos(a) * 0.62, 0.8 + sin(a) * 0.62, 0), 0.2, Color("#c4c8ca"), 0.03)
	var LT := minf(6.5, W * 0.4)
	Publicos.pilha(x, Vector3(W * 0.30, 0, -P * 0.72), LT, 5 if gr else 3)
	Publicos.pilha(x, Vector3(-W * 0.26, 0, -P * 0.86), LT, 4 if gr else 3)
	for k in 5:
		x.m.caixa("tabua", Vector3(W * 0.34, k * 0.32, -P * 0.22), Vector3(LT * 0.8, 0.22, 1.7), Color(2.0, 1.7, 1.3))
	monte(x, Vector3(-W * 0.42, 0, -P * 0.44), 1.4, 0.9, "areia", Color(1.3, 1.05, 0.7))
	if x.nv: bl(x, Vector3(W * 0.28, 0, -P * 0.34), W * 0.24, P * 0.24, 4.4, ["gj", "j", "j", "j"], {par = "tijolo_velho", c = Color.WHITE}); tel(x, Vector3(W * 0.28, 4.4, -P * 0.34), W * 0.24, P * 0.24, "duas", {cob = "zinco"}); Publicos.chamine(x, Vector3(W * 0.42, 0, -P * 0.5), 13.0, 0.9)
	elif gr: quartinho(x, Vector3(W * 0.32, 0, -0.8), 6.0, 3.4, 0.0, 2.8)
static func _caca(x: Dictionary) -> void: # cabana com peles esticadas e fogueira
	piso(x, "terra", Vector3(0, 0, -0.3), x.W - 1.0, x.P - 0.6)
	var o := Vector3(-x.W * 0.14, 0, -x.P * 0.34)
	bl(x, o, 5.4, 4.6, 2.5, ["jp", "j", ".", "."], {par = "tabua", c = Color.WHITE, antiga = false})
	tel(x, o + Vector3(0, 2.5, 0), 5.4, 4.6, "duas", {cob = "palha", inc = 0.9})
	for k in 2:
		var q := Vector3(x.W * 0.26 + k * 1.9, 0, -x.P * 0.62)
		for s in [-0.75, 0.75]:
			x.m.barra("tabua", q + Vector3(s, 0, 0), q + Vector3(s, 2.2, 0), 0.1, TM)
		for y in [0.4, 2.1]:
			x.m.barra("tabua", q + Vector3(-0.8, y, 0), q + Vector3(0.8, y, 0), 0.08, TM)
		for f in [0.02, -0.02]:
			x.m.torno("cal", q, [Vector2(0, 0)], 3) if false else x.m.quad("cal", q + Vector3(-0.55 * signf(f), 0.55, f), q + Vector3(0.55 * signf(f), 0.55, f), q + Vector3(0.66 * signf(f), 1.95, f), q + Vector3(-0.66 * signf(f), 1.95, f), Color("#a8794a") if k == 0 else Color("#cfa94a"))
	var c := Vector3(x.W * 0.22, 0, -1.6)
	for k in 8:
		var a := TAU * k / 8
		x.m.torno("rocha", c + Vector3(cos(a), 0, sin(a)) * 0.6, [Vector2(0.2, -0.1), Vector2(0.18, 0.14), Vector2(0, 0.24)], 6, Color(1.7, 1.65, 1.6))
	for k in 3:
		x.m.barra("casca", c + Vector3(cos(k * 2.1) * 0.5, 0.05, sin(k * 2.1) * 0.5), c + Vector3(0, 0.5, 0), 0.13, Color(0.6, 0.45, 0.35))
	if not x.lg:
		for s in [-0.9, 0.9]:
			x.m.barra("tabua", c + Vector3(s, 0, 0), c + Vector3(s, 1.3, 0), 0.08, TM)
		x.m.barra("tabua", c + Vector3(-1.0, 1.25, 0), c + Vector3(1.0, 1.25, 0), 0.06, TM)
	Publicos.pilha(x, Vector3(-x.W * 0.36, 0, -1.0), 1.8, 3)
static func _feitoria(x: Dictionary) -> void: # paliçada, casa de pedra e pau-brasil empilhado
	piso(x, "terra", Vector3.ZERO, x.W, x.P); var X: float = x.W / 2 - 0.5; for s in [-1, 1]: paus(x, Vector3(s * 2.2, 0, -0.5), Vector3(s * X, 0, -0.5)); paus(x, Vector3(s * X, 0, -0.5), Vector3(s * X, 0, -x.P + 0.5)); x.m.barra("tabua", Vector3(s * 2.2, 0, -0.5), Vector3(s * 2.2, 4.6, -0.5), 0.36, T)
	paus(x, Vector3(-X, 0, -x.P + 0.5), Vector3(X, 0, -x.P + 0.5))
	x.m.barra("tabua", Vector3(-2.6, 4.4, -0.5), Vector3(2.6, 4.4, -0.5), 0.34, T)
	galp(x, Vector3(-x.W * 0.20, 0, -x.P * 0.36), x.W * 0.44, x.P * 0.42, 3.6, ["xgx", "x", ".", "x"], {par = "tabua", c = Color.WHITE, teto = "duas", cob = "palha"})
	telheiro(x, Vector3(x.W * 0.26, 0, -x.P * 0.46), x.W * 0.34, x.P * 0.38, 3.0, 3, {cob = "palha"})
	var t0 = x.m.T
	for k in 3:
		Publicos.pilha(x, Vector3(x.W * 0.16 + k * 0.4, 0, -x.P * 0.58 - k * 2.3 + 1.6), 5.0, 4)
	x.m.T = t0
	Publicos.bandeira(x, Vector3(x.W * 0.08, 0, -4.0), 8.0, Color("#c8a23a")); Publicos.carga(x, Vector3(-x.W * 0.2, 0, -3.6), 8); canhao(x, Vector3(4.6, 0.1, -2.4), -PI / 2, 0.8)
static func _farinha(x: Dictionary) -> void: # telheiro com forno redondo, prensa e roda de ralar
	piso(x, "terra", Vector3.ZERO, x.W, x.P); telheiro(x, Vector3(-x.W * 0.10, 0, -2.6), x.W * 0.70, x.P * 0.5, 3.0, 4, {cob = "palha", inc = 0.7}); var o := Vector3(-x.W * 0.30, 0, -6.0); x.m.torno("taipa", o, [Vector2(1.7, 0), Vector2(1.6, 0.9), Vector2(1.7, 0.95), Vector2(1.5, 1.05), Vector2(0, 0.95)], 18); x.m.torno("cal", o + Vector3(0, 0.97, 0), [Vector2(1.45, 0), Vector2(0, 0.06)], 18, Color("#efe2b8")); x.m.caixa("cal", o + Vector3(0, 0, 1.62), Vector3(0.7, 0.5, 0.05), Color(0.07, 0.04, 0.03), "f")
	var p := Vector3(-x.W * 0.02, 0, -6.4)
	for s in [-0.9, 0.9]:
		x.m.barra("tabua", p + Vector3(s, 0, 0), p + Vector3(s, 2.3, 0), 0.26, T)
	x.m.barra("tabua", p + Vector3(-1.1, 2.2, 0), p + Vector3(1.1, 2.2, 0), 0.3, T)
	x.m.torno("tabua", p, [Vector2(0.16, 0.6), Vector2(0.16, 2.8)], 8, T)
	x.m.torno("palha", p, [Vector2(0.5, 0), Vector2(0.55, 0.7), Vector2(0, 0.75)], 12)
	roda_dagua(x, Vector3(x.W * 0.15, 1.2, -5.0), 1.1)
	monte(x, Vector3(x.W * 0.34, 0, -4.6), 1.5, 1.1, "casca", Color(0.8, 0.6, 0.45))
	quartinho(x, Vector3(x.W * 0.20, 0, -x.P * 0.72), 7.0, 4.0, 0.0, 2.8)
	Publicos.carga(x, Vector3(-x.W * 0.32, 0, -x.P * 0.76), 6)
	Publicos.arvo(x, Vector3(x.W * 0.42, 0, -2.4), 4.6)
static func _rancho(x: Dictionary) -> void: # pouso comprido de palha, mulas amarradas e cangalhas
	piso(x, "terra", Vector3.ZERO, x.W, x.P); telheiro(x, Vector3(0, 0, -x.P * 0.36), x.W * 0.84, x.P * 0.34, 3.0, 6, {cob = "palha", inc = 0.7}); bl(x, Vector3(-x.W * 0.32, 0, -x.P * 0.40), x.W * 0.18, x.P * 0.26, 2.7, ["p", ".", ".", "."], {par = "taipa", c = Color.WHITE}); x.m.barra("tabua", Vector3(-x.W * 0.2, 1.0, -3.4), Vector3(x.W * 0.3, 1.0, -3.4), 0.14, T); for k in 5: x.m.barra("tabua", Vector3(-x.W * 0.2 + k * x.W * 0.125, 0, -3.4), Vector3(-x.W * 0.2 + k * x.W * 0.125, 1.1, -3.4), 0.18, T)
	if not x.lg:
		for k in 4:
			var t0 = x.m.T
			x.m.T = t0 * Transform3D(Basis(Vector3.UP, PI / 2 + 0.1 * k), Vector3(-x.W * 0.14 + k * x.W * 0.12, 0, -4.9))
			Veiculos.bicho(x.m, Vector3.ZERO, "cavalo", Color(["#6b4a34", "#4a3526", "#8a6a4a", "#5a4a40"][k]))
			x.m.T = t0
		Publicos.carga(x, Vector3(x.W * 0.05, 0, -x.P * 0.48), 10)
	var X: float = x.W / 2 - 0.6
	for s in [-1, 1]:
		cerca(x, Vector3(s * X, 0, -x.P * 0.74), Vector3(s * X, 0, -x.P + 0.6))
	cerca(x, Vector3(-X, 0, -x.P + 0.6), Vector3(X, 0, -x.P + 0.6))
	cerca(x, Vector3(-X, 0, -x.P * 0.74), Vector3(X, 0, -x.P * 0.74))
	gado(x, Vector3(0, 0, -x.P * 0.87), 4, 3.0, "cavalo")
	Publicos.arvo(x, Vector3(x.W * 0.43, 0, -2.4), 5.0)
static func _curral(x: Dictionary) -> void: # três cercados, coberta, cocho e gado
	piso(x, "terra", Vector3.ZERO, x.W, x.P)
	var X: float = x.W / 2 - 0.5
	var Z: float = x.P - 0.5
	for z in [-0.5, -Z]:
		cerca(x, Vector3(-X, 0, z), Vector3(X, 0, z))
	for q in [-X, -X * 0.34, X * 0.34, X]:
		cerca(x, Vector3(q, 0, -0.5), Vector3(q, 0, -Z))
	telheiro(x, Vector3(-X * 0.67, 0, -x.P * 0.55), X * 0.56, x.P * 0.36, 3.0, 3, {cob = "palha"})
	x.m.caixa("tabua", Vector3(X * 0.67, 0, -3.0), Vector3(X * 0.44, 0.7, 0.9), T, "fdet")
	x.m.caixa("espelho", Vector3(X * 0.67, 0.5, -3.0), Vector3(X * 0.42, 0.04, 0.76), Color.WHITE, "c")
	var cria: String = x.d.get("cri", "gal"); var t: String = {"gal": "galinha", "por": "porco", "cab": "cabra"}.get(cria, "galinha")
	for k in 3: gado(x, Vector3((k - 1) * X * 0.67, 0.05, -x.P * 0.36), {"gal": 9, "por": 4, "cab": 4}.get(cria, 6), X * 0.27, t)
	if x.cx: return
	if cria == "gal": # poleiro coberto com ninhos e milho no chão
		x.m.caixa("tabua", Vector3(X * 0.05, 0.9, -x.P * 0.8), Vector3(4.2, 1.7, 2.2), T); tel(x, Vector3(X * 0.05, 2.6, -x.P * 0.8 + 1.1), 4.2, 2.2, "duas", {cob = "palha"}); for s in [-1.9, 1.9]: for z in [0.2, -1.9]: x.m.caixa("tora", Vector3(X * 0.05 + s, 0, -x.P * 0.8 + z + 0.8), Vector3(0.18, 1.0, 0.18), TM, "fdet")
		x.m.barra("tabua", Vector3(X * 0.05, 0.95, -x.P * 0.8 + 1.1), Vector3(X * 0.05, 0.05, -x.P * 0.8 + 2.6), 0.5, T, 0.08)
	elif cria == "por": # chiqueiro: lama e cocho
		for q in 5: x.m.torno("borda" if false else "terra", Vector3((q - 2) * X * 0.36, 0.06, -x.P * (0.3 + 0.1 * (q % 2))), [Vector2(1.5, 0), Vector2(1.2, 0.05), Vector2(0, 0.06)], 12, Color(0.42, 0.34, 0.28))
		quartinho(x, Vector3(0, 0, -x.P * 0.78), 4.4, 2.8, 0.0, 1.7)
	else: # cabras: pedras para subir e abrigo
		for q in 4: Vida.pedra(x.m, "rocha", Vector3(-X * 0.1 + q * 0.9, 0, -x.P * 0.78 + (q % 2) * 0.8), Vector3(1.0 + 0.3 * (q % 2), 1.1, 1.0), q * 17, Color(1, 0.96, 0.9))
static func _engenho(x: Dictionary) -> void: # moenda com roda-d'água, casa das caldeiras e casa de purgar
	var W: float = x.W
	var P: float = x.P
	piso(x, "terra", Vector3.ZERO, W, P)
	if x.nv == 0:
		galp(x, Vector3(-W * 0.20, 0, -3.0), W * 0.36, P * 0.56, 4.8, ["AA", "..", "AA", ".."], {par = "reboco_rustico", c = BRANCO, volta = true, fundo = 3.0})
		roda_dagua(x, Vector3(-W * 0.42, 2.7, -P * 0.44), 3.0)
		for k in 4:
			x.m.caixa("pedra", Vector3(-W * 0.42 + (0.0), 0, -P * 0.6 - k * 2.2), Vector3(1.4, 4.6, 0.8))
		x.m.caixa("tabua", Vector3(-W * 0.42, 5.2, -P * 0.74), Vector3(1.2, 0.5, P * 0.5), T)
		bl(x, Vector3(W * 0.20, 0, -4.4), W * 0.42, P * 0.42, 3.8, ["jpj", "jj", "jj", "."], {par = "reboco_rustico", c = BRANCO})
		tel(x, Vector3(W * 0.20, 3.8, -4.4), W * 0.42, P * 0.42, "duas")
		Publicos.chamine(x, Vector3(W * 0.10, 0, -P * 0.74), 14.0, 1.0)
	else:
		var op := {par = "tijolo_velho", c = Color.WHITE, arco = 0.8, cob = "zinco"}
		galp(x, Vector3(-W * 0.20, 0, -2.6), W * 0.46, P * 0.72, 7.0, ["JgJ", "JJJ", "JJ", "JJJ"], op)
		galp(x, Vector3(W * 0.22, 0, -4.0), W * 0.32, P * 0.5, 5.0, ["jgj", "jj", "jj", "."], op)
		for k in 2:
			Publicos.chamine(x, Vector3(W * (0.14 + 0.2 * k), 0, -P * 0.86), 20.0, 1.2)
		x.m.torno("metal", Vector3(W * 0.42, 0, -P * 0.62), [Vector2(1.6, 0), Vector2(1.6, 5.0), Vector2(0, 5.8)], 18, Color("#c9a87a"))
	var s = x.m._s("planta"); for k in (3 if x.lg else 9): var i0: int = s.v.size(); Lavouras.planta(s, "acu", Vector3(W * 0.1 + (k % 5) * 0.7, 0, -1.2 - (k / 5) * 0.8), x.r, 1); Publicos._para(x.m, s, i0, 2.0)
	Publicos.veic(x, "carro_boi" if x.ano < 1920 else "caminhao_velho", Vector3(W * 0.30, 0.05, -2.0), PI)
static func _fazenda(x: Dictionary) -> void: # sede, terreiro de secagem, tulha e capela
	piso(x, "grama", Vector3.ZERO, x.W, x.P, GRAMA); piso(x, "terra", Vector3(x.W * 0.10, 0, -x.P * 0.52), x.W * 0.7, x.P * 0.44, Color.WHITE, 0.08); var d: Dictionary = x.d.duplicate(); d.mod = "Casa-grande" if x.ano < 1840 else ("Sede de café" if x.ano < 1945 else "Fazenda de alpendre"); d.w = minf(x.W * 0.5, 16.0); d.d = 9.0; d.pav = 1; d.hp = 3.4; d.par = "reboco_rustico"; var t0 = x.m.T; x.m.T = t0 * Transform3D(Basis(), Vector3(-x.W * 0.18, 0, -3.2)); if not x.cx: Casas.constroi(x.m, d)
	else: bl(x, Vector3.ZERO, d.w, d.d, 4.6, []); tel(x, Vector3(0, 4.6, 0), d.w, d.d, "quatro")
	x.m.T = t0; galp(x, Vector3(x.W * 0.32, 0, -2.4), x.W * 0.26, x.P * 0.38, 3.8, ["g", "j", "g", "j"], {par = "reboco_rustico", c = x.c}); for k in 3: x.m.caixa("telha", Vector3(-x.W * 0.12 + k * x.W * 0.18, 0.02, -x.P * 0.72), Vector3(x.W * 0.15, 0.12, x.P * 0.26), Color(0.9, 0.7, 0.55)); monte(x, Vector3(-x.W * 0.12 + k * x.W * 0.18, 0.1, -x.P * 0.72), 1.5, 0.5, "terra", Color(0.9, 0.55, 0.4))
	cerca(x, Vector3(-x.W / 2 + 0.4, 0, -0.5), Vector3(-x.W * 0.04, 0, -0.5)); cerca(x, Vector3(x.W * 0.06, 0, -0.5), Vector3(x.W / 2 - 0.4, 0, -0.5)); Publicos.arvo(x, Vector3(-x.W * 0.44, 0, -x.P * 0.66), 6.0); Publicos.arvo(x, Vector3(x.W * 0.12, 0, -3.0), 6.4, 1); gado(x, Vector3(-x.W * 0.36, 0, -x.P * 0.86), 2, 2.0, "cavalo")
static func _alquimista(x: Dictionary) -> void: # casa torta, torrinha, chaminé e vidros coloridos
	piso(x, "terra", Vector3(0, 0, -0.2), x.W - 0.8, x.P - 0.4); var o := Vector3(x.W * 0.10, 0, -1.4); var p: float = x.P - 2.4; var w: float = x.W * 0.62; Publicos.base(x, o, w, p, 0.6); bl(x, o, w, p, 3.2, ["pj", "j", ".", "j"], {par = "pedra", c = Color.WHITE}); bl(x, o + Vector3(0.2, 3.2, 0.3), w + 0.5, p + 0.5, 2.7, ["jj", "j", ".", "j"], {par = "reboco_rustico", c = Color("#d9cfa8")}); tel(x, o + Vector3(0.2, 5.9, 0.3), w + 0.5, p + 0.5, "frente", {inc = 1.0}); var t := o + Vector3(-w / 2 - 0.7, 0, -1.6); x.m.torno("pedra", t, [Vector2(1.6, -0.2), Vector2(1.4, 7.4), Vector2(1.7, 7.6)], 8 if x.lg else 16, Color.WHITE); x.m.torno("telha_solta", t + Vector3(0, 7.6, 0), [Vector2(2.0, 0), Vector2(0.7, 2.4), Vector2(0.1, 4.2), Vector2(0, 4.2)], 10, Color("#5a4a78")); x.m.caixa("tijolo_velho", o + Vector3(w * 0.36, 0, -p * 0.7), Vector3(1.0, 9.6, 0.9))
	if not x.lg:
		for k in 7:
			x.m.torno("vidro_antigo" if false else "cal", o + Vector3(-w * 0.1 + k * 0.34, 1.0, 0.42), [Vector2(0.05, 0), Vector2(0.12, 0.08), Vector2(0.1, 0.24), Vector2(0.035, 0.32), Vector2(0.04, 0.42), Vector2(0, 0.42)], 8, Color(["#6a3d8f", "#3f8a5a", "#c8a23a", "#b8322a", "#2f6f9a", "#7fb0a0", "#c8607a"][k]))
			x.m.caixa("tabua", o + Vector3(w * 0.02, 0.9, 0.42), Vector3(2.8, 0.1, 0.4), T)
		for k in 5:
			Casas.planta(x, Vector3(-x.W * 0.4 + k * 0.7, 0.05, -0.8), 0.6)

# ================================================================ água e feira
static func _poco(x: Dictionary) -> void: # boca de pedra, sarilho com corda e balde, telhadinho; do século XX em diante, bomba de ferro
	var m: Malha = x.m; var t0 := m.T; m.T = t0 * Transform3D(Basis(), Vector3(0, 0, -x.P * 0.5)); var s: int = x.d.semente; var ped := Color([0xd8d0c0ff, 0xc9b79cff, 0xbfc0baff][s % 3]); var n := 10 if x.lg else 26
	m.torno("paralelo" if x.ano > 1800 else "terra", Vector3(0, -0.05, 0), [Vector2(3.0, 0), Vector2(2.9, 0.14), Vector2(0, 0.14)], n, Color(0.95, 0.9, 0.84)); m.torno("pedra", Vector3.ZERO, [Vector2(1.18, 0), Vector2(1.14, 0.88), Vector2(1.24, 0.92), Vector2(1.24, 1.06), Vector2(0.86, 1.06), Vector2(0.84, 0.3)], n, ped); m.torno("espelho", Vector3(0, 0.42, 0), [Vector2(0.86, 0), Vector2(0, 0.001)], n, Color(0.35, 0.45, 0.5))
	for e in [-1.0, 1.0]: m.barra("tora", Vector3(e * 1.06, 0.0, 0), Vector3(e * 1.06, 2.35, 0), 0.17, Color(0.62, 0.48, 0.36)); m.barra("tora", Vector3(e * 1.06, 1.75, 0), Vector3(e * 0.55, 2.3, 0), 0.10, Color(0.62, 0.48, 0.36))
	m.barra("tora", Vector3(-1.3, 2.32, 0), Vector3(1.3, 2.32, 0), 0.13, Color(0.6, 0.46, 0.34)); m.barra("tora", Vector3(-1.22, 1.72, 0), Vector3(1.22, 1.72, 0), 0.20, Color(0.7, 0.55, 0.42)) # sarilho
	var pal: bool = s % 2 == 0 and int(x.ano) < 1850; var mt := "palha" if pal else "telha"
	for l in [1.0, -1.0]: m.quad(mt, Vector3(-1.55 * l, 2.2, 1.05 * l), Vector3(1.55 * l, 2.2, 1.05 * l), Vector3(1.55 * l, 3.05, 0), Vector3(-1.55 * l, 3.05, 0), Color(0.95, 0.9, 0.85)); m.quad("tabua", Vector3(1.55 * l, 2.17, 1.05 * l), Vector3(-1.55 * l, 2.17, 1.05 * l), Vector3(-1.55 * l, 3.02, 0), Vector3(1.55 * l, 3.02, 0), Color(0.6, 0.5, 0.4))
	for l in [1.0, -1.0]: m.barra("tabua", Vector3(-1.55, 2.18, 1.03 * l), Vector3(1.55, 2.18, 1.03 * l), 0.08, TM); for z in [1.5, -1.5]: m.barra("tabua", Vector3(z, 2.2, 1.05 * l), Vector3(z, 3.04, 0), 0.09, TM)
	m.barra("tabua", Vector3(-1.58, 3.08, 0), Vector3(1.58, 3.08, 0), 0.14, TM); m.barra("tora", Vector3(0.1, 1.64, 0), Vector3(0.1, 1.24, 0), 0.03, Color("#cdb98a"))
	if not x.lg:
		for k in 5: m.barra("tora", Vector3(0.02 + k * 0.05, 1.62, 0.02), Vector3(0.02 + k * 0.05, 1.83, 0.02), 0.045, Color("#cdb98a")) # voltas da corda
		m.barra("ferro", Vector3(1.22, 1.72, 0), Vector3(1.38, 1.72, 0), 0.05, FERRO); m.barra("ferro", Vector3(1.38, 1.72, 0), Vector3(1.38, 1.36, 0.18), 0.05, FERRO); m.barra("tabua", Vector3(1.38, 1.36, 0.18), Vector3(1.62, 1.36, 0.18), 0.06, TM) # manivela
		for q in [Vector3(0.1, 0.96, 0), Vector3(-0.72, 1.06, 0.72), Vector3(1.7, 0.1, 1.3)]: m.torno("tabua", q, [Vector2(0.15, 0), Vector2(0.20, 0.3), Vector2(0.17, 0.3), Vector2(0.14, 0.08), Vector2(0, 0.08)], 10, Color(1.5, 1.25, 0.95)); m.torno("ferro", q + Vector3(0, 0.2, 0), [Vector2(0.192, 0), Vector2(0.196, 0.04)], 10, FERRO)
		for k in 3: m.torno("barro" if Materiais.M.has("barro") else "terra", Vector3(-1.9 + k * 0.42, 0.1, 1.4 - k * 0.2), [Vector2(0.10, 0), Vector2(0.20, 0.18), Vector2(0.17, 0.34), Vector2(0.08, 0.42), Vector2(0.11, 0.5), Vector2(0, 0.5)], 10, Color("#b4683f")) # potes
	m.T = t0
static func _chafariz(x: Dictionary) -> void:
	var c := Vector3(0, 0, -x.P * 0.5); piso(x, "paralelo", Vector3(0, 0, -0.3), x.W - 1.6, x.P - 0.6); var t0 = x.m.T; x.m.T = t0 * Transform3D(Basis(), c)
	if x.nv == 0 and int(x.d.semente) % 2: Praca._bebedouro(x.m)
	elif x.nv == 0: # tanque redondo com taça
		x.m.torno("cantaria", Vector3.ZERO, [Vector2(3.0, 0), Vector2(3.0, 0.8), Vector2(3.15, 0.86), Vector2(3.15, 1.0), Vector2(2.7, 1.0), Vector2(2.7, 0.5)], 12 if x.lg else 30, PEDRA); x.m.torno("espelho", Vector3(0, 0.8, 0), [Vector2(2.72, 0), Vector2(0, 0.001)], 24); x.m.torno("cantaria", Vector3.ZERO, [Vector2(0.6, 0), Vector2(0.36, 1.0), Vector2(0.3, 2.0), Vector2(1.4, 2.4), Vector2(1.45, 2.6), Vector2(1.2, 2.55), Vector2(0.3, 2.4), Vector2(0.22, 3.4), Vector2(0.4, 3.6), Vector2(0, 4.1)], 10 if x.lg else 22, PEDRA)
	else: # caixa-d'água elevada
		x.m.torno("cantaria", Vector3.ZERO, [Vector2(3.0, 0), Vector2(2.6, 0.8), Vector2(2.3, 0.8), Vector2(2.1, 7.0), Vector2(3.2, 7.8), Vector2(3.2, 8.0)], 10 if x.lg else 22, PEDRA)
	if x.nv: x.m.torno("reboco" if x.ano < 1920 else "concreto", Vector3(0, 7.9, 0), [Vector2(3.1, 0), Vector2(3.1, 4.0), Vector2(3.4, 4.2), Vector2(3.4, 4.5)], 10 if x.lg else 24, x.c); x.m.torno("telha_solta", Vector3(0, 12.4, 0), [Vector2(3.5, 0), Vector2(1.2, 1.4), Vector2(0, 1.9)], 12, Color("#a5664a")); if int(x.d.semente) % 2: x.m.torno("cantaria", Vector3(0, 0, -3.6), [Vector2(1.6, 0), Vector2(1.4, 8.0), Vector2(2.4, 8.0)], 14, PEDRA)
	x.m.T = t0
static func _lavadouro(x: Dictionary) -> void: # telheiro sobre tanques compridos, varais
	piso(x, "paralelo", Vector3.ZERO, x.W, x.P); telheiro(x, Vector3(-x.W * 0.10, 0, -1.6), x.W * 0.70, x.P * 0.72, 3.2, 5, {mat = "cantaria", cp = PEDRA, e = 0.36}); for k in 2: var o := Vector3(-x.W * 0.10, 0, -x.P * (0.34 + 0.28 * k)); x.m.caixa("cantaria", o, Vector3(x.W * 0.60, 0.8, 1.7), PEDRA, "fdetc"); x.m.caixa("espelho", o + Vector3(0, 0.8, 0), Vector3(x.W * 0.56, 0.03, 1.0), Color.WHITE, "c"); for i in 8: for s in [-1, 1]: x.m.quad("cantaria", o + Vector3(-x.W * 0.26 + i * x.W * 0.072, 0.62 if s > 0 else 0.95, s * 1.0 if s > 0 else -0.5), o + Vector3(-x.W * 0.26 + i * x.W * 0.072 + 0.9, 0.62 if s > 0 else 0.95, s * 1.0 if s > 0 else -0.5), o + Vector3(-x.W * 0.26 + i * x.W * 0.072 + 0.9, 0.95 if s > 0 else 0.62, 0.5 if s > 0 else -1.0), o + Vector3(-x.W * 0.26 + i * x.W * 0.072, 0.95 if s > 0 else 0.62, 0.5 if s > 0 else -1.0), Color("#c9c0b0")) if not x.lg else null
	for k in 2: Casas.varal(x, Vector3(x.W * 0.29, 1.9, -1.8 - k * 3.4), Vector3(x.W * 0.48, 1.9, -1.8 - k * 3.4))
static func _fossa(x: Dictionary) -> void: # tampas de pedra e respiro
	piso(x, "terra", Vector3(0, 0, -x.P * 0.2), x.W * 0.7, x.P * 0.6); for s in [-1, 1]: var o := Vector3(s * 2.0, 0, -x.P * 0.5); x.m.torno("pedra", o, [Vector2(1.6, -0.2), Vector2(1.6, 0.5), Vector2(1.4, 0.5)], 14, Color.WHITE); x.m.torno("tabua", o + Vector3(0, 0.45, 0), [Vector2(1.42, 0), Vector2(1.42, 0.12), Vector2(0, 0.12)], 14, T); x.m.torno("telha_solta", o + Vector3(0, 0, -1.9), [Vector2(0.12, 0), Vector2(0.12, 1.6), Vector2(0.2, 1.65), Vector2(0, 1.8)], 8, Color("#a5664a"))
	cerca(x, Vector3(-x.W * 0.38, 0, -x.P * 0.16), Vector3(x.W * 0.38, 0, -x.P * 0.16)); Publicos.arvo(x, Vector3(x.W * 0.36, 0, -x.P * 0.84), 3.0)
static func _sumidouro(x: Dictionary) -> void: # leitos de cascalho em canteiros
	piso(x, "grama", Vector3.ZERO, x.W, x.P, GRAMA); for i in 4: for j in 2: var o := Vector3(-x.W * 0.36 + i * x.W * 0.24, 0, -x.P * (0.12 + 0.44 * j)); var w: float = x.W * 0.20; var p: float = x.P * 0.34; x.m.caixa("pedra", o + Vector3(0, -0.2, -p / 2), Vector3(w, 0.7, p), Color.WHITE, "fdetc"); x.m.caixa("rocha", o + Vector3(0, 0.49, -p / 2), Vector3(w - 0.6, 0.04, p - 0.6), Color(1.6, 1.55, 1.45), "c"); x.m.torno("telha_solta", o + Vector3(0, 0.4, -p / 2), [Vector2(0.16, 0), Vector2(0.16, 0.8), Vector2(0, 0.95)], 8, Color("#a5664a"))
	x.m.barra("tabua", Vector3(-x.W * 0.45, 0.5, -x.P * 0.5), Vector3(x.W * 0.45, 0.5, -x.P * 0.5), 0.5, T, 0.3); quartinho(x, Vector3(x.W * 0.40, 0, -0.6), 3.6, 2.4, 0.0, 2.4)
static func _acude(x: Dictionary) -> void: # espelho d'água cercado por barragem de terra e pedra
	var m: Malha = x.m; var c := Vector3(0, 0, -x.P / 2); var N := 16 if x.lg else 36; var s := m._s("borda"); var k0 := s.v.size(); var F := [[1.0, 0.02, 0.0], [0.94, 0.7, 1.0], [0.86, 1.35, 1.0], [0.80, 1.35, 1.0], [0.68, 0.7, 1.0]]; var rr := func(a: float) -> float: return 1.0 + 0.05 * sin(a * 3.0 + int(x.d.semente)) + 0.03 * sin(a * 5.0)
	for q in F: for i in N: var a := TAU * i / N; var v: Vector3 = c + Vector3(cos(a) * x.W * 0.5 * q[0] * rr.call(a), q[1], sin(a) * x.P * 0.5 * q[0] * rr.call(a)); s.v.append(m.T * v); s.n.append((m.T.basis * Vector3(cos(a) * (0.5 if q[0] > 0.83 else -0.5), 1, sin(a) * (0.5 if q[0] > 0.83 else -0.5))).normalized()); s.c.append(Color(1, 1, 1, q[2])); s.t.append_array([1.0, 0.0, 0.0, 1.0]); s.uv.append(Vector2(v.x, v.z))
	for j in F.size() - 1: for i in N: var a := k0 + j * N + i; var b := k0 + j * N + (i + 1) % N; s.i.append_array([a, b + N, a + N, a, b, b + N])
	var e := m._s("espelho"); var k1 := e.v.size(); for i in N + 1: var a := TAU * i / N; var v: Vector3 = c + Vector3(0, 0.95, 0) + (Vector3(cos(a) * x.W * 0.5 * 0.74 * rr.call(a), 0, sin(a) * x.P * 0.5 * 0.74 * rr.call(a)) if i < N else Vector3.ZERO); e.v.append(m.T * v); e.n.append(Vector3.UP); e.c.append(Color.WHITE); e.t.append_array([1.0, 0.0, 0.0, 1.0]); e.uv.append(Vector2(v.x, v.z))
	for i in N: e.i.append_array([k1 + N, k1 + i, k1 + (i + 1) % N])
	m.caixa("pedra", Vector3(0, -0.3, -1.6), Vector3(5.0, 1.8, 2.6))
	m.caixa("tabua", Vector3(0, 1.5, -1.6), Vector3(5.4, 0.16, 1.4), T)
	for q in [-1, 1]:
		m.barra("tabua", Vector3(q * 1.0, 1.5, -2.6), Vector3(q * 1.0, 3.0, -2.6), 0.16, T)
	m.barra("tabua", Vector3(-1.2, 2.9, -2.6), Vector3(1.2, 2.9, -2.6), 0.16, T)
	m.caixa("tabua", Vector3(0, 0.8, -2.7), Vector3(1.8, 1.7, 0.12), T)
	Publicos.arvo(x, Vector3(x.W * 0.42, 0.3, -x.P * 0.14), 4.6)
	Publicos.arvo(x, Vector3(-x.W * 0.43, 0.3, -x.P * 0.84), 5.2)
static func _feira(x: Dictionary) -> void:
	piso(x, "paralelo", Vector3.ZERO, x.W, x.P); if x.nv == 0: # barracas de pano e balaios
		var C := ["#c8573a", "#d9a83f", "#3f7a94", "#6f9a68", "#e6dcc0", "#a84a6a"]; for i in 3: for j in 3: if i != 1 or j != 1: barraca(x, Vector3((i - 1) * x.W * 0.31, 0, -x.P * (0.18 + 0.31 * j)), Color(C[(i * 3 + j + int(x.d.semente)) % 6]))
		Publicos.arvo(x, Vector3(0, 0, -x.P * 0.5), 6.4)
	else: # mercado de ferro e vidro, com bancas em volta
		var w: float = x.W * 0.84; var p: float = x.P * 0.72; var o := Vector3(0, 0, -x.P * 0.14); Publicos.base(x, o, w, p, 0.5, "cantaria"); bl(x, o, w, p, 5.0, ["AAPAA", "AAAA", "AAAAA", "AAAA"], {par = "tijolo_velho", c = Color.WHITE, fundo = 1.4}); Publicos.friso(x, o + Vector3(0, 5.0, 0), w, p, 0.35, Color("#2f5a4a")); tel(x, o + Vector3(0, 5.0, 0), w, p, "quatro", {cob = "zinco", inc = 0.45}); var l := o + Vector3(0, 6.6, -p * 0.32); x.m.caixa("vidro_antigo", l + Vector3(0, 0, -p * 0.18), Vector3(w * 0.4, 1.8, p * 0.36), Color(0.4, 0.55, 0.5), "fdet"); tel(x, l + Vector3(0, 1.8, 0), w * 0.4, p * 0.36, "quatro", {cob = "zinco", inc = 0.5})
		for s in [-1, 1]:
			Publicos.torrao(x, o + Vector3(s * (w / 2 - 1.4), 4.6, -1.2), 2.8, 4.6, "bico", {par = "tijolo_velho", c = Color.WHITE, relogio = s < 0, jan = false})
		for k in 4:
			barraca(x, Vector3(-x.W * 0.36 + k * x.W * 0.24, 0, -1.2), Color(["#c8573a", "#d9a83f", "#3f7a94", "#6f9a68"][k]), 0.7)
static func barraca(x: Dictionary, o: Vector3, c: Color, e := 1.0) -> void: # quatro paus, pano listrado e tabuleiro com frutas
	var m: Malha = x.m; var w := 3.4 * e; var p := 2.6 * e; var h := 2.3 * maxf(e, 0.85); for a in [-1, 1]: for b in [-1, 1]: m.barra("tabua", o + Vector3(a * w / 2, 0, b * p / 2), o + Vector3(a * w / 2, h, b * p / 2), 0.1, T)
	var n := 2 if x.lg else 6; for i in n: var xa := -w / 2 - 0.15 + (w + 0.3) * i / n; var xb := -w / 2 - 0.15 + (w + 0.3) * (i + 1) / n; var cc := c if i % 2 == 0 else BRANCO; for s in [1, -1]: var q := [o + Vector3(xa, h, s * (p / 2 + 0.3)), o + Vector3(xb, h, s * (p / 2 + 0.3)), o + Vector3(xb, h + 0.8 * e, 0), o + Vector3(xa, h + 0.8 * e, 0)]; q = vira(q, s < 0); m.quad("vela", q[0], q[1], q[2], q[3], cc); q.reverse(); m.quad("vela", q[0], q[1], q[2], q[3], cc.darkened(0.2))
	m.caixa("tabua", o + Vector3(0, 0, p * 0.2), Vector3(w * 0.92, 0.85, p * 0.5), T); if x.lg: return
	var F := ["#e0a030", "#c8402a", "#6f9a3a", "#8a5a34", "#e6d08a", "#7a3a5a"]; for i in 5: var q := o + Vector3(-w * 0.36 + i * w * 0.18, 0.85, p * 0.2); m.torno("palha", q, [Vector2(0.2, 0), Vector2(0.27, 0.16), Vector2(0.24, 0.16)], 8); m.torno("cal", q + Vector3(0, 0.1, 0), [Vector2(0.23, 0), Vector2(0.16, 0.12), Vector2(0, 0.18)], 8, Color(F[(i + int(o.x)) % 6 if o.x >= 0 else i]))

# ================================================================ esporte e bicicletas
static func arquib(x: Dictionary, o: Vector3, w: float, n: int, giro: float, c := CON) -> void: # degraus de frente para +z
	var t0 = x.m.T; x.m.T = t0 * Transform3D(Basis(Vector3.UP, giro), o); for k in n: x.m.caixa("concreto", Vector3(0, 0, -0.45 - k * 0.9), Vector3(w, 0.5 + k * 0.5, 0.9), c, "fdetc"); if not x.cx: x.m.caixa("cal", Vector3(0, 0.5 + k * 0.5, -0.6 - k * 0.9), Vector3(w - 0.2, 0.06, 0.4), [Color("#3f6f8a"), Color("#d9a83f"), BRANCO][k % 3])
	x.m.T = t0
static func _risco(x: Dictionary, c: Vector3, a: Vector3, b: Vector3) -> void:
	var u := (b - a).normalized() * 0.07; var s := Vector3(-u.z, 0, u.x); x.m.quad("cal", c + a - s, c + b - s, c + b + s, c + a + s, BRANCO); x.m.quad("cal", c + a + s, c + b + s, c + b - s, c + a - s, BRANCO)
static func campo(x: Dictionary, c: Vector3, w: float, p: float) -> void: # gramado listrado, linhas e traves
	for k in 8: piso(x, "grama", c + Vector3(-w / 2 + w * (k + 0.5) / 8, 0, p / 2), w / 8, p, GRAMA if k % 2 else Color(0.72, 0.85, 0.62), 0.1)
	var X := w / 2 - 0.8; var Z := p / 2 - 0.8; var y := 0.13; for q in [[-X, -Z, X, -Z], [X, -Z, X, Z], [X, Z, -X, Z], [-X, Z, -X, -Z], [0, -Z, 0, Z], [-X, -Z * 0.5, -X * 0.7, -Z * 0.5], [-X * 0.7, -Z * 0.5, -X * 0.7, Z * 0.5], [-X * 0.7, Z * 0.5, -X, Z * 0.5], [X, -Z * 0.5, X * 0.7, -Z * 0.5], [X * 0.7, -Z * 0.5, X * 0.7, Z * 0.5], [X * 0.7, Z * 0.5, X, Z * 0.5]]: _risco(x, c, Vector3(q[0], y, q[1]), Vector3(q[2], y, q[3]))
	for k in 20: var a := TAU * k / 20; var b := TAU * (k + 1) / 20; _risco(x, c, Vector3(cos(a) * p * 0.14, y, sin(a) * p * 0.14), Vector3(cos(b) * p * 0.14, y, sin(b) * p * 0.14))
	for s in [-1, 1]:
		for z in [-1.4, 1.4]:
			x.m.barra("cal", c + Vector3(s * X, 0, z), c + Vector3(s * X, 1.9, z), 0.12, BRANCO)
		x.m.barra("cal", c + Vector3(s * X, 1.9, -1.4), c + Vector3(s * X, 1.9, 1.4), 0.12, BRANCO)
static func _campo(x: Dictionary) -> void:
	piso(x, "terra", Vector3.ZERO, x.W, x.P)
	campo(x, Vector3(0, 0, -x.P * 0.42), x.W - 3.0, x.P * 0.68)
	var w: float = x.W * 0.66
	if x.ano < 1940:
		for k in 4:
			x.m.caixa("tabua", Vector3(0, 0.0, -x.P * 0.80 - k * 0.8), Vector3(w, 0.5 + k * 0.45, 0.8), T, "fdetc")
		telheiro(x, Vector3(0, 0, -x.P * 0.80), w, 3.6, 4.4, 6, {cob = "zinco"})
	else:
		arquib(x, Vector3(0, 0, -x.P * 0.80), w, 5, 0.0)
		x.m.caixa("concreto", Vector3(0, 5.2, -x.P * 0.80 - 2.0), Vector3(w, 0.24, 4.6), CON)
		for k in 5:
			x.m.barra("concreto", Vector3(-w * 0.46 + k * w * 0.23, 0, -x.P + 0.8), Vector3(-w * 0.46 + k * w * 0.23, 5.3, -x.P + 0.8), 0.36, CON)
		for s in [-1, 1]:
			Ruas.poste_novo(x.m, Vector3(s * (x.W / 2 - 0.6), 0.05, -1.0), Vector3(-s * 0.7, 0, -0.7)) if not x.lg else null
	Publicos.grade(x, Vector3(-x.W / 2 + 0.3, 0, -0.3), Vector3(x.W / 2 - 0.3, 0, -0.3), 1.3, BRANCO)
static func _anel(x: Dictionary, c: Vector3, a: float, k: float) -> Vector3: var ca := cos(a); var sa := sin(a); return c + Vector3(signf(ca) * pow(absf(ca), 0.72) * (x.W * 0.30 + k * x.W * 0.185), 0, signf(sa) * pow(absf(sa), 0.72) * (x.P * 0.23 + k * x.P * 0.255))
static func _estadio(x: Dictionary) -> void: # anel de arquibancadas, marquise e refletores
	piso(x, "concreto", Vector3.ZERO, x.W, x.P, Color(1.0, 1.0, 0.98)); var c := Vector3(0, 0, -x.P / 2); campo(x, c, x.W * 0.52, x.P * 0.36); var N := 20 if x.lg else 44; var n := 5 if x.lg else 11; var A: float = x.W * 0.30; var B: float = x.P * 0.23
	var H := 13.0; var CT := [Color("#3f6f8a"), Color("#d9dcd8"), Color("#d9a83f"), Color("#c9ced0")]
	for i in N:
		var a := TAU * i / N; var b := TAU * (i + 1) / N; var cc: Color = CT[(i * 8 / N) % 4]
		for k in n: var k0 := float(k) / n; var k1 := float(k + 1) / n; var y0 := 0.6 + H * pow(k0, 1.25); var y1 := 0.6 + H * pow(k1, 1.25); var u := Vector3(0, 1, 0); var P0: Vector3 = _anel(x, c, a, k0); var P1: Vector3 = _anel(x, c, b, k0); var P2: Vector3 = _anel(x, c, b, k1); var P3: Vector3 = _anel(x, c, a, k1); x.m.quad("concreto", P0 + u * y0, P1 + u * y0, P1 + u * y1, P0 + u * y1, CON); x.m.quad("cal", P0 + u * y1, P1 + u * y1, P2 + u * y1, P3 + u * y1, cc if k % 4 != 3 else CON)
		var O: Vector3 = _anel(x, c, a, 1.0); var Q: Vector3 = _anel(x, c, b, 1.0); var t := Vector3(0, H + 0.6, 0); x.m.quad("concreto", Q + Vector3(0, H * 0.32, 0), O + Vector3(0, H * 0.32, 0), O + t, Q + t, CON); x.m.quad("cal", Q * Vector3(0.97, 1, 1), O * Vector3(0.97, 1, 1), O * Vector3(0.97, 1, 1) + Vector3(0, H * 0.32, 0), Q * Vector3(0.97, 1, 1) + Vector3(0, H * 0.32, 0), Color(0.16, 0.17, 0.18)); x.m.barra("concreto", O - Vector3(0, 0.3, 0), O + t + Vector3(0, 3.4, 0), 0.6, CON)
		var I: Vector3 = _anel(x, c, a, 0.52); var J: Vector3 = _anel(x, c, b, 0.52); var up := Vector3(0, H + 4.0, 0); var ui := Vector3(0, H + 2.6, 0); x.m.quad("metal", J + ui, I + ui, O + up, Q + up, Color("#eceeee")); x.m.quad("cal", I + ui - Vector3(0, 0.3, 0), J + ui - Vector3(0, 0.3, 0), Q + up - Vector3(0, 0.3, 0), O + up - Vector3(0, 0.3, 0), Color("#c9ced0"))
	for s in [-1, 1]: for z in [-1, 1]: var o := c + Vector3(s * x.W * 0.44, 0, z * x.P * 0.44); Publicos.mastro_ferro(x, o, 26.0, 0.9, Color("#b9bec2"), false); x.m.caixa("aluminio", o + Vector3(0, 25.4, 0), Vector3(4.2, 2.6, 0.5), Color("#dfe3e4")); for k in 8: x.m.caixa("luz", o + Vector3(-1.5 + (k % 4) * 1.0, 25.8 + (k / 4) * 1.1, -z * 0.3), Vector3(0.6, 0.6, 0.1), Color.WHITE)
static func _bici(x: Dictionary) -> void: # estação de aluguel: totem e bicicletas presas
	piso(x, "concreto", Vector3(0, 0, -0.4), x.W - 1.0, x.P - 0.8, CON)
	var c := Color("#d9803a")
	x.m.caixa("lataria", Vector3(-x.W * 0.40, 0, -x.P * 0.4), Vector3(0.8, 2.3, 0.4), Color("#3f8a5a"))
	x.m.caixa("aluminio", Vector3(x.W * 0.05, 0.05, -x.P * 0.42), Vector3(x.W * 0.74, 0.16, 0.4), Color("#5a6468"))
	var n := 8
	for k in n:
		var o := Vector3(-x.W * 0.28 + k * x.W * 0.095, 0, -x.P * 0.34)
		x.m.caixa("aluminio", o + Vector3(0, 0.1, -0.9), Vector3(0.2, 0.8, 0.2), Color("#8d9396"))
		if k != 3 and not x.lg:
			var t0 = x.m.T
			x.m.T = t0 * Transform3D(Basis(Vector3.UP, PI / 2), o)
			for X in [-0.52, 0.52]:
				Veiculos.roda(x.m, Vector3(X, 0.34, 0), 0.34, "ferro", FERRO, 6)
			for l in [[Vector3(-0.52, 0.34, 0), Vector3(-0.16, 0.8, 0)], [Vector3(-0.16, 0.85, 0), Vector3(0.4, 0.86, 0)], [Vector3(0.52, 0.34, 0), Vector3(0.38, 1.0, 0)], [Vector3(-0.02, 0.32, 0), Vector3(-0.2, 0.92, 0)], [Vector3(-0.02, 0.32, 0), Vector3(0.4, 0.8, 0)], [Vector3(-0.52, 0.34, 0), Vector3(-0.02, 0.32, 0)], [Vector3(0.36, 1.0, -0.25), Vector3(0.36, 1.0, 0.25)]]:
				x.m.barra("ferro", l[0], l[1], 0.05, c)
			x.m.caixa("borracha", Vector3(-0.2, 0.92, 0), Vector3(0.26, 0.06, 0.14), FERRO)
			x.m.T = t0
	x.m.caixa("vidro_carro", Vector3(x.W * 0.05, 2.5, -x.P * 0.44), Vector3(x.W * 0.76, 0.1, 2.4))
	for s in [-1, 1]:
		x.m.barra("aluminio", Vector3(x.W * 0.05 + s * x.W * 0.34, 0, -x.P * 0.56), Vector3(x.W * 0.05 + s * x.W * 0.34, 2.5, -x.P * 0.56), 0.12, Color("#b9bec2"))
	Publicos.arvo(x, Vector3(x.W * 0.40, 0, -x.P + 1.2), 4.0)

# --- Logística ---
static func _mulas(x: Dictionary) -> void: # estrebaria de baias abertas, cocho e cangalhas
	var W: float = x.W; var P: float = x.P; var z := -P * 0.42; piso(x, "terra", Vector3.ZERO, W, P)
	telheiro(x, Vector3(0, 0, z), W * 0.84, P * 0.34, 3.2, 6, {cob = "palha" if x.ano < 1700 else "telha", inc = 0.62})
	bl(x, Vector3(-W * 0.33, 0, z - 0.3), W * 0.17, P * 0.32, 3.0, ["p", ".", ".", "."], {par = "taipa", c = Color.WHITE})
	x.m.caixa("taipa", Vector3(W * 0.08, 0, z - P * 0.33), Vector3(W * 0.66, 2.9, 0.24), Color.WHITE)
	for k in 5:
		var X := -W * 0.22 + k * W * 0.145
		x.m.caixa("tabua", Vector3(X, 0, z - P * 0.18), Vector3(0.12, 1.5, P * 0.27), T)
		if k < 4:
			x.m.caixa("tabua", Vector3(X + W * 0.072, 0.5, z - P * 0.305), Vector3(W * 0.12, 0.45, 0.5), TM)
			if not x.lg: _animal(x, Vector3(X + W * 0.072, 0, z - P * 0.13), PI / 2 + 0.08 * (k - 1.5), "cavalo", ["#6b4a34", "#4a3526", "#8a6a4a", "#5a4a40"][k])
	if not x.lg:
		x.m.caixa("tabua", Vector3(W * 0.2, 0, -P * 0.17), Vector3(3.0, 0.55, 0.8), TM); x.m.quad("espelho", Vector3(W * 0.2 - 1.35, 0.48, -P * 0.17 + 0.28), Vector3(W * 0.2 + 1.35, 0.48, -P * 0.17 + 0.28), Vector3(W * 0.2 + 1.35, 0.48, -P * 0.17 - 0.28), Vector3(W * 0.2 - 1.35, 0.48, -P * 0.17 - 0.28))
		Publicos.veic(x, "tropa_mulas", Vector3(-W * 0.10, 0.06, -P * 0.10), 0.0); Publicos.carga(x, Vector3(W * 0.36, 0, z + 1.2), 7)
		for k in 3: x.m.caixa("palha", Vector3(-W * 0.30 + k * 0.9, 0, -P * 0.88), Vector3(0.8, 0.6 + 0.5 * (k % 2), 1.4), Color(1.0, 0.92, 0.7))
	var C: float = W / 2 - 0.5; for s in [-1, 1]: cerca(x, Vector3(s * C, 0, z - P * 0.34), Vector3(s * C, 0, -P + 0.5))
	cerca(x, Vector3(-C, 0, -P + 0.5), Vector3(C, 0, -P + 0.5))
static func _animal(x: Dictionary, o: Vector3, giro: float, t: String, c: String) -> void:
	var t0: Transform3D = x.m.T; x.m.T = t0 * Transform3D(Basis(Vector3.UP, giro), o); Veiculos.bicho(x.m, Vector3.ZERO, t, Color(c)); x.m.T = t0
static func _roda_solta(x: Dictionary, o: Vector3, R: float) -> void: Veiculos.roda(x.m, o + Vector3(0, R, 0), R, "tabua", Veiculos.TAB, 8)
static func _cocheira(x: Dictionary) -> void: # telheiro dos carros de boi; depois, cocheira de tijolo com portões em arco
	var W: float = x.W; var P: float = x.P
	if x.nv == 0:
		piso(x, "terra", Vector3.ZERO, W, P); telheiro(x, Vector3(W * 0.08, 0, -P * 0.34), W * 0.72, P * 0.40, 3.8, 4, {cob = "telha", inc = 0.55, e = 0.3}); bl(x, Vector3(-W * 0.36, 0, -P * 0.34), W * 0.2, P * 0.36, 3.2, ["p", ".", ".", "j"], {par = "reboco_rustico"}); tel(x, Vector3(-W * 0.36, 3.2, -P * 0.34), W * 0.2, P * 0.36, "duas", {inc = 0.5})
		for k in 2: Publicos.veic(x, "carro_boi", Vector3(W * (-0.06 + 0.3 * k), 0.05, -P * 0.52), PI / 2 * -1.0)
		Publicos.veic(x, "carro_boi", Vector3(-W * 0.02, 0.05, -P * 0.13), 0.0)
		if not x.lg: for k in 3: _roda_solta(x, Vector3(-W * 0.20 + k * 0.5, 0, -P * 0.33), 0.62)
		gado(x, Vector3(0, 0, -P * 0.87), 4, 3.0); var C := W / 2 - 0.5; for s in [-1, 1]: cerca(x, Vector3(s * C, 0, -P * 0.76), Vector3(s * C, 0, -P + 0.5))
		cerca(x, Vector3(-C, 0, -P + 0.5), Vector3(C, 0, -P + 0.5)); cerca(x, Vector3(-C, 0, -P * 0.76), Vector3(C, 0, -P * 0.76)); return
	piso(x, "paralelo", Vector3.ZERO, W, P); galp(x, Vector3(0, 0, -P * 0.34), W * 0.86, P * 0.6, 5.4, ["gjgjg", "jjj", "jjj", "jjj"], {par = "tijolo_velho", c = Color.WHITE, arco = 0.9, cob = "telha"})
	Publicos.letreiro(x, Vector3(0, 6.1, -P * 0.34 + 0.14), W * 0.34, 0.8, Color("#4a2f1c"))
	Publicos.veic(x, "carroca", Vector3(-W * 0.18, 0.06, -P * 0.14), 0.0); Publicos.veic(x, "carroca", Vector3(W * 0.28, 0.06, -P * 0.20), PI / 2 * -1.0)
	if not x.lg: for k in 2: _roda_solta(x, Vector3(W * 0.10 + k * 1.3, 0, -P * 0.33 + 0.15), 0.66)
	Publicos.carga(x, Vector3(-W * 0.40, 0, -P * 0.27), 7)
static func _conteiner(x: Dictionary, o: Vector3, giro := 0.0, c := Color("#b5482e")) -> void:
	var t0: Transform3D = x.m.T; x.m.T = t0 * Transform3D(Basis(Vector3.UP, giro), o); x.m.caixa("zinco", Vector3.ZERO, Vector3(6.1, 2.6, 2.44), c)
	if not x.lg: for s in [-1, 1]: x.m.caixa("ferro", Vector3(s * 3.0, 0, 0), Vector3(0.14, 2.66, 2.5), c.darkened(0.35))
	x.m.T = t0
static func _patiocg(x: Dictionary) -> void: # três linhas, plataforma coberta e guindaste de pórtico
	var W: float = x.W; var P: float = x.P; var novo: bool = x.ano >= 1965; piso(x, "rocha", Vector3.ZERO, W, P, Color(0.86, 0.82, 0.76)); piso(x, "asfalto" if novo else "paralelo", Vector3(0, 0.02, 0), W, P * 0.24)
	var zs := [-P * 0.60, -P * 0.76, -P * 0.92]; for z in zs: trilho(x, Vector3(-W / 2 + 0.3, 0, z), Vector3(W / 2 - 0.3, 0, z))
	x.m.caixa("cantaria", Vector3(-W * 0.10, 0, -P * 0.38), Vector3(W * 0.66, 1.0, P * 0.24), PEDRA); var h := 4.2
	telheiro(x, Vector3(-W * 0.10, 1.0, -P * 0.27), W * 0.62, P * 0.22, h, 7, {cob = "zinco", mat = "ferro", cp = FERRO, inc = 0.3}); bl(x, Vector3(-W * 0.34, 1.0, -P * 0.29), W * 0.13, P * 0.18, 3.6, ["pj", "j", "jj", "j"], {par = "tijolo_velho", c = Color.WHITE})
	Publicos.carga(x, Vector3(-W * 0.08, 1.0, -P * 0.36), 12); Publicos.carga(x, Vector3(W * 0.10, 1.0, -P * 0.40), 8)
	for q in 2: for k in 3 - q: var X := -W * 0.30 + k * 11.8 + q * 6.0; if X < W / 2 - 6.0: Publicos.veic(x, "vagao" if not novo else "vagao_novo", Vector3(X, 0.3, zs[q]), 0.0)
	for k in 2: var X := -W * 0.28 + k * 12.5; if not novo: _vagonete(x, Vector3(X, 0.3, zs[2]))
	var gx: float = W * 0.33; for s in [-P * 0.20, -P * 0.97]: for e in [-1, 1]: x.m.barra("ferro", Vector3(gx + e * 2.2, 0, s), Vector3(gx + e * 0.5, 8.0, s), 0.3, Color("#3c4a50") if not novo else Color("#d9a520"))
	for e in [-0.5, 0.5]: x.m.barra("ferro", Vector3(gx + e, 8.1, -P * 0.16), Vector3(gx + e, 8.1, -P * 0.99), 0.42, Color("#3c4a50") if not novo else Color("#d9a520"))
	x.m.caixa("pintada", Vector3(gx, 7.2, zs[0]), Vector3(1.6, 1.0, 1.6), Color("#7a2f24")); x.m.barra("ferro", Vector3(gx, 7.2, zs[0]), Vector3(gx, 4.0, zs[0]), 0.06, FERRO)
	if novo: _conteiner(x, Vector3(gx, 1.5, zs[0]), 0.0); for k in 3: _conteiner(x, Vector3(W * 0.12 - k * 6.6, 0.3, zs[2]), 0.0, [Color("#2f6f9a"), Color("#b5482e"), Color("#4f7a3a")][k])
	else: x.m.caixa("tabua", Vector3(gx, 2.8, zs[0]), Vector3(1.6, 1.2, 1.4), T)
	Publicos.veic(x, "carroca" if x.ano < 1915 else ("caminhao_velho" if x.ano < 1957 else "caminhao"), Vector3(W * 0.10, 0.08, -P * 0.12), 0.0)
static func _vagonete(x: Dictionary, o: Vector3) -> void: # vagão aberto com toras
	if x.cx: return
	if not x.lg: for X in [-2.6, 2.6]: for s in [-1, 1]: Veiculos.roda(x.m, o + Vector3(X, 0.42, s * 0.72), 0.42, "ferro", FERRO, 0)
	x.m.caixa("tabua", o + Vector3(0, 0.7, 0), Vector3(8.4, 0.3, 2.3), TM)
	for k in 5: x.m.barra("madeira", o + Vector3(-3.8, 1.25 + (0.42 if k > 2 else 0.0), (-0.7 + k * 0.7) if k < 3 else (-0.35 + (k - 3) * 0.7)), o + Vector3(3.8, 1.25 + (0.42 if k > 2 else 0.0), (-0.7 + k * 0.7) if k < 3 else (-0.35 + (k - 3) * 0.7)), 0.44, Color(0.85, 0.7, 0.55), 0.44)
static func _garagem(x: Dictionary) -> void: # galpão com portões, bomba de gasolina e caminhões no pátio; depois, docas e carretas
	var W: float = x.W; var P: float = x.P
	if x.nv == 0:
		piso(x, "paralelo" if x.ano < 1950 else "asfalto", Vector3.ZERO, W, P); galp(x, Vector3(-W * 0.06, 0, -P * 0.42), W * 0.80, P * 0.54, 6.0, ["ggggg", "jjj", "jjjjj", "jjj"], {par = "tijolo_velho", c = Color.WHITE, cob = "zinco", inc = 0.35})
		Publicos.letreiro(x, Vector3(-W * 0.06, 6.7, -P * 0.42 + 0.14), W * 0.30, 0.9, Color("#8a2f22"))
		for k in 3: Publicos.veic(x, "caminhao_velho" if x.ano < 1957 else "caminhao", Vector3(-W * 0.30 + k * W * 0.17, 0.06, -P * 0.24), PI / 2 * -1.0, [Color("#3f5f4a"), Color("#7a2f24"), Color("#2f4a66")][k])
		if not x.lg: # bomba de gasolina e tambores
			x.m.torno("pintada", Vector3(W * 0.36, 0, -P * 0.2), [Vector2(0.34, 0), Vector2(0.34, 0.2), Vector2(0.24, 0.24), Vector2(0.24, 1.7), Vector2(0, 1.72)], 12, Color("#b32f24")); x.m.torno("luz", Vector3(W * 0.36, 1.75, -P * 0.2), [Vector2(0, 0), Vector2(0.24, 0.14), Vector2(0.24, 0.34), Vector2(0, 0.48)], 12, Color("#f5efd8"))
			for k in 6: x.m.torno("ferro", Vector3(W * 0.42 + 0.7 * (k % 2) - 0.4, 0, -P * (0.5 + 0.07 * (k / 2))), [Vector2(0.3, 0), Vector2(0.3, 0.9), Vector2(0, 0.9)], 10, Color(["#7a3a24", "#3a4a55"][k % 2]))
		return
	_docas(x, Vector3(-W * 0.02, 0, -P * 0.40), W * 0.90, P * 0.57, 8.0, 5, Color("#e3e5e4"), Color("#b5482e"))
static func _docas(x: Dictionary, o: Vector3, w: float, p: float, h: float, n: int, c: Color, faixa: Color) -> void: # armazém de docas, com um caminhão em vaga sim, vaga não
	var m: Malha = x.m; piso(x, "asfalto", Vector3.ZERO, x.W, x.P); bl(x, o, w, p, h, [".....", "..", ".....", ".."], {par = "metal", c = c, antiga = false}); Publicos.plat(x, o + Vector3(0, h, 0), w, p, 0.8, faixa, false)
	m.caixa("metal", o + Vector3(0, h - 1.5, 0.04), Vector3(w + 0.1, 0.9, 0.12), faixa); m.caixa("aluminio", o + Vector3(0, 4.5, 1.1), Vector3(w * 0.94, 0.16, 2.2), Color("#9aa2a6")); m.caixa("concreto", o + Vector3(0, 0, 0.16), Vector3(w * 0.94, 1.1, 0.34), CON)
	for k in n:
		var X := o.x - w * 0.47 + (k + 0.5) * w * 0.94 / n; m.caixa("aluminio", Vector3(X, 1.15, o.z + 0.1), Vector3(2.8, 3.1, 0.2), Color("#7d868a")); if x.lg: continue
		m.caixa("borracha", Vector3(X, 4.2, o.z + 0.28), Vector3(3.3, 0.35, 0.5), Color("#1d2022")); for s in [-1, 1]: m.caixa("borracha", Vector3(X + s * 1.55, 1.1, o.z + 0.28), Vector3(0.3, 3.2, 0.5), Color("#1d2022"))
		m.quad("cal", Vector3(X + 2.1, 0.08, o.z + 7.0), Vector3(X + 2.24, 0.08, o.z + 7.0), Vector3(X + 2.24, 0.08, o.z + 0.5), Vector3(X + 2.1, 0.08, o.z + 0.5), Color.WHITE)
	for k in n: if k % 2 == 0: Publicos.veic(x, "caminhao", Vector3(o.x - w * 0.47 + (k + 0.5) * w * 0.94 / n, 0.06, o.z + 4.3), PI / 2 * -1.0, [Color("#eef0ee"), Color("#2f6f9a"), Color("#c9952e")][(k / 2) % 3])
	Publicos.letreiro(x, o + Vector3(-w * 0.28, h - 1.55, 0.14), w * 0.26, 1.0, faixa.darkened(0.3))
static func _galpaolog(x: Dictionary) -> void: # caixa comprida com muitas docas, pátio de contêineres; depois, mais alta, com painéis no telhado
	var W: float = x.W; var P: float = x.P; var h: float = 11.0 + 5.0 * x.nv; var azul := Color("#2f6f9a") if x.nv == 0 else Color("#1f8a6a"); var o := Vector3(-W * 0.05, 0, -P * 0.38); var w := W * 0.82; var p := P * 0.58
	_docas(x, o, w, p, h, 9, Color("#eceeed"), azul)
	bl(x, Vector3(W * 0.41, 0, -P * 0.40), W * 0.11, P * 0.3, 7.0, ["mm", "mmm", "m", "."], {par = "vidro_alto" if false else "concreto", c = Color("#dfe3e2"), antiga = false}); Publicos.plat(x, Vector3(W * 0.41, 7.0, -P * 0.40), W * 0.11, P * 0.3, 0.6, azul, false)
	if x.nv > 0:
		for i in 8: for j in 3: var q := Vector3(o.x - w * 0.42 + i * w * 0.12, h + 0.3, o.z - p * (0.16 + 0.28 * j)); x.m.quad("vidro_carro", q + Vector3(-w * 0.05, 0, p * 0.10), q + Vector3(w * 0.05, 0, p * 0.10), q + Vector3(w * 0.05, 1.0, -p * 0.10), q + Vector3(-w * 0.05, 1.0, -p * 0.10), Color("#1d3350"))
	else: for i in 6: x.m.caixa("aluminio", Vector3(o.x - w * 0.38 + i * w * 0.15, h + 0.1, o.z - p * 0.5), Vector3(1.6, 1.1, 1.6), Color("#aab2b6"))
	for k in 4: _conteiner(x, Vector3(W * 0.42, 0.05 + 2.65 * (k / 3), -P * 0.78 - 2.9 * (k % 3) * 0.95), 0.0, [Color("#b5482e"), Color("#2f6f9a"), Color("#4f7a3a"), Color("#c9952e")][k])
	Publicos.veic(x, "caminhao", Vector3(-W * 0.25, 0.06, -P * 0.07), 0.0); Publicos.veic(x, "caminhao", Vector3(W * 0.30, 0.06, -P * 0.07), PI, Color("#2f6f9a"))

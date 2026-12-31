class_name Casario
## Casas e sobrados antigos. Cada um nasce de uma receita; receita() sorteia, constroi() ergue.

const PAREDES := ["#e6bd62", "#f1e8d4", "#c9d8dc", "#e7c3a0", "#8fb3c9", "#d98c6a", "#b9c79a", "#e9dcb4", "#cf7f74", "#f4efe2", "#a9b7a2", "#dba84f"]
const ESQUADRIAS := ["#1f4d3a", "#1d3f66", "#6b1f22", "#4a2e1c", "#2f6b5e", "#8a5a1e", "#34506b", "#ece4d2"]
const MOLDURAS := ["#f5f0e4", "#b9ab93", "#e0a93c", "#2f5f8f", "#c9b48a", "#8f3b30"]
const AGUA := 0.52   # inclinação do telhado: altura sobre largura

static func receita(s: int, fixo := {}) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = s * 7919 + 13; var um := func(a: Array): return a[r.randi() % a.size()]
	var d := {semente = s, w = snappedf(r.randf_range(5.4, 10.6), 0.1), d = snappedf(r.randf_range(9, 13), 0.1), pav = um.call([1, 2, 2, 2, 3]), h1 = r.randf_range(3.7, 4.4), h2 = r.randf_range(3.3, 3.9),
		parede = um.call(["reboco", "reboco", "reboco", "reboco_rustico", "reboco_rustico", "azulejo"]), cor = Color(um.call(PAREDES)), esq = Color(um.call(ESQUADRIAS)), mold = Color(um.call(MOLDURAS)),
		arco = um.call([0.0, 0.16, 0.16, 0.24, 0.5]), sacada = um.call(["corrida", "solta", "solta", "nenhuma", "balcao"]), topo = um.call(["beiral", "beiral", "cimalha", "platibanda"]), base = um.call(["pedra", "cal", "cantaria"]),
		folhas = um.call([true, true, false]), conserva = r.randf_range(0.45, 0.98), portao = r.randi() % 3, loja = r.randf() < 0.3, lampiao = r.randf() < 0.6, vasos = r.randf() < 0.5}
	d.merge(fixo, true); d.n = d.get("n", clampi(roundi((d.w - 0.6) / r.randf_range(1.85, 2.3)), 2, 6)); return d

## Sorteia uma rua inteira sem que um vizinho repita a parede, a esquadria ou o número de janelas do outro
static func rua(primeira: int, larg: float, fixo := {}, larguras := []) -> Array:
	var L := []; var soma := 0.0; var s := primeira
	while soma < larg - 0.01:
		if L.size() < larguras.size(): fixo = fixo.merged({w = larguras[L.size()]}, true)
		var d := receita(s, fixo); var ok := true; s += 1
		for k in range(maxi(0, L.size() - 3), L.size()):
			var o: Dictionary = L[k]; var perto := k == L.size() - 1
			if absf(o.cor.h - d.cor.h) < 0.04 and absf(o.cor.s - d.cor.s) < 0.25 or perto and (o.esq == d.esq or o.mold == d.mold or o.pav == d.pav and o.n == d.n or o.parede == "azulejo" and d.parede == "azulejo"): ok = false
		if ok or s - primeira > 900: L.append(d); soma += d.w
	return L

static func altura(d: Dictionary) -> float: return d.h1 + d.h2 * (d.pav - 1)

static func constroi(m: Malha, d: Dictionary) -> void:
	var r := RandomNumberGenerator.new(); r.seed = d.semente; var H := altura(d); var w: float = d.w; var cp: Color = d.cor if d.parede != "azulejo" else Color.WHITE; cp.a = d.conserva
	var vaos := []; var passo: float = (w - 0.7) / d.n; var vw: float = clampf((passo - 0.16) / 2.0, 0.85, 1.25) if d.folhas else clampf(passo * 0.56, 0.95, 1.35); var porta: int = [0, d.n / 2, d.n - 1][d.portao]
	for p in d.pav: for i in d.n:
		var x: float = -w / 2 + 0.35 + passo * (i + 0.5); var y: float = 0.0 if p == 0 else d.h1 + d.h2 * (p - 1) + 0.12
		var tipo := "janela"
		if p == 0 and (i == porta or (d.loja and d.pav > 1)): tipo = "porta"
		elif p > 0 and (d.sacada in ["corrida", "solta"] and p == 1 or d.sacada == "balcao"): tipo = "sacada"
		var af: float = d.arco * vw if d.arco < 0.4 else vw * 0.5
		var v := {x = x, w = vw, tipo = tipo, p = p, arco = af}
		if tipo == "janela": v.y = y + (1.05 if p == 0 else 0.85); v.h = (1.95 if p == 0 else 1.75)
		else: v.y = y + (0.16 if p == 0 else 0.0); v.h = (2.95 if p == 0 else 2.6)
		if af > 0.45 * vw: v.h += 0.12
		vaos.append(v)
	# frente
	m.parede(d.parede, -w / 2, 0, w / 2, H, vaos, cp); if not d.get("longe", false): m.quina("cal" if d.parede == "azulejo" else d.parede, -w / 2, 0, H, cp, 0.17)
	for v in vaos: vao(m, v, d, r)
	# lados e fundos
	var t0 := m.T; var g := Color(d.cor.lightened(0.1), d.conserva) if d.parede != "azulejo" else Color("#efe8d8", d.conserva)
	for l in [[Vector3(w / 2, 0, -d.d / 2), PI / 2, d.d, false], [Vector3(-w / 2, 0, -d.d / 2), -PI / 2, d.d, false], [Vector3(0, 0, -d.d), PI, w, true]]:
		m.T = t0 * Transform3D(Basis(Vector3.UP, l[1]), l[0]); var lv := []
		if l[3]: for p in d.pav: for i in maxi(1, d.n - 1): lv.append({x = -w / 2 + w * (i + 0.5) / maxi(1, d.n - 1), w = 1.0, y = (d.h1 + d.h2 * (p - 1) if p else 0.0) + 1.0, h = 1.5, tipo = "janela", p = p, arco = 0.0})
		m.parede("reboco_rustico", -l[2] / 2, 0, l[2] / 2, H, lv, g); if not d.get("longe", false): m.quina("reboco_rustico", -l[2] / 2, 0, H, g, 0.17)
		for v in lv: vao(m, v, d.duplicate().merged({folhas = false}, true), r)
	m.T = t0
	embasamento(m, d, vaos); coroamento(m, d, H); 
	if d.sacada != "nenhuma" and d.pav > 1: sacadas(m, d, vaos)
	if d.lampiao: lampiao(m, Vector3(-w / 2 + 0.35 + passo * maxi(1, porta), minf(3.1, d.h1 - 0.7), 0))
	telhado(m, d, H)

static func embasamento(m: Malha, d: Dictionary, vaos: Array) -> void:
	var alto := 0.62 if d.base != "cal" else 0.45; var c := Color("#ffffff") if d.base != "cal" else (d.mold as Color).darkened(0.08); var xs := [-d.w / 2 - 0.03]
	for v in vaos: if v.tipo == "porta": xs.append(v.x - v.w / 2 - 0.13); xs.append(v.x + v.w / 2 + 0.13)
	xs.append(d.w / 2 + 0.03)
	for i in range(0, xs.size(), 2): if xs[i + 1] - xs[i] > 0.05: m.caixa(d.base, Vector3((xs[i] + xs[i + 1]) / 2, 0, 0.0), Vector3(xs[i + 1] - xs[i], alto, 0.12), c, "fdec")
	# cunhais: as pedras que fecham as quinas
	for s in [-1, 1]: m.caixa("cantaria" if d.base != "cal" else "cal", Vector3(s * (d.w / 2 - 0.15), alto, 0.0), Vector3(0.36, altura(d) - alto, 0.09), Color(d.mold, 0.8) if d.base == "cal" else Color("#ded6c8"), "fde")
	for v in vaos: if v.tipo == "porta": m.caixa("cantaria", Vector3(v.x, 0, 0.12), Vector3(v.w + 0.5, 0.16, 0.5), Color("#c9c0b0"), "fdec")

static func vao(m: Malha, v: Dictionary, d: Dictionary, r: RandomNumberGenerator) -> void:
	var x0: float = v.x - v.w / 2; var x1: float = v.x + v.w / 2; var y0: float = v.y; var yr: float = v.y + v.h - v.arco; var f := -0.24; var cm := Color(d.mold, 0.85); var N := 12 if v.arco > 0 else 1
	var mm := "cantaria" if d.base != "cal" and d.mold in [Color(MOLDURAS[1]), Color(MOLDURAS[4])] else "cal"
	# espessura da parede
	m.quad("cal", Vector3(x0, y0, 0), Vector3(x0, y0, f), Vector3(x0, yr, f), Vector3(x0, yr, 0), cm); m.quad("cal", Vector3(x1, y0, f), Vector3(x1, y0, 0), Vector3(x1, yr, 0), Vector3(x1, yr, f), cm)
	m.quad("cal", Vector3(x0, y0, 0), Vector3(x1, y0, 0), Vector3(x1, y0, f), Vector3(x0, y0, f), cm)
	var L := 0.15; var z := 0.055
	for k in N: # verga: por dentro, pela frente e por cima
		var a := Malha._arco(v, float(k) / N); var b := Malha._arco(v, float(k + 1) / N); var A := Malha._arco(v, float(k) / N, L); var B := Malha._arco(v, float(k + 1) / N, L)
		m.quad("cal", Vector3(a.x, a.y, f), Vector3(b.x, b.y, f), Vector3(b.x, b.y, z), Vector3(a.x, a.y, z), cm)
		m.quad(mm, Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), Vector3(B.x, B.y, z), Vector3(A.x, A.y, z), cm, a.x, a.y); m.quad(mm, Vector3(A.x, A.y, z), Vector3(B.x, B.y, z), Vector3(B.x, B.y, 0), Vector3(A.x, A.y, 0), cm)
	for s in [-1, 1]:
		m.caixa(mm, Vector3(v.x + s * (v.w / 2 + L / 2), y0, z / 2), Vector3(L, yr - y0 + (0.0 if v.arco > 0 else 0.0), z), cm, "fde")
		if v.arco > 0: var p := Malha._arco(v, 0.0, L); m.pano(mm, v.x + s * (v.w / 2 + L / 2) - L / 2, yr, v.x + s * (v.w / 2 + L / 2) + L / 2, p.y, z - 0.001, cm)
		else: m.pano(mm, v.x + s * (v.w / 2 + L / 2) - L / 2, yr, v.x + s * (v.w / 2 + L / 2) + L / 2, yr + L, z - 0.001, cm)
	var e := Color(d.esq, d.conserva); var claro := Color("#f1ece0") if d.esq.get_luminance() < 0.6 else Color("#e2dac8")
	if v.tipo == "porta": porta(m, v, e, f, yr, claro); return
	if v.tipo == "janela": m.caixa(mm, Vector3(v.x, y0 - 0.1, 0.06), Vector3(v.w + 0.46, 0.1, 0.16), cm)
	# vidro e caixilhos brancos
	var g := -0.17; var sorte := Color(r.randf(), 0.55, 0.6); var ytop := v.y + v.h as float
	m.pano("vidro_antigo", x0, y0, x1, ytop, g, sorte)
	for x in [x0 + 0.03, x1 - 0.03]: m.caixa("pintada", Vector3(x, y0, g + 0.03), Vector3(0.06, v.h, 0.06), claro, "fde")
	var nx := 4 if v.w > 1.05 else 3; var ny := roundi((yr - y0) / 0.36)
	if d.get("longe", false): nx = 2; ny = 2
	for i in range(1, nx): m.caixa("pintada", Vector3(x0 + v.w * i / nx, y0, g + 0.015), Vector3(0.045 if i * 2 == nx else 0.024, v.h, 0.04 if i * 2 == nx else 0.03), claro, "fde")
	for j in ny + 1: m.caixa("pintada", Vector3(v.x, y0 + (yr - y0) * j / ny - 0.014, g + 0.015), Vector3(v.w, 0.065 if j == 0 or j * 2 == ny or j == ny else 0.026, 0.045 if j * 2 == ny else 0.03), claro, "fcb")
	if not d.folhas: return
	# folhas de madeira: abertas, meio fechadas ou uma só
	var modo := r.randf(); var hf := yr - y0
	for s in [-1, 1]:
		var ab := PI * 0.97 if modo < 0.55 else (PI * r.randf_range(0.55, 0.97) if modo < 0.85 else (0.04 if s < 0 else PI * 0.95))
		var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, -s * ab), Vector3(v.x + s * v.w / 2, y0, 0.075)); veneziana(m, -s * v.w / 4, v.w / 2, hf, e) if not d.get("longe", false) else m.caixa("pintada", Vector3(-s * v.w / 4, 0, 0), Vector3(v.w / 2, hf, 0.04), e, "ftde"); m.T = t0

static func veneziana(m: Malha, x: float, w: float, h: float, c: Color) -> void:
	for s in [-1, 1]: m.caixa("pintada", Vector3(x + s * (w / 2 - 0.035), 0, 0), Vector3(0.07, h, 0.04), c)
	for y in [0.0, h * 0.42 - 0.05, h - 0.13]: m.caixa("pintada", Vector3(x, y, 0), Vector3(w - 0.14, 0.13 if y != h * 0.42 - 0.05 else 0.17, 0.036), c)
	m.caixa("pintada", Vector3(x, 0.05, 0), Vector3(w - 0.1, h - 0.1, 0.006), c.darkened(0.45), "ft")
	var y := 0.11
	while y < h - 0.12:
		if absf(y - h * 0.42 - 0.03) > 0.075: for z in [1, -1]: m.quad("pintada", Vector3(x - z * (w / 2 - 0.07), y, z * 0.017), Vector3(x + z * (w / 2 - 0.07), y, z * 0.017), Vector3(x + z * (w / 2 - 0.07), y + 0.052, z * 0.004), Vector3(x - z * (w / 2 - 0.07), y + 0.052, z * 0.004), c)
		y += 0.05

static func porta(m: Malha, v: Dictionary, c: Color, f: float, yr: float, claro: Color) -> void:
	var y0: float = v.y; var hb: float = minf(yr - y0, 2.35); var z := f + 0.05
	for s in [-1, 1]:
		var x: float = v.x + s * v.w / 4; var w: float = v.w / 2 - 0.012; m.caixa("pintada", Vector3(x, y0, z), Vector3(w, hb, 0.05), c, "f")
		for q in [[0.10, 0.30], [0.46, 0.22], [0.74, 0.20]]: # almofadas
			var a := hb * q[0] as float; var h := hb * q[1] as float; m.caixa("pintada", Vector3(x, y0 + a, z + 0.025), Vector3(w - 0.14, h, 0.03), c.darkened(0.12), "fdecb"); m.caixa("pintada", Vector3(x, y0 + a + 0.05, z + 0.04), Vector3(w - 0.26, h - 0.1, 0.03), c, "fdecb")
		m.torno("metal", Vector3(v.x + s * 0.07, y0 + 1.02, z + 0.05), [Vector2(0.0, -0.03), Vector2(0.03, -0.01), Vector2(0.03, 0.02), Vector2(0.0, 0.035)], 8, Color("#c9a24a"))
	m.caixa("pintada", Vector3(v.x, y0 + hb, z + 0.02), Vector3(v.w, 0.08, 0.09), c); var yb := y0 + hb + 0.08; var top: float = v.y + v.h # bandeira de vidro
	if top - yb > 0.12:
		m.pano("vidro_antigo", v.x - v.w / 2, yb, v.x + v.w / 2, top, z, Color(v.x, 0.8, 0.0))
		for i in range(1, 6): var a := PI * i / 6; m.barra("pintada", Vector3(v.x, yb, z + 0.015), Vector3(v.x + cos(a) * v.w * 0.5, yb + sin(a) * (top - yb), z + 0.015), 0.024, claro)

static func sacadas(m: Malha, d: Dictionary, vaos: Array) -> void:
	for p in range(1, d.pav):
		if p > 1 and d.sacada != "balcao": continue
		var y: float = d.h1 + d.h2 * (p - 1); var L := []; var pr := 0.72 if d.sacada == "corrida" else 0.42
		if d.sacada == "corrida": L.append([0.0, d.w - 0.5])
		else: for v in vaos: if v.p == p: L.append([v.x, v.w + 0.5])
		for l in L:
			var x: float = l[0]; var w: float = l[1]; m.T = m.T.translated_local(Vector3(x, y, 0))
			m.perfil("cantaria", [Vector2(0, -0.12), Vector2(pr * 0.6, -0.09), Vector2(pr - 0.04, 0.0), Vector2(pr, 0.0), Vector2(pr, 0.1), Vector2(0, 0.1)], -w / 2, w / 2, Color("#d3cabb"))
			var nb := maxi(2, roundi(w / 1.9) + 1)
			for i in nb: m.caixa("cantaria", Vector3(-w / 2 + 0.2 + (w - 0.4) * i / (nb - 1), -0.42, pr * 0.3), Vector3(0.14, 0.36, pr * 0.6), Color("#c9c0b0"), "fdeb")
			grade(m, w - 0.06, pr - 0.05, 1.0, d.semente, d.get("longe", false)); m.T = m.T.translated_local(Vector3(-x, -y, 0))
			if d.vasos and not d.get("longe", false): for i in 2: vaso(m, Vector3(x + (i - 0.5) * (w - 0.7), y + 0.1, pr - 0.25), d.semente + i)

static func grade(m: Malha, w: float, p: float, h: float, s: int, longe := false) -> void:
	var c := Color("#1d2023"); var y := 0.1; var est := s % 3
	for q in [0.06, h * 0.82, h]: m.barra("ferro", Vector3(-w / 2, y + q, p), Vector3(w / 2, y + q, p), 0.03 if q == h else 0.02, c, 0.05 if q == h else 0.02)
	for l in [-1, 1]:
		for q in [0.06, h * 0.82, h]: m.barra("ferro", Vector3(l * w / 2, y + q, 0), Vector3(l * w / 2, y + q, p), 0.022, c)
		for i in 5: m.barra("ferro", Vector3(l * w / 2, y, p * i / 5.0), Vector3(l * w / 2, y + h, p * i / 5.0), 0.014, c)
	var n := roundi(w / 0.115)
	if longe: n = roundi(w / 0.3); est = 0
	for i in n + 1:
		var x := -w / 2 + w * i / n; m.barra("ferro", Vector3(x, y, p), Vector3(x, y + h, p), 0.015, c)
		if i < n and est > 0: # volutas entre as barras
			var cx := x + w / n / 2; var cy := y + (h * 0.45 if est == 1 else h * 0.91); var R := w / n * 0.42
			for k in 8: var a := TAU * k / 8; var b := TAU * (k + 1) / 8; m.barra("ferro", Vector3(cx + cos(a) * R, cy + sin(a) * R, p), Vector3(cx + cos(b) * R, cy + sin(b) * R, p), 0.011, c)

static func vaso(m: Malha, p: Vector3, s: int) -> void:
	m.torno("telha_solta", p, [Vector2(0.0, 0), Vector2(0.10, 0), Vector2(0.15, 0.22), Vector2(0.165, 0.24), Vector2(0.13, 0.24)], 12, Color("#b5633f"))
	var r := RandomNumberGenerator.new(); r.seed = s
	for k in 9: # folhagem do vaso
		var a := r.randf() * TAU; var q := p + Vector3(cos(a) * 0.05, 0.22, sin(a) * 0.05); var t0 := m.T; m.T = m.T * Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, r.randf_range(0.1, 0.9)), q)
		folha_quad(m, "folha_miuda" if s % 3 else "folha_ipe", 0.42, Color(0.02, r.randf(), 0.9, 0.3)); m.T = t0

static func folha_quad(m: Malha, mat: String, t: float, c: Color, esc := Vector2.ONE) -> void:
	var s := m._s(mat); var k := s.v.size(); var tg := m.T.basis * Vector3.RIGHT
	for q in [[-0.5, 0.0], [0.5, 0.0], [0.5, 1.0], [-0.5, 1.0]]: s.v.append(m.T * Vector3(q[0] * t * esc.x, q[1] * t * esc.y, 0)); s.n.append((m.T.basis * Vector3(0, 0.6, 0.8)).normalized()); s.c.append(c); s.t.append_array([tg.x, tg.y, tg.z, 1.0]); s.uv.append(Vector2(q[0] + 0.5, 1.0 - q[1]))
	s.i.append_array([k, k + 3, k + 2, k, k + 2, k + 1])

static func lampiao(m: Malha, p: Vector3) -> void:
	var c := Color("#17191b"); m.barra("ferro", p + Vector3(0, 0.45, 0), p + Vector3(0, 0.45, 0.5), 0.03, c); m.barra("ferro", p + Vector3(0, 0.1, 0), p + Vector3(0, 0.45, 0.36), 0.02, c); var o := p + Vector3(0, -0.12, 0.5)
	m.torno("ferro", o, [Vector2(0.0, -0.04), Vector2(0.07, 0.0), Vector2(0.08, 0.03)], 6, c); m.torno("vidro", o, [Vector2(0.075, 0.03), Vector2(0.13, 0.36)], 6, Color(0.99, 1.0, 0.0)); m.torno("ferro", o, [Vector2(0.15, 0.35), Vector2(0.15, 0.38), Vector2(0.05, 0.50), Vector2(0.03, 0.57), Vector2(0.0, 0.6)], 6, c)

static func coroamento(m: Malha, d: Dictionary, H: float) -> void:
	var w: float = d.w; var c := Color(d.mold, 0.85)
	for p in range(1, d.pav): if d.sacada == "nenhuma" or p > 1: var y: float = d.h1 + d.h2 * (p - 1); m.perfil("cal", [Vector2(0, y - 0.1), Vector2(0.05, y - 0.07), Vector2(0.09, y), Vector2(0.09, y + 0.05), Vector2(0, y + 0.08)], -w / 2, w / 2, c)
	if d.topo == "beiral":
		var k := -w / 2 + 0.2
		while k < w / 2: m.caixa("tabua", Vector3(k, H - 0.17, 0.32), Vector3(0.09, 0.14, 0.7), Color("#8a6a50"), "fdeb"); k += 0.48 # cachorros do beiral
	else: m.perfil("cal", [Vector2(0, H - 0.52), Vector2(0.07, H - 0.48), Vector2(0.07, H - 0.40), Vector2(0.14, H - 0.36), Vector2(0.20, H - 0.24), Vector2(0.33, H - 0.14), Vector2(0.38, H - 0.12), Vector2(0.38, H), Vector2(0, H + 0.02)], -w / 2 - 0.02, w / 2 + 0.02, c)
	if d.topo == "platibanda":
		var cp := Color(d.cor, d.conserva); var hp := 1.0; m.caixa("reboco", Vector3(0, H, -0.02), Vector3(w, hp, 0.26), cp, "fdetc"); m.perfil("cal", [Vector2(0.11, H + hp - 0.06), Vector2(0.2, H + hp), Vector2(0.2, H + hp + 0.1), Vector2(-0.2, H + hp + 0.1)], -w / 2 - 0.05, w / 2 + 0.05, c); m.caixa("cal", Vector3(0, H + hp, -0.06), Vector3(w + 0.1, 0.1, 0.3), c, "tde")
		for i in d.n: m.caixa("cal", Vector3(-w / 2 + w * (i + 0.5) / d.n, H + 0.22, 0.12), Vector3(w / d.n - 0.42, hp - 0.42, 0.06), c, "fdecb")
		for x in ([-w / 2 + 0.25, 0.0, w / 2 - 0.25] if d.semente % 2 else [-w / 2 + 0.25, w / 2 - 0.25]): m.torno("cal", Vector3(x, H + hp + 0.1, -0.03), [Vector2(0.14, 0), Vector2(0.14, 0.08), Vector2(0.05, 0.14), Vector2(0.06, 0.2), Vector2(0.17, 0.42), Vector2(0.18, 0.5), Vector2(0.08, 0.56), Vector2(0.05, 0.64), Vector2(0.0, 0.7)], 14, c)

static func telhado(m: Malha, d: Dictionary, H: float) -> void:
	var w: float = d.w; var p: float = d.d; var b := 0.72 if d.topo == "beiral" else (0.46 if d.topo == "cimalha" else -0.16); var hc := p / 2 * AGUA; var lado := 0.12; var g := Color(d.cor.lightened(0.1), d.conserva) if d.parede != "azulejo" else Color("#efe8d8", d.conserva)
	for s in [-1, 1]: # empenas
		m.tri("reboco_rustico", Vector3(s * w / 2, H, 0), Vector3(s * w / 2, H, -p), Vector3(s * w / 2, H + hc, -p / 2), Vector3(s, 0, 0), g)
	var y0 := H - b * AGUA + 0.05; var lg: bool = d.get("longe", false)
	if lg:
		agua_longe(m, Vector3(-w / 2 - lado, y0, b), Vector3.RIGHT, Vector3(0, hc + b * AGUA, -p / 2 - b), w + 2 * lado, d.conserva, d.has("sombra")); agua_longe(m, Vector3(w / 2 + lado, H - 0.6 * AGUA + 0.05, -p - 0.6), Vector3.LEFT, Vector3(0, hc + 0.6 * AGUA, p / 2 + 0.6), w + 2 * lado, d.conserva, d.has("sombra")); return
	agua(m, Vector3(-w / 2 - lado, y0, b), Vector3.RIGHT, Vector3(0, hc + b * AGUA, -p / 2 - b), w + 2 * lado, d.semente, d.conserva)
	agua(m, Vector3(w / 2 + lado, H - 0.6 * AGUA + 0.05, -p - 0.6), Vector3.LEFT, Vector3(0, hc + 0.6 * AGUA, p / 2 + 0.6), w + 2 * lado, d.semente + 1, d.conserva)
	if b > 0: # forro do beiral
		m.quad("tabua", Vector3(-w / 2 - lado, H - 0.03, 0), Vector3(w / 2 + lado, H - 0.03, 0), Vector3(w / 2 + lado, y0 - 0.05, b), Vector3(-w / 2 - lado, y0 - 0.05, b), Color("#a58a6e"))
	var k := -w / 2 - lado; var yc := H + hc + 0.09 # cumeeira
	while k < w / 2 + lado: calha(m, Vector3(k, yc, -p / 2), Vector3(minf(0.42, w / 2 + lado - k), 0.012, 0), 0.13, Color(Color("#a5664a"), d.conserva)); k += 0.39

static func calha(m: Malha, o: Vector3, d: Vector3, R: float, c: Color) -> void:
	var u := d.normalized(); var l := u.cross(Vector3.UP).normalized()
	for i in 6: var a := PI * i / 6; var b := PI * (i + 1) / 6; var A := l * cos(a) * R + Vector3.UP * sin(a) * R; var B := l * cos(b) * R + Vector3.UP * sin(b) * R; m.quad("telha_solta", o + B, o + A, o + A + d, o + B + d, c)

static func agua_longe(m: Malha, o: Vector3, x: Vector3, s: Vector3, larg: float, conserva: float, sombra := false) -> void:
	var n := x.cross(s).normalized() * (0.07 if not sombra else -0.06); m.quad("telha", o + n, o + x * larg + n, o + x * larg + s + n, o + s + n, Color(0.92, 0.84, 0.80, conserva)); m.quad("telha", o - n * 0.3, o + x * larg - n * 0.3, o + x * larg + n, o + n, Color(0.5, 0.42, 0.4, conserva))

## Água de telhas de verdade: capa e canal, fiada por fiada. o = canto do beiral, x ao longo dele, s até a cumeeira
static func agua(m: Malha, o: Vector3, x: Vector3, s: Vector3, larg: float, sem: int, conserva: float) -> void:
	var S := m._s("telha_solta"); var sl := s.length(); var u := s / sl; var n := x.cross(u).normalized(); var nc := maxi(2, roundi(larg / 0.215)); var pc := larg / nc; var nf := roundi(sl / 0.37); var pf := sl / nf
	var X := m.T.basis * x; var r := RandomNumberGenerator.new(); r.seed = sem + 99; var H := [[0.0, 0.004, 0.0], [0.17, 0.018, -0.9], [0.24, 0.058, -1.3], [0.36, 0.088, -0.6], [0.5, 0.098, 0.0], [0.64, 0.088, 0.6], [0.76, 0.058, 1.3], [0.83, 0.018, 0.9]]
	for f in nf:
		var k0 := S.v.size(); var a := o + u * (f * pf - 0.03); var b := o + u * ((f + 1) * pf); var cores := []
		for c in nc + 1: var t := r.randf_range(0.80, 1.12); var bc := Color("#b87a58").lerp(Color("#86523d"), r.randf()); cores.append(Color(bc.r * t, bc.g * t, bc.b * t, conserva).srgb_to_linear())
		for i in nc * 8 + 1:
			var c := i / 8; var q: Array = H[i % 8]; var xx: Vector3 = x * ((c + q[0]) * pc); var nn: Vector3 = (m.T.basis * (n + x * q[2])).normalized(); var ca: Color = cores[c] if i % 8 else cores[c].darkened(0.35)
			for e in 3: # base solta, base erguida, topo
				var pt: Vector3 = (a if e < 2 else b) + xx + n * (q[1] + (0.028 if e == 1 else 0.0)); S.v.append(m.T * pt); S.n.append(nn if e else (m.T.basis * -u)); S.t.append_array([X.x, X.y, X.z, 1.0]); S.uv.append(Vector2((c + q[0]) * pc + f * 0.37, -(f + (1.0 if e == 2 else 0.0)) * pf)); S.c.append(ca.darkened(0.55) if e == 0 else ca)
		for i in nc * 8: var k := k0 + i * 3; S.i.append_array([k, k + 1, k + 4, k, k + 4, k + 3, k + 1, k + 2, k + 5, k + 1, k + 5, k + 4])

class_name Casas
## Casas populares, rurais, de bairro, modernas e lojas: cada modelo é uma composição de volumes, com medidas, cores e peças sorteadas.
## As fachadas são escritas em letras, uma por vão: p porta, P porta dupla, j janela, J janela larga, m janelinha, g garagem,
## v vitrine, a porta de aço fechada, A porta de aço aberta, b porta de sacada, c cobogó, f janela em fita, V pano de vidro, . parede cega
const AZUL := Color("#3f7fae")
const FERRO := Color("#2a2e31")
const PINTAVEL := ["reboco", "reboco_rustico", "descascado", "parede", "pastilha", "tabua_pintada", "cal", "azulejo"]
const MAD := Color(0.86, 0.76, 0.66)

static func constroi(m: Malha, d: Dictionary) -> void:
	var t0 := m.T; var r := RandomNumberGenerator.new(); r.seed = int(d.semente) + 11
	var x := {m = m, d = d, r = r, w = float(d.w), p = float(d.d), n = int(d.pav), h = float(d.hp), lg = bool(d.get("longe", false)), c = Color(d.cor, d.conserva), esp = r.randf() < 0.5}
	match str(d.mod):
		"Casa de pau a pique": pau_a_pique(x)
		"Casa de colono": colono(x)
		"Casa bandeirista": bandeirista(x)
		"Casa-grande", "Sede de café", "Casarão de fazenda de gado": sede(x)
		"Fazenda de alpendre", "Casa rural nova", "Sítio moderno": alpendre(x)
		"Casa enxaimel de colônia": enxaimel(x)
		"Casa de madeira com varanda", "Casa de tábuas": madeira(x)
		"Casa de pescador", "Barraco sobre estacas": estacas(x)
		"Casa de pedra da serra": pedra(x)
		"Venda de estrada": venda_estrada(x)
		"Bar de praia": bar_praia(x)
		"Casa de laje com puxadinho", "Casa de bloco sem reboco", "Casa com laje de festa": laje(x)
		"Sobrado de tijolo aparente", "Casas empilhadas": empilhadas(x)
		"Barraco de zinco", "Barraco de três pisos": barraco(x)
		"Venda da viela": laje(x, true)
		"Casa de periferia com muro", "Casa com garagem e grade", "Casa térrea de bairro novo": muro_frente(x)
		"Casa geminada popular", "Sobrado geminado": geminada(x)
		"Casa rosa de bairro", "Casa de esquina com quintal", "Bangalô": bairro(x)
		"Chalé de lambrequim", "Chalé alpino": chale(x)
		"Sobrado de condomínio", "Casa de veraneio": condominio(x)
		"Casa de telhado borboleta": borboleta(x)
		"Casa contêiner": conteiner(x)
		"Casa de cobogó", "Casa ecológica", "Mansão modernista", "Casa de vidro", "Casa de concreto aparente", "Fazenda de vidro e madeira": moderna(x)
		"Posto de gasolina": posto(x)
		"Supermercado", "Concessionária": caixote(x)
		_: loja(x)
	m.T = t0

# ---------------------------------------------------------------- volumes
## Corpo com paredes nas quatro faces. o = meio da frente, no chão do volume. f = [frente, direita, fundo, esquerda]
static func corpo(x: Dictionary, o: Vector3, w: float, p: float, h: float, f: Array, opt := {}) -> void:
	var m: Malha = x.m; var d: Dictionary = x.d; var t0 := m.T; var par: String = opt.get("par", d.par); var c: Color = opt.get("c", x.c)
	if par not in PINTAVEL and not opt.get("tinge", false): c = Color(Color.WHITE.lerp(c, 0.14), c.a) # tijolo, pedra e madeira ficam na própria cor
	for l in 4:
		var L := w if l % 2 == 0 else p; var fr: String = f[l] if l < f.size() else "."; if fr == "-": continue
		m.T = t0 * Transform3D(Basis(Vector3.UP, l * PI / 2), o + [Vector3(0, 0, 0), Vector3(w / 2, 0, -p / 2), Vector3(0, 0, -p), Vector3(-w / 2, 0, -p / 2)][l]); var v := []; var s := (L - 0.3) / fr.length()
		for i in fr.length():
			var k := fr[i]; if k == "." or k == " ": continue
			var t: Array = {"p": [0.95, 2.15, 0.05], "P": [1.35, 2.35, 0.05], "j": [1.1, 1.2, 0.95], "J": [1.9, 1.3, 0.85], "m": [0.6, 0.6, 1.55], "g": [2.7, 2.3, 0.02], "v": [3.4, h - 0.95, 0.25], "a": [3.0, h - 0.75, 0.02], "A": [3.0, h - 0.75, 0.02], "b": [1.6, 2.2, 0.06], "c": [3.2, h - 0.9, 0.45], "f": [3.6, 0.6, h - 1.0], "V": [9.0, h - 0.5, 0.1]}[k]
			var y: float = t[2]; v.append({x = -L / 2 + 0.15 + s * (i + 0.5), y = y, w = minf(t[0], s * (0.96 if k == "V" else 0.86)), h = minf(t[1], h - y - 0.16), arco = d.arco if k in "pPj" and d.antiga else 0.0, tipo = "porta" if k in "pP" else "janela", p = 0 if o.y < 0.8 else 1, k = k})
		m.parede(par, -L / 2, 0, L / 2, h, v, c); if not x.lg: m.quina(par, -L / 2, 0, h, c)
		for q in v: vao(x, q, c, opt)
	m.T = t0
	if opt.get("tampa", false): m.quad("concreto", o + Vector3(-w / 2, h, 0), o + Vector3(w / 2, h, 0), o + Vector3(w / 2, h, -p), o + Vector3(-w / 2, h, -p), Color(0.85, 0.84, 0.82, 0.7))

static func vao(x: Dictionary, q: Dictionary, c: Color, opt := {}) -> void:
	var m: Malha = x.m; var d: Dictionary = x.d; var r: RandomNumberGenerator = x.r; var k: String = q.k; var x0: float = q.x - q.w / 2; var x1: float = q.x + q.w / 2; var y0: float = q.y; var y1: float = q.y + q.h; var lg: bool = x.lg
	if d.antiga and k in "pPjJm":
		if d.get("rustica", false): rustico(x, q, c); return
		Casario.vao(m, q, {esq = d.esq, mold = d.mold, base = "cal", folhas = k == "j" and d.get("folhas", false), conserva = d.conserva, longe = lg}, r); return
	var f := -0.14; var cx: Color = opt.get("cx", FERRO if d.escuro else Color("#e4e4df")); var mt := "madeira" if opt.get("par", "") == "madeira" else "parede"
	m.quad(mt, Vector3(x0, y0, 0), Vector3(x1, y0, 0), Vector3(x1, y0, f), Vector3(x0, y0, f), c); m.quad(mt, Vector3(x0, y1, f), Vector3(x1, y1, f), Vector3(x1, y1, 0), Vector3(x0, y1, 0), c); m.quad(mt, Vector3(x0, y0, 0), Vector3(x0, y0, f), Vector3(x0, y1, f), Vector3(x0, y1, 0), c); m.quad(mt, Vector3(x1, y0, f), Vector3(x1, y0, 0), Vector3(x1, y1, 0), Vector3(x1, y1, f), c)
	match k:
		"p", "P":
			m.pano("pintada", x0, y0, x1, y1, f + 0.02, Color(d.esq, d.conserva))
			if not lg: m.caixa("aluminio", Vector3(x1 - 0.13, y0 + 0.95, f + 0.05), Vector3(0.04, 0.16, 0.05), Color("#c9ced0")); for a in 2: m.caixa("pintada", Vector3(q.x, y0 + 0.22 + a * 1.0, f + 0.03), Vector3(q.w - 0.3, 0.78, 0.02), (d.esq as Color).darkened(0.12), "fdec")
		"g": portao(x, x0, y0, x1, y1, f, true)
		"a": aco(x, x0, y0, x1, y1, f)
		"A": m.pano("vidro_loja", x0, y0, x1, y1, f - 0.35, Color(r.randf(), 0.55, 0.5)); aco(x, x0, y1 - 0.45, x1, y1, f)
		"c":
			var a := 0.24; var nx := maxi(2, roundi(q.w / a)); var ny := maxi(2, roundi(q.h / a)); m.pano("cal", x0, y0, x1, y1, f - 0.02, Color(0.12, 0.12, 0.12))
			for i in nx + 1: m.caixa("cal", Vector3(x0 + q.w * i / nx, y0, f + 0.06), Vector3(0.05, q.h, 0.14), Color("#ece6d8"), "fde" if not lg else "f")
			for i in ny + 1: m.caixa("cal", Vector3(q.x, y0 + q.h * i / ny - 0.02, f + 0.06), Vector3(q.w, 0.05, 0.14), Color("#ece6d8"), "fcb" if not lg else "f")
		_:
			var n := 1 if lg else maxi(1, roundi(q.w / (1.3 if k == "V" else 0.85))); Predio.esquadria(m, x0, y0, x1, y1, f, n, cx, "vidro_loja" if k == "v" else ("vidro_alto" if k == "V" else "vidro"), Color(r.randf(), 0.55, 0.5))
			if k in "jJ" and not lg:
				m.caixa("cantaria", Vector3(q.x, y0 - 0.06, 0.03), Vector3(q.w + 0.16, 0.06, 0.16), Color("#ddd6c8"), "fdec")
				if d.get("grades", false): for i in range(1, int(q.w / 0.14)): m.caixa("ferro", Vector3(x0 + i * 0.14, y0, 0.03), Vector3(0.018, q.h, 0.018), Color("#e9e9e4"), "fde")
				elif d.get("ar", false) and r.randf() < 0.35: m.caixa("aluminio", Vector3(q.x + q.w * 0.2, y0 - 0.55, 0.2), Vector3(0.75, 0.5, 0.32), Color("#e2e4e2"))

static func rustico(x: Dictionary, q: Dictionary, _c: Color) -> void: # portais e folhas de madeira, sem vidro
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var e: Color = x.d.esq if x.d.get("pinta", false) else Color(0.72, 0.6, 0.48); var y1: float = q.y + q.h; m.pano("cal", q.x - q.w / 2, q.y, q.x + q.w / 2, y1, -0.2, Color(0.06, 0.05, 0.045))
	for s in [-1, 1]: m.caixa("tabua", Vector3(q.x + s * q.w / 2, q.y, -0.03), Vector3(0.12, q.h, 0.2), MAD, "fde")
	m.caixa("tabua", Vector3(q.x, y1 - 0.02, -0.03), Vector3(q.w + 0.36, 0.15, 0.2), MAD, "fdeb"); if q.tipo == "janela": m.caixa("tabua", Vector3(q.x, q.y - 0.1, -0.03), Vector3(q.w + 0.3, 0.1, 0.22), MAD, "fdec")
	var mt := "pintada" if x.d.get("pinta", false) else "tabua"; var ab := r.randf()
	for s in [-1, 1]:
		var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, -s * (0.0 if ab < 0.45 else r.randf_range(1.4, 2.7))), Vector3(q.x + s * q.w / 2, q.y, -0.08 if ab < 0.45 else 0.06)); m.caixa(mt, Vector3(-s * q.w / 4, 0, 0), Vector3(q.w / 2 - 0.01, q.h - 0.02, 0.04), Color(e, 0.7)); m.T = t0

static func aco(x: Dictionary, x0: float, y0: float, x1: float, y1: float, f: float) -> void: # porta de enrolar
	var m: Malha = x.m; var c: Color = x.d.get("aco", Color("#a9b0b3")); m.pano("aluminio", x0, y0, x1, y1, f, c.darkened(0.15)); if x.lg: return
	var y := y0; while y < y1 - 0.05: m.quad("aluminio", Vector3(x0, y, f + 0.01), Vector3(x1, y, f + 0.01), Vector3(x1, y + 0.1, f + 0.05), Vector3(x0, y + 0.1, f + 0.05), c); y += 0.12
static func portao(x: Dictionary, x0: float, y0: float, x1: float, y1: float, z: float, cheio := false) -> void: # portão de garagem ou de grade
	var m: Malha = x.m; var c: Color = x.d.get("ferragem", Color("#e4e4df")); var e := 0.05
	if cheio: m.pano("aluminio", x0, y0, x1, y1, z, c)
	for y in [y0, y1 - e]: m.caixa("ferro", Vector3((x0 + x1) / 2, y, z + 0.02), Vector3(x1 - x0, e, e), c)
	if x.lg and not cheio: m.pano("ferro", x0, y0, x1, y0 + 0.5, z, c); return
	var n := int((x1 - x0) / (0.3 if cheio else 0.13)); for i in n + 1: m.caixa("ferro", Vector3(x0 + (x1 - x0) * i / n, y0, z + 0.02), Vector3(0.025, y1 - y0, 0.03), c.darkened(0.06), "fdet")

static func teto(x: Dictionary, o: Vector3, w: float, p: float, h: float, tipo: String, opt := {}) -> void:
	var m: Malha = x.m; var t0 := m.T; m.T = t0 * Transform3D(Basis.IDENTITY, o); var d: Dictionary = x.d.duplicate(); d.teto = tipo; d.merge(opt, true); d.merge({"caixa": false}, true); d.semente = int(d.semente) + int(o.x * 10) + int(h * 7)
	if opt.has("solta"): Comum.telha(m, d, Vector3(-w / 2, h, 0.0), Vector3.RIGHT, Vector3(0, float(opt.solta), -p), w, x.lg)
	else: Comum.cobertura(m, d, w, p, h, opt.get("c", x.c), x.lg, x.r)
	m.T = t0

# ---------------------------------------------------------------- peças
static func pilar(m: Malha, p: Vector3, h: float, e := 0.14, mat := "tabua", c := MAD) -> void: m.caixa(mat, p, Vector3(e, h, e), c, "fdet")
static func varanda(x: Dictionary, o: Vector3, w: float, a: float, h: float, n: int, opt := {}) -> void: # piso, pilares, guarda-corpo e telhado solto
	var m: Malha = x.m; var mat: String = opt.get("mat", "tabua"); var c: Color = opt.get("c", MAD); m.caixa(opt.get("piso", "cantaria"), o + Vector3(0, -0.4, a / 2), Vector3(w, 0.52, a), Color(0.92, 0.88, 0.82), "fdec")
	for i in n:
		var px := lerpf(-w / 2 + 0.12, w / 2 - 0.12, float(i) / (n - 1)); pilar(m, o + Vector3(px, 0.1, a - 0.14), h - 0.1, opt.get("e", 0.15), mat, c)
		if mat == "tabua" and not x.lg: for s in [-1, 1]: m.barra("tabua", o + Vector3(px, h - 0.6, a - 0.14), o + Vector3(px + s * 0.45, h - 0.08, a - 0.14), 0.09, c)
	m.barra(mat, o + Vector3(-w / 2, h - 0.04, a - 0.14), o + Vector3(w / 2, h - 0.04, a - 0.14), 0.14, c)
	if opt.get("guarda", false):
		var vao: int = opt.get("abre", n / 2)
		for i in n - 1:
			if i == vao: continue
			var a0 := lerpf(-w / 2 + 0.12, w / 2 - 0.12, float(i) / (n - 1)); var a1 := lerpf(-w / 2 + 0.12, w / 2 - 0.12, float(i + 1) / (n - 1)); m.barra(mat, o + Vector3(a0, 0.98, a - 0.14), o + Vector3(a1, 0.98, a - 0.14), 0.08, c); m.barra(mat, o + Vector3(a0, 0.3, a - 0.14), o + Vector3(a1, 0.3, a - 0.14), 0.06, c)
			if not x.lg: for k in range(1, int((a1 - a0) / 0.2)): m.caixa(mat, o + Vector3(a0 + k * 0.2, 0.3, a - 0.14), Vector3(0.045, 0.68, 0.045), c, "fdet")
	var s: float = opt.get("sobe", 0.6); teto(x, o + Vector3(0, 0, a + 0.3), w + 0.5, a + 0.3, h, "", {"solta": s})
static func degraus(m: Malha, o: Vector3, w: float, h: float, mat := "cantaria") -> void: var n := maxi(1, roundi(h / 0.18)); for i in n: m.caixa(mat, o + Vector3(0, -0.6, 0.14 + (n - 1 - i) * 0.28), Vector3(w, 0.6 + h * (i + 1) / n, 0.28), Color(0.9, 0.87, 0.82), "fdec")
static func caixa_dagua(m: Malha, o: Vector3, lg: bool, c := AZUL) -> void: m.torno("cal", o, [Vector2(0.52, 0), Vector2(0.64, 0.8), Vector2(0.68, 0.82), Vector2(0.6, 0.92), Vector2(0, 1.0)], 8 if lg else 14, c)
static func vergalhoes(x: Dictionary, o: Vector3, w: float, p: float) -> void: # colunas à espera do próximo andar
	var m: Malha = x.m; for q in [[-1, 0.12], [1, 0.12], [-1, p - 0.12], [1, p - 0.12]]:
		var b := o + Vector3(q[0] * (w / 2 - 0.12), 0, -q[1]); m.caixa("concreto", b, Vector3(0.2, 0.55, 0.2), Color(0.85, 0.84, 0.82)); if not x.lg: for k in 4: m.barra("ferro", b + Vector3([-.06, .06, -.06, .06][k], 0.5, [-.06, -.06, .06, .06][k]), b + Vector3([-.08, .07, -.05, .09][k], 1.25, [-.06, -.08, .07, .06][k]), 0.018, Color("#7a4630"))
static func antena(m: Malha, o: Vector3) -> void: m.barra("ferro", o, o + Vector3(0, 0.7, 0), 0.04, Color("#8d9396")); m.T = m.T.translated_local(o + Vector3(0, 0.75, 0.1)).rotated_local(Vector3.RIGHT, 1.0); m.torno("cal", Vector3.ZERO, [Vector2(0.0, 0), Vector2(0.2, 0.04), Vector2(0.36, 0.14)], 10, Color("#c9cdcc")); m.torno("cal", Vector3.ZERO, [Vector2(0.36, 0.14), Vector2(0.2, 0.03), Vector2(0.0, -0.01)], 10, Color("#c9cdcc")); m.T = m.T.rotated_local(Vector3.RIGHT, -1.0).translated_local(-(o + Vector3(0, 0.75, 0.1)))
static func varal(x: Dictionary, a: Vector3, b: Vector3) -> void: # roupa no varal
	if x.lg: return
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; for q in [a, b]: m.barra("tabua", q - Vector3(0, 1.7, 0), q, 0.06, MAD)
	m.barra("ferro", a, b, 0.012, Color("#d8d8d2")); var n := int(a.distance_to(b) / 0.6); for i in range(1, n):
		var q := a.lerp(b, float(i) / n); var h := r.randf_range(0.35, 0.85); var w := r.randf_range(0.2, 0.42); var c := Color(["#efece4", "#c8574a", "#4d7fa8", "#e2c04a", "#6fa37a", "#efece4", "#8a6fa8"][r.randi() % 7]); var u := (b - a).normalized() * w / 2; m.quad("cal", q - u - Vector3(0, h, 0), q + u - Vector3(0, h, 0), q + u, q - u, c); m.quad("cal", q + u - Vector3(0, h, 0), q - u - Vector3(0, h, 0), q - u, q + u, c)
static func planta(x: Dictionary, o: Vector3, t: float, mat := "folha_miuda") -> void: # arbusto de jardim
	var m: Malha = x.m; var t0 := m.T; for k in (2 if x.lg else 4): m.T = t0 * Transform3D(Basis(Vector3.UP, k * (1.57 if x.lg else 0.785) + t), o); Casario.folha_quad(m, mat, t, Color(0.04, x.r.randf(), 0.95, 0.5))
	m.T = t0
static func cerca(x: Dictionary, a: Vector3, b: Vector3, h := 0.95, c := MAD, ripas := true) -> void:
	var m: Malha = x.m; var L := a.distance_to(b); if L < 0.4: return
	var u := (b - a) / L; for y in [0.28, 0.72]: m.barra("tabua" if c == MAD else "pintada", a + Vector3(0, h * y, 0), b + Vector3(0, h * y, 0), 0.05, c)
	if x.lg or not ripas: for i in int(L / 1.8) + 2: pilar(m, a + u * minf(i * 1.8, L), h, 0.09, "tabua" if c == MAD else "pintada", c)
	else: for i in int(L / 0.17): m.caixa("tabua" if c == MAD else "pintada", a + u * (i * 0.17 + 0.08), Vector3(0.09 if absf(u.x) > 0.5 else 0.02, h + (0.04 if i % 2 else 0.0), 0.02 if absf(u.x) > 0.5 else 0.09), c, "fdetc")
static func placa(x: Dictionary, o: Vector3, w: float, h: float, c: Color) -> void: # letreiro: fundo e letras sugeridas
	var m: Malha = x.m; m.caixa("pintada", o, Vector3(w, h, 0.1), c); if x.lg: return
	var cl := Color("#f7f1e0") if c.get_luminance() < 0.5 else Color("#33302c"); var px := o.x - w * 0.36; while px < o.x + w * 0.34: var k: float = x.r.randf_range(0.1, 0.26) * h / 0.5; m.caixa("cal", Vector3(px + k / 2, o.y + h * 0.26, o.z + 0.055), Vector3(k, h * x.r.randf_range(0.36, 0.5), 0.03), cl, "fdec"); px += k + 0.07 * h / 0.5
static func mesa(x: Dictionary, o: Vector3, c := Color("#e9e4d6"), sol := false) -> void:
	if x.lg: return
	var m: Malha = x.m; m.torno("cal", o, [Vector2(0.05, 0), Vector2(0.05, 0.7), Vector2(0.4, 0.71), Vector2(0.4, 0.75), Vector2(0, 0.75)], 10, c); for k in 4: var a := k * PI / 2 + 0.5; var q := o + Vector3(cos(a), 0, sin(a)) * 0.72; m.caixa("cal", q + Vector3(0, 0.42, 0), Vector3(0.38, 0.04, 0.38), c); m.caixa("cal", q + Vector3(cos(a), 0, sin(a)) * 0.18 + Vector3(0, 0.44, 0), Vector3(0.06 + 0.3 * absf(sin(a)), 0.42, 0.06 + 0.3 * absf(cos(a))), c); m.barra("aluminio", q, q + Vector3(0, 0.42, 0), 0.05, c.darkened(0.2))
	if sol: m.barra("tabua", o, o + Vector3(0, 2.4, 0), 0.05); m.torno("cal", o + Vector3(0, 2.0, 0), [Vector2(1.35, 0), Vector2(0.05, 0.5), Vector2(0, 0.5)], 8, Color(Comum.FORTES[x.r.randi() % 7]))
static func escada_lado(x: Dictionary, o: Vector3, p: float, h: float) -> void: # escada de concreto encostada na parede
	var n := roundi(h / 0.2); for i in n: x.m.caixa("concreto", o + Vector3(0, h * i / n - (0.0 if x.lg else 0.12), -p * (i + 0.5) / n), Vector3(0.85, h / n + 0.12, p / n + 0.02), Color(0.88, 0.87, 0.84), "fdetcb")
static func guarda(x: Dictionary, o: Vector3, w: float, h := 0.95, c := FERRO) -> void: # guarda-corpo de ferro de frente
	var m: Malha = x.m; m.caixa("ferro", o + Vector3(0, h, 0), Vector3(w, 0.05, 0.05), c); m.caixa("ferro", o + Vector3(0, 0.08, 0), Vector3(w, 0.04, 0.04), c); var n := int(w / (0.5 if x.lg else 0.13)); for i in n + 1: m.caixa("ferro", o + Vector3(-w / 2 + w * i / n, 0.08, 0), Vector3(0.022, h - 0.08, 0.022), c, "fdet")
static func cor(r: RandomNumberGenerator, l: Array) -> Color: return Color(l[r.randi() % l.size()])
static func espelha(x: Dictionary, s: String) -> String: return s.reverse() if x.esp else s

# ---------------------------------------------------------------- roça
static func pau_a_pique(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = minf(x.w, r.randf_range(5.6, 7.6)); var p: float = minf(x.p, 5.4); var h := 2.35; x.d.rustica = true; x.d.arco = 0.0; corpo(x, Vector3.ZERO, w, p, h, [espelha(x, "jp." if w < 6.6 else "jpj"), ".j", "p..", "."])
	if not x.lg: # esteios e varas aparentes onde o barro caiu
		for k in int(w / 1.3) + 1: m.barra("tabua", Vector3(-w / 2 + 0.05 + k * (w - 0.1) / int(w / 1.3), 0, 0.02), Vector3(-w / 2 + 0.05 + k * (w - 0.1) / int(w / 1.3), h, 0.02), 0.11, Color(0.6, 0.5, 0.42))
		var px := r.randf_range(-w * 0.3, w * 0.3); for k in 5: m.barra("tabua", Vector3(px - 0.5, 0.25 + k * 0.13, 0.02), Vector3(px + 0.5, 0.25 + k * 0.13, 0.02), 0.035, Color(0.55, 0.45, 0.36))
	teto(x, Vector3.ZERO, w, p, h, "quatro" if r.randf() < 0.4 else "duas", {"inc": 0.85}); m.torno("cal", Vector3(w / 2 + 0.6, 0, 0.5), [Vector2(0.18, 0), Vector2(0.3, 0.25), Vector2(0.2, 0.45), Vector2(0.22, 0.5)], 10, Color("#a5623c")); cerca(x, Vector3(-w / 2 - 1.4, 0, 1.2), Vector3(-w / 2 - 1.4, 0, -p), 1.0, MAD, false)

static func colono(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = minf(x.w, 8.6); var p: float = minf(x.p - 1.7, 6.2); var o := Vector3(0, 0.3, -1.6); x.d.arco = 0.0; x.d.rustica = r.randf() < 0.5; x.d.pinta = true
	corpo(x, o, w, p, 2.75, [espelha(x, "jpj" if r.randf() < 0.6 else "jpjp"), "jj", "j.p", "m."]); m.caixa("pedra", Vector3(0, -0.5, -1.6 - p / 2), Vector3(w + 0.1, 0.82, p + 0.1), Color.WHITE, "fdet"); teto(x, o, w, p, 2.75, "duas", {"inc": 0.55}); varanda(x, Vector3(0, 0.2, -1.6), w, 1.6, 2.4, 4, {"sobe": 0.55}); chamine(x, Vector3(w * 0.32, 3.4, -1.6 - p * 0.7), 1.5)
static func chamine(x: Dictionary, o: Vector3, h: float) -> void: x.m.caixa("tijolo_velho", o, Vector3(0.6, h, 0.6)); x.m.caixa("tijolo_velho", o + Vector3(0, h - 0.1, 0), Vector3(0.74, 0.14, 0.74))

static func bandeirista(x: Dictionary) -> void: # corpo fechado e alpendre encaixado no meio
	var m: Malha = x.m; var w: float = x.w; var p: float = x.p; var h := 3.2; var a := w * 0.36; var l := (w - a) / 2; var f := 2.0; x.d.rustica = true; x.d.arco = 0.0
	for s in [-1, 1]: corpo(x, Vector3(s * (w - l) / 2, 0, 0), l, f, h, ["j", "." if s > 0 else "p", "-", "p" if s > 0 else "."])
	corpo(x, Vector3(0, 0, -f), w, p - f, h, [".P.", ".j", "j.j", "j."]); m.caixa("cantaria", Vector3(0, -0.4, -f / 2), Vector3(a, 0.5, f), Color(0.9, 0.86, 0.8), "fc")
	for s in [-1, 0, 1]: pilar(m, Vector3(s * (a / 2 - 0.2), 0.1, -0.15), h - 0.2, 0.2)
	m.barra("tabua", Vector3(-a / 2, h - 0.12, -0.15), Vector3(a / 2, h - 0.12, -0.15), 0.24, MAD); teto(x, Vector3.ZERO, w, p, h, "quatro", {"inc": 0.62})

static func sede(x: Dictionary) -> void: # casa de fazenda sobre porão, com escada e muitas janelas
	var m: Malha = x.m; var w: float = x.w; var p: float = x.p - 1.8; var por := 1.7; var h := 3.5; var o := Vector3(0, por, -1.8); x.d.folhas = true; var n := 6 if w > 10.0 else 5
	m.caixa("pedra", Vector3(0, -0.5, -1.8 - p / 2), Vector3(w + 0.16, por + 0.5, p + 0.16), Color.WHITE, "fdetc"); var meio := "" ; for i in n: meio += "p" if i == n / 2 else "j"
	corpo(x, o, w, p, h, [espelha(x, meio), "jjj", "jpjj", "jjj"]); m.caixa("cal", o + Vector3(0, h - 0.5, 0.05), Vector3(w + 0.1, 0.24, 0.16), Color(x.d.mold, 0.9), "fdb")
	for s in [-1, 1]: m.caixa("cal", o + Vector3(s * (w / 2 - 0.13), 0, 0.02), Vector3(0.3, h - 0.2, 0.08), Color(x.d.mold, 0.9), "fde")
	teto(x, o, w, p, h, "quatro", {"inc": 0.55}); var px := (-w / 2 + 0.15 + (w - 0.3) / n * (n / 2 + 0.5)) * (-1.0 if x.esp else 1.0); m.caixa("cantaria", Vector3(px, -0.5, -1.2), Vector3(2.4, por + 0.5, 1.2), Color("#ddd5c6"), "fdec"); degraus(m, Vector3(px, 0, -0.6), 1.7, por - 0.18)
	for s in [-1, 1]: for z in [-1.7, -0.65]: pilar(m, Vector3(px + s * 1.1, por, z), 1.0, 0.09, "ferro", FERRO); m.barra("ferro", Vector3(px + s * 1.1, por + 1.0, -1.7), Vector3(px + s * 1.1, por + 1.0, -0.65), 0.05, FERRO)
	for s in [-1, 1]: planta(x, Vector3(px + s * 3.0, 0, -0.9), 1.1)

static func alpendre(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var nova: bool = not x.d.antiga; var w: float = x.w; var a := 2.1; var p: float = x.p - a; var h := 3.0; var o := Vector3(0, 0.25, -a); x.d.folhas = not nova; m.caixa("pedra", Vector3(0, -0.5, -a - p / 2), Vector3(w + 0.1, 0.76, p + 0.1), Color.WHITE, "fdet")
	if nova: # corpo em L, com varanda só de um lado
		var l := w * 0.42; var s := -1.0 if x.esp else 1.0; corpo(x, o, w, p, h, ["pJ" if x.esp else "Jp", "Jm", "jpj", "J"]); corpo(x, Vector3(s * (w - l) / 2, 0.25, 0), l, a, h, ["J", ".", "-", "."]); teto(x, o, w, p, h, "quatro", {"inc": 0.42}); teto(x, Vector3(s * (w - l) / 2, 0.25, 0), l, a + 1.4, h, "frente", {"inc": 0.42}); varanda(x, Vector3(-s * l / 2, 0.2, -a), w - l, a, 2.7, 3, {"mat": "madeira", "c": Color(1.2, 1.05, 0.9), "e": 0.18, "sobe": 0.6, "piso": "granilite"}); cerca(x, Vector3(-w / 2 - 0.5, 0, 1.4), Vector3(-w / 2 - 0.5, 0, -p), 1.0, Color("#eeeae0"), false)
	else: corpo(x, o, w, p, h, ["jpjpj" if w > 9.5 else "jpj", "jj", "j.pj", "jj"]); teto(x, o, w, p, h, "quatro", {"inc": 0.5}); varanda(x, Vector3(0, 0.25, -a), w, a, 2.65, 5, {"guarda": true, "abre": 1 if w > 9.5 else 2, "sobe": 0.7}); degraus(m, Vector3(-w / 2 + (w - 0.2) * (1.5 if w > 9.5 else 2.5) / 4.0, 0, 0.0), 1.3, 0.3)
	planta(x, Vector3(w * 0.36, 0, 0.7), 0.8); if r.randf() < 0.5: chamine(x, Vector3(-w * 0.28, 3.6, -a - p * 0.75), 1.6)

static func enxaimel(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = minf(x.w, 8.4); var p: float = x.p - 1.2; var h := 2.9; var mad := Color(0.42, 0.33, 0.27); var o := Vector3(0, 0.3, 0); x.d.arco = 0.0; x.d.folhas = true; m.caixa("pedra", Vector3(0, -0.5, -p / 2), Vector3(w + 0.1, 0.82, p + 0.1), Color.WHITE, "fdet"); var H := h + 1.0
	corpo(x, o, w, p, H, [espelha(x, "j.p.j"), "j.j", "jpj", "j.j"]); var inc := 1.0; teto(x, o, w, p, H, "frente", {"inc": inc}); var pico := w / 2 * inc
	for z in ([0.03] if x.lg else [0.03, -p - 0.03]): # vigas aparentes
		for k in 6: var a := -w / 2 + 0.08 + (w - 0.16) * k / 5.0; m.barra("tabua", o + Vector3(a, 0, z), o + Vector3(a, H + maxf(0.0, pico - absf(a) * inc) - 0.05, z), 0.17, mad, 0.1)
		for y in [0.08, 0.9, H - 0.6, H]: m.barra("tabua", o + Vector3(-w / 2, y, z + 0.01), o + Vector3(w / 2, y, z + 0.01), 0.1, mad, 0.16)
		m.barra("tabua", o + Vector3(-w * 0.27, H + pico * 0.42, z + 0.01), o + Vector3(w * 0.27, H + pico * 0.42, z + 0.01), 0.1, mad, 0.15); for s in [-1, 1]: m.barra("tabua", o + Vector3(s * (w / 2 - 0.1), 0.1, z), o + Vector3(s * (w / 2 - 0.1 - w / 5.0), H - 0.6, z), 0.1, mad, 0.15)
	m.caixa("vidro_antigo", o + Vector3(0, H + 0.45, 0.02), Vector3(0.8, 0.95, 0.03), Color(r.randf(), 0.6, 0.5), "f"); for s in [-1, 0, 1]: m.caixa("pintada", o + Vector3(s * 0.4, H + 0.42, 0.05), Vector3(0.07, 1.0, 0.06), Color("#f1ece0"))
	for s in [-1, 1]: m.caixa("tabua", o + Vector3(s * w * 0.4 * 0.98, 0.62, 0.2), Vector3(1.1, 0.2, 0.24), mad); planta(x, o + Vector3(s * w * 0.4, 0.74, 0.2), 0.42)
	chamine(x, Vector3(w * 0.22, H + pico * 0.45, -p * 0.7), 1.6)

static func madeira(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = minf(x.w, r.randf_range(6.6, 8.8)); var a := 1.7; var p: float = minf(x.p - a, 7.2); var h := 2.7; var b := 0.55; var o := Vector3(0, b, -a); x.d.arco = 0.0; x.d.rustica = true; x.d.pinta = true; x.d.par = x.d.par if x.d.par.begins_with("tabua") else "tabua_pintada"
	for i in 4: for j in 3: m.caixa("pedra", Vector3(lerpf(-w / 2 + 0.2, w / 2 - 0.2, i / 3.0), -0.8, -a - 0.2 - (p - 0.4) * j / 2.0), Vector3(0.36, b + 0.8, 0.36), Color.WHITE, "fdet")
	m.caixa("tabua", Vector3(0, b - 0.16, -a - p / 2), Vector3(w + 0.1, 0.18, p + 0.1), MAD, "fdet"); corpo(x, o, w, p, h, [espelha(x, "jpj"), "jj", "p.j", "j."]); teto(x, o, w, p, h, "duas" if r.randf() < 0.5 else "frente", {"inc": 0.62}); varanda(x, Vector3(0, b - 0.1, -a), w, a, 2.45, 4, {"guarda": true, "piso": "tabua", "sobe": 0.35, "abre": 1}); degraus(m, Vector3(0, 0, 0.0), 1.2, b - 0.1, "tabua")
	for s in [-1, 1]: for z in [0.02, -p - 0.02]: m.caixa("pintada", o + Vector3(s * (w / 2 - 0.04), 0, z), Vector3(0.14, h, 0.05), Color("#f1ece0"), "fdet")

static func estacas(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var barr: bool = x.d.mod == "Barraco sobre estacas"; var w: float = minf(x.w, r.randf_range(5.4, 7.2)); var a := 1.5; var p: float = minf(x.p - a, 5.6); var b := 1.5 if barr else 0.8; var h := 2.4; var o := Vector3(0, b, -a); x.d.rustica = true; x.d.arco = 0.0; x.d.pinta = not barr
	for i in 4: for j in 4: m.barra("tabua", Vector3(lerpf(-w / 2 + 0.1, w / 2 - 0.1, i / 3.0) + r.randf_range(-0.05, 0.05), -1.6, -0.1 - (p + a - 0.2) * j / 3.0), Vector3(lerpf(-w / 2 + 0.1, w / 2 - 0.1, i / 3.0), b, -0.1 - (p + a - 0.2) * j / 3.0), 0.13, Color(0.6, 0.52, 0.45))
	m.caixa("tabua", Vector3(0, b - 0.12, -(p + a) / 2), Vector3(w + 0.2, 0.14, p + a), MAD); corpo(x, o, w, p, h, [espelha(x, "jp."), ".j", "j..", "."]); teto(x, o, w, p, h, "duas", {"inc": 0.35 if barr else 0.6}); guarda_pau(x, Vector3(-w / 2, b, -0.08), Vector3(w * 0.16, b, -0.08)); for s in [-1, 1]: pilar(m, Vector3(s * (w / 2 - 0.1), b, -0.1), 2.2, 0.1)
	teto(x, Vector3(0, 0, 0.2), w + 0.3, a + 0.2, b + 2.15, "", {"solta": 0.3}); degraus(m, Vector3(w * 0.32, 0, 0), 0.95, b - 0.1, "tabua")
	if not barr: Ruas.canoa(m, Vector3(-w / 2 - 1.1, 0.25, -1.5), PI / 2 + 0.1, 4.2, cor(r, ["#3f7fae", "#c8574a", "#4f9a6a", "#d9a83f"]))
	else: varal(x, Vector3(w * 0.45, b + 1.7, -0.2), Vector3(-w * 0.45, b + 1.7, -0.2))
static func guarda_pau(x: Dictionary, a: Vector3, b: Vector3) -> void: for y in [0.45, 0.9]: x.m.barra("tabua", a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.06, MAD)

static func pedra(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = minf(x.w, 9.0); var p: float = minf(x.p, 7.6); var h := 2.8 * mini(x.n, 2); x.d.arco = 0.0; x.d.folhas = true; for a in mini(x.n, 2): corpo(x, Vector3(0, a * 2.8, 0), w, p, 2.8, [espelha(x, "jpj") if a == 0 else "jjj", "jj", "jpj", "j."])
	teto(x, Vector3.ZERO, w, p, h, "duas", {"inc": 0.85}); m.caixa("pedra", Vector3(w * 0.5 + 0.35, -0.4, -p * 0.5), Vector3(0.7, h + p * 0.42 + 1.6, 1.5)); m.caixa("pedra", Vector3(w * 0.5 + 0.35, h + p * 0.42 + 1.2, -p * 0.5), Vector3(0.9, 0.18, 1.7)); teto(x, Vector3(0, 0, 1.2), 2.4, 1.2, 2.45, "", {"solta": 0.6}); for s in [-1, 1]: pilar(m, Vector3(s * 1.05, 0, 1.0), 2.5, 0.14)
	for s in [-1, 1]: planta(x, Vector3(s * w * 0.36, 0, 0.5), 0.9)

static func venda_estrada(x: Dictionary) -> void:
	var m: Malha = x.m; var w: float = x.w; var a := 2.3; var p: float = x.p - a; var h := 3.0; x.d.rustica = true; x.d.pinta = true; x.d.arco = 0.0; corpo(x, Vector3(0, 0.1, -a), w, p, h, ["pPPj", "j.", "j.p", "."]); teto(x, Vector3(0, 0.1, -a), w, p, h, "duas", {"inc": 0.55}); varanda(x, Vector3(0, 0.05, -a), w, a, 2.6, 5, {"sobe": 0.55}); placa(x, Vector3(0, 2.62, 0.22), 3.0, 0.5, x.d.esq)
	for k in 3: Ruas.barril(m, Vector3(-w * 0.42 + k * 0.75, 0.12, -a + 0.45)); if not x.lg: Ruas.caixote(m, Vector3(w * 0.36, 0.12, -a + 0.5)); m.caixa("tabua", Vector3(w * 0.1, 0.5, -a + 0.35), Vector3(2.0, 0.07, 0.36), MAD); for s in [-1, 1]: pilar(m, Vector3(w * 0.1 + s * 0.8, 0.1, -a + 0.35), 0.42, 0.09)
	m.barra("tabua", Vector3(-w * 0.3, 0.95, 1.6), Vector3(w * 0.1, 0.95, 1.6), 0.09, MAD); for q in [-0.3, 0.1]: pilar(m, Vector3(w * q, -0.3, 1.6), 1.3, 0.1) # onde se amarra a montaria

static func bar_praia(x: Dictionary) -> void:
	var m: Malha = x.m; var w: float = minf(x.w, 8.0); var p := 4.4; var o := Vector3(0, 0.35, -2.6); m.caixa("madeira", Vector3(0, -0.6, -2.4), Vector3(w + 1.0, 0.95, 7.0), Color(1.2, 1.1, 1.0)); corpo(x, o, w * 0.62, p * 0.6, 2.7, ["-", ".", "p", "."], {"par": "madeira"}); m.caixa("madeira", o + Vector3(0, 0, 0.3), Vector3(w * 0.66, 1.1, 0.5), Color(1.1, 1.0, 0.9)); m.pano("vidro_loja", -w * 0.3, 1.0, w * 0.3, 3.0, -4.0, Color(0.3, 0.5, 0.5))
	for s in [-1, 1]: for z in [0.4, -5.4]: pilar(m, Vector3(s * (w / 2 - 0.2), 0.35, z), 2.7, 0.18)
	teto(x, Vector3(0, 0, 0.6), w, 6.2, 3.05, "quatro", {"inc": 0.8, "cob": "palha", "corcob": Color.WHITE}); for k in 3: mesa(x, Vector3(-w * 0.34 + k * w * 0.34, 0.35, -0.5), cor(x.r, ["#e9e4d6", "#d9a83f", "#4f9a94"]), false)
	mesa(x, Vector3(w * 0.4, 0, 2.2), Color("#efe9dc"), true)

# ---------------------------------------------------------------- periferia
static func laje(x: Dictionary, venda := false) -> void: # térreo pronto, laje com caixa-d'água, vergalhão, puxadinho ou festa
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = minf(x.w, r.randf_range(6.0, 9.4)); var p: float = minf(x.p, r.randf_range(7.0, 9.4)); var n: int = clampi(x.n, 1, 3); var h := 2.75; var s := -1.0 if x.esp else 1.0; var ew := 1.0; var cw := w - ew; x.d.grades = true; x.d.antiga = false; var ch := s * -ew / 2
	for a in n:
		var c: Color = x.c if a == 0 or r.randf() < 0.5 else cor(r, Comum.FORTES + Comum.TINTAS); var par: String = x.d.par if a == 0 or r.randf() < 0.6 else ["bloco", "bloco_concreto"][r.randi() % 2]; var fr := espelha(x, ("Ap" if venda else ["jp", "pj", "gp"][r.randi() % 3]) if a == 0 else ["jj", "jb", "Jm"][r.randi() % 3]); corpo(x, Vector3(ch, a * h, 0), cw, p, h, [fr, "m.j", "j.m", "m.m"], {"par": par, "c": Color(c, x.d.conserva)}); m.caixa("concreto", Vector3(ch, a * h + h - 0.12, -p / 2 + 0.2), Vector3(cw + 0.12, 0.14, p + 0.5), Color(0.86, 0.85, 0.82))
	var H := n * h; m.quad("concreto", Vector3(ch - cw / 2, H + 0.02, 0), Vector3(ch + cw / 2, H + 0.02, 0), Vector3(ch + cw / 2, H + 0.02, -p), Vector3(ch - cw / 2, H + 0.02, -p), Color(0.82, 0.81, 0.78, 0.6)); for a in n: escada_lado(x, Vector3(s * (w / 2 - ew / 2) , a * h, -0.4 if a % 2 == 0 else -0.4), p * 0.72, h)
	var modo := 2 if x.d.mod == "Casa com laje de festa" else r.randi() % 3
	if modo == 0: vergalhoes(x, Vector3(ch, H, 0), cw, p)
	elif modo == 1: var pw := cw * r.randf_range(0.45, 0.7); corpo(x, Vector3(ch - s * (cw - pw) / 2, H, -p * 0.4), pw, p * 0.6, 2.3, ["pj", "m", ".", "."], {"par": ["bloco", "zinco_velho", "tabua"][r.randi() % 3]}); teto(x, Vector3(ch - s * (cw - pw) / 2, H, -p * 0.4), pw, p * 0.6, 2.3, "meia", {"cob": "zinco_velho" if r.randf() < 0.5 else "zinco", "inc": 0.18, "par": "zinco"})
	else:
		for q in [-1, 1]: for z in [-0.4, -p * 0.62]: pilar(m, Vector3(ch + q * (cw / 2 - 0.3), H, z), 2.4, 0.1, "ferro", Color("#8d9396"))
		teto(x, Vector3(ch, 0, -0.1), cw, p * 0.6, H + 2.4, "", {"solta": 0.3, "cob": "zinco"}); mesa(x, Vector3(ch - cw * 0.2, H, -1.5)); mesa(x, Vector3(ch + cw * 0.2, H, -2.4), Color("#d9b63f")); guarda(x, Vector3(ch, H, -0.06), cw, 0.95, Color("#e4e4df"))
	caixa_dagua(m, Vector3(ch + s * cw * 0.26, H, -p * 0.8), x.lg); if modo != 2: varal(x, Vector3(ch - cw * 0.4, H + 1.8, -0.7), Vector3(ch + cw * 0.4, H + 1.8, -0.7))
	if not x.lg: antena(m, Vector3(ch - s * cw * 0.4, H + (2.5 if modo == 1 else 0.0), -p * 0.6))
	if venda: placa(x, Vector3(ch, h - 0.42, 0.1), cw * 0.6, 0.45, cor(r, Comum.FORTES)); Predio.toldo(m, ch, cw * 0.86, 2.55, cor(r, Comum.FORTES)) if r.randf() < 0.5 else null

static func empilhadas(x: Dictionary) -> void: # casas uma sobre a outra, cada andar de um jeito
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var n: int = clampi(x.n + 1, 2, 4); var w: float = minf(x.w, 8.6); var p: float = minf(x.p, 8.4); var y := 0.0; x.d.grades = true; x.d.antiga = false; var igual: bool = x.d.mod == "Sobrado de tijolo aparente"; var ew := 1.0; var cx := ew / 2
	for a in n:
		var h := r.randf_range(2.55, 2.8); var aw := (w - ew) * (1.0 if igual or a == 0 else r.randf_range(0.78, 1.04)); var av := 0.0 if a == 0 else r.randf_range(-0.6, 0.55); var c: Color = x.c if igual else cor(r, Comum.FORTES + Comum.TINTAS); var par: String = x.d.par if igual else ["reboco_rustico", "bloco", "reboco_rustico", "bloco_concreto"][r.randi() % 4]
		corpo(x, Vector3(cx, y, av), aw, p + av, h, [["pg", "pj", "jp"][r.randi() % 3] if a == 0 else ["jj", "bj", "jb", "mJ"][r.randi() % 4], "m.j", "j.m", "m.m"], {"par": par, "c": Color(c, x.d.conserva)}); y += h; m.caixa("concreto", Vector3(cx, y - 0.13, (av + 0.3) / 2 - p / 2), Vector3(aw + 0.2, 0.15, p + av + 0.5), Color(0.86, 0.85, 0.82)); if a > 0 and r.randf() < 0.6: guarda(x, Vector3(cx, y - h, av + 0.34), aw * 0.9, 0.9, cor(r, ["#e4e4df", "#2a2e31", "#4f7f9a"])); m.caixa("concreto", Vector3(cx, y - h - 0.12, av + 0.2), Vector3(aw * 0.92, 0.12, 0.5), Color(0.86, 0.85, 0.82))
		if a < n - 1: escada_lado(x, Vector3(-w / 2 + ew / 2, y - h, -0.3), p * 0.75, h)
	if r.randf() < 0.5: vergalhoes(x, Vector3(cx, y, 0), w - ew - 0.6, p - 0.4)
	else: for s in [-1, 1]: for z in [-0.4, -p + 0.8]: pilar(m, Vector3(cx + s * (w - ew) * 0.4, y, z), 2.1, 0.1)
	if r.randf() < 0.6: teto(x, Vector3(cx, 0, 0), (w - ew) * 0.9, p * 0.7, y + 2.1, "", {"solta": 0.35, "cob": "zinco"})
	caixa_dagua(m, Vector3(cx + w * 0.2, y, -p * 0.82), x.lg); varal(x, Vector3(cx - w * 0.32, y + 1.7, -0.8), Vector3(cx + w * 0.32, y + 1.7, -0.8))

static func barraco(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var n := 3 if x.d.mod == "Barraco de três pisos" else mini(x.n, 2); var w: float = minf(x.w, r.randf_range(4.6, 6.8)); var p: float = minf(x.p, r.randf_range(4.8, 6.6)); var y := 0.0; x.d.rustica = true; x.d.antiga = true; x.d.arco = 0.0; var ps := ["zinco_velho", "tabua", "zinco", "tabua_pintada", "bloco"]
	for a in n:
		var h := r.randf_range(2.2, 2.5); var aw := w * (1.0 if a == 0 else r.randf_range(0.82, 1.05)); x.d.pinta = r.randf() < 0.4; corpo(x, Vector3(r.randf_range(-0.2, 0.2) if a else 0.0, y, 0.0), aw, p, h, [espelha(x, "pj" if a == 0 else ["jp", "j.", "jj"][r.randi() % 3]), "j.", ".", ".m"], {"par": x.d.par if a == 0 else ps[r.randi() % 5], "c": cor(r, Comum.TINTAS)}); y += h
		if not x.lg: for k in 3: m.caixa(ps[r.randi() % 3], Vector3(r.randf_range(-0.35, 0.3) * aw, y - h + r.randf_range(0.0, 1.3), 0.02), Vector3(r.randf_range(0.5, 1.1), r.randf_range(0.5, 0.95), 0.05), Color(0.95, 0.9, 0.85), "fdec") # remendos
		if a < n - 1: m.caixa("tabua", Vector3(0, y - 0.08, 0.35), Vector3(aw, 0.1, 0.9), MAD); guarda_pau(x, Vector3(-aw / 2, y, 0.75), Vector3(aw / 2, y, 0.75)); m.barra("tabua", Vector3(w / 2 - 0.35, y - h, 1.5), Vector3(w / 2 - 0.35, y + 0.2, 0.8), 0.08, MAD); m.barra("tabua", Vector3(w / 2 - 0.85, y - h, 1.5), Vector3(w / 2 - 0.85, y + 0.2, 0.8), 0.08, MAD); for k in 7: m.barra("tabua", Vector3(w / 2 - 0.85, y - h + k * h / 7, 1.5 - k * 0.1), Vector3(w / 2 - 0.35, y - h + k * h / 7, 1.5 - k * 0.1), 0.05, MAD)
	teto(x, Vector3.ZERO, w, p, y, "meia", {"inc": 0.22, "cob": x.d.cob if x.d.cob.begins_with("zinco") else "zinco_velho"}); if not x.lg: for k in 5: m.caixa("pedra_cinza", Vector3(r.randf_range(-0.4, 0.4) * w, y + 0.12 + k * 0.03, -0.3 - k * 0.12), Vector3(0.24, 0.16, 0.2)); antena(m, Vector3(-w * 0.35, y + 0.3, -p * 0.5))
	if r.randf() < 0.5: caixa_dagua(m, Vector3(w * 0.5 + 0.7, 0.7, -p * 0.5), x.lg); m.caixa("bloco", Vector3(w * 0.5 + 0.7, -0.6, -p * 0.5), Vector3(1.2, 1.3, 1.2))

static func muro_frente(x: Dictionary) -> void: # recuo, garagem coberta, muro ou grade na calçada
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = x.w; var rec := 3.0; var p: float = x.p - rec; var h := 2.9; var s := -1.0 if x.esp else 1.0; var gw := 3.2; var novo: bool = x.d.mod == "Casa térrea de bairro novo"; var per: bool = x.d.mod == "Casa de periferia com muro"; x.d.antiga = false; x.d.grades = not novo; x.d.ar = not per; x.d.ferragem = cor(r, ["#e4e4df", "#2a2e31", "#6b7276", "#7a5a3c"]); var n: int = clampi(x.n, 1, 2)
	var cw := w - gw; corpo(x, Vector3(0, 0.12, -rec), w, p, h, ["pJ" if x.esp else "Jp", "j.m", "Jp", "m.j"]) ; if n > 1: corpo(x, Vector3(-s * gw / 2, h + 0.12, -rec + 0.3), cw, p, h, ["bj", "j.", "jj", "j"]); guarda(x, Vector3(-s * gw / 2, h + 0.2, -rec + 1.0), cw * 0.9); m.caixa("concreto", Vector3(-s * gw / 2, h, -rec + 0.5), Vector3(cw, 0.15, 1.1), Color(0.9, 0.89, 0.86))
	var H := n * h + 0.12; var ox := -s * gw / 2 if n > 1 else 0.0; var ow := cw if n > 1 else w
	if novo: teto(x, Vector3(ox, 0, -rec), ow, p, H, "laje", {"plat": 0.9}); m.caixa("madeira", Vector3(s * w * 0.12, 0.12, -rec + 0.06), Vector3(1.5, h + 0.9, 0.12), Color(1.3, 1.15, 1.0)); m.caixa("concreto", Vector3(s * (w - gw) / 2, 2.6, -rec + 1.5), Vector3(gw, 0.2, 3.0), Color(0.95, 0.94, 0.92))
	else:
		teto(x, Vector3(ox, 0, -rec), ow, p, H, ["quatro", "duas", "frente"][r.randi() % 3], {"inc": 0.42}); teto(x, Vector3(s * (w - gw) / 2, 0, -0.35), gw, rec - 0.3, 2.45, "", {"solta": 0.35, "cob": "zinco" if per else x.d.cob}); pilar(m, Vector3(s * (w / 2 - gw + 0.1), 0, -0.6), 2.5, 0.16, "cal", Color("#e8e2d4"))
	m.caixa("granilite" if novo else "concreto", Vector3(0, -0.4, -rec / 2), Vector3(w, 0.46, rec), Color(0.86, 0.85, 0.83), "fc"); if not x.lg and r.randf() < 0.6 and x.d.get("ano", 0) > 1960: m.T = m.T.translated_local(Vector3(s * (w - gw) / 2, 0.08, -1.7)).rotated_local(Vector3.UP, PI / 2); Ruas.carro(m, r.randi() % 4, cor(r, ["#d9dcdd", "#2b2f33", "#8d9396", "#a33a30", "#3d5a78"])); m.T = m.T.rotated_local(Vector3.UP, -PI / 2).translated_local(-Vector3(s * (w - gw) / 2, 0.08, -1.7))
	var x0 := -s * w / 2; var xg := s * (w / 2 - gw); var hm := 2.1 if per else (0.7 if x.d.mod == "Casa com garagem e grade" else 0.5); var a0 := minf(x0, xg); var a1 := maxf(x0, xg); m.caixa(x.d.par if x.d.par in PINTAVEL else "reboco", Vector3((a0 + a1) / 2, -0.4, -0.1), Vector3(a1 - a0, hm + 0.4, 0.18), x.c.darkened(0.06)); m.caixa("cantaria", Vector3((a0 + a1) / 2, hm, -0.1), Vector3(a1 - a0 + 0.06, 0.07, 0.28), Color("#ddd6c8"))
	if hm < 1.0 and not novo: portao(x, a0, hm + 0.07, a1, 2.0, -0.12)
	if not novo: portao(x, minf(xg, xg + s * gw) + 0.05, 0.05, maxf(xg, xg + s * gw) - 0.05, 2.1, -0.12, per); for q in [xg, xg + s * gw]: m.caixa(x.d.par if x.d.par in PINTAVEL else "reboco", Vector3(q - (0.0 if q == xg else s * 0.12), -0.4, -0.1), Vector3(0.26, 2.7, 0.26), x.c)
	for k in 3: planta(x, Vector3(lerpf(a0 + 0.7, a1 - 0.7, k / 2.0), 0.06, -0.85), r.randf_range(0.6, 1.0))
	if per: caixa_dagua(m, Vector3(-s * w * 0.3, H + 0.3, -x.p + 1.0), x.lg)

# ---------------------------------------------------------------- bairro
static func geminada(x: Dictionary) -> void: # duas casas espelhadas numa parede só
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = x.w; var p: float = x.p - 1.4; var sob: bool = x.d.mod == "Sobrado geminado"; var n := 2 if sob else 1; var h := 3.0; var c2 := cor(r, Comum.TINTAS + Comum.FORTES)
	for s in [-1, 1]:
		var c: Color = x.c if s < 0 else Color(c2, x.d.conserva); var o := Vector3(s * w / 4, 0.15, -1.4)
		for a in n: corpo(x, o + Vector3(0, a * h, 0), w / 2, p, h, [("jp" if s < 0 else "pj") if a == 0 else ("bj" if s < 0 else "jb"), ".j" if s > 0 else "-", "jp", "-" if s > 0 else "j."], {"c": c}); if a > 0: m.caixa("concreto", o + Vector3(0, h - 0.1, 0.45), Vector3(w / 2 - 0.3, 0.12, 0.95), Color("#e8e2d4")); guarda(x, o + Vector3(0, h, 0.88), w / 2 - 0.3)
		m.caixa(x.d.par if x.d.par in PINTAVEL else "reboco", Vector3(s * w / 4 + s * 0.6, -0.4, -0.08), Vector3(w / 2 - 1.2, 0.95, 0.16), c.darkened(0.05)); portao(x, s * 0.6 - 0.55, 0.0, s * 0.6 + 0.55, 1.05, -0.08); planta(x, Vector3(s * w * 0.36, 0, -0.7), 0.75)
		var dx: float = s * w * 0.125; teto(x, Vector3(dx, 0, -0.55), 1.6, 0.9, 2.55, "", {"solta": 0.45})
	teto(x, Vector3(0, 0.15, -1.4), w, p, n * h, "duas", {"inc": 0.48}); var yc := 0.15 + n * h; for q in [[-0.9, -p / 2], [-p + 0.0 - 0.5 + 0.0, -p / 2]]: m.barra("cal", Vector3(0, yc - 0.1, -1.4 + (0.5 if q[0] == -0.9 else -p - 0.5)), Vector3(0, yc + p * 0.24 + 0.14, -1.4 + q[1]), 0.24, Color("#efe9dc"), 0.42)

static func bairro(x: Dictionary) -> void: # empena de frente, varandinha, jardim com mureta
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = x.w; var rec := 2.0; var p: float = x.p - rec; var h := 3.1; var s := -1.0 if x.esp else 1.0; var bang: bool = x.d.mod == "Bangalô"; var l := w * 0.46; var o := Vector3(0, 0.35, -rec); x.d.folhas = x.d.antiga; m.caixa("pedra", Vector3(0, -0.5, -rec - p / 2), Vector3(w + 0.1, 0.86, p + 0.1), Color.WHITE, "fdet")
	corpo(x, o + Vector3(0, 0, -1.6), w, p - 1.6, h, ["p." if x.esp else ".p", "jj", "jpj", "jj"]); corpo(x, o + Vector3(-s * (w - l) / 2, 0, 0), l, 1.6, h, ["J" if not x.d.antiga else "jj", ".", "-", "."]); teto(x, o + Vector3(0, 0, -1.6), w, p - 1.6, h, "quatro" if r.randf() < 0.6 else "duas", {"inc": 0.52}); teto(x, o + Vector3(-s * (w - l) / 2, 0, 0), l, 4.2, h, "frente", {"inc": 0.62})
	var vw := w - l; var vo := o + Vector3(s * l / 2, 0, -1.6); m.caixa("cantaria", vo + Vector3(0, -0.6, 1.0), Vector3(vw, 0.62, 2.0), Color(0.9, 0.86, 0.8), "fdec"); if bang: for q in [-1, 1]: m.torno("cal", vo + Vector3(q * (vw / 2 - 0.25), 0, 1.75), [Vector2(0.24, 0), Vector2(0.24, 0.3), Vector2(0.17, 0.4), Vector2(0.15, 2.3), Vector2(0.24, 2.45), Vector2(0.24, 2.6)], 8 if x.lg else 14, Color("#f1ece0"))
	else: for q in [-1, 1]: pilar(m, vo + Vector3(q * (vw / 2 - 0.2), 0, 1.75), 2.65, 0.2, "cal", Color("#f1ece0"))
	teto(x, vo + Vector3(0, 0, 2.15), vw + 0.3, 2.2, 2.6, "", {"solta": 0.75}); degraus(m, vo + Vector3(0, -0.35, 2.0), 1.4, 0.3)
	if not bang: m.caixa("cal", Vector3(-s * 0.9, -0.4, -0.1), Vector3(w - 1.8, 0.95, 0.16), x.c.darkened(0.06)); m.caixa("cantaria", Vector3(-s * 0.9, 0.55, -0.1), Vector3(w - 1.7, 0.07, 0.24), Color("#ddd6c8")); portao(x, s * (w / 2 - 0.95) - 0.75, 0.0, s * (w / 2 - 0.95) + 0.75, 1.1, -0.1)
	else: cerca(x, Vector3(-w / 2, 0, -0.1), Vector3(w / 2, 0, -0.1), 0.85, Color("#f1ece0"))
	for k in 4: planta(x, Vector3(-s * (w * 0.42 - k * 1.1), 0.0, -0.95), r.randf_range(0.55, 1.0), "folha_miuda")
	if r.randf() < 0.4 and x.d.antiga: chamine(x, Vector3(s * w * 0.3, 3.8, -rec - p * 0.6), 1.5)

static func chale(x: Dictionary) -> void: # telhado íngreme, sótão e lambrequim
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var alp: bool = x.d.mod == "Chalé alpino"; var w: float = minf(x.w, 8.2); var p: float = x.p - 1.8; var h := 2.5 if alp else 3.3; var inc := 1.55 if alp else 0.95; var o := Vector3(0, 0.45, -1.8); x.d.folhas = true; m.caixa("pedra", Vector3(0, -0.5, -1.8 - p / 2), Vector3(w + 0.1, 0.96, p + 0.1), Color.WHITE, "fdet"); corpo(x, o, w, p, h, [espelha(x, "jpj"), "jj", "jpj", "jj"]); teto(x, o, w, p, h, "frente", {"inc": inc}); var pico := h + w / 2 * inc
	m.pano("vidro_antigo", -0.55, o.y + h + 0.35, 0.55, o.y + h + 1.75, o.z + 0.03, Color(r.randf(), 0.6, 0.5)); for q in [-0.55, 0.0, 0.55]: m.caixa("pintada", o + Vector3(q, h + 0.3, 0.05), Vector3(0.08, 1.5, 0.07), Color("#f1ece0"))
	for q in [0.3, 1.0, 1.72]: m.caixa("pintada", o + Vector3(0, h + q, 0.05), Vector3(1.2, 0.08, 0.07), Color("#f1ece0"))
	var a := Vector2(w / 2 + 0.55, h - 0.55 * inc); var b := Vector2(0, pico); var cl := Color("#f4efe2") if not alp else Color(0.75, 0.58, 0.45)
	for s in [-1, 1]: # tábua de beiral e renda de madeira
		m.barra("pintada", o + Vector3(s * a.x, a.y - 0.05, 0.42), o + Vector3(0, b.y - 0.02, 0.42), 0.06, cl, 0.26); if not x.lg: var n := int(a.distance_to(b) / 0.26); for k in n: var q := a.lerp(b, (k + 0.5) / n); m.torno("pintada", o + Vector3(s * q.x, q.y - 0.38, 0.42), [Vector2(0.0, 0), Vector2(0.06, 0.06), Vector2(0.09, 0.22)], 4, cl)
	if alp: m.caixa("madeira", o + Vector3(0, h - 0.02, 0.6), Vector3(w * 0.8, 0.12, 1.2), Color(1.1, 1.0, 0.9)); guarda(x, o + Vector3(0, h + 0.1, 1.15), w * 0.8, 0.9, Color("#6a4a34")); chamine(x, Vector3(w * 0.3, h + 1.6, -1.8 - p * 0.6), 2.6)
	varanda(x, Vector3(0, 0.35, -1.8), w * 0.96, 1.6, 2.5, 4, {"mat": "tabua", "guarda": true, "sobe": 0.35, "abre": 1}) if not alp else null; degraus(m, Vector3(0, 0, -0.2 if not alp else -1.8), 1.3, 0.35); for s in [-1, 1]: planta(x, Vector3(s * w * 0.44, 0, 0.2), 0.8)

static func condominio(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = x.w; var p: float = x.p - 1.6; var h := 3.0; var s := -1.0 if x.esp else 1.0; x.d.antiga = false; var o := Vector3(0, 0.12, -1.6); var gw := 3.6; corpo(x, o, w, p, h, [espelha(x, "Vpg"), "j.J", "VV", "j.m"]); corpo(x, o + Vector3(-s * gw * 0.36, h, 0.7), w - gw * 0.72, p * 0.86, h, ["bJ", "J", "JJ", "j"], {"par": "revestimento" if r.randf() < 0.5 else x.d.par, "c": cor(r, Comum.TINTAS)})
	m.caixa("concreto", o + Vector3(-s * gw * 0.36, h - 0.12, 0.45 - p / 2 + 0.6), Vector3(w - gw * 0.72 + 0.1, 0.16, p), Color("#ece8de")); teto(x, o + Vector3(-s * gw * 0.36, h, 0.7), w - gw * 0.72, p * 0.86, h, "quatro" if x.d.cob == "telha" else "laje", {"inc": 0.38, "plat": 0.6}); teto(x, o + Vector3(s * (w - gw * 0.72) / 2, 0, 0), gw * 0.72, p, h, "laje", {"plat": 0.4}); m.caixa("guarda", o + Vector3(-s * w * 0.2, h + 0.05, 1.45), Vector3(w * 0.46, 0.95, 0.03), Color.WHITE, "ft"); m.caixa("concreto", o + Vector3(-s * w * 0.2, h - 0.08, 1.1), Vector3(w * 0.48, 0.14, 0.9), Color("#ece8de")); m.caixa("madeira", o + Vector3(0, 0, 0.05), Vector3(0.9, h * 2.0, 0.14), Color(1.3, 1.15, 1.0))
	m.caixa("grama", Vector3(-s * w * 0.2, -0.3, -0.8), Vector3(w * 0.6, 0.38, 1.6), Color.WHITE, "c"); m.caixa("granilite", Vector3(s * w * 0.32, -0.3, -0.8), Vector3(gw, 0.4, 1.7), Color(0.9, 0.9, 0.88), "fc"); for k in 4: planta(x, Vector3(-s * (w * 0.44 - k * 1.2), 0.05, -0.9), r.randf_range(0.5, 1.1)); if x.d.mod == "Casa de veraneio": varal(x, Vector3(-w * 0.45, 1.7, -x.p - 0.2), Vector3(0, 1.7, -x.p - 0.2))

# ---------------------------------------------------------------- modernas
static func borboleta(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = x.w; var p: float = x.p - 1.6; var h := 2.6; var o := Vector3(0, 0.3, -1.4); var c: Color = x.c; x.d.antiga = false; corpo(x, o, w, p, h, [espelha(x, "Vpc"), "J.", "VJ", ".J"]); m.caixa("pedra_cinza", o + Vector3(-w * 0.12, -0.6, 0.15), Vector3(0.5, h + 1.5, 1.6))
	var e := 0.75; var b := 0.7 # duas águas que caem para o meio
	for s in [-1, 1]:
		var A := o + Vector3(s * (w / 2 + b), h + 1.5, b); var B := o + Vector3(0, h + 0.35, b); var C := o + Vector3(0, h + 0.35, -p - b); var D := o + Vector3(s * (w / 2 + b), h + 1.5, -p - b); var u := Vector3(0, 0.2, 0); var q := [B, A, D, C] if s > 0 else [A, B, C, D]; m.quad("concreto", q[0] + u, q[1] + u, q[2] + u, q[3] + u, Color("#ece8de")); m.quad("madeira", q[1], q[0], q[3], q[2], Color(1.2, 1.05, 0.9)); m.quad("cal", q[0], q[1], q[1] + u, q[0] + u, Color("#f4f0e6")); m.quad("cal", q[2], q[3], q[3] + u, q[2] + u, Color("#f4f0e6")); m.quad("cal", (A if s > 0 else D), (D if s > 0 else A), (D if s > 0 else A) + u, (A if s > 0 else D) + u, Color("#f4f0e6"))
		for z in [0.0, -p]:
			var g := [o + Vector3(0, h, z), o + Vector3(s * w / 2, h, z), o + Vector3(s * w / 2, h + 1.28, z), o + Vector3(0, h + 0.35, z)]; if (s > 0) != (z == 0.0): g = [g[1], g[0], g[3], g[2]]
			m.quad("vidro" if z == 0.0 else x.d.par, g[0], g[1], g[2], g[3], Color(r.randf(), 0.5, 0.5) if z == 0.0 else c)
		var g2 := [o + Vector3(s * w / 2, h, 0), o + Vector3(s * w / 2, h, -p), o + Vector3(s * w / 2, h + 1.28, -p), o + Vector3(s * w / 2, h + 1.28, 0)]; if s < 0: g2 = [g2[1], g2[0], g2[3], g2[2]]
		m.quad(x.d.par, g2[0], g2[1], g2[2], g2[3], c); for z in [0.55]: m.barra("ferro", Vector3(s * (w / 2 + 0.3) - s * e, 0, o.z + z), Vector3(s * (w / 2 + 0.3), h + 1.6, o.z + z), 0.09, FERRO)
	m.caixa("granilite", Vector3(0, -0.4, -0.5), Vector3(w, 0.68, 2.0), Color(0.92, 0.91, 0.88), "fdec"); for k in 3: planta(x, Vector3(w * 0.42 - k * 0.9, 0.2, 0.0), 0.8)

static func conteiner(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var c := cor(r, ["#c96f4a", "#3f6f8f", "#e0e2e0", "#4a5a52", "#d9a83f"]); x.d.antiga = false; x.d.escuro = true; var w: float = minf(x.w, 11.4); var s := -1.0 if x.esp else 1.0; corpo(x, Vector3(0, 0.35, -2.6), w, 2.5, 2.6, [espelha(x, "VpV"), "V", "f.f", "."], {"par": "zinco", "tinge": true, "c": c, "tampa": true}); corpo(x, Vector3(-s * w * 0.14, 2.95, -0.4), 2.5 * 1.05, 8.0, 2.6, ["V", "J.f", "V", ".J"], {"par": "zinco", "tinge": true, "c": c.lerp(Color.WHITE, 0.25), "tampa": true}); m.caixa("zinco", Vector3(-s * w * 0.14, 2.85, -4.4), Vector3(2.62, 0.1, 8.0), Color("#8a8f90"), "b")
	for z in [-0.6]: for q in [-1, 1]: pilar(m, Vector3(-s * w * 0.14 + q * 1.2, 0, z), 2.95, 0.14, "ferro", FERRO)
	m.caixa("madeira", Vector3(s * w * 0.12, -0.4, -1.4), Vector3(w * 0.7, 0.72, 2.5), Color(1.2, 1.1, 1.0), "fdec"); m.quad("grama" if x.d.cob == "grama" else "madeira", Vector3(s * w * 0.32 - w * 0.17, 2.98, -2.7), Vector3(s * w * 0.32 + w * 0.17, 2.98, -2.7), Vector3(s * w * 0.32 + w * 0.17, 2.98, -5.0), Vector3(s * w * 0.32 - w * 0.17, 2.98, -5.0), Color.WHITE); guarda(x, Vector3(s * w * 0.32, 2.95, -2.65), w * 0.34); for k in 3: planta(x, Vector3(s * (w * 0.42 - k), 0, 0.3), 0.8)

static func moderna(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var mod: String = x.d.mod; var w: float = x.w; var p: float = x.p - 1.6; var h := 3.0; var s := -1.0 if x.esp else 1.0; var o := Vector3(0, 0.2, -1.4); x.d.antiga = false; x.d.escuro = true; var telha: String = x.d.cob; var fr: String = {"Casa de cobogó": "ccp", "Casa de vidro": "VVV", "Fazenda de vidro e madeira": "VpV", "Casa ecológica": "JpV", "Mansão modernista": "Vp.", "Casa de concreto aparente": ".pV"}[mod]; var dois: bool = x.n > 1 or mod in ["Mansão modernista", "Casa de concreto aparente"]
	m.caixa("granilite", Vector3(0, -0.5, -0.4 - p / 2), Vector3(w + 0.3, 0.7, p + 2.2), Color(0.9, 0.89, 0.86), "fdec"); corpo(x, o, w * 0.94, p, h, [espelha(x, fr), "J.", "VV", ".J"]); var H := o.y + h; var lw := w + 0.4
	if dois: corpo(x, Vector3(-s * w * 0.13, H + 0.3, 0.0), w * 0.74, p * 0.8, 2.8, [espelha(x, "Vf" if mod != "Casa de cobogó" else "cJ"), "f", "V", "f"], {"par": "concreto" if mod == "Casa de concreto aparente" else x.d.par}); m.caixa("concreto", Vector3(-s * w * 0.13, H + 3.1, -p * 0.4), Vector3(w * 0.74 + 0.7, 0.28, p * 0.8 + 0.8), Color("#ece8de")); for q in [-1, 1]: pilar(m, Vector3(-s * w * 0.13 + q * w * 0.32, 0.2, -0.3), h, 0.2, "concreto", Color("#e4e0d6"))
	if telha == "telha" and not dois: teto(x, o, w * 0.94, p, h, "duas", {"inc": 0.34})
	elif telha == "metal" and not dois: teto(x, o, w * 0.94, p, h, "duas", {"inc": 0.28, "cob": "metal", "corcob": Color("#6f777a")})
	else: m.caixa("concreto", Vector3(0, H, -1.4 - p / 2 + 0.4), Vector3(lw, 0.3, p + 1.5), Color("#ece8de")); m.quad("grama" if telha == "grama" else "concreto", Vector3(-lw / 2 + 0.2, H + 0.32, 0.0), Vector3(lw / 2 - 0.2, H + 0.32, 0.0), Vector3(lw / 2 - 0.2, H + 0.32, -p - 1.5), Vector3(-lw / 2 + 0.2, H + 0.32, -p - 1.5), Color.WHITE)
	if mod == "Casa ecológica": for i in 4: m.quad("vidro_alto", Vector3(-w * 0.36 + i * 1.5, H + 0.6, -2.6), Vector3(-w * 0.36 + i * 1.5 + 1.35, H + 0.6, -2.6), Vector3(-w * 0.36 + i * 1.5 + 1.35, H + 1.3, -3.9), Vector3(-w * 0.36 + i * 1.5, H + 1.3, -3.9), Color(0.1, 0, 0)); caixa_dagua(m, Vector3(s * w * 0.5, 0.2, -p * 0.7), x.lg, Color("#4a6a52"))
	if mod == "Mansão modernista": m.caixa("vidro_alto", Vector3(s * w * 0.3, 0.215, -0.5), Vector3(w * 0.34, 0.01, 1.7), Color(0.4, 0.2, 0.2), "c"); m.caixa("travertino", Vector3(s * w * 0.06, 0.2, -0.4), Vector3(0.3, h, 2.0))
	if mod == "Fazenda de vidro e madeira": for k in 4: pilar(m, Vector3(lerpf(-w / 2 + 0.2, w / 2 - 0.2, k / 3.0), 0.2, 0.0), h - 0.1, 0.22, "madeira", Color(1.2, 1.05, 0.9)); teto(x, Vector3(0, 0, 0.4), w + 0.3, 1.9, h + 0.05, "", {"solta": 0.3, "cob": "metal", "corcob": Color("#6f777a")}) if k == 0 else null
	for k in 5: planta(x, Vector3(-s * (w * 0.46 - k * 0.9), 0.1, 0.55), r.randf_range(0.5, 1.0))

# ---------------------------------------------------------------- lojas
static func loja(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var mod: String = x.d.mod; var w: float = x.w; var p: float = x.p; var h := 3.8; var n: int = x.n; var velha: bool = x.d.antiga; var cl := cor(r, Comum.FORTES + ["#2f5f4a", "#7a2f2a", "#24445f"]); x.d.aco = cor(r, ["#a9b0b3", "#8d9a9f", "#b8b0a0", "#6f8894"]); x.d.ar = not velha; var fr: String
	match mod:
		"Botequim": fr = "PPP"
		"Armazém de bairro", "Mercado da esquina com moradia": fr = "PPPp" if velha else "AAp"
		"Mercadinho": fr = "AAA" if w > 9 else "AA"
		"Loja de rua com porta de aço": fr = ["AaA", "aAA", "AAa"][r.randi() % 3]
		"Padaria", "Botica e farmácia": fr = "vPv" if velha else "vAv"
		"Lanchonete de esquina", "Café com mesas na calçada": fr = "Avv" if not velha else "PvP"
		"Joalheria", "Butique": fr = "vpv"
		"Galeria comercial": fr = "vAAv"
		"Loja conceito": fr = "Vp"
		_: fr = "vAv" if not velha else "PPP"
	if velha: h = 4.1; x.d.arco = 0.0
	corpo(x, Vector3.ZERO, w, p, h, [espelha(x, fr), ".", "p.j", "."]); var y := h
	for a in range(1, n):
		corpo(x, Vector3(0, y, 0), w, p, 3.1, ["jjjj" if velha else ["JJJ", "bJb", "JJJJ"][r.randi() % 3], ".", "jJj", "."])
		if not velha: m.caixa("concreto", Vector3(0, y - 0.12, 0.05), Vector3(w, 0.24, 0.16), Color("#ddd8cc"), "fdcb")
		y += 3.1
	if velha:
		for q in [h - 0.06, y - 0.06]: m.caixa("cal", Vector3(0, q - 0.12, 0.1), Vector3(w + 0.08, 0.2, 0.3), Color(x.d.mold, 0.9), "fdecb")
		if x.d.cob == "telha" and r.randf() < 0.5: teto(x, Vector3.ZERO, w, p, y, "duas", {"inc": 0.45})
		else: # platibanda com frontão e data
			m.caixa(x.d.par if x.d.par in PINTAVEL else "reboco", Vector3(0, y, -0.12), Vector3(w, 1.15, 0.24), x.c, "fdetc"); var fw := w * 0.4; m.caixa(x.d.par if x.d.par in PINTAVEL else "reboco", Vector3(0, y + 1.15, -0.12), Vector3(fw, 0.6, 0.24), x.c, "fdetc"); m.caixa("cal", Vector3(0, y + 1.75, -0.12), Vector3(fw + 0.2, 0.12, 0.36), Color(x.d.mold, 0.9)); m.caixa("cal", Vector3(0, y + 1.1, -0.1), Vector3(w + 0.06, 0.12, 0.34), Color(x.d.mold, 0.9)); teto(x, Vector3(0, 0, -0.3), w, p - 0.3, y, "duas", {"inc": 0.28})
			for k in 5: m.torno("cal", Vector3(lerpf(-w / 2 + 0.2, w / 2 - 0.2, k / 4.0), y + 1.2 + (0.65 if k == 2 else 0.0), -0.1), [Vector2(0.09, 0), Vector2(0.07, 0.12), Vector2(0.17, 0.3), Vector2(0.1, 0.5), Vector2(0, 0.62)], 8, Color(x.d.mold, 0.9)) if not x.lg else null
	else: teto(x, Vector3.ZERO, w, p, y, "laje" if x.d.cob != "telha" else "duas", {"plat": r.randf_range(0.7, 1.3), "inc": 0.4}); m.caixa("aluminio", Vector3(w * 0.25, y + 0.12, -p * 0.7), Vector3(1.1, 0.9, 1.1), Color("#d5d8d6")); caixa_dagua(m, Vector3(-w * 0.3, y + 0.1, -p * 0.75), x.lg)
	if x.d.get("rm", "") != "": cl = Color(Ramo.COR.get(x.d.rm, "#5a4a3a")).lightened(0.08)
	# letreiro, toldo e o que cada ramo põe na calçada
	if mod in ["Loja conceito", "Joalheria", "Butique"]: placa(x, Vector3(0, h - 0.62, 0.1), w * 0.4, 0.42, Color("#1f2326")); m.caixa(x.d.par if x.d.par in PINTAVEL else "reboco", Vector3(0, h - 0.95, 0.35), Vector3(w * 0.94, 0.1, 0.8), x.c)
	else: placa(x, Vector3(0, h - 0.68, 0.07), w * (0.62 if velha else 0.94), 0.5 if velha else 0.62, cl)
	if mod in ["Padaria", "Botequim", "Mercadinho", "Café com mesas na calçada", "Armazém de bairro", "Lanchonete de esquina"] and x.d.get("rm", "") == "" and r.randf() < 0.75: Predio.toldo(m, 0, w * 0.9, h - 1.0, cl)
	if x.d.get("rm", "") in Ramo.TOLDO and r.randf() < 0.75: Predio.toldo(m, 0, w * 0.9, h - 1.0, cl)
	if x.d.get("rm", "") != "": return # a mercadoria da calçada vem do ramo (ramo.gd)
	match mod:
		"Botequim", "Lanchonete de esquina", "Café com mesas na calçada", "Padaria": for k in 3: mesa(x, Vector3(-w * 0.32 + k * w * 0.32, 0, 1.05), cor(r, ["#e9e4d6", "#c8574a", "#e2c04a", "#7a5a3c"]), false)
		"Mercadinho", "Armazém de bairro", "Mercado da esquina com moradia":
			if not x.lg: for k in 4: var q := Vector3(-w * 0.4 + k * 1.05, 0, 0.6); Ruas.caixote(m, q); for j in 7: m.torno("cal", q + Vector3(r.randf_range(-0.22, 0.22), 0.45, r.randf_range(-0.16, 0.16)), [Vector2(0, 0), Vector2(0.08, 0.05), Vector2(0.08, 0.11), Vector2(0, 0.16)], 6, Color(["#d9822f", "#c23b2e", "#7da23a", "#e2c04a"][k]))
		"Botica e farmácia": m.caixa("pintada", Vector3(w * 0.42, h - 0.2, 0.5), Vector3(0.16, 0.66, 0.2), Color("#2f8a55")); m.caixa("pintada", Vector3(w * 0.42, h + 0.05, 0.5), Vector3(0.16, 0.2, 0.62), Color("#2f8a55"))

static func caixote(x: Dictionary) -> void: # supermercado e concessionária
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = x.w; var p: float = x.p - 1.2; var h := 5.2; var conc: bool = x.d.mod == "Concessionária"; var cl := cor(r, ["#c23b2e", "#2f7a4a", "#2a5a96", "#e08a2a"]); x.d.antiga = false; x.d.escuro = true; corpo(x, Vector3(0, 0, -1.2), w, p, h, ["V" if conc else "vAAv", "V." if conc else ".", "a.", ".V" if conc else "."], {"par": "metal" if x.d.par == "vidro_alto" else x.d.par}); teto(x, Vector3(0, 0, -1.2), w, p, h, "laje", {"plat": 0.9}); m.caixa("metal", Vector3(0, h - (0.4 if conc else 1.5), -0.6), Vector3(w + 0.1, 0.9 if conc else 1.4, 1.3), cl); placa(x, Vector3(0, h - (0.3 if conc else 1.15), 0.08), w * 0.55, 0.7, cl)
	for k in 2: m.caixa("aluminio", Vector3(-w * 0.2 + k * w * 0.4, h + 0.12, -p * 0.6), Vector3(1.5, 1.0, 1.5), Color("#d5d8d6"))
	if conc and not x.lg: for k in 3: var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, PI / 2 + 0.35), Vector3(-w * 0.32 + k * w * 0.32, 0.0, 0.9)); Ruas.carro(m, k + 1, cor(r, ["#d9dcdd", "#2b2f33", "#a33a30", "#3d5a78"])); m.T = t0
	elif not x.lg: for k in 5: var q := Vector3(w * 0.3 + k * 0.28, 0.35, -0.2); m.caixa("aluminio", q, Vector3(0.05, 0.5, 0.75), Color("#b9bec0"))

static func posto(x: Dictionary) -> void:
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var w: float = x.w; var cl := cor(r, ["#c23b2e", "#2f7a4a", "#2a5a96", "#e0a02a"]); x.d.antiga = false; m.caixa("concreto", Vector3(0, -0.5, -x.p / 2), Vector3(w, 0.56, x.p), Color(0.86, 0.86, 0.84), "fdec"); corpo(x, Vector3(0, 0, -x.p + 3.4), w * 0.86, 3.2, 3.2, ["vpv", ".", ".", "."]); teto(x, Vector3(0, 0, -x.p + 3.4), w * 0.86, 3.2, 3.2, "laje", {"plat": 0.5}); placa(x, Vector3(0, 2.75, -x.p + 3.5), w * 0.5, 0.45, cl)
	for s in [-1, 1]: # cobertura e bombas
		pilar(m, Vector3(s * w * 0.26, 0, -3.0), 4.6, 0.34, "cal", Color("#ece8de")); m.caixa("cantaria", Vector3(s * w * 0.26, 0.05, -3.0), Vector3(1.0, 0.16, 3.0), Color("#ddd8cc")); for z in [-2.1, -3.9]: m.caixa("pintada", Vector3(s * w * 0.26, 0.2, z), Vector3(0.5, 1.55, 0.6), cl); m.caixa("vidro", Vector3(s * w * 0.26, 1.15, z), Vector3(0.52, 0.4, 0.42), Color(0.2, 0.5, 0.5), "de")
	m.caixa("metal", Vector3(0, 4.6, -3.0), Vector3(w * 0.96, 0.18, 5.4), Color("#dfe2e0")); for q in [[Vector3(0, 4.55, -0.28), Vector3(w * 0.98, 0.75, 0.08)], [Vector3(0, 4.55, -5.72), Vector3(w * 0.98, 0.75, 0.08)], [Vector3(-w * 0.49, 4.55, -3.0), Vector3(0.08, 0.75, 5.5)], [Vector3(w * 0.49, 4.55, -3.0), Vector3(0.08, 0.75, 5.5)]]: m.caixa("pintada", q[0], q[1], cl)
	pilar(m, Vector3(w * 0.47, 0, 0.0), 6.2, 0.18, "ferro", FERRO); m.caixa("pintada", Vector3(w * 0.47, 5.2, 0.0), Vector3(1.5, 1.7, 0.2), cl)

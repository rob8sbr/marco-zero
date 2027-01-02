class_name Ramo
## De que vive cada loja: objeto pendurado na fachada (caneca, tesoura, bota...) e mercadoria na calçada.
## Loja com a frente em z = 0, largura w. O ramo vem das regras (`rm`, em regras/ramo.js).
const COR := {"bar": "#7a3a22", "comida": "#8a5a24", "armarinho": "#8a2f55", "ferragens": "#2f4a5a", "acougue": "#9a2b24", "barbeiro": "#24507a", "quitanda": "#3f7a35", "louca": "#2f62a0", "livros": "#3a3f6a", "calcados": "#5a3a26", "relojoeiro": "#23302e", "moveis": "#6a4426", "flores": "#a8467a", "brinquedos": "#c8642a", "eletro": "#26566a", "roupas": "#5f3f78", "padaria": "#b0762a", "doces": "#c2607a", "botica": "#2f7a52", "joias": "#22242c", "cafe": "#4f3322", "lanche": "#c23b2e"}
const TOLDO := ["quitanda", "flores", "padaria", "doces", "cafe", "acougue", "bar", "comida", "livros", "lanche", "armarinho"]
const FERRO := Color("#2b2e30")
const MAD := Color(1.25, 1.0, 0.76)
static func _c(r: RandomNumberGenerator, l: Array) -> Color: return Color(l[r.randi() % l.size()])
static func _em(m: Malha, T: Transform3D, x: float, z: float, g := 0.0, y := 0.0) -> void: m.T = T * Transform3D(Basis(Vector3.UP, g), Vector3(x, y, z))
static func _deita(m: Malha, x: float, y: float, z: float) -> void: m.T = m.T * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(x, y, z)) # eixo do torno passa a olhar para a rua

static func poe(m: Malha, k: String, w: float, ano: int, r: RandomNumberGenerator, lg: bool, tabua: bool) -> void:
	var T := m.T; var s := 1.0 if r.randf() < 0.5 else -1.0; var c := Color(COR.get(k, "#5a4a3a"))
	if tabua: # letreiro pintado sobre as portas; nas lojas novas ele já existe
		m.caixa("pintada", Vector3(0, 3.18, 0.08), Vector3(w * 0.56, 0.5, 0.1), c); if not lg: _letras(m, r, w * 0.5, 3.3, 0.14)
	if tabua and ano >= 1870 and k in TOLDO and r.randf() < 0.7: Predio.toldo(m, 0, w * 0.72, 3.05, c)
	var X := s * (w / 2 - 0.3); var y := 3.05; m.barra("ferro", Vector3(X, y + 0.62, 0.0), Vector3(X, y + 0.62, 1.15), 0.06, FERRO); if not lg: m.barra("ferro", Vector3(X, y + 0.15, 0.03), Vector3(X, y + 0.6, 0.7), 0.04, FERRO); m.barra("ferro", Vector3(X, y + 0.4, 0.78), Vector3(X, y + 0.62, 0.78), 0.03, FERRO)
	m.T = T * Transform3D(Basis(Vector3.UP, 0.55 * s), Vector3(X, y - 0.08, 0.82)).scaled_local(Vector3.ONE * 1.25); simbolo(m, k, c, ano, lg); m.T = T
	_mostra(m, T, k, w, ano, r, lg, s); m.T = T
static func _letras(m: Malha, r: RandomNumberGenerator, w: float, y: float, z: float) -> void:
	var px := -w * 0.42; while px < w * 0.38: var l := r.randf_range(0.10, 0.22); m.caixa("cal", Vector3(px + l / 2, y, z), Vector3(l, 0.24, 0.03), Color("#f5ead0"), "fdec"); px += l + 0.07

## Objeto de uns 80 cm, centrado na origem, para se ler de longe
static func simbolo(m: Malha, k: String, c: Color, ano: int, lg: bool) -> void:
	var n := 7 if lg else 14; var T := m.T; var ouro := Color("#d9b04a")
	match k:
		"bar": m.torno("pintada", Vector3(0, -0.42, 0), [Vector2(0.25, 0), Vector2(0.27, 0.62)], n, Color("#c98a2c")); m.torno("cal", Vector3(0, 0.16, 0), [Vector2(0.3, 0), Vector2(0.33, 0.1), Vector2(0.22, 0.24), Vector2(0, 0.28)], n, Color("#fbf6e6")); m.barra("pintada", Vector3(0.28, -0.25, 0), Vector3(0.46, -0.2, 0), 0.07, Color("#c98a2c")); m.barra("pintada", Vector3(0.46, -0.23, 0), Vector3(0.46, 0.08, 0), 0.07, Color("#c98a2c")); m.barra("pintada", Vector3(0.46, 0.05, 0), Vector3(0.28, 0.08, 0), 0.07, Color("#c98a2c"))
		"comida":
			m.barra("ferro", Vector3(0, -0.4, 0), Vector3(0, 0.4, 0), 0.07, ouro); m.barra("ferro", Vector3(-0.48, 0.3, 0), Vector3(0.48, 0.3, 0), 0.06, ouro)
			for q in [-0.45, 0.45]: m.torno("ferro", Vector3(q, -0.12, 0), [Vector2(0, 0), Vector2(0.2, 0.05), Vector2(0.23, 0.1)], n, ouro); m.barra("ferro", Vector3(q, -0.05, 0), Vector3(q, 0.3, 0), 0.025, ouro)
		"armarinho": m.torno("pintada", Vector3(0, -0.42, 0), [Vector2(0.3, 0), Vector2(0.3, 0.1), Vector2(0.18, 0.14)], n, Color("#e0c08a")); m.torno("pintada", Vector3(0, -0.28, 0), [Vector2(0.27, 0), Vector2(0.27, 0.56)], n, c); m.torno("pintada", Vector3(0, 0.28, 0), [Vector2(0.18, 0), Vector2(0.3, 0.04), Vector2(0.3, 0.14), Vector2(0, 0.14)], n, Color("#e0c08a"))
		"ferragens": m.barra("ferro", Vector3(-0.1, -0.42, 0), Vector3(-0.1, 0.1, 0), 0.1, ouro); for a in 8: var u := a * PI / 4; m.barra("ferro", Vector3(-0.1 + cos(u) * 0.2, 0.26 + sin(u) * 0.2, 0), Vector3(-0.1 + cos(u + PI / 4) * 0.2, 0.26 + sin(u + PI / 4) * 0.2, 0), 0.09, ouro)
		"acougue": m.caixa("pintada", Vector3(0, -0.36, 0), Vector3(0.34, 0.6, 0.22), Color("#8a4a2c")); m.caixa("pintada", Vector3(0, -0.42, 0.03), Vector3(0.3, 0.22, 0.26), Color("#e0c4a8")); for q in [-1, 1]: m.barra("cal", Vector3(q * 0.15, 0.2, 0), Vector3(q * 0.42, 0.26, 0), 0.08, Color("#f0e8d0")); m.barra("cal", Vector3(q * 0.42, 0.24, 0), Vector3(q * 0.46, 0.48, 0), 0.06, Color("#f0e8d0"))
		"barbeiro": for i in 6: m.torno("pintada", Vector3(0, -0.45 + i * 0.14, 0), [Vector2(0.14, 0), Vector2(0.14, 0.14)], n, [Color("#c22f28"), Color("#f7f4ea"), Color("#2a58a0")][i % 3])
		"quitanda": m.torno("pintada", Vector3(0, -0.4, 0), [Vector2(0, 0.02), Vector2(0.24, 0), Vector2(0.38, 0.3), Vector2(0.3, 0.58), Vector2(0, 0.52)], n, Color("#c8342a")); m.barra("tabua", Vector3(0, 0.1, 0), Vector3(0.05, 0.34, 0), 0.05, MAD); m.quad("pintada", Vector3(0.05, 0.22, 0.02), Vector3(0.3, 0.2, 0.02), Vector3(0.36, 0.36, 0.02), Vector3(0.14, 0.36, 0.02), Color("#3f8a35"))
		"louca": m.torno("cal", Vector3(0, -0.42, 0), [Vector2(0.14, 0), Vector2(0.3, 0.24), Vector2(0.28, 0.42), Vector2(0.11, 0.6), Vector2(0.17, 0.76), Vector2(0, 0.74)], n, Color("#f4f3ec")); m.torno("pintada", Vector3(0, -0.14, 0), [Vector2(0.31, 0), Vector2(0.315, 0.06), Vector2(0.3, 0.12)], n, Color("#2f62a0"))
		"livros": for q in [-1, 1]: m.T = T * Transform3D(Basis(Vector3.UP, q * 0.5), Vector3(q * 0.2, 0, 0)); m.caixa("pintada", Vector3(0, -0.34, -0.05), Vector3(0.46, 0.68, 0.05), c); m.caixa("cal", Vector3(0, -0.3, 0), Vector3(0.42, 0.6, 0.08), Color("#f6f0dc"))
		"calcados": m.caixa("pintada", Vector3(-0.1, -0.25, 0), Vector3(0.26, 0.65, 0.2), Color("#6a3a20")); m.caixa("pintada", Vector3(0.06, -0.25, 0), Vector3(0.58, 0.22, 0.2), Color("#6a3a20")); m.caixa("pintada", Vector3(0.05, -0.34, 0), Vector3(0.6, 0.09, 0.22), FERRO)
		"relojoeiro":
			_deita(m, 0, 0, 0.0); m.torno("pintada", Vector3(0, -0.1, 0), [Vector2(0, 0), Vector2(0.42, 0), Vector2(0.42, 0.2), Vector2(0, 0.2)], 10 if lg else 20, Color("#3a2f26")); m.torno("cal", Vector3(0, -0.12, 0), [Vector2(0, 0), Vector2(0.35, 0), Vector2(0.35, 0.24), Vector2(0, 0.24)], 10 if lg else 20, Color("#fbf7ea")); m.T = T
			for z in [-0.14, 0.14]: m.caixa("ferro", Vector3(0, 0, z), Vector3(0.04, 0.27, 0.02), FERRO); m.caixa("ferro", Vector3(0.1, -0.02, z), Vector3(0.2, 0.04, 0.02), FERRO)
		"moveis": m.caixa("tabua", Vector3(0, -0.1, 0), Vector3(0.5, 0.08, 0.46), MAD); m.caixa("tabua", Vector3(0, -0.02, -0.2), Vector3(0.5, 0.5, 0.06), MAD); for q in [-0.21, 0.21]: for z in [-0.19, 0.19]: m.caixa("tabua", Vector3(q, -0.45, z), Vector3(0.07, 0.36, 0.07), MAD)
		"flores": m.torno("pintada", Vector3(0, -0.1, 0.05), [Vector2(0, 0), Vector2(0.14, 0.06), Vector2(0.14, 0.2), Vector2(0, 0.26)], n, Color("#e8c23a")); for a in 6: var u := a * PI / 3; m.torno("pintada", Vector3(cos(u) * 0.27, -0.1 + sin(u) * 0.27, 0), [Vector2(0, 0), Vector2(0.15, 0.08), Vector2(0.15, 0.18), Vector2(0, 0.26)], 6 if lg else 9, Color("#e05a90"))
		"brinquedos": for i in 4: m.torno("pintada", Vector3(0, -0.4 + i * 0.2, 0), [[Vector2(0, 0), Vector2(0.3, 0.2)], [Vector2(0.3, 0), Vector2(0.4, 0.2)], [Vector2(0.4, 0), Vector2(0.3, 0.2)], [Vector2(0.3, 0), Vector2(0, 0.2)]][i], n, [Color("#d8352a"), Color("#f0c030"), Color("#2f72b8"), Color("#4a9a40")][i])
		"eletro": m.caixa("pintada" if ano >= 1960 else "tabua", Vector3(0, -0.3, 0), Vector3(0.8, 0.58, 0.3), Color("#3a3d42") if ano >= 1960 else MAD); m.caixa("vidro_carro" if ano >= 1960 else "cal", Vector3(-0.08, -0.22, 0.05), Vector3(0.52, 0.42, 0.24), Color("#8ab4c8") if ano >= 1960 else Color("#d9c89a")); for q in [-0.1, 0.1]: m.barra("ferro", Vector3(q * 0.4, 0.28, 0), Vector3(q * 2.6, 0.55, 0), 0.03, FERRO)
		"roupas": m.caixa("pintada", Vector3(0, -0.42, 0), Vector3(0.42, 0.7, 0.14), c.lightened(0.25)); for q in [-1, 1]: m.barra("pintada", Vector3(q * 0.16, 0.2, 0), Vector3(q * 0.44, -0.08, 0), 0.17, c.lightened(0.25), 0.13)
		"padaria": m.T = T * Transform3D(Basis(Vector3.BACK, PI / 2 - 0.3), Vector3(0, 0, 0)); m.torno("pintada", Vector3(0, -0.5, 0), [Vector2(0, 0), Vector2(0.15, 0.12), Vector2(0.21, 0.5), Vector2(0.15, 0.88), Vector2(0, 1.0)], n, Color("#c98a3c")); m.T = T; if not lg: for i in 3: m.barra("cal", Vector3(-0.28 + i * 0.24, -0.14 + i * 0.07, 0.19), Vector3(-0.2 + i * 0.24, 0.07 + i * 0.07, 0.17), 0.05, Color("#f0d8a0"))
		"doces": m.torno("pintada", Vector3(0, -0.42, 0), [Vector2(0.18, 0), Vector2(0.3, 0.36)], n, Color("#8a5230")); m.torno("cal", Vector3(0, -0.08, 0), [Vector2(0.34, 0), Vector2(0.36, 0.14), Vector2(0.2, 0.32), Vector2(0.08, 0.46), Vector2(0, 0.48)], n, Color("#f6b8c8")); m.torno("pintada", Vector3(0, 0.38, 0), [Vector2(0, 0), Vector2(0.08, 0.07), Vector2(0, 0.15)], 7, Color("#c8202a"))
		"botica":
			if ano >= 1900: m.caixa("pintada", Vector3(0, -0.4, 0), Vector3(0.24, 0.8, 0.16), Color("#1f9a58")); m.caixa("pintada", Vector3(0, -0.12, 0), Vector3(0.8, 0.24, 0.16), Color("#1f9a58"))
			else: m.torno("ferro", Vector3(0, -0.42, 0), [Vector2(0.24, 0), Vector2(0.14, 0.1), Vector2(0.24, 0.2), Vector2(0.34, 0.58), Vector2(0.28, 0.56), Vector2(0, 0.3)], n, ouro); m.barra("ferro", Vector3(0, 0, 0), Vector3(0.3, 0.46, 0), 0.08, ouro)
		"joias": m.torno("vidro_carro", Vector3(0, -0.42, 0), [Vector2(0, 0), Vector2(0.4, 0.44), Vector2(0.26, 0.66), Vector2(0, 0.66)], 8, Color("#7fd0e8"))
		"cafe": m.torno("cal", Vector3(0, -0.3, 0), [Vector2(0.16, 0), Vector2(0.3, 0.16), Vector2(0.32, 0.46), Vector2(0.28, 0.44), Vector2(0, 0.4)], n, Color("#f6f2e6")); m.torno("cal", Vector3(0, -0.38, 0), [Vector2(0, 0), Vector2(0.44, 0.05), Vector2(0.44, 0.09), Vector2(0, 0.08)], n, Color("#f6f2e6")); m.torno("pintada", Vector3(0, 0.1, 0), [Vector2(0.28, 0), Vector2(0, 0.01)], n, Color("#3a2114")); m.barra("cal", Vector3(0.3, -0.05, 0), Vector3(0.46, 0.02, 0), 0.07, Color("#f6f2e6"))
		"lanche": m.torno("pintada", Vector3(0, 0.07, 0), [Vector2(0.37, 0), Vector2(0.35, 0.14), Vector2(0.18, 0.27), Vector2(0, 0.3)], n, Color("#d08a3a")); for q in [[-0.34, 0.36, 0.16, "#d08a3a"], [-0.18, 0.41, 0.07, "#4f9a3a"], [-0.11, 0.38, 0.13, "#5a3220"], [0.02, 0.41, 0.05, "#f0c030"]]: m.torno("pintada", Vector3(0, q[0], 0), [Vector2(0, 0), Vector2(q[1], 0), Vector2(q[1], q[2]), Vector2(0, q[2])], n, Color(q[3]))
	m.T = T

static func _banca(m: Malha, w: float, lg: bool, y := 0.75) -> void: # tabuleiro sobre cavaletes
	m.caixa("tabua", Vector3(0, y, 0), Vector3(w, 0.07, 0.72), MAD); if not lg: for q in [-w / 2 + 0.15, w / 2 - 0.15]: for z in [-0.28, 0.28]: m.caixa("tabua", Vector3(q, 0, z), Vector3(0.07, y, 0.07), MAD)
static func _fruta(m: Malha, o: Vector3, c: Color, R := 0.085) -> void: m.torno("pintada", o, [Vector2(0, 0), Vector2(R, R * 0.6), Vector2(R, R * 1.3), Vector2(0, R * 2)], 6, c)
static func _mostra(m: Malha, T: Transform3D, k: String, w: float, ano: int, r: RandomNumberGenerator, lg: bool, s: float) -> void:
	var X := s * w / 2; var x := {m = m, r = r, lg = lg} # o lado do letreiro fica com a mercadoria maior; o outro, com a menor
	match k:
		"bar", "lanche", "cafe":
			if ano < 1830: for q in 2: _em(m, T, -X * (0.78 - 0.2 * q), 0.5); Ruas.barril(m, Vector3.ZERO)
			m.T = T; for q in 2: Casas.mesa(x, Vector3(X * (0.72 - q * 0.62), 0.02, 1.2), _c(r, ["#e9e4d6", "#c8574a", "#e2c04a", "#7a5a3c"]) if ano > 1900 else Color("#7a5a3c"), k == "cafe")
			if ano < 1830: _em(m, T, X * 0.72, 0.42); m.caixa("tabua", Vector3(0, 0.42, 0), Vector3(1.6, 0.08, 0.34), MAD); for q in [-0.65, 0.65]: m.caixa("tabua", Vector3(q, 0, 0), Vector3(0.08, 0.42, 0.3), MAD)
			elif k == "bar": _em(m, T, -X * 0.8, 0.45); for q in 3: m.caixa("pintada", Vector3(0, q * 0.32, 0), Vector3(0.5, 0.3, 0.38), [Color("#b8352a"), Color("#d9a82a"), Color("#b8352a")][q]) # engradados
		"comida":
			for q in 3: _em(m, T, X * 0.82 - q * 0.64 * s, 0.55); Oficio._saco(m, _c(r, ["#d8c9a2", "#cdb98c", "#e0d4b4"]), lg)
			_em(m, T, -X * 0.8, 0.5); Ruas.barril(m, Vector3.ZERO); if not lg: Ruas.caixote(m, Vector3(0.75 * s, 0, 0.1)); _fruta(m, Vector3(0.7 * s, 0.45, 0.1), Color("#d9822f"), 0.11); _fruta(m, Vector3(0.85 * s, 0.45, 0.0), Color("#c23b2e"), 0.1)
			if not lg and ano < 1965: m.T = T; m.barra("tabua", Vector3(-X * 0.3 - 0.7, 2.78, 0.3), Vector3(-X * 0.3 + 0.2, 2.78, 0.3), 0.05, MAD); for q in 4: m.barra("pintada", Vector3(-X * 0.3 - q * 0.16, 2.35, 0.3), Vector3(-X * 0.3 - q * 0.16, 2.75, 0.3), 0.07, Color("#a8452c")) # linguiças
		"armarinho":
			_em(m, T, X * 0.62, 0.62); _banca(m, 1.9, lg); for q in (4 if lg else 7): m.caixa("vela", Vector3(-0.78 + q * (0.5 if lg else 0.26), 0.82, 0), Vector3(0.42 if lg else 0.21, 0.2 + 0.07 * (q % 3), 0.62), _c(r, ["#b4353c", "#2f62a0", "#e0b23a", "#efe6d0", "#4f8a5a", "#8a3f7a", "#d97a4a"]))
			m.T = T; for q in 3: var px := -X * 0.9 + q * 0.62 * s; var c := _c(r, ["#b4353c", "#2f62a0", "#e0b23a", "#4f8a5a", "#8a3f7a"]); m.quad("vela", Vector3(px - 0.26, 0.75, 0.22), Vector3(px + 0.26, 0.75, 0.22), Vector3(px + 0.26, 2.5, 0.12), Vector3(px - 0.26, 2.5, 0.12), c)
		"ferragens":
			for q in 3: _em(m, T, X * 0.85 - q * 0.5 * s, 0.5); m.torno("ferro", Vector3.ZERO, [Vector2(0.14, 0), Vector2(0.22, 0.34), Vector2(0.19, 0.33), Vector2(0, 0.1)], 7 if lg else 10, Color("#8f989c")) # baldes
			m.T = T; for q in 5: m.barra("tabua", Vector3(-X * 0.85 + q * 0.2 * s, 0, 0.5), Vector3(-X * 0.85 + q * 0.2 * s, 1.75, 0.12), 0.05, MAD); m.caixa("ferro", Vector3(-X * 0.85 + q * 0.2 * s, 1.6, 0.16), Vector3(0.18 if q % 2 else 0.1, 0.24, 0.05), FERRO)
			if not lg: _em(m, T, X * 0.3, 0.16, 0.0); for q in [-0.22, 0.22]: m.barra("tabua", Vector3(q, 0, 0.3), Vector3(q, 2.4, 0), 0.06, MAD); m.barra("tabua", Vector3(-0.22, 0.7, 0.2), Vector3(0.22, 0.7, 0.2), 0.05, MAD); for h in [0.3, 1.1, 1.5, 1.9]: m.barra("tabua", Vector3(-0.22, h, 0.3 - h / 8), Vector3(0.22, h, 0.3 - h / 8), 0.05, MAD)
		"acougue":
			m.T = T; m.barra("ferro", Vector3(X * 0.95, 2.4, 0.4), Vector3(X * 0.25, 2.4, 0.4), 0.05, FERRO); for q in 3: var px := X * 0.85 - q * 0.52 * s; m.torno("pintada", Vector3(px, 1.35, 0.4), [Vector2(0, 0), Vector2(0.17, 0.2), Vector2(0.2, 0.5), Vector2(0.1, 0.9), Vector2(0, 1.0)], 6 if lg else 9, Color("#b04a3c")); m.torno("cal", Vector3(px + 0.03, 1.3, 0.43), [Vector2(0, 0.1), Vector2(0.14, 0.3), Vector2(0.14, 0.5), Vector2(0, 0.8)], 6, Color("#ecd8c4"))
			_em(m, T, -X * 0.75, 0.55); m.torno("tronco", Vector3.ZERO, [Vector2(0.32, 0), Vector2(0.34, 0.75), Vector2(0, 0.75)], 8 if lg else 12, Color(1.1, 0.9, 0.75))
		"barbeiro":
			_em(m, T, -X * 0.66, 0.42); m.caixa("tabua", Vector3(0, 0.42, 0), Vector3(1.7, 0.08, 0.4), MAD); m.caixa("tabua", Vector3(0, 0.55, -0.18), Vector3(1.7, 0.4, 0.05), MAD); for q in [-0.7, 0.7]: m.caixa("tabua", Vector3(q, 0, 0), Vector3(0.08, 0.42, 0.36), MAD)
			m.T = T; m.torno("ferro", Vector3(X * 0.55, 1.84, 0.25), [Vector2(0.15, 0), Vector2(0.15, 0.08), Vector2(0, 0.2)], 10, Color("#c9ced0")); for q in 7: m.torno("pintada", Vector3(X * 0.55, 0.3 + q * 0.22, 0.25), [Vector2(0.11, 0), Vector2(0.11, 0.22)], 7 if lg else 10, [Color("#c22f28"), Color("#f7f4ea"), Color("#2a58a0")][q % 3])
		"quitanda":
			for b in 2: # bancas inclinadas, uma cor por fruta
				_em(m, T, X * (0.66 - 1.3 * b), 0.62)
				for q in 3:
					var c := _c(r, ["#d9822f", "#c23b2e", "#6fa03a", "#e2c04a", "#7a3f6a", "#a8c850"]); var px := -0.62 + q * 0.62; m.quad("tabua", Vector3(px - 0.29, 0.55, 0.42), Vector3(px + 0.29, 0.55, 0.42), Vector3(px + 0.29, 0.95, -0.35), Vector3(px - 0.29, 0.95, -0.35), MAD); m.caixa("tabua", Vector3(px, 0, 0.0), Vector3(0.58, 0.5, 0.7), MAD)
					if lg: m.quad("pintada", Vector3(px - 0.25, 0.64, 0.38), Vector3(px + 0.25, 0.64, 0.38), Vector3(px + 0.25, 1.02, -0.3), Vector3(px - 0.25, 1.02, -0.3), c)
					else: for i in 12: _fruta(m, Vector3(px - 0.19 + 0.19 * (i % 3), 0.58 + 0.11 * (i / 3), 0.3 - 0.19 * (i / 3)), c)
		"louca":
			_em(m, T, X * 0.62, 0.5); for h in [0.3, 0.9, 1.5]: m.caixa("tabua", Vector3(0, h, 0), Vector3(1.7, 0.06, 0.36), MAD); for q in (3 if lg else 5): m.torno("cal", Vector3(-0.68 + q * (0.66 if lg else 0.34), h + 0.06, 0), [Vector2(0.07, 0), Vector2(0.13, 0.13), Vector2(0.06, 0.27), Vector2(0.1, 0.33), Vector2(0, 0.3)], 6 if lg else 9, _c(r, ["#f4f3ec", "#8fb0d0", "#c8743c", "#f4f3ec", "#4f8a7a"]))
			for q in [-0.85, 0.85]: m.caixa("tabua", Vector3(q, 0, 0), Vector3(0.06, 2.0, 0.36), MAD)
			for q in 2: _em(m, T, -X * (0.84 - 0.16 * q), 0.55 + 0.2 * q); m.torno("telha_solta", Vector3.ZERO, [Vector2(0.16, 0), Vector2(0.32, 0.36), Vector2(0.16, 0.66), Vector2(0.22, 0.74), Vector2(0, 0.66)], 7 if lg else 11, Color(1.0, 0.9, 0.85))
		"livros":
			_em(m, T, X * 0.6, 0.6); _banca(m, 1.9, lg); for q in (4 if lg else 11): m.caixa("pintada", Vector3(-0.84 + q * (0.46 if lg else 0.165), 0.82, -0.12), Vector3(0.38 if lg else 0.13, 0.26 + 0.05 * (q % 3), 0.3), _c(r, ["#7a2f2a", "#2f4a6a", "#3f6a45", "#c9a24a", "#4a3a5a", "#8a5a30"]))
			if not lg: for q in 4: m.caixa("cal", Vector3(-0.66 + q * 0.44, 0.82, 0.2), Vector3(0.3, 0.05, 0.22), _c(r, ["#7a2f2a", "#2f4a6a", "#e8dcb8", "#3f6a45"]))
		"calcados":
			_em(m, T, X * 0.62, 0.5); for h in 3: m.caixa("tabua", Vector3(0, 0.35 + h * 0.45, 0.2 - h * 0.16), Vector3(1.7, 0.06, 0.34), MAD); if not lg: for q in 5: var c := _c(r, ["#3a2318", "#6a3a20", "#1f1d1c", "#9a5a30", "#b8352a" if ano > 1930 else "#4a2c1c"]); m.caixa("pintada", Vector3(-0.66 + q * 0.33, 0.41 + h * 0.45, 0.2 - h * 0.16), Vector3(0.2, 0.09, 0.27), c); m.caixa("pintada", Vector3(-0.66 + q * 0.33, 0.41 + h * 0.45, 0.11 - h * 0.16), Vector3(0.2, 0.2, 0.1), c)
			for q in [-0.85, 0.85]: m.barra("tabua", Vector3(q, 0, 0.4), Vector3(q, 1.5, -0.14), 0.07, MAD)
		"relojoeiro":
			_em(m, T, X * 0.5, 0.3); m.caixa("tabua", Vector3.ZERO, Vector3(0.5, 2.0, 0.32), Color(0.8, 0.6, 0.45)); _deita(m, 0, 1.68, 0.17); m.torno("cal", Vector3.ZERO, [Vector2(0.19, 0), Vector2(0.19, 0.04), Vector2(0, 0.04)], 12, Color("#fbf7ea")); _em(m, T, X * 0.5, 0.3); m.caixa("vidro_antigo", Vector3(0, 0.5, 0.17), Vector3(0.26, 0.85, 0.02))
		"moveis":
			_em(m, T, X * 0.72, 0.75, 0.2); _banca(m, 1.3, false, 0.72); for q in [-1, 1]: _em(m, T, X * 0.72 + q * 1.0, 0.75, -PI / 2 * q); simbolo_cadeira(m)
			_em(m, T, -X * 0.72, 0.5); m.caixa("tabua", Vector3.ZERO, Vector3(1.1, 1.8, 0.5), Color(1.0, 0.72, 0.5)); for q in [-0.26, 0.26]: m.caixa("tabua", Vector3(q, 0.12, 0.26), Vector3(0.46, 1.56, 0.03), MAD)
		"flores":
			for b in 2: for q in (3 if lg else 5): _em(m, T, X * (0.85 - 1.5 * b) - q * (0.6 if lg else 0.36) * s, 0.45 + 0.35 * (q % 2)); m.torno("ferro", Vector3.ZERO, [Vector2(0.12, 0), Vector2(0.17, 0.3), Vector2(0, 0.28)], 7, Color("#7f8a8c")); m.torno("pintada", Vector3(0, 0.28, 0), [Vector2(0.1, 0), Vector2(0.2, 0.2), Vector2(0, 0.28)], 7, Color("#3f7a35")); var c := _c(r, ["#e05a90", "#f0c030", "#d8352a", "#f6f2ea", "#9a5ab8", "#f08a3a"]); for i in (2 if lg else 6): var u := i * 1.05; _fruta(m, Vector3(cos(u) * 0.14, 0.46 + 0.05 * (i % 3), sin(u) * 0.14), c, 0.09)
		"brinquedos":
			_em(m, T, X * 0.62, 0.6); _banca(m, 1.8, lg, 0.6); for q in 4: _fruta(m, Vector3(-0.66 + q * 0.44, 0.67, 0.1), [Color("#d8352a"), Color("#f0c030"), Color("#2f72b8"), Color("#4a9a40")][q], 0.17)
			m.T = T; for q in 3: var px := -X * 0.85 + q * 0.6 * s; var h := 2.15 + 0.2 * (q % 2); m.quad("pintada", Vector3(px, h - 0.42, 0.16), Vector3(px + 0.3, h, 0.16), Vector3(px, h + 0.42, 0.16), Vector3(px - 0.3, h, 0.16), [Color("#2f72b8"), Color("#d8352a"), Color("#f0c030")][q]) # pipas
		"eletro":
			if ano < 1955: _em(m, T, X * 0.62, 0.55); _banca(m, 1.7, lg); for q in 3: m.caixa("tabua", Vector3(-0.55 + q * 0.55, 0.82, 0), Vector3(0.44, 0.34, 0.26), MAD); m.caixa("cal", Vector3(-0.55 + q * 0.55, 0.88, 0.14), Vector3(0.28, 0.14, 0.02), Color("#d9c89a"))
			else: for q in 2: _em(m, T, X * 0.85 - q * 0.85 * s, 0.5); m.caixa("cal", Vector3.ZERO, Vector3(0.72, 1.7 - 0.8 * q, 0.62), Color("#f2f3f0") if ano < 1995 or q else Color("#a9b0b3")); m.caixa("aluminio", Vector3(0.24, 0.5, 0.32), Vector3(0.05, 0.3, 0.05), Color("#b9bec0"))
		"roupas":
			for q in 2: _em(m, T, X * 0.82 - q * 0.75 * s, 0.5); var c := _c(r, ["#b4353c", "#2f62a0", "#e0b23a", "#efe6d0", "#26282c", "#8a3f7a"]); m.barra("ferro", Vector3.ZERO, Vector3(0, 0.6, 0), 0.05, FERRO); m.torno("pintada", Vector3(0, 0.45, 0), [Vector2(0.24, 0), Vector2(0.15, 0.55), Vector2(0.21, 0.85), Vector2(0.07, 1.02), Vector2(0, 1.02)] if q else [Vector2(0.14, 0), Vector2(0.15, 0.55), Vector2(0.21, 0.85), Vector2(0.07, 1.02), Vector2(0, 1.02)], 7 if lg else 11, c); m.torno("cal", Vector3(0, 1.47, 0), [Vector2(0.05, 0), Vector2(0.1, 0.12), Vector2(0.08, 0.26), Vector2(0, 0.3)], 7, Color("#e0c8b0"))
			_em(m, T, -X * 0.66, 0.55); m.barra("ferro", Vector3(-0.75, 1.45, 0), Vector3(0.75, 1.45, 0), 0.04, FERRO); for q in [-0.75, 0.75]: m.barra("ferro", Vector3(q, 0, 0), Vector3(q, 1.45, 0), 0.04, FERRO)
			for q in (4 if lg else 8): m.caixa("pintada", Vector3(-0.64 + q * (0.42 if lg else 0.18), 0.65, 0), Vector3(0.28 if lg else 0.09, 0.78, 0.42), _c(r, ["#b4353c", "#2f62a0", "#e0b23a", "#efe6d0", "#4f8a5a", "#8a3f7a", "#26282c"]))
		"padaria", "doces":
			_em(m, T, X * 0.6, 0.6); _banca(m, 1.7, lg)
			if k == "padaria": for q in 3: m.torno("palha", Vector3(-0.55 + q * 0.55, 0.82, 0), [Vector2(0.16, 0), Vector2(0.24, 0.18), Vector2(0, 0.12)], 7 if lg else 10, Color(0.85, 0.7, 0.45)); for i in (2 if lg else 5): _fruta(m, Vector3(-0.65 + q * 0.55 + 0.1 * (i % 3), 0.94 + 0.05 * (i / 3), -0.06 + 0.1 * (i % 2)), Color("#c98a3c"), 0.1)
			else: for q in 3: m.torno("cal", Vector3(-0.55 + q * 0.55, 0.82, 0), [Vector2(0.05, 0), Vector2(0.05, 0.14), Vector2(0.24, 0.15), Vector2(0.24, 0.18), Vector2(0.19, 0.18), Vector2(0.19, 0.36), Vector2(0, 0.37)], 7 if lg else 12, [Color("#f6e6d8"), Color("#f0a8bc"), Color("#7a4a30")][q])
			m.T = T; if ano > 1890: Casas.mesa(x, Vector3(-X * 0.62, 0.02, 1.15), Color("#e9e4d6"))
		"botica":
			_em(m, T, -X * 0.66, 0.42); m.caixa("tabua", Vector3(0, 0.42, 0), Vector3(1.5, 0.08, 0.38), MAD); for q in [-0.6, 0.6]: m.caixa("tabua", Vector3(q, 0, 0), Vector3(0.08, 0.42, 0.34), MAD)
			for q in 2: _em(m, T, X * (0.85 - 0.3 * q), 0.4); m.torno("cal", Vector3.ZERO, [Vector2(0.14, 0), Vector2(0.24, 0.24), Vector2(0.2, 0.3), Vector2(0, 0.28)], 9, Color("#e8e2d0")); m.torno("pintada", Vector3(0, 0.26, 0), [Vector2(0.12, 0), Vector2(0.28, 0.22), Vector2(0.16, 0.5), Vector2(0, 0.6)], 8, Color("#4f8a42")) # vasos de ervas
		"joias":
			for q in [-1, 1]: _em(m, T, q * w * 0.3, 0.4); m.torno("cal", Vector3.ZERO, [Vector2(0.2, 0), Vector2(0.28, 0.5), Vector2(0, 0.48)], 9, Color("#2b2d30")); m.torno("pintada", Vector3(0, 0.46, 0), [Vector2(0.2, 0), Vector2(0.27, 0.3), Vector2(0.14, 0.7), Vector2(0, 0.85)], 8, Color("#3a6a38"))
static func simbolo_cadeira(m: Malha) -> void:
	m.caixa("tabua", Vector3(0, 0.42, 0), Vector3(0.44, 0.06, 0.44), MAD); m.caixa("tabua", Vector3(0, 0.48, -0.19), Vector3(0.44, 0.5, 0.05), MAD); for q in [-0.18, 0.18]: for z in [-0.18, 0.18]: m.caixa("tabua", Vector3(q, 0, z), Vector3(0.05, 0.42, 0.05), MAD)

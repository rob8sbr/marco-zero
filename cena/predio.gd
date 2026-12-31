class_name Predio
## Prédios modernos por receita: colunas de módulos (varanda, janela, brise, pele de vidro, parede cega) empilhadas.

const REVEST := ["parede", "parede", "concreto", "revestimento", "tijolo", "pastilha", "travertino", "granito", "porcelanato", "cantaria"]
const CORES := {"parede": ["#f1ede4", "#d8b48c", "#7f8a86", "#e3cfa4", "#9fb6bd", "#565c61", "#b9674a", "#c9cdb4"], "pastilha": ["#8fb0bd", "#c9bfa6", "#7d9a86", "#d9dcd8", "#b98a6a"]}
const PADROES := [["varanda", "janela", "cego", "janela", "varanda"], ["varanda", "varanda", "brise", "varanda", "varanda"], ["pele", "pele", "pele", "pele", "pele", "pele"], ["janela", "janela", "janela", "janela", "janela"], ["varanda", "janela", "janela", "varanda"], ["brise", "janela", "pele", "janela", "brise"], ["cego", "varanda", "varanda", "janela", "brise"], ["janela", "varanda", "janela", "varanda", "janela"]]

static func receita(s: int, fixo := {}) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = s * 6151 + 7; var um := func(a: Array): return a[r.randi() % a.size()]
	var rv: String = um.call(REVEST); var r2: String = um.call(["madeira", "concreto", "revestimento", "tijolo", "travertino", "granito", "metal"])
	var d := {semente = s, pav = r.randi_range(5, 16), pe = r.randf_range(3.0, 3.3), d = r.randf_range(13, 17), mod = r.randf_range(3.3, 4.3), cols = (um.call(PADROES) as Array).duplicate(), rev = rv, rev2 = r2, cor = Color(um.call(CORES.get(rv, ["#ffffff"]))), cor2 = Color("#ffffff"),
		guarda = um.call(["vidro", "vidro", "ferro", "cheia"]), prof = r.randf_range(1.2, 2.0), desalinho = r.randf() < 0.3, terreo = um.call(["pilotis", "lojas", "saguao"]), caixilho = Color(um.call(["#26292c", "#26292c", "#c9ccce", "#5a4a3c"])), topo = um.call(["recuo", "reto", "pergola"]), conserva = r.randf_range(0.8, 1.0), planta = r.randf_range(0.1, 0.8), forma = um.call(["caixa", "degrau", "degrau", "podio", "podio"]), curva = r.randf() < 0.4}
	d.merge(fixo, true); d.w = d.mod * d.cols.size(); return d

## Rua de prédios em que vizinhos não repetem revestimento, padrão nem altura parecida
static func rua(primeira: int, n: int) -> Array:
	var L := []; var s := primeira
	while L.size() < n:
		var d := receita(s); s += 1; var ok := true
		for k in range(maxi(0, L.size() - 3), L.size()):
			var o: Dictionary = L[k]; if o.cols == d.cols or o.rev == d.rev and o.cor == d.cor or k == L.size() - 1 and (absi(o.pav - d.pav) < 3 or o.forma == d.forma): ok = false
		if ok or s - primeira > 900: L.append(d)
	return L

static func constroi(m: Malha, d: Dictionary) -> void:
	var r := RandomNumberGenerator.new(); r.seed = d.semente; var h0 := 4.6; var H: float = h0 + d.pav * d.pe; var w: float = d.w; var p: float = d.d; 
	d.H = H; terreo(m, d, h0, r)
	var corte: int = d.pav if d.forma != "degrau" else d.pav - maxi(2, int(d.pav * 0.3)) # daqui para cima o prédio recua
	corpo(m, d, h0, 0, corte, w, p, d.cols, 0.0, r)
	if d.forma == "podio": podio(m, d, h0, r)
	if corte < d.pav:
		var y: float = h0 + corte * d.pe; m.quad("tabua", Vector3(-w / 2, y + 0.05, 0), Vector3(w / 2, y + 0.05, 0), Vector3(w / 2, y + 0.05, -p), Vector3(-w / 2, y + 0.05, -p), Color("#c9b49a"))
		for s in [[0.0, 0.0, w, 0.0], [-w / 2, -p / 2, p, PI / 2], [w / 2, -p / 2, p, PI / 2]]: m.T = m.T * Transform3D(Basis(Vector3.UP, s[3]), Vector3(s[0], 0, s[1])); m.pano("guarda", -s[2] / 2, y, s[2] / 2, y + 1.1, 0.0); m.barra("aluminio", Vector3(-s[2] / 2, y + 1.1, 0), Vector3(s[2] / 2, y + 1.1, 0), 0.05, d.caixilho); m.T = m.T * Transform3D(Basis(Vector3.UP, s[3]), Vector3(s[0], 0, s[1])).affine_inverse()
		for i in 7: Casario.vaso(m, Vector3(-w / 2 + 0.7 + (w - 1.4) * i / 6.0, y + 0.05, -0.6), i * 3 + 1)
		var cs: Array = (d.cols as Array).slice(1, -1) if d.cols.size() > 4 else d.cols; var w2: float = d.mod * cs.size(); corpo(m, d, h0, corte, d.pav, w2, p - 4.0, cs, -2.4, r); m.T = m.T.translated_local(Vector3(0, 0, -2.4)); var e := d.duplicate(); e.w = w2; e.d = p - 4.0; cobertura(m, e, H, r); m.T = m.T.translated_local(Vector3(0, 0, 2.4))
	else: cobertura(m, d, H, r)

static func podio(m: Malha, d: Dictionary, h0: float, r: RandomNumberGenerator) -> void:
	var w: float = d.w; var p: float = d.d; var a := 3.2; var y := h0 + d.pe as float # base de lojas mais larga que a torre
	for q in [[Vector3(0, 0, a), w + 2 * a, 0.0], [Vector3(w / 2 + a, 0, -p / 2 + a / 2), p + a, PI / 2], [Vector3(-w / 2 - a, 0, -p / 2 + a / 2), p + a, -PI / 2]]:
		var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, q[2]), q[0]); var L: float = q[1]; var n := maxi(3, roundi(L / 4.4))
		for i in n:
			var x0 := -L / 2 + L * i / n; var x1 := x0 + L / n; esquadria(m, x0 + 0.25, 0.15, x1 - 0.25, 3.5, -0.1, 3, Color("#202325"), "vidro_loja", Color(r.randf(), 0.95, 0.0), 2.6); m.parede(d.rev2, x0, 0, x1, y, [{x = (x0 + x1) / 2, y = 0.15, w = x1 - x0 - 0.5, h = 3.35}, {x = (x0 + x1) / 2, y = h0 + 0.1, w = x1 - x0 - 1.2, h = 1.9}], d.cor2); esquadria(m, x0 + 0.6, h0 + 0.1, x1 - 0.6, h0 + 2.0, -0.12, 3, d.caixilho, "vidro", Color(r.randf(), 0.6, 0.3)); toldo(m, (x0 + x1) / 2, x1 - x0 - 0.7, 3.4, Color(["#7d2a26", "#24483c", "#2b3f5c", "#c98a2c"][r.randi() % 4]))
		m.caixa("concreto", Vector3(0, y, -0.1), Vector3(L + 0.2, 0.9, 0.24), Color(1.05, 1.04, 1.02)); m.T = t0
	m.quad("grama", Vector3(-w / 2 - a, y + 0.3, a), Vector3(w / 2 + a, y + 0.3, a), Vector3(w / 2 + a, y + 0.3, -p), Vector3(-w / 2 - a, y + 0.3, -p), Color(0.9, 0.95, 0.85))
	for i in 9: Casario.vaso(m, Vector3(-w / 2 - a + 0.8 + (w + 2 * a - 1.6) * i / 8.0, y + 0.25, a - 0.7), i * 3 + 1)

static func corpo(m: Malha, d: Dictionary, h0: float, de: int, ate: int, w: float, p: float, dcols: Array, zz: float, r: RandomNumberGenerator) -> void:
	var laje := Color(0.92, 0.91, 0.89, d.conserva); var t0 := m.T; m.T = m.T.translated_local(Vector3(0, 0, zz)); var t1 := m.T
	for l in 4:
		var L: float = w if l % 2 == 0 else p; m.T = t1 * Transform3D(Basis(Vector3.UP, l * PI / 2), [Vector3(0, 0, 0), Vector3(w / 2, 0, -p / 2), Vector3(0, 0, -p), Vector3(-w / 2, 0, -p / 2)][l])
		var cols: Array = dcols
		if l % 2: var n := maxi(3, roundi(p / d.mod)); cols = []; for i in n: cols.append("pele" if "pele" in d.cols and d.cols.count("pele") > 3 else ("janela" if i % 2 else "cego"))
		var mw: float = L / cols.size(); if not d.get("longe", false): m.quina(d.rev, -L / 2, h0 + de * d.pe, h0 + ate * d.pe, d.cor if d.rev in ["parede", "pastilha"] else Color(1, 1, 1, d.conserva), 0.2)
		for a in range(de, ate):
			var y: float = h0 + a * d.pe
			for i in cols.size():
				var t: String = cols[i]; var x0: float = -L / 2 + mw * i
				if d.desalinho and l % 2 == 0 and a % 2: t = cols[cols.size() - 1 - i] if t != "cego" else t
				modulo(m, d, t, x0, y, mw, l, r)
			m.caixa("concreto", Vector3(0, y - 0.16, 0.0), Vector3(L + 0.06, 0.32, 0.1), laje, "fcb") # borda da laje
	m.T = t0

static func esquadria(m: Malha, x0: float, y0: float, x1: float, y1: float, z: float, n: int, c: Color, mat: String, sorte: Color, meio := -1.0) -> void:
	m.pano(mat, x0, y0, x1, y1, z, sorte); var e := 0.055
	for i in n + 1: m.caixa("aluminio", Vector3(clampf(x0 + (x1 - x0) * i / n, x0 + e / 2, x1 - e / 2), y0, z + 0.03), Vector3(e, y1 - y0, 0.06), c, "fde")
	for y in [y0, y1 - e] + ([meio] if meio > 0 else []): m.caixa("aluminio", Vector3((x0 + x1) / 2, y, z + 0.03), Vector3(x1 - x0, e, 0.06), c, "fcb")

static func modulo(m: Malha, d: Dictionary, t: String, x0: float, y: float, w: float, l: int, r: RandomNumberGenerator) -> void:
	var h: float = d.pe; var x1 := x0 + w; var cx := x0 + w / 2; var c := Color(d.cor, d.conserva); var c2 := Color(d.cor2, d.conserva); var cx2: Color = d.caixilho; var sorte := Color(r.randf(), 0.5, 0.7)
	match t:
		"cego": m.pano(d.rev2 if l % 2 == 0 else d.rev, x0, y, x1, y + h, 0.02 if l % 2 == 0 else 0.0, c2 if l % 2 == 0 else c)
		"pele":
			esquadria(m, x0, y + 0.55, x1, y + h - 0.16, -0.06, 3, cx2, "vidro_alto", sorte); m.pano("metal", x0, y + 0.16, x1, y + 0.55, -0.03, Color(cx2.lightened(0.15), 1))
			m.caixa("aluminio", Vector3(x0, y, 0.09), Vector3(0.07, h, 0.22), cx2, "fde")
		"janela", "brise":
			var jw := w * (0.62 if t == "janela" else 0.86); var a := y + (0.95 if t == "janela" else 0.35); var b := y + h - 0.45; var v := [{x = cx, y = a, w = jw, h = b - a}]
			m.parede(d.rev, x0, y, x1, y + h, v, c); var f := -0.2
			m.quad("parede", Vector3(cx - jw / 2, a, 0), Vector3(cx + jw / 2, a, 0), Vector3(cx + jw / 2, a, f), Vector3(cx - jw / 2, a, f), c); m.quad("parede", Vector3(cx - jw / 2, b, f), Vector3(cx + jw / 2, b, f), Vector3(cx + jw / 2, b, 0), Vector3(cx - jw / 2, b, 0), c)
			m.quad("parede", Vector3(cx - jw / 2, a, 0), Vector3(cx - jw / 2, a, f), Vector3(cx - jw / 2, b, f), Vector3(cx - jw / 2, b, 0), c); m.quad("parede", Vector3(cx + jw / 2, a, f), Vector3(cx + jw / 2, a, 0), Vector3(cx + jw / 2, b, 0), Vector3(cx + jw / 2, b, f), c)
			esquadria(m, cx - jw / 2, a, cx + jw / 2, b, -0.17, 2 if t == "janela" else 3, cx2, "vidro", sorte)
			if t == "janela":
				m.caixa("granito", Vector3(cx, a - 0.04, 0.03), Vector3(jw + 0.1, 0.04, 0.14), Color.WHITE)
				if r.randf() < 0.16 and l % 2: m.caixa("parede", Vector3(cx + jw * 0.3, y + 0.25, 0.2), Vector3(0.85, 0.6, 0.34), Color("#e9e9e4")) # ar-condicionado
			else:
				var k := x0 + 0.12
				while k < x1 - 0.05: m.caixa("madeira", Vector3(k, y + 0.16, 0.16), Vector3(0.05, h - 0.32, 0.2), Color(1.5, 1.35, 1.2), "fde"); k += 0.21
		"varanda":
			var f := -0.9; var q: float = d.prof
			for s in [[x0, 1], [x1, -1]]: # paredes laterais do vão
				var X: float = s[0]
				if s[1] > 0: m.quad(d.rev, Vector3(X, y, 0), Vector3(X, y, f), Vector3(X, y + h, f), Vector3(X, y + h, 0), c)
				else: m.quad(d.rev, Vector3(X, y, f), Vector3(X, y, 0), Vector3(X, y + h, 0), Vector3(X, y + h, f), c)
			esquadria(m, x0, y + 0.18, x1, y + h - 0.35, f, 4, cx2, "vidro", sorte); m.pano("parede", x0, y + h - 0.35, x1, y + h, f, c); m.pano("parede", x0, y, x1, y + 0.18, f, c)
			m.quad("porcelanato", Vector3(x0, y + 0.17, q), Vector3(x1, y + 0.17, q), Vector3(x1, y + 0.17, f), Vector3(x0, y + 0.17, f), Color("#cfc6b8")); m.quad("parede", Vector3(x0, y - 0.05, f), Vector3(x1, y - 0.05, f), Vector3(x1, y - 0.05, q), Vector3(x0, y - 0.05, q), Color("#f4f1ea"))
			m.caixa("concreto", Vector3(cx, y - 0.05, q / 2), Vector3(w, 0.22, q), Color(1.05, 1.04, 1.02, d.conserva), "fde")
			var gh := 1.05; var yg := y + 0.17
			if d.curva and l % 2 == 0: # varanda em arco, com peitoril de vidro
				var N := 14; var bo := 0.9
				for k in N:
					var A := Vector3(lerpf(x0, x1, float(k) / N), 0, q + bo * sin(PI * k / N)); var B := Vector3(lerpf(x0, x1, float(k + 1) / N), 0, q + bo * sin(PI * (k + 1) / N)); var up := Vector3.UP
					m.quad("concreto", A + up * (y - 0.05), B + up * (y - 0.05), B + up * (y + 0.17), A + up * (y + 0.17), Color(1.05, 1.04, 1.02, d.conserva)); m.quad("porcelanato", A + up * yg, B + up * yg, Vector3(B.x, yg, q), Vector3(A.x, yg, q), Color("#cfc6b8")); m.quad("parede", Vector3(A.x, y - 0.05, q), Vector3(B.x, y - 0.05, q), B + up * (y - 0.05), A + up * (y - 0.05), Color("#f4f1ea"))
					if d.guarda == "cheia": m.quad(d.rev, A + up * yg, B + up * yg, B + up * (yg + gh), A + up * (yg + gh), c); m.quad(d.rev, B + up * yg, A + up * yg, A + up * (yg + gh), B + up * (yg + gh), c)
					else: m.quad("guarda", A + up * yg, B + up * yg, B + up * (yg + gh), A + up * (yg + gh)); m.barra("aluminio", A + up * (yg + gh), B + up * (yg + gh), 0.05, cx2)
			match d.guarda if not (d.curva and l % 2 == 0) else "nada":
				"nada": for s in [x0 + 0.03, x1 - 0.03]: m.quad("guarda", Vector3(s, yg + 0.05, 0), Vector3(s, yg + 0.05, q), Vector3(s, yg + gh, q), Vector3(s, yg + gh, 0))
				"vidro":
					m.pano("guarda", x0 + 0.04, yg + 0.05, x1 - 0.04, yg + gh, q - 0.05); m.barra("aluminio", Vector3(x0, yg + gh, q - 0.05), Vector3(x1, yg + gh, q - 0.05), 0.05, cx2)
					for s in [x0 + 0.03, x1 - 0.03]: m.quad("guarda", Vector3(s, yg + 0.05, 0), Vector3(s, yg + 0.05, q - 0.05), Vector3(s, yg + gh, q - 0.05), Vector3(s, yg + gh, 0)); m.barra("aluminio", Vector3(s, yg + gh, 0), Vector3(s, yg + gh, q - 0.05), 0.045, cx2)
					for i in 4: m.barra("aluminio", Vector3(lerpf(x0 + 0.03, x1 - 0.03, i / 3.0), yg, q - 0.05), Vector3(lerpf(x0 + 0.03, x1 - 0.03, i / 3.0), yg + gh, q - 0.05), 0.035, cx2)
				"ferro" when d.get("longe", false): m.pano("guarda", x0, yg, x1, yg + gh, q - 0.05); m.barra("ferro", Vector3(x0, yg + gh, q - 0.05), Vector3(x1, yg + gh, q - 0.05), 0.04, cx2)
				"ferro":
					for z in [0.08, gh]: m.barra("ferro", Vector3(x0, yg + z, q - 0.05), Vector3(x1, yg + z, q - 0.05), 0.04, cx2)
					var n := int(w / 0.12)
					for i in n + 1: m.barra("ferro", Vector3(x0 + w * i / n, yg, q - 0.05), Vector3(x0 + w * i / n, yg + gh, q - 0.05), 0.016, cx2)
					for s in [x0, x1]: for i in 9: m.barra("ferro", Vector3(s, yg, q * i / 9.0), Vector3(s, yg + gh, q * i / 9.0), 0.016, cx2)
				_: m.caixa(d.rev2, Vector3(cx, yg, q - 0.07), Vector3(w, gh, 0.12), c2); for s in [x0 + 0.05, x1 - 0.05]: m.caixa(d.rev2, Vector3(s, yg, q / 2), Vector3(0.1, gh, q), c2)
			# vida na varanda: mesa, cadeiras e plantas
			if d.get("longe", false): return
			if r.randf() < d.planta: for i in r.randi_range(1, 3): Casario.vaso(m, Vector3(lerpf(x0 + 0.35, x1 - 0.35, r.randf()), yg, q - 0.4), r.randi() * 3 + 1)
			if r.randf() < 0.45:
				var o := Vector3(cx + r.randf_range(-0.5, 0.5), yg, q * 0.35); m.torno("madeira", o, [Vector2(0.2, 0), Vector2(0.03, 0.03), Vector2(0.03, 0.7), Vector2(0.38, 0.71), Vector2(0.38, 0.74), Vector2(0, 0.74)], 14, Color(1.6, 1.4, 1.2))
				for s in [-1, 1]: m.caixa("pintada", o + Vector3(s * 0.7, 0.42, 0), Vector3(0.42, 0.05, 0.42), Color("#d9d4c8")); m.caixa("pintada", o + Vector3(s * 0.9, 0.42, 0), Vector3(0.05, 0.45, 0.42), Color("#d9d4c8")); for q2 in [-0.17, 0.17]: for s2 in [-0.17, 0.17]: m.caixa("ferro", o + Vector3(s * 0.7 + s2, 0, q2), Vector3(0.025, 0.42, 0.025), Color("#333333"))

static func terreo(m: Malha, d: Dictionary, h: float, r: RandomNumberGenerator) -> void:
	var w: float = d.w; var p: float = d.d; var rec := 2.4 if d.terreo != "lojas" else 0.3; var t0 := m.T; var esc := Color("#202325")
	m.quad("concreto", Vector3(-w / 2, h - 0.16, -p), Vector3(w / 2, h - 0.16, -p), Vector3(w / 2, h - 0.16, 0), Vector3(-w / 2, h - 0.16, 0), Color(1.05, 1.03, 1)) # teto do térreo
	for l in 4:
		var L: float = (w if l % 2 == 0 else p) - 2 * rec; m.T = t0 * Transform3D(Basis(Vector3.UP, l * PI / 2), [Vector3(0, 0, -rec), Vector3(w / 2 - rec, 0, -p / 2), Vector3(0, 0, -p + rec), Vector3(-w / 2 + rec, 0, -p / 2)][l])
		if l == 0 or (l == 2 and d.terreo == "saguao"):
			var n := maxi(3, roundi(L / 4.0))
			for i in n:
				var a := -L / 2 + L * i / n; var b := -L / 2 + L * (i + 1) / n
				if i == n / 2 and d.terreo != "lojas": m.pano(d.rev2, a, 0, b, h, 0.0, d.cor2); esquadria(m, a + 0.5, 0.05, b - 0.5, 2.8, 0.04, 2, esc, "vidro_loja", Color(0.5, 1.0, 0.0))
				elif d.terreo == "pilotis" and i != n / 2 - 1 and i != n / 2 + 1: m.pano(d.rev2 if i % 2 else "granito", a, 0, b, h, -0.02, d.cor2)
				else: esquadria(m, a, 0.12, b, h - 0.8, 0.0, 3, esc, "vidro_loja", Color(r.randf(), 0.95, 0.0), 2.6); m.pano("granito", a, 0, b, 0.12, 0.04, Color(0.4, 0.4, 0.42)); m.pano("metal", a, h - 0.8, b, h, 0.02, Color(esc.lightened(0.1), 1))
				if d.terreo == "lojas": toldo(m, (a + b) / 2, b - a - 0.5, 2.9, Color(["#7d2a26", "#24483c", "#2b3f5c", "#c98a2c", "#33363a"][r.randi() % 5])); m.caixa("cantaria", Vector3(a, 0, 0.12), Vector3(0.5, h, 0.3), Color.WHITE, "fde")
		else: m.pano(d.rev if d.terreo == "lojas" else "granito", -L / 2, 0, L / 2, h, 0, d.cor if d.terreo == "lojas" else Color(0.75, 0.74, 0.73))
	m.T = t0
	if d.terreo != "lojas":
		var n := maxi(3, roundi(w / 5.5))
		for i in n + 1: for z in [-0.5, -p + 0.5]: m.torno("concreto", Vector3(lerpf(-w / 2 + 0.5, w / 2 - 0.5, float(i) / n), 0, z), [Vector2(0.34, 0), Vector2(0.34, h - 0.1)], 20, Color(1.05, 1.03, 1))
		m.caixa("concreto", Vector3(0, 3.15, 0.4), Vector3(5.2, 0.2, 5.2), Color(1.1, 1.08, 1.05)); m.caixa("madeira", Vector3(0, 3.12, 0.4), Vector3(5.0, 0.03, 5.0), Color(1.6, 1.4, 1.2)) # marquise da entrada
		for s in [-1, 1]: m.caixa("ferro", Vector3(s * 2.3, 0, 2.7), Vector3(0.12, 3.15, 0.12), Color("#26292c"))
	m.caixa("granito", Vector3(0, -0.02, -p / 2 + 0.8), Vector3(w + 1.6, 0.1, p + 3.2), Color(0.9, 0.89, 0.87))

static func toldo(m: Malha, x: float, w: float, y: float, c: Color) -> void:
	var n := maxi(4, roundi(w / 0.32))
	for i in n:
		var a := x - w / 2 + w * i / n; var b := a + w / n; var k := c if i % 2 else Color("#efe9dc"); m.quad("parede", Vector3(a, y - 0.35, 1.35), Vector3(b, y - 0.35, 1.35), Vector3(b, y + 0.3, 0.05), Vector3(a, y + 0.3, 0.05), k); m.quad("parede", Vector3(a, y - 0.58, 1.36), Vector3(b, y - 0.58, 1.36), Vector3(b, y - 0.35, 1.35), Vector3(a, y - 0.35, 1.35), k)
		m.quad("parede", Vector3(b, y - 0.36, 1.35), Vector3(a, y - 0.36, 1.35), Vector3(a, y + 0.29, 0.05), Vector3(b, y + 0.29, 0.05), k.darkened(0.2))

static func cobertura(m: Malha, d: Dictionary, H: float, r: RandomNumberGenerator) -> void:
	var w: float = d.w; var p: float = d.d; var c := Color(d.cor, d.conserva); m.quad("concreto", Vector3(-w / 2, H, 0), Vector3(w / 2, H, 0), Vector3(w / 2, H, -p), Vector3(-w / 2, H, -p), Color(0.85, 0.83, 0.8, 0.7))
	for q in [[Vector3(0, H, -0.1), Vector3(w, 1.1, 0.2)], [Vector3(0, H, -p + 0.1), Vector3(w, 1.1, 0.2)], [Vector3(-w / 2 + 0.1, H, -p / 2), Vector3(0.2, 1.1, p)], [Vector3(w / 2 - 0.1, H, -p / 2), Vector3(0.2, 1.1, p)]]: m.caixa(d.rev, q[0], q[1], c, "fdetc")
	m.caixa(d.rev2, Vector3(w * 0.12, H, -p * 0.6), Vector3(5.5, 3.0, 4.6), d.cor2); m.caixa("concreto", Vector3(w * 0.12, H + 3.0, -p * 0.6), Vector3(4.2, 2.0, 3.6), Color(1.05, 1.03, 1)) # casa de máquinas e caixa d'água
	if d.topo == "pergola":
		var x := -w / 2 + 0.6
		while x < -0.5: m.caixa("madeira", Vector3(x, H + 2.7, -p * 0.3), Vector3(0.1, 0.22, p * 0.45), Color(1.5, 1.3, 1.1)); x += 0.45
		for x2 in [-w / 2 + 0.6, -0.8]: for z in [-p * 0.1, -p * 0.5]: m.caixa("ferro", Vector3(x2, H, z), Vector3(0.14, 2.7, 0.14), Color("#26292c"))
	elif d.topo == "recuo": for i in 3: for j in 2: # painéis solares
		var o := Vector3(-w * 0.36 + i * 2.2, H + 0.4, -p * 0.3 - j * 2.0); m.quad("vidro_alto", o + Vector3(-1, 0, 0.6), o + Vector3(1, 0, 0.6), o + Vector3(1, 0.7, -0.6), o + Vector3(-1, 0.7, -0.6), Color(0.1, 0.0, 0.0))
	m.barra("ferro", Vector3(w * 0.12, H + 5, -p * 0.6), Vector3(w * 0.12, H + 9, -p * 0.6), 0.07, Color("#b9bcc0"))

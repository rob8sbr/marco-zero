class_name Familias
## Da ficha que vem das regras à receita que ergue o prédio. Cada família sorteia dentro do seu gosto, sempre igual para o mesmo prédio.
const L := Mapa.L
const ANDARES := [0, 1, 2, 3, 5, 8, 14, 22, 34]
static var D := {}
static func dados() -> Dictionary:
	if D.is_empty(): D = JSON.parse_string(FileAccess.get_file_as_string("res://dados/modelos.json"))
	return D

## Devolve {classe, d, w, p, h}: quem ergue, a receita e o tamanho ocupado
static func de(b: Dictionary, tam: Vector2) -> Dictionary:
	if b.k == "ruina": return Ruina.de(b, tam)
	var q := _de(b, tam); var d: Dictionary = q.d
	if b.has("cs") and d.has("conserva"): d.conserva = [1.0, 0.42, 0.18][clampi(int(b.cs), 0, 2)] # sem manutenção: reboco caindo, tinta gasta
	elif b.has("cn") and d.has("conserva"): d.conserva = 1.0
	return q
static func _de(b: Dictionary, tam: Vector2) -> Dictionary:
	if b.has("md"): return Capelinha.de(b, tam) # ermida de madeira dos primeiros tempos
	if b.has("rs"): return Colonia.de(b, tam) # primeiros tempos: pau, barro e palha
	if b.has("et"): return Ranchos.de(b, tam) # ainda não é casa: barraca, cabana ou casebre
	var s := int(b.id) * 97 + int(b.i); var r := RandomNumberGenerator.new(); r.seed = s
	var um := func(a: Array): return a[r.randi() % a.size()]
	var info: Dictionary; var k: String = b.k; var ano := int(b.y)
	if b.has("mod"): info = dados().modelos.get(b.mod, {})
	if info.is_empty(): info = dados().pub.get(k, {"f": "galpao", "p": ["tijolo_velho", "tabua", "pedra"], "c": ["telha", "zinco"]}) if k not in ["casa", "venda"] else {"f": "bairro", "p": ["reboco", "parede"], "c": ["telha"]}
	var f: String = info.f; var par: String = um.call(info.p); var cob: String = um.call(info.c); var l := int(b.get("l", 1)); var pav: int = ANDARES[clampi(l, 1, 8)]; var W := tam.x; var P := tam.y
	if ano < 1862 and cob in ["zinco", "zinco_velho", "concreto", "metal", "ardosia"]: cob = "telha" if r.randf() < 0.75 else "palha"
	if ano < 1862 and par in ["zinco", "zinco_velho", "bloco", "tijolo"]: par = "taipa" if r.randf() < 0.5 else "reboco_rustico"
	if k == "ind": k = ["", "ouro", "pedra_mina", "argila", "ferro", "carvao", "petroleo", "madeira_mina"][clampi(int(b.get("q", 2)), 1, 7)]
	if b.has("cn") and ano >= 1948 and tam.x > 9.0 and k not in ["estacao", "bondes", "matadouro", "usina", "coleta"]: return _renovado(k, s, r, W, P) # público modernizado: prédio de linhas retas
	if k in ["fabrica", "oficina"] or (dados().pub.has(k) and f not in ["templo", "area_verde", "rede_de_rua"]) or k in ["convento", "colegio", "bici"]: return _publico(b, k, par, cob, s, r, W, P)
	if b.has("mod") and f in ["palacete", "predio_antigo"]:
		var q := _publico(b, "palacete" if f == "palacete" else "antigao", par, cob, s, r, W, P); q.d.pav = pav; q.d.par = par; q.h = 11.0 if f == "palacete" else 4.8 + (pav - 1) * 3.5 + 2.0; return q
	match f:
		"casario":
			var w := r.randf_range(8.4, minf(11.7, W)); var fx := {w = w, d = r.randf_range(8.5, minf(10.4, P)), pav = mini(pav, 4), parede = {"tijolo_velho": "tijolo_velho", "pedra": "pedra", "cantaria": "cantaria", "tabua_pintada": "tabua_pintada", "descascado": "descascado"}.get(par, par), loja = k != "casa"}
			if ano < 1720: fx.topo = "beiral"; fx.sacada = "nenhuma" if r.randf() < 0.6 else "balcao"
			if b.has("mod") and b.mod == "Casa de platibanda": fx.topo = "platibanda"
			var d := Casario.receita(s, fx); return {classe = Casario, d = d, w = d.w, p = d.d, h = Casario.altura(d) + 2.6}
		"templo":
			var esc := 1.0 if W > 30 else W / 34.0; var g: int = {"ermida": 1, "capela": 2 if int(b.get("m", 0)) else 1}.get(k, 2); var lg := clampf(W * 0.24, 4.6, 9.0); var tw := clampf(W * 0.11, 2.4, 4.2); var d := Igreja.receita(s, {torres = g, larg = lg, torre = tw, fundo = maxf(7.0, P - 11.0), h = clampf(W * 0.33, 6.6, 12.5) * lerpf(1.0, 1.0, esc), conserva = r.randf_range(0.75, 0.97)}); return {classe = Igreja, d = d, w = lg + tw * g, p = d.fundo + 8.0, h = d.h + 8.0}
		"predio", "predio_antigo", "publico_moderno" when pav > 3 or f == "publico_moderno":
			if f == "predio_antigo": return _comum(b, info, par, cob, r, s, W, P, mini(pav, 8), f)
			var n := maxi(3, int((minf(W, 26.0) - 0.4) / 3.8)); var mod := (minf(W, 26.0) - 0.6) / n; var cols: Array = um.call(Predio.PADROES); var c2 := []; for i in n: c2.append(cols[i * cols.size() / n])
			if par == "vidro_alto": c2.fill("pele"); par = "granito"
			if par in ["madeira", "musgo", "metal"]: par = "concreto"
			var pv := pav if k in ["casa", "venda"] else {"edificio": 20, "centro": 12, "regional": 7, "conjunto": 8, "shopping": 3, "polotec": 5, "defesac": 3}.get(k, 5) as int
			var fx := {pav = maxi(1, pv - 1), mod = mod, cols = c2, rev = par, d = minf(P, 18.0) - 0.4, prof = r.randf_range(0.9, 1.3), forma = "degrau" if n > 4 and r.randf() < 0.5 else "caixa", terreo = "lojas" if k == "venda" or r.randf() < 0.4 else "saguao", curva = b.get("mod", "") == "Torre com varandas redondas"}
			if par in Predio.CORES: fx.cor = Color(um.call(Predio.CORES[par]))
			var d := Predio.receita(s, fx); return {classe = Predio, d = d, w = d.w, p = d.d, h = 4.6 + d.pav * d.pe + 4.0}
	return _comum(b, info, par, cob, r, s, W, P, pav, f)

static func _renovado(k: String, s: int, r: RandomNumberGenerator, W: float, P: float) -> Dictionary:
	var L2 := minf(W * 0.94, 34.0); var n := maxi(3, int(L2 / 3.7)); var c := []; var vidro := r.randf() < 0.45; for i in n: c.append("pele" if vidro else ("janela" if i % 3 != 1 else "cego"))
	var rev: String = "granito" if vidro else ["concreto", "travertino", "revestimento"][r.randi() % 3]; var d := Predio.receita(s, {pav = {"hospital": 4, "prefeitura": 4, "universidade": 3, "faculdade": 3, "forum": 3}.get(k, 2) as int, mod = L2 / n, cols = c, rev = rev, rev2 = "concreto", d = minf(P * 0.8, 17.0), forma = "caixa", terreo = "saguao", desalinho = false, curva = false, prof = 0.6}); return {classe = Predio, d = d, w = d.w, p = d.d, h = 4.6 + d.pav * d.pe + 3.0}

## Prédio com desenho próprio: ver publicos.gd e obras.gd
static func _publico(b: Dictionary, k: String, par: String, cob: String, s: int, r: RandomNumberGenerator, W: float, P: float) -> Dictionary:
	var um := func(a: Array): return a[r.randi() % a.size()]
	var ano := int(b.y); var mold: String = um.call(["#f5f0e4", "#efe6d2", "#e2d8c8"]); if par not in ["reboco", "reboco_rustico", "parede"]: par = "reboco"
	var d := {k = k, semente = s, w = W, d = P, ano = ano, nv = int(b.get("m", 0)), pav = 1, hp = 4.0, par = par, cor = Color(um.call(["#f1e8d4", "#efdcae", "#e9d2b4", "#dfe3dc", "#e8c9b0", "#cfdada", "#f4efe2", "#e6d6a8"])), conserva = r.randf_range(0.7, 0.97), cob = "telha", corcob = Color.WHITE, teto = "quatro", inc = r.randf_range(0.46, 0.56), esq = Color(um.call(Casario.ESQUADRIAS)), mold = Color(mold), arco = 0.3 if r.randf() < 0.6 else 0.0, antiga = ano < 1948, moderna = ano >= 1948, escuro = r.randf() < 0.5, base = "", caixa = false, plat = 0.8, folhas = false}
	if b.has("mod"): d.mod = b.mod
	if b.has("nc"): d.nc = int(b.nc)
	if b.has("av"): d.av = int(b.av) # forte avariado por canhões
	if b.has("cri"): d.cri = b.cri
	return {classe = Publicos, d = d, w = W, p = P, h = float(Publicos.ALTURA.get(k, 11.0))}

static func _comum(b: Dictionary, _info: Dictionary, par: String, cob: String, r: RandomNumberGenerator, s: int, W: float, P: float, pav: int, f: String) -> Dictionary:
	var um := func(a: Array): return a[r.randi() % a.size()]
	var k: String = b.k; var ano := int(b.y); var grande := W > 13.0
	var d := {semente = s, w = minf(W, 11.4) * r.randf_range(0.74, 0.96), d = minf(P, 10.0) * r.randf_range(0.8, 0.98), pav = mini(pav, 3), hp = 3.0, par = par, cor = Color(um.call(Comum.TINTAS)), conserva = r.randf_range(0.6, 0.95), cob = cob, corcob = Color.WHITE, teto = um.call(["duas", "duas", "quatro"]), inc = r.randf_range(0.42, 0.58), passo = r.randf_range(2.2, 2.9), porta = -1, lporta = 1.0, jan = 0.92, ljan = r.randf_range(1.0, 1.3), arco = 0.0, antiga = ano < 1930, escuro = r.randf() < 0.5, esq = Color(um.call(Casario.ESQUADRIAS)), mold = Color(um.call(["#f5f0e4", "#e6dcc8", "#c9b48a"])), loja = false, toldo = false, alpendre = 0.0, colunas = false, cimalha = false, colada = false, base = "", caixa = false, extras = []}
	match f:
		"rural": d.alpendre = r.randf_range(1.6, 2.4) if r.randf() < 0.7 else 0.0; d.hp = 3.1; d.w *= 1.02; d.antiga = ano < 1950; d.conserva = r.randf_range(0.45, 0.85); if r.randf() < 0.5: d.extras.append("cerca")
		"popular": d.w *= r.randf_range(0.72, 0.95); d.hp = 2.7; d.conserva = r.randf_range(0.2, 0.65); d.jan = 0.7; d.ljan = 0.95; d.teto = "laje" if cob == "concreto" else um.call(["meia", "duas", "meia"]); d.inc = 0.3; d.caixa = true; d.plat = 0.35; d.cor = Color(um.call(Comum.FORTES if r.randf() < 0.45 else Comum.TINTAS)); d.pav = mini(pav, 4); d.antiga = false; if ano < 1900: d.cob = "palha" if r.randf() < 0.4 else cob
		"bairro": d.cor = Color(um.call(Comum.TINTAS if r.randf() < 0.7 else Comum.FORTES)); d.teto = um.call(["frente", "duas", "quatro", "quatro"]); d.alpendre = 1.8 if r.randf() < 0.45 else 0.0; d.antiga = ano < 1945; if ano > 1965 and r.randf() < 0.6: d.extras.append("garagem")
		"moderna": d.teto = "laje" if cob != "telha" else "duas"; d.antiga = false; d.ljan = r.randf_range(1.8, 2.6); d.passo = 3.0; d.hp = 3.2; d.escuro = true; if par == "vidro_alto": d.par = "concreto"; d.jan = 1.0; d.ljan = 2.9
		"palacete": d.hp = 4.2; d.pav = clampi(pav, 2, 3); d.w = minf(W, 11.6); d.teto = "quatro"; d.inc = 0.75 if cob == "ardosia" else 0.5; d.cimalha = true; d.arco = 0.2; d.antiga = true; d.base = "cantaria"
		"predio_antigo": d.pav = pav; d.hp = 3.7; d.w = minf(W, 11.8); d.d = minf(P, 10.6); d.teto = "laje"; d.cimalha = true; d.antiga = true; d.arco = 0.14 if ano < 1922 else 0.0; d.colada = true; d.loja = k == "venda"; d.plat = 1.2; d.passo = 2.1
		"loja": d.loja = true; d.toldo = r.randf() < 0.6; d.hp = 3.6; d.w = minf(W, 11.7) * r.randf_range(0.9, 1.0); d.teto = "laje" if cob in ["concreto", "grama", "metal"] else "duas"; d.passo = 3.0; d.plat = 1.1; d.pav = mini(pav, 4); d.colada = true; d.cor = Color(um.call(Comum.TINTAS + Comum.FORTES)); d.antiga = ano < 1925
		"galpao": d.w = minf(W * 0.9, 26.0); d.d = minf(P * 0.86, 22.0); d.pav = 1; d.hp = clampf(d.w * 0.34, 3.8, 7.0); d.teto = "frente"; d.inc = 0.42; d.passo = 3.4; d.lporta = 2.8; d.jan = 0.7; d.antiga = false; d.extras.append_array(["silo"] if k == "silo" else []); if k == "fabrica" or k == "usina" or (k == "oficina" and par == "tijolo_velho" and ano > 1870): d.extras.append("chamine")
		"publico_antigo", "publico_classico": d.w = minf(W * 0.88, 34.0); d.d = minf(P * 0.72, 18.0); d.pav = 2 if grande else mini(2, 1 + r.randi() % 2); d.hp = 4.3; d.teto = "quatro"; d.inc = 0.5; d.cimalha = true; d.arco = 0.2 if ano < 1900 else 0.0; d.base = "pedra"; d.passo = 2.7; d.antiga = ano < 1945; d.lporta = 1.5; d.porta = int(d.w / 2.7 / 2); d.colunas = f == "publico_classico" and W > 20; if k in ["camara", "prefeitura", "estacao", "correio"]: d.extras.append("torre")
		"transporte": d.w = minf(W * 0.92, 44.0); d.d = minf(P * 0.7, 18.0); d.pav = 1; d.hp = 6.5; d.teto = "laje" if cob == "concreto" else "duas"; d.inc = 0.35; d.passo = 3.6; d.ljan = 2.4; d.lporta = 2.6; d.antiga = ano < 1920; d.arco = 0.6 if d.antiga else 0.0; if k == "estacao": d.extras.append("torre")
		"fortificacao": d.w = maxf(7.0, W * 0.5); d.d = maxf(6.0, P * 0.42); d.pav = 1; d.hp = 4.0; d.teto = "quatro"; d.antiga = true; if W > 20: d.extras.append("muralha"); d.wm = W * 0.9; d.pm = P * 0.9
		"engenharia": d.w = minf(W * 0.42, 14.0); d.d = minf(P * 0.4, 10.0); d.pav = 1; d.hp = 3.8; d.teto = "laje"; d.antiga = false; d.extras.append_array(["antena"] if k == "tvtorre" else (["tanque"] if k in ["esgoto", "eta", "reservat", "captacao"] else []))
		"obra_de_pedra": d.w = minf(W * 0.6, 14.0); d.d = minf(P * 0.5, 9.0); d.pav = 1; d.hp = 3.4; d.teto = "quatro"; d.jan = 0.0; d.antiga = true
		"esporte": d.w = minf(W * 0.9, 54.0); d.d = 9.0; d.pav = 1; d.hp = 6.0; d.teto = "meia"; d.antiga = false; d.inc = 0.3; d.cob = "metal"
	if b.has("hs"): d.conserva = maxf(d.conserva, 0.8)
	if f in ["rural", "popular", "bairro", "moderna", "loja"] and b.has("mod"): # modelos com desenho próprio
		d.mod = b.mod; d.ano = ano; d.alpendre = 0.0; d.w = minf(W, 11.7) * r.randf_range(0.9, 1.0); d.d = minf(P, 10.4) * r.randf_range(0.92, 1.0); d.pav = mini(pav, 4); if f == "popular": d.conserva = r.randf_range(0.35, 0.8)
		return {classe = Casas, d = d, w = d.w, p = d.d, h = d.pav * 3.2 + 4.0}
	var we: float = maxf(d.w, d.get("wm", 0.0)); return {classe = Comum, d = d, w = we, p = maxf(d.d + d.alpendre, d.get("pm", 0.0)), h = d.pav * d.hp + 3.0}

## Caixa simples para ver de muito longe: poucas faces, janelas desenhadas pelo material
static func simples(m: Malha, r: Dictionary, moderno: bool) -> void:
	if r.classe == Capelinha or r.classe == Ruina: r.classe.constroi(m, r.d.merged({longe = true}, true)); return
	var d: Dictionary = r.d; var w: float = d.get("w", r.w); var p: float = d.d if d.has("d") else r.p; var H: float; var c := Color("#e6ddcb"); var tel := "telha"; var hc := 0.0
	if r.classe == Casario: H = Casario.altura(d); c = d.cor if d.parede.begins_with("reboco") else Color({"azulejo": "#dfe3e6", "tijolo_velho": "#a05c42", "pedra": "#a39478"}.get(d.parede, "#d9cdb8")); hc = p / 2 * Casario.AGUA * (0.6 if d.topo == "platibanda" else 1.0)
	elif r.classe == Predio: H = 4.6 + d.pav * d.pe; c = Color({"tijolo": "#b8694c", "concreto": "#b9b6ae", "revestimento": "#c0b6a4", "travertino": "#e0d0b0", "granito": "#b5afa8", "cantaria": "#cdbfa8"}.get(d.rev, "#ffffff")) if d.rev not in ["parede", "pastilha"] else d.cor
	elif r.classe == Igreja: H = d.h; c = d.cor; hc = w * 0.3; w = d.larg + d.torre * d.torres; p = d.fundo
	else: H = d.pav * d.hp; c = d.cor if d.par in ["reboco", "reboco_rustico", "parede", "tabua_pintada", "pastilha", "descascado"] else Color({"tijolo": "#b8694c", "tijolo_velho": "#a05c42", "taipa": "#c8a262", "tabua": "#7d5f45", "bloco": "#bd7850", "pedra": "#a39478", "zinco": "#a9adae", "zinco_velho": "#9a5a35"}.get(d.par, "#c9c2b4")); hc = 0.0 if d.teto == "laje" else minf(w, p) / 2 * d.inc; tel = d.cob
	var g := fmod(absf(sin(float(d.get("semente", 1)) * 12.9898)) * 43758.5, 1.0); c = Color.from_hsv(fmod(c.h + (g - 0.5) * 0.035 + 1.0, 1.0), c.s * (0.75 + g * 0.5), clampf(c.v * (0.80 + fmod(g * 7.0, 1.0) * 0.26), 0.0, 1.0))
	c.a = (1.0 if r.classe == Predio and "pele" in d.cols else 0.7) if moderno else 0.3
	m.caixa("fachada", Vector3(0, -1.5, -p / 2), Vector3(w, H + 1.5, p), c, "fdet"); var b := 0.4; var y := H - 0.15; var cc := Color(0.92, 0.84, 0.8, 0.8) if tel == "telha" else Color.WHITE
	if hc <= 0.0: m.quad("concreto", Vector3(-w / 2, H, 0), Vector3(w / 2, H, 0), Vector3(w / 2, H, -p), Vector3(-w / 2, H, -p), Color(0.8, 0.79, 0.77)); return
	m.quad(tel, Vector3(-w / 2 - 0.1, y, b), Vector3(w / 2 + 0.1, y, b), Vector3(w / 2 + 0.1, H + hc, -p / 2), Vector3(-w / 2 - 0.1, H + hc, -p / 2), cc); m.quad(tel, Vector3(w / 2 + 0.1, y, -p - b), Vector3(-w / 2 - 0.1, y, -p - b), Vector3(-w / 2 - 0.1, H + hc, -p / 2), Vector3(w / 2 + 0.1, H + hc, -p / 2), cc); c.a = 0.3
	for s in [-1, 1]: m.tri("cal", Vector3(s * w / 2, H, 0), Vector3(s * w / 2, H, -p), Vector3(s * w / 2, H + hc, -p / 2), Vector3(s, 0, 0), Color(c, 0.8))
	if r.classe == Igreja: for s in ([-1, 1] if d.torres == 2 else [1]): var o := Vector3(s * (w - d.torre) / 2, 0, -d.torre / 2); m.caixa("cal", o + Vector3(0, H, 0.15), Vector3(d.torre, 4.6, d.torre), Color(d.cor, 0.8), "fdetc"); m.torno("cal", o + Vector3(0, H + 4.6, 0.15), [Vector2(d.torre * 0.46, 0), Vector2(d.torre * 0.3, d.torre * 0.5), Vector2(0, d.torre)], 6, Color(d.cor, 0.9))

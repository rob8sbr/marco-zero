class_name Colonia
## Os primeiros tempos: enquanto a praça é um largo de terra, tudo é de pau, barro e palha. A marca "rs" vem das regras.
## Casa, venda, oficina e cais de pescadores. Lote de z = 0 (rua) a z = -P (fundo), centrado em x.
static func de(b: Dictionary, tam: Vector2) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = int(b.id) * 131 + 5; var k: String = b.k; var d := {k = k, sem = r.randi() % 100000, et = 2 if r.randf() < 0.62 else 1, v = [0, 1, 0, 1, 2][r.randi() % 5], venda = k != "casa", x = 0.0, giro = r.randf_range(-0.05, 0.05), tp = ""}
	if d.et == 1: d.v = r.randi() % 4
	elif d.v == 2: d.v = 0 # telha só depois da praça de pedra
	d.tp = str(b.get("tp", "")) if k == "oficina" else ("venda" if k == "venda" else ("pesca" if b.has("pe") or k == "pesca" else ("roca" if b.has("ru") else "")))
	if k == "pesca": d.et = 1; d.v = 2; d.W = tam.x; d.P = tam.y
	d.w = minf(r.randf_range(5.6, 7.4), tam.x - 2.6); d.p = minf(r.randf_range(4.4, 5.8), tam.y - 1.0); d.h = r.randf_range(2.2, 2.6)
	return {classe = Colonia, d = d, w = d.w if k != "pesca" else tam.x, p = d.p if k != "pesca" else tam.y, h = d.h * 1.8}
static func constroi(m: Malha, d: Dictionary) -> void:
	var r := RandomNumberGenerator.new(); r.seed = d.sem; var T0 := m.T; var lg: bool = d.get("longe", false); var longe: bool = d.get("caixao", false)
	if d.k == "pesca": _cais(m, d, r, lg, longe); m.T = T0; return
	m.T = T0 * Transform3D(Basis(Vector3.UP, d.giro), Vector3(0, 0, -d.p / 2))
	if d.et == 1: Ranchos._cabana(m, d, r, lg)
	else: Ranchos._casebre(m, d, r, lg)
	m.T = T0; if longe: return
	if d.tp != "": Oficio.coisas(m, d.tp, d.w, d.p, r, lg)
	elif not lg: Ranchos._tralha(m, d, r)
	m.T = T0
static func _cais(m: Malha, d: Dictionary, r: RandomNumberGenerator, lg: bool, longe: bool) -> void: # rancho de palha aberto para a água, canoa puxada e trapiche de paus
	var T := m.T; var W: float = d.W; var P: float = d.P; Obras._trap({m = m, d = d, lg = lg, cx = longe}); m.T = T
	m.quad("areia", Vector3(-W / 2, 0.05, 0), Vector3(W / 2, 0.05, 0), Vector3(W / 2, 0.05, -P), Vector3(-W / 2, 0.05, -P), Color(0.95, 0.88, 0.76))
	m.T = T * Transform3D(Basis.IDENTITY, Vector3(-W * 0.14, 0, -P * 0.5)); var w := W * 0.56; var p := P * 0.46
	for q in [-w / 2, 0.0, w / 2]: for z in [-p / 2, p / 2]: m.barra("tronco", Vector3(q, 0, z), Vector3(q, 2.4, z), 0.15, Oficio.PAU)
	m.caixa("tabua", Vector3(-w * 0.26, 0, -p * 0.1), Vector3(w * 0.44, 2.2, p * 0.7), Color(0.80, 0.68, 0.56), "fdet"); Ranchos.palha(m, w, p, 2.4, p * 0.42, r, lg, 0.5); if not longe: Ranchos._porta(m, -w * 0.26, p * 0.25 + 0.06, r, true)
	m.T = T; if longe: return
	m.T = T * Transform3D(Basis.IDENTITY, Vector3(W * 0.02, 0, -P * 0.16)); Oficio.coisas(m, "pesca", W * 0.56, P * 0.5, r, lg, 1.0); m.T = T

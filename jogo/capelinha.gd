class_name Capelinha
## A ermida dos primeiros tempos: capelinha de madeira, coberta de palha ou de tabuinhas. Vira construção de pedra quando o largo chega ao nível 3 (campo "md" das regras).
static func de(b: Dictionary, tam: Vector2) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = int(b.id) * 131 + 7; var d := {sem = r.randi() % 100000, w = minf(r.randf_range(3.6, 4.2), tam.x), p = minf(r.randf_range(5.0, 6.0), tam.y), h = r.randf_range(2.3, 2.6), palha = r.randf() < 0.5, sino = r.randf() < 0.6}
	return {classe = Capelinha, d = d, w = d.w, p = d.p, h = 5.2}
static func constroi(m: Malha, d: Dictionary) -> void:
	var r := RandomNumberGenerator.new(); r.seed = d.sem; var T0 := m.T; var lg: bool = d.get("longe", false); m.T = T0 * Transform3D(Basis(), Vector3(0, 0, -d.p / 2 - 1.2)); var w: float = d.w; var p: float = d.p; var h: float = d.h; var a := w * 0.72; var c := Color(0.80, 0.64, 0.47) * r.randf_range(0.88, 1.05); c.a = 1.0; var esc := c * Color(0.66, 0.64, 0.62)
	m.caixa("tabua", Vector3(0, 0.25, 0), Vector3(w - 0.08, h - 0.25, p - 0.08), esc, "fdet"); m.caixa("pedra", Vector3(0, -0.3, 0), Vector3(w + 0.2, 0.55, p + 0.2), Color(0.8, 0.77, 0.72), "fdetc")
	for l in [1.0, -1.0]: m.tri("tora", Vector3(-w / 2 * l, h, p / 2 * l), Vector3(w / 2 * l, h, p / 2 * l), Vector3(0, h + a, p / 2 * l), Vector3(0, 0, l), c * Color(0.86, 0.86, 0.86))
	if not lg: # tábuas em pé, com mata-junta
		var e := 0.30
		for l in [1.0, -1.0]:
			for k in int(w / e) + 1: var x := minf(-w / 2 + k * e, w / 2); m.barra("tora", Vector3(x, 0.2, p / 2 * l), Vector3(x, h + a * (1.0 - absf(x) / (w / 2)) - 0.04, p / 2 * l), e * 0.92, c * r.randf_range(0.82, 1.08), 0.07)
			for k in int(p / e) + 1: var z := minf(-p / 2 + k * e, p / 2); m.barra("tora", Vector3(w / 2 * l, 0.2, z), Vector3(w / 2 * l, h, z), e * 0.92, c * r.randf_range(0.82, 1.08), 0.07)
	else: m.caixa("tora", Vector3(0, 0.2, 0), Vector3(w, h - 0.2, p), c, "fdet")
	# telhado de duas águas, com a cumeeira no sentido do comprimento
	var W := w / 2 + 0.42; var Z := p / 2 + 0.40; var ny := h - 0.42 * a / (w / 2); var ct := Color(0.80, 0.73, 0.58) if d.palha else Color(0.52, 0.47, 0.43); var mt := "palha" if d.palha else "tora"; var n := 1 if lg else 5
	for l in [1.0, -1.0]:
		for k in n: # camadas de baixo para cima
			var u := float(k) / n; var v := minf(1.0, float(k + 1) / n + (0.06 if k < n - 1 else 0.0)); var xa: float = W * (1 - u) * l; var xb: float = W * (1 - v) * l; var ya := lerpf(ny, h + a, u) + 0.16; var yb := lerpf(ny, h + a, v) + 0.11; var cc := ct * (0.86 + 0.05 * k); cc.a = 1.0
			var P := [Vector3(xa, ya, Z), Vector3(xa, ya, -Z), Vector3(xb, yb, -Z), Vector3(xb, yb, Z)]; if l < 0: P = [P[1], P[0], P[3], P[2]]
			m.quad(mt, P[0], P[1], P[2], P[3], cc); var f := Vector3(0, -0.13, 0); m.quad(mt, P[0] + f, P[1] + f, P[1], P[0], cc * Color(0.7, 0.7, 0.7))
		for z in [Z, -Z]: m.barra("tora", Vector3(W * l, ny + 0.06, z), Vector3(0, h + a + 0.08, z), 0.16, esc, 0.10)
	m.barra(mt, Vector3(0, h + a + 0.16, -Z), Vector3(0, h + a + 0.16, Z), 0.26, ct * Color(0.92, 0.92, 0.92), 0.16)
	# porta, óculo, cruz e degraus
	var F := p / 2 + 0.06; m.caixa("tora", Vector3(0, 0.22, F), Vector3(1.42, 2.05, 0.10), c * Color(1.15, 1.12, 1.05)); m.caixa("tabua", Vector3(0, 0.25, F + 0.04), Vector3(1.10, 1.82, 0.08), Color(0.42, 0.22, 0.14)); m.caixa("tabua", Vector3(0, 0.25, F + 0.085), Vector3(0.05, 1.82, 0.03), Color(0.16, 0.10, 0.07))
	for x in [-0.55, 0.55]: m.caixa("tabua", Vector3(x * 0.5, 0.75, F + 0.09), Vector3(0.40, 0.07, 0.03), Color(0.2, 0.17, 0.15)); m.caixa("tabua", Vector3(x * 0.5, 1.6, F + 0.09), Vector3(0.40, 0.07, 0.03), Color(0.2, 0.17, 0.15))
	m.caixa("tabua", Vector3(0, h + a * 0.22, F), Vector3(0.44, 0.44, 0.08), Color(0.08, 0.06, 0.05)); for q in [Vector3(0.44, 0.06, 0.12), Vector3(0.06, 0.44, 0.12)]: m.caixa("tora", Vector3(0, h + a * 0.22 + 0.22 - q.y / 2, F + 0.02), q, c)
	var y := h + a + 0.2; m.caixa("tora", Vector3(0, y, p / 2 + 0.15), Vector3(0.11, 1.15, 0.11), c * Color(1.1, 1.05, 1.0)); m.caixa("tora", Vector3(0, y + 0.70, p / 2 + 0.15), Vector3(0.66, 0.11, 0.11), c * Color(1.1, 1.05, 1.0))
	for k in 2: m.caixa("pedra", Vector3(0, -0.12 + k * 0.14, F + 0.75 - k * 0.32), Vector3(1.9 - k * 0.3, 0.16, 0.5), Color(0.85, 0.82, 0.76))
	for l in [1.0, -1.0]: m.caixa("tabua", Vector3((w / 2 + 0.05) * l, 1.15, -0.2), Vector3(0.08, 0.85, 0.62), Color(0.42, 0.22, 0.14))
	if lg: m.T = T0; return
	if d.sino: # sino num cavalete ao lado
		var x := w / 2 + 1.35; for l in [1.0, -1.0]: m.barra("tora", Vector3(x + 0.55 * l, 0, F - 0.9), Vector3(x + 0.42 * l, 2.5, F - 0.9), 0.15, c)
		m.barra("tora", Vector3(x - 0.7, 2.5, F - 0.9), Vector3(x + 0.7, 2.5, F - 0.9), 0.15, c); m.torno("ferro", Vector3(x, 1.85, F - 0.9), [Vector2(0.0, 0.0), Vector2(0.27, 0.0), Vector2(0.20, 0.20), Vector2(0.15, 0.42), Vector2(0.0, 0.5)], 10, Color(0.55, 0.42, 0.18))
	for l in [1.0, -1.0]: m.caixa("tora", Vector3(-w / 2 - 1.0, 0, 1.0 + l * 0.0), Vector3(0.09, 1.0, 0.09), c); m.caixa("tora", Vector3(-w / 2 - 1.0, 0.62, 1.0), Vector3(0.52, 0.09, 0.09), c)
	m.T = T0

class_name Ruina
## O que sobra de um prédio: paredes quebradas, vãos vazios, entulho, vigas caídas e mato. As regras mandam k = "ruina" e rk = o que havia ali.
const TEMPLO := ["ermida", "capela", "igreja", "catedral", "convento", "colegio"]
const SEM_PAREDE := ["poco", "chafariz", "lavadouro", "fossa", "feira", "madeireira", "caca", "farinha", "pesca", "rancho", "curral", "mulas"]
static func de(b: Dictionary, tam: Vector2) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = int(b.id) * 173 + int(b.i); var k: String = b.get("rk", "casa"); var priv: bool = k in ["casa", "venda", "oficina", "fabrica"]; var l := int(b.get("l", 1))
	var w := minf(tam.x, 10.5) * r.randf_range(0.76, 0.92) if priv else minf(tam.x * 0.82, 34.0); var p := minf(tam.y, 10.0) * r.randf_range(0.8, 0.95) if priv else minf(tam.y * 0.74, 24.0); var tm := k in TEMPLO
	var h := 3.4 + 3.1 * clampi(l - 1, 0, 3) if priv else (minf(4.4 + w * 0.13, 8.4) if tm else (4.2 if w < 12.0 else 6.6)); if k in SEM_PAREDE: h = 1.7
	var ano := int(b.y); var mat: String = ["pedra", "tijolo_velho", "descascado"][r.randi() % 3] if ano < 1930 else ["tijolo", "concreto", "descascado"][r.randi() % 3]; if priv and ano < 1850 and l < 2: mat = ["taipa", "descascado", "pedra"][r.randi() % 3]
	return {classe = Ruina, d = {sem = r.randi() % 100000, w = w, p = p, h = h, mat = mat, templo = tm and w > 5.0, vaos = h > 2.0, limpa = b.has("pt")}, w = w + 0.6, p = p + 0.6, h = h * 1.5}

static func constroi(m: Malha, d: Dictionary) -> void:
	var r := RandomNumberGenerator.new(); r.seed = d.sem; var lg: bool = d.get("longe", false); var w: float = d.w; var p: float = d.p; var h: float = d.h; var mat: String = d.mat; var T0 := m.T; var e := 0.46; var cor := Color(0.86, 0.83, 0.77, 0.3)
	var fase := r.randf() * 20.0; var dano := r.randf_range(0.34, 0.5); var quina := r.randi() % 4 # uma das quinas caiu quase toda
	m.caixa("terra", Vector3(0, -0.5, -p / 2 - 0.3), Vector3(w - 0.1, 0.58, p - 0.1), Color(0.82, 0.78, 0.7), "c")
	var Q := [[Vector3(-w / 2, 0, 0), Vector3(w / 2, 0, 0)], [Vector3(w / 2, 0, 0), Vector3(w / 2, 0, -p)], [Vector3(w / 2, 0, -p), Vector3(-w / 2, 0, -p)], [Vector3(-w / 2, 0, -p), Vector3(-w / 2, 0, 0)]]
	for l in 4:
		var a: Vector3 = Q[l][0]; var v: Vector3 = Q[l][1] - a; var L := v.length(); var n := maxi(3, int(L / (1.4 if lg else 0.36))); var s := L / n; m.T = T0 * Transform3D(Basis(Vector3.UP, atan2(-v.z, v.x)), a + Vector3(0, 0, -0.3)); var passo := L / maxi(1, roundi(L / 2.9)); var ia := h
		for i in n:
			var x := (i + 0.5) * s; var c0 := minf(x, L - x) / minf(L * 0.5, 5.0); var t := h * clampf(1.05 - dano * (0.55 + 0.75 * sin(x * 0.83 + l * 2.1 + fase) + 0.5 * sin(x * 2.3 + fase * 1.7)) * clampf(c0, 0.25, 1.0) + 0.05 * sin(x * 5.1 + fase) + 0.03 * sin(x * 11.7) + r.randf_range(-0.012, 0.012), 0.12, 1.05)
			var dq := minf(x if (l + 3) % 4 == quina else 99.0, L - x if l == quina else 99.0); t = minf(t, h * clampf(0.10 + dq * 0.15, 0.1, 1.1)) # cai perto da quina arruinada
			if d.vaos and not lg: # vãos: peitoril embaixo, verga em cima se a parede ainda chega lá
				var u := fposmod(x, passo) - passo / 2; var porta := l == 0 and absf(x - L / 2) < passo / 2; var meia := 0.75 if porta else 0.6; var feito := false
				var andar := 0.0
				while andar < h - 1.5 and not feito:
					if absf(u) < meia and t > andar + (0.1 if porta else 1.0):
						var alto := andar + 2.55; if not (porta and andar == 0.0): m.caixa(mat, Vector3(x, andar, 0), Vector3(s * 1.02, 1.0, e), cor)
						if t > alto + 0.2: m.caixa(mat, Vector3(x, alto, 0), Vector3(s * 1.02, minf(t, andar + 3.2) - alto, e), cor)
						if t < andar + 3.2: feito = true
					elif t > andar: m.caixa(mat, Vector3(x, andar, 0), Vector3(s * 1.02, minf(t, andar + 3.2) - andar, e), cor); feito = t <= andar + 3.2
					else: feito = true
					andar += 3.2
				if not feito and t > andar: m.caixa(mat, Vector3(x, andar, 0), Vector3(s * 1.02, t - andar, e), cor)
			else: m.caixa(mat, Vector3(x, 0, 0), Vector3(s * 1.02, t, e), cor)
			m.caixa("pedra", Vector3(x, -0.1, 0), Vector3(s * 1.02, 0.62, e + 0.14), Color(0.8, 0.78, 0.72), "fdetc")
			if not lg and r.randf() < 0.30 and t > 0.7: # hera descendo pela parede
				var T1 := m.T; for z in [e / 2 + 0.05, -e / 2 - 0.05]: if r.randf() < 0.7: m.T = T1 * Transform3D(Basis(Vector3.UP, 0.0 if z > 0 else PI), Vector3(x, t * r.randf_range(0.0, 0.45), z)); Casario.folha_quad(m, "folha_miuda", 1.0, Color(0.02, r.randf(), 0.9, 0.5), Vector2(r.randf_range(0.9, 1.7), minf(t * 0.7, r.randf_range(0.9, 2.4))))
				m.T = T1
	m.T = T0
	if d.templo: # o que resta da torre
		var a := clampf(w * 0.2, 1.8, 3.4); var x := w / 2 - a / 2; var H := h * r.randf_range(1.15, 1.45)
		for q in [Vector3(-1, 0, 1), Vector3(1, 0, 1), Vector3(-1, 0, -1), Vector3(1, 0, -1)]: m.caixa(mat, Vector3(x + q.x * a * 0.36, 0, -a / 2 + q.z * a * 0.36), Vector3(a * 0.3, H * r.randf_range(0.72, 1.0), a * 0.3), cor)
		m.caixa(mat, Vector3(x, 0, -a / 2), Vector3(a, h * 0.85, a), cor); m.caixa("pedra", Vector3(x, h * 0.85, -a / 2), Vector3(a + 0.2, 0.2, a + 0.2), Color(0.8, 0.77, 0.7))
	if lg: return
	var ar := w * p; for i in clampi(int(ar * 0.6), 24, 170): # entulho, mais junto da quina caída
		var c := Vector3((-0.42 if quina in [2, 3] else 0.42) * w, 0, (-0.12 if quina in [0, 3] else -0.88) * p) if r.randf() < 0.45 else Vector3(r.randf_range(-0.45, 0.45) * w, 0, -r.randf_range(0.05, 0.95) * p)
		var g := r.randf_range(0.2, 0.95); var o := c + Vector3(clampf(r.randfn(0, 1.0), -2, 2), r.randf_range(0.0, 0.12), clampf(r.randfn(0, 1.0), -2, 2)); m.T = T0 * Transform3D(Basis.from_euler(Vector3(r.randf_range(-0.5, 0.5), r.randf() * TAU, r.randf_range(-0.5, 0.5))), o)
		if r.randf() < 0.25: m.caixa("telha", Vector3.ZERO, Vector3(g * 1.7, 0.06, g * 1.3), Color(0.9, 0.82, 0.78))
		else: m.caixa(mat if r.randf() < 0.7 else "pedra", Vector3.ZERO, Vector3(g, g * r.randf_range(0.4, 0.8), g * r.randf_range(0.6, 1.1)), cor * Color(0.92, 0.92, 0.92))
	m.T = T0
	if d.vaos: for i in clampi(int(w / 4.5), 1, 5): # vigas do telhado, umas no lugar, outras caídas
		var x := lerpf(-w / 2 + 0.8, w / 2 - 0.8, r.randf()); var c := Color(1.0, 0.82, 0.62); m.barra("tabua", Vector3(x, 0.1, -r.randf_range(0.2, 0.5) * p), Vector3(clampf(x + r.randf_range(-4.5, 4.5), -w / 2 + 0.4, w / 2 - 0.4), h * r.randf_range(0.12, 0.6), -p * r.randf_range(0.75, 0.97)), 0.22, c)
	for i in clampi(int(ar * (0.10 if d.limpa else 0.45)), 8, 140): # mato por dentro e em volta
		var o := Vector3(r.randf_range(-0.55, 0.55) * w, 0.02, -r.randf_range(-0.06, 1.05) * p); var g := r.randf_range(0.5, 1.25); m.T = T0 * Transform3D(Basis(Vector3.UP, r.randf() * TAU), o); for q in 2: Casario.folha_quad(m, "folha_miuda", 1.0, Color(0.03, r.randf(), 0.95, 0.5), Vector2(g * 1.2, g)); m.T = m.T * Transform3D(Basis(Vector3.UP, PI / 2), Vector3.ZERO)
	m.T = T0
	if d.limpa: # ruína preservada: placa e grade baixa na frente
		m.caixa("ferro", Vector3(0, 0, 1.0), Vector3(0.08, 1.1, 0.08), Color(0.2, 0.2, 0.2)); m.caixa("madeira", Vector3(0, 1.0, 1.04), Vector3(1.1, 0.6, 0.06), Color(0.8, 0.7, 0.55))

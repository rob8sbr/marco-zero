class_name Passeio
## Passeio público: o jardim depois da evolução. Gradil de ferro com portão, alameda de palmeiras, coreto, lago com ponte, canteiros, bancos e lampiões.
## Ocupa um quadrado de duas por duas quadras (24 m); em terreno de outro tamanho, tudo encolhe junto. +z é o lado do portão.
const FE := Color("#1f3a30"); const H := 11.2
static func faz(no: Node3D, c: Vector2, lado: float, giro: float, arv: Array, sem: int) -> void:
	var r := RandomNumberGenerator.new(); r.seed = sem; var m := Malha.new(); var e := lado / 24.0; var B := Basis(Vector3.UP, giro)
	var P := func(x: float, z: float, y := 0.0) -> Vector3: var o := B * Vector3(x * e, 0, z * e); return Vector3(c.x + o.x, Mapa.altura(c.x + o.x, c.y + o.z) + y, c.y + o.z)
	var poe := func(x: float, z: float, g := 0.0, s := 1.0) -> void: m.T = Transform3D(B * Basis(Vector3.UP, g).scaled(Vector3.ONE * s * e), P.call(x, z))
	var v2 := func(x: float, z: float) -> Vector2: var q: Vector3 = P.call(x, z); return Vector2(q.x, q.z)
	# caminhos de saibro: alameda do portão ao coreto, volta do coreto e volta do lago
	var S := Color(1.16, 1.06, 0.9); Cidade.faixa(m, "terra", v2.call(0, H), v2.call(0, 0.2), 3.2 * e, 0.07, S)
	_volta(m, v2, 0.0, -3.6, 5.3, 5.3, 1.7 * e, S); _volta(m, v2, 6.2, 5.0, 4.5, 4.1, 1.3 * e, S); _volta(m, v2, -6.2, 5.0, 4.5, 4.1, 1.3 * e, S); Cidade.faixa(m, "terra", v2.call(-9.6, -9.4), v2.call(9.6, -9.4), 1.4 * e, 0.065, S); for s in [-1, 1]: Cidade.faixa(m, "terra", v2.call(s * 9.6, -9.4), v2.call(s * 9.6, 1.4), 1.4 * e, 0.068, S)
	poe.call(0.0, -3.6); Praca._coreto(m)
	# lago de borda irregular, com pedras, ponte em arco e cisnes
	var L := []; for k in 20: var a := TAU * k / 20; L.append(Vector2(6.2 + cos(a) * (3.1 + 0.35 * sin(a * 3.0 + sem)), 5.0 + sin(a) * (2.6 + 0.3 * cos(a * 2.0 + sem))))
	var yl: float = P.call(6.2, 5.0).y + 0.14; m.T = Transform3D.IDENTITY
	for k in 20:
		var a: Vector2 = L[k]; var b: Vector2 = L[(k + 1) % 20]; var q: Vector3 = P.call(a.x, a.y); var t: Vector3 = P.call(b.x, b.y); var o: Vector3 = P.call(6.2, 5.0); q.y = yl; t.y = yl; o.y = yl; m.tri("espelho", o, q, t, Vector3.UP, Color.WHITE)
		m.torno("rocha", q - Vector3(0, 0.25, 0), [Vector2(0.34, 0), Vector2(0.4 + r.randf() * 0.12, 0.28), Vector2(0.2, 0.46 + r.randf() * 0.14), Vector2(0, 0.52)], 6, Color(1.7, 1.66, 1.6) * r.randf_range(0.85, 1.05)); var n: Vector3 = q.lerp(t, 0.5); m.torno("rocha", n - Vector3(0, 0.25, 0), [Vector2(0.3, 0), Vector2(0.34, 0.26), Vector2(0, 0.44)], 5, Color(1.6, 1.56, 1.5))
	for k in 9: # ponte em arco, atravessada no lago
		var f := func(t: float) -> Vector3: var q: Vector3 = P.call(6.2, lerpf(1.7, 8.3, t)); q.y = lerpf(P.call(6.2, 1.7).y, P.call(6.2, 8.3).y, t) + 0.12 + sin(t * PI) * 1.0; return q
		var q0: Vector3 = f.call(k / 9.0); var q1: Vector3 = f.call((k + 1) / 9.0); var w: Vector3 = B * Vector3(0.75 * e, 0, 0); m.quad("tabua", q0 - w, q0 + w, q1 + w, q1 - w, Color(1.05, 0.9, 0.74)) if (q0 + w - q0 + w).cross(q1 - q0).y > 0 else m.quad("tabua", q1 - w, q1 + w, q0 + w, q0 - w, Color(1.05, 0.9, 0.74))
		for s in [-1, 1]: m.barra("tabua_pintada", q0 + w * s + Vector3(0, 0.85, 0), q1 + w * s + Vector3(0, 0.85, 0), 0.08, Color("#a33c2c")); m.barra("tabua_pintada", q0 + w * s, q0 + w * s + Vector3(0, 0.85, 0), 0.07, Color("#a33c2c")); m.barra("tabua_pintada", q0 + w * s + Vector3(0, 0.05, 0), q1 + w * s + Vector3(0, 0.85, 0), 0.04, Color("#a33c2c"))
	for k in 3:
		var a := k * 2.2 + 0.6; var q: Vector3 = P.call(6.2 + cos(a) * 1.9, 5.0 + sin(a) * 1.3); q.y = yl; m.T = Transform3D(Basis(Vector3.UP, a * 2.0), q); var W := Color(0.96, 0.96, 0.94); m.barra("cal", Vector3(-0.3, 0.1, 0), Vector3(0.22, 0.12, 0), 0.26, W, 0.2); m.barra("cal", Vector3(0.2, 0.14, 0), Vector3(0.3, 0.5, 0), 0.06, W); m.barra("cal", Vector3(0.3, 0.5, 0), Vector3(0.44, 0.47, 0), 0.07, Color("#e0882c"))
	# canteiros de flores do outro lado, em roda, e duas bordaduras na alameda
	for k in 3:
		var R := [0.0, 1.3, 2.5][k] as float; var n := [1, 11, 20][k] as int; for j in n: var a := TAU * j / n; m.T = Transform3D.IDENTITY; var q: Vector3 = P.call(-6.2 + cos(a) * R, 5.0 + sin(a) * R * 0.9); var cf: Color = [Color("#f0e6d2"), Color("#c8402f"), Color("#e2b53a")][k]; m.torno("cal", q, [Vector2(0.3, 0), Vector2(0.42, 0.16), Vector2(0.24, 0.34), Vector2(0, 0.38)], 7, Color("#3f6a2e") if j % 4 == 3 else cf.darkened(r.randf() * 0.18))
	for s in [-1, 1]: for k in 9: m.T = Transform3D.IDENTITY; var q: Vector3 = P.call(s * 2.0, 2.6 + k * 0.95); m.torno("cal", q, [Vector2(0.26, 0), Vector2(0.34, 0.14), Vector2(0.18, 0.28), Vector2(0, 0.3)], 7, Color("#3f6a2e") if k % 2 else Color("#b04a86"))
	# bancos e lampiões
	for q in [[-2.5, 5.2, PI / 2], [2.5, 5.2, -PI / 2], [-2.5, 8.6, PI / 2], [2.5, 8.6, -PI / 2], [-6.6, -3.6, PI / 2], [6.6, -3.6, -PI / 2], [-3.6, -8.5, 0.0], [3.6, -8.5, 0.0]]: poe.call(q[0], q[1], q[2], 1.0); Praca._banco(m, "ferro")
	for q in [[-2.3, 10.2], [2.3, 10.2], [-2.3, 3.0], [2.3, 3.0], [-8.4, -8.0], [8.4, -8.0]]: m.T = Transform3D.IDENTITY; Ruas.poste_gas(m, P.call(q[0], q[1]))
	# gradil: mureta, lanças de ferro e pilares; portão aberto na frente
	m.T = Transform3D.IDENTITY; var K := [Vector2(1.9, H), Vector2(H, H), Vector2(H, -H), Vector2(-H, -H), Vector2(-H, H), Vector2(-1.9, H)]
	for k in 5:
		var a: Vector2 = K[k]; var b: Vector2 = K[k + 1]; var n := maxi(3, roundi(a.distance_to(b) / 2.3))
		for i in n:
			var u := a.lerp(b, float(i) / n); var w := a.lerp(b, float(i + 1) / n); var q: Vector3 = P.call(u.x, u.y); var t: Vector3 = P.call(w.x, w.y); m.barra("cantaria", q + Vector3(0, 0.18, 0), t + Vector3(0, 0.18, 0), 0.34, Color(0.94, 0.92, 0.87), 0.5)
			for y in [0.62, 1.75]: m.barra("ferro", q + Vector3(0, y, 0), t + Vector3(0, y, 0), 0.05, FE)
			for j in range(1, 10): var o := q.lerp(t, j / 10.0); m.barra("ferro", o + Vector3(0, 0.42, 0), o + Vector3(0, 2.02 if j % 2 else 1.88, 0), 0.032, FE)
			m.torno("cantaria", q - Vector3(0, 0.2, 0), [Vector2(0.3, 0), Vector2(0.3, 2.2), Vector2(0.38, 2.25), Vector2(0.38, 2.36), Vector2(0.14, 2.42), Vector2(0.22, 2.6), Vector2(0, 2.78)], 8, Color(0.95, 0.92, 0.86))
	for s in [-1, 1]: # pilares do portão, com vaso, e as folhas abertas para dentro
		var q: Vector3 = P.call(s * 1.9, H); m.torno("cantaria", q - Vector3(0, 0.2, 0), [Vector2(0.55, 0), Vector2(0.55, 0.6), Vector2(0.45, 0.68), Vector2(0.45, 3.1), Vector2(0.62, 3.2), Vector2(0.62, 3.4), Vector2(0.2, 3.46), Vector2(0.4, 3.9), Vector2(0.3, 4.1), Vector2(0, 4.14)], 4, Color(0.96, 0.93, 0.87))
		var t: Vector3 = P.call(s * 2.0, H - 1.7); for y in [0.25, 1.3, 2.3]: m.barra("ferro", q + Vector3(0, y, 0), t + Vector3(0, y, 0), 0.06, FE)
		for j in 9: var o := q.lerp(t, (j + 1) / 9.0); m.barra("ferro", o + Vector3(0, 0.15, 0), o + Vector3(0, 2.4 + 0.3 * sin(j * 0.35), 0), 0.035, FE)
	m.T = Transform3D.IDENTITY; var ar := 9; for j in ar: # arco do portão
		var f := func(t: float) -> Vector3: var q: Vector3 = P.call(lerpf(-1.9, 1.9, t), H); return Vector3(q.x, lerpf(P.call(-1.9, H).y, P.call(1.9, H).y, t) + 3.1 + sin(t * PI) * 0.9, q.z)
		m.barra("ferro", f.call(float(j) / ar), f.call(float(j + 1) / ar), 0.08, FE); m.barra("ferro", f.call(float(j) / ar) + Vector3(0, 0.35, 0), f.call(float(j + 1) / ar) + Vector3(0, 0.35, 0), 0.06, FE); m.barra("ferro", f.call(float(j) / ar), f.call(float(j + 1) / ar) + Vector3(0, 0.35, 0), 0.03, FE)
	var mi := MeshInstance3D.new(); mi.mesh = m.pronta(Materiais.de); mi.visibility_range_end = 700.0; no.add_child(mi)
	for s in [-1, 1]: for z in [10.0, 6.9, 3.8]: Praca._arv(no, arv, 6 + (s + 1) / 2, P.call(s * 3.4, z), 0.52 * e, r.randf() * TAU)
	for q in [[-9.0, -5.8, 0], [9.0, -6.2, 2], [-7.6, -10.1, 4], [7.4, -10.2, 5], [0.0, -10.3, 1], [-9.8, 9.6, 3], [9.9, 9.7, 4]]: Praca._arv(no, arv, q[2], P.call(q[0], q[1]), r.randf_range(0.46, 0.6) * e, r.randf() * TAU)
static func _volta(m: Malha, v2: Callable, x: float, z: float, rx: float, rz: float, w: float, c: Color) -> void:
	for k in 20: var a := TAU * k / 20; var b := TAU * (k + 1.15) / 20; Cidade.faixa(m, "terra", v2.call(x + cos(a) * rx, z + sin(a) * rz), v2.call(x + cos(b) * rx, z + sin(b) * rz), w, 0.072, c)

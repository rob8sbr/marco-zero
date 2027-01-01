class_name Colocar
extends Node3D
## Ajuda a colocar: o que foi escolhido segue o mouse, as áreas onde cabe ficam verdes, e o raio de ação aparece no chão.
var jogo: Node3D; var casa := MeshInstance3D.new(); var faixa := MeshInstance3D.new(); var fila := MeshInstance3D.new(); var M := {}; var tom := StandardMaterial3D.new(); var tf := StandardMaterial3D.new()
var raio := 0.0; var pediu := ""; var onde_i := -1; var sujo := true; var espera := false; var t := 0.0; var motivo := ""; var pino := -1; var ult_f := -1; var n_fila := -1; var giro := 0; var ga := 0.0; var fim := -1; var seta := MeshInstance3D.new(); var ult_prev := {}; var ts := StandardMaterial3D.new()

func _ready() -> void:
	ts.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ts.albedo_color = Color(1, 1, 1); ts.cull_mode = BaseMaterial3D.CULL_DISABLED; seta.material_override = ts; seta.visible = false
	for n in [casa, faixa, fila, seta]: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
	casa.visible = false; faixa.visible = false; tom.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; tom.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; casa.material_overlay = tom
	tf.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; tf.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; tf.vertex_color_use_as_albedo = true; tf.vertex_color_is_srgb = true; tf.cull_mode = BaseMaterial3D.CULL_DISABLED; faixa.material_override = tf
var alf := MultiMeshInstance3D.new()
func marcas(v: PackedByteArray, c: Array) -> void: # lente: um losango colorido acima de cada prédio, para os telhados não esconderem a cor
	if alf.get_parent() == null:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var e := SphereMesh.new(); e.radial_segments = 4; e.rings = 1; e.radius = 1.5; e.height = 3.8; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.vertex_color_use_as_albedo = true; e.material = mt; mm.mesh = e; alf.multimesh = mm; alf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(alf)
	var T := []
	if v.size() == Mapa.W * Mapa.H and not jogo.lente_chao(): for id in jogo.cid.pred: var b: Dictionary = jogo.cid.pred[id]; var q := v[int(b.i)]; if q and b.k != "roca": T.append([Transform3D(Basis(), jogo.cid.lugar(b).t * Vector3(0, minf(jogo.cid.receita(b).h, 60.0) + 2.4, -3.5)), Color(c[mini(q, c.size()) - 1])])
	alf.multimesh.instance_count = T.size(); for i in T.size(): alf.multimesh.set_instance_transform(i, T[i][0]); alf.multimesh.set_instance_color(i, T[i][1].srgb_to_linear())
func limpa() -> void: marcas(PackedByteArray(), []); some(); fila.mesh = null; n_fila = -1; pino = -1; ult_f = -1
func some() -> void: casa.visible = false; faixa.visible = false; seta.visible = false; jogo.ui.etiqueta(""); raio = 0.0; motivo = ""; pediu = ""; onde_i = -1; sujo = true; jogo.mapa.valido = PackedByteArray(); jogo.mapa.aneis([]); jogo.suja_capa = true
func ativa() -> bool: return jogo.em_jogo and (not jogo.fundada or (jogo.ferr == "obra" and jogo.zsub != "" and jogo.tem_linha == false) or jogo.ferr == "zona")

func _process(dt: float) -> void: # pede as áreas de novo quando muda a escolha, a cidade ou a vista
	if not jogo.em_jogo: return
	t -= dt; if t > 0.0 or espera: return
	t = 0.15
	if not ativa():
		if pediu != "": some()
		return
	var c := Mapa.quadra(jogo.cam.alvo); var ch: String = "fundar" if not jogo.fundada else jogo.ferr + jogo.zsub
	if c >= 0 and (ch != pediu or sujo or (onde_i >= 0 and maxi(absi(Mapa.X(c) - Mapa.X(onde_i)), absi(Mapa.Y(c) - Mapa.Y(onde_i))) > 16)): pediu = ch; onde_i = c; sujo = false; espera = true; jogo.manda({"c": "onde", "i": c, "gi": giro})
func chegou(m: Dictionary) -> void:
	espera = false; if not ativa(): return
	raio = float(m.r) * Mapa.L; motivo = m.e; jogo.mapa.valido = Marshalls.base64_to_raw(m.m) if m.m != "" else PackedByteArray(); jogo.suja_capa = true; if m.e != "": jogo.ui.pista(m.e, true)
	var ob: bool = jogo.ferr == "obra" and ult_prev.has("b") and casa.visible; _aneis(Mapa.meio(int(ult_prev.b)) if ob else Vector3.INF)
func _aneis(p: Vector3) -> void: # o novo em dourado; os semelhantes já construídos em azul
	var l := []; if raio <= 0.0: jogo.mapa.aneis([]); return
	if p != Vector3.INF: l.append([p, raio, 1.0])
	l.append_array(semelhantes(jogo.zsub, p if p != Vector3.INF else jogo.cam.alvo)); jogo.mapa.aneis(l)
func semelhantes(k: String, p: Vector3) -> Array:
	var o := []
	for id in jogo.cid.pred: var b: Dictionary = jogo.cid.pred[id]; if b.k == k and b.get("r", 0.0) > 0.0: o.append([Mapa.meio(int(b.i)), float(b.r) * Mapa.L, 0.0])
	o.sort_custom(func(a, b): return a[0].distance_squared_to(p) < b[0].distance_squared_to(p)); return o.slice(0, 22)
func escolhido(b: Dictionary) -> void: # prédio tocado no mapa: mostra o alcance dele e o dos iguais
	if ativa(): return
	if b.is_empty() or b.get("r", 0.0) <= 0.0: jogo.mapa.aneis([]); return
	var p := Mapa.meio(int(b.i)); var l := [[p, float(b.r) * Mapa.L, 1.0]]; l.append_array(semelhantes(b.k, p).filter(func(q): return q[0].distance_to(p) > 2.0)); jogo.mapa.aneis(l)

func previa(m: Dictionary) -> void: # resposta da posição sob o mouse
	var ruim: bool = m.e > 0; ult_prev = m; seta.visible = false; var txt := str(m.m)
	if m.has("p"): # via, muro, rede: a mesma linha que ficará no chão
		casa.visible = false; fim = int(m.fim); _fita(m.p, _largura(str(m.lg)), Color(1.0, 0.36, 0.22) if ruim else Color(1.0, 0.74, 0.18), str(m.lg) in ["pal", "muro", "dique", "cais"]); jogo.ui.etiqueta(txt, ruim); return
	faixa.visible = false
	if jogo.ferr != "obra" or jogo.tem_linha or jogo.zsub == "": casa.visible = false; jogo.ui.etiqueta(txt if jogo.ferr in ["zona", "dest"] and m.ok.size() > 1 else "", ruim); return
	var i := int(m.get("b", -1)); if i < 0: casa.visible = false; return
	var b := {"id": 7, "k": jogo.zsub, "i": i, "l": 1, "y": int(jogo.ultimo.get("ano", 1750)), "ob": 0, "m": 0, "f": 1}; if not ruim and m.ok.size() > 1: b.c = m.ok; if m.g is Array: b.g = m.g
	if b.k == "ermida" and int(jogo.ultimo.get("pn", 1)) < 3: b.md = 1
	_aneis(Mapa.meio(i)); tom.albedo_color = Color(1.0, 0.25, 0.15, 0.55) if ruim else Color(1.0, 0.85, 0.45, 0.28)
	if Cidade.VERDES.has(b.k): casa.visible = false; jogo.ui.etiqueta(txt, ruim); return
	jogo.ui.etiqueta(txt + ("" if ruim else "\nR gira"), ruim)
	var g: Dictionary = jogo.cid.lugar(b)
	if giro: ga = wrapf(_base(b, g) + giro * PI / 2, -PI, PI); b.erase("lugar"); b.ga = ga; g = jogo.cid.lugar(b)
	casa.mesh = _desenho(b, g.tam); casa.transform = g.t; casa.visible = true; _seta(g)
func _base(b: Dictionary, g: Dictionary) -> float: # rumo que o prédio teria sozinho; sem rua por perto, o do mapa
	var c := Mapa.meio(int(b.i)); return g.t.basis.get_euler().y if b.has("c") or jogo.cid._perto(Vector2(c.x, c.z), 27.0).has("n") else 0.0
func _seta(g: Dictionary) -> void: # aponta para onde fica a frente
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var P := [Vector3(-2.2, 0, 1.4), Vector3(2.2, 0, 1.4), Vector3(0, 0, 4.8)]
	for v in P: var w: Vector3 = g.t * v; w.y = Mapa.sobre(w.x, w.z) + 0.55; st.add_vertex(w)
	seta.mesh = st.commit(); seta.visible = true
func gira() -> void: # tecla R: um quarto de volta no que está sendo colocado, ou no prédio público escolhido no mapa
	if jogo.ferr == "obra" and jogo.zsub != "" and not jogo.tem_linha: giro = (giro + 1) % 4; sujo = true; jogo.risca_ult = []; jogo.som.toca("clique"); return
	var b: Dictionary = jogo.cid.pred.get(jogo.cid.ocupa.get(jogo.esc_i, -1), {}); if b.is_empty() or not jogo.ui.ficha.visible: return
	var g: Dictionary = jogo.cid.lugar(b); var q := absf(g.tam.x - g.tam.y) < 3.5 and not b.has("g") or not b.has("c")
	var a: float = _base(b, g) if not b.has("ga") else float(b.ga); jogo.som.toca("clique"); jogo.manda({"c": "gira", "id": b.id, "ga": wrapf(a + (PI / 2 if q else PI), -PI, PI)})
func _desenho(b: Dictionary, tam: Vector2) -> Mesh:
	var ch := "%s %d %d" % [b.k, int(tam.x), int(tam.y)]
	if not M.has(ch): var m := Malha.new(); var r: Dictionary = Familias.de(b, tam); r.classe.constroi(m, r.d.duplicate(true)); M[ch] = m.pronta(Materiais.de)
	return M[ch]
func funda(i: int) -> void: # o marco zero segue o mouse até ser fincado
	if i < 0 or i == ult_f: return
	ult_f = i; var c := Mapa.meio(i); if not M.has("marco"): var no := Praca.marco(); M["marco"] = no
	casa.mesh = M["marco"]; casa.transform = Transform3D(Basis(), c); casa.visible = true; var v: PackedByteArray = jogo.mapa.valido; var bom := v.size() > i and v[i] > 0; tom.albedo_color = Color(1.0, 0.85, 0.45, 0.25) if bom else Color(1.0, 0.25, 0.15, 0.55)
	jogo.mapa.previa = {}; jogo.mapa.previa_cor = Color("#ffd873") if bom else Color("#ff5a3c")
	for y in range(-2, 3): for x in range(-2, 3): jogo.mapa.previa[i + y * Mapa.W + x] = 1
	jogo.suja_prev = true

# ---------------------------------------------------------------- vias e muros: a forma vem pronta das regras, igual à da obra terminada
static func _largura(k: String) -> float: return {"3": Cidade.LARG[3], "4": Cidade.LARG[4], "5": Cidade.LARG[5], "ave": 20.5, "pal": 1.2, "muro": 2.4, "dique": 4.0, "cais": 4.0}.get(k, 1.6)
static func _pontos(l: Array) -> PackedVector2Array: return Cidade.liga(l.map(func(v): return Vector2(v[0], v[1]) * Mapa.L))
func _fita(l: Array, w: float, c: Color, reta := false) -> void: # miolo transparente, beiradas vivas e uma bola em cada ponta
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var q := func(a: Vector2, b: Vector2, d: Vector2, e: Vector2, cor: Color): for v in [a, b, d, a, d, e]: st.set_color(cor); st.add_vertex(Vector3(v.x, Mapa.sobre(v.x, v.y) + 0.32, v.y))
	for t in l:
		var P := PackedVector2Array(t.map(func(z): return Vector2(z[0], z[1]) * Mapa.L)) if reta else _pontos(t); var N := P.size(); var S := []
		for i in N: var d := (P[mini(i + 1, N - 1)] - P[maxi(i - 1, 0)]).normalized(); S.append(Vector2(-d.y, d.x))
		for i in N - 1:
			for f in [[-1.0, -0.84, 0.95], [-0.84, 0.84, 0.55], [0.84, 1.0, 0.95]]: q.call(P[i] + S[i] * w / 2 * f[0], P[i + 1] + S[i + 1] * w / 2 * f[0], P[i + 1] + S[i + 1] * w / 2 * f[1], P[i] + S[i] * w / 2 * f[1], Color(c, f[2]))
		for p in ([P[0], P[N - 1]] if N > 1 else [P[0]]):
			for k in 20: var a := Vector2.from_angle(TAU * k / 20); var b := Vector2.from_angle(TAU * (k + 1) / 20); var R := maxf(w / 2, 1.6); q.call(p + a * (R + 0.9), p + b * (R + 0.9), p + b * (R + 0.35), p + a * (R + 0.35), Color(1, 1, 1, 0.95)); q.call(p, p + a * R, p + b * R, p, Color(c, 0.5 if N == 1 else 0.0))
	faixa.mesh = st.commit(); faixa.visible = true
func obras(l: Array) -> void: # o que está na fila: chão aberto, estacas e corda; no muro, um rego com toras deitadas
	var m := Malha.new(); var n := 0
	for v in l:
		var k: String = v.t; n += int(v.n); var w: float = {"terra": Cidade.LARG[3], "pedra": Cidade.LARG[4], "asfalto": Cidade.LARG[5]}.get(k, 1.6); var via := k in ["terra", "pedra", "asfalto"]
		for t in v.p:
			var P := _pontos(t) if via else PackedVector2Array(t.map(func(z): return Vector2(z[0], z[1]) * Mapa.L)); var N := P.size(); if N < 2: P = PackedVector2Array([P[0], P[0] + Vector2(4, 0)]); N = 2
			Cidade.tira(m, "estrada", P, w, 0.07, Color(0, 0, 0), P[1] - P[0], P[N - 1] - P[N - 2], 0.0, 0.0, 0.0, 0.66)
			var ant := []; var s := 99.0
			for i in N:
				if i: s += P[i].distance_to(P[i - 1])
				if s < 7.0 and i < N - 1: continue
				s = 0.0; var d := (P[mini(i + 1, N - 1)] - P[maxi(i - 1, 0)]).normalized(); var o := Vector2(-d.y, d.x) * (w / 2 + 0.5); var at := []
				for e in [1.0, -1.0]:
					var q: Vector2 = P[i] + o * e; var A := Vector3(q.x, Mapa.sobre(q.x, q.y), q.y); at.append(A)
					m.barra("tabua", A - Vector3(0, 0.2, 0), A + Vector3(0, 1.0, 0), 0.10, Color(0.9, 0.8, 0.62)); m.barra("cal", A + Vector3(0, 0.82, 0), A + Vector3(0, 1.02, 0), 0.115, Color(0.85, 0.16, 0.10))
				if ant: for e in 2: m.barra("cal", ant[e] + Vector3(0, 0.78, 0), at[e] + Vector3(0, 0.78, 0), 0.025, Color(0.93, 0.88, 0.74))
				ant = at
				if via and i % 3 == 0: var z: Vector3 = at[0] + Vector3(o.x, 0, o.y) * 0.4; m.T = Transform3D(Basis(Vector3.UP, i * 1.3), z); m.caixa("terra", Vector3.ZERO, Vector3(1.4, 0.4, 1.1), Color(0.8, 0.7, 0.6)); m.caixa("terra", Vector3(0, 0.32, 0), Vector3(0.8, 0.32, 0.6), Color(0.85, 0.75, 0.65)); m.T = Transform3D.IDENTITY
				if k == "pal": for e in 3: var z: Vector3 = at[0] + Vector3(o.x, 0, o.y) * (0.5 + e * 0.22) + Vector3(0, 0.16, 0); m.barra("tabua", z - Vector3(d.x, 0, d.y) * 1.6, z + Vector3(d.x, 0, d.y) * 1.6, 0.28, Color(0.74, 0.57, 0.40))
	fila.mesh = m.pronta(Materiais.de) if n else null; n_fila = n

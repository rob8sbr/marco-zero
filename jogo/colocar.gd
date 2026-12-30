class_name Colocar
extends Node3D
## Ajuda a colocar: o que foi escolhido segue o mouse, as áreas onde cabe ficam verdes, e o raio de ação aparece no chão.
var jogo: Node3D; var casa := MeshInstance3D.new(); var faixa := MeshInstance3D.new(); var fila := MeshInstance3D.new(); var M := {}; var tom := StandardMaterial3D.new(); var tf := StandardMaterial3D.new()
var raio := 0.0; var pediu := ""; var onde_i := -1; var sujo := true; var espera := false; var t := 0.0; var motivo := ""; var pino := -1; var ult_f := -1; var n_fila := -1

func _ready() -> void:
	for n in [casa, faixa, fila]: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
	casa.visible = false; faixa.visible = false; tom.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; tom.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; casa.material_overlay = tom
	tf.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; tf.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; tf.no_depth_test = false; tf.cull_mode = BaseMaterial3D.CULL_DISABLED; faixa.material_override = tf
var alf := MultiMeshInstance3D.new()
func marcas(v: PackedByteArray, c: Array) -> void: # lente: um losango colorido acima de cada prédio, para os telhados não esconderem a cor
	if alf.get_parent() == null:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var e := SphereMesh.new(); e.radial_segments = 4; e.rings = 1; e.radius = 1.5; e.height = 3.8; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.vertex_color_use_as_albedo = true; e.material = mt; mm.mesh = e; alf.multimesh = mm; alf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(alf)
	var T := []
	if v.size() == Mapa.W * Mapa.H: for id in jogo.cid.pred: var b: Dictionary = jogo.cid.pred[id]; var q := v[int(b.i)]; if q and b.k != "roca": T.append([Transform3D(Basis(), jogo.cid.lugar(b).t * Vector3(0, minf(jogo.cid.receita(b).h, 60.0) + 2.4, -3.5)), Color(c[mini(q, c.size()) - 1])])
	alf.multimesh.instance_count = T.size(); for i in T.size(): alf.multimesh.set_instance_transform(i, T[i][0]); alf.multimesh.set_instance_color(i, T[i][1].srgb_to_linear())
func limpa() -> void: marcas(PackedByteArray(), []); some(); fila.mesh = null; n_fila = -1; pino = -1; ult_f = -1
func some() -> void: casa.visible = false; faixa.visible = false; raio = 0.0; motivo = ""; pediu = ""; onde_i = -1; sujo = true; jogo.mapa.valido = PackedByteArray(); jogo.mapa.aneis([]); jogo.suja_capa = true
func ativa() -> bool: return jogo.em_jogo and (not jogo.fundada or (jogo.ferr == "obra" and jogo.zsub != "" and jogo.tem_linha == false) or jogo.ferr == "zona")

func _process(dt: float) -> void: # pede as áreas de novo quando muda a escolha, a cidade ou a vista
	if not jogo.em_jogo: return
	t -= dt; if t > 0.0 or espera: return
	t = 0.15
	if not ativa():
		if pediu != "": some()
		return
	var c := Mapa.quadra(jogo.cam.alvo); var ch: String = "fundar" if not jogo.fundada else jogo.ferr + jogo.zsub
	if c >= 0 and (ch != pediu or sujo or (onde_i >= 0 and maxi(absi(Mapa.X(c) - Mapa.X(onde_i)), absi(Mapa.Y(c) - Mapa.Y(onde_i))) > 16)): pediu = ch; onde_i = c; sujo = false; espera = true; jogo.manda({"c": "onde", "i": c})
func chegou(m: Dictionary) -> void:
	espera = false; if not ativa(): return
	raio = float(m.r) * Mapa.L; motivo = m.e; jogo.mapa.valido = Marshalls.base64_to_raw(m.m) if m.m != "" else PackedByteArray(); jogo.suja_capa = true; if m.e != "": jogo.ui.pista(m.e, true)
	_aneis(Vector3.INF)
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
	var ruim: bool = m.e > 0
	if jogo.ferr == "via" and m.ok.size() > 1: _fita(m.ok, Color(1.0, 0.36, 0.22, 0.75) if ruim else Color(1.0, 0.82, 0.35, 0.80)); return
	faixa.visible = false
	if jogo.ferr != "obra" or jogo.tem_linha or jogo.zsub == "": casa.visible = false; return
	var i := int(m.get("b", -1)); if i < 0: casa.visible = false; return
	var b := {"id": 7, "k": jogo.zsub, "i": i, "l": 1, "y": int(jogo.ultimo.get("ano", 1750)), "ob": 0, "m": 0, "f": 1}; if not ruim and m.ok.size() > 1: b.c = m.ok; if m.g is Array: b.g = m.g
	_aneis(Mapa.meio(i)); tom.albedo_color = Color(1.0, 0.25, 0.15, 0.55) if ruim else Color(1.0, 0.85, 0.45, 0.28)
	if Cidade.VERDES.has(b.k): casa.visible = false; return
	var g: Dictionary = jogo.cid.lugar(b); casa.mesh = _desenho(b, g.tam); casa.transform = g.t; casa.visible = true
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

# ---------------------------------------------------------------- ruas: faixa contínua no lugar de quadrados
static func alisa(l: Array) -> Array: # centro das quadras, com a escadinha desfeita
	var p := l.map(func(i): return Vector2(Mapa.X(int(i)) + 0.5, Mapa.Y(int(i)) + 0.5) * Mapa.L); var o := []
	for k in p.size():
		var s := Vector2.ZERO; var n := 0; var R := mini(3, mini(k, p.size() - 1 - k))
		for q in range(k - R, k + R + 1): s += p[q]; n += 1
		o.append(s / n)
	return o
func _fita(l: Array, c: Color) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var P := alisa(l)
	for k in P.size() - 1:
		var a: Vector2 = P[k]; var b: Vector2 = P[k + 1]; var n := 4; var s := (b - a).normalized().orthogonal() * 2.6
		for q in n:
			var u := a.lerp(b, float(q) / n); var v := a.lerp(b, float(q + 1) / n); var V := [u + s, v + s, v - s, u - s].map(func(z): return Vector3(z.x, Mapa.sobre(z.x, z.y) + 0.35, z.y))
			for j in [0, 1, 2, 0, 2, 3]: st.add_vertex(V[j])
	tf.albedo_color = c; faixa.mesh = st.commit(); faixa.visible = true; casa.visible = false
func obras(l: Array) -> void: # vias na fila: terra riscada, estacas e corda até ficarem prontas
	var m := Malha.new(); var n := 0
	for v in l:
		var P := alisa(v[1]); n += P.size(); if P.is_empty(): continue
		for k in maxi(1, P.size()):
			var a: Vector2 = P[k]; var b: Vector2 = P[k + 1] if k + 1 < P.size() else a + (Vector2(1, 0) if k == 0 else (P[k] - P[k - 1]).normalized()) * 5.0; if k + 1 < P.size(): Cidade.faixa(m, "borda", a, b, 3.4, 0.06, Color.WHITE)
			var d := (b - a).normalized(); var s := d.orthogonal() * 2.5
			for e in [1.0, -1.0]:
				var q: Vector2 = a + s * e; var z: Vector2 = b + s * e; var A := Vector3(q.x, Mapa.sobre(q.x, q.y), q.y); var Z := Vector3(z.x, Mapa.sobre(z.x, z.y), z.y)
				m.barra("tabua", A - Vector3(0, 0.2, 0), A + Vector3(0, 1.15, 0), 0.10, Color(0.9, 0.8, 0.62)); m.barra("cal", A + Vector3(0, 0.95, 0), A + Vector3(0, 1.17, 0), 0.115, Color(0.85, 0.16, 0.10))
				if k + 1 < P.size(): m.barra("cal", A + Vector3(0, 0.9, 0), Z + Vector3(0, 0.9, 0), 0.025, Color(0.93, 0.88, 0.74))
			if k % 3 == 1: m.T = Transform3D(Basis(Vector3.UP, k * 1.3), Vector3(a.x + s.x * 1.5, Mapa.sobre(a.x, a.y), a.y + s.y * 1.5)); m.caixa("terra", Vector3.ZERO, Vector3(1.6, 0.5, 1.2), Color(0.8, 0.7, 0.6)); m.caixa("terra", Vector3(0, 0.4, 0), Vector3(0.9, 0.4, 0.7), Color(0.85, 0.75, 0.65)); m.T = Transform3D.IDENTITY
	fila.mesh = m.pronta(Materiais.de) if n else null; n_fila = n

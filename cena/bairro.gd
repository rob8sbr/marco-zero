extends Node3D
class_name Bairro
## Monta o bairro de teste: cada peça é calculada em paralelo e só depois vira malha na cena.
signal andou(parte: float, texto: String)
var pecas := []      # [função que recebe a Malha, transformação, alcance mínimo, alcance máximo, faz sombra]
var luzes: Array[OmniLight3D] = []
var carros := []
var total_tri := 0
var edificios := []      # {id, nome, ano, t, caixa}: o que se pode escolher com o clique
var selos := Node3D.new()
var obras := []
const VERDE := ["#1f4d3a", "#6b1f22", "#1d3f66"]

func peca(f: Callable, t := Transform3D.IDENTITY, de := 0.0, ate := 0.0, sombra := 1) -> void: pecas.append([f, t, de, ate, sombra])

func predio(classe, d: Dictionary, t: Transform3D, perto := 50.0) -> void: # versão completa de perto, simples de longe
	var w: float = d.w if d.has("w") else d.larg + d.torre * 2.0; var p: float = d.d if d.has("d") else d.fundo + 8.0; var h: float; var nome: String
	if classe == Casario: h = Casario.altura(d) + (p / 2 * Casario.AGUA if d.topo != "platibanda" else 2.0); nome = "Casa térrea" if d.pav == 1 else "Sobrado de %d andares" % d.pav
	elif classe == Igreja: h = d.h + 9.0; nome = "Igreja do largo"
	else: h = 4.6 + d.pav * d.pe + 3.0; nome = ("Edifício de escritórios, %d andares" if "pele" in d.cols else "Edifício de %d andares") % (d.pav + 1)
	edificios.append({id = "%s_%d_%d" % [nome.get_slice(" ", 0), roundi(t.origin.x * 10), roundi(t.origin.z * 10)], nome = nome, t = t, caixa = AABB(Vector3(-w / 2, 0, -p), Vector3(w, h, p + 0.6))})
	peca(func(m): classe.constroi(m, d), t, 0.0, perto, 0); var l := d.duplicate(true); l.longe = true; peca(func(m): classe.constroi(m, l), t, perto, 0.0); var s := l.duplicate(true); s.sombra = true; peca(func(m): classe.constroi(m, s), t, 0.0, perto, 3)

func fila(o: Vector3, giro: float, larg: float, media: float, sem: int, fixo := {}) -> void: # rua de casas coladas, da esquerda para a direita de quem olha
	var n := maxi(1, roundi(larg / media)); var r := RandomNumberGenerator.new(); r.seed = sem; var ws := []; var soma := 0.0
	for k in n: var w := r.randf_range(0.8, 1.25); ws.append(w); soma += w
	for k in n: ws[k] = ws[k] * larg / soma
	var b := Basis(Vector3.UP, giro); var x := 0.0
	for d in Casario.rua(sem * 131, larg, fixo, ws): predio(Casario, d, Transform3D(b, o + b * Vector3(x + d.w / 2, 0, 0)), 46.0); x += d.w

## Prédio sob o clique: o mais próximo que a linha de visão atravessa
func acha(de: Vector3, dir: Vector3) -> Dictionary:
	var melhor := {}; var dm := 1e9
	for e in edificios:
		var i: Transform3D = (e.t as Transform3D).affine_inverse(); var q: Variant = (e.caixa as AABB).intersects_ray(i * de, i.basis * dir)
		if q != null: var x: float = (e.t * (q as Vector3)).distance_to(de); if x < dm: dm = x; melhor = e
	return melhor

func mostra_selos() -> void:
	for s in selos.get_children(): s.queue_free()
	for e in edificios:
		if not Historico.e(e.id): continue
		var s := Sprite3D.new(); s.texture = load("res://texturas/selo.png"); s.billboard = BaseMaterial3D.BILLBOARD_ENABLED; s.fixed_size = true; s.pixel_size = 0.00022; s.layers = 2; s.shaded = false; var c: AABB = e.caixa; s.position = e.t * Vector3(0, c.size.y + 1.6, -c.size.z * 0.3); selos.add_child(s)

func arvore(e: String, v: int, p: Vector3, s := 1.0) -> void: verdes.append([e, v, Transform3D(Basis(Vector3.UP, p.x * 1.7 + p.z).scaled(Vector3.ONE * s), p)])
var verdes := []

func plano() -> void:
	# quadra antiga
	peca(func(m): Ruas.tudo(m)); peca(func(m): Ruas.ponte(m)); peca(func(m): Ruas.cais(m)); peca(func(m): Ruas.deque(m))
	peca(func(m): Ruas.piso(m, "terra", -57, -30, -47, 10, 0.02); Ruas.piso(m, "terra", -31, -30, -22, 10, 0.02); Ruas.piso(m, "paralelo", -48.6, -3.5, -29.4, 23.8, 0.018, Color(1, 0.97, 0.92)); Ruas.muro(m, -57, -47, -30.6, 2.7, Color("#efe4cc", 0.55)); Ruas.muro(m, -31, -22, -30.6, 2.7, Color("#e8c98f", 0.6)))
	fila(Vector3(-68.2, 0, 21.4), 0, 19.0, 6.6, 3, {d = 10.6, pav = 2}); fila(Vector3(-28.8, 0, 21.4), 0, 18.6, 6.4, 8, {d = 10.6})
	fila(Vector3(-10.4, 0, 10.6), PI / 2, 40.6, 8.0, 5, {d = 11.0, pav = 2}); fila(Vector3(-67.6, 0, -30.2), -PI / 2, 40.6, 8.2, 12, {d = 10.0, pav = 1})
	predio(Igreja, Igreja.receita(1, {torres = 2, larg = 7.0, torre = 3.4, fundo = 18.0, h = 10.0, cor = Color("#f3ead8"), trim = "cantaria", esq = Color("#1f4d3a"), cupula = "bulbo", capa = "azulejo", conserva = 0.76}), Transform3D(Basis(), Vector3(-39, 0, -5)), 60.0)
	# do outro lado das ruas, para o bairro não acabar no nada
	fila(Vector3(-79, 0, -45.2), 0, 66.0, 7.6, 21, {d = 10.5}); fila(Vector3(-83.6, 0, 20.0), PI / 2, 48.0, 8.4, 27, {d = 10.0, pav = 1})
	var L := Predio.rua(52, 4); var x := 14.0
	for d in L: d.pav = clampi(d.pav, 4, 11); d.forma = "caixa"; predio(Predio, d, Transform3D(Basis(), Vector3(x + d.w / 2, 0, -46.4)), 48.0); x += d.w + 4.0; if x > 74: break
	predio(Predio, Predio.receita(77, {pav = 5, rev = "tijolo", rev2 = "concreto", cols = ["janela", "varanda", "janela", "janela"], forma = "caixa", terreo = "lojas", d = 14.0, mod = 4.0, curva = false, guarda = "ferro"}), Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(84.0, 0, 8)), 48.0)
	predio(Predio, Predio.receita(78, {pav = 8, rev = "parede", cor = Color("#e3cfa4"), rev2 = "madeira", cols = ["varanda", "janela", "janela", "varanda", "janela"], forma = "degrau", terreo = "pilotis", d = 14.0, mod = 3.9, curva = false, guarda = "vidro"}), Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(84.0, 0, -17)), 48.0)
	# quadra moderna
	predio(Predio, Predio.receita(3, {pav = 15, cols = ["varanda", "varanda", "cego", "janela", "varanda"], rev = "parede", cor = Color("#f1ede4"), rev2 = "madeira", guarda = "vidro", terreo = "saguao", desalinho = false, topo = "pergola", caixilho = Color("#26292c"), planta = 0.7, prof = 1.7, forma = "degrau", curva = true, mod = 4.2, d = 15.0}), Transform3D(Basis(), Vector3(54.5, 0, -11.5)), 50.0)
	predio(Predio, Predio.receita(5, {pav = 10, cols = ["pele", "pele", "pele", "pele", "pele", "pele"], rev = "granito", rev2 = "concreto", forma = "caixa", terreo = "saguao", topo = "recuo", caixilho = Color("#26292c"), mod = 3.6, d = 16.0, curva = false}), Transform3D(Basis(), Vector3(24, 0, -11.5)), 50.0)
	predio(Predio, Predio.receita(9, {pav = 4, cols = ["janela", "varanda", "janela", "varanda", "janela"], rev = "tijolo", rev2 = "concreto", guarda = "ferro", forma = "caixa", terreo = "lojas", topo = "pergola", desalinho = true, caixilho = Color("#26292c"), mod = 4.3, d = 13.5, curva = false, prof = 1.3}), Transform3D(Basis(), Vector3(23.5, 0, 20.0)), 48.0)
	peca(func(m):
		Ruas.piso(m, "concreto", 11.5, -29, 66.5, 3.5, 0.017); Ruas.canteiro(m, Vector3(52, 0, 11), 7.2, 0.4); m.torno("grama", Vector3(52, 0.34, 11), [Vector2(6.9, 0), Vector2(0, 0.05)], 40)
		for q in [[43.5, 4.5], [60.5, 4.5], [43.5, 18.5], [60.5, 18.5], [64.5, 11.5], [39.5, 11.5]]: Ruas.canteiro(m, Vector3(q[0], 0, q[1]), 1.35, 0.45, "concreto")
		for k in 6: var a := TAU * (k + 0.5) / 6; Ruas.banco(m, Vector3(52 + cos(a) * 8.6, 0, 11 + sin(a) * 8.6), -a - PI / 2 + PI)
		for k in 5: Ruas.banco(m, Vector3(16.0 + k * 13.5, 0.015, 36.9), PI); Ruas.lixeira(m, Vector3(18.2 + k * 13.5, 0.015, 36.9))
		for k in 3: Ruas.banco(m, Vector3(-58.0 + k * 13.0, 0.015, 39.6), PI)
		for q in [[-46.8, 3.0, 0.5], [-31.2, 3.0, -0.5]]: Ruas.banco(m, Vector3(q[0], 0.015, q[1]), PI / 2 * signf(q[2])))
	peca(func(m): Ruas.canoa(m, Vector3(-52.0, Relevo.AGUA + 0.08, 49.2), 0.06); Ruas.canoa(m, Vector3(-32.0, Relevo.AGUA + 0.08, 49.6), -0.1, 6.2, Color("#3f7a78")); Ruas.canoa(m, Vector3(50.8, Relevo.AGUA + 0.08, 54.0), PI / 2 + 0.1, 4.8, Color("#b8473a")); Ruas.canoa(m, Vector3(33.0, -1.02, 46.3), 0.9, 5.0, Color("#d9a43a")))
	# postes e suas luzes
	var ant := []; var nov := []
	for q in [-74, -62, -50, -38, -26, -14]: ant.append(Vector3(q, 0.015, 34.9)); ant.append(Vector3(q + 5, 0.015, -31.2))
	for q in [-22, -6, 10]: ant.append(Vector3(-69.4, 0.015, q))
	for q in [Vector3(-47.4, 0.015, -1.5), Vector3(-30.6, 0.015, -1.5), Vector3(-47.4, 0.015, 20.5), Vector3(-30.6, 0.015, 20.5)]: ant.append(q)
	for z in [50.0, 60.0, 74.0, 84.0]: ant.append(Vector3(5.5 if int(z) % 4 else -5.5, Ruas.alto_ponte(z) + 0.15, z))
	for q in [14, 32, 50, 68]: nov.append([Vector3(q, 0.015, 35.0), Vector3(0, 0, -1)]); nov.append([Vector3(q, 0.015, -31.3), Vector3(0, 0, -1)])
	for z in [-24, -6, 12]: nov.append([Vector3(8.7, 0.015, z), Vector3(-1, 0, 0)]); nov.append([Vector3(69.3, 0.015, z), Vector3(1, 0, 0)])
	peca(func(m):
		for p in ant: Ruas.poste_antigo(m, p)
		for q in nov: Ruas.poste_novo(m, q[0], q[1])
		for q in [Vector3(45.5, 0.015, 11), Vector3(58.5, 0.015, 11)]: Ruas.poste_antigo(m, q))
	for p in ant: luz(p + Vector3(0, 3.5, 0), 13.0, 3.4)
	for p in [Vector3(45.5, 3.5, 11), Vector3(58.5, 3.5, 11)]: luz(p, 13.0, 3.4)
	for q in nov: luz(q[0] + Vector3(0, 7.2, 0) + q[1] * 2.3, 19.0, 7.0, Color(1, 0.85, 0.66))
	# árvores
	for k in 6: arvore("ipe", k % 3, Vector3([43.5, 60.5, 43.5, 60.5, 64.5, 39.5][k], 0.35, [4.5, 4.5, 18.5, 18.5, 11.5, 11.5][k]), 0.86 + 0.05 * (k % 3))
	arvore("mangueira", 0, Vector3(52, 0.3, 11), 0.92); for q in [15, 27.5, 41.5, 55, 68]: arvore("oiti", int(q) % 3, Vector3(q + 6, 0, 35.6), 0.9 + 0.03 * (int(q) % 4))
	for z in [-26, -15, -1, 14]: arvore("oiti", absi(z) % 3, Vector3(9.9, 0, z + 0.5), 0.85)
	for p in [[-46.6, 8.0], [-31.4, 8.0], [-46.6, 16.0], [-31.4, 16.0]]: arvore("palmeira", int(absf(p[0])) % 3, Vector3(p[0], 0, p[1]))
	for q in [[-52, -22, "mangueira", 0.8], [-51.5, -8, "oiti", 1.0], [-27, -20, "oiti", 1.05], [-26.5, -4, "ipe", 0.95], [-52.5, 4, "ipe", 0.9], [-72, 41.5, "mangueira", 1.0], [-17, 41, "mangueira", 0.9], [19, 42.5, "oiti", 1.1], [36, 41.0, "ipe", 1.0], [60, 41.0, "mangueira", 0.95], [74, 43.0, "palmeira", 0.9], [78, 41.0, "palmeira", 1.05], [-14, 44, "palmeira", 0.95]]: arvore(q[2], int(absf(q[0])) % 3, Vector3(q[0], Relevo.altura(q[0], q[1]) - 0.05, q[1]), q[3])
	var r := RandomNumberGenerator.new(); r.seed = 4
	for k in 34: # margem de lá
		var X := -82.0 + k * 5.0; if absf(X) < 13: continue
		var z := Relevo.rio(X) + 28.0 + r.randf_range(-1.5, 9.0); arvore(["mangueira", "oiti", "ipe", "oiti", "palmeira"][r.randi() % 5], r.randi() % 3, Vector3(X, Relevo.altura(X, z) - 0.1, z), r.randf_range(0.85, 1.25))

func luz(p: Vector3, alc: float, e: float, c := Color(1, 0.70, 0.38)) -> void:
	var l := OmniLight3D.new(); l.position = p; l.omni_range = alc; l.light_color = c; l.light_energy = 0.0; l.set_meta("e", e); l.omni_attenuation = 1.1; l.light_specular = 0.6; l.visible = false; l.distance_fade_enabled = true; l.distance_fade_begin = 110.0; l.distance_fade_length = 40.0; l.shadow_enabled = false; luzes.append(l); add_child(l)

func monta() -> void:
	var t0 := Time.get_ticks_msec(); plano(); var M := []; M.resize(pecas.size()); andou.emit(0.05, "Desenhando as construções")
	var g := WorkerThreadPool.add_group_task(func(i): var m := Malha.new(); (pecas[i][0] as Callable).call(m); M[i] = m, pecas.size())
	while not WorkerThreadPool.is_group_task_completed(g): andou.emit(0.05 + 0.55 * WorkerThreadPool.get_group_processed_element_count(g) / pecas.size(), "Desenhando as construções"); await get_tree().process_frame
	WorkerThreadPool.wait_for_group_task_completion(g)
	for i in pecas.size():
		var p: Array = pecas[i]; var n := MeshInstance3D.new(); total_tri += M[i].triangulos(); n.mesh = M[i].pronta(Materiais.de); n.transform = p[1]; n.cast_shadow = p[4]; n.visibility_range_begin = p[2]; n.visibility_range_end = p[3]
		if p[2] > 0: n.visibility_range_begin_margin = 0.0
		n.gi_mode = GeometryInstance3D.GI_MODE_STATIC; add_child(n); obras.append(n); M[i] = null
		if i % 6 == 0: andou.emit(0.6 + 0.15 * i / pecas.size(), "Assentando telhas e janelas"); await get_tree().process_frame
	andou.emit(0.76, "Moldando o terreno e o rio"); await get_tree().process_frame; chao()
	andou.emit(0.82, "Plantando as árvores"); await get_tree().process_frame; planta()
	andou.emit(0.92, "Semeando o capim"); await get_tree().process_frame; Plantas.campo(self); pedras(); frota(); add_child(selos); Historico.carrega(); mostra_selos()
	print("bairro pronto em ", (Time.get_ticks_msec() - t0) / 1000.0, " s; ", total_tri, " triângulos em construções; ", pecas.size(), " peças")

func chao() -> void:
	var t := MeshInstance3D.new(); t.mesh = Relevo.malha(); var m := ShaderMaterial.new(); m.shader = load("res://shaders/terreno.gdshader")
	for q in ["grama", "terra"]: m.set_shader_parameter(q + "_cor", Materiais.tex(q + "_cor.jpg")); m.set_shader_parameter(q + "_normal", Materiais.tex(q + "_normal.jpg"))
	m.set_shader_parameter("leito_cor", Materiais.tex("areia_cor.jpg")); m.set_shader_parameter("leito_normal", Materiais.tex("areia_normal.jpg")); t.material_override = m; t.gi_mode = GeometryInstance3D.GI_MODE_STATIC; add_child(t)

func planta() -> void:
	var tipos := {}; var chaves := []
	for v in verdes: for q in [1.0, 0.3]: var k := "%s/%d/%s" % [v[0], v[1], q]; if not tipos.has(k): tipos[k] = null; chaves.append([k, v[0], v[1], q])
	var nomes := ["mangueira", "oiti", "ipe", "palmeira"]
	for e in 4: for v in 2: chaves.append(["mata/%d" % (e * 2 + v), nomes[e], v + 5, 0.1])
	var R := []; R.resize(chaves.size()); var g := WorkerThreadPool.add_group_task(func(i): var m := Malha.new(); Arvore.constroi(m, chaves[i][1], chaves[i][2] + 1, chaves[i][3]); R[i] = m, chaves.size()); WorkerThreadPool.wait_for_group_task_completion(g)
	for i in chaves.size(): tipos[chaves[i][0]] = R[i].pronta(Materiais.de)
	for v in verdes: for q in [[1.0, 0.0, 34.0, 0], [0.3, 34.0, 0.0, 1], [0.3, 0.0, 34.0, 3]]:
		var n := MeshInstance3D.new(); n.mesh = tipos["%s/%d/%s" % [v[0], v[1], q[0]]]; n.transform = v[2]; n.visibility_range_begin = q[1]; n.visibility_range_end = q[2]; n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; n.extra_cull_margin = 1.5; n.cast_shadow = q[3]; add_child(n)
	var D: Dictionary = Plantas.mata()[0]
	for c in D:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = tipos["mata/%d" % c.z]; var L: Array = D[c]; mm.instance_count = L.size()
		for i in L.size(): mm.set_instance_transform(i, L[i])
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; add_child(n)

func pedras() -> void: # na margem e no fundo raso
	var r := RandomNumberGenerator.new(); r.seed = 3; var ms := []
	for k in 5:
		var s := SphereMesh.new(); s.radius = 1; s.height = 2; s.radial_segments = 28; s.rings = 14; var ar := s.get_mesh_arrays(); var vs: PackedVector3Array = ar[0]; var uv: PackedVector2Array = ar[Mesh.ARRAY_TEX_UV]
		for v in vs.size(): uv[v] = Vector2(vs[v].x + vs[v].z, vs[v].y) * 1.4; vs[v] *= 1.0 + Relevo.rn.get_noise_3dv(vs[v] * 45.0 + Vector3(k * 31, 0, 0)) * 0.8
		ar[0] = vs; ar[Mesh.ARRAY_TEX_UV] = uv; var c := PackedColorArray(); c.resize(vs.size()); c.fill(Color(1, 1, 1, 0.95)); ar[Mesh.ARRAY_COLOR] = c; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); var st := SurfaceTool.new(); st.create_from(am, 0); st.generate_normals(); st.generate_tangents(); var f := st.commit(); f.surface_set_material(0, Materiais.de("rocha")); ms.append(f)
	for k in 210:
		var x := r.randf_range(11, 95) if k % 3 else r.randf_range(-95, -66); var lado := -1.0 if k % 5 else 1.0; var z := Relevo.rio(x) + lado * (Relevo.MEIO + r.randf_range(-5.5, 1.6)); var e := r.randf_range(0.08, 0.32) if k % 9 else r.randf_range(0.5, 1.0); if absf(x - 48) < 3: continue
		var n := MeshInstance3D.new(); n.mesh = ms[k % 5]; n.position = Vector3(x, Relevo.altura(x, z) + e * 0.12, z); n.scale = Vector3(e * 1.25, e * 0.7, e); n.rotation.y = r.randf() * TAU; n.visibility_range_end = 60.0 + e * 200.0; n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; add_child(n)

func frota() -> void: # carros parados e carros que passam
	var cores := ["#c9ccce", "#1c2026", "#8e1f1f", "#2b4a73", "#e9e8e4", "#5d6a5a", "#b98a3a"]; var ms := []
	for k in 7: var m := Malha.new(); Ruas.carro(m, k, Color(cores[k])); ms.append(m.pronta(Materiais.de))
	var pos := func(i: int, p: Vector3, giro: float) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = ms[i % 7]; n.position = p; n.rotation.y = giro; n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; add_child(n); return n
	for q in [[0, 17, 25.1, 0.0], [4, 23, 25.1, 0.0], [2, 34, 25.1, 0.0], [1, 52, 25.1, PI], [5, 58.5, 25.1, 0.0], [3, 71.2, -20, PI / 2], [6, 71.2, -8, PI / 2], [0, 71.2, 5, PI / 2], [2, -60, 25.2, 0.0], [6, -20, 25.2, PI], [1, 22, -33.2, 0.0], [4, 45, -33.2, 0.0]]: pos.call(q[0], Vector3(q[1], Ruas.RUA, q[2]), q[3])
	for q in [[3, 0, 0.0, 9.0], [0, 0, 130.0, 10.0], [4, 1, 60.0, 9.5], [2, 1, 190.0, 8.5], [5, 2, 20.0, 9.0], [1, 3, 90.0, 9.5]]: carros.append([pos.call(q[0], Vector3.ZERO, 0.0), q[1], q[2], q[3]])

func _process(dt: float) -> void:
	for c in carros:
		c[2] = fmod(c[2] + c[3] * dt, 330.0); var s: float = c[2] - 165.0; var n: MeshInstance3D = c[0]
		match c[1]:
			0, 1: # avenida, passando pela ponte
				var d := 1.0 if c[1] == 0 else -1.0; var z := s * d; var f := func(q: float) -> float: return Ruas.alto_ponte(q) if q > 42 and q < 92 else Ruas.RUA
				var lat := lerpf(2.6, 2.2, smoothstep(30, 42, z)); var y: float = f.call(z); n.position = Vector3(-lat * d, y, z); var inc := atan2(f.call(z + d) - y, 1.0); n.basis = Basis(Vector3.UP, -d * PI / 2) * Basis(Vector3.BACK, inc)
			2: n.position = Vector3(s, Ruas.RUA, 31.6); n.rotation.y = 0.0
			3: n.position = Vector3(-s, Ruas.RUA, -39.4); n.rotation.y = PI

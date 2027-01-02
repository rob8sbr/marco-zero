extends Node3D
## Estúdio de fotos: ergue uma peça e grava a imagem. Uso: godot --path . res://cena/estudio.tscn -- <cena> <arquivo.png>
var cam := Camera3D.new(); var sol := DirectionalLight3D.new(); var env := Environment.new(); var ceu := ShaderMaterial.new()

func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var q: String = a[0]
	ceu.shader = load("res://shaders/ceu.gdshader"); var sk := Sky.new(); sk.sky_material = ceu; env.background_mode = Environment.BG_SKY; env.sky = sk; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 0.95; env.ssao_enabled = true; env.ssao_radius = 0.8; env.glow_enabled = true; env.glow_intensity = 0.3; env.adjustment_enabled = true; env.adjustment_contrast = 1.12; env.adjustment_saturation = 1.08; get_viewport().use_taa = true
	var we := WorldEnvironment.new(); we.environment = env; add_child(we); sol.shadow_enabled = true; sol.light_energy = 1.9; sol.light_color = Color(1, .93, .82); sol.light_angular_distance = 0.3; sol.directional_shadow_max_distance = 90; add_child(sol); add_child(cam); cam.current = true
	luz(Vector3(-0.55, 0.62, 0.55))
	await call(q)
	for k in 18: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a[1]); get_tree().quit()

func luz(d: Vector3) -> void: sol.look_at_from_position(d.normalized() * 10, Vector3.ZERO); ceu.set_shader_parameter("sol_dir", d.normalized())
func olha(de: Vector3, para: Vector3, fov: float) -> void: cam.fov = fov; cam.look_at_from_position(de, para)
func poe(m: Malha) -> MeshInstance3D: var i := MeshInstance3D.new(); i.mesh = m.pronta(Materiais.de); add_child(i); print("triângulos: ", m.triangulos()); return i

func rua(x: float, antiga: bool, cal := 2.2) -> void:
	var m := Malha.new(); m.quad("paralelo" if antiga else "asfalto", Vector3(-x, -0.15, cal + 40), Vector3(x, -0.15, cal + 40), Vector3(x, -0.15, cal), Vector3(-x, -0.15, cal)); m.quad("cais" if antiga else "calcada", Vector3(-x, 0, cal), Vector3(x, 0, cal), Vector3(x, 0, -30), Vector3(-x, 0, -30)); m.caixa("cantaria" if antiga else "concreto", Vector3(0, -0.15, cal + 0.09), Vector3(2 * x, 0.17, 0.2), Color("#cfc8bb")); poe(m)

func sobrado() -> void:
	rua(60, true); var m := Malha.new(); var x := -10.0
	for q in [[2, {w = 8.6, n = 4, pav = 2, parede = "reboco", cor = Color("#8fb3c9"), esq = Color("#1d3f66"), mold = Color("#f5f0e4"), topo = "platibanda", sacada = "nenhuma", conserva = 0.9, arco = 0.0}], [21, {w = 9.6, n = 4, pav = 2, parede = "reboco", cor = Color("#e6bd62"), esq = Color("#1f4d3a"), mold = Color("#f5f0e4"), arco = 0.18, sacada = "corrida", topo = "beiral", base = "pedra", conserva = 0.66, folhas = true, lampiao = true, vasos = true, portao = 1, loja = false}], [5, {w = 7.2, n = 3, pav = 1, parede = "reboco_rustico", cor = Color("#f1e8d4"), esq = Color("#6b1f22"), conserva = 0.5, topo = "beiral", folhas = true}]]:
		var d := Casario.receita(q[0], q[1]); m.T = Transform3D(Basis(), Vector3(x + d.w / 2, 0, 0)); Casario.constroi(m, d); x += d.w
	poe(m); olha(Vector3(-5.4, 1.75, 13.6), Vector3(3.2, 3.9, 0), 46)

func detalhe() -> void: sobrado(); olha(Vector3(0.2, 5.3, 4.6), Vector3(3.6, 5.1, 0), 50)

func fileira() -> void:
	rua(80, true); var m := Malha.new(); var x := -33.0; var L := Casario.rua(40, 66.0)
	for d in L: m.T = Transform3D(Basis(), Vector3(x + d.w / 2, 0, 0)); Casario.constroi(m, d); x += d.w
	print("casas: ", L.size()); poe(m); olha(Vector3(-9, 7, 37), Vector3(1.5, 4.6, 0), 50)

func predio() -> void:
	rua(90, false, 6.0); var m := Malha.new(); Predio.constroi(m, Predio.receita(3, {pav = 12, cols = PackedStringArray(["varanda", "varanda", "cego", "janela", "varanda"]) as Array, rev = "parede", cor = Color("#f1ede4"), rev2 = "madeira", cor2 = Color(1.5, 1.3, 1.1), guarda = "vidro", terreo = "saguao", desalinho = false, topo = "pergola", caixilho = Color("#26292c"), planta = 0.7, prof = 1.7})); poe(m)
	for q in [["oiti", -14.5, 3.6, 2], ["oiti", 14.5, 3.6, 5], ["ipe", 23, 3.2, 8]]: arv(q[0], Vector3(q[1], 0, q[2]), q[3])
	olha(Vector3(-23, 6.5, 40), Vector3(1, 20.5, 0), 55)

func predios() -> void:
	rua(160, false, 9.0); var L := Predio.rua(30, 7); var tot := 0.0; var m := Malha.new()
	for d in L: tot += d.w + (11.0 if d.forma == "podio" else 4.5)
	var x := -tot / 2
	for d in L:
		var g: float = 5.5 if d.forma == "podio" else 2.25; x += g; m.T = Transform3D(Basis(), Vector3(x + d.w / 2, 0, 0)); Predio.constroi(m, d); x += d.w + g
	poe(m)
	for k in 11: arv("oiti" if k % 3 else "ipe", Vector3(-68 + k * 13.6, 0, 7.4), k)
	olha(Vector3(-34, 17, 98), Vector3(1, 21, 0), 47)

func tabela() -> void:
	luz(Vector3(-0.62, 0.42, 0.62)); var K := ["palha", "taipa", "zinco", "zinco_velho", "bloco", "bloco_concreto", "pastilha", "tabua_pintada", "cantaria", "pedra_cinza", "travertino", "marmore", "granito", "granilite", "porcelanato", "ardosia", "metal", "musgo", "vidro_antigo", "vidro_alto"]
	var C := {"palha": Color("#ffe9b4") * 1.7, "pastilha": Color("#8fb8c4"), "tabua_pintada": Color("#9cc0a8"), "bloco_concreto": Color("#f2f1ec") * 1.25}
	for k in K.size():
		var m := Malha.new(); var c: Color = C.get(K[k], Color(1, 1, 1)); c.a = 1.0; m.caixa(K[k], Vector3(0, -1.25, 0), Vector3(2.5, 2.5, 0.25), c if not K[k].begins_with("vidro") else Color(0.4, 0, 0.3)); var i := poe(m); i.position = Vector3((k % 5 - 2) * 2.85, 8.0 + 1.25 - (k / 5) * 3.6, 0); i.rotation_degrees.x = -24
	var f := Malha.new(); f.pano("parede", -40, -20, 40, 40, -1.7, Color("#a9a196")); poe(f); olha(Vector3(0, 3.75, 25.5), Vector3(0, 3.75, 0), 32.5)

func arv(e: String, p: Vector3, s: int) -> void: var m := Malha.new(); m.T = Transform3D(Basis(Vector3.UP, s * 1.3), Vector3.ZERO); Arvore.constroi(m, e, s); poe(m).position = p

func arvores() -> void:
	RenderingServer.global_shader_parameter_set("vento_forca", 0.4); var m := Malha.new(); m.quad("grama", Vector3(-90, 0, 90), Vector3(90, 0, 90), Vector3(90, 0, -90), Vector3(-90, 0, -90), Color(0.8, 0.85, 0.75)); poe(m)
	arv("mangueira", Vector3(-11.5, 0, 0), 1); arv("ipe", Vector3(-1.6, 0, 1), 4); arv("oiti", Vector3(6.6, 0, 1.5), 2); arv("palmeira", Vector3(13.5, 0, 0), 3); olha(Vector3(0.8, 2.6, 27), Vector3(0.8, 6.2, 0), 44)

func igreja() -> void:
	rua(60, true, 10.0); var m := Malha.new(); Igreja.constroi(m, Igreja.receita(1, {torres = 2, larg = 7.4, torre = 3.5, fundo = 21.0, h = 10.0, cor = Color("#f3ead8"), trim = "cantaria", esq = Color("#1f4d3a"), cupula = "bulbo", capa = "azulejo", conserva = 0.74})); poe(m); arv("palmeira", Vector3(-11, 0, 6), 3); arv("palmeira", Vector3(11, 0, 6), 5); olha(Vector3(-13, 2.2, 27), Vector3(0.5, 8.3, 0), 50)

func igrejas() -> void:
	rua(80, true, 10.0); var m := Malha.new()
	for k in 4: m.T = Transform3D(Basis(), Vector3(-30 + k * 20, 0, 0)); Igreja.constroi(m, Igreja.receita([2, 4, 5, 9][k])) ; m.T = Transform3D.IDENTITY
	poe(m); olha(Vector3(-16, 10, 50), Vector3(0, 7.5, 0), 48)

func modelos() -> void: # todos os modelos de uma família: MODELOS=popular ANO=1980 PARTE=0
	var L := []; var D: Dictionary = Familias.dados().modelos; var f := OS.get_environment("MODELOS"); var parte := int(OS.get_environment("PARTE")); var ano := int(OS.get_environment("ANO"))
	for n in D: if D[n].f == f: L.append(n)
	L = L.slice(parte * 8, parte * 8 + 8); var chao := Malha.new(); chao.quad("grama", Vector3(-80, 0, 60), Vector3(80, 0, 60), Vector3(80, 0, -80), Vector3(-80, 0, -80)); poe(chao); var m := Malha.new(); var i := 0
	for n in L:
		var b := {"k": "casa", "mod": n, "id": 31 + i * 5, "i": 9 + i, "y": ano, "l": 1 + i % 3 if f != "rural" else 1, "ob": 0}; var q := Familias.de(b, Vector2(11.9, 10.4)); m.T = Transform3D(Basis(), Vector3(-22.5 + (i % 4) * 15.0, 0, -18.0 * (i / 4))); m.caixa("pedra", Vector3(0, -2.6, -q.p / 2 + 0.05), Vector3(q.w * 0.98, 2.62, q.p * 0.97), Color.WHITE, "fdet"); q.classe.constroi(m, q.d); print(i, " ", n); i += 1
	poe(m); olha(Vector3(-6, 17, 40), Vector3(0, 1.0, -7), 36)

func frota() -> void: # gente e veículos de todas as épocas
	rua(80, false, 40.0); var L := ["cavaleiro", "carro_boi", "tropa_mulas", "carroca", "charrete", "fordinho", "caminhao_velho", "bonde", "carro1", "onibus", "caminhao", "vapor", "vagao", "diesel", "vagao_novo"]; var x := -19.0; var z := 6.0
	for t in L: var m := Veiculos.faz(t); var i := MeshInstance3D.new(); i.mesh = m.pronta(Materiais.de); i.position = Vector3(x, 0, z); i.rotation.y = -0.5; add_child(i); print(t, " ", m.triangulos()); x += 8.5; if x > 18: x = -19.0 - (3.0 if z < 5 else 0.0); z -= 7.5
	for q in 4:
		var m := Malha.new(); Veiculos.pessoa(m, q > 1, q % 2 == 1, q == 0); print("pessoa ", m.triangulos()); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.use_colors = true; mm.mesh = m.pronta(Materiais.de); mm.instance_count = 5; for k in 5: mm.set_instance_color(k, Color.WHITE); mm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, -1.2), Vector3(-9.0 + q * 5.0 + k * 0.95, 0, 12.5))); mm.set_instance_custom_data(k, Color(k * 0.13, fmod(k * 0.31 + q * 0.17, 1.0), 1.0, fmod(k * 0.23 + q * 0.4, 1.0)))
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; add_child(n)
	olha(Vector3(-1.5, 6.5, 24), Vector3(0, 0.6, 2), 50)

func navios() -> void:
	var m := Malha.new(); m.quad("espelho", Vector3(-300, 0, 300), Vector3(300, 0, 300), Vector3(300, 0, -300), Vector3(-300, 0, -300)); poe(m); var x := 0
	for q in [["nau", -23, 0], ["caravela", 9, 6], ["escuna", 40, 0], ["saveiro", -8, 20], ["canoa", 6, 25], ["pesqueiro", 18, 20], ["lancha", 30, 24], ["vapor", -34, -36], ["cargueiro", 34, -44]]: var n := poe(Navios.faz(q[0])); n.position = Vector3(q[1], 0, q[2]); n.rotation.y = 0.45
	olha(Vector3(-2, 15, 62), Vector3(3, 5, -6), 56)
func lavouras() -> void:
	RenderingServer.global_shader_parameter_set("vento_forca", 0.4); var g := Malha.new(); g.quad("grama", Vector3(-90, -0.02, 90), Vector3(90, -0.02, 90), Vector3(90, -0.02, -90), Vector3(-90, -0.02, -90), Color(0.8, 0.85, 0.75)); poe(g)
	for k in 5: for nv in 3: var n := poe(Lavouras.malha(Lavouras.TIPOS[k], k, 2 - nv)); n.position = Vector3((k - 2) * 12.0, 0, -nv * 12.0)
	olha(Vector3(-8, 7.0, 17), Vector3(1, 0.6, -6), 62)

func bichos() -> void:
	var g := Malha.new(); g.quad("grama", Vector3(-90, 0, 90), Vector3(90, 0, 90), Vector3(90, 0, -90), Vector3(-90, 0, -90), Color(0.8, 0.85, 0.75)); poe(g); var B := Bichos.new(); add_child(B); B.r.seed = 3; var N := {}; var k := 0
	for t in ["boi", "cavalo", "anta", "veado", "cabra", "porco", "capivara", "cao", "galinha", "garca"]: for v in 2: var c := Color(Bichos.CORES[t][v % Bichos.CORES[t].size()]).srgb_to_linear(); B._poe(N, t, Transform3D(Basis(Vector3.UP, 0.5 + v * 0.7), Vector3((k % 5 - 2) * 2.6 + v * 1.1, 0, (k / 5) * 2.4 - v * 1.2)), c, Color(v * 0.1, 0, 1, Bichos.T[t].q)); if v: k += 1
	k = 0; for t in ["urubu", "garca_voa", "gaivota", "arara", "peixe"]: B._poe(N, t, Transform3D(Basis(Vector3.UP, 0.7).rotated(Vector3.RIGHT, 0.5), Vector3((k - 2) * 2.2, 2.9, -1)), Color.WHITE, Color(k * 0.13, 1 if k < 4 else 0, 0.6, 0)); k += 1
	for t in B.mm: B.mm[t].visible_instance_count = N[t]
	olha(Vector3(0, 2.5, 9.0), Vector3(0.4, 1.0, 0), 48)

func pracas() -> void:
	var g := Malha.new(); g.quad("grama", Vector3(-990, 1.48, 990), Vector3(-1, 1.48, 990), Vector3(-1, 1.48, -990), Vector3(-990, 1.48, -990), Color(0.8, 0.85, 0.75)); poe(g); var A := []
	for e in ["mangueira", "oiti", "ipe", "palmeira"]: for v in 2: var m := Malha.new(); Arvore.constroi(m, e, v + 5, 0.3); var x := m.pronta(Materiais.de); A.append([x, x])
	for n in 6: add_child(Praca.faz(n + 1, Vector3((n % 3 - 1) * 42.0 - 200, 1.5, (n / 3) * 44.0 - 22), A))
	olha(Vector3(-200, 62, 78), Vector3(-200, 0, 4), 52)
func _enquadra(n: MeshInstance3D, raio: float, dir: Vector3, alto: float) -> void: # a construção inteira e o chão dela, sem nada cortado
	var P := []; for k in 24: P.append(Vector3(cos(k * TAU / 24) * raio, 0, sin(k * TAU / 24) * raio))
	if n.mesh:
		for s in n.mesh.get_surface_count():
			var v: PackedVector3Array = n.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]; var q := AABB(v[0], Vector3.ZERO); for w in v: q = q.expand(w)
			for k in 8: P.append(q.get_endpoint(k))
	else: alto *= 1.0
	if n.mesh == null or alto == 7.0: for x in [-0.75, 0.75]: P.append(Vector3(x * raio, alto * 1.75, 0))
	var alvo := Vector3(0, alto * 0.4, 0); var D := raio * 5.0; var z := dir; var x := Vector3.UP.cross(z).normalized(); var y := z.cross(x); var T := tan(deg_to_rad(14.5)); var asp := 1.7; var tl := T * (get_viewport().get_visible_rect().size.x / get_viewport().get_visible_rect().size.y) / asp # metade útil da altura, na foto de 1,7 por 1
	for vez in 14:
		var a := Vector2(9, 9); var b := Vector2(-9, -9)
		for p in P: var q: Vector3 = p - alvo; var f := D - q.dot(z); var u := Vector2(q.dot(x) / f / (tl * asp), q.dot(y) / f / tl); a = a.min(u); b = b.max(u)
		var m := (a + b) / 2; alvo += (x * m.x * tl * asp + y * m.y * tl) * D; D *= lerpf(1.0, maxf(b.x - a.x, b.y - a.y) / 2.0 / 0.92, 0.8)
	olha(alvo + dir * D, alvo, 29)
func miniaturas() -> void: # uma foto pequena de cada construção, para a bandeja do jogo
	luz(Vector3(-0.45, 0.55, 0.75)); env.background_mode = Environment.BG_COLOR; env.background_color = Color("#fbf3dc"); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("#c8d6de"); env.ambient_light_energy = 0.75
	var P: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("/tmp/pub.json")); var chao := MeshInstance3D.new(); add_child(chao); var no := Node3D.new(); add_child(no); var g := Malha.new(); g.torno("grama", Vector3(0, -0.6, 0), [Vector2(1, 0), Vector2(1, 0.6), Vector2(0, 0.6)], 48, Color(0.75, 0.85, 0.62)); chao.mesh = g.pronta(Materiais.de)
	var A := []; for e in ["mangueira", "oiti", "ipe", "palmeira"]: for v in 2: var m := Malha.new(); Arvore.constroi(m, e, v + 5, 0.3); var x := m.pronta(Materiais.de); A.append([x, x])
	P["ermida_m"] = [1500, 11.0, 11.0]
	for k in P:
		printerr(k, " ", Time.get_ticks_msec())
		for c in no.get_children(): c.queue_free()
		var w: float = P[k][1]; var m := Malha.new(); var raio := 9.0; var alto := 6.0; var verde := {"jardim": 5, "pracinha": 3, "parque": 7, "bosque": 9, "horto": 8, "parquelin": 7}
		if verde.has(k):
			for i in int(verde[k]): var a := i * 2.4; Praca._arv(no, A, i, Vector3(cos(a), 0, sin(a)) * sqrt((i + 0.5) / verde[k]) * 9.0, 0.7, a)
			if k not in ["bosque", "horto"]: m.torno("cais", Vector3.ZERO, [Vector2(3.6, 0), Vector2(3.6, 0.08), Vector2(0, 0.08)], 24)
			raio = 11.0; alto = 7.0
		else:
			var fb := {"k": k, "id": 7, "i": 11, "y": P[k][0], "l": 1, "ob": 0}; if k == "ermida_m": fb.md = 1
			var q := Familias.de(fb, Vector2(w, P[k][2])); m.T = Transform3D(Basis(), Vector3(0, 0, q.p / 2)); q.classe.constroi(m, q.d); raio = maxf(maxf(q.w, q.p) * 0.62, 5.0); alto = q.h
		var i2 := MeshInstance3D.new(); if not m.sup.is_empty(): i2.mesh = m.pronta(Materiais.de)
		no.add_child(i2); chao.scale = Vector3(raio * 1.12, 1, raio * 1.12); _enquadra(i2, raio * 1.12, Vector3(-0.62, 0.50, 0.95).normalized(), alto)
		for f in 5: await get_tree().process_frame
		await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); var al := int(im.get_width() / 1.7); im = im.get_region(Rect2i(0, (im.get_height() - al) / 2, im.get_width(), al)); im.resize(306, 180, Image.INTERPOLATE_LANCZOS); im.save_webp("res://interface/obras/%s.webp" % k, true, 0.86)
	print("miniaturas: ", P.size())

func fotos_modelos() -> void: # uma foto de cada modelo de casa, loja e oficina, para a galeria. Lista em /tmp/modelos.json: [[nome, uso, ano, nível], ...]
	luz(Vector3(-0.45, 0.55, 0.75)); env.background_mode = Environment.BG_COLOR; env.background_color = Color("#fbf3dc"); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("#c8d6de"); env.ambient_light_energy = 0.75; DirAccess.make_dir_recursive_absolute("res://interface/modelos")
	var l: Array = JSON.parse_string(FileAccess.get_file_as_string("/tmp/modelos.json")); var chao := MeshInstance3D.new(); add_child(chao); var g := Malha.new(); g.torno("grama", Vector3(0, -0.6, 0), [Vector2(1, 0), Vector2(1, 0.6), Vector2(0, 0.6)], 48, Color(0.75, 0.85, 0.62)); chao.mesh = g.pronta(Materiais.de); var no := MeshInstance3D.new(); add_child(no)
	for k in l.size():
		var m := Malha.new(); var q := Familias.de({"k": l[k][1], "id": 7 + k, "i": 11, "y": l[k][2], "l": l[k][3], "ob": 0, "mod": l[k][0]}, Vector2(12, 12)); m.T = Transform3D(Basis(), Vector3(0, 0, q.p / 2)); q.classe.constroi(m, q.d); no.mesh = m.pronta(Materiais.de); var raio := maxf(maxf(q.w, q.p) * 0.62, 5.0)
		chao.scale = Vector3(raio * 1.12, 1, raio * 1.12); _enquadra(no, raio * 1.12, Vector3(-0.62, 0.50, 0.95).normalized(), q.h); for f in 5: await get_tree().process_frame
		await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); var al := mini(int(im.get_width() / 1.7), im.get_height()); var lg := int(al * 1.7); im = im.get_region(Rect2i((im.get_width() - lg) / 2, (im.get_height() - al) / 2, lg, al)); im.resize(306, 180, Image.INTERPOLATE_LANCZOS); im.save_webp("res://interface/modelos/%d.webp" % k, true, 0.86)
	print("modelos: ", l.size())

func fotos() -> void: # lista em /tmp/lista.json: [nome, chave, ano, nível, largura, fundo, semente]
	luz(Vector3(-0.45, 0.6, 0.75)); var L: Array = JSON.parse_string(FileAccess.get_file_as_string("/tmp/lista.json")); var no := Node3D.new(); add_child(no); var g := Malha.new(); g.quad("grama", Vector3(-300, -0.03, 300), Vector3(300, -0.03, 300), Vector3(300, -0.03, -300), Vector3(-300, -0.03, -300), Color(0.75, 0.85, 0.62)); poe(g); DirAccess.make_dir_recursive_absolute("/tmp/pb")
	for q in L:
		for c in no.get_children(): c.queue_free()
		var b := {"k": q[1], "id": int(q[6]), "i": int(q[6]) + 3, "y": int(q[2]), "l": 4 if q[0].begins_with("ant") else 2, "m": int(q[3]), "ob": 0}; if q.size() > 7 and q[7] != null: b.mod = q[7]
		if q.size() > 8: b.q = q[8]
		var r := Familias.de(b, Vector2(q[4], q[5])); var m := Malha.new(); var t0 := Time.get_ticks_msec(); var d: Dictionary = r.d.duplicate(); if OS.has_environment("LONGE"): d.longe = true; d.caixao = OS.get_environment("LONGE") == "0"
		r.classe.constroi(m, d); var i2 := MeshInstance3D.new(); i2.mesh = m.pronta(Materiais.de); no.add_child(i2); print(q[0], " ", m.triangulos(), " tri ", Time.get_ticks_msec() - t0, " ms")
		var R := maxf(q[4], q[5]); var alto: float = minf(r.h, 30.0); var alvo := Vector3(0, alto * 0.3, -float(q[5]) * 0.45); olha(alvo + Vector3(-0.55, 0.52, 0.9).normalized() * maxf(R * 1.75, alto * 2.1), alvo, 36)
		for f in 5: await get_tree().process_frame
		await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.resize(480, 300, Image.INTERPOLATE_LANCZOS); im.save_jpg("/tmp/pb/%s.jpg" % q[0], 0.9)

func lojas() -> void: # lojas em fila, com o ramo de cada uma. Lista em /tmp/lojas.json: [ramo, modelo, ano, andares]
	luz(Vector3(-0.45, 0.6, 0.75)); var g := Malha.new(); g.quad("paralelo", Vector3(-300, -0.03, 300), Vector3(300, -0.03, 300), Vector3(300, -0.03, -300), Vector3(-300, -0.03, -300), Color(0.9, 0.9, 0.88)); poe(g)
	var L: Array = JSON.parse_string(FileAccess.get_file_as_string("/tmp/lojas.json")); var m := Malha.new(); Mapa.W = 8; Mapa.H = 8
	for i in L.size():
		var b := {"k": "venda", "id": i * 7 + 3, "i": i, "y": int(L[i][2]), "l": int(L[i][3]), "ob": 0, "mod": L[i][1]}; var r := Familias.de(b, Vector2(11.9, 10.4))
		Cidade._ergue(m, {"k": "venda", "rm": L[i][0], "ano": b.y, "t": Transform3D(Basis(), Vector3((i - (L.size() - 1) / 2.0) * 12.0, 0, 0)), "r": r, "ob": false, "id": b.id, "mod": b.y > 1938, "tp": ""}, 2)
	poe(m); olha(Vector3(5, 9, 26), Vector3(0, 1.4, 0), 62 if L.size() > 4 else 50)

func ranchos() -> void: # as três etapas da moradia, cinco de cada
	luz(Vector3(-0.45, 0.6, 0.75)); var g := Malha.new(); g.quad("grama", Vector3(-300, -0.03, 300), Vector3(300, -0.03, 300), Vector3(300, -0.03, -300), Vector3(-300, -0.03, -300), Color(0.75, 0.85, 0.62)); poe(g); var m := Malha.new()
	for e in 3: for k in 6:
		var r := Ranchos.de({"id": k * 3 + e * 31 + 2, "et": e, "k": "venda" if k == 5 else "casa"}, Vector2(11, 10)); m.T = Transform3D(Basis(), Vector3((k - 2.5) * 10.5, 0, (e - 1) * 11.0)); r.classe.constroi(m, r.d)
	poe(m); olha(Vector3(-6, 21, 40), Vector3(0, 0, -1), 42)

func bens() -> void: # desenhos das mercadorias, com fundo transparente, para o alto da tela
	luz(Vector3(-0.5, 0.8, 0.7)); env.background_mode = Environment.BG_CLEAR_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.95, 0.93, 0.9); env.ambient_light_energy = 0.75; env.ssao_enabled = true; env.glow_enabled = false; DirAccess.make_dir_recursive_absolute("/tmp/bens"); var no := MeshInstance3D.new(); add_child(no)
	for k in ["ali", "mad", "ped", "arg", "fer", "car", "aco", "que", "tec", "our"]:
		var m := Malha.new(); var r := RandomNumberGenerator.new(); r.seed = 5
		match k:
			"ali":
				for q in [[-0.55, 0.0, 1.0], [0.45, -0.15, 0.9]]: m.torno("vela", Vector3(q[0], 0, q[1]), [Vector2(0.0, 0.0), Vector2(0.46, 0.04), Vector2(0.56, 0.35), Vector2(0.50, 0.75), Vector2(0.24, 0.98), Vector2(0.18, 1.04), Vector2(0.30, 1.22), Vector2(0.0, 1.2)], 14, Color("#d8bd8c") * q[2])
				var pl := m._s("planta")
				for q in [[-0.35, 0.55, "#c43a22"], [0.0, 0.7, "#d8902a"], [0.3, 0.6, "#5f9434"], [0.62, 0.48, "#c43a22"], [0.15, 0.5, "#e0b23a"]]: Lavouras.bola(pl, Vector3(q[0], 0.18, q[1]), Vector3(0.2, 0.18, 0.2), Color(q[2]).srgb_to_linear(), 0.0, 7, 10)
			"mad":
				for q in [[-0.62, 0.0], [0.0, 0.0], [0.62, 0.0], [-0.31, 0.54], [0.31, 0.54], [0.0, 1.08]]:
					var c := Color(1.0, 0.8, 0.62); m.tubo("tronco", [Vector3(q[0], q[1] + 0.3, -1.1), Vector3(q[0], q[1] + 0.3, 1.0)], [0.3, 0.3], 12, [c, c]); m.torno("cal", Vector3.ZERO, [], 3) if false else null
					var s := m._s("cal"); var k0 := s.v.size(); for i in 13: var a := TAU * i / 12.0; var R := 0.0 if i == 12 else 0.27; s.v.append(Vector3(q[0] + cos(a) * R, q[1] + 0.3 + sin(a) * R, 1.01)); s.n.append(Vector3.BACK); s.c.append(Color("#e3b77a" if i < 12 else "#b07a42").srgb_to_linear()); s.t.append_array([1.0, 0.0, 0.0, 1.0]); s.uv.append(Vector2(cos(a), sin(a)))
					for i in 12: s.i.append_array([k0 + 12, k0 + (i + 1) % 12, k0 + i])
			"ped":
				for q in [[-0.5, 0, 0.1, 0.9], [0.5, 0, 0.0, 0.85], [0.0, 0.62, 0.0, 0.8], [0.1, 0, 0.75, 0.6]]: m.T = Transform3D(Basis(Vector3.UP, r.randf_range(-0.3, 0.3)), Vector3(q[0], q[1], q[2])); m.caixa("cantaria", Vector3.ZERO, Vector3(q[3], q[3] * 0.7, q[3] * 0.8), Color(1.0, 0.98, 0.95))
			"arg":
				for y in 4: for x in 3 - (y / 3): m.caixa("cal", Vector3(-0.75 + x * 0.76 + (0.36 if y % 2 else 0.0) * (1 if y < 3 else 1), y * 0.33, 0.35), Vector3(0.72, 0.3, 0.5), Color("#c2512f") * r.randf_range(0.85, 1.1)); m.caixa("cal", Vector3(-0.75 + x * 0.76 + (0.36 if y % 2 else 0.0), y * 0.33, -0.2), Vector3(0.72, 0.3, 0.5), Color("#b0482a") * r.randf_range(0.85, 1.1))
			"fer":
				for y in 3: for x in 4 - y: m.barra("metal", Vector3(-0.75 + x * 0.5 + y * 0.25, 0.18 + y * 0.32, -0.9), Vector3(-0.75 + x * 0.5 + y * 0.25, 0.18 + y * 0.32, 0.9), 0.4, Color(0.62, 0.66, 0.70), 0.28) if false else m.caixa("metal", Vector3(-0.75 + x * 0.5 + y * 0.25, 0.02 + y * 0.32, 0.1 * y), Vector3(0.42, 0.29, 1.9), Color(0.80, 0.84, 0.90) * r.randf_range(0.85, 1.1))
			"car":
				for i in 26: var a := r.randf() * TAU; var R := r.randf() * 0.9; m.T = Transform3D(Basis.from_euler(Vector3(r.randf() * 3, r.randf() * 3, r.randf() * 3)), Vector3(cos(a) * R, 0.2 + (0.9 - R) * r.randf_range(0.3, 0.8), sin(a) * R * 0.8)); m.caixa("cal", Vector3(0, -0.16, 0), Vector3(0.36, 0.32, 0.34), Color(0.12, 0.12, 0.14) * r.randf_range(0.7, 1.6))
			"aco":
				for y in 2: for x in 3 - y: m.T = Transform3D(Basis(), Vector3(-0.7 + x * 0.7 + y * 0.35, y * 0.56, 0)); m.caixa("metal", Vector3.ZERO, Vector3(0.6, 0.10, 2.0), Color(0.72, 0.82, 0.95)); m.caixa("metal", Vector3(0, 0.10, 0), Vector3(0.12, 0.32, 2.0), Color(0.6, 0.72, 0.88)); m.caixa("metal", Vector3(0, 0.42, 0), Vector3(0.6, 0.10, 2.0), Color(0.75, 0.85, 0.98))
			"que":
				for q in [[-0.45, 0.0, "#6d3f96"], [0.45, -0.1, "#7d4aa8"], [0.0, 0.65, "#5d3486"]]: m.torno("ferro", Vector3(q[0], 0, q[1]), [Vector2(0.40, 0.0), Vector2(0.40, 0.36), Vector2(0.43, 0.38), Vector2(0.43, 0.42), Vector2(0.40, 0.44), Vector2(0.40, 0.78), Vector2(0.43, 0.80), Vector2(0.43, 0.84), Vector2(0.40, 0.86), Vector2(0.40, 1.15), Vector2(0.0, 1.15)], 16, Color(q[2]))
			"tec":
				for q in [["#2f62a8", 0.0, 0.0], ["#e0b040", 0.0, 0.42], ["#b8402c", 0.05, 0.84]]: m.tubo("vela", [Vector3(-1.0, 0.24 + q[2], q[1]), Vector3(1.0, 0.24 + q[2], q[1])], [0.25, 0.25], 14, [Color(q[0]), Color(q[0])]); m.caixa("vela", Vector3(0, q[2], 0.25 + q[1]), Vector3(1.9, 0.3, 0.42), Color(q[0]) * 0.85)
			"our":
				for y in 3: for x in 3 - y: m.T = Transform3D(Basis(), Vector3(-0.72 + x * 0.72 + y * 0.36, y * 0.36, 0.1 * x)); var L := 0.33; var c := Color(1.25, 0.86, 0.22); m.quad("cal", Vector3(-L, 0, 0.7), Vector3(L, 0, 0.7), Vector3(L * 0.7, 0.34, 0.6), Vector3(-L * 0.7, 0.34, 0.6), c); m.quad("cal", Vector3(L, 0, 0.7), Vector3(L, 0, -0.7), Vector3(L * 0.7, 0.34, -0.6), Vector3(L * 0.7, 0.34, 0.6), c * 0.85); m.quad("cal", Vector3(-L, 0, -0.7), Vector3(-L, 0, 0.7), Vector3(-L * 0.7, 0.34, 0.6), Vector3(-L * 0.7, 0.34, -0.6), c * 0.8); m.quad("cal", Vector3(-L * 0.7, 0.34, 0.6), Vector3(L * 0.7, 0.34, 0.6), Vector3(L * 0.7, 0.34, -0.6), Vector3(-L * 0.7, 0.34, -0.6), c * 1.1)
		m.T = Transform3D.IDENTITY; no.mesh = m.pronta(Materiais.de); no.scale = Vector3.ONE * (0.8 if k == "mad" else 1.0); olha(Vector3(-2.3, 2.7, 4.6), Vector3(0, 0.55, 0), 33)
		for z in 2: # fundo preto e fundo branco: da diferença sai o recorte
			RenderingServer.set_default_clear_color(Color.WHITE if z else Color.BLACK)
			for f in 14: await get_tree().process_frame
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/bens/%s%d.png" % [k, z])

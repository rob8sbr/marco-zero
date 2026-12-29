class_name Plantas
## Capim em blocos, por distância, e a mata em volta do bairro.
const BLOCO := 9.0
static var blocos_perto: Array[MultiMeshInstance3D] = []
static var blocos_longe: Array[MultiMeshInstance3D] = []

## 0 = sem capim, 1 = capim curto, 2 = moita alta
static func tipo_capim(x: float, z: float) -> int:
	if Relevo.cais(x, z) or Relevo.cidade(x, z): return 0
	if absf(x) < 10.3 and (z < -43 or z > 37 and z < 43 or z > 86): return 0
	if absf(x) < 83.0 and z > -45.2 and z < 38.2 or z > 21 and z < 38.2 or z > -45 and z < -29: return 0
	if absf(x - 48.0) < 1.7 and z < 60: return 0
	var h := Relevo.natural(x, z) - Relevo.AGUA; var o := Relevo.rn.get_noise_2d(x * 11 + 400, z * 11)
	if h < 0.42 + o * 0.35: return 0
	if h < 1.45 and o > 0.02 or o > 0.34: return 2
	return 1 if Relevo.rn.get_noise_2d(x * 17 - 90, z * 17) > -0.38 else 0

static func moita(q: int, H: float, w: float, raio: float, seg: int, seca: float, sem: int) -> ArrayMesh:
	var rg := RandomNumberGenerator.new(); rg.seed = sem; var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var k := 0
	for b in q:
		var a := rg.randf() * TAU; var rr := sqrt(rg.randf()) * raio; var o := Vector3(cos(a) * rr, 0, sin(a) * rr); var f := rg.randf() * TAU; var l := Vector3(cos(f), 0, sin(f)); var fr := Vector3(-l.z, 0, l.x); var h := H * rg.randf_range(0.55, 1.1); var cu := rg.randf_range(0.1, 0.6) * h
		for i in seg + 1:
			var y := float(i) / seg; var c := o + Vector3(0, h * (y - 0.18 * y * y * cu), 0) + fr * cu * y * y; var ww := w * (1.0 - y * y * 0.95)
			for z in ([-1, 1] if i < seg else [0]): s.set_normal((fr + Vector3.UP * 0.5).normalized()); s.set_color(Color(seca, 0, 0)); s.set_uv(Vector2(b / float(q), y)); s.add_vertex(c + l * ww * z)
		for i in seg - 1: var g := k + i * 2; for t in [g, g + 1, g + 3, g, g + 3, g + 2]: s.add_index(t)
		var u := k + (seg - 1) * 2; for t in [u, u + 1, u + 2]: s.add_index(t)
		k += seg * 2 + 1
	return s.commit()

static func pontos(x0: float, z0: float, dens: float, sem: int) -> Array: # sorteia os pés de um bloco: [curto, alto]
	var r := RandomNumberGenerator.new(); r.seed = sem; var A := PackedFloat32Array(); var B := PackedFloat32Array(); var n := int(BLOCO * BLOCO * dens)
	for k in n:
		var x := x0 + r.randf() * BLOCO; var z := z0 + r.randf() * BLOCO; var t := tipo_capim(x, z); if t == 0: continue
		if t == 2 and r.randf() < 0.5: t = 1
		if t == 2 and r.randf() > 0.42: continue
		var e := r.randf_range(0.7, 1.35); var a := r.randf() * TAU; var c := cos(a) * e; var s := sin(a) * e; var v := PackedFloat32Array([c, 0, s, x, 0, e, 0, Relevo.natural(x, z) - 0.02, -s, 0, c, z])
		if t == 1: A.append_array(v)
		else: B.append_array(v)
	return [A, B]

static func campo(pai: Node3D) -> void:
	var L := []; var x := -99.0
	while x < 99.0:
		var z := -64.0
		while z < 116.0:
			var tem := false; for i in 4: for j in 4: if tipo_capim(x + (i + 0.5) * BLOCO / 4, z + (j + 0.5) * BLOCO / 4) > 0: tem = true
			if tem: L.append([x, z])
			z += BLOCO
		x += BLOCO
	var R := []; R.resize(L.size()); var g := WorkerThreadPool.add_group_task(func(i): R[i] = [pontos(L[i][0], L[i][1], 20.0, i * 2 + 1), pontos(L[i][0], L[i][1], 8.0, i * 2 + 2)], L.size()); WorkerThreadPool.wait_for_group_task_completion(g)
	var ma := ShaderMaterial.new(); ma.shader = load("res://shaders/capim.gdshader"); var mb := ma.duplicate() as ShaderMaterial
	mb.set_shader_parameter("some_ini", 95.0); mb.set_shader_parameter("some_fim", 125.0); mb.set_shader_parameter("surge_ini", 30.0); mb.set_shader_parameter("surge_fim", 42.0)
	var ms := [[moita(10, 0.21, 0.0042, 0.17, 3, 0.0, 1), moita(18, 0.85, 0.006, 0.2, 3, 0.25, 2)], [moita(6, 0.24, 0.011, 0.24, 1, 0.0, 3), moita(9, 0.9, 0.013, 0.24, 2, 0.25, 4)]]
	for i in L.size(): for q in 2: for t in 2:
		var b: PackedFloat32Array = R[i][q][t]; if b.is_empty(): continue
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = ms[q][t]; mm.instance_count = b.size() / 12; mm.buffer = b
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = ma if q == 0 else mb; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.layers = 2
		n.visibility_range_begin = 0.0 if q == 0 else 26.0; n.visibility_range_end = 60.0 if q == 0 else 138.0; pai.add_child(n)
		if q == 0: blocos_perto.append(n)
		else: blocos_longe.append(n)

## Níveis de qualidade: menos pés de capim e distâncias menores
static func qualidade(f: float, dist: float) -> void:
	for l in [blocos_perto, blocos_longe]:
		for n: MultiMeshInstance3D in l: n.multimesh.visible_instance_count = int(n.multimesh.instance_count * f)
	if blocos_perto.is_empty(): return
	var a: ShaderMaterial = blocos_perto[0].material_override; var b: ShaderMaterial = blocos_longe[0].material_override
	a.set_shader_parameter("some_ini", dist * 0.72); a.set_shader_parameter("some_fim", dist); b.set_shader_parameter("surge_ini", dist * 0.62); b.set_shader_parameter("surge_fim", dist * 0.9)
	for n in blocos_perto: n.visibility_range_end = dist + 14.0
	for n in blocos_longe: n.visibility_range_begin = maxf(0.0, dist * 0.62 - 14.0)

static func mata() -> Array: # [espécie, variante, blocos -> transformações]
	var r := RandomNumberGenerator.new(); r.seed = 11; var D := {}; var postos := []
	for k in 5200:
		var a := r.randf() * TAU; var d := 60.0 + 380.0 * pow(r.randf(), 0.8); var x := cos(a) * d * 1.1; var z := sin(a) * d + 20.0
		if Relevo.natural(x, z) < -0.35 or absf(z - Relevo.rio(x)) < Relevo.MEIO + 7.0: continue
		if absf(x) < 104 and z > -86 and z < 40 or absf(x) < 14 or absf(z - 29) < 10 or absf(z + 37) < 10: continue
		if absf(x) < 70 and z > 40 and z < 98: continue
		if Relevo.rn.get_noise_2d(x * 1.6, z * 1.6 + 70) < -0.22: continue
		var ok := true
		for p in postos.slice(-260): if Vector2(x, z).distance_squared_to(p) < 16.0: ok = false; break
		if not ok: continue
		postos.append(Vector2(x, z)); var e: int = [0, 0, 0, 1, 1, 1, 1, 0, 1, 0, 1, 2][r.randi() % 12] if r.randf() < 0.93 else 3; var chave := Vector3i(int(floor(x / 80.0)), int(floor(z / 80.0)), e * 2 + r.randi() % 2)
		if not D.has(chave): D[chave] = []
		var es := r.randf_range(0.85, 1.45); D[chave].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(es, es * r.randf_range(0.9, 1.15), es)), Vector3(x, Relevo.natural(x, z) - 0.15, z)))
	return [D, postos.size()]

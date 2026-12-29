class_name Mapa
extends Node3D
## O mundo da partida: quadras de 12 m. Alturas, chão, água e a camada de cores por quadra (zonas, prévia, névoa).
const L := 12.0
static var W := 256
static var H := 176
static var ter := PackedByteArray()
static var alt := PackedFloat32Array() # uma altura a cada meia quadra
static var GW := 0
static var GH := 0
var mat := ShaderMaterial.new(); var agua := ShaderMaterial.new(); var sab := PackedByteArray(); var cor_img: Image; var cor_tex: ImageTexture; var zona := PackedByteArray(); var previa := {}; var mostra_zona := false; var previa_cor := Color.WHITE

static func X(i: int) -> int: return i % W
static func Y(i: int) -> int: return i / W
static func meio(i: int) -> Vector3: var x := (X(i) + 0.5) * L; var z := (Y(i) + 0.5) * L; return Vector3(x, altura(x, z), z)
static func quadra(p: Vector3) -> int: var x := int(floor(p.x / L)); var y := int(floor(p.z / L)); return y * W + x if x >= 0 and y >= 0 and x < W and y < H else -1
static func altura(x: float, z: float) -> float:
	if alt.is_empty(): return 0.0
	var a := clampf(x / L * 2.0, 0.0, GW - 1.01); var b := clampf(z / L * 2.0, 0.0, GH - 1.01); var i := int(a); var j := int(b); var u := a - i; var v := b - j; var k := j * GW + i
	return lerpf(lerpf(alt[k], alt[k + 1], u), lerpf(alt[k + GW], alt[k + GW + 1], u), v)
static func tipo(x: float, z: float) -> int: var i := quadra(Vector3(x, 0, z)); return ter[i] if i >= 0 else 0
static func sobre(x: float, z: float) -> float: return maxf(altura(x, z), 1.5 if tipo(x, z) < 2 else -99.0) # altura da via, com ponte sobre a água

static func dist_ate(f: Callable) -> PackedInt32Array: # quadras até a mais próxima que cumpre f
	var d := PackedInt32Array(); d.resize(W * H); d.fill(99); var q := PackedInt32Array()
	for i in W * H: if f.call(ter[i]): d[i] = 0; q.append(i)
	var k := 0
	while k < q.size():
		var i := q[k]; k += 1; var x := i % W; var y := i / W
		if d[i] >= 14: continue
		for o in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			var a: int = x + o[0]; var b: int = y + o[1]; if a < 0 or b < 0 or a >= W or b >= H: continue
			var j := b * W + a; if d[j] > d[i] + 1: d[j] = d[i] + 1; q.append(j)
	return d

func cria(m: Dictionary) -> void:
	W = int(m.W); H = int(m.H); ter = Marshalls.base64_to_raw(m.ter); GW = W * 2 + 1; GH = H * 2 + 1; for c in get_children(): c.queue_free()
	var terra := dist_ate(func(t): return t >= 2); var agu := dist_ate(func(t): return t < 2); var planicie := dist_ate(func(t): return t <= 2); var serra := dist_ate(func(t): return t < 4); var rn := FastNoiseLite.new(); rn.seed = 5; rn.frequency = 0.01
	var h := PackedFloat32Array(); h.resize(W * H)
	for i in W * H:
		var x := i % W; var y := i / W; var n := rn.get_noise_2d(x * 7, y * 7); var n2 := rn.get_noise_2d(x * 23 + 90, y * 23)
		match ter[i]:
			0: h[i] = -1.6 - minf(terra[i], 7) * 1.1
			1: h[i] = -1.5 - minf(terra[i], 4) * 0.6
			2: h[i] = 1.25 + minf(agu[i], 6) * 0.14 + maxf(0.0, n) * 1.3
			3: h[i] = 2.6 + minf(planicie[i], 5) * (3.4 + n * 1.6) + n2 * 1.6
			_: h[i] = 13.0 + minf(planicie[i], 9) * 4.0 + minf(serra[i], 10) * (7.0 + n * 3.0) + n2 * 9.0
	alt.resize(GW * GH)
	for b in GH: for a in GW: # média das quadras em volta de cada ponto
		var x := (a - 1) / 2; var y := (b - 1) / 2; var s := 0.0; var k := 0
		for q in ([0, 1] if b % 2 == 0 else [0]): for p in ([0, 1] if a % 2 == 0 else [0]):
			var u := clampi((a / 2 - 1 + p) if a % 2 == 0 else a / 2, 0, W - 1); var v := clampi((b / 2 - 1 + q) if b % 2 == 0 else b / 2, 0, H - 1); s += h[v * W + u]; k += 1
		alt[b * GW + a] = s / k
	mat.shader = load("res://shaders/chao.gdshader")
	for q in [["grama", "grama"], ["terra", "terra"], ["leito", "areia"], ["rocha", "rocha"]]: mat.set_shader_parameter(q[0] + "_cor", Materiais.tex(q[1] + "_cor.jpg")); mat.set_shader_parameter(q[0] + "_normal", Materiais.tex(q[1] + "_normal.jpg"))
	mat.set_shader_parameter("piso_cor", Materiais.tex("concreto_cor.jpg")); uso_tex = null; mat.set_shader_parameter("uso", null)
	sab.resize(W * H); sab.fill(1); zona.resize(W * H); zona.fill(0); cor_img = Image.create(W, H, false, Image.FORMAT_RGBA8); cor_tex = ImageTexture.create_from_image(cor_img); mat.set_shader_parameter("capa", cor_tex); mat.set_shader_parameter("tam", Vector2(W, H) * L)
	RenderingServer.global_shader_parameter_set("nivel_agua", 0.0)
	var P := 32; var M := []; var ch := []; for y in range(0, H, P): for x in range(0, W, P): ch.append([x, y])
	M.resize(ch.size()); var g := WorkerThreadPool.add_group_task(func(i): M[i] = [_pedaco(ch[i][0], ch[i][1], P, 1), _pedaco(ch[i][0], ch[i][1], P, 4)], ch.size()); WorkerThreadPool.wait_for_group_task_completion(g)
	for i in ch.size(): for q in 2:
		var n := MeshInstance3D.new(); var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, M[i][q]); n.mesh = am; n.material_override = mat; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visibility_range_begin = 0.0 if q == 0 else 900.0; n.visibility_range_end = 900.0 if q == 0 else 0.0; add_child(n)
	agua.shader = load("res://shaders/agua_simples.gdshader"); agua.set_shader_parameter("ondas", Materiais.tex("ondas_normal.png")); agua.set_shader_parameter("ruidos", Materiais.tex("ruidos.png"))
	var w := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(W * L + 3000, H * L + 3000); pm.subdivide_width = 24; pm.subdivide_depth = 24; w.mesh = pm; w.material_override = agua; w.position = Vector3(W * L / 2, 0, H * L / 2); w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(w)
	var f := MeshInstance3D.new(); var pf := PlaneMesh.new(); pf.size = pm.size; f.mesh = pf; f.position = w.position + Vector3(0, -9.5, 0); var mf := StandardMaterial3D.new(); mf.albedo_color = Color("#4a4a3a"); f.material_override = mf; add_child(f)

func _pedaco(x0: int, y0: int, p: int, passo: int) -> Array: # malha do chão; passo em meias quadras
	var v := PackedVector3Array(); var n := PackedVector3Array(); var t := PackedFloat32Array(); var i := PackedInt32Array(); var a1 := mini((x0 + p) * 2, W * 2); var b1 := mini((y0 + p) * 2, H * 2); var e := L * 0.5; var nx := 0
	for b in range(y0 * 2, b1 + 1, passo):
		nx = 0
		for a in range(x0 * 2, a1 + 1, passo):
			var k := b * GW + a; v.append(Vector3(a * e, alt[k] - (0.6 if passo > 1 else 0.0), b * e)); var l := alt[k - 1] if a > 0 else alt[k]; var r := alt[k + 1] if a < GW - 1 else alt[k]; var c := alt[k - GW] if b > 0 else alt[k]; var d := alt[k + GW] if b < GH - 1 else alt[k]; n.append(Vector3(l - r, 2 * e, c - d).normalized()); t.append_array([1.0, 0.0, 0.0, 1.0]); nx += 1
	for j in v.size() / nx - 1: for q in nx - 1: var a := j * nx + q; i.append_array([a, a + 1, a + nx + 1, a, a + nx + 1, a + nx])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_TANGENT] = t; ar[Mesh.ARRAY_INDEX] = i; return ar

const COR_Z := {1: Color(0.20, 0.47, 0.90), 2: Color(0.93, 0.62, 0.12), 3: Color(0.62, 0.74, 0.16), 4: Color(0.12, 0.50, 0.30), 6: Color(0.60, 0.35, 0.75), 7: Color(0.55, 0.55, 0.60), 8: Color(0.45, 0.32, 0.22)}
func pinta() -> void: # alfa: 0 a 0,5 = cor por cima; canal separado para a névoa (alfa 1 = desconhecido)
	var d := PackedByteArray(); d.resize(W * H * 4)
	for i in W * H:
		var c := Color(0, 0, 0, 0)
		if not sab[i]: c = Color(0, 0, 0, 1)
		elif previa.has(i): c = Color(previa_cor, 0.45)
		elif mostra_zona and zona[i] and COR_Z.has(zona[i]): c = Color(COR_Z[zona[i]], 0.30)
		if c.a > 0: var k := i * 4; d[k] = c.r8; d[k + 1] = c.g8; d[k + 2] = c.b8; d[k + 3] = c.a8
	cor_img.set_data(W, H, false, Image.FORMAT_RGBA8, d); cor_tex.update(cor_img)

var uso_tex: ImageTexture
func uso(d: PackedByteArray) -> void:
	var im := Image.create_from_data(W, H, false, Image.FORMAT_RG8, d)
	if uso_tex and uso_tex.get_size() == Vector2(W, H): uso_tex.update(im)
	else: uso_tex = ImageTexture.create_from_image(im)
	mat.set_shader_parameter("uso", uso_tex)
func raio(o: Vector3, d: Vector3) -> Vector3: # onde a linha de visão toca o chão
	var t := 0.0
	if o.y > 130.0 and d.y < 0: t = (130.0 - o.y) / d.y
	while t < 6000.0:
		var p := o + d * t; var h := maxf(altura(p.x, p.z), 0.0); if p.y <= h: return p
		t += maxf(0.6, (p.y - h) * 0.45)
	return Vector3.INF

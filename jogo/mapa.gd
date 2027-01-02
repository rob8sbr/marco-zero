class_name Mapa
extends Node3D
## O mundo da partida: quadras de 12 m. Alturas, chão, água e a camada de cores por quadra (zonas, prévia, névoa).
const L := 12.0
const F := 4 # pontos de altura por quadra: um a cada 3 m
static var W := 256
static var H := 176
static var ter := PackedByteArray()
static var alt := PackedFloat32Array() # uma altura a cada 3 m
static var GW := 0
static var GH := 0
var mat := ShaderMaterial.new(); var agua := ShaderMaterial.new(); var sab := PackedByteArray(); var cor_img: Image; var cor_tex: ImageTexture; var zona := PackedByteArray(); var previa := {}; var mostra_zona := false; var mostra_vale := true; var lente_so := false; var previa_cor := Color.WHITE; var valido := PackedByteArray(); var lente_m := PackedByteArray(); var lente_c := []

static func X(i: int) -> int: return i % W
static func Y(i: int) -> int: return i / W
static func meio(i: int) -> Vector3: var x := (X(i) + 0.5) * L; var z := (Y(i) + 0.5) * L; return Vector3(x, altura(x, z), z)
static func quadra(p: Vector3) -> int: var x := int(floor(p.x / L)); var y := int(floor(p.z / L)); return y * W + x if x >= 0 and y >= 0 and x < W and y < H else -1
static func altura(x: float, z: float) -> float:
	if alt.is_empty(): return 0.0
	var a := clampf(x / L * F, 0.0, GW - 1.01); var b := clampf(z / L * F, 0.0, GH - 1.01); var i := int(a); var j := int(b); var u := a - i; var v := b - j; var k := j * GW + i
	return lerpf(lerpf(alt[k], alt[k + 1], u), lerpf(alt[k + GW], alt[k + GW + 1], u), v)
static func tipo(x: float, z: float) -> int: var i := quadra(Vector3(x, 0, z)); return ter[i] if i >= 0 else 0
static var vau := PackedByteArray(); static var rua := PackedByteArray() # baixios; vias de cada quadra (de cidade.gd)
static func a_vau(x: float, z: float) -> bool: var i := quadra(Vector3(x, 0, z)); return i >= 0 and i < vau.size() and vau[i] > 0 and (i >= rua.size() or rua[i] < 3)
static func sobre(x: float, z: float) -> float: return maxf(altura(x, z), (-0.12 if a_vau(x, z) else 1.5) if tipo(x, z) < 2 else -99.0) # altura da via, com ponte sobre a água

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
	W = int(m.W); H = int(m.H); ter = Marshalls.base64_to_raw(m.ter); vau = Marshalls.base64_to_raw(m.vau); rua = PackedByteArray(); GW = W * F + 1; GH = H * F + 1; for c in get_children(): c.queue_free()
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
	var ruim := FastNoiseLite.new(); ruim.seed = 11; ruim.frequency = 0.035; var ruim2 := FastNoiseLite.new(); ruim2.seed = 23; ruim2.frequency = 0.13
	var costa := PackedByteArray(); costa.resize(W * H) # quadras com terra e água por perto
	for i in W * H: costa[i] = 1 if (terra[i] <= 2 and terra[i] > 0) or (agu[i] <= 2 and agu[i] > 0) else 0
	var L3 := []; L3.resize(GH); var gp := WorkerThreadPool.add_group_task(func(b): L3[b] = _alturas(b, h, costa, ruim, ruim2), GH); WorkerThreadPool.wait_for_group_task_completion(gp)
	alt = PackedFloat32Array(); for q in L3: alt.append_array(q)
	mat.shader = load("res://shaders/chao.gdshader")
	for q in [["grama", "grama"], ["terra", "terra"], ["leito", "areia"], ["rocha", "rocha"]]: mat.set_shader_parameter(q[0] + "_cor", Materiais.tex(q[1] + "_cor.jpg")); mat.set_shader_parameter(q[0] + "_normal", Materiais.tex(q[1] + "_normal.jpg"))
	mat.set_shader_parameter("piso_cor", Materiais.tex("concreto_cor.jpg")); uso_tex = null; mat.set_shader_parameter("uso", null)
	sab.resize(W * H); sab.fill(1); zona.resize(W * H); zona.fill(0); cor_img = Image.create(W, H, false, Image.FORMAT_RGBA8); cor_tex = ImageTexture.create_from_image(cor_img); mat.set_shader_parameter("capa", cor_tex); mat.set_shader_parameter("capa_l", cor_tex); dono_novo = {}; var dv := PackedByteArray(); dv.resize(W * H * 32); dv.fill(128); _dono_poe(dv); mat.set_shader_parameter("ruidos", Materiais.tex("ruidos.png")); mat.set_shader_parameter("tam", Vector2(W, H) * L)
	RenderingServer.global_shader_parameter_set("nivel_agua", 0.0)
	var P := 16; var M := []; var ch := []
	for y in range(0, H, P): for x in range(0, W, P): ch.append([x, y])
	M.resize(ch.size()); var g := WorkerThreadPool.add_group_task(func(i): M[i] = [_pedaco(ch[i][0], ch[i][1], P, 1), _pedaco(ch[i][0], ch[i][1], P, 2), _pedaco(ch[i][0], ch[i][1], P, 8)], ch.size()); WorkerThreadPool.wait_for_group_task_completion(g)
	for i in ch.size(): for q in 3:
		var n := MeshInstance3D.new(); var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, M[i][q]); n.mesh = am; n.material_override = mat; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visibility_range_begin = [0.0, 300.0, 950.0][q]; n.visibility_range_end = [300.0, 950.0, 0.0][q]; add_child(n)
	agua.shader = load("res://shaders/agua_simples.gdshader"); agua.set_shader_parameter("ondas", Materiais.tex("ondas_normal.png")); agua.set_shader_parameter("ruidos", Materiais.tex("ruidos.png"))
	var w := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(W * L + 3000, H * L + 3000); pm.subdivide_width = 24; pm.subdivide_depth = 24; w.mesh = pm; w.material_override = agua; w.position = Vector3(W * L / 2, 0, H * L / 2); w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(w); Mare.aplica(self, agua, w)
	var f := MeshInstance3D.new(); var pf := PlaneMesh.new(); pf.size = pm.size; f.mesh = pf; f.position = w.position + Vector3(0, -9.5, 0); var mf := StandardMaterial3D.new(); mf.albedo_color = Color("#4a4a3a"); f.material_override = mf; add_child(f)

static func _raso(i: int) -> float: return 1.0 if vau[i] else 0.0
static func _alturas(b: int, h: PackedFloat32Array, costa: PackedByteArray, r1: FastNoiseLite, r2: FastNoiseLite) -> PackedFloat32Array: # uma linha de alturas. A praia avança para dentro da água: toda quadra de terra fica inteira no seco
	var o := PackedFloat32Array(); o.resize(GW); var fz := float(b) / F; var iy := mini(int(fz), H - 1); var cy := fz - 0.5; var y0 := int(floor(cy)); var ty := cy - y0; var ya := clampi(y0, 0, H - 1) * W; var yb := clampi(y0 + 1, 0, H - 1) * W
	for a in GW:
		if a > 0: _baixio(o, a - 1, b, ya, yb, ty, r2)
		var fx := float(a) / F; var ix := mini(int(fx), W - 1); var cx := fx - 0.5; var x0 := int(floor(cx)); var tx := cx - x0; var xa := clampi(x0, 0, W - 1); var xb := clampi(x0 + 1, 0, W - 1)
		if not costa[iy * W + ix]: o[a] = lerpf(lerpf(h[ya + xa], h[ya + xb], tx), lerpf(h[yb + xa], h[yb + xb], tx), ty); continue
		var hl := 0.0; var wl := 0.0; var hw := 0.0; var ww := 0.0
		for q in 4:
			var j := (ya if q < 2 else yb) + (xa if q % 2 == 0 else xb); var w := (1.0 - tx if q % 2 == 0 else tx) * (1.0 - ty if q < 2 else ty) + 0.001
			if ter[j] >= 2: hl += h[j] * w; wl += w
			else: hw += h[j] * w; ww += w
		var dt := 99.0; var da := 99.0; var rio := false # distâncias, em metros, até a terra e até a água mais próximas
		for v in range(maxi(iy - 1, 0), mini(iy + 2, H)): for u in range(maxi(ix - 1, 0), mini(ix + 2, W)):
			var ex := maxf(maxf(u - fx, fx - u - 1.0), 0.0) * L; var ez := maxf(maxf(v - fz, fz - v - 1.0), 0.0) * L; var d := sqrt(ex * ex + ez * ez); var t := ter[v * W + u]
			if t >= 2: var k := maxf(4.0 - absf(d - dt), 0.0) / 4.0; dt = minf(d, dt) - k * k
			else:
				if d < da: da = d; rio = t == 1
		dt = maxf(dt, 0.0); var nn := r1.get_noise_2d(fx * L, fz * L) * 0.7 + r2.get_noise_2d(fx * L, fz * L) * 0.45; var off := (1.5 + nn * 1.3) if rio else (3.4 + nn * 3.0); off = maxf(off, 0.5)
		if dt <= 0.01: # terra: sobe da praia até o chão firme
			o[a] = lerpf(0.42 + off * 0.07, hl / maxf(wl, 0.001) if wl > 0.0 else 1.3, smoothstep(0.0, 7.0, da))
			if a % F == 0 and b % F == 0 and ix > 0 and iy > 0: # dois rios que só se tocam na quina: abre a passagem
				var A := ter[iy * W + ix] < 2; var B := ter[iy * W + ix - 1] < 2; var C := ter[(iy - 1) * W + ix] < 2; var D := ter[(iy - 1) * W + ix - 1] < 2
				if A == D and B == C and A != B: o[a] = -0.9
		else:
			var q := dt - off; o[a] = minf(-q * 0.17 + 0.02, 0.55) if q < 0.0 else maxf(-q * 0.34, minf(hw / maxf(ww, 0.001), -0.9) if ww > 0.0 else -1.6)
	_baixio(o, GW - 1, b, ya, yb, ty, r2); return o
static func _baixio(o: PackedFloat32Array, a: int, b: int, ya: int, yb: int, ty: float, r2: FastNoiseLite) -> void: # onde o rio dá passagem a pé, o fundo sobe até um palmo da superfície
	if o[a] > -0.2: return
	var cx := float(a) / F - 0.5; var x0 := int(floor(cx)); var tx := cx - x0; var xa := clampi(x0, 0, W - 1); var xb := clampi(x0 + 1, 0, W - 1); var w := lerpf(lerpf(_raso(ya + xa), _raso(ya + xb), tx), lerpf(_raso(yb + xa), _raso(yb + xb), tx), ty)
	if w > 0.02: o[a] = lerpf(o[a], maxf(o[a], -0.21 + r2.get_noise_2d(a * 3.0, b * 3.0) * 0.12), smoothstep(0.05, 0.6, w))

func _pedaco(x0: int, y0: int, p: int, passo: int) -> Array: # malha do chão; passo em pontos de 3 m. A saia fecha a emenda entre níveis
	var v := PackedVector3Array(); var n := PackedVector3Array(); var t := PackedFloat32Array(); var i := PackedInt32Array(); var a0 := x0 * F; var b0 := y0 * F; var a1 := mini((x0 + p) * F, W * F); var b1 := mini((y0 + p) * F, H * F); var e := L / F; var nx := (a1 - a0) / passo + 1; var ny := (b1 - b0) / passo + 1; var bx := -(0.5 if passo > 2 else 0.0)
	for q in range(-1, ny + 1):
		for u in range(-1, nx + 1):
			var saia := q < 0 or u < 0 or q == ny or u == nx; var a := a0 + clampi(u, 0, nx - 1) * passo; var b := b0 + clampi(q, 0, ny - 1) * passo; var k := b * GW + a; v.append(Vector3(a * e, alt[k] + bx - ((1.2 if passo < 3 else 5.0) if saia else 0.0), b * e))
			var s := mini(passo, 2); var l := alt[k - mini(s, a)]; var r := alt[k + mini(s, GW - 1 - a)]; var c := alt[k - GW * mini(s, b)]; var d := alt[k + GW * mini(s, GH - 1 - b)]; n.append(Vector3(l - r, 2 * e * s, c - d).normalized()); t.append_array([1.0, 0.0, 0.0, 1.0])
	var N := nx + 2
	for j in ny + 1: for q in N - 1: var a := j * N + q; i.append_array([a, a + 1, a + N + 1, a, a + N + 1, a + N])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_TANGENT] = t; ar[Mesh.ARRAY_INDEX] = i; return ar

const COR_Z := {1: Color(0.20, 0.47, 0.90), 2: Color(0.93, 0.62, 0.12), 3: Color(0.62, 0.74, 0.16), 4: Color(0.12, 0.50, 0.30), 6: Color(0.60, 0.35, 0.75), 7: Color(0.55, 0.55, 0.60), 8: Color(0.45, 0.32, 0.22)}
var base := PackedByteArray()
var dono_tex: ImageTexture; var dono_t := -1; var dono_novo := {}
func dono(vias: Dictionary, road: PackedByteArray) -> void: # em outra linha de execução: cada pedaço de 3 m fica com a quadra do seu lado da rua
	dono_novo = {v = vias.duplicate(), r = road.duplicate()}; _dono_anda()
func _dono_anda() -> void:
	if dono_t >= 0 or dono_novo.is_empty(): return
	var q := dono_novo; dono_novo = {}; var w := W; var h := H; var te := ter; var saida := {}
	dono_t = WorkerThreadPool.add_task(func(): saida.d = Mapa._dono(q.v, q.r, w, h, te))
	while not WorkerThreadPool.is_task_completed(dono_t): await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(dono_t); dono_t = -1
	if w == W and h == H: _dono_poe(saida.d)
	_dono_anda()
func _dono_poe(d: PackedByteArray) -> void:
	var im := Image.create_from_data(W * 4, H * 4, false, Image.FORMAT_RG8, d)
	if dono_tex and dono_tex.get_size() == Vector2(W * 4, H * 4): dono_tex.update(im)
	else: dono_tex = ImageTexture.create_from_image(im)
	mat.set_shader_parameter("dono", dono_tex)
static func _dono(vias: Dictionary, road: PackedByteArray, w: int, h: int, te: PackedByteArray) -> PackedByteArray:
	var d := PackedByteArray(); d.resize(w * h * 32); d.fill(128); var seg := {}; var perto := {}
	for i in vias:
		if vias[i].t < 3: continue
		for j in vias[i].a:
			if not vias.has(int(j)) or vias[int(j)].t < 3: continue
			var a: Vector2 = vias[i].p / L; var b: Vector2 = vias[int(j)].p / L; var c := Vector2i(floori((a.x + b.x) / 2), floori((a.y + b.y) / 2)); if not seg.has(c): seg[c] = []
			seg[c].append(a); seg[c].append(b)
		for y in range(-1, 2): for x in range(-1, 2): perto[Vector2i(i % w + x, i / w + y)] = true
	for c in perto:
		if c.x < 1 or c.y < 1 or c.x >= w - 1 or c.y >= h - 1: continue
		var S := PackedVector2Array(); for y in range(-2, 3): for x in range(-2, 3): var k := Vector2i(c.x + x, c.y + y); if seg.has(k): S.append_array(PackedVector2Array(seg[k]))
		if S.is_empty(): continue
		var V := []; for y in range(-1, 2): for x in range(-1, 2): var i: int = (c.y + y) * w + c.x + x; if (road[i] < 3) and te[i] > 1: V.append(Vector2(c.x + x + 0.5, c.y + y + 0.5))
		for sy in 4: for sx in 4:
			var p := Vector2(c.x + (sx + 0.5) / 4.0, c.y + (sy + 0.5) / 4.0); var melhor := 9.0; var q := Vector2(-1, -1)
			for v in V:
				var e: float = p.distance_squared_to(v); if e >= melhor or e > 1.7: continue
				var livre := true
				for k in range(0, S.size(), 2):
					var a := S[k]; var b := S[k + 1]; var r := b - a; var s: Vector2 = v - p; var den := r.x * s.y - r.y * s.x; if absf(den) < 1e-6: continue
					var u := ((p.x - a.x) * s.y - (p.y - a.y) * s.x) / den; if u < -0.02 or u > 1.02: continue
					var t := ((p.x - a.x) * r.y - (p.y - a.y) * r.x) / den; if t >= 0.0 and t <= 1.0: livre = false; break
				if livre: melhor = e; q = v
			if q.x < 0.0: continue
			var o: int = ((c.y * 4 + sy) * w * 4 + c.x * 4 + sx) * 2; d[o] = 128 + floori(q.x) - c.x; d[o + 1] = 128 + floori(q.y) - c.y
	return d
func pinta() -> void: # cores por quadra; alfa 1 = terra desconhecida
	base = PackedByteArray(); base.resize(W * H * 4); var tv := valido.size() == W * H; var tl := lente_m.size() == W * H
	for i in W * H:
		if not sab[i]: base[i * 4 + 3] = 255; continue
		var c: Color
		if mostra_zona and zona[i] and COR_Z.has(zona[i]) and (not tl or lente_so): c = Color(COR_Z[zona[i]], 0.40)
		elif tv and valido[i] and mostra_vale: c = Color(0.25, 0.80, 0.42, 0.40)
		elif tl:
			if not lente_m[i]: continue
			if lente_m[i] & 64: # lençol freático por baixo: o desenho do chão põe os pontos
				var q := lente_m[i] & 63; var j := i * 4; if q: c = Color(lente_c[q - 1], 1.0); base[j] = c.r8; base[j + 1] = c.g8; base[j + 2] = c.b8; base[j + 3] = 112
				else: base[j + 3] = 120
				continue
			c = Color(lente_c[mini(lente_m[i], lente_c.size()) - 1], 0.40)
		else: continue
		var k := i * 4; base[k] = c.r8; base[k + 1] = c.g8; base[k + 2] = c.b8; base[k + 3] = c.a8
	so_previa()
func so_previa() -> void: # o que segue o mouse, sem refazer o resto
	if base.size() != W * H * 4: return
	var d := base.duplicate(); var c := Color(previa_cor, 0.40)
	for i in previa: if i >= 0 and i < W * H and d[i * 4 + 3] != 255: var k: int = i * 4; d[k] = c.r8; d[k + 1] = c.g8; d[k + 2] = c.b8; d[k + 3] = c.a8
	cor_img.set_data(W, H, false, Image.FORMAT_RGBA8, d); cor_tex.update(cor_img)

func aneis(l: Array) -> void: # [centro, raio em metros, 1 se é o novo]
	var v := PackedVector4Array()
	for q in l.slice(0, 24): v.append(Vector4(q[0].x, q[0].z, q[1], q[2]))
	var n := v.size()
	while v.size() < 24: v.append(Vector4.ZERO)
	mat.set_shader_parameter("aneis", v); mat.set_shader_parameter("n_aneis", n)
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
func _exit_tree() -> void:
	if dono_t >= 0: WorkerThreadPool.wait_for_task_completion(dono_t); dono_t = -1

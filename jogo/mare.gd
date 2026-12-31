class_name Mare
# Movimento da água: ondas que chegam à costa e correnteza dos rios até a foz.
# costa: por ponto de 6 m, R = metros até a areia, G = força da onda (0 no rio, menor em baía fechada)
# fluxo: por quadra, RG = rumo e velocidade da corrente
static var fl := PackedVector2Array(); static var quedas := PackedFloat32Array(); const VEL := 2.9 # metros por segundo na corrente mais forte; o mesmo número está no shader
const R := 2; const ALCANCE := 46.0 # metros da areia em que há onda
const V8 := [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [1, -1], [-1, 1], [-1, -1]]

static func aplica(mapa: Node3D, agua: ShaderMaterial, plano: MeshInstance3D) -> void:
	var W := Mapa.W; var H := Mapa.H; var L := Mapa.L
	fl = corrente(Mapa.ter, W, H); var f := abrigo(W, H, fl); _quedas(f); var qa := _alarga(quedas); var ca := PackedColorArray(); ca.resize(W * H) # B: 1 na água tranquila (baía, lago); A: água agitada por pedras
	for i in W * H: ca[i] = Color(fl[i].x, fl[i].y, 1.0 - f[i] if Mapa.ter[i] != 1 else 1.0 - smoothstep(0.05, 0.4, fl[i].length()), qa[i] if Mapa.ter[i] == 1 else 0.0)
	var img := Image.create_from_data(W, H, false, Image.FORMAT_RGBAF, ca.to_byte_array()); img.convert(Image.FORMAT_RGBAH); agua.set_shader_parameter("fluxo", ImageTexture.create_from_image(img))
	var d := distancias(W, H); var A := W * R; var c := PackedVector2Array(); c.resize(A * H * R)
	for i in c.size(): var j := (i / A / R) * W + (i % A) / R; c[i] = Vector2(d[i], maxf(f[j], 0.08) if Mapa.ter[j] != 1 else 0.0)
	img = Image.create_from_data(A, H * R, false, Image.FORMAT_RGF, c.to_byte_array()); img.convert(Image.FORMAT_RGH); agua.set_shader_parameter("costa", ImageTexture.create_from_image(img)); agua.set_shader_parameter("tam", Vector2(W, H) * L)
	var perto := PackedByteArray(); perto.resize(W * H) # quadras cuja água tem relevo próprio
	for i in W * H:
		var x := i % W; var y := i / W; if Mapa.ter[i] > 1: continue
		if Mapa.ter[i] == 0: var k := y * R * A + x * R; perto[i] = 255 if minf(minf(d[k], d[k + 1]), minf(d[k + A], d[k + A + 1])) < ALCANCE + 9.0 else 0
		else:
			for v in range(maxi(y - 2, 0), mini(y + 3, H)): for u in range(maxi(x - 2, 0), mini(x + 3, W)): if Mapa.ter[v * W + u] == 0: perto[i] = 255
	agua.set_shader_parameter("mascara", ImageTexture.create_from_image(Image.create_from_data(W, H, false, Image.FORMAT_R8, perto))); plano.set_instance_shader_parameter("recorte", 1.0)
	for y in range(0, H, 16): for x in range(0, W, 16):
		for q in [[4, 0.0, 420.0], [1, 420.0, 0.0]]:
			var m := _malha(perto, x, y, q[0]); if m == null: break
			var n := MeshInstance3D.new(); n.mesh = m; n.material_override = agua; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visibility_range_begin = q[1]; n.visibility_range_end = q[2]; mapa.add_child(n)

static func rumo(p: Vector2) -> Vector2: # corrente no ponto, suave entre quadras
	var u := p.x / Mapa.L - 0.5; var v := p.y / Mapa.L - 0.5; var a := clampi(int(floor(u)), 0, Mapa.W - 2); var b := clampi(int(floor(v)), 0, Mapa.H - 2); var i := b * Mapa.W + a; if i + Mapa.W + 1 >= fl.size(): return Vector2.ZERO
	return fl[i].lerp(fl[i + 1], clampf(u - a, 0, 1)).lerp(fl[i + Mapa.W].lerp(fl[i + Mapa.W + 1], clampf(u - a, 0, 1)), clampf(v - b, 0, 1))
static func _sorte(i: int) -> float: return fposmod(sin(float(i) * 12.9898) * 43758.5453, 1.0)
static func _quedas(f: PackedFloat32Array) -> void: # corredeiras no rio (1), baixios (0,6) e pedras na costa aberta (0,5)
	var W := Mapa.W; var H := Mapa.H; quedas = PackedFloat32Array(); quedas.resize(W * H); var L := []; for i in W * H: if Mapa.ter[i] < 2: L.append([_sorte(i), i])
	L.sort(); var pos := []; var mar := []
	for i in W * H: if Mapa.vau[i]: quedas[i] = 0.6
	for q in L:
		var i: int = q[1]; var x := i % W; var y := i / W; if x < 3 or y < 3 or x > W - 4 or y > H - 4: continue
		if Mapa.ter[i] == 1:
			if fl[i].length() < 0.62 or pos.any(func(o): return absi(o.x - x) + absi(o.y - y) < 26): continue
			var perto := false; for v in range(-4, 5): for u in range(-4, 5): var j := i + v * W + u; if j >= 0 and j < W * H and Mapa.vau[j]: perto = true
			if perto: continue
			pos.append(Vector2i(x, y)); for v in range(-2, 3): for u in range(-2, 3): if u * u + v * v < 6 and Mapa.ter[i + v * W + u] == 1: quedas[i + v * W + u] = 1.0
		elif f[i] > 0.18:
			var terra := false; for v in range(-3, 4): for u in range(-3, 4): if Mapa.ter[i + v * W + u] > 1: terra = true
			if not terra or mar.any(func(o): return absi(o.x - x) + absi(o.y - y) < 15): continue
			mar.append(Vector2i(x, y)); quedas[i] = 0.5; for e in V8: if Mapa.ter[i + e[1] * W + e[0]] == 0 and _sorte(i + e[0] * 7 + e[1] * 31) < 0.4: quedas[i + e[1] * W + e[0]] = 0.5
static func _alarga(q: PackedFloat32Array) -> PackedFloat32Array: # a água segue agitada um pouco rio abaixo
	var o := q.duplicate(); for i in q.size(): if q[i] > 0.0 and Mapa.ter[i] == 1: for k in [1, 2]: var x := roundi(i % Mapa.W + fl[i].normalized().x * k); var y := roundi(i / Mapa.W + fl[i].normalized().y * k); var j := y * Mapa.W + x; if x >= 0 and y >= 0 and x < Mapa.W and y < Mapa.H and Mapa.ter[j] == 1: o[j] = maxf(o[j], q[i] * (0.7 if k == 1 else 0.35))
	return o

static func _malha(perto: PackedByteArray, x0: int, y0: int, p: int) -> ArrayMesh:
	var v := PackedVector3Array(); var ix := PackedInt32Array(); var e := Mapa.L / p
	for y in range(y0, mini(y0 + 16, Mapa.H)): for x in range(x0, mini(x0 + 16, Mapa.W)):
		if not perto[y * Mapa.W + x]: continue
		var k := v.size()
		for b in p + 1: for a in p + 1: v.append(Vector3(x * Mapa.L + a * e, 0, y * Mapa.L + b * e))
		for b in p: for a in p: var g := k + b * (p + 1) + a; ix.append_array([g, g + 1, g + p + 2, g, g + p + 2, g + p + 1])
	if v.is_empty(): return null
	var n := PackedVector3Array(); n.resize(v.size()); n.fill(Vector3.UP); var o := []; o.resize(Mesh.ARRAY_MAX); o[Mesh.ARRAY_VERTEX] = v; o[Mesh.ARRAY_NORMAL] = n; o[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o); m.custom_aabb = m.get_aabb().grow(1.5); return m

static func distancias(W: int, H: int) -> PackedFloat32Array: # duas passadas; a margem de verdade vem do relevo de 3 m
	var A := W * R; var B := H * R; var d := PackedFloat32Array(); d.resize(A * B); var e := Mapa.L / R; var g := e * 1.41421; var pa := Mapa.F / R
	for b in B: for a in A:
		var h := Mapa.alt[(b * pa + pa / 2) * Mapa.GW + a * pa + pa / 2]; d[b * A + a] = 0.0 if h >= 0.0 else (-h * 3.0 if h > -0.8 else 200.0)
	for b in B: for a in A:
		var i := b * A + a; var m := d[i]; if m == 0.0: continue
		if a: m = minf(m, d[i - 1] + e)
		if b:
			m = minf(m, d[i - A] + e)
			if a: m = minf(m, d[i - A - 1] + g)
			if a < A - 1: m = minf(m, d[i - A + 1] + g)
		d[i] = m
	for b in range(B - 1, -1, -1): for a in range(A - 1, -1, -1):
		var i := b * A + a; var m := d[i]; if m == 0.0: continue
		if a < A - 1: m = minf(m, d[i + 1] + e)
		if b < B - 1:
			m = minf(m, d[i + A] + e)
			if a: m = minf(m, d[i + A - 1] + g)
			if a < A - 1: m = minf(m, d[i + A + 1] + g)
		d[i] = m
	for vez in 2: # alisa, para a crista não sair em degraus
		var o := d.duplicate()
		for b in range(1, B - 1): for a in range(1, A - 1): var i := b * A + a; if o[i] > 0.0 and o[i] < 90.0: d[i] = o[i] * 0.36 + (o[i - 1] + o[i + 1] + o[i - A] + o[i + A]) * 0.16
	return d

static func abrigo(W: int, H: int, fl: PackedVector2Array) -> PackedFloat32Array: # quanto mar aberto se vê dali: praia aberta tem onda, fundo de baía só marola (pedido do João)
	var P := 4; var w := ceili(float(W) / P); var h := ceili(float(H) / P); var g := PackedFloat32Array(); g.resize(w * h); g.fill(-1.0); var dirs := []
	for k in 24: dirs.append(Vector2.from_angle(TAU * k / 24.0) * 2.0)
	for b in h: for a in w:
		var c := Vector2.ZERO; var n := 0 # sai do meio da parte de mar deste bloco
		for y in range(b * P, mini(b * P + P, H)): for x in range(a * P, mini(a * P + P, W)): if Mapa.ter[y * W + x] == 0: c += Vector2(x + 0.5, y + 0.5); n += 1
		if n == 0: continue
		c /= n; var livres := 0
		for d in dirs:
			var q: Vector2 = c + d
			while true:
				var x := int(floor(q.x)); var y := int(floor(q.y))
				if x < 0 or y < 0 or x >= W or y >= H: livres += 1; break
				if Mapa.ter[y * W + x] != 0: break
				q += d
		g[b * w + a] = smoothstep(0.12, 0.40, livres / 24.0)
	for vez in 5: # espalha para os blocos de terra e alisa a passagem do mar aberto para a baía
		var o := g.duplicate()
		for b in h: for a in w:
			var i := b * w + a; var t := 0.0; var n := 0.0; if o[i] >= 0.0: t = o[i] * 2.0; n = 2.0
			for q in V8: if a + q[0] >= 0 and b + q[1] >= 0 and a + q[0] < w and b + q[1] < h and o[i + q[1] * w + q[0]] >= 0.0: t += o[i + q[1] * w + q[0]]; n += 1.0
			if n > 0.0: g[i] = t / n
	var o := PackedFloat32Array(); o.resize(W * H)
	for y in H: for x in W:
		var u := clampf((x + 0.5) / P - 0.5, 0.0, w - 1.01); var v := clampf((y + 0.5) / P - 0.5, 0.0, h - 1.01); var i := int(v) * w + int(u); var m := lerpf(lerpf(maxf(g[i], 0.0), maxf(g[i + 1], 0.0), u - int(u)), lerpf(maxf(g[i + w], 0.0), maxf(g[i + w + 1], 0.0), u - int(u)), v - int(v))
		o[y * W + x] = m * (1.0 - 0.7 * minf(fl[y * W + x].length(), 1.0))
	return o

static func corrente(ter: PackedByteArray, W: int, H: int) -> PackedVector2Array:
	var N := W * H; var fl := PackedVector2Array(); fl.resize(N); var pai := PackedInt32Array(); pai.resize(N); pai.fill(-2); var fila := PackedInt32Array(); var saida := {}
	for i in N: # foz: rio encostado no mar
		if ter[i] != 1: continue
		var s := Vector2.ZERO; var x := i % W; var y := i / W
		for v in range(-2, 3): for u in range(-2, 3): if x + u >= 0 and y + v >= 0 and x + u < W and y + v < H and ter[i + v * W + u] == 0: s += Vector2(u, v).normalized()
		var toca := false
		for q in V8: if x + q[0] >= 0 and y + q[1] >= 0 and x + q[0] < W and y + q[1] < H and ter[i + q[1] * W + q[0]] == 0: toca = true
		if toca: pai[i] = -1; fila.append(i); saida[i] = s.normalized()
	var k := _enche(ter, W, H, pai, fila, 0)
	while true: # rio sem mar no mapa: sai pela borda mais a leste e ao sul, por onde ele deságua fora do mapa
		var me := -1
		for i in N: if ter[i] == 1 and pai[i] == -2 and (i % W == 0 or i % W == W - 1 or i / W == 0 or i / W == H - 1) and (me < 0 or i % W + i / W > me % W + me / W): me = i
		if me < 0: break
		var x := me % W; var y := me / W; var fora := Vector2(1, 0) if x == W - 1 else (Vector2(0, 1) if y == H - 1 else (Vector2(-1, 0) if x == 0 else Vector2(0, -1)))
		var pas := W if fora.x != 0 else 1; var j := me # toda a boca do rio naquela borda
		while j >= 0 and ter[j] == 1 and pai[j] == -2: pai[j] = -1; fila.append(j); saida[j] = fora; j -= pas
		k = _enche(ter, W, H, pai, fila, k)
	for i in fila:
		if saida.has(i): fl[i] = saida[i]; continue
		var j := i; var n := 0
		while n < 5 and pai[j] >= 0: j = pai[j]; n += 1
		fl[i] = Vector2(j % W - i % W, j / W - i / W).normalized()
	for vez in 5:
		var o := fl.duplicate()
		for i in fila:
			var s := o[i] * 2.0; var x := i % W; var y := i / W
			for q in V8: if x + q[0] >= 0 and y + q[1] >= 0 and x + q[0] < W and y + q[1] < H: s += o[i + q[1] * W + q[0]]
			if vez > 0: # a margem empurra a corrente de volta para o meio
				var m := Vector2.ZERO
				for q in V8: if x + q[0] < 0 or y + q[1] < 0 or x + q[0] >= W or y + q[1] >= H or ter[i + q[1] * W + q[0]] > 1: m -= Vector2(q[0], q[1]).normalized()
				var v := s.normalized(); m = m.normalized() if m.length() > 0.5 else Vector2.ZERO; var bate := v.dot(m); if bate < 0.25: s = v + m * (0.25 - bate)
			fl[i] = s.normalized() if s.length() > 0.05 else Vector2.ZERO
	var larg := {} # rio estreito corre mais; lagoa quase não anda
	for i in fila:
		var x := i % W; var y := i / W; var r := 0
		while r < 8:
			var cabe := true; r += 1
			for q in V8: var u: int = x + q[0] * r; var v: int = y + q[1] * r; if u >= 0 and v >= 0 and u < W and v < H and ter[v * W + u] > 1: cabe = false; break
			if not cabe: break
		larg[i] = r
	for i in fila:
		var x := i % W; var y := i / W; var m := 1
		for v in range(maxi(y - 5, 0), mini(y + 6, H)): for u in range(maxi(x - 5, 0), mini(x + 6, W)): m = maxi(m, larg.get(v * W + u, 0))
		fl[i] *= clampf(1.22 - 0.16 * m, 0.4, 1.0) * lerpf(1.0, 0.06, smoothstep(3.2, 4.8, m)) # lago e lagoa: água parada
	for vez in 6: # a corrente entra um pouco no mar e alcança a beirada
		var o := fl.duplicate()
		for i in N:
			if o[i] != Vector2.ZERO or (ter[i] > 1 and vez > 1) or ter[i] == 1: continue
			var s := Vector2.ZERO; var n := 0; var x := i % W; var y := i / W
			for q in V8: if x + q[0] >= 0 and y + q[1] >= 0 and x + q[0] < W and y + q[1] < H and o[i + q[1] * W + q[0]] != Vector2.ZERO: s += o[i + q[1] * W + q[0]]; n += 1
			if n: fl[i] = s / n * (0.76 if ter[i] == 0 else 1.0)
	return fl
static func _enche(ter: PackedByteArray, W: int, H: int, pai: PackedInt32Array, fila: PackedInt32Array, k: int) -> int:
	while k < fila.size():
		var i := fila[k]; k += 1; var x := i % W; var y := i / W
		for q in V8:
			var u: int = x + q[0]; var v: int = y + q[1]; if u < 0 or v < 0 or u >= W or v >= H: continue
			var j := v * W + u; if ter[j] == 1 and pai[j] == -2: pai[j] = i; fila.append(j)
	return k

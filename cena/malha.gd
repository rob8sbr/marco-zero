class_name Malha
extends RefCounted
## Junta peças em uma só malha, com uma superfície por material.
## Medidas em metros. x = direita, y = altura, z = para a rua. UV também em metros.

class Sup:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var t := PackedFloat32Array()
	var c := PackedColorArray(); var uv := PackedVector2Array(); var i := PackedInt32Array()

var sup := {}
var T := Transform3D.IDENTITY  ## posição corrente: tudo o que se desenha passa por ela

func _s(mat: String) -> Sup:
	var s: Sup = sup.get(mat)
	if s == null: s = Sup.new(); sup[mat] = s
	return s

func _cor(mat: String, c: Color) -> Color:
	return c if mat.begins_with("vidro") or mat == "guarda" or mat == "gente" else c.srgb_to_linear()

## Quatro cantos vistos de fora: baixo-esquerda, baixo-direita, alto-direita, alto-esquerda
func quad(mat: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, cor := Color.WHITE, u0 := 0.0, v0 := 0.0) -> void:
	var s := _s(mat); var k := s.v.size()
	var tx := T.basis * (b - a); var up := T.basis * (d - a); var n := tx.cross(up).normalized()
	if n == Vector3.ZERO: n = tx.cross(T.basis * (c - a)).normalized()
	var L := tx.length(); tx = tx / maxf(L, 1e-6); var cc := _cor(mat, cor)
	for p in [a, b, c, d]:
		var q: Vector3 = T * p; s.v.append(q); s.n.append(n); s.c.append(cc)
		var r: Vector3 = T.basis * (p - a); s.t.append_array([tx.x, tx.y, tx.z, 1.0])
		s.uv.append(Vector2(u0 + r.dot(tx), -(v0 + r.dot(n.cross(tx)))))
	s.i.append_array([k, k + 3, k + 2, k, k + 2, k + 1])

## Parede na vertical: UV presa ao lugar, para a textura seguir de uma peça à outra
func pano(mat: String, x0: float, y0: float, x1: float, y1: float, z: float, cor := Color.WHITE) -> void:
	if x1 - x0 > 0.001 and y1 - y0 > 0.001: quad(mat, Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), cor, x0, y0)

## Caixa pelo centro da base. lados: f frente, t fundo, e esquerda, d direita, c cima, b baixo
func caixa(mat: String, p: Vector3, tam: Vector3, cor := Color.WHITE, lados := "fdetcb") -> void:
	var x0 := p.x - tam.x / 2; var x1 := p.x + tam.x / 2; var z0 := p.z - tam.z / 2; var z1 := p.z + tam.z / 2; var y0 := p.y; var y1 := p.y + tam.y
	var A := Vector3(x0, y0, z1); var B := Vector3(x1, y0, z1); var C := Vector3(x1, y0, z0); var D := Vector3(x0, y0, z0)
	var A2 := Vector3(x0, y1, z1); var B2 := Vector3(x1, y1, z1); var C2 := Vector3(x1, y1, z0); var D2 := Vector3(x0, y1, z0)
	for l in lados:
		match l:
			"f": quad(mat, A, B, B2, A2, cor, x0, y0)
			"t": quad(mat, C, D, D2, C2, cor, -x1, y0)
			"d": quad(mat, B, C, C2, B2, cor, -z1, y0)
			"e": quad(mat, D, A, A2, D2, cor, z0, y0)
			"c": quad(mat, A2, B2, C2, D2, cor, x0, -z1)
			"b": quad(mat, D, C, B, A, cor, x0, z0)

## Barra fina entre dois pontos, seção quadrada
func barra(mat: String, a: Vector3, b: Vector3, e: float, cor := Color.WHITE, e2 := -1.0) -> void:
	var d := (b - a).normalized(); var r := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.BACK).normalized() * e / 2; var u := r.cross(d).normalized() * (e if e2 < 0 else e2) / 2
	var P := [r + u, u - r, -r - u, r - u]
	for k in 4:
		var p: Vector3 = P[k]; var q: Vector3 = P[(k + 1) % 4]; quad(mat, a + q, a + p, b + p, b + q, cor)

## Perfil (z, y) corrido de x0 a x1: cornijas, cimalhas, degraus. Pontos de baixo para cima, olhando a frente
func perfil(mat: String, pts: Array, x0: float, x1: float, cor := Color.WHITE, topo := true) -> void:
	for k in pts.size() - 1:
		var p: Vector2 = pts[k]; var q: Vector2 = pts[k + 1]; quad(mat, Vector3(x0, p.y, p.x), Vector3(x1, p.y, p.x), Vector3(x1, q.y, q.x), Vector3(x0, q.y, q.x), cor, x0, p.y)
	if topo: # tampas dos lados
		for k in range(1, pts.size() - 1):
			var a: Vector2 = pts[0]; var b: Vector2 = pts[k]; var c: Vector2 = pts[k + 1]
			tri(mat, Vector3(x1, a.y, a.x), Vector3(x1, b.y, b.x), Vector3(x1, c.y, c.x), Vector3.RIGHT, cor); tri(mat, Vector3(x0, a.y, a.x), Vector3(x0, b.y, b.x), Vector3(x0, c.y, c.x), Vector3.LEFT, cor)

func tri(mat: String, a: Vector3, b: Vector3, c: Vector3, n: Vector3, cor := Color.WHITE) -> void:
	var s := _s(mat); var k := s.v.size(); var N := T.basis * n
	var tx := (T.basis * (Vector3.UP.cross(n) if absf(n.y) < 0.95 else Vector3.RIGHT)).normalized(); var by := N.cross(tx); var cc := _cor(mat, cor)
	for p in [a, b, c]:
		var q: Vector3 = T * p; var r: Vector3 = T.basis * p; s.v.append(q); s.n.append(N); s.c.append(cc); s.t.append_array([tx.x, tx.y, tx.z, 1.0]); s.uv.append(Vector2(r.dot(tx), -r.dot(by)))
	if (T.basis * (b - a)).cross(T.basis * (c - a)).dot(N) < 0: s.i.append_array([k, k + 1, k + 2])
	else: s.i.append_array([k, k + 2, k + 1])

## Canto grosso e arredondado na ponta esquerda de uma parede (a que olha para +z): nenhuma construção tem quina viva
func quina(mat: String, x: float, y0: float, y1: float, cor := Color.WHITE, r := 0.15) -> void:
	var s := _s(mat); var k := s.v.size(); var cc := _cor(mat, cor); var n := 7
	for i in n + 1:
		var a := deg_to_rad(lerpf(50.0, 220.0, float(i) / n)); var d := Vector3(cos(a), 0, sin(a)); var p := Vector3(x + r * 0.42, 0, -r * 0.42) + d * r; var N := (T.basis * d).normalized(); var tg := T.basis * Vector3(sin(a), 0, -cos(a))
		for y in [y0, y1]: s.v.append(T * Vector3(p.x, y, p.z)); s.n.append(N); s.c.append(cc); s.t.append_array([tg.x, tg.y, tg.z, 1.0]); s.uv.append(Vector2(x - a * r, -y))
	for i in n: var q := k + i * 2; s.i.append_array([q, q + 1, q + 3, q, q + 3, q + 2])

## Corpo de revolução: pts = (raio, altura)
func torno(mat: String, o: Vector3, pts: Array, lados := 16, cor := Color.WHITE) -> void:
	var s := _s(mat); var k0 := s.v.size(); var cc := _cor(mat, cor); var comp := 0.0
	for j in pts.size():
		var p: Vector2 = pts[j]; var pa: Vector2 = pts[maxi(j - 1, 0)]; var pb: Vector2 = pts[mini(j + 1, pts.size() - 1)]; var d := (pb - pa).normalized(); comp += p.distance_to(pa)
		for i in lados + 1:
			var a := TAU * i / lados; var r := Vector3(cos(a), 0, -sin(a)); var tg := T.basis * Vector3(-sin(a), 0, -cos(a))
			s.v.append(T * (o + r * p.x + Vector3.UP * p.y)); s.n.append((T.basis * (r * d.y - Vector3.UP * d.x)).normalized()); s.c.append(cc); s.t.append_array([tg.x, tg.y, tg.z, 1.0]); s.uv.append(Vector2(a * maxf(p.x, 0.05), -comp))
	for j in pts.size() - 1: for i in lados:
		var a := k0 + j * (lados + 1) + i; var b := a + lados + 1; s.i.append_array([a, b, b + 1, a, b + 1, a + 1])

## Tubo que segue pontos com raios: troncos e galhos. fase e balanço vão na cor
func tubo(mat: String, pts: Array, raios: Array, lados: int, cores: Array) -> void:
	var s := _s(mat); var k0 := s.v.size(); var comp := 0.0; var r0 := Vector3.RIGHT
	for j in pts.size():
		var d: Vector3 = (pts[mini(j + 1, pts.size() - 1)] - pts[maxi(j - 1, 0)]).normalized(); r0 = r0 - d * r0.dot(d); if r0.length() < 0.05: r0 = Vector3.BACK - d * d.z
		r0 = r0.normalized(); var u := d.cross(r0)
		if j > 0: comp += (pts[j] as Vector3).distance_to(pts[j - 1])
		for i in lados + 1:
			var a := TAU * i / lados; var n := r0 * cos(a) + u * sin(a); var tg := u * cos(a) - r0 * sin(a)
			s.v.append(T * (pts[j] + n * raios[j])); s.n.append(T.basis * n); s.c.append(cores[j]); s.t.append_array([tg.x, tg.y, tg.z, 1.0]); s.uv.append(Vector2(roundf(maxf(1.0, raios[0] * 4.0)) * i / lados, -comp * 0.7))
	for j in pts.size() - 1: for i in lados:
		var a := k0 + j * (lados + 1) + i; var b := a + lados + 1; s.i.append_array([a, b, b + 1, a, b + 1, a + 1])

## Parede com vãos. vaos: {x, y, w, h, arco} com x no centro; arco é a flecha da curva, já dentro de h
func parede(mat: String, x0: float, y0: float, x1: float, y1: float, vaos: Array, cor := Color.WHITE, z := 0.0) -> void:
	var xs := [x0, x1]; var ys := [y0, y1]
	for v in vaos:
		for x in [v.x - v.w / 2, v.x + v.w / 2]: if x > x0 and x < x1 and not xs.has(x): xs.append(x)
		for y in [v.y, v.y + v.h]: if y > y0 and y < y1 and not ys.has(y): ys.append(y)
	xs.sort(); ys.sort()
	for j in ys.size() - 1:
		var ini := -1.0; var tem := false
		for i in xs.size() - 1:
			var cx: float = (xs[i] + xs[i + 1]) / 2; var cy: float = (ys[j] + ys[j + 1]) / 2; var furo := false
			for v in vaos: if absf(cx - v.x) < v.w / 2 and cy > v.y and cy < v.y + v.h: furo = true; break
			if not furo and not tem: ini = xs[i]; tem = true
			if tem and (furo or i == xs.size() - 2): pano(mat, ini, ys[j], xs[i] if furo else xs[i + 1], ys[j + 1], z, cor); tem = false
	for v in vaos:
		if v.get("arco", 0.0) > 0.0: # canto entre a curva e o topo do vão
			var N := 12
			for k in N:
				var a := _arco(v, float(k) / N); var b := _arco(v, float(k + 1) / N); var t: float = v.y + v.h
				quad(mat, Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), Vector3(b.x, t, z), Vector3(a.x, t, z), cor, a.x, a.y)

static func _arco(v: Dictionary, t: float, sobra := 0.0) -> Vector2:
	var w: float = v.w / 2 + sobra; var f: float = v.get("arco", 0.0); var x := (t * 2 - 1) * w
	return Vector2(v.x + x, v.y + v.h - f + sobra + f * sqrt(maxf(0.0, 1.0 - pow((t * 2 - 1), 2.0))) if f > 0.45 * v.w else v.y + v.h - f + sobra + f * (1.0 - pow(t * 2 - 1, 2.0)))

func pronta(materiais: Callable) -> ArrayMesh:
	var m := ArrayMesh.new()
	for k in sup:
		var s: Sup = sup[k]; var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = s.v; a[Mesh.ARRAY_NORMAL] = s.n; a[Mesh.ARRAY_TANGENT] = s.t; a[Mesh.ARRAY_COLOR] = s.c; a[Mesh.ARRAY_TEX_UV] = s.uv; a[Mesh.ARRAY_INDEX] = s.i
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.surface_set_material(m.get_surface_count() - 1, materiais.call(k))
	return m

func triangulos() -> int:
	var t := 0
	for k in sup: t += sup[k].i.size() / 3
	return t

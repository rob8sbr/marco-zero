class_name Relevo
## Forma do chão e do rio. altura(x, z) é a única fonte: malha, plantas e objetos perguntam a ela.
const AGUA := -1.5
const MEIO := 17.0 # meia largura do rio
static var rn := _ruido()
static func _ruido() -> FastNoiseLite: var r := FastNoiseLite.new(); r.seed = 5; r.frequency = 0.01; return r

static func rio(x: float) -> float: return 66.0 + 4.0 * sin(x * 0.035) + smoothstep(90.0, 260.0, absf(x)) * 34.0 * sin(x * 0.0125)

static func cidade(x: float, z: float) -> bool: # onde o chão fica escondido por piso e rua
	return absf(x) <= 81.0 and z >= -43.0 and z <= 37.0 or absf(x) <= 9.0 and (z < -42.0 and z > -170.0 or z > 36.0 and z < 41.5 or z > 87.0 and z < 170.0) or z >= 23.0 and z <= 35.0 and absf(x) < 170.0 or z >= -43.0 and z <= -31.0 and absf(x) < 170.0

static func cais(x: float, z: float) -> bool: return x >= -64.0 and x <= -24.0 and z > 36.0 and z < 66.0

static func natural(x: float, z: float) -> float:
	var d := absf(z - rio(x)); var o := rn.get_noise_2d(x * 9, z * 9) * 0.22 + rn.get_noise_2d(x * 34, z * 34) * 0.06
	if d < MEIO + 9.4: return clampf(AGUA + (d - MEIO) * (0.16 if d > MEIO else 0.21) + o * smoothstep(MEIO + 9.4, MEIO + 4.0, d), -4.2, 0.0)
	var longe := maxf(smoothstep(70.0, 260.0, -z - 0.0), maxf(smoothstep(110.0, 330.0, absf(x)), smoothstep(115.0, 300.0, z))) * smoothstep(26.0, 90.0, d)
	return longe * (13.0 + 24.0 * rn.get_noise_2d(x * 0.55 + 300, z * 0.55) + 6.0 * rn.get_noise_2d(x * 2.1, z * 2.1)) + (rn.get_noise_2d(x * 5, z * 5) * 0.12 if d > MEIO + 14.0 else 0.0)

static func altura(x: float, z: float) -> float:
	if cais(x, z): return -0.4 if z < 46.5 else minf(natural(x, z), -3.3)
	if cidade(x, z): return -0.5
	return natural(x, z)

static func eixo(perto0: float, perto1: float, fim0: float, fim1: float) -> PackedFloat32Array: # 1 m no bairro, espaçando para fora
	var a := PackedFloat32Array(); var b := PackedFloat32Array(); var v := perto0; var p := 1.0
	while v > fim0: p *= 1.09; v -= p; b.append(v)
	b.reverse(); a.append_array(b); v = perto0
	while v <= perto1: a.append(v); v += 1.0
	p = 1.0; v = perto1
	while v < fim1: p *= 1.09; v += p; a.append(v)
	return a

static func malha() -> ArrayMesh:
	var X := eixo(-92, 92, -620, 620); var Z := eixo(-46, 104, -620, 620); var nx := X.size(); var v := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var t := PackedFloat32Array(); var i := PackedInt32Array()
	for z in Z: for x in X:
		var h := altura(x, z); v.append(Vector3(x, h, z)); uv.append(Vector2(x, z) / 3.0)
		var e := 0.6; n.append(Vector3(natural(x - e, z) - natural(x + e, z), 2 * e, natural(x, z - e) - natural(x, z + e)).normalized()); t.append_array([1.0, 0.0, 0.0, 1.0])
	for j in Z.size() - 1: for k in nx - 1: var a := j * nx + k; i.append_array([a, a + 1, a + nx + 1, a, a + nx + 1, a + nx])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_TEX_UV] = uv; ar[Mesh.ARRAY_TANGENT] = t; ar[Mesh.ARRAY_INDEX] = i; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return m

static func agua() -> ArrayMesh: # fita que segue o rio; a cor leva o rumo da correnteza
	var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var i := PackedInt32Array(); var x := -600.0; var k := 0
	while x <= 600.0:
		var d := Vector2(4.0, rio(x + 2) - rio(x - 2)).normalized()
		for q in 9: var s := (q - 4) / 4.0; v.append(Vector3(x, 0, rio(x) + s * (MEIO + 4.0))); n.append(Vector3.UP); c.append(Color(d.x * 0.5 + 0.5, d.y * 0.5 + 0.5, lerpf(0.5, 0.08, s * s)))
		if k > 0: for q in 8: var a := (k - 1) * 9 + q; i.append_array([a, a + 9, a + 10, a, a + 10, a + 1])
		k += 1; x += 4.0
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_COLOR] = c; ar[Mesh.ARRAY_INDEX] = i; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return m

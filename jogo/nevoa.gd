class_name Nevoa
extends Node3D
## Névoa espessa sobre a terra desconhecida. Lê cid.sab (1 = já visto) e só desenha os pedaços do mapa que ainda têm o que esconder.
const P := 32 # quadras por pedaço
var jogo: Node; var mat := ShaderMaterial.new(); var peds := {}; var campo: ImageTexture; var abre := 1.0; var sujo := false; var t := 0.0; var folhas := 7; var feito := Vector2i.ZERO; var malhas := []; var cheia := PackedByteArray()

func _folhas_malha(passo: float) -> ArrayMesh: # todas as folhas numa malha só, de baixo para cima
	var T := P * Mapa.L; var n := int(T / passo); var v := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array()
	for f in folhas:
		var o := v.size()
		for y in n + 1: for x in n + 1: v.append(Vector3(x * passo, 0, y * passo)); u.append(Vector2(float(f) / (folhas - 1), 0))
		for y in n:
			for x in n: var a := o + y * (n + 1) + x; ix.append_array([a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = v; A[Mesh.ARRAY_TEX_UV2] = u; A[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); m.custom_aabb = AABB(Vector3(0, -5, 0), Vector3(T, 190, T)); return m
func nivel(n: int) -> void: # 0 a 4
	var q: int = [3, 5, 7, 9, 12][clampi(n, 0, 4)]; if q == folhas and malhas.size(): return
	folhas = q; malhas = [_folhas_malha(12.0), _folhas_malha(48.0)]
	for k in peds: for i in 2: peds[k][i].mesh = malhas[i]
func cria() -> void: # mapa novo
	for k in peds: for n in peds[k]: n.queue_free()
	peds = {}; if malhas.is_empty(): malhas = [_folhas_malha(12.0), _folhas_malha(48.0)]
	mat.shader = load("res://shaders/nevoa.gdshader"); mat.render_priority = 1; mat.set_shader_parameter("tam", Vector2(Mapa.W, Mapa.H) * Mapa.L); campo = null; jogo.mapa.mat.set_shader_parameter("campo", null); cheia = PackedByteArray(); _teto(); feito = Vector2i(Mapa.W, Mapa.H)
	for y in range(-1, ceili(float(Mapa.H) / P) + 1): for x in range(-1, ceili(float(Mapa.W) / P) + 1):
		var par := []
		for i in 2:
			var n := MeshInstance3D.new(); n.mesh = malhas[i]; n.material_override = mat; n.position = Vector3(x, 0, y) * P * Mapa.L; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visible = false
			if i == 0: n.visibility_range_end = 900.0
			else: n.visibility_range_begin = 900.0
			add_child(n); par.append(n)
		peds[Vector2i(x, y)] = par
	sujo = true; t = 0.0
func _teto() -> void: # o ponto mais alto em volta de cada quadra, alisado: a névoa sugere o morro sem mostrar a forma dele
	var W := Mapa.W; var H := Mapa.H; var a := PackedFloat32Array(); a.resize(W * H); var b := a.duplicate(); var c := a.duplicate()
	for i in W * H: a[i] = Mapa.alt[((i / W) * Mapa.F + 2) * Mapa.GW + (i % W) * Mapa.F + 2]
	for y in H: for x in W:
		var m := -9.0; for k in range(maxi(0, x - 3), mini(W, x + 4)): m = maxf(m, a[y * W + k])
		b[y * W + x] = m
	for y in H: for x in W:
		var m := -9.0; for k in range(maxi(0, y - 3), mini(H, y + 4)): m = maxf(m, b[k * W + x])
		c[y * W + x] = m
	var im := Image.create_from_data(W, H, false, Image.FORMAT_RF, c.to_byte_array()); im.resize(W / 4, H / 4, Image.INTERPOLATE_BILINEAR); im.resize(W, H, Image.INTERPOLATE_CUBIC); mat.set_shader_parameter("teto", ImageTexture.create_from_image(im))
func _refaz(sab: PackedByteArray) -> void:
	var W := Mapa.W; var H := Mapa.H; var d := PackedByteArray(); d.resize(W * H); var tem := {}
	for i in W * H: if not sab[i]: d[i] = 255; tem[(i / W / P) * 1000 + (i % W) / P] = true
	var im := Image.create_from_data(W, H, false, Image.FORMAT_R8, d); var es: Image = im.duplicate(); es.resize(W / 3, H / 3, Image.INTERPOLATE_BILINEAR); es.resize(W, H, Image.INTERPOLATE_CUBIC); var g := es.get_data(); var rg := PackedByteArray(); rg.resize(W * H * 2)
	for i in W * H: rg[i * 2] = d[i]; rg[i * 2 + 1] = g[i]
	var novo := ImageTexture.create_from_image(Image.create_from_data(W, H, false, Image.FORMAT_RG8, rg)); mat.set_shader_parameter("campo_a", campo if campo else novo); mat.set_shader_parameter("campo", novo); jogo.mapa.mat.set_shader_parameter("campo", novo); abre = 0.0 if campo else 1.0; campo = novo; mat.set_shader_parameter("abre", abre)
	var mx := ceili(float(W) / P) - 1; var my := ceili(float(H) / P) - 1
	for k in peds:
		var ve := false # o pedaço some só na volta seguinte, quando já se abriu
		for y in range(-1, 2): for x in range(-1, 2): if tem.has(clampi(k.y + y, 0, my) * 1000 + clampi(k.x + x, 0, mx)): ve = true
		for n in peds[k]: n.visible = ve
func _process(dt: float) -> void:
	if jogo == null or Mapa.alt.is_empty() or not jogo.em_jogo: visible = false; return
	visible = true; if abre < 1.0: abre = minf(1.0, abre + dt / 2.2); mat.set_shader_parameter("abre", smoothstep(0.0, 1.0, abre))
	t -= dt; if sujo and abre >= 1.0 and t <= 0.0 and jogo.cid.sab.size() == Mapa.W * Mapa.H: sujo = false; t = 0.6; if jogo.cid.sab != cheia: cheia = jogo.cid.sab.duplicate(); _refaz(cheia)
	var amb: Ambiente = jogo.amb; var cs: Color = amb.sol.light_color; var f := lerpf(1.0, 0.36, amb.noite) * lerpf(1.0, 0.72, amb.nublado * amb.nublado); var q := cs.lerp(Color.WHITE, 0.72)
	mat.set_shader_parameter("claro", Color(0.90, 0.92, 0.94) * q * f); mat.set_shader_parameter("escuro", Color(0.56, 0.61, 0.67) * q.lerp(Color.WHITE, 0.4) * f)

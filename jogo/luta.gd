class_name Luta
extends Node3D
## O que se vê num combate além das pessoas: clarão e fumaça dos tiros, flechas no ar, poeira e quem caiu. Sem sangue.
const PUFOS := 520; const BALAS := 70; const FLECHAS := 90; const CAIDOS := 90
var mp := MultiMesh.new(); var mf := MultiMesh.new(); var mb := MultiMesh.new(); var balas := []; var pufos := []; var flechas := []; var caidos := []; var som := Callable(); var _t := {}
func _ready() -> void:
	var q := QuadMesh.new(); q.size = Vector2.ONE; var m := ShaderMaterial.new(); m.shader = load("res://shaders/fumaca_tiro.gdshader"); m.render_priority = 2; q.material = m; # depois da água, senão ela cobre a fumaça
	_faz(mp, q, PUFOS)
	var b := BoxMesh.new(); b.size = Vector3(0.95, 0.03, 0.03); var mt := StandardMaterial3D.new(); mt.albedo_color = Color("#4a3018"); b.material = mt; _faz(mf, b, FLECHAS)
	var e := SphereMesh.new(); e.radius = 0.24; e.height = 0.48; e.radial_segments = 8; e.rings = 4; var me := StandardMaterial3D.new(); me.albedo_color = Color("#1c1d1f"); me.roughness = 0.5; e.material = me; _faz(mb, e, BALAS)
func _faz(mm: MultiMesh, malha: Mesh, n: int) -> void:
	mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = malha; mm.instance_count = n; mm.visible_instance_count = 0; var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.top_level = true; mi.custom_aabb = AABB(Vector3(-40, -60, -40), Vector3(4000, 500, 4000)); add_child(mi)
func limpa() -> void:
	for c in caidos: c.n.queue_free()
	caidos = []; pufos = []; flechas = []; balas = []
func _ruido(n: String, p: Vector3, seg: float, db := 0.0) -> void: # o mesmo ruído não se repete mais rápido do que isso
	var a := Time.get_ticks_msec(); if a < _t.get(n, 0) or not som.is_valid(): return
	_t[n] = a + int(seg * 1000.0 * randf_range(0.7, 1.4)); som.call(n, p, db)
func _pufo(p: Vector3, v: Vector3, tipo: float, tam: float, dura: float) -> void: if pufos.size() < PUFOS: pufos.append({p = p, v = v, k = tipo, s = tam, d = dura, t = 0.0, r = randf()})
func tiro(p: Vector3, d: Vector3, ano: int, forte := false) -> void:
	var preta := ano < 1890; _pufo(p, Vector3.ZERO, 1.0, 1.5 if forte else 0.75, 0.09); _pufo(p + d * 0.4, d * (2.4 if forte else 1.3) + Vector3(0, 0.25, 0), 0.0, (3.4 if forte else 1.9) if preta else 0.6, randf_range(2.6, 4.4) if preta else 0.8)
	if forte and preta: _pufo(p + d * 1.4, d * 1.8 + Vector3(0, 0.4, 0), 0.0, 3.0, 4.5)
	if forte and preta: _ruido("canhao", p, 1.4, 0.0)
	else: _ruido("tiro", p, 0.11, -2.0)
# Canhões: clarão, fumaça que rola para a frente e a bala que se vê no ar
func canhao(p: Vector3, d: Vector3, ano: int, e := 1.0) -> void:
	var preta := ano < 1895; _pufo(p + d * 0.5, Vector3.ZERO, 1.0, 3.4 * e, 0.16); _ruido("canhao", p, 0.22, 2.0)
	for k in (3 if preta else 1): _pufo(p + d * (0.8 + k * 1.3), d * (5.0 - k * 1.2) + Vector3(0, 1.5, 0), 0.0, (5.0 + k * 1.3) * e * (1.0 if preta else 0.6), randf_range(4.0, 6.5) if preta else 1.6)
func bala(a: Vector3, b: Vector3, dura: float, onde: String, navio := {}) -> void: if balas.size() < BALAS: balas.append({a = a, b = b, t = 0.0, d = maxf(dura, 0.15), h = a.distance_to(b) * 0.07, k = onde, n = navio})
func agua(p: Vector3, e := 1.0) -> void: # coluna de água onde a bala cai
	for k in 5: _pufo(p + Vector3(randf_range(-0.4, 0.4), 0.3, randf_range(-0.4, 0.4)), Vector3(randf_range(-0.9, 0.9), 5.5 + k * 3.0, randf_range(-0.9, 0.9)) * e, 0.7, (2.6 + 0.5 * k) * e, 1.1 + k * 0.16)
	_ruido("agua_bala", p, 0.3, -3.0)
func incendio(p: Vector3, chama: bool) -> void: _pufo(p, Vector3(randf_range(0.6, 2.2), randf_range(3.6, 5.6), randf_range(-0.2, 0.8)), 0.2, randf_range(5.5, 8.5), randf_range(5.0, 7.5)); if chama and randf() < 0.7: _pufo(p + Vector3(0, 0.3, 0), Vector3(0, 1.6, 0), 1.0, randf_range(0.9, 1.9), 0.35)
func _bate(q: Dictionary) -> void:
	if q.k == "agua": agua(Vector3(q.b.x, 0, q.b.z)); return
	_pufo(q.b, Vector3.ZERO, 1.0, 2.2, 0.14); for k in 4: _pufo(q.b, Vector3(randf_range(-1.8, 1.8), randf_range(1.2, 3.6), randf_range(-1.8, 1.8)), 0.5, randf_range(1.4, 2.6), 1.9)
	if q.k == "navio": q.n.fogo = maxf(q.n.fogo, randf_range(4.0, 8.0)); q.n.rola += randf_range(-0.05, 0.05); _ruido("estilhaco", q.b, 0.4, -2.0)
	else: _ruido("estilhaco", q.b, 0.5, -5.0)
func poeira(p: Vector3) -> void: for k in 2: _pufo(p, Vector3(randf_range(-0.5, 0.5), 1.1, randf_range(-0.5, 0.5)), 0.5, 1.5, 1.6)
func golpe(p: Vector3, arma: String) -> void: _pufo(p + Vector3(0, 0.3, 0), Vector3(0, 0.4, 0), 0.5, 1.1, 1.0); _ruido("golpe" if arma == "borduna" else "ferro", p, 0.3, -5.0); _ruido("grito", p, 1.6, -5.0)
func flecha(p: Vector3, a: Vector3) -> void:
	if flechas.size() >= FLECHAS: return
	var f := a + Vector3(randf_range(-1.6, 1.6), 0, randf_range(-1.6, 1.6)); f.y = Mapa.sobre(f.x, f.z) + 0.25; flechas.append({a = p, b = f, t = 0.0, d = maxf(p.distance_to(f) / 24.0, 0.2), h = p.distance_to(f) * 0.13}); _ruido("flecha", p, 0.25, -7.0)
func cai(malha: Mesh, p: Vector3, g: float, e: float) -> void:
	if caidos.size() >= CAIDOS: caidos.pop_front().n.queue_free()
	var n := MeshInstance3D.new(); n.mesh = malha; n.top_level = true; add_child(n); caidos.append({n = n, p = p, g = g + randf_range(-0.5, 0.5), e = e, t = 0.0, s = 1.0 if randf() < 0.7 else -1.0}); _deita(caidos[-1]); _ruido("grito", p, 1.2, -4.0)
func _deita(c: Dictionary) -> void: # cai para trás ou para a frente e, depois de um tempo, some
	var u: float = minf(c.t / 0.65, 1.0); u *= u; var y := 0.16 * u - maxf(c.t - 50.0, 0.0) * 0.15; c.n.global_transform = Transform3D(Basis(Vector3.UP, c.g) * Basis(Vector3.BACK, c.s * u * PI * 0.49).scaled(Vector3.ONE * c.e), c.p + Vector3(0, y, 0))
func _process(dt: float) -> void:
	dt = minf(dt, 0.1); var n := 0; var v := []
	for c in caidos: if c.t < 0.7 or c.t > 50.0: _deita(c)
	for c in caidos.duplicate(): c.t += dt; if c.t > 54.0: c.n.queue_free(); caidos.erase(c)
	for q in pufos:
		q.t += dt; if q.t >= q.d: continue
		v.append(q); q.p += q.v * dt; q.v = q.v * exp(-dt * (0.25 if q.k == 0.2 else 1.6)) + Vector3(0.35, 0.12, 0.2) * dt if q.k < 0.6 or q.k > 0.9 else q.v - Vector3(0, 13.0 * dt, 0); var u: float = q.t / q.d
		mp.set_instance_transform(n, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * q.s * (0.35 + 1.25 * sqrt(u) if q.k < 0.9 else 1.0)), q.p)); mp.set_instance_custom_data(n, Color(u, q.k, q.r, 0.0)); n += 1
	pufos = v; mp.visible_instance_count = n; n = 0; v = []
	for f in flechas:
		f.t += dt; if f.t > f.d + 5.0: continue
		v.append(f); var u: float = minf(f.t / f.d, 1.0); var p: Vector3 = f.a.lerp(f.b, u) + Vector3(0, f.h * 4.0 * u * (1.0 - u), 0); var d: Vector3 = (f.b - f.a + Vector3(0, f.h * 4.0 * (1.0 - 2.0 * u), 0)).normalized(); var z := d.cross(Vector3.UP).normalized(); mf.set_instance_transform(n, Transform3D(Basis(d, z.cross(d), z), p)); n += 1
	flechas = v; mf.visible_instance_count = n; n = 0; v = []
	for f in balas:
		f.t += dt; if f.t >= f.d: _bate(f); continue
		v.append(f); var u: float = f.t / f.d; mb.set_instance_transform(n, Transform3D(Basis.IDENTITY, f.a.lerp(f.b, u) + Vector3(0, f.h * 4.0 * u * (1.0 - u), 0))); n += 1
	balas = v; mb.visible_instance_count = n

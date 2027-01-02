class_name Naval
extends Node3D
## Navios que as regras mandam e a batalha no mar: bordadas dos navios, resposta dos fortes, balas, colunas de água, fogo a bordo e naufrágio.
## Quem atira em quem vem das regras (`fortesEm()` em regras/tropa.js); aqui nada muda o resultado.
var cid: Cidade; var luta: Luta; var ano := 1750; var G := {}; var figuras := {}; var F := {} # F: cada forte e a hora do próximo tiro
const BALA := 78.0 # metros por segundo: mais lenta que a de verdade, para dar para ver
func limpa() -> void:
	for k in G: G[k].n.queue_free()
	G = {}; F = {}
func _tipo(br: String, t: String) -> String:
	if t == "esquadra" and ano > 1880: return "encouracado"
	if br not in ["corsario", "reino", ""]: return "vapor" if ano > 1880 else "escuna" if ano > 1800 else "nau"
	return "caravela" if br == "corsario" else "nau"
func _malha(t: String, br: String, guerra: bool) -> ArrayMesh:
	var k := "%s|%s|%s" % [t, br, guerra]
	if not figuras.has(k): # em linhas separadas: numa linha só, guardar o desenho ficava dentro do "if guerra"
		var m := Navios.faz(t, br)
		if guerra: Navios.canhoes(m, t)
		figuras[k] = m.pronta(Materiais.de)
	return figuras[k]
func _torres(mi: MeshInstance3D) -> Array:
	if not figuras.has("torre"): figuras["torre"] = Navios.torre().pronta(Materiais.de)
	var o := []
	for x in Navios.TORRES: var n := MeshInstance3D.new(); n.mesh = figuras["torre"]; n.position = Vector3(x, 2.6, 0); n.rotation.y = 0.0 if x > 0 else PI; mi.add_child(n); o.append(n)
	return o
func atualiza(l: Array) -> void:
	var vi := {}
	for a in l:
		if a[1] != "nau": continue
		var k := str(a[0]); vi[k] = true; var p := Vector2(float(a[4]), float(a[5])) * Mapa.L; var br := str(a[7]) if a.size() > 7 else ""; var t := _tipo(br, str(a[2])); var guerra: bool = str(a[2]) in ["corsario", "esquadra"]; var ag := Time.get_ticks_msec()
		var q := int(a[11]) if a.size() > 11 else 1; var dano := float(a[12]) if a.size() > 12 else 0.0
		if not G.has(k):
			var no := Node3D.new(); add_child(no); var x := Label3D.new(); x.billboard = BaseMaterial3D.BILLBOARD_ENABLED; x.fixed_size = true; x.pixel_size = 0.0007; x.font_size = 26; x.outline_size = 10; x.no_depth_test = true; no.add_child(x); if guerra: x.modulate = Color("#ffc9b4")
			var ns := []; for i in q: var mi := MeshInstance3D.new(); mi.mesh = _malha(t, br, guerra); mi.top_level = true; no.add_child(mi); var tr := _torres(mi) if t == "encouracado" else []; ns.append({tr = tr, n = mi, p = Vector2.INF, g = 0.0, rola = 0.0, u = randf() * 20.0, rec = 2.0 + i * 1.7, fogo = 0.0, fila = [], some = -1.0, fu = 0.0})
			G[k] = {n = no, x = x, p = p, a = p, v = 0.0, ms = ag, rumo = Vector2.RIGHT, t = t, ns = ns, alvos = [], dano = 0.0, q = q}
		var g: Dictionary = G[k]; g.x.text = str(a[6]) if a.size() > 6 else "Navio"; g.alvos = (a[10] as Array).map(func(z): return int(z)) if a.size() > 10 and a[10] is Array else []; g.dano = dano; g.mudos = (a[13] as Array).map(func(z): return int(z)) if a.size() > 13 and a[13] is Array else []
		if g.a != p: g.rumo = (p - g.a).normalized(); g.v = maxf(1.0, g.p.distance_to(p) / clampf((ag - g.ms) / 1000.0, 0.25, 6.0)); g.a = p; g.ms = ag
		var vivos := ceili(q * (1.0 - dano) - 0.001) if str(a[2]) == "esquadra" else q # quem perdeu muita gente perdeu navios
		for i in g.ns.size(): if i >= maxi(1, vivos) and g.ns[i].some < 0.0: g.ns[i].some = 0.0
	for k in G.keys(): if not vi.has(k): G[k].n.queue_free(); G.erase(k)
func _mar(p: Vector2) -> bool: # água funda em volta do casco
	for d in [Vector2.ZERO, Vector2(18, 0), Vector2(-18, 0), Vector2(0, 18), Vector2(0, -18)]: if Mapa.quadra(Vector3(p.x + d.x, 0, p.y + d.y)) >= 0 and Mapa.tipo(p.x + d.x, p.y + d.y) != 0: return false
	return true
func _vaga(g: Dictionary, i: int) -> Vector2: # cada navio da esquadra procura o seu lugar: aos lados do primeiro ou atrás dele
	if i == 0: return g.p
	var r: Vector2 = g.rumo; var l := Vector2(-r.y, r.x) * (1.0 if i % 2 else -1.0); var f: int = (i + 1) / 2
	for o in [-r * 24.0 * f + l * 40.0 * f, -r * 24.0 * f - l * 40.0 * (f + 1), -r * 48.0 * i, -r * 48.0 * i + l * 20.0]: if _mar(g.p + o): return g.p + o
	return Vector2.INF # sem lugar na água: o navio não aparece
func _forte(i: int) -> Dictionary: return cid.pred[cid.ocupa[i]] if cid.ocupa.has(i) and cid.pred.has(cid.ocupa[i]) else {}
func _process(dt: float) -> void:
	if G.is_empty() or Mapa.alt.is_empty(): return
	dt = minf(dt, 0.1); var mira := {} # forte -> navios ao alcance
	for k in G:
		var g: Dictionary = G[k]; var anda: bool = g.p.distance_to(g.a) > 0.3; if anda: g.p = g.p.move_toward(g.a, g.v * dt)
		for i in g.ns.size():
			var s: Dictionary = g.ns[i]; if s.some > 16.0: s.n.visible = false; continue
			var v := _vaga(g, i); s.n.visible = v != Vector2.INF or s.p != Vector2.INF
			if v == Vector2.INF: if s.p == Vector2.INF: continue
			if v == Vector2.INF: v = s.p
			var d := Vector2.ZERO; if s.p == Vector2.INF: s.p = v; s.g = atan2(-g.rumo.y, g.rumo.x)
			if s.some < 0.0: d = v - s.p; if d.length() > 0.5: s.p = s.p.move_toward(v, maxf(g.v * 1.15, 3.0) * dt)
			var b := {}; if not g.alvos.is_empty() and s.some < 0.0: b = _forte(g.alvos[i % g.alvos.size()])
			var gi: float = atan2(-g.rumo.y, g.rumo.x) if anda else s.g; var fp := Vector3.ZERO
			if not b.is_empty():
				fp = cid.lugar(b).t * Vector3(0, 4.0, -cid.lugar(b).tam.y * 0.6); var af := atan2(-(fp.z - s.p.y), fp.x - s.p.x)
				if not anda: gi = af + PI / 2 if absf(angle_difference(s.g, af + PI / 2)) < absf(angle_difference(s.g, af - PI / 2)) else af - PI / 2 # fundeado, mostra o costado
				for z in g.alvos: mira.get_or_add(z, []).append(s)
				for z in s.tr.size(): s.tr[z].rotation.y = rotate_toward(s.tr[z].rotation.y, angle_difference(s.g, af), dt * 0.7)
				_atira(g.t, s, fp, angle_difference(s.g, af), dt)
			s.g = rotate_toward(s.g, gi, dt * (0.5 if anda else 0.22)); s.u += dt; s.rola = lerpf(s.rola, 0.0, 1.0 - exp(-dt * 1.3))
			var ba := Basis(Vector3.UP, s.g); var y: float = sin(s.u * 1.1) * 0.1; var rl: float = sin(s.u * 0.9) * 0.03 + s.rola; var pr: float = sin(s.u * 0.63) * 0.014
			if s.some >= 0.0: s.some += dt; var q: float = s.some / 16.0; y -= q * q * 15.0; rl += minf(q * 1.6, 0.8); pr += q * 0.35; s.fogo = 1.0; if randf() < dt * 3.0: luta.agua(Vector3(s.p.x + randf_range(-9, 9), 0, s.p.y + randf_range(-9, 9)), 1.4)
			s.n.global_transform = Transform3D(ba * Basis(Vector3.RIGHT, rl) * Basis(Vector3.BACK, pr), Vector3(s.p.x, y, s.p.y))
			s.fogo = maxf(s.fogo - dt, 0.0)
			if s.fogo > 0.0 or g.dano > 0.3:
				s.fu -= dt; if s.fu <= 0.0: s.fu = 0.16; luta.incendio(s.n.global_transform * Vector3(randf_range(-7, 6), 4.0, randf_range(-1.8, 1.8)), s.fogo > 0.0 or g.dano > 0.55)
		var s0: Dictionary = g.ns[0]; if s0.p != Vector2.INF: g.x.global_position = Vector3(s0.p.x, 20.0, s0.p.y)
	var mudos := []
	for k in G: mudos.append_array(G[k].get("mudos", []))
	for i in mira:
		_arde(i, dt)
		if i not in mudos: _responde(i, mira[i], dt)
func _atira(t: String, s: Dictionary, fp: Vector3, da: float, dt: float) -> void: # da: ângulo do forte em relação à proa
	for f in s.fila.duplicate():
		f[0] -= dt; if f[0] > 0.0: continue
		s.fila.erase(f); var p: Vector3 = s.n.global_transform * f[1]; luta.canhao(p, (fp - p).normalized(), ano, 1.0 if t != "encouracado" else 1.5); var al := fp + Vector3(randf_range(-15, 15), 0, randf_range(-15, 15)); al.y = Mapa.sobre(al.x, al.z); var cai := Mapa.tipo(al.x, al.z)
		if randf() < 0.3: al = fp + Vector3(randf_range(-6, 6), randf_range(-1.5, 1.5), randf_range(-6, 6)); cai = 9
		luta.bala(p, al, p.distance_to(al) / BALA, "agua" if cai < 2 else "terra")
	s.rec -= dt; if s.rec > 0.0: return
	var lado := 1.0 if da < 0.0 else -1.0 # o costado de +z fica à direita da proa
	if t == "encouracado": s.rec = randf_range(3.5, 5.5); for x in Navios.TORRES: for z in [-0.6, 0.6]: s.fila.append([randf() * 0.5, Vector3(x, 5.5, 0) + Basis(Vector3.UP, da) * Vector3(7.8, 0, z)])
	elif absf(absf(da) - PI / 2) < 1.15:
		s.rec = randf_range(6.0, 8.5) if ano < 1880 else randf_range(3.0, 5.0); var c: Array = Navios.CANHAO.get(t, Navios.CANHAO.escuna); s.rola = -lado * 0.07
		for i in c[2]: s.fila.append([i * 0.13 + randf() * 0.08, Vector3(lerpf(c[0], c[1], i / float(c[2] - 1)), c[3], lado * (c[4] + 0.9))])
	else: s.rec = randf_range(3.5, 5.0); s.fila.append([0.0, Vector3(signf(cos(da)) * 12.0, 3.0, 0)]) # só a peça da proa ou da popa
func _arde(i: int, dt: float) -> void: # forte avariado solta fumaça durante o combate
	var b := _forte(i); var n := int(b.get("av", 0)); if n == 0 or randf() > dt * 1.8 * n: return
	var g: Dictionary = cid.lugar(b); luta.incendio(g.t * Vector3(randf_range(-0.25, 0.25) * g.tam.x, 4.5, -g.tam.y * randf_range(0.45, 0.75)), n > 1)
func _responde(i: int, l: Array, dt: float) -> void:
	F[i] = F.get(i, randf_range(0.3, 1.5)) - dt; if F[i] > 0.0: return
	var b := _forte(i); if b.is_empty(): return
	var nv := int(b.get("m", 0)); F[i] = (randf_range(0.7, 1.5) if b.k == "barra" else randf_range(1.0, 2.1)) if not nv else randf_range(1.6, 2.8); var g: Dictionary = cid.lugar(b); var s: Dictionary = l[randi() % l.size()]; var al := Vector3(s.p.x, 1.6, s.p.y)
	var bs := Obras.bocas(b.k, g.tam.x, g.tam.y, nv); var c := []
	for q in bs: var d: Vector3 = g.t.basis * q[1]; var v: Vector3 = al - g.t * q[0]; if d.dot(Vector3(v.x, 0, v.z).normalized()) > 0.45: c.append(q[0])
	var p: Vector3
	if not c.is_empty(): p = g.t * c[randi() % c.size()]
	else: p = g.t * Vector3(0, 6.0, -g.tam.y * 0.5); var v := al - p; v.y = 0; p += v.normalized() * minf(g.tam.x, g.tam.y) * 0.42 # nenhuma boca aponta para lá: atira de cima do muro
	luta.canhao(p, (al - p).normalized(), ano, 1.15); var certo := randf() < 0.34; if not certo: var e := Vector2.from_angle(randf() * TAU) * randf_range(11, 24); al = Vector3(al.x + e.x, 0, al.z + e.y)
	else: al += Vector3(randf_range(-5, 5), randf_range(0, 2), randf_range(-5, 5))
	luta.bala(p, al, p.distance_to(al) / BALA, "navio" if certo else "agua" if Mapa.tipo(al.x, al.z) < 2 else "terra", s)

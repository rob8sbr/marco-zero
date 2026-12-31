class_name Pedras
extends Node3D
## Pedras que aparecem fora da água: corredeiras e baixios nos rios, pedras na costa. E o que desce boiando na corrente.
## Os lugares saem do desenho do mapa (Mare.quedas, Mapa.vau), sempre iguais; some onde houver construção, via ou terra desconhecida.
var cid: Cidade; var lugar := []; var mms := []; var sinal := ""; var t := 0.0; var nivel := 2; var sujo := false; var t_ref := 0
var boia := []; var bmm := []; var r := RandomNumberGenerator.new()
const MB := 70

func cria() -> void:
	for n in get_children(): n.queue_free()
	lugar = []; mms = []; sinal = ""; boia = []; bmm = []; var z := RandomNumberGenerator.new()
	for i in Mapa.ter.size():
		var x := i % Mapa.W; var y := i / Mapa.W; var q: float = Mare.quedas[i] if i < Mare.quedas.size() else 0.0; if q <= 0.0: continue
		z.seed = i * 7919 + 5; var vau: bool = Mapa.vau[i] > 0; var mar: bool = Mapa.ter[i] == 0; var n := 9 if vau else (4 if mar else 5)
		for k in n:
			var p := Vector3((x + z.randf()) * Mapa.L, 0, (y + z.randf()) * Mapa.L); var h := Mapa.altura(p.x, p.z); if h > 0.12: continue
			var s := z.randf_range(0.45, 1.0) if vau else (z.randf_range(1.0, 3.4) if mar else z.randf_range(0.9, 2.3)); var sobe := z.randf_range(-0.12, 0.10) if vau else z.randf_range(0.0, 0.45) * s * 0.6
			if not vau and h < -3.2 and z.randf() < 0.5: continue
			p.y = sobe - 0.30 * s; var b := Basis(Vector3.UP, z.randf() * TAU).rotated(Vector3.RIGHT, z.randf_range(-0.2, 0.2)).scaled(Vector3(s, maxf(s * z.randf_range(0.7, 1.1), (sobe - h) * 0.55), s)); lugar.append([i, z.randi() % 4, Transform3D(b, p)])
	for k in 4:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Fundo._pedra(k * 13 + 6).pronta(Materiais.de); var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.custom_aabb = AABB(Vector3(0, -10, 0), Vector3(Mapa.W * Mapa.L, 30, Mapa.H * Mapa.L)); add_child(n); mms.append(mm)
	for k in 3:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = (Fundo._aguape(k + 21) if k < 2 else Fundo._tronco(9)).pronta(Materiais.de); mm.instance_count = MB; mm.visible_instance_count = 0; var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.custom_aabb = AABB(Vector3(0, -5, 0), Vector3(Mapa.W * Mapa.L, 10, Mapa.H * Mapa.L)); add_child(n); bmm.append(mm)
func refaz() -> void: # chamado quando mudam construções, vias ou o que se conhece do mapa
	var T := [[], [], [], []]
	for q in lugar:
		var i: int = q[0]; if i >= cid.sab.size() or not cid.sab[i] or cid.ocupa.has(i) or (cid.via_nos.has(i) and cid.via_nos[i].t > 2): continue
		T[q[1]].append(q[2])
	for k in 4: mms[k].instance_count = T[k].size(); for j in T[k].size(): mms[k].set_instance_transform(j, T[k][j])

func _process(dt: float) -> void: # galhos e tufos descem com a corrente
	if sujo and cid and not cid.sab.is_empty() and Time.get_ticks_msec() - t_ref > 900: sujo = false; t_ref = Time.get_ticks_msec(); refaz()
	if bmm.is_empty() or cid == null or cid.sab.is_empty(): return
	var c := get_viewport().get_camera_3d(); var alto := c.global_position.y if c else 999.0
	if nivel == 0 or alto > 330.0: for m in bmm: m.visible_instance_count = 0
	if nivel == 0 or alto > 330.0: return
	var o := cid.olho; var R := clampf(alto * 1.1, 60.0, 190.0); t -= dt
	if t <= 0.0 and boia.size() < MB: # nasce rio acima ou por perto, onde há corrente
		t = 0.02
		for v in 14:
			var a := r.randf() * TAU; var p := Vector2(o.x, o.z) + Vector2.from_angle(a) * sqrt(r.randf()) * R; var i := Mapa.quadra(Vector3(p.x, 0, p.y)); if i < 0 or Mapa.ter[i] != 1 or not cid.sab[i] or Mare.rumo(p).length() < 0.35 or Mapa.altura(p.x, p.y) > -0.5: continue
			boia.append({p = p, g = r.randf() * TAU, w = r.randf_range(-0.25, 0.25), s = r.randf_range(0.45, 1.0), u = 0.0, f = r.randf_range(14.0, 34.0), k = 2 if r.randf() < 0.35 else r.randi() % 2}); break
	var n := [0, 0, 0]; var j := 0
	while j < boia.size():
		var b: Dictionary = boia[j]; b.u += dt; var v := Mare.rumo(b.p) * Mare.VEL; b.p += v * dt; b.g += b.w * dt
		var h := Mapa.altura(b.p.x, b.p.y); if b.u > b.f or h > -0.12 or v.length() < 0.15 or b.p.distance_to(Vector2(o.x, o.z)) > R * 1.5: b.u = maxf(b.u, b.f - 1.5) if b.u < b.f else b.u
		if b.u >= b.f: boia.remove_at(j); continue
		j += 1; var e: float = b.s * smoothstep(0.0, 1.5, b.u) * smoothstep(0.0, 1.5, b.f - b.u) * (0.55 if b.k == 2 else 0.8); if n[b.k] >= MB: continue
		bmm[b.k].set_instance_transform(n[b.k], Transform3D(Basis(Vector3.UP, b.g).scaled(Vector3.ONE * maxf(e, 0.001)), Vector3(b.p.x, -0.10 if b.k == 2 else 0.01, b.p.y))); n[b.k] += 1
	for k in 3: bmm[k].visible_instance_count = n[k]

class_name Vida
extends Node3D
## O que se mexe e enfeita sem mudar regra nenhuma: gente, veículos, trem, baleias, cardumes, jazidas e marcos.
const R := 135.0
const MODERNAS := ["homem", "mulher"]
var cid: Cidade; var ano := 1750; var hora := 16.0; var chuva := false; var nivel := 1; var adj := {}; var perto := []; var t_perto := 0.0; var ag := []; var mm := {}; var figuras := {}; var suja := true; var r := RandomNumberGenerator.new(); var n_via := 0; var n_casas := 0; var trem := {}; var bal := []; var card := []; var fixos := {}; var ativo := true; var locs := []; var loc_v := ""

func limpa() -> void:
	for c in get_children(): c.queue_free()
	ag = []; mm = {}; adj = {}; perto = []; trem = {}; bal = []; card = []; fixos = {}; suja = true; locs = []; loc_v = ""
func refaz() -> void: # vizinhos de cada nó, nos dois sentidos
	suja = false; adj = {}
	for i in cid.via_nos: adj[i] = []
	for i in cid.via_nos: for j in cid.via_nos[i].a: var b := int(j); if cid.via_nos.has(b): adj[i].append(b); adj[b].append(i)
	var K := []; for a in ag: if a.a in adj and a.b in adj and a.b in adj[a.a]: K.append(a)
	ag = K

func recebe(m: Dictionary) -> void:
	ano = int(m.ano); if m.has("vias"): suja = true
	if m.has("tri"): _trilhos(m.tri)
	if m.has("jaz"): _jazidas(m.jaz)
	if m.has("loc"): locs = m.loc
	if m.has("loc") or m.has("B"): # marco coberto por construção some
		var v := locs.filter(func(e): return not cid.ocupa.has(int(e[0]))); if str(v) != loc_v: loc_v = str(v); cid.clareiras(v); _marcos(v)
	if m.has("bal"): _baleias(m.bal)
	if m.has("card"): _cardumes(m.card)

# ---------------------------------------------------------------- agentes
func tipos() -> Array: # veículos da época, com o peso de cada um
	if ano < 1800: return [["cavaleiro", 4], ["carro_boi", 3], ["tropa_mulas", 2], ["carroca", 2]]
	if ano < 1892: return [["cavaleiro", 3], ["carro_boi", 2], ["tropa_mulas", 1], ["carroca", 4], ["charrete", 3]]
	if ano < 1912: return [["cavaleiro", 1], ["carroca", 4], ["charrete", 4], ["bonde", 2]]
	if ano < 1930: return [["carroca", 2], ["charrete", 1], ["bonde", 2], ["fordinho", 4], ["caminhao_velho", 1]]
	if ano < 1957: return [["carroca", 1], ["bonde", 1], ["fordinho", 7], ["caminhao_velho", 3]]
	return [["carro0", 6], ["carro1", 4], ["carro2", 4], ["onibus", 2], ["caminhao", 1]]
func _malha(t: String) -> ArrayMesh:
	if not figuras.has(t):
		var m: Malha
		if t in ["homem", "mulher", "homem_a", "mulher_a"]: m = Malha.new(); Veiculos.pessoa(m, not t.ends_with("_a"), t.begins_with("mulher"), t.ends_with("_a") and t.begins_with("homem"))
		else: m = Veiculos.faz(t)
		figuras[t] = m.pronta(Materiais.de)
	return figuras[t]
func _mm(t: String) -> MultiMesh:
	if not mm.has(t): var q := MultiMesh.new(); q.transform_format = MultiMesh.TRANSFORM_3D; q.use_colors = true; q.use_custom_data = true; q.mesh = _malha(t); q.instance_count = 260; q.visible_instance_count = 0; var n := MultiMeshInstance3D.new(); n.multimesh = q; n.custom_aabb = AABB(Vector3(-20, -80, -20), Vector3(Mapa.W * Mapa.L + 40, 400, Mapa.H * Mapa.L + 40)); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if nivel > 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); mm[t] = q
	return mm[t]
func _lista(o: Vector3) -> void: # nós de via em volta da câmera
	perto = []; n_via = 0; n_casas = 0; var x0 := int(o.x / Mapa.L); var y0 := int(o.z / Mapa.L); var e := int(R / Mapa.L)
	for y in range(y0 - e, y0 + e + 1): for x in range(x0 - e, x0 + e + 1):
		if x < 0 or y < 0 or x >= Mapa.W or y >= Mapa.H or (x - x0) * (x - x0) + (y - y0) * (y - y0) > e * e: continue
		var i := y * Mapa.W + x; if adj.has(i): perto.append(i); n_via += 1
		if cid.ocupa.has(i): var b: Dictionary = cid.pred[cid.ocupa[i]]; if b.k != "roca": n_casas += mini(int(b.get("l", 1)), 5)
const CARROS := ["#d9dcdd", "#c9ccd0", "#2b2f33", "#8d9396", "#a33a30", "#3d5a78", "#f0efe9", "#5a6a5a", "#c9b48a", "#e0a83a"]
func roda_em(i: int) -> bool: return cid.via_nos[i].t >= 3 and not (cid.praca and maxi(absi(Mapa.X(i) - Mapa.X(cid.centro)), absi(Mapa.Y(i) - Mapa.Y(cid.centro))) <= 1) # veículo não entra na praça
func _segue_corredor(a: Dictionary) -> Array: # em frente pela mesma pista, atravessando cruzamentos; na ponta, volta pela outra
	var d: Vector2 = Cidade.SENT[a.dv]; var j: int = a.b + int(d.x) + int(d.y) * Mapa.W; if cid.via_nos.has(j) and cid.via_nos[j].t > 2 and (not cid.aves.has(j) or (cid.aves[j].d == a.dv and cid.aves[j].c == a.cv)): if cid.aves.has(j) or _mais(j, a): return [j]
	if cid.aves.has(a.b): a.dv = (a.dv + 2) % 4; return [cid.aves[a.b].p]
	a.fim = true; return []
func _mais(j: int, a: Dictionary) -> bool: # depois do cruzamento a avenida continua?
	var d: Vector2 = Cidade.SENT[a.dv]; for k in range(1, 4): var i: int = j + (int(d.x) + int(d.y) * Mapa.W) * k; if cid.aves.has(i) and cid.aves[i].d == a.dv and cid.aves[i].c == a.cv: return true
	return false
func _coletivo() -> void: # bonde ou ônibus do corredor, perto da câmera
	var l := perto.filter(func(i): return cid.aves.has(i) and cid.aves[i].c > 0); if l.is_empty(): return
	var a: int = l[r.randi() % l.size()]; var q: Dictionary = cid.aves[a]; var d: Vector2 = Cidade.SENT[q.d]; var b: int = a + int(d.x) + int(d.y) * Mapa.W; if not cid.aves.has(b) or cid.aves[b].d != q.d: return
	if ag.any(func(z): return z.get("cor", false) and z.pos != Vector3.INF and z.pos.distance_to(Mapa.meio(a)) < 45.0): return
	var t := "onibus" if q.c == 2 else ("bonde" if ano < 1960 else "vlt"); var v := r.randf_range(6.5, 8.0) if q.c == 1 else r.randf_range(9.0, 11.0)
	ag.append({t = t, cor = true, dv = q.d, cv = q.c, carro = true, a = a, b = b, u = r.randf(), v = v, vv = v, lado = 1.0, fo = 0.2, pos = Vector3.INF, g = 0.0, c = (Color("#c2382c") if q.c == 2 else Color.WHITE).srgb_to_linear(), k = Color(r.randf(), r.randf(), 1.0, r.randf()), para = 0.0})
func _nasce(carro: bool) -> void:
	if perto.is_empty(): return
	if carro and r.randf() < 0.25: _coletivo()
	for v in 6:
		var a: int = perto[r.randi() % perto.size()]; if adj[a].is_empty() or (carro and not roda_em(a)): continue
		var b: int = adj[a][r.randi() % adj[a].size()]; if carro and (not roda_em(b) or cid.contramao(a, b)): continue
		var p: Vector2 = cid.via_nos[a].p; if carro and Vector2(cid.olho.x, cid.olho.z).distance_to(p) < 30.0 and r.randf() < 0.7: continue
		var t := ""
		if carro:
			var T := tipos(); var s := 0; for q in T: s += q[1]
			var k := r.randi() % s
			for q in T:
				k -= q[1]
				if k < 0: t = q[0]; break
			if t == "bonde" and (cid.via_nos[a].t < 4 or ag.filter(func(q): return q.t == "bonde").size() > 2): t = "carroca" if ano < 1930 else "fordinho"
		else: t = ("mulher" if r.randf() < 0.5 else "homem") + ("_a" if ano < 1928 else "")
		var moto := t in ["carro0", "carro1", "carro2", "onibus", "caminhao"]; var vel := r.randf_range(0.9, 1.45) if not carro else (r.randf_range(7.5, 10.5) if moto else (r.randf_range(5.0, 6.5) if t in ["fordinho", "caminhao_velho", "bonde"] else r.randf_range(1.3, 2.4)))
		var c := Color.WHITE
		if moto: c = Color(CARROS[r.randi() % CARROS.size()])
		elif t == "fordinho" or t == "caminhao_velho": c = Color(["#1c1e20", "#26302a", "#3a2220", "#1f2a3a", "#5a4a34"][r.randi() % 5])
		if t == "caminhao": c = Color("#e2e2dd")
		if t == "onibus": c = Color(["#c23b2e", "#2f6f9a", "#e0a83a", "#3f8a5a"][r.randi() % 4])
		ag.append({t = t, carro = carro, a = a, b = b, u = r.randf(), v = vel, vv = vel, lado = 1.0 if carro or r.randf() < 0.5 else -1.0, fo = r.randf_range(0.2, 0.9), pos = Vector3.INF, g = 0.0, c = c.srgb_to_linear(), k = Color(r.randf(), r.randf(), 1.0, r.randf()), para = 0.0}); return
func _process(dt: float) -> void:
	if cid == null or cid.via_nos.is_empty() or not ativo: return
	if suja: refaz()
	dt = minf(dt, 0.1); _trem(dt); _agua(dt); t_perto -= dt; var foco := cid.olho; var cam := get_viewport().get_camera_3d(); if cam: foco = cam.global_position - cam.global_basis.z * 55.0
	var alto := (cam.global_position.y - Mapa.altura(foco.x, foco.z)) if cam else 0.0; var some := alto > 330.0
	if t_perto <= 0.0: t_perto = 0.6; _lista(foco)
	var noite := 0.25 if hora < 5.5 or hora > 22.0 else (0.6 if hora > 19.5 or hora < 7.0 else 1.0); if chuva: noite *= 0.6
	var mg: int = 0 if some else int(minf([24, 50, 110, 170, 230][nivel], n_casas * 0.75) * noite); var mc: int = 0 if some else int(minf([8, 14, 34, 48, 60][nivel], minf(n_via * 0.32, n_casas * (0.10 if ano < 1912 else 0.22))) * maxf(noite, 0.4)); var ng := 0; var nc := 0; var V := []; var fila := {}
	for a in ag:
		if a.get("fim", false) or (a.get("cor", false) and not cid.aves.has(a.a) and not cid.aves.has(a.b)): continue
		var pa: Vector2 = cid.via_nos[a.a].p; if pa.distance_to(Vector2(foco.x, foco.z)) > R + 45.0: continue
		if a.carro:
			nc += 1
			if nc > mc + 6: continue
			var k := Vector2i(a.a, a.b)
			if not fila.has(k): fila[k] = []
			fila[k].append(a)
		else:
			ng += 1
			if ng > mg + 12: continue
		V.append(a)
	ag = V
	for k in 5: if ng < mg: _nasce(false); ng += 1
	if nc < mc: _nasce(true)
	var N := {}; for t in mm: N[t] = 0
	for a in ag: _move(a, dt, fila); var q := _mm(a.t); var i: int = N.get(a.t, 0); if i < 260: q.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a.g), a.pos)); q.set_instance_color(i, a.c); q.set_instance_custom_data(i, Color(a.k.r, a.k.g, (0.0 if a.para > 0.0 else 1.0) if not a.carro else clampf(a.vv / 1.2, 0.0, 1.0), a.k.a)); N[a.t] = i + 1
	for t in mm: mm[t].visible_instance_count = N.get(t, 0)
func _move(a: Dictionary, dt: float, fila: Dictionary) -> void:
	if a.para > 0.0:
		a.para -= dt
		if a.pos != Vector3.INF: return
	var pa: Vector2 = cid.via_nos[a.a].p; var pb: Vector2 = cid.via_nos[a.b].p; var L := maxf(pa.distance_to(pb), 0.5); var v: float = a.v
	if a.carro: # não encosta em quem vai na frente
		for o in fila.get(Vector2i(a.a, a.b), []): if o != a and o.get("cor", false) == a.get("cor", false) and o.get("cima", false) == a.get("cima", false) and o.u > a.u and (o.u - a.u) * L < (12.0 if a.t == "onibus" or o.t == "onibus" else 7.5): v = minf(v, o.vv * 0.9)
		if adj[a.b].size() > 2 and not a.get("cor", false) and not a.get("cima", false) and (1.0 - a.u) * L < 6.0: v *= 0.55
	if a.get("cor", false) and cid.aves.has(a.a) and posmod(Mapa.X(a.a) if a.dv % 2 == 0 else Mapa.Y(a.a), 8) == 4 and a.u > 0.05 and a.get("pu", -1) != a.a: a.pu = a.a; a.para = 3.5 # parada
	elif not a.carro and r.randf() < dt * 0.02: a.para = r.randf_range(2.0, 7.0)
	a.vv = lerpf(a.vv, v, 1.0 - exp(-dt * 2.5)); a.u += a.vv * dt / L
	if a.u >= 1.0: # escolhe a próxima rua
		var ops := []; for j in adj.get(a.b, []): if j != a.a and (not a.carro or (roda_em(j) and not cid.contramao(a.b, j))): ops.append(j)
		if a.get("cor", false): ops = _segue_corredor(a)
		if a.get("cima", false): # em cima do viaduto só se segue em frente
			var f: int = a.b + (a.b - a.a); if f in ops: ops = [f]
		var n: int = a.a if ops.is_empty() else ops[r.randi() % ops.size()]; a.a = a.b; a.b = n; a.u = 0.0; pa = cid.via_nos[a.a].p; pb = cid.via_nos[a.b].p
	var d := (pb - pa).normalized(); var s := Vector2(-d.y, d.x); var w: float = Cidade.LARG[mini(cid.via_nos[a.a].t, cid.via_nos[a.b].t)]; var fora: float = (-4.45 if a.get("cor", false) else (w * 0.25 if not cid.aves.has(a.a) else (w * 0.25 if a.fo > 0.55 else -w * 0.25))) if a.carro else (w / 2 + a.fo + (1.25 if cid.arb.has(a.a) and cid.arb.has(a.b) else 0.0) if w > 5.0 else w * 0.3 * a.fo); if not a.carro and cid.aves.has(a.a) and cid.via_nos.has(cid.aves[a.a].p): a.lado = 1.0 if s.dot(pa - cid.via_nos[cid.aves[a.a].p].p) > -0.1 else -1.0 # quem anda fica na calçada de fora
	var p: Vector2 = pa.lerp(pb, a.u) + s * fora * a.lado; for q in Cidade.quinas: var dq: float = p.distance_to(q); if dq < 9.0: p += (Vector2(Mapa.meio(cid.centro).x, Mapa.meio(cid.centro).z) - q).normalized() * 1.9 * (1.0 - dq / 9.0) # esquina redonda da praça
	var y := Mapa.sobre(p.x, p.y) + (0.13 if a.carro else 0.1)
	if a.carro and not cid.elev_c.is_empty():
		var vt: Dictionary = cid.elev_c.get(a.a, cid.elev_c.get(a.b, {})); var longo: bool = not vt.is_empty() and vt.f == 3 and (absf(d.x) > 0.9 if vt.h else absf(d.y) > 0.9) and (not vt.h and (pa.x < vt.m * Mapa.L) == (pb.x < vt.m * Mapa.L) or vt.h and (pa.y < vt.m * Mapa.L) == (pb.y < vt.m * Mapa.L))
		if longo:
			if a.get("ev", -1) != vt.id: a.ev = vt.id; a.cima = not cid.elev_c.has(a.a) and a.t in ["fordinho", "caminhao_velho", "carro0", "carro1", "carro2", "onibus", "caminhao"] and r.randf() < 0.8
			var lad: float = signf((pa.y if vt.h else pa.x) - vt.m * Mapa.L); var eixo: float = p.x if vt.h else p.y; var fo: float = 2.35 if a.cima else 7.3
			if eixo > Elevado.ini(vt) - 5.0 and eixo < Elevado.fim(vt) + 5.0: p = Elevado.ponto(vt, eixo, lad * fo); y = Elevado.alto(vt, eixo) + 0.02 if a.cima and eixo > Elevado.ini(vt) and eixo < Elevado.fim(vt) else Mapa.sobre(p.x, p.y) + 0.13
		elif a.has("ev"): a.erase("ev"); a.cima = false
	var alvo := Vector3(p.x, y, p.y)
	if a.pos == Vector3.INF: a.pos = alvo; a.g = atan2(-d.y, d.x); return
	var an: Vector3 = a.pos; a.pos = an.lerp(alvo, 1.0 - exp(-dt * (3.2 if a.carro else 2.2))); var m: Vector3 = a.pos - an
	if Vector2(m.x, m.z).length() > 0.0015: a.g = lerp_angle(a.g, atan2(-m.z, m.x), 1.0 - exp(-dt * 6.0))

# ---------------------------------------------------------------- trem
func _trilhos(l: Array) -> void:
	if trem.has("n"): for n in trem.n: n.queue_free()
	trem = {}; if l.size() < 4: return
	var P := []; for i in l: P.append(Mapa.meio(int(i)))
	for v in 3:
		var Q := P.duplicate(); for i in range(1, P.size() - 1): Q[i] = (P[i - 1] + P[i] * 2.0 + P[i + 1]) / 4.0
		P = Q
	var c := Curve3D.new(); for i in P.size(): var tg: Vector3 = (P[mini(i + 1, P.size() - 1)] - P[maxi(i - 1, 0)]) / 6.0; tg.y = 0; c.add_point(P[i], -tg, tg)
	var tot := c.get_baked_length(); var H := PackedFloat32Array(); var n := int(tot / 4.0); for i in n + 1: var p: Vector3 = c.sample_baked(tot * i / n); H.append(Mapa.sobre(p.x, p.z))
	for v in 6:
		var G := H.duplicate(); for i in range(1, n): G[i] = maxf((H[i - 1] + H[i] + H[i + 1]) / 3.0, Mapa.sobre(c.sample_baked(tot * i / n).x, c.sample_baked(tot * i / n).z) - 0.2)
		H = G
	trem = {c = c, H = H, tot = tot, s = 20.0, dir = 1.0, para = 0.0, n = [], carros = [], v = 0.0}; var m := Malha.new(); var ps := 200
	for i in n:
		var A := via(4.0 * i * tot / (n * 4.0)); var B := via(4.0 * (i + 1) * tot / (n * 4.0)); var d := (B - A).normalized(); var s := d.cross(Vector3.UP).normalized(); var u := Vector3.UP
		m.quad("rocha", A + s * 2.6 - u * 0.5, B + s * 2.6 - u * 0.5, B + s * 1.4 + u * 0.14, A + s * 1.4 + u * 0.14, Color(0.8, 0.78, 0.75)); m.quad("rocha", B - s * 2.6 - u * 0.5, A - s * 2.6 - u * 0.5, A - s * 1.4 + u * 0.14, B - s * 1.4 + u * 0.14, Color(0.8, 0.78, 0.75)); m.quad("rocha", A + s * 1.4 + u * 0.14, B + s * 1.4 + u * 0.14, B - s * 1.4 + u * 0.14, A - s * 1.4 + u * 0.14, Color(0.8, 0.78, 0.75))
		for q in [-0.72, 0.72]: m.barra("ferro", A + s * q + u * 0.3, B + s * q + u * 0.3, 0.08, Color("#8a7a70"), 0.14)
		for k in 5: var o: Vector3 = A.lerp(B, (k + 0.5) / 5.0) + u * 0.14; m.barra("tabua", o - s * 1.15, o + s * 1.15, 0.22, Color(0.7, 0.62, 0.55), 0.13)
		var me := (A + B) / 2; if Mapa.tipo(me.x, me.z) < 2 and i % 2 == 0: m.caixa("cantaria", Vector3(me.x, -7, me.z), Vector3(2.0, 7.0 + me.y - 0.3, 2.0), Color("#d0c6b6"), "fdet")
		if i % ps == ps - 1 or i == n - 1: var mi := MeshInstance3D.new(); mi.mesh = m.pronta(Materiais.de); mi.visibility_range_end = 900.0; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi); trem.n.append(mi); m = Malha.new()
func via(s: float) -> Vector3: var p: Vector3 = trem.c.sample_baked(clampf(s, 0.0, trem.tot)); var k: float = clampf(s / trem.tot, 0.0, 0.9999) * (trem.H.size() - 1); p.y = lerpf(trem.H[int(k)], trem.H[int(k) + 1], fmod(k, 1.0)) + 0.25; return p
func _trem(dt: float) -> void:
	if trem.is_empty(): return
	var novo := ano >= 1955
	if trem.carros.is_empty() or trem.get("novo") != novo:
		for q in trem.carros: q.queue_free()
		trem.carros = []; trem.novo = novo; for k in 5: var mi := MeshInstance3D.new(); mi.mesh = _malha(("diesel" if novo else "vapor") if k == 0 else ("vagao_novo" if novo and k > 1 else "vagao")); mi.visibility_range_end = 800.0; add_child(mi); trem.carros.append(mi)
		if not novo: var f := CPUParticles3D.new(); f.amount = 34; f.lifetime = 3.2; f.position = Vector3(2.6, 3.7, 0); f.direction = Vector3.UP; f.spread = 12.0; f.initial_velocity_min = 2.0; f.initial_velocity_max = 3.5; f.gravity = Vector3(0, 0.6, 0); f.scale_amount_min = 0.6; f.scale_amount_max = 1.2; var cv := Curve.new(); cv.add_point(Vector2(0, 0.35)); cv.add_point(Vector2(1, 1.0)); f.scale_amount_curve = cv; var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 8; sm.rings = 4; var sm2 := StandardMaterial3D.new(); sm2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm2.albedo_color = Color(0.82, 0.82, 0.82, 0.22); sm2.vertex_color_use_as_albedo = true; sm.material = sm2; f.mesh = sm; var gr := Gradient.new(); gr.set_color(0, Color(0.6, 0.6, 0.6, 1.0)); gr.set_color(1, Color(1, 1, 1, 0.0)); f.color_ramp = gr; trem.carros[0].add_child(f)
	var comp := 52.0; trem.para -= dt
	if trem.para <= 0.0:
		var alvo: float = 11.0 if not novo else 17.0; var falta: float = (trem.tot - 8.0 - trem.s) if trem.dir > 0 else (trem.s - comp - 4.0); alvo = minf(alvo, 1.0 + falta * 0.12); trem.v = move_toward(trem.v, alvo, dt * 1.2); trem.s += trem.v * dt * trem.dir
		if falta < 0.6: trem.para = 14.0; trem.v = 0.0; trem.dir = -trem.dir
	var s: float = maxf(trem.s, comp * 0.2)
	for k in trem.carros.size():
		var L := 11.5 if novo else (10.6 if k else 10.0); var a := via(s); var b := via(s - L * 0.8); var x := (a - b).normalized(); if x == Vector3.ZERO: x = Vector3.RIGHT
		var z := x.cross(Vector3.UP).normalized(); trem.carros[k].transform = Transform3D(Basis(x, z.cross(x), z), (a + b) / 2 + Vector3(0, 0.12, 0)); s -= L if k else L + (3.4 if not novo else 1.0)

# ---------------------------------------------------------------- água
func _baleias(l: Array) -> void:
	for b in bal: b.n.queue_free()
	bal = []; if l.is_empty(): return
	if not figuras.has("baleia"):
		var m := Malha.new(); var c := Color("#2c363d").srgb_to_linear(); m.tubo("cal", [Vector3(-6.5, 0.1, 0), Vector3(-4.0, 0.0, 0), Vector3(0, 0, 0), Vector3(3.5, 0, 0), Vector3(5.6, -0.2, 0), Vector3(6.4, -0.4, 0)], [0.15, 0.75, 1.7, 1.75, 1.1, 0.2], 12, [c, c, c, c, c, c]); for s in [-1, 1]: m.quad("cal", Vector3(-6.4, 0.15, 0), Vector3(-7.6, 0.3, s * 2.1), Vector3(-8.2, 0.3, s * 1.9), Vector3(-7.3, 0.18, 0), Color("#2c363d")); m.quad("cal", Vector3(-7.3, 0.18, 0), Vector3(-8.2, 0.3, s * 1.9), Vector3(-7.6, 0.3, s * 2.1), Vector3(-6.4, 0.15, 0), Color("#2c363d")); m.quad("cal", Vector3(2.6, -0.5, s * 1.4), Vector3(1.4, -0.9, s * 3.8), Vector3(0.6, -0.9, s * 3.6), Vector3(1.2, -0.5, s * 1.5), Color("#2c363d"))
		m.torno("cal", Vector3(-2.4, 1.0, 0), [Vector2(0.4, 0), Vector2(0.05, 0.7)], 5, Color("#2c363d")); figuras["baleia"] = m.pronta(Materiais.de)
	for q in l: for k in int(q[1]): var n := MeshInstance3D.new(); n.mesh = figuras["baleia"]; n.visibility_range_end = 900.0; add_child(n); var o := Mapa.meio(int(q[0])); bal.append({n = n, o = o, f = r.randf() * TAU, R = 14.0 + k * 9.0})
func _cardumes(l: Array) -> void:
	for b in card: b.n.queue_free()
	card = []; ponto_card = {}; if l.is_empty(): return
	var fm := Malha.new() # roda de peixes grandes perto da tona, e a mancha escura do cardume
	for k in 190:
		var a := TAU * k / 190.0 * 3.0 + r.randf() * 0.2; var ra := r.randf_range(2.5, 9.5); var p := Vector3(cos(a) * ra, r.randf_range(-0.75, -0.16), sin(a) * ra); var d := Vector3(-sin(a), 0, cos(a)); var s := d.cross(Vector3.UP); var e := r.randf_range(0.85, 1.5); var c := Color("#9fb4ba") if k % 3 else Color("#d3dcd8")
		for v in [1.0, -1.0]: fm.quad("cal", p - d * 0.62 * e, p + s * 0.17 * e * v, p + d * 0.55 * e, p - s * 0.17 * e * v, c); fm.quad("cal", p - d * 0.55 * e, p - (d * 0.86 - s * 0.22 * v) * e, p - d * 0.74 * e, p - (d * 0.86 + s * 0.22 * v) * e, c)
	for k in 9: var a := TAU * k / 9.0; var p := Vector3(cos(a) * r.randf_range(4, 9), r.randf_range(7.0, 11.0), sin(a) * r.randf_range(4, 9)); var u := Vector3(-sin(a), 0, cos(a)); for lado in [1.0, -1.0]: var w := p + Vector3(cos(a) * lado, 0.32, sin(a) * lado) * 1.15; for n in [Vector3.UP, Vector3.DOWN]: fm.tri("cal", p + u * 0.3, p - u * 0.28, w - u * 0.2, n, Color("#f5f6f3")) # gaivotas denunciam o cardume
	figuras["cardume"] = fm.pronta(Materiais.de); bichos_pesca = []
	for q in l:
		var n := MeshInstance3D.new(); var e := 0.75 + 0.28 * float(q[1]); n.mesh = figuras["cardume"]; n.visibility_range_end = 750.0; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.position = Mapa.meio(int(q[0])) * Vector3(1, 0, 1); n.scale = Vector3(e, 1.0, e); add_child(n); card.append({n = n}); bichos_pesca.append(n.position)
		for y in [-1, 0, 1]: for x in [-1, 0, 1]: ponto_card[int(q[0]) + y * Mapa.W + x] = true
var bichos_pesca := []; var ponto_card := {} # onde o mapa pequeno marca os cardumes
func _agua(dt: float) -> void:
	for b in bal: b.f += dt * 0.09; var o: Vector3 = b.o + Vector3(cos(b.f) * b.R, 0, sin(b.f) * b.R); o.y = -1.5 + sin(b.f * 9.0 + b.R) * 1.3; b.n.position = o; b.n.rotation = Vector3(0, -b.f - PI / 2, cos(b.f * 9.0 + b.R) * 0.12)
	for c in card: c.n.rotation.y -= dt * 0.22

# ---------------------------------------------------------------- jazidas e marcos
static func pedra(m: Malha, mat: String, o: Vector3, t: Vector3, s: int, c := Color.WHITE) -> void: # pedra irregular
	var q := RandomNumberGenerator.new(); q.seed = s; var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, q.randf() * TAU).rotated(Vector3.RIGHT, q.randf_range(-0.2, 0.2)).scaled(Vector3(1, 1, t.z / t.x)), o); var P := [Vector2(0.75, -0.4)]; for k in 4: P.append(Vector2([1.0, 0.92, 0.62, 0.3][k] * q.randf_range(0.82, 1.12), [0.1, 0.45, 0.8, 0.98][k] * q.randf_range(0.9, 1.05)))
	P.append(Vector2(0, 1.0)); m.torno(mat, Vector3.ZERO, P.map(func(v): return Vector2(v.x * t.x, v.y * t.y)), 7, c); m.T = t0
func _fixo(k: String) -> void:
	if fixos.has(k): for n in fixos[k]: n.queue_free()
	fixos[k] = []
func _jazidas(l: Array) -> void:
	_fixo("jaz"); var G := {}
	for i in range(0, l.size(), 2):
		var q := Vector2i(Mapa.X(int(l[i])) / 32, Mapa.Y(int(l[i])) / 32)
		if not G.has(q): G[q] = []
		G[q].append([int(l[i]), int(l[i + 1])])
	for q in G:
		var m := Malha.new()
		for e in G[q]:
			var i: int = e[0]; var z := RandomNumberGenerator.new(); z.seed = i; var cheio: bool = cid.via_nos.has(i) or [1, -1, Mapa.W, -Mapa.W].any(func(q): return cid.ocupa.has(i + q))
			for k in (0 if cheio else 6): # dentro da cidade, a jazida some sob as casas
				var p := Vector3((Mapa.X(i) + z.randf_range(0.1, 0.9)) * Mapa.L, 0, (Mapa.Y(i) + z.randf_range(0.1, 0.9)) * Mapa.L); p.y = Mapa.altura(p.x, p.z); var t := z.randf_range(0.5, 1.5)
				match e[1]:
					1: pedra(m, "rocha", p, Vector3(t, t * 0.8, t), i + k, Color(1.0, 0.96, 0.86)); m.torno("metal", p + Vector3(0, t * 0.62, t * 0.55), [Vector2(0, 0), Vector2(0.12, 0.06), Vector2(0.09, 0.16), Vector2(0, 0.2)], 5, Color("#f2c230"))
					2: pedra(m, "pedra_cinza" if k % 2 else "rocha", p, Vector3(t * 1.5, t * 1.2, t * 1.3), i + k)
					3: pedra(m, "terra", p - Vector3(0, 0.1, 0), Vector3(t * 1.2, 0.45, t), i + k, Color(1.0, 0.72, 0.55))
					4: pedra(m, "rocha", p, Vector3(t * 1.2, t, t * 1.2), i + k, Color(0.72, 0.38, 0.30))
					5: pedra(m, "rocha", p, Vector3(t, t * 0.7, t), i + k, Color(0.16, 0.16, 0.18))
					6: m.torno("borracha", p + Vector3(0, 0.03, 0), [Vector2(t * 1.6, 0), Vector2(0, 0.03)], 10, Color("#0a0a0c"))
		if m.sup.is_empty(): continue
		var mi := MeshInstance3D.new(); mi.mesh = m.pronta(Materiais.de); mi.visibility_range_end = 700.0; add_child(mi); fixos.jaz.append(mi)
func _marcos(l: Array) -> void:
	_fixo("loc")
	for e in l:
		var i := int(e[0]); var o := Mapa.meio(i); var m := Malha.new(); var no := MeshInstance3D.new(); add_child(no); fixos.loc.append(no); var alt := 9.0
		match str(e[1]):
			"cach":
				var z := RandomNumberGenerator.new(); z.seed = i
				for y in 5: for k in 7 - y: # paredão de pedras empilhadas, com um rego no meio
					var x := (k - (6 - y) / 2.0) * 1.9 + z.randf_range(-0.3, 0.3); var t := z.randf_range(1.35, 1.8); pedra(m, "rocha", o + Vector3(x, y * 1.35 - 0.7, -2.6 - y * 0.35 - (0.9 if absf(x) < 1.3 else 0.0) + z.randf_range(-0.2, 0.2)), Vector3(t, t * 0.95, t), i + y * 9 + k, Color(1.0, 0.96, 0.9))
				for k in 6: pedra(m, "rocha", o + Vector3(cos(k * 1.1 - 0.3) * 3.5, -0.3, 1.2 + sin(k * 1.1 - 0.3) * 2.9), Vector3.ONE * z.randf_range(0.5, 0.95), i + 80 + k)
				for k in 9: var x := -0.95 + k * 0.215; var des := z.randf_range(0.0, 0.16); var c := Color("#f4f8f8").lerp(Color("#a9c4cc"), z.randf() * 0.7); var P := [Vector2(-3.9, 6.0 - des), Vector2(-2.2 + des, 5.6 - des * 2.0), Vector2(-1.25 + des, 3.4), Vector2(-0.75 + des, 0.12)]; for q in 3: m.quad("cal", o + Vector3(x - 0.16, P[q + 1].y, P[q + 1].x), o + Vector3(x + 0.16, P[q + 1].y, P[q + 1].x), o + Vector3(x + 0.13, P[q].y, P[q].x), o + Vector3(x - 0.13, P[q].y, P[q].x), c)
				m.torno("vidro_alto", o + Vector3(0, 0.1, 1.2), [Vector2(3.3, 0), Vector2(0, 0.02)], 20, Color(0.2, 0.1, 0.1)); for k in 9: m.torno("cal", o + Vector3(z.randf_range(-1.2, 1.2), 0.06, -0.6 + z.randf_range(-0.1, 0.5)), [Vector2(0.32, 0), Vector2(0.2, 0.16), Vector2(0, 0.2)], 7, Color("#f2f7f7"))
			"gruta": Achados.gruta(m, o, i); alt = 11.0
			"pedra": Achados.pedra_pintada(m, o, i); alt = 10.0
			"arv": _arvore(no, 0, o, 2.7); alt = 34.0
			"frut": for k in 9: _arvore(no, 2 + k % 2, o + Vector3((k % 3 - 1) * 5.0, 0, (k / 3 - 1) * 5.0), 0.5)
			"ninhal":
				Achados.ninhal(m, o, i); alt = 13.0
		if not e[3]: Achados.estandarte(m, o + Vector3(5.2, 0, 5.2))
		if not m.sup.is_empty(): no.mesh = m.pronta(Materiais.de)
		if e[3]: var pl := Malha.new(); pl.caixa("madeira", o + Vector3(0, 0.7, 6.0), Vector3(1.6, 0.8, 0.1)); Casas.pilar(pl, o + Vector3(0, -0.3, 5.95), 1.4, 0.12); var x := MeshInstance3D.new(); x.mesh = pl.pronta(Materiais.de); no.add_child(x)
		var t := Label3D.new(); t.text = e[2] + ("" if e[3] else "\ntoque para ver"); t.billboard = BaseMaterial3D.BILLBOARD_ENABLED; t.fixed_size = true; t.pixel_size = 0.0007; t.font_size = 24; t.outline_size = 9; t.no_depth_test = true; t.position = o + Vector3(0, alt, 0); t.visibility_range_end = 700.0; no.add_child(t)
func _arvore(no: Node3D, v: int, o: Vector3, s: float) -> void: for g in [[0, 0.0, 190.0], [1, 190.0, 0.0]]: var t := MeshInstance3D.new(); t.mesh = cid.arv[v][g[0]]; t.visibility_range_begin = g[1]; t.visibility_range_end = g[2]; t.position = Vector3(o.x, Mapa.altura(o.x, o.z) - 0.1, o.z); t.scale = Vector3.ONE * s; no.add_child(t)

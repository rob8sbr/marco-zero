extends SceneTree
## Ergue todas as construções do jogo nas três distâncias e conta os triângulos. Uso: godot --headless --path . -s testes/familias.gd
func _init() -> void:
	Mapa.W = 8; Mapa.H = 8; var D := Familias.dados(); var L := []; var soma := {}
	for n in D.modelos: L.append([n, {"k": "casa", "mod": n}])
	for k in D.pub: L.append([k, {"k": k}])
	var T := JSON.parse_string(FileAccess.get_file_as_string("res://dados/tamanhos.json")) as Dictionary; var vazio := 0
	for q in L:
		for v in 3:
			var ano: int = [1760, 1900, 2000][v]; var b: Dictionary = q[1].duplicate(); b.merge({"id": 7 * v + 3, "i": 9 + v, "y": ano, "l": [1, 3, 5][v], "ob": 0}); var t: Array = T.get(b.k, [1, 1]); var tam := Vector2(t[0], t[1]) * 12.0 - Vector2(1.6, 1.6) if T.has(b.k) else Vector2(11.9, 10.4)
			var r := Familias.de(b, tam); var f: String = "?"
			for nivel in 3:
				var m := Malha.new(); var t0 := Time.get_ticks_usec(); Cidade.ergue(m, [{"k": b.k, "t": Transform3D.IDENTITY, "r": r, "ob": false, "id": b.id, "mod": ano > 1938}], nivel); var n := 0; for s in m.sup.values(): n += s.i.size() / 3
				if n < 8: vazio += 1; print("vazio: ", q[0], " ", ano)
				var k := [r.classe.get_global_name() if r.classe.has_method("get_global_name") else "?", nivel]; if not soma.has(k): soma[k] = [0, 0, 0, 0, ""]
				soma[k][0] += 1; soma[k][1] += n; soma[k][3] += Time.get_ticks_usec() - t0; if n > soma[k][2]: soma[k][2] = n; soma[k][4] = q[0]
	for k in soma: var s: Array = soma[k]; print("%s %d: %d prédios, %d triângulos em média, até %d (%s), %.1f ms" % [k[0], k[1], s[0], s[1] / s[0], s[2], s[4], s[3] / 1000.0 / s[0]])
	print("construções conferidas: ", L.size(), ", vazias: ", vazio); quit(1 if vazio else 0)

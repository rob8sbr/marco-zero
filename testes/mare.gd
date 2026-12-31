extends SceneTree
# Segue a corrente a partir de cada quadra de rio: tem de chegar ao mar ou à borda do mapa.
# Uso: godot --headless --path . -s testes/mare.gd -- partida.json [...]
func _init() -> void:
	for f in OS.get_cmdline_user_args():
		var s: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(f)); var W := int(s.w); var H := int(s.h); var ter := PackedByteArray(s.ter); var t0 := Time.get_ticks_msec(); var fl := Mare.corrente(ter, W, H); t0 = Time.get_ticks_msec() - t0
		var bom := 0; var preso := 0; var parado := 0
		for i in W * H:
			if ter[i] != 1: continue
			if fl[i] == Vector2.ZERO: parado += 1; continue
			var p := Vector2(i % W + 0.5, i / W + 0.5); var ok := false
			for n in 4000:
				var x := int(floor(p.x)); var y := int(floor(p.y))
				if x < 0 or y < 0 or x >= W or y >= H or ter[y * W + x] == 0: ok = true; break
				var v := fl[y * W + x]; if v == Vector2.ZERO: break
				var n2 := p + v.normalized() * 0.4 # encostou na margem: escorrega por ela
				if _t(ter, W, H, n2) > 1: n2 = p + Vector2(signf(v.x) * 0.4, 0) if absf(v.x) > 0.05 and _t(ter, W, H, p + Vector2(signf(v.x) * 0.4, 0)) < 2 else p + Vector2(0, signf(v.y) * 0.4)
				if _t(ter, W, H, n2) > 1: break
				p = n2
			if ok: bom += 1
			else: preso += 1
		print("%s: chegam %d, presas %d, sem corrente %d (%d ms)" % [f.get_file(), bom, preso, parado, t0])
	quit()
func _t(ter: PackedByteArray, W: int, H: int, p: Vector2) -> int: var x := int(floor(p.x)); var y := int(floor(p.y)); return 0 if x < 0 or y < 0 or x >= W or y >= H else ter[y * W + x]

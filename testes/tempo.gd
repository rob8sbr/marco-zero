extends SceneTree
## Quanto chove: roda o tempo sozinho por horas de jogo em cada mês e com seca e cheia. Uso: godot --headless --path . -s testes/tempo.gd
class Falso extends Node:
	class A:
		var clima := 0
		var forca := 1.0
		var chuva := 0.0
	class S:
		func trovoa() -> void: pass
	var amb := A.new(); var som := S.new(); var ultimo := {}; var em_jogo := true; var fundada := true; var vel := 1
func _init() -> void:
	var ruim := 0; var medidas := {}
	for caso in [["janeiro", {"mesn": 0}], ["julho", {"mesn": 6}], ["seca", {"mesn": 0, "sec": 1}], ["cheia", {"mesn": 6, "chv": 1}]]:
		var j := Falso.new(); j.ultimo = caso[1]; var t := Tempo.new(); t.jogo = j; root.add_child(t); t.r.seed = 7; t.falta = 60.0; var ch := 0.0; var n := 0; var antes := 0; var T := 0.0
		while T < 36000.0:
			t._process(0.25); T += 0.25; j.amb.chuva = 1.0 if j.amb.clima == 2 else 0.0
			if j.amb.clima == 2: ch += 0.25; if antes != 2: n += 1
			antes = j.amb.clima
		medidas[caso[0]] = ch / T; print("%s: chove %d%% do tempo, %.1f chuvas por hora" % [caso[0], int(ch / T * 100), n / 10.0]); j.free(); t.free()
	if medidas.seca > 0.0 or medidas.julho >= medidas.janeiro or medidas.janeiro > 0.35 or medidas.janeiro < 0.08 or medidas.cheia <= 0.0: ruim = 1
	print("tempo: ", "FALHOU" if ruim else "certo"); quit(ruim)

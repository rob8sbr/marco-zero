extends SceneTree
## Milhares de painéis sorteados, em janelas de todo tamanho: nenhum pode entrar em vaivém de tamanho (foi o que derrubou a 0.24 no Mac).
## Uso: godot --headless --path . -s testes/paineis.gd -- <semente> <quantos> [mostra]
const P := ["a", "de", "casa", "praça", "trabalhadores", "escolaridade", "São", "12", "contos", "por", "trimestre", "alfabetização", "rio", "povo", "pede", "água,", "mais", "ermida.", "Construir", "fortificação", "e", "sem", "marinha", "colonos", "pau-brasil"]
var r := RandomNumberGenerator.new()
func frase(n: int) -> String: return " ".join(range(n).map(func(_k): return P[r.randi() % P.size()]))
func botao() -> Dictionary:
	var b := {"t": frase(r.randi_range(1, 7)), "d": frase(r.randi_range(1, 22)) if r.randf() < 0.7 else "", "on": r.randi_range(-1, 1), "off": r.randi_range(0, 1), "ds": {"a": "x"}}
	if r.randf() < 0.3: b.c = "%d contos" % r.randi_range(1, 9999)
	return b
func corpo() -> Dictionary:
	var it := []; var bt := []
	for k in r.randi_range(1, 16):
		var z := r.randf()
		if z < 0.45: it.append({"x": ("\u0001%s\u0002 " % frase(2) if r.randf() < 0.5 else "") + frase(r.randi_range(1, 60))})
		elif z < 0.55: it.append({"l": range(r.randi_range(1, 6)).map(func(_k): return [r.randi_range(0, 1), frase(r.randi_range(1, 4))])})
		else: it.append({"b": bt.size()}); bt.append(botao())
	return {"it": it, "bt": bt}
func _ciclo() -> void: # provoca o vaivém de propósito: sem o vigia o jogo congela e cai, com ele o texto só para de crescer
	var com := "vigia" in OS.get_cmdline_user_args(); var ui := Painel.new(); root.add_child(ui); await process_frame
	var x := MarginContainer.new(); ui.raiz.add_child(x); x.size = Vector2(300, 50); var l: Control
	if com: l = Painel.texto(frase(60))
	else: l = RichTextLabel.new(); l.fit_content = true; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.text = frase(60)
	x.custom_minimum_size.x = 300; x.add_child(l); var z := [0]; l.minimum_size_changed.connect(func(): z[0] += 1; x.set_deferred("custom_minimum_size", Vector2(300 if x.custom_minimum_size.x != 300 else 200, 0)); x.reset_size.call_deferred())
	for k in 30: await process_frame
	print("ciclo: terminou com ", z[0], " voltas, vigia agiu ", Painel.vigiou, " vez"); quit()
func _init() -> void: (_ciclo if "ciclo" in OS.get_cmdline_user_args() else _beira if "beira" in OS.get_cmdline_user_args() else _roda).call_deferred()
func _beira() -> void: # o caso mais delicado: o painel quase da altura do conteúdo, com a barra de rolagem aparecendo e sumindo
	var a := OS.get_cmdline_user_args(); var sem := int(a[0]); var n := int(a[1]); var ui := Painel.new(); root.add_child(ui); ui.no_jogo.visible = true; root.size = Vector2i(1512, 982); ui.esc = 1.0; ui.ajusta(); await process_frame; var pior := 0; var fez := 0
	for k in n:
		r.seed = sem * 7919 + k; var d := corpo(); var q := r.randi() % 2; var ro: ScrollContainer = [ui.lado_r, ui.ficha_r][q]; var co: VBoxContainer = [ui.lado_v, ui.ficha_v][q]; ui.lado.visible = q == 0; ui.ficha.visible = q == 1
		ro.custom_minimum_size.y = 3000; Painel.limpa(co); ui.enche(co, d, "lado"); await process_frame; await process_frame; var h := co.get_combined_minimum_size().y
		for s in range(int(h) - 4, int(h) + 90, 3):
			if a.size() > 3: print(sem, " ", k, " ", q, " ", s)
			var t0 := Time.get_ticks_msec(); ro.custom_minimum_size.y = s + r.randf(); ro.get_parent().get_parent().get_parent().reset_size()
			if r.randf() < 0.6: Painel.limpa(co); ui.enche(co, d, "lado")
			await process_frame; await process_frame; fez += 1; pior = maxi(pior, Time.get_ticks_msec() - t0)
	print("beira: %d alturas conferidas, a mais demorada levou %d ms" % [fez, pior]); quit()
func _roda() -> void:
	var a := OS.get_cmdline_user_args(); var sem := int(a[0]) if a.size() else 1; var n := int(a[1]) if a.size() > 1 else 500; var ui := Painel.new(); root.add_child(ui); ui.no_jogo.visible = true; await process_frame; var pior := 0
	for k in range(int(a[3]) if a.size() > 3 else 0, n):
		r.seed = sem * 100003 + k; var t0 := Time.get_ticks_msec(); root.size = Vector2i(r.randi_range(1000, 2200), r.randi_range(620, 1400)); ui.esc = [1.0, 1.0, 1.25, 1.5, 2.0][r.randi() % 5]; ui.ajusta(); var q := r.randi() % 3; var d := corpo()
		if a.size() > 2: print(sem, " ", k, " ", q, " ", root.size, " ", ui.esc)
		if q == 0: ui.aba = "cid"; ui.mostra_lado({"g": "cid", "s": [{"tt": frase(2), "it": d.it, "bt": d.bt}]})
		elif q == 1: ui.aba = ""; ui.lado.visible = false; d.k = "casa"; d.podeHs = r.randi_range(0, 1); d.hs = 0; d.id = 1; ui.mostra_ficha(d)
		else: d.tit = frase(r.randi_range(1, 8)); d.sub = frase(r.randi_range(0, 30)); ui.janela(d)
		for z in 4: await process_frame
		if r.randf() < 0.5: root.size.y += r.randi_range(-60, 60); ui.ajusta(); await process_frame; await process_frame
		if r.randf() < 0.3 and ui.jan.visible: ui.janela({}); await process_frame
		var dt := Time.get_ticks_msec() - t0
		if dt > pior: pior = dt
		if dt > 1500: print("LENTO ", sem, " ", k, " ", q, " ", dt, " ms")
	print("painéis: %d conferidos, o mais demorado levou %d ms" % [n, pior]); quit()

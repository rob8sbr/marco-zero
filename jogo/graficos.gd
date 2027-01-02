class_name Graficos
extends Node
## Qualidade da imagem: níveis prontos, ajuste item por item e busca automática. Só muda o desenho, nunca a partida.
const NIVEIS := ["Mínima", "Baixa", "Média", "Alta", "Máxima"]
const ITENS := [ # chave, nome, opções, o que cada nível pronto usa
	["nitidez", "Nitidez", ["Mínima", "Baixa", "Média", "Alta", "Total"], [0, 1, 2, 3, 4]],
	["sombra", "Sombras", ["Sem", "Perto", "Médias", "Boas", "Longe"], [0, 1, 2, 3, 4]],
	["predio", "Detalhe das construções", ["Mínimo", "Baixo", "Médio", "Alto", "Máximo"], [0, 1, 2, 3, 4]],
	["capim", "Capim", ["Sem", "Pouco", "Médio", "Muito"], [0, 0, 1, 2, 3]],
	["vida", "Gente e bichos", ["Poucos", "Alguns", "Médio", "Muitos", "Cheio"], [0, 1, 2, 3, 4]],
	["efeito", "Bordas e contornos", ["Simples", "Médios", "Bons"], [0, 0, 1, 2, 2]]]
const LIMITES := [["Livre", 0], ["60", 60], ["30", 30]]
var jogo: Node3D; var g := {}; var limite := 0; var lotes := false; var escolhido := false; var procurando := false; var nota := ""; var telas := []; var linha_nota := []

func _init() -> void: pronto(2)
func pronto(n: int) -> void: for q in ITENS: g[q[0]] = q[3][n]
func nivel() -> int: # -1 quando o jogador misturou
	for n in NIVEIS.size(): if ITENS.all(func(q): return g[q[0]] == q[3][n]): return n
	return -1
func nome() -> String: return NIVEIS[nivel()] if nivel() >= 0 else "Personalizada"
func padrao() -> void:
	var p := RenderingServer.get_video_adapter_name(); pronto(2 if p.containsn("apple") or p.containsn("intel") else (1 if p.containsn("llvmpipe") else 3))
func guarda() -> Dictionary: return {"g": g, "limite": limite, "lotes": lotes, "escolhido": escolhido}
func le(o: Dictionary) -> void:
	if o.has("graf") and o.graf is Dictionary:
		var d: Dictionary = o.graf; escolhido = bool(d.get("escolhido", false)); limite = int(d.get("limite", 0)); lotes = bool(d.get("lotes", false))
		if d.get("g") is Dictionary: for q in ITENS: g[q[0]] = clampi(int(d.g.get(q[0], g[q[0]])), 0, q[2].size() - 1)
	elif o.has("qual"): pronto(clampi(int(o.qual) + 1, 0, 4)); escolhido = true # opções das versões até a 0.6
func aplica() -> void:
	var v := get_viewport(); var amb: Ambiente = jogo.amb; var cid: Cidade = jogo.cid; var e := amb.env; var px := maxf(1.0, float(get_window().size.x * get_window().size.y)); var mac := OS.get_name() == "macOS"
	v.scaling_3d_scale = clampf(sqrt([0.7e6, 1.2e6, 2.1e6, 3.8e6, 9.0e6][g.nitidez] / px), 0.34, 1.0); v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR if v.scaling_3d_scale > 0.99 else (Viewport.SCALING_3D_MODE_METALFX_SPATIAL if mac else Viewport.SCALING_3D_MODE_FSR)
	v.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][g.efeito]; v.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if g.efeito < 2 else Viewport.SCREEN_SPACE_AA_DISABLED; e.ssao_enabled = g.efeito > 1; e.ssao_radius = 2.2; e.ssao_intensity = 2.6; e.ssao_power = 1.4; e.glow_enabled = g.efeito > 0 or g.nitidez > 0; e.ssil_enabled = false; e.ssr_enabled = false; e.sdfgi_enabled = false; e.volumetric_fog_enabled = false
	var s: int = g.sombra; amb.sol.shadow_enabled = s > 0; RenderingServer.directional_shadow_atlas_set_size([1024, 1024, 2048, 2048, 4096][s], true); RenderingServer.directional_soft_shadow_filter_set_quality([0, 1, 2, 2, 3][s]); jogo.base_sombra = [90.0, 90.0, 130.0, 190.0, 260.0][s]
	cid.raio_longe = [120.0, 180.0, 260.0, 340.0, 440.0][g.predio]; cid.raio_perto = [22.0, 40.0, 62.0, 80.0, 105.0][g.predio]; cid.raio_capim = [0.0, 26.0, 36.0, 48.0][g.capim]; cid.refaz_faixas()
	jogo.vida.nivel = g.vida; jogo.bichos.nivel = g.vida; jogo.fundo.nivel = g.predio; jogo.nevoa.nivel(g.predio); jogo.pedras.nivel = g.vida; jogo.mapa.agua.set_shader_parameter("fios", [2, 4, 6, 8, 8][g.predio]); var gotas: int = [800, 1500, 3000, 5000, 8000][g.predio]
	if amb.gotas.amount != gotas: amb.gotas.amount = gotas
	cid.liga_lotes(lotes); Engine.max_fps = limite; _marca()
func escolhe(n: int) -> void: pronto(n); _mudou()
func _mudou() -> void: escolhido = true; procurando = false; nota = ""; aplica(); jogo.grava_opcoes()

# ---------------------------------------------------------------- tela, igual no menu de abertura e dentro da partida
func controles(v: VBoxContainer) -> void:
	var t := {"n": [], "i": {}, "l": [], "o": []}; telas.append(t); var f := Painel.linha(6); v.add_child(f)
	for n in NIVEIS.size(): var b := Painel.bot(NIVEIS[n], escolhe.bind(n)); b.toggle_mode = true; f.add_child(b); t.n.append(b)
	for q in ITENS:
		var l := Painel.linha(8); v.add_child(l); var r := Painel.rot(q[1], 15, Painel.MEIO); r.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_child(r); var m := Painel.bot("−", _passo.bind(q[0], -1)); l.add_child(m); var x := Painel.rot("", 15); x.custom_minimum_size.x = 76; x.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.add_child(x); var M := Painel.bot("+", _passo.bind(q[0], 1)); l.add_child(M); t.i[q[0]] = [m, x, M]
		for b in [m, M]: b.custom_minimum_size.x = 36
	var u := Painel.linha(6); v.add_child(u); var ru := Painel.rot("Limite de quadros", 15, Painel.MEIO); ru.size_flags_horizontal = Control.SIZE_EXPAND_FILL; u.add_child(ru)
	for q in LIMITES: var b := Painel.bot(q[0], _limite.bind(q[1])); b.toggle_mode = true; u.add_child(b); t.l.append(b)
	var lo := Painel.linha(6); v.add_child(lo); var rl := Painel.rot("Lotes completos (prévia)", 15, Painel.MEIO); rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; lo.add_child(rl)
	for q in [["Sem", false], ["Com", true]]: var b := Painel.bot(q[0], _lotes.bind(q[1])); b.toggle_mode = true; lo.add_child(b); t.o.append(b)
	var no := Painel.texto("", 13); no.custom_minimum_size.y = 36; v.add_child(no); linha_nota.append(no); _marca()
func _passo(k: String, d: int) -> void: for q in ITENS: if q[0] == k: g[k] = clampi(g[k] + d, 0, q[2].size() - 1); _mudou()
func _limite(x: int) -> void: limite = x; Engine.max_fps = x; _marca(); jogo.grava_opcoes()
func _lotes(x: bool) -> void:
	lotes = x; jogo.cid.liga_lotes(x); _marca(); jogo.grava_opcoes()
func _marca() -> void:
	telas = telas.filter(func(t): return is_instance_valid(t.n[0])); linha_nota = linha_nota.filter(func(x): return is_instance_valid(x)); var n := nivel()
	for t in telas:
		for i in t.n.size(): Painel.aperta(t.n[i], i == n)
		for q in ITENS: var c: Array = t.i[q[0]]; c[1].text = q[2][g[q[0]]]; c[0].disabled = g[q[0]] == 0; c[2].disabled = g[q[0]] == q[2].size() - 1
		for i in t.o.size(): Painel.aperta(t.o[i], lotes == (i == 1))
		for i in t.l.size(): Painel.aperta(t.l[i], LIMITES[i][1] == limite)
	var x := nota if nota != "" else ("Mais leve: Mínima. O que mais pesa é a nitidez, depois as sombras e o detalhe das construções." if n >= 0 else "Ajuste seu. Toque em um dos níveis prontos para voltar.")
	for l in linha_nota: l.text = x

# ---------------------------------------------------------------- busca automática: desce até correr bem; se sobrar folga, sobe
func acha(sobe := true) -> void:
	if procurando or not jogo.em_jogo: return
	procurando = true; nota = "Medindo este computador. Leva até meio minuto."; if nivel() < 0: pronto(2)
	_marca(); var vs := DisplayServer.window_get_vsync_mode(); var lim := limite; var teto := 4; var subiu := false; var fim := false
	for volta in 8:
		aplica(); Engine.max_fps = 0; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var f := await _mede()
		if not procurando or f <= 0.0: break
		var n := nivel()
		if f < 45.0 and n > 0:
			teto = n - 1; pronto(n - 1)
			if subiu: fim = true; break
		elif f > 100.0 and sobe and n < teto: subiu = true; pronto(n + 1)
		else: fim = true; break
	DisplayServer.window_set_vsync_mode(vs); limite = lim
	if procurando:
		procurando = false; escolhido = escolhido or fim or sobe; nota = "Pronto: qualidade %s." % nome(); jogo.grava_opcoes(); if not sobe: jogo.ui.diz("Qualidade %s, para o jogo correr bem aqui. Para mudar: Menu, Gráficos." % nome(), 7.0)
	aplica()
func _mede() -> float: # espera a cidade aparecer e mede 1,5 segundo
	var t0 := Time.get_ticks_msec(); await get_tree().create_timer(0.6).timeout
	while jogo.cid.trabalhando() and Time.get_ticks_msec() - t0 < 9000 and procurando and jogo.em_jogo: await get_tree().process_frame
	if not jogo.em_jogo: procurando = false; return 0.0
	var n := 0; var a := Time.get_ticks_usec()
	while Time.get_ticks_usec() - a < 1_500_000: await get_tree().process_frame; n += 1
	return n * 1e6 / (Time.get_ticks_usec() - a)

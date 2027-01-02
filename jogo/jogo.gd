extends Node3D
## Marco Zero: a partida. Junta as regras (programa ao lado), o mundo e o painel.
const Atu := preload("res://jogo/atualiza.gd")
const VERSAO := "0.25"
var regras := Regras.new(); var mapa := Mapa.new(); var cid := Cidade.new(); var amb: Ambiente; var cam: CameraLivre; var ui := Painel.new()
var tempo_faz := Tempo.new(); var nevoa := Nevoa.new(); var graf := Graficos.new(); var fundo := Fundo.new(); var pedras := Pedras.new(); var coloca := Colocar.new(); var suja_prev := false; var lente_v := ""; var t_lente := 0; var pinado := -1; var som := Som.new(); var galeria := Galeria.new(); var obrando := ""; var bichos := Bichos.new(); var vel := 0; var vel_antes := 1; var tempo := 0.0; var espera_passo := false; var sem := 2500.0; var fundada := false; var nome := ""; var ferr := "ver"; var tem_linha := false; var zsub := ""; var ancora := -1; var ini_arr := -1; var ponto := -1; var risca_n := 0; var risca_ult := []; var risca_espera := false; var pini := Vector2.ZERO; var arrasta := false; var esc_i := -1; var em_jogo := false; var passa := false; var salva_como := ""; var depois := Callable(); var ultimo_auto := 0; var estilos := {}; var menu: Control; var carga_t := ""; var escolha := {}; var medindo := false; var over := ""; var rel: Label; var regua: HSlider; var teste := false; var ultimo := {}; var suja_capa := false; var pan := Vector2.ZERO; var pan_on := false; var dir_salvos := "user://salvos"; var vida := Vida.new(); var vivo := true; var base_sombra := 130.0

func _ready() -> void:
	get_tree().auto_accept_quit = false; DirAccess.make_dir_recursive_absolute(dir_salvos); amb = Ambiente.new(); amb.simples = true; add_child(amb); amb.env.fog_density = 0.0002; cam = CameraLivre.new(); cam.no_mapa = true; add_child(cam); cam.far = 5200.0; cam.near = 0.2; cam.current = true; cam.livre = false; add_child(mapa); add_child(cid); cid.mapa = mapa; vida.cid = cid; add_child(vida); bichos.cid = cid; add_child(bichos); fundo.cid = cid; pedras.cid = cid; add_child(pedras); add_child(fundo); coloca.jogo = self; add_child(coloca); add_child(ui); add_child(regras); sol()
	galeria.jogo = self; add_child(galeria); som.jogo = self; cid.bandos.luta.som = func(n: String, p: Vector3, db: float) -> void: if p.distance_to(cam._a) < (640.0 if n == "canhao" else 320.0): som.solta(n, p, db)
	ui.cor_mini = _cor_mini; ui.vista_mini = _vista_mini; ui.mapa_zona = _ve_zona; ui.tocou.connect(_tocou); ui.pediu.connect(_pediu); cam.clicou.connect(_clicou); cam.cancelou.connect(cancela); regras.chegou.connect(_chegou); graf.jogo = self; add_child(graf); graf.padrao(); le_opcoes(); add_child(som); tempo_faz.jogo = self; add_child(tempo_faz); nevoa.jogo = self; add_child(nevoa); monta_vista(); _mudo(som.mudo); graf.aplica(); get_window().size_changed.connect(graf.aplica)
	get_viewport().disable_3d = true; tela_menu()
	if not regras.abre(): ui.pergunta("O jogo não encontrou as regras", regras.erro, [["Sair", func(): get_tree().quit()]])
	var a := OS.get_cmdline_user_args(); if a.size() and a[0] == "jogo": teste = true; roteiro(a.slice(1))
	elif ver_abre: abertura()
	get_window().files_dropped.connect(_solto); var av := str(get_tree().root.get_meta("aviso", "")); if av != "": ui.pergunta("Atualização", av, [["Entendi", func(): pass]])
func atualizar() -> void:
	var d := FileDialog.new(); d.file_mode = FileDialog.FILE_MODE_OPEN_FILE; d.access = FileDialog.ACCESS_FILESYSTEM; d.use_native_dialog = true; d.title = "Escolha o arquivo da atualização"; d.filters = PackedStringArray(["*.mzu ; Atualização do Marco Zero"]); d.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	d.file_selected.connect(func(a: String) -> void: d.queue_free(); _atualiza(a)); d.canceled.connect(d.queue_free); add_child(d); d.popup_centered(Vector2i(900, 560))
func _atualiza(a: String) -> void: # também serve para o arquivo arrastado para a janela
	var e := Atu.aplica(a); if e != "": ui.pergunta("A atualização não foi feita", e, [["Entendi", func(): pass]]); return
	ui.pergunta("Atualização pronta", "A versão %s foi guardada. O jogo precisa reabrir para usá-la. Suas cidades continuam onde estão." % Atu.info().versao, [["Reabrir agora", func(): OS.set_restart_on_exit(true, []); get_tree().quit()], ["Depois", func(): pass]])
func _solto(l: PackedStringArray) -> void:
	for a in l: if a.to_lower().ends_with(".mzu"): _atualiza(a); return
var ver_abre := true # animação de abertura ao iniciar
func abertura() -> void: if Abertura.existe(): som.do_inicio(); add_child(Abertura.new())

func sol() -> void: # sombra leve e aproximada, por decisão do João
	var s := amb.sol; s.light_specular = 0.3; s.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; s.directional_shadow_split_1 = 0.28; s.shadow_blur = 2.2; s.light_angular_distance = 0.0; s.directional_shadow_blend_splits = false; s.shadow_normal_bias = 2.0; s.shadow_bias = 0.12

# ---------------------------------------------------------------- respostas das regras
func manda(m: Dictionary) -> void: regras.manda(m)
func _chegou(m: Dictionary) -> void:
	match m.t:
		"pronto": manda({"c": "estilos"}); Atu.chegou()
		"estilos": estilos = m
		"galeria": galeria.chegou(m)
		"mundo": _mundo(m)
		"estado": _estado(m)
		"painel": ui.mostra_lado(m)
		"bandeja":
			if m.f != ferr: zona_f = m.f == "zona"
			if m.f != ferr or m.sub != zsub: coloca.giro = 0; coloca.fim = -1; coloca.sujo = true
			ferr = m.f; tem_linha = m.linha > 0; zsub = m.sub; cam.ferramenta = ferr != "ver" and ferr != "expl"; ancora = -1; ini_arr = -1; m.dica = "" if ferr == "ver" and fundada else m.dica; ui.bandeja(m); _previa([]); coloca.faixa.visible = false; coloca.seta.visible = false; ui.etiqueta(""); if ferr != "obra" or zsub == "": coloca.casa.visible = false
			_lente_a(str(m.get("lt", ""))); _zonas()
		"risca":
			risca_espera = false
			if int(m.n) != risca_n or not cam.ferramenta: return
			coloca.previa(m); _previa([] if m.has("p") else m.ok, Color("#ff5a3c") if m.e or ferr == "dest" else (Mapa.COR_Z.get(int(zsub), Color("#7ec4ff")) if ferr == "zona" and zsub.is_valid_int() else Color("#ffd873")))
		"ficha":
			esc_i = int(m.i); if m.it.is_empty(): esc_i = -1
			ui.mostra_ficha(m); _marca()
		"confirma": obrando = ""; ui.pergunta("Destruir?", m.m, [["Destruir", func(): ui.fecha_janela(); obrando = "destroi"; manda({"c": "solta", "a": m.a, "b": m.b, "sim": 1})], ["Cancelar", func(): ui.fecha_janela(); _previa([])]])
		"praca": ui.ficha.visible = false; ui.recado.visible = false; ui.epoca(m.nome, m.ep); som.epoca(int(m.n))
		"aviso": ui.diz(m.m); som.toca("aviso")
		"erro": ui.diz(m.m, 7.0); obrando = ""; som.toca("erro"); risca_espera = false; espera_passo = false; if teste: print("erro: ", m.m)
		"onde": coloca.chegou(m)
		"lente": _lente(m)
		"vai": vai(int(m.i))
		"salvo": _salvo(m.s)

func _mundo(m: Dictionary) -> void:
	em_jogo = false; fundada = false; ultimo = {}; esc_i = -1; cid.limpa(); vida.limpa(); bichos.limpa(); fundo.limpa(); mapa.cria(m); nevoa.cria(); pedras.cria(); mapa.valido = PackedByteArray(); mapa.lente_m = PackedByteArray(); pinado = -1; coloca.limpa(); lente_v = ""; ui.legenda({"l": []}); ui.lente.select(0 if ui.lente.item_count else -1); ui.fecha_janela(); ui.fecha_aba(); ui.ficha.visible = false
func _estado(m: Dictionary) -> void:
	espera_passo = false; ultimo = m; som.clima = int(m.get("cl", 0)); if som.alvo_m == "" or not em_jogo or som.nivel > int(m.get("pn", 1)): som.nivel = int(m.get("pn", 1))
	if obrando != "": som.toca(obrando); obrando = ""
	sem = m.sem; nome = m.nome; if m.has("zone"): mapa.zona = Marshalls.base64_to_raw(m.zone); suja_capa = true
	var tr := Time.get_ticks_usec(); cid.recebe(m); vida.recebe(m); bichos.ano = int(m.ano); bichos.pesq = vida.bichos_pesca; pior_rec = maxf(pior_rec, (Time.get_ticks_usec() - tr) / 1000.0)
	if m.has("sab") or m.has("B") or m.has("fora") or m.has("vias"): pedras.sujo = true
	if m.has("sab"): mapa.sab = cid.sab; suja_capa = true; nevoa.sujo = true
	if m.has("vias") or m.has("B"): _marca(); coloca.sujo = true
	if m.has("obv"): _obras_via(m.obv)
	if lente_v not in ["", "zona"] and Time.get_ticks_msec() - t_lente > 4000: t_lente = Time.get_ticks_msec(); manda({"c": "lente", "v": lente_v})
	ui.estado(m); var nova: bool = m.fund and not fundada; fundada = bool(m.fund)
	if not em_jogo: _entra(m)
	elif nova: ui.no_jogo.visible = true; vai(int(m.cen), 95.0); velocidade(1); manda({"c": "pega", "f": "ver"}); ui.ficha.visible = false; ui.diz("%s nasceu. Marque zonas de moradia e de lavoura perto das ruas para receber gente." % nome, 9.0)
	for l in m.get("log", []): if not m.has("tudo") and fundada: ui.diz(l.txt if l.has("txt") else str(l), 5.0); if not m.has("jan"): som.toca({"bom": "bom", "marco": "bom", "mau": "ruim"}.get(l.get("k", ""), "aviso"), -5.0); break
	if m.has("jan"):
		if not ui.jan.visible: som.toca("grave" if som.clima == 2 else "janela")
		if m.jan.has("i") and not ui.jan.visible: vai(int(m.jan.i)) # mostra quem está chegando
		_pausa_por_janela(); ui.janela(m.jan)
	elif ui.ult_jan != "própria" and ui.jan.visible:
		ui.janela({}); if vel == 0 and vel_antes and fundada: velocidade(vel_antes)
	if m.over != "" and over == "": over = m.over; velocidade(0); ui.pergunta("Fim de %s" % nome, m.over, [["Menu", func(): over = ""; tela_menu()]])
	if ui.aba != "" and Time.get_ticks_msec() - t_lado > 1500: t_lado = Time.get_ticks_msec(); manda({"c": "painel", "g": ui.aba})
	if fundada and int(m.ano) - ultimo_auto >= 5: ultimo_auto = int(m.ano); salva_como = "Automático"; manda({"c": "salvar"})
var t_lado := 0; var pior_rec := 0.0
func _pausa_por_janela() -> void: if vel: vel_antes = vel; velocidade(0, false)

func _entra(m: Dictionary) -> void:
	if not graf.escolhido and cid.pred.size() > 150 and not teste: graf.acha.call_deferred(false) # primeira cidade de verdade neste computador
	em_jogo = true; over = ""; ultimo_auto = int(m.ano); fundada = bool(m.fund); amb.aplica(); cam.livre = true; vai(int(m.cen) if m.fund else int(m.get("onde", m.cen)), 95.0 if m.fund else 150.0, true); ui.no_jogo.visible = true; velocidade(0); manda({"c": "pega", "f": "ver"}); cid.olho = cam.alvo
	for k in 3: await get_tree().process_frame
	var t0 := Time.get_ticks_msec(); while cid.trabalhando() and Time.get_ticks_msec() - t0 < 25000: await get_tree().process_frame
	get_viewport().disable_3d = false; await get_tree().process_frame; fecha_menu()
	if m.fund: vel_antes = 1; ui.diz("%s, %d. Escolha a velocidade no alto da tela para o tempo andar." % [nome, m.ano], 6.0)
	else: ui.diz("Mova o mouse para levar o marco zero. No verde ele pode ser fincado: clique para ver o lugar.", 12.0)

func vai(i: int, d := 0.0, ja := false) -> void:
	if i < 0: return
	cam.alvo = Mapa.meio(i) + Vector3(0, 1.5, 0); if d > 0: cam.dist = d; cam.inclina = 0.55; cam.fov = 45.0
	if ja: cam._a = cam.alvo; cam._d = cam.dist; cam._i = cam.inclina; cam._g = cam.giro

# ---------------------------------------------------------------- tempo
func velocidade(v: int, guarda := true) -> void:
	vel = v; if guarda: vel_antes = v
	ui.velocidade(v)
func _process(dt: float) -> void:
	if not em_jogo: return
	cid.olho = cam.global_position.lerp(cam.alvo, 0.35)
	if vel and fundada and not espera_passo and not medindo:
		tempo += dt * 1000.0 * vel
		if tempo >= sem: var n := mini(int(tempo / sem), 4); tempo = minf(tempo - n * sem, sem); espera_passo = true; manda({"c": "passo", "n": n})
	amb.sol.directional_shadow_max_distance = clampf(cam._d * 2.4, base_sombra, 900.0)
	if suja_capa: suja_capa = false; suja_prev = false; mapa.pinta()
	if suja_prev: suja_prev = false; mapa.so_previa()
	if passa: amb.hora = fmod(amb.hora + dt * 0.05, 24.0); amb.aplica(); regua.set_value_no_signal(amb.hora); hora_txt()
	var lg := snappedf(clampf(75.0 / maxf(cam._d, 1.0), 0.07, 1.0), 0.02) # de longe a chuva não pode esconder a cidade
	if amb.chuva > 0.0 and lg != amb.longe: amb.longe = lg; amb.aplica()
	vida.hora = amb.hora; vida.chuva = amb.clima == 2; bichos.hora = amb.hora; bichos.chuva = vida.chuva
	_risca(); if ui.fps and Engine.get_process_frames() % 20 == 0: ui.fps.text = "%d quadros por segundo" % Engine.get_frames_per_second()

# ---------------------------------------------------------------- mapa: toque, arrasto e prévia
func quadra(p: Vector2) -> int: var o := cam.project_ray_origin(p); var d := cam.project_ray_normal(p); var h := mapa.raio(o, d); return Mapa.quadra(h) if h != Vector3.INF else -1
func _clicou(p: Vector2) -> void:
	if not em_jogo or ferr not in ["ver", "expl"]: return
	var i := cid.acha(cam.project_ray_origin(p), cam.project_ray_normal(p)); if i < 0: i = quadra(p)
	if i < 0: return
	if not fundada: i = quadra(p); if i < 0: return
	if not fundada: esc_i = i; pinado = i; coloca.ult_f = -1; coloca.funda(i); manda({"c": "avalia", "i": i})
	else: manda({"c": "clica", "i": i})
func _unhandled_input(e: InputEvent) -> void:
	if em_jogo and not fundada and pinado < 0 and e is InputEventMouseMotion and e.button_mask == 0: ponto = quadra(e.position); coloca.funda(ponto)
	if not em_jogo or not cam.ferramenta: return
	if e is InputEventMouseMotion:
		if pan_on: cam.arrasta(-e.relative.x, -e.relative.y); return
		if ini_arr >= 0 and e.position.distance_to(pini) > 8.0: arrasta = true
		ponto = gruda(e.position); ui.etiqueta_em(e.position)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var i := gruda(e.position); ponto = i
		if e.pressed: ui.encolhe(zsub != ""); pini = e.position; arrasta = false; ini_arr = i; return
		if ini_arr < 0 or i < 0: ini_arr = -1; return
		var a := ini_arr; ini_arr = -1
		if not tem_linha:
			if not arrasta: _solta(i, i); _previa([])
		elif ferr == "via" and not arrasta:
			if ancora < 0: ancora = i; ui.pista("Agora clique onde a via termina. Botão direito cancela.")
			elif i != ancora: # a ponta deste trecho começa o próximo, até encontrar uma rua ou o botão direito
				var bom: bool = not coloca.ult_prev.is_empty() and coloca.ult_prev.e == 0 and coloca.fim >= 0; var f := coloca.fim; var fecha: bool = cid.via_nos.has(f) and cid.via_nos[f].t > 2
				_solta(ancora, i); _previa([])
				if bom: ancora = -1 if fecha else f; ui.pista("" if fecha else "Continue clicando para seguir a via. Botão direito termina.")
		else: _solta(a, i); _previa([])
func _obras_via(l: Array) -> void:
	var antes := coloca.n_fila; coloca.obras(l)
	if antes >= 0 and coloca.n_fila > antes and (ferr == "via" or ferr == "obra"): var se := 0.0; for v in l: se += float(v.s); var ms := maxi(1, int(ceil(se / 4.0))); ui.diz("%s em obra, pronta em cerca de %d %s.%s" % [{"pal": "Paliçada", "muro": "Muralha"}.get(l[-1].t, "Via"), ms, "mês" if ms == 1 else "meses", "" if vel else " O tempo está parado: aperte a barra de espaço para a obra andar."], 6.0)
func _cor_mini(i: int) -> Color:
	if i >= cid.sab.size() or not cid.sab[i]: return Color("#e2d6b6")
	if vida.ponto_card.has(i): return Color.WHITE # cardume
	if cid.via_nos.has(i): return Color("#f7ead0") if cid.via_nos[i].t > 2 else Color("#c9b48a")
	if cid.ocupa.has(i): var k: String = cid.pred[cid.ocupa[i]].k; return Color("#a88f35") if k == "roca" else (Color("#d23f22") if k in ["casa", "venda", "oficina"] else Color("#1d3f86"))
	if i < cid.mata.size() and cid.mata[i]: return Color("#4f7a3c")
	return [Color("#2f86ad"), Color("#4fa3c4"), Color("#a9b86a"), Color("#a09358"), Color("#7c7260")][Mapa.ter[i]]
func _vista_mini() -> Array: # o pedaço de chão que a câmera enxerga
	var t := get_viewport().get_visible_rect().size; var o := []; var n := Vector2(Mapa.W, Mapa.H) * Mapa.L
	for q in [Vector2(0, 0.22), Vector2(1, 0.22), Vector2(1, 1), Vector2(0, 1)]:
		var a := cam.project_ray_origin(q * t); var d := cam.project_ray_normal(q * t); var k := minf(a.y / -d.y, 1400.0) if d.y < -0.02 else 1400.0; var p := a + d * k; o.append(Vector2(p.x, p.z) / n)
	return o
func _lente(m: Dictionary) -> void:
	if str(m.get("v", "")) != (lente_v if lente_v != "" else lente_a): return
	mapa.lente_m = Marshalls.base64_to_raw(m.m) if m.l.size() else PackedByteArray(); mapa.lente_c = m.l.map(func(q): return Color(q[0])); coloca.marcas(mapa.lente_m, m.l.map(func(q): return q[0])); suja_capa = true; if ui.has_method("legenda"): ui.legenda(m)
var ver_zona := false; var zona_f := false # zonas à vista: ligadas pelo jogador, ou enquanto a ferramenta Zonas está em uso
func _ve_zona() -> bool: return ver_zona or zona_f
func lente_chao() -> bool: var q := lente_v if lente_v != "" else lente_a; return q == "poco" or q.begins_with("terra")
var lente_a := "" # lente que liga sozinha com poço, lavoura e sede de fazenda
func _lente_a(q: String) -> void:
	if q == lente_a: return
	lente_a = q; if lente_v != "": return # a que o jogador escolheu manda
	if q == "": mapa.lente_m = PackedByteArray(); ui.legenda({"l": []})
	else: manda({"c": "lente", "v": q})
func _zonas() -> void: var v := ver_zona or zona_f; cid.copas(not lente_chao()); mapa.mostra_zona = v; mapa.mostra_vale = (v or ferr != "zona") and lente_a == ""; mapa.lente_so = lente_a != ""; suja_capa = true; ui.zonas(v and lente_v == "" and lente_a == "")
func troca_zonas() -> void:
	var v := not (ver_zona or zona_f); ver_zona = v; zona_f = v and ferr == "zona"; if v and lente_v != "": lente_v = ""; mapa.lente_m = PackedByteArray(); coloca.marcas(mapa.lente_m, []); ui.lente.select(0)
	_zonas(); grava_opcoes(); ui.diz("Zonas à vista." if v else "Zonas escondidas.", 2.0)
func _solta(a: int, b: int) -> void:
	obrando = {"via": "rua", "zona": "planta", "obra": "constroi", "dest": "destroi"}.get(ferr, ""); var o := {"c": "solta", "a": a, "b": b, "gi": coloca.giro}; if coloca.giro: o.ga = coloca.ga
	manda(o)
func gruda(p: Vector2) -> int: # a ponta da via se prende à rua que estiver a menos de 9 m
	var o := cam.project_ray_origin(p); var h := mapa.raio(o, cam.project_ray_normal(p)); if h == Vector3.INF: return -1
	var i := Mapa.quadra(h); if ferr != "via" or i < 0: return i
	var me := 9.0; var r := i
	for y in range(-1, 2): for x in range(-1, 2):
		var j := i + y * Mapa.W + x; if not cid.via_nos.has(j) or cid.via_nos[j].t < 3: continue
		var d: float = cid.via_nos[j].p.distance_to(Vector2(h.x, h.z)); if d < me: me = d; r = j
	return r
func _risca() -> void: # pede a prévia do que está sob o cursor, uma de cada vez
	if not cam.ferramenta or ponto < 0 or risca_espera: return
	var a := ini_arr if ini_arr >= 0 and arrasta and tem_linha else (ancora if ancora >= 0 else ponto); var q := [a, ponto, zsub, ferr]
	if q == risca_ult: return
	risca_ult = q; if ferr == "obra" and zsub == "": return
	risca_n += 1; risca_espera = true; manda({"c": "risca", "a": a, "b": ponto, "n": risca_n})
func _previa(l: Array, c := Color.WHITE) -> void:
	mapa.previa = {}; for i in l: mapa.previa[int(i)] = 1
	mapa.previa_cor = c; suja_prev = true; if l.is_empty(): risca_ult = []
func _marca() -> void: # quadras do que foi escolhido
	if not fundada: return
	coloca.escolhido(cid.pred.get(cid.ocupa.get(esc_i, -1), {}) if esc_i >= 0 and ui.ficha.visible else {})
	if ferr not in ["ver", "expl"]: return
	mapa.previa = {}; if esc_i >= 0 and ui.ficha.visible: var b: Dictionary = cid.pred.get(cid.ocupa.get(esc_i, -1), {}); mapa.previa_cor = Color("#ffc85a"); for j in b.get("c", [esc_i]): mapa.previa[int(j)] = 1
	suja_capa = true
func cancela() -> void:
	if em_jogo and not fundada: pinado = -1; ui.ficha.visible = false; return
	if not em_jogo or not fundada: return
	if ancora >= 0: ancora = -1; _previa([]); return
	if ferr != "ver": manda({"c": "pega", "f": "ver"})
	ui.ficha.visible = false; esc_i = -1; _marca()

func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo: return
	match e.keycode:
		KEY_F11: get_window().mode = Window.MODE_WINDOWED if get_window().mode != Window.MODE_WINDOWED else Window.MODE_FULLSCREEN
		KEY_ESCAPE:
			if em_jogo and (ferr != "ver" or ui.ficha.visible): cancela()
			elif em_jogo: menu_jogo()
		KEY_SPACE: if em_jogo and fundada and not ui.jan.visible: velocidade(0 if vel else maxi(1, vel_ant))
		KEY_M: if not get_viewport().gui_get_focus_owner() is LineEdit: _mudo(not som.mudo); grava_opcoes()
		KEY_R: if em_jogo and fundada and not ui.jan.visible: coloca.gira()
		KEY_Z: if em_jogo and fundada and not get_viewport().gui_get_focus_owner() is LineEdit: troca_zonas()
		KEY_H: if em_jogo: ui.no_jogo.visible = not ui.no_jogo.visible; cid.selos.visible = ui.no_jogo.visible
		KEY_1, KEY_2, KEY_3: if em_jogo and fundada and not ui.jan.visible: velocidade([1, 3, 8][e.keycode - KEY_1])
var vel_ant := 1

# ---------------------------------------------------------------- toques no painel
func _tocou(onde: String, ds: Dictionary) -> void:
	match onde:
		"lado": manda({"c": "lado", "ds": ds}); if ui.aba in ["orc", "com"]: som.toca("moeda")
		"bandeja": ui.curta = ds.has("s") or ds.has("n2"); manda({"c": "bandeja", "ds": ds})
		"ficha": manda({"c": "toca", "i": esc_i, "ds": ds})
		"janela": ui.ult_jan = ""; manda({"c": "escolhe", "ds": ds})
func _pediu(o: String, v: Variant) -> void:
	match o:
		"vel": if fundada: vel_ant = vel if vel else vel_ant; velocidade(v)
		"ferr":
			if fundada: ui.curta = false; manda({"c": "pega", "f": v})
			else: ui.diz("Primeiro, escolha onde fincar o marco zero.")
		"aba": som.toca("abre"); manda({"c": "painel", "g": v})
		"armazem": manda({"c": "mostra", "v": "armazem"})
		"historico": manda({"c": "historico", "id": v})
		"fecha_ficha": ui.ficha.visible = false; esc_i = -1; _marca()
		"fecha_janela": manda({"c": "fecha"})
		"mudo": _mudo(not som.mudo); grava_opcoes()
		"girae": cam.giro -= PI / 4
		"girad": cam.giro += PI / 4
		"mais": cam.dist = maxf(12.0, cam.dist * 0.7)
		"menos": cam.dist = minf(1500.0, cam.dist * 1.4)
		"vai_mapa": var q: Vector2 = v * Vector2(Mapa.W, Mapa.H) * Mapa.L; cam.alvo = Vector3(q.x, maxf(Mapa.altura(q.x, q.y), 0.0) + 1.5, q.y)
		"lente":
			lente_v = v; mapa.lente_m = PackedByteArray(); coloca.marcas(mapa.lente_m, []); _zonas()
			if v == "":
				ui.legenda({"l": []}); _zonas()
				if lente_a != "": manda({"c": "lente", "v": lente_a})
			else: manda({"c": "lente", "v": v})
		"praca":
			if not fundada: return
			ui.vista.visible = false; vai(cid.centro); manda({"c": "praca"})
		"zonas": troca_zonas()
		"vista": ui.graf.visible = false; ui.vista.visible = not ui.vista.visible; ui.ficha.visible = false
		"menu": menu_jogo()

func menu_jogo() -> void:
	var v := vel; velocidade(0); var volta := func(): ui.fecha_janela(); velocidade(v)
	ui.pergunta("Menu", "%s, %s." % [nome, ui.data.text], [["Continuar", volta], ["Salvar", func(): ui.fecha_janela(); velocidade(v); salva(nome)], ["Como jogar", func(): ui.fecha_janela(); ajuda()], ["Som", func(): ui.fecha_janela(); velocidade(v); ui.graf.visible = false; ui.vista.visible = true], ["Gráficos", func(): ui.fecha_janela(); velocidade(v); ui.vista.visible = false; ui.graf.visible = true], ["Livro da cidade", func(): ui.fecha_janela(); velocidade(v); manda({"c": "mostra", "v": "livro"})], ["Tela inicial", func(): ui.fecha_janela(); guarda_e(tela_menu)], ["Sair do jogo", func(): ui.fecha_janela(); guarda_e(func(): get_tree().quit())]])
func salva(n: String) -> void: salva_como = n; depois = _salvou; manda({"c": "salvar"})
func _salvou() -> void: ui.diz("Partida salva.")
func guarda_e(f: Callable) -> void:
	if fundada and em_jogo: salva_como = "Automático"; depois = f; manda({"c": "salvar"})
	else: f.call()
func _notification(w: int) -> void: if w == NOTIFICATION_WM_CLOSE_REQUEST and vivo: vivo = false; get_tree().create_timer(4.0).timeout.connect(func(): get_tree().quit()); guarda_e(func(): get_tree().quit())
func _salvo(s: String) -> void:
	var alvo := dir_salvos.path_join(salva_como.validate_filename() + ".json"); var f := FileAccess.open(alvo + ".novo", FileAccess.WRITE) # grava ao lado e só então troca: queda no meio não estraga a partida
	if f: f.store_string(JSON.stringify({"nome": nome, "ano": ultimo.get("ano", 0), "pop": ultimo.get("pop", 0), "q": Time.get_datetime_string_from_system(), "s": s})); var bom := f.get_error() == OK; f.close(); if bom: DirAccess.rename_absolute(alvo + ".novo", alvo)
	else: ui.diz("Não consegui salvar a partida.")
	if depois.is_valid(): var d := depois; depois = Callable(); d.call()

# ---------------------------------------------------------------- tela inicial
func salvos() -> Array:
	var o := []; for a in DirAccess.get_files_at(dir_salvos): if a.ends_with(".json"): var m: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir_salvos.path_join(a))); if m is Dictionary and m.has("s"): m["arq"] = a; o.append(m)
	o.sort_custom(func(a, b): return a.q > b.q); return o
func fecha_menu() -> void: if menu: menu.queue_free(); menu = null
var fundos := []; var fundo_i := 0
func _fundo() -> void: # vistas do próprio jogo, uma por época, que se alternam devagar
	menu = Control.new(); menu.set_anchors_preset(Control.PRESET_FULL_RECT); menu.clip_contents = true; ui.raiz.add_child(menu); ui.raiz.move_child(menu, 1); var b := ColorRect.new(); b.color = Color("#0f2148"); b.set_anchors_preset(Control.PRESET_FULL_RECT); menu.add_child(b)
	if fundos.is_empty(): for k in 3: fundos.append(load("res://interface/fundo/%d.jpg" % (k + 1)))
	var T := []
	for k in 2: var t := TextureRect.new(); t.texture = fundos[(fundo_i + k) % 3]; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.set_anchors_preset(Control.PRESET_FULL_RECT); t.modulate.a = 1.0 - k; menu.add_child(t); T.append(t)
	var w := menu.create_tween().set_loops(); w.tween_interval(9.0); w.tween_property(T[1], "modulate:a", 1.0, 2.5); w.tween_callback(func(): fundo_i = (fundo_i + 1) % 3; T[0].texture = fundos[fundo_i]; T[1].modulate.a = 0.0; T[1].texture = fundos[(fundo_i + 1) % 3])
	var g := Gradient.new(); g.set_color(0, Color(0.05, 0.11, 0.26, 0.95)); g.set_color(1, Color(0.05, 0.11, 0.26, 0.0)); g.add_point(0.45, Color(0.05, 0.11, 0.26, 0.70)); var gt := GradientTexture2D.new(); gt.gradient = g; gt.width = 256; gt.height = 4; var e := TextureRect.new(); e.texture = gt; e.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; e.stretch_mode = TextureRect.STRETCH_SCALE; e.set_anchors_preset(Control.PRESET_LEFT_WIDE); e.anchor_right = 0.62; menu.add_child(e)
func folha(painel := false, larg := 0.0) -> VBoxContainer: # coluna à esquerda sobre a vista, ou painel no centro
	fecha_menu(); _fundo(); var v := Painel.coluna(12); v.custom_minimum_size.x = larg
	if painel: var c := CenterContainer.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); menu.add_child(c); var q := PanelContainer.new(); q.add_theme_stylebox_override("panel", Painel.moldura(Color(Painel.FUNDO, 0.96), 14, 28)); c.add_child(q); q.add_child(v)
	else: v.set_anchors_preset(Control.PRESET_LEFT_WIDE); v.offset_left = 84; v.offset_right = 84 + larg; v.alignment = BoxContainer.ALIGNMENT_CENTER; menu.add_child(v)
	return v
func tela_menu() -> void:
	em_jogo = false; velocidade(0); ui.diz("", 0.0); ui.no_jogo.visible = false; ui.vista.visible = false; ui.graf.visible = false; graf.procurando = false; get_viewport().disable_3d = true; cam.livre = false; var v := folha(false, 400); v.add_theme_constant_override("separation", 6); v.add_child(Painel.rot("Marco Zero", 78)); v.add_child(Painel.rot("De um largo de terra a uma metrópole.", 18, Painel.MEIO)); var es := Control.new(); es.custom_minimum_size.y = 26; v.add_child(es); var s := salvos()
	var L := []
	if s.size(): L.append(["v1", "Continuar", func(): abre(s[0]), "%s, %d" % [s[0].nome, s[0].ano]])
	L.append(["novo", "Nova cidade", tela_nova, ""])
	if s.size(): L.append(["abrir", "Abrir partida", func(): tela_abrir(s), ""])
	L.append(["ver", "Galeria de construções", func(): galeria.abre(), ""]); L.append(["ajuda", "Como jogar", ajuda, ""]); L.append(["graficos", "Gráficos", tela_graficos, ""]); L.append(["som", "Som", tela_som, ""]); L.append(["abrir", "Atualizar o jogo", atualizar, ""]); L.append(["bairro", "Bairro de teste", func(): guarda_e(func(): get_tree().change_scene_to_file("res://principal.tscn")), ""]); L.append(["sair", "Sair", func(): get_tree().quit(), ""])
	for q in L:
		var pr: bool = q == L[0]; var b := Painel.bot_ico(q[0], "", q[2], Vector2(400, 62 if q[3] != "" else 50), false, Painel.OURO if pr else "placa", 24.0); v.add_child(b); var c := Painel.coluna(-3); c.alignment = BoxContainer.ALIGNMENT_CENTER; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.get_child(0).add_child(c); var co := Painel.TINTA if pr else Painel.CLARO; c.add_child(Painel.rot(q[1], 19, co)); b.get_meta("im").modulate = co
		if q[3] != "": c.add_child(Painel.rot(q[3], 14, Color(co, 0.8)))
	var es2 := Control.new(); es2.custom_minimum_size.y = 12; v.add_child(es2); v.add_child(Painel.rot("Versão %s" % VERSAO, 13, Painel.MEIO))
func tela_abrir(s: Array) -> void:
	var v := folha(true, 620); v.add_theme_constant_override("separation", 7); v.add_child(Painel.rot("Abrir partida", 32))
	for m in s.slice(0, 8):
		var b := Painel.bot_ico("marco", "", func(): abre(m), Vector2(620, 54), false, Color(Painel.FUNDO2, 0.9), 24.0); v.add_child(b); var l: Node = b.get_child(0); var c := Painel.coluna(-3); c.alignment = BoxContainer.ALIGNMENT_CENTER; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.add_child(c); c.add_child(Painel.rot(m.nome, 18)); c.add_child(Painel.rot("%s moradores%s" % [ui.mil(m.pop), ". Salva pelo jogo" if m.arq.begins_with("Autom") else ""], 13, Painel.MEIO)); l.add_child(Painel.rot(str(int(m.ano)), 24, Painel.OURO))
	var vo := Painel.bot("Voltar", tela_menu); vo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(vo)
func ajuda() -> void:
	ui.pergunta("Como jogar", "\n".join(PackedStringArray([
		"\u0001Funde.\u0002 Leve o marco zero com o mouse até uma área verde e clique. Água, mata e terra fértil por perto ajudam.",
		"\u0001Abra vias.\u0002 Em Vias, clique onde a rua começa e onde termina. Continue clicando para seguir; o botão direito termina.",
		"\u0001Marque zonas.\u0002 Moradia, comércio e lavoura, perto das vias. As pessoas constroem sozinhas. Ao escolher lavoura, as cores mostram para que cada terra serve; os pontos azuis são o lençol freático, onde dá para abrir poço.",
		"\u0001Junte materiais.\u0002 Uma madeireira perto da mata troca as barracas por cabanas. Com rua e chafariz, surgem as casas.",
		"\u0001Construa.\u0002 Escolha um prédio: o verde mostra onde ele cabe e o círculo mostra até onde ele atende. R gira.",
		"\u0001Ouça o povo.\u0002 “O povo pede” diz o que falta. As lentes, acima do minimapa, mostram onde. Z mostra ou esconde as zonas.",
		"\u0001Melhore a praça.\u0002 Toque no nome da cidade. Cada praça nova abre uma época e novas construções.",
		"\u0001Câmera.\u0002 Arraste para mover, botão direito para girar, roda para aproximar. WASD, Q e E também servem. Espaço pausa."])), [["Entendi", func(): ui.fecha_janela()]])
func tela_graficos() -> void: var v := folha(true, 470); v.add_theme_constant_override("separation", 8); v.add_child(Painel.rot("Gráficos", 32)); graf.controles(v); var la := Painel.linha(10); v.add_child(la); var ba := Painel.bot("Abertura ao iniciar: " + ("sim" if ver_abre else "não"), func(): ver_abre = not ver_abre; grava_opcoes(); tela_graficos()); ba.size_flags_horizontal = Control.SIZE_EXPAND_FILL; la.add_child(ba); la.add_child(Painel.bot("Ver a abertura", abertura)); v.add_child(Painel.texto("Dentro da partida, em Menu, Gráficos, o jogo também acha o melhor nível sozinho.", 13)); var vo := Painel.bot("Voltar", tela_menu); vo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(vo)
func tela_som() -> void: var v := folha(true, 460); v.add_theme_constant_override("separation", 12); v.add_child(Painel.rot("Som", 32)); som_controles(v); v.add_child(Painel.texto("A tecla M liga e desliga tudo.", 14)); var vo := Painel.bot("Voltar", tela_menu); vo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(vo)
var bot_mudo := []
func _mudo(x: bool) -> void:
	som.mudo = x; som.volumes(); for b in bot_mudo: if is_instance_valid(b): b.set_pressed_no_signal(x)
	if ui.som_b: Painel.aperta(ui.som_b, not x)
func som_controles(v: VBoxContainer) -> void:
	for k in som.vol:
		var l := Painel.linha(10); v.add_child(l); var t := Painel.rot({"Cidade": "Cidade e natureza"}.get(k, k), 15, Painel.MEIO); t.custom_minimum_size.x = 132; l.add_child(t); var h := HSlider.new(); h.max_value = 1.0; h.step = 0.05; h.value = som.vol[k]; h.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.focus_mode = Control.FOCUS_NONE; l.add_child(h)
		h.value_changed.connect(func(x): som.vol[k] = x; som.volumes()); h.drag_ended.connect(func(_m): grava_opcoes(); if k == "Menus": som.toca("clique"))
	var b := Painel.bot("Sem som", Callable()); b.toggle_mode = true; b.button_pressed = som.mudo; b.toggled.connect(func(x): _mudo(x); grava_opcoes()); b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(b); bot_mudo.append(b)
func carregando(t: String) -> void: var v := folha(false, 520); v.add_child(Painel.rot(t, 40)); v.add_child(Painel.rot("Um instante, por favor.", 17, Painel.MEIO)); await get_tree().process_frame; await get_tree().process_frame
func abre(m: Dictionary) -> void: await carregando("Abrindo %s" % m.nome); manda({"c": "abrir", "s": m.s})
func _escolhe(k: String, q: Array, B: Array, d: Label, campo: LineEdit) -> void:
	escolha[k] = q[0]; d.text = q[2]; for z in B: Painel.aperta(z[1], z[0] == q[0])
	if k == "estilo" and campo.text in estilos.nomes.values(): campo.text = estilos.nomes[q[0]]
	if k == "ini": _terrenos(campo)
var terr := [] # botões de terreno: [dados, botão, lista, texto]
func _terrenos(campo: LineEdit) -> void: # em 1500 os colonos chegam de navio: só servem terrenos com mar
	var sem := int(escolha.ini) < 1750; var troca := false
	for z in terr:
		var fora: bool = sem and int(z[0].get("mar", 1)) == 0; z[1].disabled = fora; z[1].modulate = Color(1, 1, 1, 0.35) if fora else Color.WHITE; z[1].tooltip_text = "Sem mar: a colônia de 1500 depende dos navios" if fora else ""
		if fora and escolha.estilo == z[0].k: troca = true
	if troca: _escolhe("estilo", [terr[0][0].k, terr[0][0].n, terr[0][0].d], terr[0][2], terr[0][3], campo)
func tela_nova() -> void:
	if estilos.is_empty(): ui.diz("As regras ainda estão abrindo. Tente de novo em um instante."); return
	var v := folha(true, 1000); v.add_theme_constant_override("separation", 9); escolha = {"estilo": "baia", "ini": 1750, "dif": 1, "rit": 0}; terr = []; var cb := Painel.linha(16); v.add_child(cb); var tt := Painel.rot("Nova cidade", 32); tt.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cb.add_child(tt); var campo := LineEdit.new(); campo.text = estilos.nomes["baia"]; campo.add_theme_font_size_override("font_size", 19); campo.custom_minimum_size = Vector2(420, 42); campo.size_flags_vertical = Control.SIZE_SHRINK_CENTER; campo.max_length = 40; campo.placeholder_text = "Nome da cidade"; cb.add_child(campo)
	var g := GridContainer.new(); g.columns = 5; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 8); v.add_child(g); var de := Painel.rot("", 15, Painel.MEIO); v.add_child(de); var T := []
	for q in estilos.l: # terrenos com o desenho do mapa
		var b := Painel.bot("", Callable()); b.toggle_mode = true; b.custom_minimum_size = Vector2(193, 134); b.pressed.connect(func(): _escolhe("estilo", [q.k, q.n, q.d], T, de, campo)); var c := Painel.coluna(2); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.offset_left = 5; c.offset_right = -5; c.offset_top = 5; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(c); var im := TextureRect.new(); im.texture = load("res://interface/terreno/%s.jpg" % q.k); im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; im.custom_minimum_size = Vector2(183, 100); im.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(im); var n := Painel.rot(q.n, 15); n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; c.add_child(n); b.set_meta("im", Control.new()); b.set_meta("l", n); g.add_child(b); T.append([q.k, b]); terr.append([q, b, T, de])
	_escolhe("estilo", [estilos.l[0].k, estilos.l[0].n, estilos.l[0].d], T, de, campo); var tres := Painel.linha(22); v.add_child(tres)
	var grupo := func(tit: String, k: String, l: Array): # l = [[valor, nome, explicação], ...]
		var cx := Painel.coluna(5); tres.add_child(cx); cx.add_child(Painel.rot(tit, 15, Painel.OURO)); var f := Painel.linha(6); cx.add_child(f); var d := Painel.rot("", 14, Painel.MEIO); d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; Painel.vigia(d); d.custom_minimum_size = Vector2(300, 42); cx.add_child(d); var B := []
		for q in l: var b := Painel.bot(q[1], Callable()); b.toggle_mode = true; b.pressed.connect(func(): _escolhe(k, q, B, d, campo)); f.add_child(b); B.append([q[0], b]); if escolha[k] == q[0]: b.button_pressed = true; d.text = q[2]
	grupo.call("Começo", "ini", [[1500, "1500", "A colônia: feitorias, pau-brasil, açúcar e povos de fora."], [1750, "1750", "A vila: trinta colonos e um marco."]])
	var i := [-1]; grupo.call("Dificuldade", "dif", estilos.dif.map(func(q): i[0] += 1; return [i[0], q.n, q.d])); var j := [-1]; grupo.call("Ritmo", "rit", estilos.rit.map(func(q): j[0] += 1; return [j[0], q.n, q.d]))
	var l := Painel.linha(8); l.alignment = BoxContainer.ALIGNMENT_END; v.add_child(l); l.add_child(Painel.bot("Voltar", tela_menu)); var ok := Painel.bot("Começar", func(): comeca(campo.text.strip_edges()), "#dba84b"); ok.add_theme_color_override("font_color", Painel.TINTA); ok.add_theme_color_override("font_hover_color", Painel.TINTA); ok.add_theme_font_size_override("font_size", 19); ok.custom_minimum_size = Vector2(190, 46); l.add_child(ok)

func comeca(n: String) -> void: var e := escolha.duplicate(); await carregando("Desenhando o mapa"); manda({"c": "novo", "nome": n, "semente": randi() % 999999, "estilo": e.estilo, "ini": e.ini, "dif": e.dif, "rit": e.rit})

# ---------------------------------------------------------------- vista: hora, tempo, qualidade
func monta_vista() -> void:
	var v := ui.vista_v; v.add_child(Painel.rot("Vista", 20)); var l := Painel.linha(8); v.add_child(l); l.add_child(Painel.rot("Hora", 15, Painel.MEIO)); regua = HSlider.new(); regua.max_value = 24; regua.step = 0.05; regua.value = amb.hora; regua.size_flags_horizontal = Control.SIZE_EXPAND_FILL; regua.size_flags_vertical = Control.SIZE_SHRINK_CENTER; regua.focus_mode = Control.FOCUS_NONE; regua.value_changed.connect(func(h): amb.hora = fmod(h, 24.0); amb.aplica(); hora_txt()); l.add_child(regua); rel = Painel.rot("", 15); l.add_child(rel); hora_txt()
	var pt := Painel.bot("O dia passa sozinho", Callable()); pt.toggle_mode = true; pt.button_pressed = passa; pt.toggled.connect(func(x): passa = x; grava_opcoes()); v.add_child(pt); var f := Painel.fluxo(); v.add_child(f); var C := []
	for i in 4: var b := Painel.bot(["Tempo natural", "Sol", "Vento", "Chuva"][i], func(): _poe_tempo(i, C)); b.toggle_mode = true; b.button_pressed = i == 0; C.append(b); f.add_child(b)
	v.add_child(Painel.rot("Som", 17)); som_controles(v); var bg := Painel.bot("Gráficos", func(): ui.vista.visible = false; ui.graf.visible = true); v.add_child(bg)
	var w := ui.graf_v; w.add_child(Painel.rot("Gráficos", 20)); graf.controles(w); var fg := Painel.fluxo(); w.add_child(fg); fg.add_child(Painel.bot("Achar a melhor para mim", graf.acha)); fg.add_child(Painel.bot("Fechar", func(): ui.graf.visible = false))
	ui.fps = Painel.rot("", 14, Painel.MEIO); v.add_child(ui.fps); var h := Painel.fluxo(); v.add_child(h); h.add_child(Painel.bot("Medir", medir)); h.add_child(Painel.bot("Foto", foto)); h.add_child(Painel.bot("Tela cheia", func(): get_window().mode = Window.MODE_WINDOWED if get_window().mode != Window.MODE_WINDOWED else Window.MODE_FULLSCREEN)); h.add_child(Painel.bot("Fechar", func(): ui.vista.visible = false))
	v.add_child(Painel.texto("Arraste move, botão direito gira, roda aproxima. WASD anda, Q e E giram. Espaço pausa; 1, 2 e 3 mudam a velocidade. M tira o som. H esconde o painel. Esc cancela.", 13))
func _poe_tempo(i: int, C: Array) -> void: tempo_faz.escolhe(i - 1); for k in C.size(): C[k].set_pressed_no_signal(k == i)
func hora_txt() -> void: rel.text = "%02d:%02d" % [int(amb.hora), int(fmod(amb.hora, 1.0) * 60)]
func le_opcoes() -> void: var o: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://opcoes.json")) if FileAccess.file_exists("user://opcoes.json") else null; if o is Dictionary: graf.le(o); passa = o.get("passa", false); ver_abre = o.get("abre", true); ver_zona = o.get("zonas", false); som.mudo = o.get("mudo", false); for k in som.vol: som.vol[k] = clampf(float(o.get("vol", {}).get(k, som.vol[k])), 0.0, 1.0)
func grava_opcoes() -> void: var f := FileAccess.open("user://opcoes.json", FileAccess.WRITE); if f: f.store_string(JSON.stringify({"graf": graf.guarda(), "passa": passa, "abre": ver_abre, "zonas": ver_zona, "mudo": som.mudo, "vol": som.vol}))

func pasta() -> String: var p := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join("Marco Zero"); return p if DirAccess.make_dir_recursive_absolute(p) == OK else OS.get_user_data_dir()
func foto() -> void: ui.visible = false; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var p := pasta().path_join("foto_%s.png" % Time.get_datetime_string_from_system().replace(":", "-")); get_viewport().get_texture().get_image().save_png(p); ui.visible = true; ui.diz("Foto salva em " + p, 5.0)
func medir() -> void: # 20 segundos parado no lugar em que a câmera está, girando
	if medindo or not em_jogo: return
	medindo = true; ui.visible = false; cam.livre = false; var vs := DisplayServer.window_get_vsync_mode(); Engine.max_fps = 0; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var o := []; var g0 := cam.giro; var d0 := cam.dist; var i0 := cam.inclina
	for d in [["De perto", 45.0, 0.3], ["Bairro", 160.0, 0.5], ["Cidade toda", 520.0, 0.6]]:
		cam.dist = d[1]; cam.inclina = d[2]; await get_tree().create_timer(2.5).timeout; var n := 0; var t0 := Time.get_ticks_usec(); var pior := 0.0; var ant := t0
		while Time.get_ticks_usec() - t0 < 5_000_000: cam.giro = g0 + (Time.get_ticks_usec() - t0) / 5e6 * 1.5; await get_tree().process_frame; n += 1; var ag := Time.get_ticks_usec(); pior = maxf(pior, (ag - ant) / 1000.0); ant = ag
		o.append("%-12s %4d em média, pior quadro %d ms" % [d[0], roundi(n * 1e6 / (Time.get_ticks_usec() - t0)), int(pior)])
	cam.giro = g0; cam.dist = d0; cam.inclina = i0; cam.livre = true; medindo = false; ui.visible = true; Engine.max_fps = graf.limite; DisplayServer.window_set_vsync_mode(vs); var w := get_window().size
	var t := "MARCO ZERO %s: MEDIÇÃO\n%s, %s\nJanela %d x %d, qualidade %s\n%s, %d, %d moradores, %d construções\n\nQuadros por segundo\n%s" % [VERSAO, OS.get_name(), RenderingServer.get_video_adapter_name(), w.x, w.y, graf.nome(), nome, ultimo.get("ano", 0), ultimo.get("pop", 0), cid.pred.size(), "\n".join(o)]
	DisplayServer.clipboard_set(t); ui.pergunta("Medição pronta", t + "\n\nO texto foi copiado: é só colar na conversa.", [["Fechar", func(): ui.fecha_janela()]])

func move_mouse(p: Vector2) -> void: var ev := InputEventMouseMotion.new(); ev.position = p; ev.global_position = p; get_viewport().push_input(ev)
func mouse(p: Vector2, aperta: bool) -> void: var ev := InputEventMouseButton.new(); ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = aperta; ev.position = p; ev.global_position = p; get_viewport().push_input(ev)
# ---------------------------------------------------------------- roteiro de conferência: godot --path . -- jogo <pasta> <comando> ...
func roteiro(a: Array) -> void:
	var onde: String = a[0]; graf.escolhido = true; amb.env.sky.process_mode = Sky.PROCESS_MODE_REALTIME; dir_salvos = "user://teste"; DirAccess.make_dir_recursive_absolute(dir_salvos)
	for q in a.slice(1):
		var c: PackedStringArray = q.split(":"); var t0 := Time.get_ticks_msec()
		match c[0]:
			"novo":
				while estilos.is_empty(): await get_tree().process_frame
				await carregando("Desenhando o mapa"); manda({"c": "novo", "nome": "Teste", "semente": int(c[2]), "estilo": c[1], "ini": int(c[3]), "dif": 0, "rit": 0})
				while not em_jogo or menu: await get_tree().process_frame
			"abrir":
				while estilos.is_empty(): await get_tree().process_frame
				await abre({"nome": "Teste", "s": FileAccess.get_file_as_string(c[1])})
				while not em_jogo or menu: await get_tree().process_frame
			"funda":
				manda({"c": "fundar", "i": int(ultimo.onde)})
				while not fundada: await get_tree().process_frame
				velocidade(0)
			"m": manda(JSON.parse_string(q.substr(2))); await get_tree().create_timer(0.6).timeout
			"anda":
				var n := int(c[1])
				while n > 0:
					espera_passo = true; manda({"c": "passo", "n": 8}); n -= 8
					while espera_passo: await get_tree().process_frame
				velocidade(0)
			"cam":
				var i := int(c[1]) if int(c[1]) >= 0 else int(ultimo.cen)
				vai(i, float(c[2])); cam.giro = float(c[3]); cam.inclina = float(c[4]); cam._a = cam.alvo; cam._d = cam.dist; cam._i = cam.inclina; cam._g = cam.giro
			"segue": # câmera no grupo cujo nome começa assim: segue:fera9:20:0.6:0.5
				for k in cid.naval.G: if str(k).begins_with(c[1]): var pn: Vector2 = cid.naval.G[k].p; vai(Mapa.quadra(Vector3(pn.x, 0, pn.y)), float(c[2])); cam.giro = float(c[3]); cam.inclina = float(c[4]); cam._a = cam.alvo; cam._d = cam.dist; cam._i = cam.inclina; cam._g = cam.giro
				for k in cid.bandos.G: if str(k).begins_with(c[1]): var pb: Vector2 = cid.bandos.G[k].p; vai(Mapa.quadra(Vector3(pb.x, 0, pb.y)), float(c[2])); cam.giro = float(c[3]); cam.inclina = float(c[4]); cam._a = cam.alvo; cam._d = cam.dist; cam._i = cam.inclina; cam._g = cam.giro; break
			"aba": ui.abre_aba(c[1]); await get_tree().create_timer(0.6).timeout
			"joga": # deixa o tempo correr de verdade e anota os trancos
				velocidade(int(c[1])); var ate := Time.get_ticks_msec() + int(c[2]) * 1000; var ant := Time.get_ticks_usec(); var T := []; pior_rec = 0.0; cid.lento = true; var a0 := int(ultimo.tick); get_viewport().disable_3d = true
				while Time.get_ticks_msec() < ate:
					await get_tree().process_frame
					if ui.jan.visible and ultimo.has("jan"): print("    janela: ", ultimo.jan.tit); var bs: Array = ultimo.jan.bt.filter(func(x): return not x.off); ultimo.erase("jan"); manda({"c": "escolhe", "ds": bs[-1].ds} if bs.size() else {"c": "fecha"})
					var ag := Time.get_ticks_usec(); T.append((ag - ant) / 1000.0); ant = ag
				T.sort(); print("  ", int(ultimo.tick) - a0, " trimestres, código %.1f ms, bichos %.2f ms, quadro típico %.1f ms, 1%% pior %.1f ms, pior %.1f ms, receber até %.1f ms" % [Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, bichos.gasto, T[T.size() / 2], T[int(T.size() * 0.99)], T[-1], pior_rec]); velocidade(0)
			"clima": tempo_faz.escolhe(int(c[1]))
			"perigo": som.clima = int(c[1])
			"som": som.toca(c[1]); await get_tree().create_timer(0.3).timeout
			"grava": # guarda o que sairia nas caixas de som
				var ef := AudioEffectRecord.new(); AudioServer.add_bus_effect(0, ef); ef.set_recording_active(true); await get_tree().create_timer(float(c[2])).timeout; ef.set_recording_active(false); var gv := ef.get_recording(); print("  quadros ", Engine.get_frames_per_second()); if gv: gv.save_to_wav("%s/s_%s.wav" % [onde, c[1]])
				AudioServer.remove_bus_effect(0, AudioServer.get_bus_effect_count(0) - 1); print("  ", som.resumo())
			"hora": amb.hora = float(c[1]); amb.aplica()
			"qual": graf.escolhe(int(c[1]) + 1)
			"lotes": graf._lotes(int(c[1]) > 0)
			"nova": # confere a tela de nova cidade: em 1500, terreno sem mar fica fechado
				while estilos.is_empty(): await get_tree().process_frame
				tela_nova(); var campo := LineEdit.new(); _escolhe("estilo", ["rio", "Rio", ""], terr[0][2], terr[0][3], campo); escolha.ini = 1500; _terrenos(campo); print("  1500: terreno ", escolha.estilo, ", fechados ", terr.filter(func(z): return z[1].disabled).map(func(z): return z[0].k)); await get_tree().create_timer(0.5).timeout
				if c.size() > 1: get_viewport().get_texture().get_image().save_png("%s/j_%s.png" % [onde, c[1]])
				escolha.ini = 1750; _terrenos(campo); print("  1750: fechados ", terr.filter(func(z): return z[1].disabled).size()); campo.free()
			"lentes": # escolhe cada mapa da lista, como o jogador, e confere se chega o desenho
				for il in ui.lente.item_count:
					var vl := str(ui.lente.get_item_metadata(il)); mapa.lente_m = PackedByteArray(); _pediu("lente", vl); var tl := Time.get_ticks_msec(); var nv := 0
					while mapa.lente_m.is_empty() and vl != "" and Time.get_ticks_msec() - tl < 3000: await get_tree().process_frame
					for bl2 in mapa.lente_m: nv += int(bl2 > 0)
					print("  lente ", vl, " (", ui.lente.get_item_text(il), "): ", nv, " pontos")
			"ciclo": # salva, vai ao menu, passa por todas as telas dele e reabre a partida
				var ante := str(ultimo.get("pop", 0)); salva("Ciclo de teste"); await get_tree().create_timer(1.5).timeout; em_jogo = false
				for tl in [tela_menu, tela_nova, tela_graficos, tela_som, ajuda, tela_menu]: tl.call(); await get_tree().create_timer(0.3).timeout
				var arq := Array(DirAccess.get_files_at(dir_salvos)).filter(func(x): return "iclo" in x); print("  salvos: ", arq)
				if arq.size():
					var dc: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir_salvos + "/" + arq[0])); print("  campos: ", dc.keys() if dc is Dictionary else "ilegível"); await abre(dc)
					while not em_jogo or menu: await get_tree().process_frame
					print("  moradores antes ", ante, " e depois ", ultimo.get("pop", 0)); DirAccess.remove_absolute(dir_salvos + "/" + arq[0])
			"elastico": # estica e encolhe a janela com cada painel aberto: nenhum pode entrar em vaivém de tamanho
				var de := int(c[1]); var ate := int(c[2]); var salto := int(c[3]); var pior_e := 0
				for larg_e in [1240, 1333, 1512, 1728]:
					for al_e in range(de, ate, salto):
						get_tree().root.size = Vector2i(larg_e, al_e); var te := Time.get_ticks_usec()
						if ui.jan.visible: ui._mede_jan()
						for ke in 3: await get_tree().process_frame
						pior_e = maxi(pior_e, Time.get_ticks_usec() - te)
				print("  elástico: pior espera ", pior_e / 1000, " ms, janela ", ui.jan.visible, ", ficha ", ui.ficha.visible, ", lado ", ui.lado.visible)
			"macaco": # clica ao acaso em tudo o que há na tela, com o tempo andando: macaco:<vezes>:<semente>
				var rm := RandomNumberGenerator.new(); rm.seed = int(c[2]); var pior_m := 0
				for km in int(c[1]):
					var tm := Time.get_ticks_msec(); var zm := rm.randf(); var bts := get_tree().root.find_children("*", "BaseButton", true, false).filter(func(b): return b.is_visible_in_tree() and not b.disabled and not ("text" in b and (b.text.begins_with("Sair") or b.text.begins_with("Atualiz"))))
					if zm < 0.74 and bts.size(): var bm: BaseButton = bts[rm.randi() % bts.size()]; var pm: Vector2 = bm.get_global_transform_with_canvas() * (bm.size / 2.0); print("  m", km, " ", bm.get_path(), " ", bm.get("text")); move_mouse(pm); mouse(pm, true); mouse(pm, false)
					elif zm < 0.84: var tw := Vector2i(rm.randi_range(1000, 2300), rm.randi_range(620, 1400)); print("  m", km, " janela ", tw); get_tree().root.size = tw; ui.esc = [1.0, 1.25, 1.5, 2.0][rm.randi() % 4]; ui.ajusta()
					else: var po := Vector2(rm.randf(), rm.randf()) * Vector2(get_tree().root.size); print("  m", km, " mapa ", po); move_mouse(po); mouse(po, true); mouse(po, false)
					for ke in rm.randi_range(1, 6): await get_tree().process_frame
					if Time.get_ticks_msec() - tm > pior_m: pior_m = Time.get_ticks_msec() - tm
				print("  macaco: fim, pior espera ", pior_m, " ms")
			"galerias": # todos os assuntos e épocas da galeria, em janelas de muitas alturas
				if galeria.dados.is_empty(): galeria.abre()
				while galeria.dados.is_empty(): await get_tree().process_frame
				var rg := RandomNumberGenerator.new(); rg.seed = int(c[1]); var pg := 0
				for kg in int(c[2]):
					var gs: Array = ["tudo"] + Galeria.USOS.keys() + galeria.dados.cat.keys().filter(func(g): return g != "ini"); galeria.grupo = gs[rg.randi() % gs.size()]; galeria.ep = rg.randi() % 7
					var tg := Time.get_ticks_msec(); get_tree().root.size = Vector2i(rg.randi_range(1000, 3100), rg.randi_range(540, 1990)); ui.esc = [1.0, 1.25, 1.5, 2.0][rg.randi() % 4]; ui.ajusta(); print("  g", kg, " ", galeria.grupo, " ", galeria.ep, " ", get_tree().root.size); galeria.tela()
					for ke in 3: await get_tree().process_frame
					pg = maxi(pg, Time.get_ticks_msec() - tg)
				print("  galerias: fim, pior espera ", pg, " ms")
			"bandejas": # abre todos os menus e confere se cabem na moldura
				var nb := 0; var ruins := 0
				if c.size() > 2: get_tree().root.size = Vector2i(int(c[1]), int(c[2])); await get_tree().create_timer(0.5).timeout
				for fb in ["via", "zona", "obra", "expl", "dest"]:
					manda({"c": "pega", "f": fb}); await get_tree().create_timer(0.5).timeout; var abas := [""]
					if fb == "obra": abas = ui.ult_band.bt.filter(func(b): return b.ds.has("c")).map(func(b): return b.ds.c)
					for ab in abas:
						if ab != "": manda({"c": "bandeja", "ds": {"c": ab}}); await get_tree().create_timer(0.4).timeout
						nb += 1; var vz: String = ui.vaza(); if vz != "": ruins += 1; print("  ERRO ", fb, " ", ab, ": ", vz)
				print("  bandejas conferidas: ", nb, ", com vazamento: ", ruins, ", tela ", get_viewport().get_visible_rect().size)
			"graf": ui.graf.visible = true
			"acha":
				graf.acha(c.size() < 2)
				while graf.procurando: await get_tree().process_frame
				print("  achou ", graf.nome())
			"risco": # arrasta o mouse de um ponto a outro
				var P := [Vector2(float(c[1]), float(c[2])), Vector2(float(c[3]), float(c[4]))].map(func(v): return v * get_viewport().get_visible_rect().size); mouse(P[0], true)
				for k in 6: var mv := InputEventMouseMotion.new(); mv.position = P[0].lerp(P[1], (k + 1) / 6.0); mv.global_position = mv.position; mv.button_mask = MOUSE_BUTTON_MASK_LEFT; get_viewport().push_input(mv); await get_tree().create_timer(0.15).timeout
				if c.size() < 6: mouse(P[1], false)
				await get_tree().create_timer(0.5).timeout
			"hist": ui.pediu.emit("historico", int(cid.ocupa.get(esc_i, 0))); await get_tree().create_timer(0.5).timeout; print("  histórico: ", cid.pred.get(cid.ocupa.get(esc_i, 0), {}).get("hs", 0), " selos: ", cid.selos.get_child_count())
			"ui": ui.visible = c[1] == "1"
			"tecla": var et := InputEventKey.new(); et.keycode = OS.find_keycode_from_string(c[1]); et.pressed = true; get_viewport().push_input(et); await get_tree().create_timer(0.6).timeout
			"passa": var pm := get_viewport().get_visible_rect().size * Vector2(float(c[1]), float(c[2])); var em := InputEventMouseMotion.new(); em.position = pm; em.global_position = pm; get_viewport().push_input(em); await get_tree().create_timer(0.8).timeout
			"continua":
				abre(salvos()[0]); await get_tree().create_timer(1.0).timeout
				while not em_jogo or menu: await get_tree().process_frame
			"guarda": guarda_e(tela_menu); await get_tree().create_timer(1.5).timeout; print("  salvos: ", salvos().map(func(x): return [x.arq, x.ano, x.pop]))
			"tela": call(c[1])
			"toque":
				var p := get_viewport().get_visible_rect().size * Vector2(float(c[1]), float(c[2])); for ap in [true, false]: var ev := InputEventMouseButton.new(); ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = ap; ev.position = p; ev.global_position = p; get_viewport().push_input(ev)
				await get_tree().create_timer(0.5).timeout
			"barcos": # quem está pescando e a que distância do cardume mais próximo
				print("    barcos: ", bichos.barcos.filter(func(b): return not b.gr).map(func(b): return [b.t, b.get("pesca", false), int(bichos.pesq.map(func(q): return b.p.distance_to(q)).min()) if bichos.pesq.size() else -1]))
			"seq": # quadros seguidos, para medir movimento: seq:nome:quantos (use com --fixed-fps)
				for k in int(c[2]): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/s_%s_%02d.png" % [onde, c[1], k])
			"abertura": # abertura:segundos
				var ab := Abertura.new(); add_child(ab); await get_tree().process_frame
				while ab.video.stream_position < float(c[1]): await get_tree().process_frame
				await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/j_ab%s.png" % [onde, c[1]]); ab.sai(); await get_tree().create_timer(1.2).timeout
			"filme": await load("res://ferramentas/filme/grava.gd").new().grava(self, c)
			"galeria": # galeria:assunto ou galeria:assunto:posição:nível
				if galeria.dados.is_empty(): galeria.abre()
				while galeria.dados.is_empty(): await get_tree().process_frame
				galeria.grupo = c[1]; galeria.tela()
				if c.size() > 3: galeria.mostra(galeria._lista()[int(c[2])]); galeria.nivel = int(c[3]); galeria._ficha()
				for k in 12: await get_tree().process_frame
				await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/j_%s.png" % [onde, c[-1]])
			"foto":
				for k in 8: await get_tree().process_frame
				var lim := Time.get_ticks_msec(); get_viewport().disable_3d = em_jogo # não gasta tempo desenhando enquanto monta
				while cid.trabalhando() and Time.get_ticks_msec() - lim < 400000: await get_tree().process_frame
				get_viewport().disable_3d = not em_jogo
				for k in 6: await get_tree().process_frame
				await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/j_%s.png" % [onde, c[1]]); var vp := get_viewport().get_viewport_rid(); print("  ", c[1], ": ", RenderingServer.viewport_get_render_info(vp, 0, 1) / 1000, " mil triângulos, ", RenderingServer.viewport_get_render_info(vp, 1, 1) / 1000, " mil na sombra, ", RenderingServer.viewport_get_render_info(vp, 0, 2), " chamadas")
		print(q.left(60), " ", Time.get_ticks_msec() - t0, " ms")
	get_tree().quit()

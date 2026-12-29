class_name Painel
extends CanvasLayer
## Tudo o que aparece por cima do mapa. Não conhece regra nenhuma: mostra o que chega e avisa o que foi tocado.
signal tocou(onde: String, ds: Dictionary)
signal pediu(o: String, v: Variant)
const FUNDO := Color(0.07, 0.09, 0.11, 0.90)
const CLARO := Color("#f2efe6")
const MEIO := Color("#b3c0c6")
const OURO := Color("#e6b04a")
const ABAS := [["cid", "Cidade"], ["orc", "Tesouro"], ["com", "Comércio"], ["lei", "Leis"], ["opo", "Oposição"], ["evo", "Evolução"], ["cro", "Crônica"]]
const FERR := [["ver", "Ver"], ["via", "Ruas"], ["zona", "Zonas"], ["obra", "Construir"], ["expl", "Explorar"], ["dest", "Destruir"]]
const BENS := {"ali": "Alimento", "mad": "Madeira", "ped": "Pedra", "arg": "Tijolo e telha", "fer": "Ferro", "car": "Carvão", "aco": "Aço", "que": "Querosene", "tec": "Tecidos"}
var raiz := Control.new(); var esc := 1.0; var topo: PanelContainer; var nome: Label; var data: Label; var pop: Label; var din: Label; var apo: Label; var bens: Label; var vels := []; var lado: PanelContainer; var lado_v: VBoxContainer; var lado_r: ScrollContainer; var abas := {}; var aba := ""; var ferr := {}; var band: PanelContainer; var band_v: VBoxContainer; var dica: Label; var ficha: PanelContainer; var ficha_v: VBoxContainer; var ficha_r: ScrollContainer; var jan: Control; var jan_v: VBoxContainer; var jan_r: ScrollContainer; var jan_c: PanelContainer; var recado: Label; var t_rec := 0.0; var vista: PanelContainer; var vista_v: VBoxContainer; var no_jogo := Control.new(); var fps: Label; var tela: Control; var barra_b: PanelContainer; var ult_jan := ""

static func caixa(c: Color, r := 8, m := 10) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_content_margin_all(m); return s
static func rot(t: String, s := 15, c := CLARO) -> Label: var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", s); l.add_theme_color_override("font_color", c); return l
static func bot(t: String, f: Callable, cor := "#2a363e") -> Button:
	var b := Button.new(); b.text = t; b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_size_override("font_size", 15); b.add_theme_color_override("font_color", CLARO); b.add_theme_color_override("font_disabled_color", Color("#7f8b91"))
	for e in [["normal", cor], ["hover", "#3f515c"], ["pressed", "#e6b04a"], ["hover_pressed", "#e6b04a"], ["disabled", "#1c252b"]]: var s := caixa(Color(e[1]), 6, 7); s.content_margin_left = 12; s.content_margin_right = 12; b.add_theme_stylebox_override(e[0], s)
	for e in ["font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(e, Color("#1a1d1f"))
	if f.is_valid(): b.pressed.connect(f)
	return b
static func texto(t: String, s := 15) -> RichTextLabel:
	var l := RichTextLabel.new(); l.bbcode_enabled = true; l.fit_content = true; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.scroll_active = false; l.mouse_filter = Control.MOUSE_FILTER_PASS; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for q in ["normal_font_size", "bold_font_size"]: l.add_theme_font_size_override(q, s)
	l.add_theme_color_override("default_color", MEIO); l.text = t.replace("[", "[lb]").replace("\u0001", "[b][color=#f2efe6]").replace("\u0002", "[/color][/b]"); return l
static func painel(m := 12) -> PanelContainer: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", caixa(FUNDO, 10, m)); return p
static func coluna(sep := 8) -> VBoxContainer: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return v
static func linha(sep := 6) -> HBoxContainer: var v := HBoxContainer.new(); v.add_theme_constant_override("separation", sep); return v
static func fluxo() -> HFlowContainer: var v := HFlowContainer.new(); v.add_theme_constant_override("h_separation", 6); v.add_theme_constant_override("v_separation", 6); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return v
static func limpa(n: Node) -> void: for c in n.get_children(): n.remove_child(c); c.queue_free()

func _ready() -> void:
	layer = 2; esc = clampf(DisplayServer.screen_get_scale(), 1.0, 3.0); raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(raiz); no_jogo.mouse_filter = Control.MOUSE_FILTER_IGNORE; no_jogo.set_anchors_preset(Control.PRESET_FULL_RECT); raiz.add_child(no_jogo); no_jogo.visible = false
	get_window().size_changed.connect(ajusta); monta(); ajusta()
func ajusta() -> void:
	var s := Vector2(get_window().size); var e := clampf(minf(esc, minf(s.x / 1180.0, s.y / 680.0)), 0.6, 3.0); scale = Vector2.ONE * e; raiz.size = s / e; var h := raiz.size.y
	lado_r.custom_minimum_size = Vector2(350, maxf(200, h - 260)); ficha_r.custom_minimum_size.x = 330; _altura(ficha_r, ficha_v, h - 260)
func _altura(r: ScrollContainer, v: Control, mx: float) -> void: r.custom_minimum_size.y = minf(v.get_combined_minimum_size().y, mx)

func monta() -> void:
	topo = painel(9); topo.set_anchors_preset(Control.PRESET_TOP_WIDE); topo.offset_left = 12; topo.offset_right = -12; topo.offset_top = 10; no_jogo.add_child(topo); var l := linha(20); topo.add_child(l)
	var c1 := coluna(0); c1.size_flags_horizontal = Control.SIZE_FILL; nome = rot("", 18); data = rot("", 13, MEIO); c1.add_child(nome); c1.add_child(data); c1.custom_minimum_size.x = 210; l.add_child(c1)
	var num := []; for q in 3: var c := coluna(0); c.size_flags_horizontal = Control.SIZE_FILL; var v := rot("", 18); c.add_child(v); c.add_child(rot(["moradores", "contos", "apoio"][q], 13, MEIO)); c.custom_minimum_size.x = 84; l.add_child(c); num.append(v)
	pop = num[0]; din = num[1]; apo = num[2]
	bens = rot("", 14, MEIO); bens.size_flags_horizontal = Control.SIZE_EXPAND_FILL; bens.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; bens.clip_text = true; bens.mouse_filter = Control.MOUSE_FILTER_STOP; bens.tooltip_text = "Toque para abrir o armazém"; bens.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: pediu.emit("armazem", 0)); l.add_child(bens)
	for i in 4: var b := bot(["Pausa", "1×", "3×", "8×"][i], func(): pediu.emit("vel", [0, 1, 3, 8][i])); b.toggle_mode = true; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; vels.append(b); l.add_child(b)
	for q in [["Vista", "vista"], ["Menu", "menu"]]: var b := bot(q[0], func(): pediu.emit(q[1], 0)); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; l.add_child(b)
	# abas à esquerda e o painel que elas abrem
	var pa := painel(8); pa.position = Vector2(12, 78); no_jogo.add_child(pa); var va := coluna(5); pa.add_child(va)
	for q in ABAS: var b := bot(q[1], func(): abre_aba(q[0])); b.toggle_mode = true; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; va.add_child(b); abas[q[0]] = b
	lado = painel(); lado.position = Vector2(134, 78); lado.visible = false; no_jogo.add_child(lado); lado_r = rolo(); lado.add_child(lado_r); lado_v = coluna(7); lado_r.add_child(lado_v)
	# ferramentas
	var pb := coluna(8); pb.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); pb.grow_horizontal = Control.GROW_DIRECTION_BOTH; pb.grow_vertical = Control.GROW_DIRECTION_BEGIN; pb.offset_bottom = -12; pb.offset_top = -12; pb.mouse_filter = Control.MOUSE_FILTER_IGNORE; no_jogo.add_child(pb)
	dica = rot("", 15); dica.add_theme_stylebox_override("normal", caixa(Color(0.07, 0.09, 0.11, 0.80), 8, 8)); dica.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; dica.visible = false; pb.add_child(dica)
	band = painel(10); band.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; band.visible = false; pb.add_child(band); band_v = coluna(8); band_v.custom_minimum_size.x = 860; band.add_child(band_v)
	barra_b = painel(8); barra_b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; pb.add_child(barra_b); var lb := linha(); barra_b.add_child(lb)
	for q in FERR: var b := bot(q[1], func(): pediu.emit("ferr", q[0])); b.toggle_mode = true; b.custom_minimum_size = Vector2(104, 38); lb.add_child(b); ferr[q[0]] = b
	# ficha à direita
	ficha = painel(); ficha.set_anchors_preset(Control.PRESET_TOP_RIGHT); ficha.grow_horizontal = Control.GROW_DIRECTION_BEGIN; ficha.offset_right = -12; ficha.offset_left = -12; ficha.offset_top = 78; ficha.visible = false; no_jogo.add_child(ficha); ficha_r = rolo(); ficha.add_child(ficha_r); ficha_v = coluna(); ficha_r.add_child(ficha_v)
	recado = rot("", 16); recado.add_theme_stylebox_override("normal", caixa(Color(0.07, 0.09, 0.11, 0.92), 9, 12)); recado.set_anchors_preset(Control.PRESET_CENTER_TOP); recado.grow_horizontal = Control.GROW_DIRECTION_BOTH; recado.offset_top = 82; recado.visible = false; raiz.add_child(recado)
	vista = painel(14); vista.set_anchors_preset(Control.PRESET_TOP_RIGHT); vista.grow_horizontal = Control.GROW_DIRECTION_BEGIN; vista.offset_right = -12; vista.offset_left = -12; vista.offset_top = 78; vista.visible = false; raiz.add_child(vista); vista_v = coluna(10); vista_v.custom_minimum_size.x = 330; vista.add_child(vista_v)
	# janelas
	jan = ColorRect.new(); jan.color = Color(0.03, 0.05, 0.07, 0.55); jan.set_anchors_preset(Control.PRESET_FULL_RECT); jan.visible = false; raiz.add_child(jan); var ce := CenterContainer.new(); ce.set_anchors_preset(Control.PRESET_FULL_RECT); jan.add_child(ce); jan_c = PanelContainer.new(); jan_c.add_theme_stylebox_override("panel", caixa(Color("#141b20"), 12, 22)); ce.add_child(jan_c); jan_r = rolo(); jan_c.add_child(jan_r); jan_v = coluna(11); jan_r.add_child(jan_v)
func rolo() -> ScrollContainer: var r := ScrollContainer.new(); r.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; return r

func _process(dt: float) -> void:
	if t_rec > 0.0:
		t_rec -= dt; recado.modulate.a = clampf(t_rec * 2.0, 0.0, 1.0)
		if t_rec <= 0.0: recado.visible = false
func diz(t: String, seg := 5.0) -> void:
	var de := (190.0 if lado.visible else 0.0) - (180.0 if ficha.visible and no_jogo.visible else 0.0); recado.offset_left = de; recado.offset_right = de; recado.text = t; recado.modulate.a = 1.0; recado.visible = t != ""; recado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if t.length() > 90 else TextServer.AUTOWRAP_OFF; recado.custom_minimum_size.x = 620 if t.length() > 90 else 0; recado.reset_size(); t_rec = seg

# ---------------------------------------------------------------- textos e botões que vêm das regras
func enche(v: VBoxContainer, m: Dictionary, onde: String, larg := false) -> void:
	var f: Container = null; var bt: Array = m.get("bt", [])
	for q in m.get("it", []):
		if q.has("x"): f = null; v.add_child(texto(q.x)); continue
		var b: Dictionary = bt[int(q.b)]; var ds: Dictionary = b.ds; var grande: bool = str(b.d).length() > 34 or larg or str(b.t).length() > 44
		if grande: f = null
		var n := bot("", func(): tocou.emit(onde, ds)); n.disabled = b.off > 0; n.toggle_mode = b.on > 0; n.button_pressed = b.on > 0
		if grande: v.add_child(n); n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			if f == null: f = fluxo(); v.add_child(f)
			f.add_child(n)
		dentro(n, b, grande)
func dentro(n: Button, b: Dictionary, grande: bool) -> void: # nome em cima, explicação embaixo
	var c := Color("#1a1d1f") if b.on > 0 else (CLARO if not b.off > 0 else Color("#8c989e"))
	if str(b.d) == "" and not b.has("c"): n.text = b.t; if grande: n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; n.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if n.text != "": return
	var mg := MarginContainer.new(); for q in ["left", "right"]: mg.add_theme_constant_override("margin_" + q, 12)
	for q in ["top", "bottom"]: mg.add_theme_constant_override("margin_" + q, 7)
	mg.mouse_filter = Control.MOUSE_FILTER_IGNORE; mg.set_anchors_preset(Control.PRESET_FULL_RECT); var v := coluna(1); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; mg.add_child(v); var l := linha(8); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(l); var t := rot(b.t, 15, c); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_child(t)
	if b.has("c"): l.add_child(rot(b.c, 13, OURO if not b.on > 0 else c))
	if str(b.d) != "": var d := rot(b.d, 13, Color(c, 0.78)); d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if grande else TextServer.AUTOWRAP_OFF; v.add_child(d)
	n.add_child(mg); var aj := func(): n.custom_minimum_size = Vector2(0 if grande else mg.get_combined_minimum_size().x, mg.get_combined_minimum_size().y)
	mg.minimum_size_changed.connect(aj); mg.resized.connect(aj); aj.call()

func mil(n: float) -> String:
	var s := str(absi(int(n))); var o := ""
	while s.length() > 3: o = "." + s.right(3) + o; s = s.left(-3)
	return ("−" if n < 0 else "") + s + o
func estado(m: Dictionary) -> void:
	nome.text = m.nome; data.text = "%s de %d" % [m.mes, m.ano]; pop.text = mil(m.pop); din.text = "%s (%s%s)" % [mil(m.din), "+" if m.net >= 0 else "−", mil(absf(m.net))]; din.add_theme_color_override("font_color", CLARO if m.din >= 0 else Color("#ee8a70")); apo.text = "%d%%" % m.ap; apo.add_theme_color_override("font_color", CLARO if m.ap >= 40 else Color("#ee8a70"))
	var b := []; for k in m.est: if BENS.has(k) and (m.est[k] > 0 or k in ["ali", "mad", "ped"]): b.append("%s %s" % [BENS[k], mil(m.est[k])])
	bens.text = "    ".join(b)
func velocidade(v: int) -> void: for i in 4: vels[i].set_pressed_no_signal([0, 1, 3, 8][i] == v)

func abre_aba(k: String) -> void:
	if aba == k: fecha_aba(); return
	aba = k; lado_r.scroll_vertical = 0; for q in abas: abas[q].set_pressed_no_signal(q == k)
	pediu.emit("aba", k)
func fecha_aba() -> void: aba = ""; lado.visible = false; for q in abas: abas[q].set_pressed_no_signal(false)
func mostra_lado(m: Dictionary) -> void:
	if aba == "": return
	var y := lado_r.scroll_vertical; aba = m.g; for q in abas: abas[q].set_pressed_no_signal(q == aba)
	limpa(lado_v)
	for s in m.s:
		if s.tt != "": lado_v.add_child(rot(s.tt, 18))
		enche(lado_v, s, "lado")
	lado.visible = true; await get_tree().process_frame; lado_r.scroll_vertical = y

var curta := false; var ult_band := {}
func encolhe(sim: bool) -> void: # bandeja recolhida: só o que foi escolhido, com "Trocar"
	if ult_band.is_empty() or curta == sim: return
	curta = sim; bandeja(ult_band)
func bandeja(m: Dictionary) -> void:
	ult_band = m; band_v.custom_minimum_size.x = 0 if curta else 860
	if curta and not m.bt.is_empty():
		for q in ferr: ferr[q].set_pressed_no_signal(q == m.f)
		limpa(band_v); band.visible = true; var l := linha(8); band_v.add_child(l); var n := []
		for b in m.bt: if b.on > 0 and not b.ds.has("c"): n.append(b.t)
		var r := rot(" ".join(n) if n.size() < 3 else ", ".join(n), 16); r.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_child(r); l.add_child(bot("Trocar", func(): encolhe(false))); l.add_child(bot("Fechar", func(): pediu.emit("ferr", "ver"))); band.reset_size(); pista(m.dica); return
	for q in ferr: ferr[q].set_pressed_no_signal(q == m.f)
	limpa(band_v); band.visible = not m.bt.is_empty()
	if m.f == "obra": # categorias em cima, construções embaixo
		var c := fluxo(); var o := fluxo(); band_v.add_child(c); band_v.add_child(HSeparator.new()); band_v.add_child(o)
		for b in m.bt:
			var ds: Dictionary = b.ds; var n := bot("", func(): tocou.emit("bandeja", ds)); n.disabled = b.off > 0; n.toggle_mode = b.on > 0; n.button_pressed = b.on > 0
			if ds.has("c"): c.add_child(n); b.d = ""
			else: o.add_child(n)
			dentro(n, b, false)
	else: enche(band_v, m, "bandeja")
	band.reset_size(); pista(m.dica)
func pista(t: String, ruim := false) -> void: dica.text = t; dica.visible = t != ""; dica.add_theme_color_override("font_color", Color("#ffa58c") if ruim else CLARO)

func mostra_ficha(m: Dictionary) -> void:
	limpa(ficha_v); ficha.visible = not m.get("it", []).is_empty()
	if not ficha.visible: return
	var c := linha(); var s := Control.new(); s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; c.add_child(s); c.add_child(bot("Fechar", func(): pediu.emit("fecha_ficha", 0))); enche(ficha_v, m, "ficha")
	if m.get("podeHs", 0): ficha_v.add_child(HSeparator.new()); ficha_v.add_child(texto("\u0001Prédio histórico.\u0002 Não será substituído com o passar dos anos." if m.hs else "Prédio comum. Com o passar dos anos, pode dar lugar a outro.", 14)); ficha_v.add_child(bot("Retirar a proteção" if m.hs else "Marcar como histórico", func(): pediu.emit("historico", m.id), "#5a4420"))
	ficha_v.add_child(c); for k in 2: await get_tree().process_frame; _altura(ficha_r, ficha_v, raiz.size.y - 260)
	ficha.reset_size()

func janela(m: Dictionary) -> void: # vazio fecha
	var ch := JSON.stringify(m); if ch == ult_jan: return
	ult_jan = ch; limpa(jan_v); jan.visible = not m.is_empty()
	if m.is_empty(): return
	jan_v.add_child(rot(m.tit, 26)); if str(m.get("sub", "")) != "": jan_v.add_child(texto(m.sub, 16))
	enche(jan_v, m, "janela", m.bt.size() <= 6 and m.bt.any(func(b): return str(b.d) != ""))
	if m.get("fecha", true): var l := linha(); l.alignment = BoxContainer.ALIGNMENT_END; l.add_child(bot("Fechar", func(): pediu.emit("fecha_janela", 0))); jan_v.add_child(l)
	_mede_jan()
func _mede_jan() -> void:
	jan_r.scroll_vertical = 0; jan_r.custom_minimum_size = Vector2(minf(640, raiz.size.x - 80), 100); for k in 2: await get_tree().process_frame; _altura(jan_r, jan_v, raiz.size.y - 110)
func pergunta(t: String, x: String, l: Array) -> void: # janela própria do jogo: l = [[texto, função], ...]
	ult_jan = "própria"; limpa(jan_v); jan.visible = true; jan_v.add_child(rot(t, 26)); if x != "": jan_v.add_child(texto(x, 16))
	var f := linha(8); jan_v.add_child(f); for q in l: f.add_child(bot(q[0], q[1]))
	_mede_jan()
func fecha_janela() -> void: ult_jan = ""; jan.visible = false

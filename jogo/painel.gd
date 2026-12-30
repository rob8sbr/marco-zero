class_name Painel
extends CanvasLayer
## Tudo o que aparece por cima do mapa. Não conhece regra nenhuma: mostra o que chega e avisa o que foi tocado.
signal tocou(onde: String, ds: Dictionary)
signal pediu(o: String, v: Variant)
const FUNDO := Color(0.063, 0.106, 0.110, 0.93)
const FUNDO2 := Color("#1d3033")
const CLARO := Color("#f4eedf")
const MEIO := Color("#aebdb8")
const OURO := Color("#dba84b")
const RUIM := Color("#f09477")
const TINTA := Color("#17211f")
const ABAS := [["cid", "Cidade"], ["orc", "Tesouro"], ["com", "Comércio"], ["lei", "Leis"], ["opo", "Oposição"], ["evo", "Evolução"], ["cro", "Crônica"]]
const LARGA := 960.0
const FERR := [["ver", "Ver"], ["via", "Ruas"], ["zona", "Zonas"], ["obra", "Construir"], ["expl", "Explorar"], ["dest", "Destruir"]]
const BENS := {"ali": "Alimento", "mad": "Madeira", "ped": "Pedra", "arg": "Tijolo e telha", "fer": "Ferro", "car": "Carvão", "aco": "Aço", "que": "Querosene", "tec": "Tecidos"}
var raiz := Control.new(); var esc := 1.0; var topo: PanelContainer; var nome: Label; var data: Label; var pop: Label; var din: Label; var apo: Label; var bens: HBoxContainer; var bens_v := {}; var marco_b: Button; var marco_t: Label; var marco_p: ProgressBar; var vels := []; var lado: PanelContainer; var lado_v: VBoxContainer; var lado_r: ScrollContainer; var abas := {}; var aba := ""; var ferr := {}; var band: PanelContainer; var band_v: VBoxContainer; var dica: Label; var ficha: PanelContainer; var ficha_v: VBoxContainer; var ficha_r: ScrollContainer; var jan: Control; var jan_v: VBoxContainer; var jan_r: ScrollContainer; var jan_c: PanelContainer; var recado: Label; var t_rec := 0.0; var vista: PanelContainer; var vista_v: VBoxContainer; var graf: PanelContainer; var graf_v: VBoxContainer; var no_jogo := Control.new(); var fps: Label; var tela: Control; var barra_b: PanelContainer; var ult_jan := ""

static var fonte := {}
static func letra(q: String) -> Font:
	if not fonte.has(q): fonte[q] = load("res://interface/%s.woff2" % q)
	return fonte[q]
static func caixa(c: Color, r := 8, m := 10) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_content_margin_all(m); s.anti_aliasing_size = 0.6; return s
static func moldura(c: Color, r := 10, m := 12) -> StyleBoxFlat: var s := caixa(c, r, m); s.set_border_width_all(1); s.border_color = Color(0.86, 0.72, 0.45, 0.20); s.shadow_color = Color(0, 0, 0, 0.30); s.shadow_size = 10; s.shadow_offset = Vector2(0, 3); return s
static func rot(t: String, s := 15, c := CLARO) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", s + 1 if s < 20 else s + 2); l.add_theme_color_override("font_color", c)
	if s >= 20: l.add_theme_font_override("font", letra("titulo"))
	return l
static func ico(n: String, t := 20.0, c := CLARO) -> TextureRect:
	var i := TextureRect.new(); i.custom_minimum_size = Vector2(t, t); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.modulate = c; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; i.size_flags_vertical = Control.SIZE_SHRINK_CENTER; i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var p := "res://interface/icones/%s.png" % n; if ResourceLoader.exists(p): i.texture = load(p)
	return i
static func veste(b: Button, cor: Color, r := 7) -> void: # as cinco caras de um botão
	for e in [["normal", cor], ["hover", cor.lerp(Color("#5c8078"), 0.45) if cor.a > 0.3 else Color(1, 1, 1, 0.10)], ["pressed", OURO], ["hover_pressed", OURO.lightened(0.1)], ["disabled", Color(cor, cor.a * 0.45)]]: var s := caixa(e[1], r, 7); s.content_margin_left = 13; s.content_margin_right = 13; b.add_theme_stylebox_override(e[0], s)
static func bot(t: String, f: Callable, cor := "#24393c") -> Button:
	var b := Button.new(); b.text = t; b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_size_override("font_size", 16); b.add_theme_color_override("font_color", CLARO); b.add_theme_color_override("font_hover_color", Color.WHITE); b.add_theme_color_override("font_disabled_color", Color("#7d8d89")); veste(b, Color(cor))
	for e in ["font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(e, TINTA)
	if f.is_valid(): b.pressed.connect(f)
	b.pressed.connect(func(): if is_instance_valid(b) and b.is_inside_tree(): b.release_focus())
	return b
static func bot_ico(i: String, t: String, f: Callable, tam: Vector2, vert := true, cor := Color(0, 0, 0, 0), ti := 24.0, tl := 12) -> Button: # botão com desenho e nome
	var b := bot("", f); b.custom_minimum_size = tam; veste(b, cor); var q: BoxContainer = VBoxContainer.new() if vert else HBoxContainer.new(); q.add_theme_constant_override("separation", 1 if vert else 10); q.alignment = BoxContainer.ALIGNMENT_CENTER if vert else BoxContainer.ALIGNMENT_BEGIN; q.set_anchors_preset(Control.PRESET_FULL_RECT); q.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not vert: q.offset_left = 14; q.offset_right = -12
	b.add_child(q); var im := ico(i, ti); q.add_child(im); var l := rot(t, tl) if t != "" else null
	if l: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if vert else HORIZONTAL_ALIGNMENT_LEFT; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; q.add_child(l)
	b.set_meta("im", im)
	if l: b.set_meta("l", l)
	b.toggled.connect(func(_x): tinge(b)); return b
static func tinge(b: Button) -> void: var c := TINTA if b.button_pressed and b.toggle_mode else CLARO; b.get_meta("im").modulate = c; if b.has_meta("l"): b.get_meta("l").add_theme_color_override("font_color", c)
static func aperta(b: Button, x: bool) -> void:
	b.set_pressed_no_signal(x)
	if b.has_meta("im"): tinge(b)
static func texto(t: String, s := 15) -> RichTextLabel:
	var l := RichTextLabel.new(); l.bbcode_enabled = true; l.fit_content = true; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.scroll_active = false; l.mouse_filter = Control.MOUSE_FILTER_PASS; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for q in ["normal_font_size", "bold_font_size"]: l.add_theme_font_size_override(q, s + 1)
	l.add_theme_font_override("bold_font", letra("sans700")); l.add_theme_constant_override("line_separation", 1)
	l.add_theme_color_override("default_color", MEIO); l.text = t.replace("[", "[lb]").replace("\u0001", "[b][color=#f4eedf]").replace("\u0002", "[/color][/b]"); return l
static func painel(m := 12) -> PanelContainer: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", moldura(FUNDO, 10, m)); return p
static func tema() -> Theme:
	var t := Theme.new(); t.default_font = letra("sans500"); t.default_font_size = 16; var tr := caixa(Color(1, 1, 1, 0.05), 4, 0); tr.content_margin_left = 4; tr.content_margin_right = 4
	t.set_stylebox("scroll", "VScrollBar", tr); for q in [["grabber", 0.22], ["grabber_highlight", 0.4], ["grabber_pressed", 0.5]]: t.set_stylebox(q[0], "VScrollBar", caixa(Color(0.96, 0.9, 0.78, q[1]), 4, 0)); t.set_stylebox(q[0], "HScrollBar", caixa(Color(0.96, 0.9, 0.78, q[1]), 4, 0))
	var th := caixa(Color(1, 1, 1, 0.05), 4, 0); th.content_margin_top = 3; th.content_margin_bottom = 3; t.set_stylebox("scroll", "HScrollBar", th); t.set_stylebox("panel", "TooltipPanel", moldura(Color("#101a1b"), 6, 9)); t.set_color("font_color", "TooltipLabel", CLARO); t.set_font_size("font_size", "TooltipLabel", 15)
	var le := caixa(Color("#0d1617"), 7, 9); le.set_border_width_all(1); le.border_color = Color(OURO, 0.35); t.set_stylebox("normal", "LineEdit", le); var lf := le.duplicate(); lf.border_color = OURO; t.set_stylebox("focus", "LineEdit", lf); t.set_color("font_color", "LineEdit", CLARO)
	var sl := caixa(Color(1, 1, 1, 0.12), 3, 0); sl.content_margin_top = 3; sl.content_margin_bottom = 3; t.set_stylebox("slider", "HSlider", sl); var sg := caixa(OURO, 3, 0); sg.content_margin_top = 3; sg.content_margin_bottom = 3; t.set_stylebox("grabber_area", "HSlider", sg); t.set_stylebox("grabber_area_highlight", "HSlider", sg)
	var ln := StyleBoxLine.new(); ln.color = Color(OURO, 0.22); ln.thickness = 1; t.set_stylebox("separator", "HSeparator", ln); return t
static func coluna(sep := 8) -> VBoxContainer: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return v
static func linha(sep := 6) -> HBoxContainer: var v := HBoxContainer.new(); v.add_theme_constant_override("separation", sep); return v
static func fluxo() -> HFlowContainer: var v := HFlowContainer.new(); v.add_theme_constant_override("h_separation", 6); v.add_theme_constant_override("v_separation", 6); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return v
static func limpa(n: Node) -> void: for c in n.get_children(): n.remove_child(c); c.queue_free()

func _ready() -> void:
	layer = 2; esc = clampf(DisplayServer.screen_get_scale(), 1.0, 3.0); raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.theme = tema(); add_child(raiz); no_jogo.mouse_filter = Control.MOUSE_FILTER_IGNORE; no_jogo.set_anchors_preset(Control.PRESET_FULL_RECT); raiz.add_child(no_jogo); no_jogo.visible = false
	get_window().size_changed.connect(ajusta); monta(); ajusta()
func ajusta() -> void:
	var s := Vector2(get_window().size); var e := clampf(minf(esc, minf(s.x / 1180.0, s.y / 680.0)), 0.6, 3.0); scale = Vector2.ONE * e; raiz.size = s / e; var h := raiz.size.y
	lado_r.custom_minimum_size = Vector2(370, maxf(200, h - 250)); ficha_r.custom_minimum_size.x = 350; _altura(ficha_r, ficha_v, h - 260)
func _altura(r: ScrollContainer, v: Control, mx: float) -> void: r.custom_minimum_size.y = minf(v.get_combined_minimum_size().y, mx)

func monta() -> void:
	topo = painel(0); topo.set_anchors_preset(Control.PRESET_TOP_WIDE); topo.offset_left = 12; topo.offset_right = -12; topo.offset_top = 10; var st: StyleBoxFlat = topo.get_theme_stylebox("panel"); st.content_margin_left = 16; st.content_margin_right = 8; st.content_margin_top = 5; st.content_margin_bottom = 5; no_jogo.add_child(topo); var l := linha(16); topo.add_child(l)
	var c1 := coluna(-3); c1.size_flags_horizontal = Control.SIZE_FILL; c1.alignment = BoxContainer.ALIGNMENT_CENTER; nome = rot("", 20); data = rot("", 13, MEIO); c1.add_child(nome); c1.add_child(data); l.add_child(c1)
	marco_b = bot("", func(): pediu.emit("praca", 0)); marco_b.custom_minimum_size = Vector2(158, 46); marco_b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; l.add_child(marco_b); var mq := linha(9); mq.set_anchors_preset(Control.PRESET_FULL_RECT); mq.offset_left = 10; mq.offset_right = -10; mq.mouse_filter = Control.MOUSE_FILTER_IGNORE; marco_b.add_child(mq); mq.add_child(ico("marco", 24, OURO)); var mv := coluna(2); mv.alignment = BoxContainer.ALIGNMENT_CENTER; mv.mouse_filter = Control.MOUSE_FILTER_IGNORE; mq.add_child(mv); marco_t = rot("", 14); mv.add_child(marco_t)
	marco_p = ProgressBar.new(); marco_p.show_percentage = false; marco_p.custom_minimum_size.y = 5; marco_p.mouse_filter = Control.MOUSE_FILTER_IGNORE; marco_p.add_theme_stylebox_override("background", caixa(Color(1, 1, 1, 0.14), 3, 0)); marco_p.add_theme_stylebox_override("fill", caixa(OURO, 3, 0)); mv.add_child(marco_p)
	var num := []; for q in 3: var g := linha(7); g.size_flags_vertical = Control.SIZE_SHRINK_CENTER; g.mouse_filter = Control.MOUSE_FILTER_STOP; g.tooltip_text = ["Moradores", "Contos no tesouro e saldo por trimestre", "Apoio do povo ao governo"][q]; g.add_child(ico(["gente", "contos", "apoio"][q], 22, OURO)); var v := rot("", 18); g.add_child(v); l.add_child(g); num.append(v)
	pop = num[0]; din = num[1]; apo = num[2]; var sv := VSeparator.new(); sv.modulate.a = 0.25; l.add_child(sv)
	bens = linha(13); bens.size_flags_horizontal = Control.SIZE_EXPAND_FILL; bens.clip_contents = true; bens.mouse_filter = Control.MOUSE_FILTER_STOP; bens.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: pediu.emit("armazem", 0)); var cb := Control.new(); cb.clip_contents = true; cb.mouse_filter = Control.MOUSE_FILTER_PASS; cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; bens.set_anchors_preset(Control.PRESET_FULL_RECT); cb.add_child(bens); l.add_child(cb)
	for k in BENS: var g := linha(4); g.tooltip_text = BENS[k] + ". Toque para abrir o armazém."; g.mouse_filter = Control.MOUSE_FILTER_PASS; g.size_flags_vertical = Control.SIZE_SHRINK_CENTER; g.add_child(ico(k, 17, MEIO)); var v := rot("", 15); g.add_child(v); g.visible = false; bens.add_child(g); bens_v[k] = [g, v]
	var vl := linha(2); vl.size_flags_vertical = Control.SIZE_SHRINK_CENTER; l.add_child(vl)
	for i in 4: var b := bot_ico(["pausa", "v1"][i], "", func(): pediu.emit("vel", [0, 1, 3, 8][i]), Vector2(38, 38), true, Color(0, 0, 0, 0), 18.0) if i < 2 else bot(["", "", "3×", "8×"][i], func(): pediu.emit("vel", [0, 1, 3, 8][i]), "#00000000"); b.tooltip_text = ["Pausa (espaço)", "Velocidade normal (1)", "Três vezes mais rápido (2)", "Oito vezes mais rápido (3)"][i]; b.toggle_mode = true; vels.append(b); vl.add_child(b)
	for q in [["vista", "Hora, tempo, som e gráficos"], ["menu", "Salvar, gráficos, som e sair"]]: var b := bot_ico(q[0], "", func(): pediu.emit(q[0], 0), Vector2(38, 38), true, Color(0, 0, 0, 0), 20.0); b.tooltip_text = q[1]; vl.add_child(b)
	# abas à esquerda e o painel que elas abrem
	var pa := painel(5); pa.position = Vector2(12, 82); no_jogo.add_child(pa); var va := coluna(2); pa.add_child(va)
	for q in ABAS: var b := bot_ico("aba_" + q[0], q[1], func(): abre_aba(q[0]), Vector2(74, 54)); b.toggle_mode = true; va.add_child(b); abas[q[0]] = b
	lado = painel(16); lado.position = Vector2(104, 82); lado.visible = false; no_jogo.add_child(lado); lado_r = rolo(); lado.add_child(lado_r); lado_v = coluna(8); lado_r.add_child(lado_v)
	# ferramentas
	var pb := coluna(8); pb.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); pb.grow_horizontal = Control.GROW_DIRECTION_BOTH; pb.grow_vertical = Control.GROW_DIRECTION_BEGIN; pb.offset_bottom = -12; pb.offset_top = -12; pb.mouse_filter = Control.MOUSE_FILTER_IGNORE; no_jogo.add_child(pb)
	dica = rot("", 15); dica.add_theme_stylebox_override("normal", caixa(Color(FUNDO, 0.82), 8, 8)); dica.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; dica.visible = false; pb.add_child(dica)
	band = painel(12); band.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; band.visible = false; pb.add_child(band); band_v = coluna(10); band_v.custom_minimum_size.x = LARGA; band.add_child(band_v)
	barra_b = painel(5); barra_b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; pb.add_child(barra_b); var lb := linha(3); barra_b.add_child(lb)
	for q in FERR: var b := bot_ico(q[0], q[1], func(): pediu.emit("ferr", q[0]), Vector2(88, 58), true, Color(0, 0, 0, 0), 26.0, 14); b.toggle_mode = true; lb.add_child(b); ferr[q[0]] = b
	# ficha à direita
	ficha = painel(16); ficha.set_anchors_preset(Control.PRESET_TOP_RIGHT); ficha.grow_horizontal = Control.GROW_DIRECTION_BEGIN; ficha.offset_right = -12; ficha.offset_left = -12; ficha.offset_top = 82; ficha.visible = false; no_jogo.add_child(ficha); ficha_r = rolo(); ficha.add_child(ficha_r); ficha_v = coluna(); ficha_r.add_child(ficha_v)
	recado = rot("", 16); recado.add_theme_stylebox_override("normal", moldura(FUNDO, 9, 12)); recado.set_anchors_preset(Control.PRESET_CENTER_TOP); recado.grow_horizontal = Control.GROW_DIRECTION_BOTH; recado.offset_top = 86; recado.visible = false; raiz.add_child(recado)
	vista = painel(18); vista.set_anchors_preset(Control.PRESET_TOP_RIGHT); vista.grow_horizontal = Control.GROW_DIRECTION_BEGIN; vista.offset_right = -12; vista.offset_left = -12; vista.offset_top = 82; vista.visible = false; raiz.add_child(vista); vista_v = coluna(10); vista_v.custom_minimum_size.x = 330; vista.add_child(vista_v)
	graf = painel(18); graf.set_anchors_preset(Control.PRESET_TOP_RIGHT); graf.grow_horizontal = Control.GROW_DIRECTION_BEGIN; graf.offset_right = -12; graf.offset_left = -12; graf.offset_top = 82; graf.visible = false; raiz.add_child(graf); graf_v = coluna(10); graf_v.custom_minimum_size.x = 400; graf.add_child(graf_v)
	# janelas
	jan = ColorRect.new(); jan.color = Color(0.02, 0.05, 0.05, 0.62); jan.set_anchors_preset(Control.PRESET_FULL_RECT); jan.visible = false; raiz.add_child(jan); var ce := CenterContainer.new(); ce.set_anchors_preset(Control.PRESET_FULL_RECT); jan.add_child(ce); jan_c = PanelContainer.new(); jan_c.add_theme_stylebox_override("panel", moldura(Color("#15211f"), 14, 28)); ce.add_child(jan_c); jan_r = rolo(); jan_c.add_child(jan_r); jan_v = coluna(11); jan_r.add_child(jan_v)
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
		if q.has("x"): f = null; _paragrafo(v, q.x, onde); continue
		if q.has("l"): # o que falta e o que já está pronto
			f = null; var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 5); v.add_child(g)
			for c in q.l: var li := linha(7); li.size_flags_horizontal = Control.SIZE_EXPAND_FILL; li.add_child(ico("certo" if c[0] > 0 else "falta", 18, Color("#8fc27a") if c[0] > 0 else Color("#7d8d89"))); li.add_child(rot(c[1], 15, CLARO if c[0] > 0 else MEIO)); g.add_child(li)
			continue
		var b: Dictionary = bt[int(q.b)]; var ds: Dictionary = b.ds; var grande: bool = str(b.d).length() > 34 or larg or str(b.t).length() > 44
		if grande: f = null
		var n := bot("", func(): tocou.emit(onde, ds)); n.disabled = b.off > 0; n.toggle_mode = b.on > 0; n.button_pressed = b.on > 0
		if grande: v.add_child(n); n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			if f == null: f = fluxo(); v.add_child(f)
			f.add_child(n)
		dentro(n, b, grande)
func _paragrafo(v: VBoxContainer, t: String, onde: String) -> void: # na ficha, o primeiro trecho em destaque vira título
	if onde == "ficha" and v.get_child_count() == 0 and t.begins_with("\u0001"):
		var p := t.find("\u0002"); var h := rot(t.substr(1, p - 1), 22); h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(h); t = t.substr(p + 1).strip_edges(); if t == "": return
	v.add_child(texto(t))
func dentro(n: Button, b: Dictionary, grande: bool) -> void: # nome em cima, explicação embaixo
	var c := TINTA if b.on > 0 else (CLARO if not b.off > 0 else Color("#8a9995"))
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
	nome.text = m.nome; data.text = "%s de %d" % [m.mes, m.ano]; pop.text = mil(m.pop); din.text = "%s  %s%s" % [mil(m.din), "+" if m.net >= 0 else "−", mil(absf(m.net))]; din.add_theme_color_override("font_color", CLARO if m.din >= 0 else RUIM); apo.text = "%d%%" % m.ap; apo.add_theme_color_override("font_color", CLARO if m.ap >= 40 else RUIM)
	if m.has("ep"): marco_t.text = m.ep.ep; marco_p.visible = m.ep.de > 0; marco_p.max_value = maxf(1, m.ep.de); marco_p.value = m.ep.ok; marco_b.visible = bool(m.fund); marco_b.tooltip_text = "Marco zero: %s." % str(m.ep.nome).to_lower() + ("" if m.ep.prox == "" else "\n%d de %d condições para a época “%s”." % [m.ep.ok, m.ep.de, m.ep.prox])
	for k in bens_v: var q: float = m.est.get(k, 0); bens_v[k][0].visible = q > 0 or k in ["ali", "mad", "ped"]; bens_v[k][1].text = mil(q); bens_v[k][1].add_theme_color_override("font_color", RUIM if q <= 0 else CLARO)
func velocidade(v: int) -> void: for i in 4: aperta(vels[i], [0, 1, 3, 8][i] == v)

func abre_aba(k: String) -> void:
	if aba == k: fecha_aba(); return
	aba = k; lado_r.scroll_vertical = 0; for q in abas: aperta(abas[q], q == k)
	if ult_band.get("f", "ver") != "ver": pediu.emit("ferr", "ver")
	pediu.emit("aba", k)
func fecha_aba() -> void: aba = ""; lado.visible = false; for q in abas: aperta(abas[q], false)
func mostra_lado(m: Dictionary) -> void:
	if aba == "": return
	var y := lado_r.scroll_vertical; aba = m.g; for q in abas: aperta(abas[q], q == aba)
	limpa(lado_v)
	for s in m.s:
		if s.tt != "": lado_v.add_child(rot(s.tt, 20))
		enche(lado_v, s, "lado")
	lado.visible = true; await get_tree().process_frame; lado_r.scroll_vertical = y

var curta := false; var ult_band := {}
func encolhe(sim: bool) -> void: # bandeja recolhida: só o que foi escolhido, com "Trocar"
	if ult_band.is_empty() or curta == sim: return
	curta = sim; bandeja(ult_band)
const ICO_Z := {"1": "casa", "2": "loja", "6": "fabrica", "3": "planta", "v": "mata", "7": "cruz", "8": "limpar", "0": "limpar"}
const ICO_S := {"terra": "trilha", "calc": "ped", "asf": "via", "luz": "luz", "esg": "cano", "agu": "que", "tudo": "dest", "vias": "via", "predios": "casa", "mata": "mata", "bat": "binoculo", "gra": "mochila", "ent": "montes", "can": "barco"}
func bandeja(m: Dictionary) -> void:
	for q in ferr: aperta(ferr[q], q == m.f)
	if m.f != "ver": ficha.visible = false; if aba != "": fecha_aba()
	var pos := 0; var velha: Node = band_v.get_node_or_null("rolo"); if velha and not ult_band.is_empty() and ult_band.get("cat") == m.cat: pos = velha.scroll_horizontal
	ult_band = m; band_v.custom_minimum_size.x = 0.0 if curta or m.f != "obra" else minf(LARGA, raiz.size.x - 40.0); limpa(band_v); band.visible = not m.bt.is_empty(); pista(m.dica)
	if not band.visible: return
	if curta:
		var l := linha(10); band_v.add_child(l); var n := []; var img := ""
		for b in m.bt: if b.on > 0 and not b.ds.has("c"): n.append(b.t); if img == "": img = str(b.ds.get("s", "z" + str(b.ds.get("z1", ""))))
		if img in ICO_S: l.add_child(ico(ICO_S[img], 24, OURO))
		elif img.begins_with("z") and ICO_Z.has(img.substr(1)): l.add_child(ico(ICO_Z[img.substr(1)], 24, OURO))
		elif img != "": var f := _foto(img, Vector2(76, 48)); if f: l.add_child(f)
		l.add_child(rot(" ".join(n) if n.size() < 3 else ", ".join(n), 18)); l.add_child(bot("Trocar", func(): encolhe(false))); l.add_child(bot("Fechar", func(): pediu.emit("ferr", "ver"))); band.reset_size(); return
	if m.f == "obra":
		var c := linha(2); band_v.add_child(c); var r := ScrollContainer.new(); r.name = "rolo"; r.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; r.custom_minimum_size.y = 172; band_v.add_child(r); var o := linha(8); r.add_child(o); var nc: int = m.bt.filter(func(b): return b.ds.has("c")).size(); var lg := (band_v.custom_minimum_size.x - 2.0 * nc) / nc
		for b in m.bt:
			var ds: Dictionary = b.ds
			if ds.has("c"): var n := bot_ico(ds.c, _curto(b.t), func(): tocou.emit("bandeja", ds), Vector2(lg, 48), true, Color(0, 0, 0, 0), 20.0, 11); n.toggle_mode = true; n.tooltip_text = b.t; c.add_child(n); aperta(n, b.on > 0); n.get_meta("l").clip_text = true
			else: o.add_child(cartao(b, ds))
		band.reset_size(); await get_tree().process_frame; if is_instance_valid(r): r.scroll_horizontal = pos
		return
	var f: HBoxContainer = linha(6); band_v.add_child(f)
	for q in m.it: # ruas, zonas, destruir, explorar: blocos com desenho
		if q.has("x"):
			if m.f == "via": continue
			if m.f == "expl": var t := rot(q.x, 14, MEIO); t.size_flags_vertical = Control.SIZE_SHRINK_CENTER; f.add_child(t); continue
			f = linha(6); band_v.add_child(f); var t := rot(q.x, 15, MEIO); t.size_flags_vertical = Control.SIZE_SHRINK_CENTER; f.add_child(t); continue
		var b: Dictionary = m.bt[int(q.b)]; var ds: Dictionary = b.ds; var ic: String = ICO_Z.get(str(ds.z1), "zona") if ds.has("z1") else ICO_S.get(str(ds.get("s", "")), ""); var n: Button
		if ic != "": n = _bloco(b, ds, ic, m.f)
		else: n = bot("", func(): tocou.emit("bandeja", ds)); n.disabled = b.off > 0; n.toggle_mode = b.on > 0; n.button_pressed = b.on > 0; dentro(n, b, false); n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		f.add_child(n)
	band.reset_size()
static func _curto(t: String) -> String: return {"Primeiros passos": "Início", "Ensino e cultura": "Ensino", "Cheias e secas": "Águas"}.get(t, t)
static func _foto(k: String, t: Vector2) -> Control:
	var p := "res://interface/obras/%s.jpg" % {"pal": "forte", "": "fazenda"}.get(k, k); if not ResourceLoader.exists(p): return null
	var i := TextureRect.new(); i.texture = load(p); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; i.custom_minimum_size = t; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; return i
func _bloco(b: Dictionary, ds: Dictionary, ic: String, f: String) -> Button:
	var n := bot("", func(): tocou.emit("bandeja", ds)); n.toggle_mode = b.on > 0; n.button_pressed = b.on > 0; n.disabled = b.off > 0; var c := TINTA if b.on > 0 else (CLARO if not b.off > 0 else Color("#7d8d89")); var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 0); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; n.add_child(v)
	v.add_child(ico("cadeado" if b.off > 0 else ic, 26, c)); var t := rot(b.t, 15, c); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t); var x := str(b.d); n.tooltip_text = x; var w := 118.0
	if x != "" and f != "zona": var e := rot(x.get_slice(";", 0) if f != "expl" else x.get_slice(" e ", 0), 12, Color(c, 0.8)); e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; e.max_lines_visible = 2; e.custom_minimum_size.x = 134; v.add_child(e); w = 146.0
	n.custom_minimum_size = Vector2(w, 66 if f == "zona" else 92); return n
func cartao(b: Dictionary, ds: Dictionary) -> Button: # uma construção: foto, nome e preço
	var n := bot("", func(): tocou.emit("bandeja", ds)); n.disabled = b.off > 0; n.toggle_mode = b.on > 0; n.button_pressed = b.on > 0; n.custom_minimum_size = Vector2(150, 158); n.clip_contents = true; var c := TINTA if b.on > 0 else (CLARO if not b.off > 0 else Color("#93a19d")); var v := coluna(3); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.offset_left = 5; v.offset_right = -5; v.offset_top = 5; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; n.add_child(v); n.mouse_filter = Control.MOUSE_FILTER_PASS
	var f := _foto(str(ds.get("s", "")), Vector2(140, 82)); if f == null: f = Control.new(); f.custom_minimum_size = Vector2(140, 82); f.mouse_filter = Control.MOUSE_FILTER_IGNORE; var i := ico(ICO_S.get(str(ds.get("s", "")), "obra"), 40, c); i.set_anchors_preset(Control.PRESET_CENTER); f.add_child(i)
	v.add_child(f); if b.off > 0: f.modulate = Color(0.45, 0.5, 0.5); var cd := ico("cadeado", 22, CLARO); cd.position = Vector2(114, 4); f.add_child(cd)
	var t := rot(b.t, 15, c); t.clip_text = true; t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; v.add_child(t); var d := str(b.d); n.tooltip_text = b.t + ("\n" + d if d != "" else "")
	var re := RegEx.create_from_string("([\\d.]+) contos, (\\d+) m"); var a := re.search(d)
	if a: # preço com desenhos: contos, meses e materiais
		var l1 := linha(4); l1.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(l1); var o := OURO if not b.on > 0 else c; l1.add_child(ico("contos", 15, o)); l1.add_child(rot(a.get_string(1), 14, c)); var es := Control.new(); es.custom_minimum_size.x = 6; l1.add_child(es); l1.add_child(ico("relogio", 15, o)); l1.add_child(rot(a.get_string(2) + " meses", 14, c)); var l2 := linha(4); l2.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(l2)
		for q in RegEx.create_from_string("([^\\d,\\n(]+) ([\\d.]+) \\(há ([\\d.]+)\\)").search_all(d): var k: Variant = BENS.find_key(q.get_string(1).strip_edges()); var falta := int(q.get_string(3).replace(".", "")) < int(q.get_string(2).replace(".", "")); l2.add_child(ico(k if k != null else "est", 15, o)); l2.add_child(rot(q.get_string(2), 14, RUIM if falta and not b.on > 0 else c))
	else: var e := rot(d.trim_prefix("falta: ").capitalize() if false else d, 12, Color(c, 0.85)); e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; e.max_lines_visible = 2; e.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; e.custom_minimum_size.x = 138; v.add_child(e)
	return n
func pista(t: String, ruim := false) -> void: dica.text = t; dica.visible = t != ""; dica.add_theme_color_override("font_color", Color("#ffa58c") if ruim else CLARO)

func mostra_ficha(m: Dictionary) -> void:
	limpa(ficha_v); ficha.visible = not m.get("it", []).is_empty()
	if not ficha.visible: return
	var c := linha(); var s := Control.new(); s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; c.add_child(s); c.add_child(bot("Fechar", func(): pediu.emit("fecha_ficha", 0))); enche(ficha_v, m, "ficha")
	if m.get("podeHs", 0): ficha_v.add_child(HSeparator.new()); ficha_v.add_child(texto("\u0001Prédio histórico.\u0002 Não será substituído com o passar dos anos." if m.hs else "Prédio comum. Com o passar dos anos, pode dar lugar a outro.", 14)); ficha_v.add_child(bot("Retirar a proteção" if m.hs else "Marcar como histórico", func(): pediu.emit("historico", m.id), "#5a4420"))
	ficha_v.add_child(c); for k in 2: await get_tree().process_frame; _altura(ficha_r, ficha_v, raiz.size.y - 240 - (band.size.y if band.visible else 0.0))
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

func epoca(nm: String, ep: String) -> void: # faixa que anuncia a nova época
	var f := PanelContainer.new(); f.add_theme_stylebox_override("panel", moldura(Color("#15211f"), 14, 26)); f.set_anchors_preset(Control.PRESET_CENTER_TOP); f.grow_horizontal = Control.GROW_DIRECTION_BOTH; f.offset_top = 150; f.mouse_filter = Control.MOUSE_FILTER_IGNORE; var v := coluna(2); f.add_child(v); var i := ico("marco", 44, OURO); v.add_child(i); var a := rot("Começa uma nova época", 16, MEIO); a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(a); var t := rot(ep, 46); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t); var x := rot("O marco zero agora é uma %s. Há construções novas para fazer." % nm.to_lower(), 16, MEIO); v.add_child(x)
	raiz.add_child(f); f.modulate.a = 0.0; var w := create_tween(); w.tween_property(f, "modulate:a", 1.0, 0.5); w.tween_interval(4.5); w.tween_property(f, "modulate:a", 0.0, 0.9); w.tween_callback(f.queue_free)

class_name Painel
extends CanvasLayer
## Tudo o que aparece por cima do mapa. Não conhece regra nenhuma: mostra o que chega e avisa o que foi tocado.
signal tocou(onde: String, ds: Dictionary)
signal pediu(o: String, v: Variant)
const FUNDO := Color("#16316b")
const FUNDO2 := Color("#2a58ad")
const CLARO := Color("#fdf6e3")
const MEIO := Color("#c9d6f2") # texto secundário sobre azulejo
const OURO := Color("#f0b84c")
const RUIM := Color("#ffb09a")
const TINTA := Color("#2a1a0c") # texto sobre pergaminho
const SEPIA := Color("#6d5636") # secundário sobre pergaminho
const BRASA := Color("#a8321c")
const ABAS := [["cid", "Cidade"], ["orc", "Tesouro"], ["com", "Comércio"], ["lei", "Leis"], ["opo", "Oposição"], ["evo", "Evolução"], ["cro", "Crônica"]]
const LARGA := 960.0
const FERR := [["ver", "Inspecionar"], ["via", "Vias"], ["zona", "Zonas"], ["obra", "Construir"], ["expl", "Explorar"], ["dest", "Destruir"]]
const BENS := {"ali": "Alimento", "mad": "Madeira", "ped": "Pedra", "arg": "Tijolo e telha", "fer": "Ferro", "car": "Carvão", "aco": "Aço", "que": "Querosene", "tec": "Tecidos", "our": "Ouro"}
var raiz := Control.new(); var esc := 1.0; var nome: Label; var data: Label; var pop: Label; var din: Label; var din2: Label; var apo: Label; var bens_v := {}; var marco_b: Button; var marco_p: ProgressBar; var vels := []; var lado: Control; var lado_v: VBoxContainer; var lado_r: ScrollContainer; var lado_t: Label; var abas := {}; var aba := ""; var ferr := {}; var band: PanelContainer; var band_v: VBoxContainer; var dica: Label; var ficha: Control; var ficha_v: VBoxContainer; var ficha_r: ScrollContainer; var ficha_t: Label; var jan: Control; var jan_v: VBoxContainer; var jan_r: ScrollContainer; var jan_t: Label; var jan_s: Label; var recado: Label; var t_rec := 0.0; var vista: PanelContainer; var vista_v: VBoxContainer; var graf: PanelContainer; var graf_v: VBoxContainer; var no_jogo := Control.new(); var fps: Label; var barra_b: PanelContainer; var ult_jan := ""
var pb: VBoxContainer; var pede: Label; var pede_b: Button; var dem := {}; var tray: PanelContainer; var lente: OptionButton; var leg: PanelContainer; var leg_v: VBoxContainer; var mini: TextureRect; var mini_im: Image; var mini_y := 0; var cor_mini := Callable(); var vista_mini := Callable(); var som_b: Button; var est_v := {}

static var fonte := {}
static func letra(q: String) -> Font:
	if not fonte.has(q): fonte[q] = load("res://interface/%s.woff2" % q)
	return fonte[q]
static func caixa(c: Color, r := 8, m := 10) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_content_margin_all(m); s.anti_aliasing_size = 0.6; return s
static func moldura(_c: Color, r := 10, m := 12) -> StyleBox: return Placa.faz("azul", r, m)
static func rot(t: String, s := 15, c := CLARO) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", s + 1 if s < 20 else s + 2); l.add_theme_color_override("font_color", c)
	if s >= 20: l.add_theme_font_override("font", letra("titulo"))
	return l
static func ico(n: String, t := 20.0, c := CLARO) -> TextureRect:
	var i := TextureRect.new(); i.custom_minimum_size = Vector2(t, t); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.modulate = c; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; i.size_flags_vertical = Control.SIZE_SHRINK_CENTER; i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var p := "res://interface/icones/%s.png" % n; if ResourceLoader.exists(p): i.texture = load(p)
	return i
static func veste(b: Button, tipo: String, r := 8.0) -> void: # as caras de um botão: papel, azul ou liso (só acende ao tocar)
	var L := {"papel": ["b_papel", "b_papel_h", "b_azul", "b_azul_h", "b_papel_off"], "azul": ["b_azul", "b_azul_h", "ouro", "ouro", "b_azul_off"]}
	for i in 5:
		var e: String = ["normal", "hover", "pressed", "hover_pressed", "disabled"][i]; var s: StyleBox
		if tipo == "liso": s = Placa.faz("ouro", r, 7) if i in [2, 3] else caixa(Color(1, 1, 1, [0.0, 0.13, 0, 0, 0.0][i]), int(r), 7)
		else: s = Placa.faz(L[tipo][i], r, 7)
		s.content_margin_left = 13; s.content_margin_right = 13; b.add_theme_stylebox_override(e, s)
static func bot(t: String, f: Callable, cor := "azul") -> Button: # "azul" sobre azulejo; "papel" sobre pergaminho
	var b := Button.new(); b.text = t; b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_size_override("font_size", 16); var ouro := cor.begins_with("#") and Color(cor).r > 0.6; if cor not in ["azul", "papel", "liso"]: cor = "azul"
	b.set_meta("tipo", cor); veste(b, cor); var pa := cor == "papel"; b.add_theme_font_override("font", letra("sans700" if pa else "sans500")); b.add_theme_color_override("font_color", TINTA if pa else CLARO); b.add_theme_color_override("font_hover_color", TINTA if pa else Color.WHITE); b.add_theme_color_override("font_disabled_color", Color("#9a8a6c") if pa else Color("#8fa2cc"))
	for e in ["font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(e, Color.WHITE if pa else TINTA)
	if ouro:
		for e in ["normal", "hover"]: var so := Placa.faz("ouro", 9, 8); so.content_margin_left = 20; so.content_margin_right = 20; b.add_theme_stylebox_override(e, so)
		for e in ["font_color", "font_hover_color"]: b.add_theme_color_override(e, TINTA)
		b.add_theme_font_override("font", letra("sans700"))
	if f.is_valid(): b.pressed.connect(f)
	b.pressed.connect(func(): if is_instance_valid(b) and b.is_inside_tree(): b.release_focus())
	return b
static func bot_ico(i: String, t: String, f: Callable, tam: Vector2, vert := true, cor: Variant = "liso", ti := 24.0, tl := 12) -> Button: # botão com desenho e nome
	var ti2: String = cor if cor is String else ("ouro" if (cor as Color).r > 0.6 else "azul"); var b := bot("", f, "azul" if ti2 in ["ouro", "placa"] else ti2); b.custom_minimum_size = tam; if ti2 == "ouro": for e in ["normal", "hover"]: b.add_theme_stylebox_override(e, Placa.faz("ouro", 9, 7))
	if ti2 == "placa": for e in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(e, Placa.faz("azul", 11, 7))
	var q: BoxContainer = VBoxContainer.new() if vert else HBoxContainer.new(); q.add_theme_constant_override("separation", 1 if vert else 12); q.alignment = BoxContainer.ALIGNMENT_CENTER if vert else BoxContainer.ALIGNMENT_BEGIN; q.set_anchors_preset(Control.PRESET_FULL_RECT); q.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not vert: q.offset_left = 16; q.offset_right = -12
	b.add_child(q); var im := ico(i, ti); q.add_child(im); var l := rot(t, tl) if t != "" else null
	if l: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if vert else HORIZONTAL_ALIGNMENT_LEFT; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; q.add_child(l)
	b.set_meta("im", im)
	if l: b.set_meta("l", l)
	b.toggled.connect(func(_x): tinge(b)); tinge(b); return b
static func tinge(b: Button) -> void:
	var on := b.button_pressed and b.toggle_mode; var c := (CLARO if on else TINTA) if b.get_meta("tipo", "azul") == "papel" else (TINTA if on else CLARO); b.get_meta("im").modulate = c
	if b.has_meta("l"): b.get_meta("l").add_theme_color_override("font_color", c)
static func aperta(b: Button, x: bool) -> void:
	b.set_pressed_no_signal(x)
	if b.has_meta("im"): tinge(b)
static func texto(t: String, s := 15, papel := false) -> RichTextLabel:
	var l := RichTextLabel.new(); vigia(l); l.bbcode_enabled = true; l.fit_content = true; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.scroll_active = false; l.mouse_filter = Control.MOUSE_FILTER_PASS; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxEmpty.new(); sb.content_margin_top = 3; l.add_theme_stylebox_override("normal", sb) # sem isto o acento da primeira maiúscula some
	for q in ["normal_font_size", "bold_font_size"]: l.add_theme_font_size_override(q, s + 1)
	l.add_theme_font_override("bold_font", letra("sans700")); l.add_theme_constant_override("line_separation", 1)
	l.add_theme_color_override("default_color", Color("#54422a") if papel else MEIO); l.text = RegEx.create_from_string("\u0002(?=[\\p{L}\\d])").sub(t, "\u0002 ", true).replace("[", "[lb]").replace("\u0001", "[b][color=%s]" % ("#2a1a0c" if papel else "#fdf6e3")).replace("\u0002", "[/color][/b]"); return l
static func painel(m := 12, tipo := "azul") -> PanelContainer: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Placa.faz(tipo, 11, m)); return p
static func tema() -> Theme:
	var t := Theme.new(); t.default_font = letra("sans500"); t.default_font_size = 16; var tr := caixa(Color(0.35, 0.22, 0.06, 0.16), 4, 0); tr.content_margin_left = 5; tr.content_margin_right = 5; var th := tr.duplicate(); th.content_margin_top = 4; th.content_margin_bottom = 4
	t.set_stylebox("scroll", "VScrollBar", tr); t.set_stylebox("scroll", "HScrollBar", th); for q in [["grabber", "#b98a3a"], ["grabber_highlight", "#d9a243"], ["grabber_pressed", "#8f6420"]]: for k in ["VScrollBar", "HScrollBar"]: t.set_stylebox(q[0], k, caixa(Color(q[1]), 4, 0))
	t.set_stylebox("panel", "TooltipPanel", Placa.faz("nota", 7, 9)); t.set_color("font_color", "TooltipLabel", CLARO); t.set_font_size("font_size", "TooltipLabel", 15)
	var le := caixa(Color("#fbf4e0"), 8, 9); le.set_border_width_all(2); le.border_color = Color("#b98a3a"); t.set_stylebox("normal", "LineEdit", le); var lf := le.duplicate(); lf.border_color = OURO; t.set_stylebox("focus", "LineEdit", lf); t.set_color("font_color", "LineEdit", TINTA); t.set_color("caret_color", "LineEdit", TINTA)
	var sl := caixa(Color(0.02, 0.06, 0.18, 0.55), 4, 0); sl.content_margin_top = 4; sl.content_margin_bottom = 4; t.set_stylebox("slider", "HSlider", sl); var sg := caixa(OURO, 4, 0); sg.content_margin_top = 4; sg.content_margin_bottom = 4; t.set_stylebox("grabber_area", "HSlider", sg); t.set_stylebox("grabber_area_highlight", "HSlider", sg)
	for e in ["normal", "hover", "pressed", "focus"]: var ob := Placa.faz("b_papel" if e != "hover" else "b_papel_h", 8, 7); ob.content_margin_left = 12; ob.content_margin_right = 26; t.set_stylebox(e, "OptionButton", ob)
	for e in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]: t.set_color(e, "OptionButton", TINTA)
	t.set_font("font", "OptionButton", letra("sans700")); t.set_stylebox("panel", "PopupMenu", Placa.faz("papel", 9, 10)); t.set_stylebox("hover", "PopupMenu", caixa(Color("#2a58ad"), 5, 2)); t.set_color("font_color", "PopupMenu", TINTA); t.set_color("font_hover_color", "PopupMenu", Color.WHITE); t.set_font_size("font_size", "PopupMenu", 16); t.set_constant("v_separation", "PopupMenu", 7)
	var ln := StyleBoxLine.new(); ln.color = Color("#c39a4c"); ln.thickness = 1; t.set_stylebox("separator", "HSeparator", ln); return t
static func coluna(sep := 8) -> VBoxContainer: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return v
static func linha(sep := 6) -> HBoxContainer: var v := HBoxContainer.new(); v.add_theme_constant_override("separation", sep); return v
static func fluxo() -> HFlowContainer: var v := HFlowContainer.new(); vigia(v); v.add_theme_constant_override("h_separation", 6); v.add_theme_constant_override("v_separation", 6); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return v
# Um texto que quebra em linhas pode entrar em vaivém com o painel (muda a largura, muda a altura, muda a largura...), tudo dentro do mesmo quadro: a fila do motor enche e o jogo cai. Foi a queda de 02/01/2027 no Mac.
# O vigia conta as mudanças de cada peça por quadro: passou do limite, trava o tamanho dela e anota qual foi.
const VAIVEM := 48
static var vigiou := 0
static func vigia(n: Control, lim := VAIVEM) -> Control:
	if n.has_meta("vigia"): return n
	n.set_meta("vigia", 1); var c := [0, 0]
	n.minimum_size_changed.connect(func() -> void:
		var q := Engine.get_process_frames()
		if c[0] != q: c[0] = q; c[1] = 0
		c[1] += 1
		if c[1] == lim: _trava(n))
	return n
static func _trava(n: Control) -> void:
	vigiou += 1; var s := n.size; printerr("PAINEL EM VAIVÉM: ", n.get_path() if n.is_inside_tree() else n, " ", s, " ", str(n.get("text")).left(160))
	if n is RichTextLabel: n.fit_content = false; n.scroll_active = true; n.custom_minimum_size.y = maxf(s.y, 40.0)
	elif n is Label: n.autowrap_mode = TextServer.AUTOWRAP_OFF; n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; n.clip_text = true
	else: n.hide()
static func limpa(n: Node) -> void: for c in n.get_children(): n.remove_child(c); c.queue_free()

func _ready() -> void:
	get_tree().node_added.connect(func(n: Node) -> void: if n is Control: vigia(n, 1500)) # qualquer outra peça da tela, inclusive as do próprio motor, como a dica que aparece sob o mouse
	layer = 2; esc = clampf(DisplayServer.screen_get_scale(), 1.0, 3.0); raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.theme = tema(); add_child(raiz); no_jogo.mouse_filter = Control.MOUSE_FILTER_IGNORE; no_jogo.set_anchors_preset(Control.PRESET_FULL_RECT); raiz.add_child(no_jogo); no_jogo.visible = false
	get_window().size_changed.connect(ajusta); monta(); vigia(recado); ajusta()
func ajusta() -> void:
	var s := Vector2(get_window().size); var e := clampf(minf(esc, minf(s.x / 1240.0, s.y / 700.0)), 0.6, 3.0); if s.x / e > 1700.0: e = minf(s.x / 1700.0, s.y / 700.0)
	scale = Vector2.ONE * e; raiz.size = s / e; var h := raiz.size.y
	lado_r.custom_minimum_size = Vector2(372, maxf(200, h - 300)); ficha_r.custom_minimum_size.x = 340; _altura(ficha_r, ficha_v, h - 300); var des := maxf(0.0, (316.0 + raiz.size.x - 94.0) / 2.0 - raiz.size.x / 2.0) if raiz.size.x < 1640.0 else 0.0; pb.offset_left = des; pb.offset_right = des
func _altura(r: ScrollContainer, v: Control, mx: float) -> void: r.custom_minimum_size.y = minf(v.get_combined_minimum_size().y, mx)

static func cartaz(larg: float, fecha: Callable) -> Array: # janela de pergaminho com cabeça de azulejo: [painel, título, subtítulo, rolo, coluna]
	var p := PanelContainer.new(); var fu := Placa.faz("papel", 12, 5); p.add_theme_stylebox_override("panel", fu); var v := coluna(0); p.add_child(v); var ca := PanelContainer.new(); var cb := Placa.faz("cabeca", 0, 10); cb.content_margin_left = 20; cb.content_margin_right = 10; cb.content_margin_bottom = 12; ca.add_theme_stylebox_override("panel", cb); v.add_child(ca)
	var l := linha(8); ca.add_child(l); var c := coluna(-1); c.alignment = BoxContainer.ALIGNMENT_CENTER; l.add_child(c); var t := rot("", 26); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vigia(t); t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45)); t.add_theme_constant_override("shadow_offset_y", 2); c.add_child(t); var s := rot("", 15, Color("#dfe7fa")); s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vigia(s); c.add_child(s)
	if fecha.is_valid(): var x := bot_ico("fecha", "", fecha, Vector2(36, 36), true, "azul", 16); x.size_flags_vertical = Control.SIZE_SHRINK_CENTER; x.tooltip_text = "Fechar"; l.add_child(x)
	var mg := MarginContainer.new(); for q in ["left", "right", "top", "bottom"]: mg.add_theme_constant_override("margin_" + q, 14)
	v.add_child(mg); var r := ScrollContainer.new(); r.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; r.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE; r.custom_minimum_size.x = larg; mg.add_child(r); var m2 := MarginContainer.new(); m2.add_theme_constant_override("margin_right", 10); m2.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(m2); var o := coluna(9); m2.add_child(o); return [p, t, s, r, o]
func _numero(ic: String, dica_: String) -> Array: # medalhão de ouro, número grande e nome embaixo
	var p := painel(9); p.mouse_filter = Control.MOUSE_FILTER_STOP; p.tooltip_text = dica_; var l := linha(9); p.add_child(l); var md := PanelContainer.new(); md.add_theme_stylebox_override("panel", Placa.faz("moeda", 19, 8)); md.custom_minimum_size = Vector2(38, 38); md.size_flags_vertical = Control.SIZE_SHRINK_CENTER; md.mouse_filter = Control.MOUSE_FILTER_IGNORE; md.add_child(ico(ic, 21, Color("#4a2c06"))); l.add_child(md)
	var c := coluna(-4); c.alignment = BoxContainer.ALIGNMENT_CENTER; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.add_child(c); var a := rot("", 18); a.add_theme_font_override("font", letra("sans700")); c.add_child(a); var b := rot("", 13, MEIO); c.add_child(b); var m := MarginContainer.new(); m.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.custom_minimum_size.y = 58; return [p, a, b]
func monta() -> void:
	var alto := linha(8); alto.position = Vector2(12, 10); alto.mouse_filter = Control.MOUSE_FILTER_IGNORE; no_jogo.add_child(alto)
	marco_b = bot("", func(): pediu.emit("praca", 0)); marco_b.custom_minimum_size = Vector2(212, 58); for e in ["normal", "hover", "pressed", "hover_pressed"]: marco_b.add_theme_stylebox_override(e, Placa.faz("azul", 11, 9))
	alto.add_child(marco_b); var mv := coluna(-3); mv.set_anchors_preset(Control.PRESET_FULL_RECT); mv.offset_left = 17; mv.offset_right = -14; mv.offset_top = 6; mv.offset_bottom = -9; mv.alignment = BoxContainer.ALIGNMENT_CENTER; mv.mouse_filter = Control.MOUSE_FILTER_IGNORE; marco_b.add_child(mv); nome = rot("", 20); nome.clip_text = true; mv.add_child(nome); data = rot("", 13, MEIO); data.clip_text = true; mv.add_child(data)
	marco_p = ProgressBar.new(); marco_p.show_percentage = false; marco_p.mouse_filter = Control.MOUSE_FILTER_IGNORE; marco_p.add_theme_stylebox_override("background", caixa(Color(0.02, 0.05, 0.16, 0.7), 2, 0)); marco_p.add_theme_stylebox_override("fill", caixa(OURO, 2, 0)); marco_p.custom_minimum_size.y = 4; var es := Control.new(); es.custom_minimum_size.y = 5; es.mouse_filter = Control.MOUSE_FILTER_IGNORE; mv.add_child(es); mv.add_child(marco_p)
	var n1 := _numero("gente", "Quem mora na cidade"); var n2 := _numero("contos", "Dinheiro do tesouro e saldo por trimestre"); var n3 := _numero("apoio", "Apoio do povo ao governo"); for q in [n1, n2, n3]: alto.add_child(q[0])
	pop = n1[1]; n1[2].text = "moradores"; din = n2[1]; din2 = n2[2]; apo = n3[1]; n3[2].text = "apoio"
	pede_b = bot("", func(): abre_aba("cid")); for e in ["normal", "hover", "pressed", "hover_pressed"]: pede_b.add_theme_stylebox_override(e, Placa.faz("azul", 11, 9))
	pede_b.custom_minimum_size = Vector2(168, 58); pede_b.tooltip_text = "Toque para ver os pedidos e o que fazer"; alto.add_child(pede_b); var pv := coluna(-2); pv.set_anchors_preset(Control.PRESET_FULL_RECT); pv.offset_left = 16; pv.offset_right = -12; pv.alignment = BoxContainer.ALIGNMENT_CENTER; pv.mouse_filter = Control.MOUSE_FILTER_IGNORE; pede_b.add_child(pv); pv.add_child(rot("O povo pede", 13, MEIO)); pede = rot("", 15, OURO); pede.add_theme_font_override("font", letra("sans700")); pede.clip_text = true; pede.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; pv.add_child(pede)
	var dp := painel(8); dp.tooltip_text = "Procura por terreno. Coluna cheia: falta espaço para isto. Marque zonas."; dp.mouse_filter = Control.MOUSE_FILTER_STOP; alto.add_child(dp); var dl := linha(9); dp.add_child(dl); var esq := Control.new(); esq.custom_minimum_size.x = 0; dl.add_child(esq)
	for q in [[1, "Casa"], [2, "Loja"], [6, "Ofício"], [3, "Roça"]]:
		var c := coluna(1); c.alignment = BoxContainer.ALIGNMENT_CENTER; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; dl.add_child(c); var b := ProgressBar.new(); b.fill_mode = ProgressBar.FILL_BOTTOM_TO_TOP; b.show_percentage = false; b.max_value = 1.0; b.custom_minimum_size = Vector2(17, 24); b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_theme_stylebox_override("background", caixa(Color(0.02, 0.05, 0.16, 0.75), 3, 0)); c.add_child(b); c.add_child(rot(q[1], 12, CLARO)); dem[q[0]] = b
	alto_l = alto; mt_p = painel(9); mt_p.mouse_filter = Control.MOUSE_FILTER_STOP; mt_p.custom_minimum_size = Vector2(236, 58); alto.add_child(mt_p); var mc := coluna(0); mc.alignment = BoxContainer.ALIGNMENT_CENTER; mc.mouse_filter = Control.MOUSE_FILTER_IGNORE; mt_p.add_child(mc)
	for q in ["Moradia", "Trabalho"]:
		var lm := linha(6); lm.mouse_filter = Control.MOUSE_FILTER_IGNORE; mc.add_child(lm); var r1 := rot(q, 13, MEIO); r1.custom_minimum_size.x = 56; lm.add_child(r1); var r2 := rot("", 14); r2.add_theme_font_override("font", letra("sans700")); lm.add_child(r2); mt_l.append(r2)
	var dirt := linha(8); dirt.set_anchors_preset(Control.PRESET_TOP_RIGHT); dirt.grow_horizontal = Control.GROW_DIRECTION_BEGIN; dirt.offset_right = -12; dirt.offset_left = -12; dirt.offset_top = 10; no_jogo.add_child(dirt); var vp := painel(9); dirt.add_child(vp); var vl := linha(4); vp.add_child(vl)
	for i in 4:
		var b := bot_ico("pausa", "", func(): pediu.emit("vel", 0), Vector2(42, 40), true, "azul", 17.0) if i == 0 else bot(["", "1×", "3×", "8×"][i], func(): pediu.emit("vel", [0, 1, 3, 8][i])); b.custom_minimum_size = Vector2(42, 40); veste(b, "azul", 20.0); for e in ["normal", "hover", "pressed", "hover_pressed"]: b.get_theme_stylebox(e).content_margin_left = 6; b.get_theme_stylebox(e).content_margin_right = 6
		b.tooltip_text = ["Pausa (espaço)", "Velocidade normal (1)", "Três vezes mais rápido (2)", "Oito vezes mais rápido (3)"][i]; b.toggle_mode = true; vels.append(b); vl.add_child(b)
	var mp := painel(9); dirt.add_child(mp); var mb := bot_ico("menu", "", func(): pediu.emit("menu", 0), Vector2(42, 40), true, "azul", 21.0); mb.tooltip_text = "Menu: salvar, gráficos, som, ajuda e sair"; mp.add_child(mb)
	# mercadorias, numa bandeja de madeira
	tray = PanelContainer.new(); tray.add_theme_stylebox_override("panel", Placa.faz("madeira", 10, 8)); tray.position = Vector2(12, 76); no_jogo.add_child(tray); var bl := linha(5); tray.add_child(bl)
	for k in BENS:
		var b := bot("", func(): pediu.emit("armazem", 0), "papel"); b.custom_minimum_size = Vector2(62, 68); for e in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(e, Placa.faz("bem" if e != "hover" else "b_papel_h", 7, 3))
		var v := coluna(0); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.offset_left = 5; v.offset_right = -5; v.offset_top = 3; v.offset_bottom = -6; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(v); var im := TextureRect.new(); im.texture = load("res://interface/bens/%s.png" % k); im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; im.custom_minimum_size = Vector2(50, 36); im.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(im)
		var t := rot("", 13, TINTA); t.add_theme_font_override("font", letra("sans700")); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t); var bp := ProgressBar.new(); bp.show_percentage = false; bp.custom_minimum_size.y = 5; bp.mouse_filter = Control.MOUSE_FILTER_IGNORE; bp.add_theme_stylebox_override("background", caixa(Color(0.35, 0.22, 0.05, 0.35), 2, 0)); bp.add_theme_stylebox_override("fill", caixa(Color("#2a58ad"), 2, 0)); v.add_child(bp); var se := rot("", 11, Color("#2f7d45")); se.position = Vector2(45, 0); b.add_child(se); b.visible = false; bl.add_child(b); bens_v[k] = [b, t, bp, se]
	# colunas de assuntos à direita
	var va := coluna(6); va.set_anchors_preset(Control.PRESET_TOP_RIGHT); va.grow_horizontal = Control.GROW_DIRECTION_BEGIN; va.offset_right = -12; va.offset_left = -12; va.offset_top = 78; no_jogo.add_child(va)
	for q in ABAS:
		var b := bot_ico("aba_" + q[0], q[1], func(): abre_aba(q[0]), Vector2(74, 58), true, "azul", 23.0, 11); b.toggle_mode = true; for e in ["normal", "hover"]: b.add_theme_stylebox_override(e, Placa.faz("azul", 9, 5))
		va.add_child(b); abas[q[0]] = b
	var A := cartaz(372, fecha_aba); lado = A[0]; lado_t = A[1]; lado_r = A[3]; lado_v = A[4]; A[2].visible = false; _direita(lado); no_jogo.add_child(lado); lado.visible = false
	var B := cartaz(340, func(): pediu.emit("fecha_ficha", 0)); ficha = B[0]; ficha_t = B[1]; ficha_r = B[3]; ficha_v = B[4]; B[2].visible = false; _direita(ficha); no_jogo.add_child(ficha); ficha.visible = false
	# ferramentas
	pb = coluna(8); pb.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); pb.grow_horizontal = Control.GROW_DIRECTION_BOTH; pb.grow_vertical = Control.GROW_DIRECTION_BEGIN; pb.offset_bottom = -12; pb.offset_top = -12; pb.mouse_filter = Control.MOUSE_FILTER_IGNORE; no_jogo.add_child(pb)
	dica = rot("", 15); var ds := Placa.faz("nota", 14, 8); ds.content_margin_left = 18; ds.content_margin_right = 18; dica.add_theme_stylebox_override("normal", ds); dica.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; dica.visible = false; pb.add_child(dica)
	band = painel(15, "papel"); band.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; band.visible = false; pb.add_child(band); band_v = coluna(10); band.add_child(band_v)
	barra_b = painel(9); barra_b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; pb.add_child(barra_b); var lb := linha(3); barra_b.add_child(lb)
	for q in FERR: var b := bot_ico(q[0], q[1], func(): pediu.emit("ferr", q[0]), Vector2(90, 62), true, "liso", 28.0, 14); b.toggle_mode = true; lb.add_child(b); ferr[q[0]] = b
	# canto de baixo: lentes, minimapa e câmera
	var ca := coluna(6); ca.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); ca.grow_vertical = Control.GROW_DIRECTION_BEGIN; ca.offset_left = 12; ca.offset_bottom = -12; ca.offset_top = -12; ca.offset_right = 230; ca.mouse_filter = Control.MOUSE_FILTER_IGNORE; no_jogo.add_child(ca)
	leg = PanelContainer.new(); leg.add_theme_stylebox_override("panel", Placa.faz("nota", 9, 10)); leg.visible = false; leg.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; ca.add_child(leg); leg_v = coluna(3); leg.add_child(leg_v)
	lente = OptionButton.new(); lente.focus_mode = Control.FOCUS_NONE; lente.custom_minimum_size = Vector2(204, 38); lente.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; lente.clip_text = true; lente.fit_to_longest_item = false; lente.tooltip_text = "Lentes do mapa: água, renda, crime, enchente e onde falta cada serviço"; lente.item_selected.connect(func(i): pediu.emit("lente", lente.get_item_metadata(i))); var ll := linha(6); ll.mouse_filter = Control.MOUSE_FILTER_IGNORE; ca.add_child(ll); ll.add_child(lente)
	zona_b = bot("Zonas", func(): pediu.emit("zonas", 0), "azul"); zona_b.toggle_mode = true; zona_b.custom_minimum_size = Vector2(85, 38); zona_b.focus_mode = Control.FOCUS_NONE; zona_b.tooltip_text = "Mostra ou esconde as zonas da cidade (Z)"; ll.add_child(zona_b)
	var lm := linha(6); lm.mouse_filter = Control.MOUSE_FILTER_IGNORE; ca.add_child(lm); var pm := painel(6); lm.add_child(pm); mini = TextureRect.new(); mini.custom_minimum_size = Vector2(192, 132); mini.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; mini.stretch_mode = TextureRect.STRETCH_SCALE; mini.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; mini.mouse_filter = Control.MOUSE_FILTER_STOP; mini.tooltip_text = "Toque para ir até lá"; pm.add_child(mini); mini.gui_input.connect(_toque_mini); mini.draw.connect(_desenha_mini)
	var gz := GridContainer.new(); gz.columns = 2; gz.add_theme_constant_override("h_separation", 5); gz.add_theme_constant_override("v_separation", 5); gz.size_flags_vertical = Control.SIZE_SHRINK_END; lm.add_child(gz)
	for q in [["som", "Liga e desliga o som (M)"], ["vista", "Hora, tempo e som"], ["girae", "Gira para a esquerda (Q)"], ["girad", "Gira para a direita (E)"], ["mais", "Aproxima"], ["menos", "Afasta"]]:
		var b := bot_ico(q[0], "", func(): pediu.emit("mudo" if q[0] == "som" else q[0], 0), Vector2(40, 40), true, "azul", 19.0); for e in ["normal", "hover"]: b.add_theme_stylebox_override(e, Placa.faz("azul", 20, 4))
		b.tooltip_text = q[1]; gz.add_child(b); if q[0] == "som": som_b = b; b.toggle_mode = true; for e in ["pressed", "hover_pressed"]: b.add_theme_stylebox_override(e, Placa.faz("moeda", 20, 4))
	recado = rot("", 16); var rs := Placa.faz("nota", 16, 11); rs.content_margin_left = 22; rs.content_margin_right = 22; recado.add_theme_stylebox_override("normal", rs); recado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; recado.set_anchors_preset(Control.PRESET_CENTER_TOP); recado.grow_horizontal = Control.GROW_DIRECTION_BOTH; recado.offset_top = 172; recado.visible = false; recado.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.add_child(recado)
	vista = painel(18); _direita(vista); vista.visible = false; raiz.add_child(vista); vista_v = coluna(10); vista_v.custom_minimum_size.x = 330; vista.add_child(vista_v); graf = painel(18); _direita(graf); graf.visible = false; raiz.add_child(graf); graf_v = coluna(10); graf_v.custom_minimum_size.x = 400; graf.add_child(graf_v)
	# janelas
	jan = ColorRect.new(); jan.color = Color(0.02, 0.04, 0.10, 0.62); jan.set_anchors_preset(Control.PRESET_FULL_RECT); jan.visible = false; raiz.add_child(jan); var ce := CenterContainer.new(); ce.set_anchors_preset(Control.PRESET_FULL_RECT); jan.add_child(ce); var J := cartaz(600, Callable()); ce.add_child(J[0]); jan_t = J[1]; jan_s = J[2]; jan_r = J[3]; jan_v = J[4]
func _direita(c: Control) -> void: c.set_anchors_preset(Control.PRESET_TOP_RIGHT); c.grow_horizontal = Control.GROW_DIRECTION_BEGIN; c.offset_right = -94; c.offset_left = -94; c.offset_top = 78

# ---------------------------------------------------------------- minimapa: algumas linhas por quadro
func _toque_mini(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed) or (e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT): pediu.emit("vai_mapa", (e.position / mini.size).clamp(Vector2.ZERO, Vector2.ONE))
func _desenha_mini() -> void:
	if not vista_mini.is_valid(): return
	var p: Array = vista_mini.call(); if p.size() < 3: return
	var q := PackedVector2Array(); for v in p: q.append((v as Vector2).clamp(Vector2.ZERO, Vector2.ONE) * mini.size)
	q.append(q[0]); mini.draw_polyline(q, Color(0, 0, 0, 0.5), 3.5, true); mini.draw_polyline(q, Color.WHITE, 1.8, true)
func _pinta_mini() -> void:
	if not cor_mini.is_valid() or not no_jogo.visible: return
	var W := Mapa.W; var H := Mapa.H; if mini_im == null or mini_im.get_size() != Vector2i(W, H): mini_im = Image.create(W, H, false, Image.FORMAT_RGB8); mini_im.fill(Color("#e2d6b6")); mini_y = 0; mini.texture = ImageTexture.create_from_image(mini_im); mini.custom_minimum_size = Vector2(192, 192.0 * H / W)
	for k in 3:
		for x in W: mini_im.set_pixel(x, mini_y, cor_mini.call(mini_y * W + x))
		mini_y = (mini_y + 1) % H
	if mini_y % 12 == 0: mini.texture.update(mini_im)
	mini.queue_redraw()
func legenda(m: Dictionary) -> void:
	leg.visible = not m.l.is_empty(); limpa(leg_v); if not leg.visible: return
	leg_v.add_child(rot(m.nm, 14)); for q in m.l: var l := linha(8); var c := ColorRect.new(); c.color = Color(q[0]); c.custom_minimum_size = Vector2(13, 13); c.size_flags_vertical = Control.SIZE_SHRINK_CENTER; l.add_child(c); l.add_child(rot(q[1], 13, MEIO)); leg_v.add_child(l)
	leg.reset_size()
func rolo() -> ScrollContainer: var r := ScrollContainer.new(); r.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; r.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE; return r

func _process(dt: float) -> void:
	_pinta_mini()
	if t_rec > 0.0:
		t_rec -= dt; recado.modulate.a = clampf(t_rec * 2.0, 0.0, 1.0)
		if t_rec <= 0.0: recado.visible = false
func diz(t: String, seg := 5.0) -> void:
	var de := -200.0 if (lado.visible or ficha.visible) and no_jogo.visible else 0.0; recado.offset_left = de; recado.offset_right = de; recado.offset_top = 172.0 if no_jogo.visible else 24.0; recado.text = t; recado.modulate.a = 1.0; recado.visible = t != ""; recado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if t.length() > 80 else TextServer.AUTOWRAP_OFF; recado.custom_minimum_size.x = 580 if t.length() > 80 else 0; recado.reset_size(); t_rec = seg
# ---------------------------------------------------------------- textos e botões que vêm das regras
func enche(v: VBoxContainer, m: Dictionary, onde: String, larg := false) -> void:
	var f: Container = null; var bt: Array = m.get("bt", [])
	for q in m.get("it", []):
		if q.has("x"): f = null; _paragrafo(v, q.x, onde); continue
		if q.has("l"): # o que falta e o que já está pronto
			f = null; var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 5); v.add_child(g)
			for c in q.l: var li := linha(7); li.size_flags_horizontal = Control.SIZE_EXPAND_FILL; li.add_child(ico("certo" if c[0] > 0 else "falta", 18, Color("#2f7d45") if c[0] > 0 else Color("#a08a62"))); li.add_child(rot(c[1], 15, TINTA if c[0] > 0 else SEPIA)); g.add_child(li)
			continue
		var b: Dictionary = bt[int(q.b)]; var ds: Dictionary = b.ds; var grande: bool = str(b.d).length() > 34 or larg or str(b.t).length() > 44
		if grande: f = null
		var n := bot("", func(): tocou.emit(onde, ds), "papel"); n.disabled = b.off > 0; n.toggle_mode = b.on > 0; n.button_pressed = b.on > 0
		if grande: v.add_child(n); n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			if f == null: f = fluxo(); v.add_child(f)
			f.add_child(n)
		dentro(n, b, grande)
func _paragrafo(v: VBoxContainer, t: String, onde: String) -> void: # na ficha, o primeiro trecho em destaque vira título
	if onde == "ficha" and ficha_t.text == "" and t.begins_with("\u0001"):
		var p := t.find("\u0002"); ficha_t.text = t.substr(1, p - 1); t = t.substr(p + 1).strip_edges(); if t == "": return
	if onde == "janela" and t.begins_with("\u0001"): # no armazém, a mercadoria aparece desenhada
		var k: Variant = BENS.find_key(t.substr(1, t.find("\u0002") - 1))
		if k != null:
			if v.get_child_count(): v.add_child(HSeparator.new())
			var l := linha(14); v.add_child(l); var cx := PanelContainer.new(); cx.add_theme_stylebox_override("panel", Placa.faz("bem", 7, 6)); var im := TextureRect.new(); im.texture = load("res://interface/bens/%s.png" % k); im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; im.custom_minimum_size = Vector2(74, 54); cx.add_child(im); l.add_child(cx); var tx := texto(t, 15, true); tx.size_flags_vertical = Control.SIZE_SHRINK_CENTER; l.add_child(tx); return
	v.add_child(texto(t, 15, true))
func dentro(n: Button, b: Dictionary, grande: bool) -> void: # nome em cima, explicação embaixo
	var c := Color.WHITE if b.on > 0 else (TINTA if not b.off > 0 else Color("#8f7f61"))
	if str(b.d) == "" and not b.has("c"): n.text = b.t; if grande: n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; n.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if n.text != "": return
	var mg := MarginContainer.new(); for q in ["left", "right"]: mg.add_theme_constant_override("margin_" + q, 12)
	for q in ["top", "bottom"]: mg.add_theme_constant_override("margin_" + q, 7)
	mg.mouse_filter = Control.MOUSE_FILTER_IGNORE; mg.set_anchors_preset(Control.PRESET_FULL_RECT); var v := coluna(1); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; mg.add_child(v); var l := linha(8); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(l); var t := rot(b.t, 15, c); t.add_theme_font_override("font", letra("sans700")); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_child(t)
	if b.has("c"): l.add_child(rot(b.c, 13, Color("#9a5f0c") if not b.on > 0 else c))
	if str(b.d) != "": var d := rot(b.d, 13, Color(c, 0.78)); d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if grande else TextServer.AUTOWRAP_OFF; vigia(d); v.add_child(d)
	var vez := [0, 0] # o botão acompanha o texto, mas no máximo doze vezes por quadro
	vigia(n, 400); n.add_child(mg); var aj := func() -> void:
		var q := Engine.get_process_frames()
		if vez[0] != q: vez[0] = q; vez[1] = 0
		vez[1] += 1
		if vez[1] <= 12: n.custom_minimum_size = Vector2(0 if grande else mg.get_combined_minimum_size().x, mg.get_combined_minimum_size().y)
	mg.minimum_size_changed.connect(aj); mg.resized.connect(aj); aj.call()

func mil(n: float) -> String:
	var s := str(absi(int(n))); var o := ""
	while s.length() > 3: o = "." + s.right(3) + o; s = s.left(-3)
	return ("−" if n < 0 else "") + s + o
var mt_p: PanelContainer; var mt_l := []; var alto_l: Control
func _poe_mt() -> void: # no alto quando cabe; em tela estreita, embaixo das mercadorias
	var estreita := raiz.size.x < 1560.0; var alvo: Control = no_jogo if estreita else alto_l
	if mt_p.get_parent() != alvo: mt_p.reparent(alvo, false)
	if estreita: mt_p.reset_size(); mt_p.position = Vector2(12, 166)
func _moradia(q: Dictionary) -> void: # lugares nas casas x gente; vagas x trabalhadores
	_poe_mt()
	var dc: int = int(q.lug) - int(q.pes); var fal: int = maxi(0, int(q.vag) - int(q.emp)); var par := int(q.par); var ruim := Color("#ffa58c"); var bom := Color("#a8e0b8")
	mt_l[0].text = ("sobram %s lugares" if dc >= 0 else "faltam %s lugares") % mil(absi(dc)); mt_l[0].add_theme_color_override("font_color", bom if dc >= 0 else ruim)
	var tr := maxf(1.0, q.tra); var aviso := par > 0.03 * tr or fal > 0.25 * tr
	mt_l[1].text = "%s sem trabalho" % mil(par) if par > 0.005 * tr else ("faltam %s pessoas" % mil(fal) if fal > 0 else "vagas preenchidas"); mt_l[1].add_theme_color_override("font_color", ruim if aviso else (OURO if par > 0.005 * tr or fal > 0.06 * tr else bom))
	var x := "MORADIA\nLugares nas casas: %s\nPessoas para morar: %s%s\n\nTRABALHO\nVagas: %s, preenchidas: %s\nTrabalhadores: %s\nNegócio próprio: %s\nSem trabalho: %s\nNa tropa: %s" % [mil(q.lug), mil(q.pes), "" if int(q.sem) < 1 else " (%s sem casa)" % mil(q.sem), mil(q.vag), mil(q.emp), mil(q.tra), mil(q.conta), mil(q.par), mil(q.trp)]
	x += "\n\nESCOLARIDADE\nAnalfabetos: %s\nBásico: %s\nAvançado: %s, para %s cargos" % [mil(q.edu[0]), mil(q.edu[1]), mil(q.edu[2]), mil(q.get("j5", 0))]
	if int(q.men) > 0: x += "\nEm trabalho abaixo do estudo: %s" % mil(q.men)
	if q.set.size(): x += "\n\nGENTE POR SETOR (de vagas)"
	for s in q.set: x += "\n%s: %s de %s" % [s[0], mil(s[1]), mil(s[2])]
	mt_p.tooltip_text = x
func estado(m: Dictionary) -> void:
	mt_p.visible = m.has("mt"); if m.has("mt"): _moradia(m.mt)
	antigo = int(m.get("pn", 1)) < 3
	nome.text = m.nome; data.text = "%s de %d%s" % [m.mes, m.ano, (", " + str(m.ep.ep)) if m.has("ep") and m.fund else ""]; pop.text = mil(m.pop); din.text = mil(m.din); din2.text = "contos (%s%s)" % ["+" if m.net >= 0 else "−", mil(absf(m.net))]; din.add_theme_color_override("font_color", CLARO if m.din >= 0 else RUIM); din2.add_theme_color_override("font_color", MEIO if m.net >= 0 else RUIM); apo.text = "%d%%" % m.ap; apo.add_theme_color_override("font_color", CLARO if m.ap >= 40 else RUIM)
	if m.has("ep"): marco_p.visible = m.ep.de > 0 and bool(m.fund); marco_p.max_value = maxf(1, m.ep.de); marco_p.value = m.ep.ok; marco_b.tooltip_text = "Marco zero: %s. Toque para ver." % str(m.ep.nome).to_lower() + ("" if m.ep.prox == "" else "\n%d de %d condições para a época “%s”." % [m.ep.ok, m.ep.de, m.ep.prox])
	for k in bens_v:
		var q: float = m.est.get(k, 0); var L: Array = bens_v[k]; var mx := maxf(1.0, m.get("arz", {}).get(k, 0)); var fal := q <= 0; L[0].visible = q > 0 or k in ["ali", "mad", "ped"]; L[1].text = mil(q); L[2].max_value = mx; L[2].value = minf(q, mx); L[0].tooltip_text = "%s: %s de %s. Toque para abrir o armazém." % [BENS[k], mil(q), mil(mx)]
		if est_v.get(k + "f") != fal: est_v[k + "f"] = fal; L[0].add_theme_stylebox_override("normal", Placa.faz("bem_falta" if fal else "bem", 7, 3))
		if not est_v.has(k): est_v[k] = q
		elif m.get("q", 0) != est_v.get("_q", -1): L[3].text = "▲" if q > est_v[k] else ("▼" if q < est_v[k] else ""); L[3].add_theme_color_override("font_color", Color("#2f7d45") if q > est_v[k] else BRASA); est_v[k] = q
	est_v["_q"] = m.get("q", 0); tray.reset_size()
	for d in m.get("dmt", []): if dem.has(int(d[0])): var b: ProgressBar = dem[int(d[0])]; b.value = maxf(0.06, d[1]); b.add_theme_stylebox_override("fill", caixa(Color("#ff8f6e") if d[1] >= 0.66 else (OURO if d[1] >= 0.3 else Color("#8fd3a5")), 3, 0))
	var pd: Array = m.get("ped", []); var nm := []; for p in pd.slice(0, 2): nm.append(p.get("nm", p.t))
	pede.text = ", ".join(nm) if nm.size() else ("Nada por enquanto" if m.fund else "Escolha o lugar"); pede.add_theme_color_override("font_color", RUIM if pd.any(func(p): return p.get("v", 1.0) < 0.4) else OURO)
	if m.has("lts"):
		var at: Variant = lente.get_item_metadata(lente.selected) if lente.selected >= 0 else ""; lente.clear(); for q in m.lts: lente.add_item(q[1]); lente.set_item_metadata(lente.item_count - 1, q[0]); if q[0] == at: lente.select(lente.item_count - 1)
func velocidade(v: int) -> void: for i in 4: aperta(vels[i], [0, 1, 3, 8][i] == v)

func abre_aba(k: String) -> void:
	if aba == k: fecha_aba(); return
	aba = k; lado_r.scroll_vertical = 0; ficha.visible = false; vista.visible = false; graf.visible = false; for q in abas: aperta(abas[q], q == k)
	if ult_band.get("f", "ver") != "ver": pediu.emit("ferr", "ver")
	pediu.emit("aba", k)
func fecha_aba() -> void: aba = ""; lado.visible = false; for q in abas: aperta(abas[q], false)
func mostra_lado(m: Dictionary) -> void:
	if aba == "": return
	var y := lado_r.scroll_vertical; aba = m.g; for q in ABAS: aperta(abas[q[0]], q[0] == aba); if q[0] == aba: lado_t.text = q[1]
	limpa(lado_v)
	for s in m.s:
		if s.tt != "": var t := rot(s.tt, 20, Color("#1d3f86")); lado_v.add_child(t); lado_v.add_child(HSeparator.new())
		enche(lado_v, s, "lado")
	lado.visible = true; await get_tree().process_frame; lado_r.scroll_vertical = y
var curta := false; var vez_via := 0; var ult_band := {}
func encolhe(sim: bool) -> void: # bandeja recolhida: só o que foi escolhido, com "Trocar"
	if ult_band.is_empty() or curta == sim: return
	curta = sim; bandeja(ult_band)
const ICO_Z := {"1": "casa", "2": "loja", "6": "fabrica", "3": "planta", "v": "mata", "7": "cruz", "8": "limpar", "0": "limpar"}
const ICO_S := {"terra": "trilha", "calc": "ped", "asf": "via", "ave": "via", "luz": "luz", "esg": "cano", "agu": "que", "tudo": "dest", "vias": "via", "predios": "casa", "mata": "mata", "bat": "binoculo", "gra": "mochila", "ent": "montes", "can": "barco"}
const PASSO := 214 # largura de um cartão mais o vão
func vaza() -> String: # confere se algo da bandeja passa da moldura (testes/bandeja)
	var R := band.get_global_rect().grow(0.5); var fila: Array[Node] = [band_v]
	while not fila.is_empty():
		var n: Node = fila.pop_back()
		if n is Control and n.visible and n != band_v:
			var q: Rect2 = n.get_global_rect(); if q.size.y > 0 and (q.position.y < R.position.y or q.end.y > R.end.y or (not n.get_parent() is GridContainer and not n is GridContainer and not _na_grade(n) and (q.position.x < R.position.x or q.end.x > R.end.x))): return "%s %s fora de %s" % [n.get_class(), q, R]
		fila.append_array(n.get_children())
	return ""
func _na_grade(n: Node) -> bool: # o que rola para o lado dentro da faixa pode passar da largura
	while n != null and n != band:
		if n is GridContainer: return true
		n = n.get_parent()
	return false
func bandeja(m: Dictionary) -> void:
	for q in ferr: aperta(ferr[q], q == m.f)
	if m.f != "ver": ficha.visible = false; if aba != "": fecha_aba()
	var pos := 0; var velha: Node = band_v.get_node_or_null("rolo"); if velha and not ult_band.is_empty() and ult_band.get("cat") == m.cat: pos = velha.scroll_horizontal
	ult_band = m; band_v.custom_minimum_size.x = 0.0 if curta or m.f != "obra" else minf(LARGA, _cabe()); limpa(band_v); band.visible = not m.bt.is_empty(); pista(m.dica)
	if not band.visible: return
	if curta and m.f == "via": # escolhido o tipo de via, o menu some e sobra a vista. Tocar em Vias abre de novo
		band.visible = false; var q := ""; for b in m.bt: if b.on > 0 and q == "": q = b.t
		pista("%s. Clique onde começa e onde termina. Para trocar, toque em Vias." % q); var vez := Time.get_ticks_msec(); vez_via = vez
		await get_tree().create_timer(6.0).timeout
		if vez_via == vez and curta and ult_band.get("f") == "via": dica.visible = false
		return
	if curta:
		var l := linha(10); band_v.add_child(l); var n := []; var img := ""
		for b in m.bt: if b.on > 0 and not b.ds.has("c"): n.append(b.t); if img == "": img = str(b.ds.get("s", "z" + str(b.ds.get("z1", ""))))
		if img in ICO_S: l.add_child(ico(ICO_S[img], 24, Color("#1d3f86")))
		elif img.begins_with("z") and ICO_Z.has(img.substr(1)): l.add_child(ico(ICO_Z[img.substr(1)], 24, Color("#1d3f86")))
		elif img != "": var f := _foto(img, Vector2(76, 48)); if f: l.add_child(f)
		l.add_child(rot(" ".join(n) if n.size() < 3 else ", ".join(n), 18, TINTA)); l.add_child(bot("Trocar", func(): encolhe(false), "papel")); l.add_child(bot("Fechar", func(): pediu.emit("ferr", "ver"), "papel")); band.reset_size(); return
	if m.f == "obra":
		var c := fluxo(); band_v.add_child(c); band_v.add_child(HSeparator.new()); var lr := linha(8); band_v.add_child(lr); var r := ScrollContainer.new(); r.name = "rolo"; r.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; r.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; r.custom_minimum_size = Vector2(maxi(1, int((band_v.custom_minimum_size.x - 92.0 + 9.0) / PASSO)) * PASSO - 8, 138); lr.alignment = BoxContainer.ALIGNMENT_CENTER # só cartões inteiros
		var st := []; for q in [["esq", -1], ["dir", 1]]: var b := bot_ico(q[0], "", func(): create_tween().tween_property(r, "scroll_horizontal", (roundi(r.scroll_horizontal / PASSO) + q[1] * maxi(1, int(r.size.x / PASSO) - 1)) * PASSO, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC), Vector2(38, 84), true, "papel", 18.0); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; st.append(b)
		lr.add_child(st[0]); lr.add_child(r); lr.add_child(st[1]); var o := GridContainer.new(); o.add_theme_constant_override("h_separation", 8); o.add_theme_constant_override("v_separation", 8); r.add_child(o); var nc: int = m.bt.filter(func(b): return not b.ds.has("c")).size(); o.columns = maxi(ceili(nc / 2.0), maxi(1, int((r.custom_minimum_size.x + 8.0) / PASSO)))
		for b in m.bt:
			var ds: Dictionary = b.ds
			if ds.has("c"): var n := bot(b.t, func(): tocou.emit("bandeja", ds), "papel"); veste(n, "papel", 15.0); n.toggle_mode = true; n.button_pressed = b.on > 0; c.add_child(n)
			else: o.add_child(cartao(b, ds))
		band.reset_size(); await get_tree().process_frame
		if is_instance_valid(c): c.custom_minimum_size.y = c.get_line_count() * 34.0 - 4.0; band.reset_size() # as abas em duas linhas empurram a bandeja, não os cartões
		if is_instance_valid(r): r.scroll_horizontal = roundi(float(pos) / PASSO) * PASSO; for b in st: b.visible = o.get_combined_minimum_size().x > r.size.x + 4
		return
	var f := _fila()
	for q in m.it: # ruas, zonas, destruir, explorar: blocos com desenho
		if q.has("x"):
			if m.f == "via": continue
			if m.f == "expl": var t := rot(q.x, 14, SEPIA); t.size_flags_vertical = Control.SIZE_SHRINK_CENTER; f.add_child(t); continue
			f = _fila(); var t := rot(q.x, 15, SEPIA); t.size_flags_vertical = Control.SIZE_SHRINK_CENTER; f.add_child(t); continue
		var b: Dictionary = m.bt[int(q.b)]; var ds: Dictionary = b.ds; var ic: String = ICO_Z.get(str(ds.z1), "zona") if ds.has("z1") else ICO_S.get(str(ds.get("s", "")), ""); var n: Button
		if ic != "": n = _bloco(b, ds, ic, m.f)
		else: n = bot("", func(): tocou.emit("bandeja", ds), "papel"); n.disabled = b.off > 0; n.toggle_mode = b.on > 0; n.button_pressed = b.on > 0; dentro(n, b, false); n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		f.add_child(n)
	for g in band_v.get_children(): # em janela estreita, a fila quebra em duas
		if not g is HFlowContainer or g.is_queued_for_deletion(): continue
		var w := -6.0
		for k in g.get_children(): w += k.get_combined_minimum_size().x + 6.0
		g.custom_minimum_size.x = minf(ceilf(w) + 1.0, _cabe())
	band.reset_size(); await get_tree().process_frame; band.reset_size()
func _cabe() -> float: return (raiz.size.x - 316.0 - 94.0 if raiz.size.x < 1640.0 else raiz.size.x - 2 * 316.0) - 62.0 # largura livre entre o minimapa e a coluna da direita
func _fila() -> HFlowContainer: var f := HFlowContainer.new(); vigia(f); f.add_theme_constant_override("h_separation", 6); f.add_theme_constant_override("v_separation", 6); band_v.add_child(f); return f
static func _curto(t: String) -> String: return {"Primeiros passos": "Início", "Ensino e cultura": "Ensino", "Cheias e secas": "Águas"}.get(t, t)
static var antigo := false # antes da praça ajardinada, a ermida é de madeira
static func _foto(k: String, t: Vector2) -> Control:
	var p := "res://interface/pequenas/%s.webp" % {"pal": "forte", "": "fazenda", "ermida": "ermida_m" if antigo else "ermida"}.get(k, k); if not ResourceLoader.exists(p): return null
	var i := TextureRect.new(); i.texture = load(p); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.custom_minimum_size = t; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; return i
func _bloco(b: Dictionary, ds: Dictionary, ic: String, f: String) -> Button:
	var n := bot("", func(): tocou.emit("bandeja", ds), "papel"); n.toggle_mode = b.on > 0; n.button_pressed = b.on > 0; n.disabled = b.off > 0; var c := Color.WHITE if b.on > 0 else (TINTA if not b.off > 0 else Color("#8f7f61")); var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 0); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; n.add_child(v)
	v.add_child(ico("cadeado" if b.off > 0 else ic, 26, c)); var t := rot("Ofícios e indústria" if str(b.t) == "Oficinas e indústria" else b.t, 15 if f != "zona" else 13, c); t.add_theme_font_override("font", letra("sans700")); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t); var x := str(b.d); n.tooltip_text = x; var w := 118.0
	if x != "" and f != "zona": var e := rot(x.get_slice(";", 0) if f != "expl" else x.get_slice(" e ", 0), 12, Color(c, 0.8)); e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; vigia(e); e.max_lines_visible = 2; e.custom_minimum_size.x = 128; v.add_child(e); w = 148.0; v.offset_left = 9; v.offset_right = -9
	n.custom_minimum_size = Vector2(108.0 if f == "zona" else w, 66 if f == "zona" else 92); return n
func cartao(b: Dictionary, ds: Dictionary) -> Button: # uma construção: desenho pequeno, nome e preço. O resto fica na dica
	var n := bot("", func(): tocou.emit("bandeja", ds), "papel"); n.disabled = b.off > 0; n.toggle_mode = b.on > 0; n.button_pressed = b.on > 0; n.custom_minimum_size = Vector2(PASSO - 8, 65); n.clip_contents = true; var c := Color.WHITE if b.on > 0 else (TINTA if not b.off > 0 else Color("#8f7f61"))
	var l := linha(7); l.set_anchors_preset(Control.PRESET_FULL_RECT); l.offset_left = 7; l.offset_right = -7; l.offset_top = 4; l.offset_bottom = -7; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; n.add_child(l)
	var f := _foto(str(ds.get("s", "")), Vector2(58, 42)); if f == null: f = ico(ICO_S.get(str(ds.get("s", "")), "obra"), 30, c); f.custom_minimum_size.x = 58
	f.size_flags_vertical = Control.SIZE_SHRINK_CENTER; l.add_child(f)
	if b.off > 0: f.modulate = Color(0.78, 0.76, 0.72, 0.75)
	var v := coluna(-1); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.add_child(v)
	var t := rot(b.t, 14, c); t.add_theme_font_override("font", letra("sans700")); t.clip_text = true; t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; v.add_child(t); var d := str(b.d); n.tooltip_text = b.t + ("\n" + d if d != "" else "")
	var a := RegEx.create_from_string("([\\d.]+) contos, (\\d+) m").search(d)
	if a == null:
		var e := rot(d, 12, Color(c, 0.85)); e.clip_text = true; e.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; v.add_child(e); return n
	var o := Color("#9a5f0c") if not b.on > 0 else OURO; var l1 := linha(3); l1.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(l1); l1.add_child(ico("contos", 13, o)); l1.add_child(rot(a.get_string(1), 13, c)); var es := Control.new(); es.custom_minimum_size.x = 4; l1.add_child(es); l1.add_child(ico("relogio", 13, o)); l1.add_child(rot(a.get_string(2) + " m", 13, c))
	var fal := [] # só o material que falta: o que já há não pede atenção
	for q in RegEx.create_from_string("([^\\d,\\n(]+) ([\\d.]+) \\(há ([\\d.]+)\\)").search_all(d): if int(q.get_string(3).replace(".", "")) < int(q.get_string(2).replace(".", "")): fal.append(q.get_string(1).strip_edges().to_lower())
	if fal.size(): var e := rot("falta " + ", ".join(fal), 12, BRASA if not b.on > 0 else RUIM); e.clip_text = true; e.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; v.add_child(e)
	return n
var etq: Label; var zona_b: Button; const NOME_Z := {1: "Moradia", 2: "Comércio", 3: "Lavoura", 4: "Mata e bosque", 6: "Ofícios e indústria", 7: "Cemitério", 8: "Depósito de lixo"}
var leg_z := false
func zonas(v: bool) -> void: # botão aceso e legenda das cores
	zona_b.set_pressed_no_signal(mapa_zona.call())
	if v: legenda({"nm": "Zonas", "l": NOME_Z.keys().map(func(k): return [Mapa.COR_Z[k].to_html(false), NOME_Z[k]])}); leg_z = true
	elif leg_z: legenda({"l": []}); leg_z = false
var mapa_zona: Callable
func etiqueta(t: String, ruim := false) -> void: # o que se lê ao lado do mouse
	if etq == null: etq = rot("", 14); etq.add_theme_stylebox_override("normal", Placa.faz("nota", 9, 7)); etq.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.add_child(etq); raiz.move_child(etq, 1)
	etq.text = t; etq.visible = t != "" and no_jogo.visible; etq.add_theme_color_override("font_color", Color("#ffa58c") if ruim else CLARO); etq.reset_size(); etiqueta_em(rato)
var rato := Vector2.ZERO
func etiqueta_em(p: Vector2) -> void:
	rato = p; if etq: var q := p / raiz.scale + Vector2(22, 20); etq.position = q.min(raiz.size - etq.size - Vector2(8, 8))
func pista(t: String, ruim := false) -> void: dica.text = t.replace(" O tracejado branco é o perímetro urbano.", ""); dica.visible = t != ""; dica.add_theme_color_override("font_color", Color("#ffa58c") if ruim else CLARO)

func mostra_ficha(m: Dictionary) -> void:
	limpa(ficha_v); ficha_t.text = ""; ficha.visible = not m.get("it", []).is_empty()
	if not ficha.visible: return
	if aba != "": fecha_aba()
	vista.visible = false; graf.visible = false; enche(ficha_v, m, "ficha"); if ficha_t.text == "": ficha_t.text = {"praca": "Marco zero", "fundar": "Este lugar"}.get(m.get("k", ""), "Detalhes")
	if m.get("podeHs", 0): ficha_v.add_child(HSeparator.new()); ficha_v.add_child(texto("\u0001Prédio histórico.\u0002 Não será substituído com o passar dos anos." if m.hs else "Prédio comum. Com o passar dos anos, pode dar lugar a outro.", 14, true)); ficha_v.add_child(bot("Retirar a proteção" if m.hs else "Marcar como histórico", func(): pediu.emit("historico", m.id), "papel"))
	for k in 2: await get_tree().process_frame
	_altura(ficha_r, ficha_v, raiz.size.y - 300 - (band.size.y if band.visible else 0.0)); ficha.reset_size()
func janela(m: Dictionary) -> void: # vazio fecha
	var ch := JSON.stringify(m); if ch == ult_jan: return
	ult_jan = ch; limpa(jan_v); jan.visible = not m.is_empty()
	if m.is_empty(): return
	jan_t.text = m.tit; jan_s.text = str(m.get("sub", "")); jan_s.visible = jan_s.text != ""
	enche(jan_v, m, "janela", m.bt.size() <= 6 and m.bt.any(func(b): return str(b.d) != ""))
	if m.get("fecha", true): var l := linha(); l.alignment = BoxContainer.ALIGNMENT_END; l.add_child(bot("Fechar", func(): pediu.emit("fecha_janela", 0), "papel")); jan_v.add_child(l)
	_mede_jan()
func _mede_jan() -> void:
	jan_r.scroll_vertical = 0; jan_r.custom_minimum_size = Vector2(minf(660, raiz.size.x - 90), 60); for k in 2: await get_tree().process_frame
	_altura(jan_r, jan_v, raiz.size.y - 170)
func pergunta(t: String, x: String, l: Array) -> void: # janela própria do jogo: l = [[texto, função], ...]
	ult_jan = "própria"; limpa(jan_v); jan.visible = true; jan_t.text = t; jan_s.visible = false; if x != "": jan_v.add_child(texto(x, 16, true))
	var f := fluxo(); jan_v.add_child(f); for q in l: f.add_child(bot(q[0], q[1], "papel"))
	_mede_jan()
func fecha_janela() -> void: ult_jan = ""; jan.visible = false

func epoca(nm: String, ep: String) -> void: # faixa que anuncia a nova época
	var f := painel(26); f.set_anchors_preset(Control.PRESET_CENTER_TOP); f.grow_horizontal = Control.GROW_DIRECTION_BOTH; f.offset_top = 170; f.mouse_filter = Control.MOUSE_FILTER_IGNORE; var v := coluna(2); f.add_child(v); v.add_child(ico("marco", 44, OURO)); for q in [["Começa uma nova época", 16, MEIO], [ep, 46, CLARO], ["O marco zero agora é uma %s. Há construções novas para fazer." % nm.to_lower(), 16, MEIO]]: var a := rot(q[0], q[1], q[2]); a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(a)
	raiz.add_child(f); f.modulate.a = 0.0; var w := create_tween(); w.tween_property(f, "modulate:a", 1.0, 0.5); w.tween_interval(4.5); w.tween_property(f, "modulate:a", 0.0, 0.9); w.tween_callback(f.queue_free)

class_name Galeria
extends Node
## Galeria de construções, aberta pelo menu: fotos por assunto e época e, ao tocar, a construção em 3D, que gira e pode ser sorteada de novo.
## A lista vem das regras (comando "galeria"). Nada aqui mexe na partida.
const EPOCAS := [["Todas", 0, 9999], ["Colônia", 1500, 1749], ["Vila", 1750, 1839], ["Cidade", 1840, 1899], ["Novo século", 1900, 1949], ["Metrópole", 1950, 1994], ["Hoje", 1995, 9999]]
const USOS := {"casa": "Casas", "venda": "Lojas", "oficina": "Oficinas"}
var jogo: Node; var dados := {}; var grupo := "casa"; var ep := 0; var rolagem := 0
var vp: SubViewport; var cam: Camera3D; var peca: Node3D; var giro := 0.6; var alvo := Vector3.ZERO; var dist := 30.0; var solto := 0.0; var item := {}; var nivel := 0; var sorteio := 7; var fichas := {}; var nome_t: Label
func abre() -> void:
	if dados.is_empty(): jogo.manda({"c": "galeria"}); return
	tela()
func chegou(m: Dictionary) -> void:
	dados = m; for k in m.bib.size(): m.bib[k].i = k
	tela()
func _foto_de(q: Dictionary) -> Texture2D:
	var p: String = "res://interface/modelos/%d.webp" % int(q.i) if q.has("i") else "res://interface/obras/%s.webp" % q.k
	return load(p) if ResourceLoader.exists(p) else null
static func anos(q: Dictionary) -> String:
	var a := int(q.ate); return "desde %d" % int(q.de) if a == 0 or a > 2045 else "%d a %d" % [int(q.de), a]
func _lista() -> Array:
	var l := []; var e: Array = EPOCAS[ep]
	for q in (dados.bib if USOS.has(grupo) else dados.pub):
		if (q.k if USOS.has(grupo) else q.cat) != grupo and grupo != "tudo": continue
		var fim := 9999 if int(q.ate) == 0 else int(q.ate); if ep and (int(q.de) > e[2] or fim < e[1]): continue
		l.append(q)
	l.sort_custom(func(a, b): return a.de < b.de); return l
func tela() -> void:
	larga(); var larg: float = minf(1180.0, get_viewport().get_visible_rect().size.x - 120.0); var v: VBoxContainer = jogo.folha(true, larg); v.add_theme_constant_override("separation", 9); var l := _lista()
	var cb := Painel.linha(14); v.add_child(cb); var t := Painel.rot("Galeria de construções", 32); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cb.add_child(t); var n := Painel.rot("%d %s" % [l.size(), "construção" if l.size() == 1 else "construções"], 15, Painel.MEIO); n.size_flags_vertical = Control.SIZE_SHRINK_CENTER; cb.add_child(n); cb.add_child(Painel.bot("Voltar", func(): larga(); jogo.tela_menu()))
	var f := Painel.fluxo(); v.add_child(f)
	for g in USOS: _filtro(f, USOS[g], grupo == g, func(): grupo = g; rolagem = 0; tela())
	for g in dados.cat: if g != "ini": _filtro(f, dados.cat[g], grupo == g, func(): grupo = g; rolagem = 0; tela())
	var f2 := Painel.fluxo(); v.add_child(f2)
	for k in EPOCAS.size(): _filtro(f2, EPOCAS[k][0], ep == k, func(): ep = k; rolagem = 0; tela())
	var r := ScrollContainer.new(); r.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; r.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE; r.custom_minimum_size = Vector2(larg, clampf(get_viewport().get_visible_rect().size.y - 330.0, 220.0, 620.0)); v.add_child(r); var gr := HFlowContainer.new(); Painel.vigia(gr); gr.add_theme_constant_override("h_separation", 10); gr.add_theme_constant_override("v_separation", 10); gr.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(gr)
	for q in l: gr.add_child(_cartao(q, func(): rolagem = r.scroll_vertical; mostra(q)))
	if l.is_empty(): gr.add_child(Painel.rot("Nenhuma construção deste assunto nesta época.", 17, Painel.MEIO))
	await get_tree().process_frame; if is_instance_valid(r): r.scroll_vertical = rolagem
func _filtro(f: Container, t: String, x: bool, faz: Callable) -> void: var b := Painel.bot(t, faz); b.toggle_mode = true; f.add_child(b); b.set_pressed_no_signal(x); Painel.aperta(b, x)
func _cartao(q: Dictionary, faz: Callable) -> Button:
	var n := Painel.bot("", faz, "papel"); n.custom_minimum_size = Vector2(174, 158); n.clip_contents = true; n.mouse_filter = Control.MOUSE_FILTER_PASS; var v := Painel.coluna(2); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.offset_left = 8; v.offset_right = -8; v.offset_top = 8; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; n.add_child(v)
	var i := TextureRect.new(); i.texture = _foto_de(q); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.custom_minimum_size = Vector2(158, 92); i.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(i)
	var t := Painel.rot(q.n, 15, Painel.TINTA); t.add_theme_font_override("font", Painel.letra("sans700")); t.clip_text = true; t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; v.add_child(t); v.add_child(Painel.rot(anos(q), 13, Color(Painel.TINTA, 0.75))); n.tooltip_text = q.n; return n
# ---------------------------------------------------------------- uma construção, em 3D
func mostra(q: Dictionary) -> void:
	item = q; nivel = 0; sorteio = 7 + int(q.get("i", 0)); giro = 0.6; solto = 0.0; _ficha()
func _ficha() -> void:
	if jogo.cid.arv.is_empty(): jogo.cid.prepara() # as árvores do jogo só nascem com a primeira cidade
	larga(); var tela_t := get_viewport().get_visible_rect().size; var larg: float = minf(1180.0, tela_t.x - 120.0); var v: VBoxContainer = jogo.folha(true, larg); var cb := Painel.linha(14); v.add_child(cb); nome_t = Painel.rot(item.n, 32); nome_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cb.add_child(nome_t); cb.add_child(Painel.bot("Voltar à galeria", tela))
	var l := Painel.linha(20); v.add_child(l); var c := SubViewportContainer.new(); c.stretch = true; c.custom_minimum_size = Vector2(larg - 340.0, clampf(tela_t.y - 260.0, 320.0, 620.0)); l.add_child(c); c.gui_input.connect(_arrasta); c.mouse_default_cursor_shape = Control.CURSOR_DRAG
	vp = SubViewport.new(); vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; c.add_child(vp); var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("#cfe0ea"); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("#c8d6de"); env.ambient_light_energy = 0.8; env.tonemap_mode = Environment.TONE_MAPPER_AGX
	var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we); var s := DirectionalLight3D.new(); s.light_energy = 1.8; s.light_color = Color(1, 0.94, 0.84); s.shadow_enabled = true; s.directional_shadow_max_distance = 260.0; vp.add_child(s); s.look_at_from_position(Vector3(-4.5, 5.5, 7.5), Vector3.ZERO); cam = Camera3D.new(); cam.fov = 32.0; cam.far = 1200.0; vp.add_child(cam); cam.current = true
	var d := Painel.coluna(9); d.custom_minimum_size.x = 300; l.add_child(d); fichas = {ano = Painel.rot("", 18, Painel.OURO), txt = Painel.texto("", 15)}; d.add_child(fichas.ano); d.add_child(fichas.txt)
	if item.has("ev") and not item.ev.is_empty():
		d.add_child(Painel.rot("Evolução", 17)); var todas := [{m = 0, n = item.n, de = item.de}]; todas.append_array(item.ev)
		for e in todas: var b := Painel.bot("%s, %d" % [e.n, int(e.de)], func(): nivel = int(e.m); _ergue(); _marca_ev(d)); b.toggle_mode = true; b.set_meta("nv", int(e.m)); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; d.add_child(b)
	d.add_child(Painel.bot("Sortear outra versão", func(): sorteio += 31; _ergue())); d.add_child(Painel.texto("Arraste para girar. Cada construção da cidade é sorteada dentro do seu modelo: cores, janelas e telhado mudam de uma para outra.", 13)); _marca_ev(d); _ergue()
func _marca_ev(d: Node) -> void:
	for b in d.get_children(): if b is Button and b.has_meta("nv"): b.set_pressed_no_signal(b.get_meta("nv") == nivel); Painel.aperta(b, b.get_meta("nv") == nivel)
func _ergue() -> void:
	if peca: peca.queue_free()
	peca = Node3D.new(); vp.add_child(peca); var de := int(item.de); var tx := str(item.get("d", "")); var nome := str(item.n); var fim := 2030 if int(item.ate) == 0 else mini(int(item.ate), 2030)
	for e in item.get("ev", []): if int(e.m) == nivel: de = int(e.de); tx = str(e.d); nome = str(e.n)
	var r := RandomNumberGenerator.new(); r.seed = sorteio; var b := {"k": item.k, "id": sorteio, "i": 11, "y": r.randi_range(de, maxi(de, mini(de + 45, fim))), "l": 1, "ob": 0, "m": nivel}; var tam := Vector2(12, 12)
	if item.has("i"): b.mod = item.n; var an: Array = item.an if item.an is Array else [item.an]; b.l = clampi(r.randi_range(int(an[0]), int(an[-1])), 1, 8); tx = "Modelo de %s. Aparece conforme a época, a renda de quem constrói e o lugar." % {"casa": "moradia", "venda": "loja", "oficina": "oficina"}[item.k]
	else: tam = Vector2(item.tam[0], item.tam[1]) * 12.0
	fichas.ano.text = anos(item) if nivel == 0 else "desde %d" % de; fichas.txt.text = tx; nome_t.text = nome
	var m := Malha.new(); var R := tam.length() * 0.5; var H := 8.0
	if Cidade.VERDES.has(item.k):
		if item.k == "jardim" and nivel: var n := Node3D.new(); peca.add_child(n); Passeio.faz(n, Vector2(-900, -900), 24.0, 0.0, jogo.cid.arv, sorteio); n.position = Vector3(900, -Mapa.altura(-900, -900), 900)
		else:
			for k in int(Cidade.VERDES[item.k]): var a := k * 2.4; Praca._arv(peca, jogo.cid.arv, r.randi(), Vector3(cos(a), 0, sin(a)) * lerpf(5.2, tam.length() * 0.48, sqrt((k + 0.3) / float(Cidade.VERDES[item.k]))), 0.85, a)
			if item.k not in ["bosque", "horto"]: # caminhos em cruz e chafariz, como na cidade
				for v in 4: var d := Vector3(cos(v * PI / 4), 0, sin(v * PI / 4)); var l := Vector3(-d.z, 0, d.x) * 0.9; var c := d * R * 0.95; var y := Vector3(0, 0.03 + v * 0.004, 0); m.quad("terra", -c - l + y, -c + l + y, c + l + y, c - l + y, Color(1.0, 0.94, 0.86))
				m.torno("cais", Vector3.ZERO, [Vector2(4.0, 0), Vector2(4.0, 0.08), Vector2(0, 0.08)], 24); m.torno("cantaria", Vector3.ZERO, [Vector2(1.7, 0), Vector2(1.7, 0.55), Vector2(1.45, 0.55), Vector2(1.45, 0.3), Vector2(0.3, 0.3), Vector2(0.22, 1.5), Vector2(0.7, 1.7), Vector2(0, 1.75)], 20)
		H = 9.0
	else: var q := Familias.de(b, tam); m.T = Transform3D(Basis(), Vector3(0, 0, q.p / 2)); q.classe.constroi(m, q.d); m.T = Transform3D.IDENTITY; R = maxf(Vector2(q.w, q.p).length() * 0.5, 6.0); H = q.h
	m.torno("grama", Vector3(0, -0.6, 0), [Vector2(R * 1.25, 0), Vector2(R * 1.25, 0.58), Vector2(0, 0.58)], 64, Color(0.75, 0.85, 0.62)); var i := MeshInstance3D.new(); i.mesh = m.pronta(Materiais.de); peca.add_child(i)
	var cx := i.mesh.get_aabb(); H = maxf(H if Cidade.VERDES.has(item.k) else 0.0, cx.end.y); alvo = Vector3(0, H * 0.42, 0); dist = maxf(R * 1.25, H * 0.62) / tan(deg_to_rad(16.0)) * 1.12
func _arrasta(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT: giro -= e.relative.x * 0.008; solto = 4.0
func larga() -> void: vp = null; cam = null; peca = null # a página anterior some com a folha
func _process(dt: float) -> void:
	if cam == null or not is_instance_valid(cam): return
	solto = maxf(solto - dt, 0.0); if solto == 0.0: giro += dt * 0.22
	var d := Vector3(sin(giro), 0.46, cos(giro)).normalized(); cam.look_at_from_position(alvo + d * dist, alvo)

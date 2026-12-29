extends Node3D
## Etapa 1 do Marco Zero: o bairro de teste.
var bairro := Bairro.new(); var amb: Ambiente; var cam: CameraLivre; var ui := CanvasLayer.new(); var qual := 2; var fps: Label; var painel: Control; var aviso: Label; var botoes := {}; var relogio: Label; var regua: HSlider; var medindo := false; var barra: ProgressBar; var fala: Label; var capa: Control; var passa := false; var ficha: PanelContainer; var f_nome: Label; var f_txt: Label; var f_bt: Button; var escolhido := {}; var moldura := MeshInstance3D.new()
const NIVEIS := ["Baixa", "Média", "Alta", "Máxima"]

func _ready() -> void:
	var tema := Theme.new(); tema.default_font_size = 15; capa_inicial(); amb = Ambiente.new(); add_child(amb); cam = CameraLivre.new(); add_child(cam); cam.current = true; ui.layer = 2; add_child(ui)
	add_child(bairro); bairro.andou.connect(func(p, t): barra.value = p * 100; fala.text = t); await get_tree().process_frame; await get_tree().process_frame; get_viewport().disable_3d = true; await bairro.monta(); get_viewport().disable_3d = false; amb.bairro = bairro; amb.aplica()
	var placa := RenderingServer.get_video_adapter_name(); qual = 1 if placa.containsn("apple") or placa.containsn("intel") else (0 if placa.containsn("llvmpipe") else 2)
	monta_painel(); qualidade(qual); get_window().size_changed.connect(func(): qualidade(qual)); var a := OS.get_cmdline_user_args()
	if a.size() > 0 and a[0] == "foto": fotos(a); return
	if a.size() > 0 and a[0] == "medir": await medir(); print(aviso.text); get_tree().quit(); return # conferência sem tela
	barra.value = 100; for k in 6: await get_tree().process_frame
	ajusta()
	var tw := create_tween(); tw.tween_property(capa, "modulate:a", 0.0, 0.7); tw.tween_callback(capa.queue_free)

func capa_inicial() -> void:
	var l := CanvasLayer.new(); l.layer = 5; add_child(l); capa = ColorRect.new(); capa.color = Color("#11171c"); capa.set_anchors_preset(Control.PRESET_FULL_RECT); l.add_child(capa); var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_CENTER); v.grow_horizontal = Control.GROW_DIRECTION_BOTH; v.grow_vertical = Control.GROW_DIRECTION_BOTH; v.custom_minimum_size.x = 420; v.add_theme_constant_override("separation", 14); capa.add_child(v)
	var t := rotulo("Marco Zero", 54); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t); var s := rotulo("Etapa 1: bairro de teste", 17, Color("#9fb0b8")); s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(s)
	barra = ProgressBar.new(); barra.show_percentage = false; barra.custom_minimum_size.y = 6; barra.add_theme_stylebox_override("background", caixa_cor(Color("#26323a"), 3, 0)); barra.add_theme_stylebox_override("fill", caixa_cor(Color("#e6b04a"), 3, 0)); v.add_child(barra); fala = rotulo("Preparando", 15, Color("#9fb0b8")); fala.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(fala)

func rotulo(t: String, s := 15, c := Color("#f2efe6")) -> Label: var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", s); l.add_theme_color_override("font_color", c); return l
func caixa_cor(c: Color, r := 8, m := 10) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_content_margin_all(m); return s

func botao(t: String, f: Callable, grupo := "", id := 0) -> Button:
	var b := Button.new(); b.text = t; b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_size_override("font_size", 15); b.add_theme_color_override("font_color", Color("#f2efe6"))
	for e in [["normal", "#2a363e"], ["hover", "#3a4a54"], ["pressed", "#e6b04a"], ["hover_pressed", "#e6b04a"]]: var s := caixa_cor(Color(e[1]), 6, 7); s.content_margin_left = 13; s.content_margin_right = 13; b.add_theme_stylebox_override(e[0], s)
	for e in ["font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(e, Color("#1a1d1f"))
	b.pressed.connect(f); if grupo != "": b.toggle_mode = true; botoes[grupo + str(id)] = b
	return b
func marca(g: String, id: int) -> void:
	for k in botoes: if k.begins_with(g): botoes[k].set_pressed_no_signal(k == g + str(id))

func monta_painel() -> void:
	var esc := maxf(1.0, DisplayServer.screen_get_scale()); ui.scale = Vector2.ONE * esc; ui.follow_viewport_enabled = false
	painel = Control.new(); painel.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(painel); var aj := func(): painel.size = Vector2(get_window().size) / esc
	aj.call(); get_window().size_changed.connect(aj)
	var topo := PanelContainer.new(); topo.add_theme_stylebox_override("panel", caixa_cor(Color(0.07, 0.09, 0.11, 0.78), 9, 11)); topo.position = Vector2(16, 16); painel.add_child(topo); fps = rotulo("", 15); topo.add_child(fps)
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", caixa_cor(Color(0.07, 0.09, 0.11, 0.82), 11, 13)); p.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); p.grow_horizontal = Control.GROW_DIRECTION_BOTH; p.grow_vertical = Control.GROW_DIRECTION_BEGIN; p.offset_bottom = -16; p.offset_top = -16; painel.add_child(p); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 9); p.add_child(v)
	var l1 := HBoxContainer.new(); l1.add_theme_constant_override("separation", 6); v.add_child(l1)
	for i in CameraLivre.VISTAS.size(): l1.add_child(botao("%d  %s" % [i + 1, CameraLivre.VISTAS[i][0]], func(): cam.vista(i)))
	var l2 := HBoxContainer.new(); l2.add_theme_constant_override("separation", 6); l2.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(l2)
	l2.add_child(rotulo("Hora", 15, Color("#9fb0b8"))); regua = HSlider.new(); regua.min_value = 0; regua.max_value = 24; regua.step = 0.05; regua.value = amb.hora; regua.custom_minimum_size = Vector2(150, 0); regua.size_flags_vertical = Control.SIZE_SHRINK_CENTER; regua.focus_mode = Control.FOCUS_NONE; regua.value_changed.connect(func(h): amb.hora = fmod(h, 24.0); amb.aplica(); hora_txt()); l2.add_child(regua); relogio = rotulo("", 15); relogio.custom_minimum_size.x = 46; l2.add_child(relogio)
	var pt := botao("Passar o tempo", func(): passa = botoes["tempo0"].button_pressed, "tempo", 0); l2.add_child(pt); l2.add_child(VSeparator.new())
	for i in 3: l2.add_child(botao(["Sol", "Vento", "Chuva"][i], func(): amb.clima = i; marca("clima", i), "clima", i))
	l2.add_child(VSeparator.new()); l2.add_child(rotulo("Qualidade", 15, Color("#9fb0b8")))
	for i in 4: l2.add_child(botao(NIVEIS[i], func(): qualidade(i), "qual", i))
	l2.add_child(VSeparator.new()); l2.add_child(botao("Medir", medir)); l2.add_child(botao("Foto", foto)); l2.add_child(botao("Sair", func(): get_tree().quit()))
	var aju := rotulo("Arraste para mover   Botão direito gira   Roda aproxima   WASD anda   Clique num prédio para protegê-lo   H esconde o painel   F11 tela cheia", 13, Color("#9fb0b8")); aju.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(aju)
	aviso = rotulo("", 17); aviso.add_theme_stylebox_override("normal", caixa_cor(Color(0.07, 0.09, 0.11, 0.9), 11, 18)); aviso.set_anchors_preset(Control.PRESET_CENTER_TOP); aviso.grow_horizontal = Control.GROW_DIRECTION_BOTH; aviso.offset_top = 90; aviso.visible = false; painel.add_child(aviso); marca("clima", 0); hora_txt()
	# ficha do prédio escolhido
	ficha = PanelContainer.new(); ficha.add_theme_stylebox_override("panel", caixa_cor(Color(0.07, 0.09, 0.11, 0.88), 11, 15)); ficha.set_anchors_preset(Control.PRESET_TOP_RIGHT); ficha.grow_horizontal = Control.GROW_DIRECTION_BEGIN; ficha.offset_right = -16; ficha.offset_left = -16; ficha.offset_top = 16; ficha.visible = false; painel.add_child(ficha)
	var fv := VBoxContainer.new(); fv.custom_minimum_size.x = 290; fv.add_theme_constant_override("separation", 9); ficha.add_child(fv); f_nome = rotulo("", 19); fv.add_child(f_nome); f_txt = rotulo("", 14, Color("#b9c6cc")); f_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; fv.add_child(f_txt)
	f_bt = botao("", func(): Historico.alterna(escolhido.id); bairro.mostra_selos(); mostra_ficha()); fv.add_child(f_bt); cam.clicou.connect(escolhe); add_child(moldura); moldura.layers = 2; moldura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func escolhe(p: Vector2) -> void: escolhido = bairro.acha(cam.project_ray_origin(p), cam.project_ray_normal(p)); mostra_ficha()
func mostra_ficha() -> void:
	ficha.visible = not escolhido.is_empty(); moldura.visible = ficha.visible
	if escolhido.is_empty(): return
	var h := Historico.e(escolhido.id); f_nome.text = escolhido.nome; f_bt.text = "Retirar a proteção" if h else "Marcar como histórico"
	f_txt.text = "Prédio histórico. Não será substituído com o passar dos anos." if h else "Prédio comum. Com o passar dos anos, pode dar lugar a outro mais novo."
	# contorno no chão
	var c: AABB = escolhido.caixa; var im := ImmediateMesh.new(); var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color("#ffc85a"); mt.cull_mode = BaseMaterial3D.CULL_DISABLED; im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, mt)
	var x0 := c.position.x - 0.15; var x1 := c.end.x + 0.15; var z0 := c.position.z - 0.15; var z1 := c.end.z + 0.15; var g := 0.22
	for q in [[x0 - g, z1, x1 + g, z1 + g], [x0 - g, z0 - g, x1 + g, z0], [x0 - g, z0, x0, z1], [x1, z0, x1 + g, z1]]:
		for v in [[0, 1], [2, 1], [2, 3], [0, 1], [2, 3], [0, 3]]: im.surface_add_vertex(Vector3(q[v[0]], 0.12, q[v[1]]))
	im.surface_end(); moldura.mesh = im; moldura.transform = escolhido.t
func hora_txt() -> void: relogio.text = "%02d:%02d" % [int(amb.hora), int(fmod(amb.hora, 1.0) * 60)]

func qualidade(q: int) -> void:
	qual = q; marca("qual", q); var v := get_viewport(); var e := amb.env; var mac := OS.get_name() == "macOS"; var px := float(get_window().size.x * get_window().size.y); var alvo: float = [1.2e6, 2.1e6, 3.8e6, 9.0e6][q] # pontos desenhados de verdade; o resto é ampliado
	v.scaling_3d_scale = clampf(sqrt(alvo / px), 0.4, 1.0); v.scaling_3d_mode = Viewport.SCALING_3D_MODE_METALFX_SPATIAL if mac else Viewport.SCALING_3D_MODE_FSR; if v.scaling_3d_scale > 0.99: v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	v.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_4X][q]; v.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q < 2 else Viewport.SCREEN_SPACE_AA_DISABLED; v.use_taa = q == 3
	e.ssao_enabled = q > 0; e.ssil_enabled = q > 2; e.ssr_enabled = q > 1; e.sdfgi_enabled = q > 2; e.sdfgi_use_occlusion = true; e.sdfgi_cascades = 5; e.sdfgi_max_distance = 220.0; e.volumetric_fog_enabled = q > 2; e.volumetric_fog_density = 0.0022; e.volumetric_fog_length = 120.0
	RenderingServer.directional_shadow_atlas_set_size([2048, 4096, 4096, 8192][q], true); RenderingServer.directional_soft_shadow_filter_set_quality([1, 2, 3, 4][q]); amb.sol.directional_shadow_max_distance = [90.0, 130.0, 170.0, 220.0][q]; amb.sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if q == 0 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	Plantas.qualidade([0.3, 0.55, 1.0, 1.0][q], [22.0, 32.0, 44.0, 56.0][q]); amb.liga_reflexo([0.0, 0.33, 0.5, 0.75][q]); amb.gotas.amount = [1500, 3000, 5000, 8000][q]

## Logo ao abrir, baixa a qualidade se o computador não acompanhar
func ajusta() -> void:
	await get_tree().create_timer(1.5).timeout
	while qual > 0 and not medindo:
		var n := 0; var t0 := Time.get_ticks_usec(); var q := qual
		while Time.get_ticks_usec() - t0 < 2_000_000: await get_tree().process_frame; n += 1
		if medindo or qual != q or n >= 64: return
		qualidade(qual - 1); diz("Qualidade ajustada para %s, para o jogo correr melhor.\nVocê pode mudar no painel." % NIVEIS[qual], 6); await get_tree().create_timer(1.0).timeout

func _process(dt: float) -> void:
	if fps == null: return
	if Engine.get_process_frames() % 12 == 0: var f := Engine.get_frames_per_second(); fps.text = "%d quadros por segundo   %s" % [f, NIVEIS[qual]]; fps.add_theme_color_override("font_color", Color("#9fd68a") if f >= 55 else (Color("#e6c04a") if f >= 30 else Color("#e8836a")))
	if passa and not medindo: amb.hora = fmod(amb.hora + dt * 0.35, 24.0); amb.aplica(); regua.set_value_no_signal(amb.hora); hora_txt()

func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo or fps == null: return
	if e.keycode == KEY_H: painel.visible = not painel.visible; bairro.selos.visible = painel.visible; moldura.visible = painel.visible and not escolhido.is_empty()
	elif e.keycode == KEY_F11: get_window().mode = Window.MODE_WINDOWED if get_window().mode != Window.MODE_WINDOWED else Window.MODE_FULLSCREEN
	elif e.keycode == KEY_ESCAPE and painel.visible == false: painel.visible = true
	elif e.keycode >= KEY_1 and e.keycode <= KEY_8: cam.vista(e.keycode - KEY_1)

func pasta() -> String: var p := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join("Marco Zero"); return p if DirAccess.make_dir_recursive_absolute(p) == OK else OS.get_user_data_dir()
func grava(nome: String) -> String:
	var t := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_"); var p := pasta().path_join("%s_%s.png" % [nome, t]); var im := get_viewport().get_texture().get_image()
	if im: im.save_png(p)
	return p
func diz(t: String, s: float) -> void: aviso.text = t; aviso.visible = true; var x := t; await get_tree().create_timer(s).timeout; if aviso.text == x: aviso.visible = false
func foto() -> void: painel.visible = false; moldura.visible = false; bairro.selos.visible = false; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var p := grava("foto"); painel.visible = true; bairro.selos.visible = true; moldura.visible = not escolhido.is_empty(); diz("Foto salva em\n" + p, 5)

## Passeio de 40 segundos por seis lugares, com relatório
func medir() -> void:
	if medindo: return
	medindo = true; cam.livre = false; var vs := DisplayServer.window_get_vsync_mode(); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var h := amb.hora; var cl := amb.clima; amb.clima = 0; amb.hora = 16.2; amb.aplica(); var linhas := []; var todos := PackedFloat32Array(); painel.visible = false
	for i in [0, 1, 3, 4, 5, 6]:
		cam.vista(i, true); for k in 20: await get_tree().process_frame
		var T := PackedFloat32Array(); var ini := Time.get_ticks_usec(); var ant := ini; var g0 := cam.giro
		while Time.get_ticks_usec() - ini < 6_500_000: cam.giro = g0 + 0.5 * sin((Time.get_ticks_usec() - ini) / 6.5e6 * PI); await get_tree().process_frame; var ag := Time.get_ticks_usec(); T.append((ag - ant) / 1000.0); ant = ag
		todos.append_array(T); var r := resumo(T); linhas.append("%-18s %4d em média, %4d nos piores momentos" % [CameraLivre.VISTAS[i][0], r[0], r[1]])
	# quanto custa cada efeito, na vista do bairro
	cam.vista(0, true); var custo := []; var e := amb.env; var v := get_viewport(); var esc := v.scaling_3d_scale; var rf := amb.reflete; var ao := e.ssao_enabled
	for t in ["Tudo ligado", "Sem reflexo", "Sem sombras", "Sem capim", "Sem oclusão", "Metade dos pontos", "Sem construções"]:
		match t:
			"Sem reflexo": amb.liga_reflexo(0.0)
			"Sem sombras": amb.sol.shadow_enabled = false
			"Sem capim": for n in Plantas.blocos_perto + Plantas.blocos_longe: n.visible = false
			"Sem oclusão": e.ssao_enabled = false
			"Metade dos pontos": v.scaling_3d_scale = esc * 0.707
			"Sem construções": for n in bairro.obras: n.visible = false
		for k in 12: await get_tree().process_frame
		var t0 := Time.get_ticks_usec(); var nq := 0
		while Time.get_ticks_usec() - t0 < 1_800_000: await get_tree().process_frame; nq += 1
		custo.append("%-18s %4d" % [t, roundi(nq * 1e6 / (Time.get_ticks_usec() - t0))])
		amb.liga_reflexo(rf); amb.sol.shadow_enabled = true; e.ssao_enabled = ao; v.scaling_3d_scale = esc
		for n in Plantas.blocos_perto + Plantas.blocos_longe + bairro.obras: n.visible = true
	var R := resumo(todos); painel.visible = true; cam.livre = true; medindo = false; amb.hora = h; amb.clima = cl; amb.aplica(); DisplayServer.window_set_vsync_mode(vs); var w := get_window().size
	var txt := "MARCO ZERO, ETAPA 1: MEDIÇÃO\n%s, %s\nJanela %d x %d, qualidade %s, escala %.2f\n\nQuadros por segundo\n%s\n\nGERAL              %4d em média, %4d nos piores momentos\n\nO que pesa (vista do bairro)\n%s" % [OS.get_name(), RenderingServer.get_video_adapter_name(), w.x, w.y, NIVEIS[qual], get_viewport().scaling_3d_scale, "\n".join(linhas), R[0], R[1], "\n".join(custo)]
	aviso.text = txt; aviso.visible = true
	if DisplayServer.get_name() == "headless": return
	DisplayServer.clipboard_set(txt); await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var p := grava("medicao"); var f := FileAccess.open(p.replace(".png", ".txt"), FileAccess.WRITE); if f: f.store_string(txt); f.close()
	diz(txt + "\n\nTexto copiado: é só colar na conversa.\nImagem em " + p, 40)
## Quanto a placa recebe por quadro: [triângulos à vista, na sombra, no reflexo, chamadas à vista, na sombra, no reflexo], em milhares os triângulos
func carga() -> Array:
	var v := get_viewport().get_viewport_rid(); var e := amb.espelho.get_viewport_rid(); var R := RenderingServer; var o := []
	for k in [R.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME, R.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME]:
		var d := 1000 if k == R.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME else 1; o.append(R.viewport_get_render_info(v, R.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, k) / d); o.append(R.viewport_get_render_info(v, R.VIEWPORT_RENDER_INFO_TYPE_SHADOW, k) / d); o.append((R.viewport_get_render_info(e, R.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, k) + R.viewport_get_render_info(e, R.VIEWPORT_RENDER_INFO_TYPE_SHADOW, k)) / d)
	return o
func resumo(T: PackedFloat32Array) -> Array: # média e 1% pior
	var o := T.duplicate(); o.sort(); var s := 0.0; for t in o: s += t
	var n := maxi(1, o.size() / 100); var p := 0.0; for k in n: p += o[o.size() - 1 - k]
	return [roundi(1000.0 * o.size() / s), roundi(1000.0 * n / p)]

## Para conferência: godot --path . -- foto <qualidade> <pasta> <vista:hora:clima[:ui]> ...
func fotos(a: Array) -> void:
	capa.visible = false; amb.env.sky.process_mode = Sky.PROCESS_MODE_REALTIME; amb.env.sky.radiance_size = Sky.RADIANCE_SIZE_256; qualidade(int(a[1])); get_viewport().scaling_3d_scale = 1.0; cam.livre = false
	for q in a.slice(3):
		var c: PackedStringArray = q.split(":"); painel.visible = c.size() > 3; bairro.selos.visible = painel.visible; cam.vista(int(c[0]), true); amb.hora = float(c[1]); amb.clima = int(c[2]); var al: Array = [[0.32, 0.30, 0.0, 0.0], [0.80, 1.05, 0.0, 0.0], [0.97, 0.72, 1.0, 1.0]][amb.clima]; amb.nublado = al[0]; amb.vento = al[1]; amb.molhado = al[2]; amb.chuva = al[3]; amb.aplica(); regua.set_value_no_signal(amb.hora); hora_txt(); marca("clima", amb.clima)
		for k in 7: await get_tree().process_frame
		if c.size() > 4: # confere o clique e a marcação
			var pt := get_viewport().get_visible_rect().size * Vector2(float(c[4]), float(c[5])); for ap in [true, false]: var ev := InputEventMouseButton.new(); ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = ap; ev.position = pt; cam.livre = true; cam._unhandled_input(ev); cam.livre = false
			print("escolhido: ", escolhido.get("nome", "nada")); f_bt.pressed.emit()
			for k in 5: await get_tree().process_frame
		print(c[0], " ", carga())
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/b_%s.png" % [a[2], q.replace(":", "_")]); print("ok ", q)
	get_tree().quit()

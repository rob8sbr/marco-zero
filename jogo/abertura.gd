class_name Abertura
extends CanvasLayer
## Animação de abertura: uma cidade que cresce de 1500 a 2030. O filme foi gravado com o próprio jogo (ferramentas/filme); o ano e o nome são escritos aqui, por cima.
signal acabou
const FILME := "res://interface/abertura.ogv"
const TOTAL := 27.0
const ANOS := [[0.0, 1500.0], [1.2, 1500.0], [6.0, 1640.0], [10.0, 1800.0], [14.5, 1890.0], [18.5, 1950.0], [23.5, 2030.0], [27.0, 2030.0]] # as mesmas marcas de ferramentas/filme/grava.gd
var video := VideoStreamPlayer.new(); var raiz := Control.new(); var ano: Label; var nome: VBoxContainer; var pula: Label; var saindo := false; var t := 0.0
static func existe() -> bool: return ResourceLoader.exists(FILME)
static func ano_em(s: float) -> int:
	for k in ANOS.size() - 1: if s < ANOS[k + 1][0]: return int(lerpf(ANOS[k][1], ANOS[k + 1][1], maxf(s - ANOS[k][0], 0.0) / (ANOS[k + 1][0] - ANOS[k][0])))
	return 2030
func _ready() -> void:
	layer = 90; process_mode = Node.PROCESS_MODE_ALWAYS; raiz.set_anchors_preset(Control.PRESET_FULL_RECT); raiz.clip_contents = true; add_child(raiz); var b := ColorRect.new(); b.color = Color("#0a1630"); b.set_anchors_preset(Control.PRESET_FULL_RECT); raiz.add_child(b)
	var c := AspectRatioContainer.new(); c.ratio = 16.0 / 9.0; c.stretch_mode = AspectRatioContainer.STRETCH_COVER; c.set_anchors_preset(Control.PRESET_FULL_RECT); raiz.add_child(c); video.expand = true; video.stream = load(FILME); video.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(video)
	var g := Gradient.new(); g.set_color(0, Color(0.03, 0.06, 0.16, 0.0)); g.set_color(1, Color(0.03, 0.06, 0.16, 0.72)); var gt := GradientTexture2D.new(); gt.gradient = g; gt.fill_to = Vector2(0, 1); gt.width = 4; gt.height = 128; var s := TextureRect.new(); s.texture = gt; s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s.anchor_top = 0.62; s.anchor_right = 1.0; s.anchor_bottom = 1.0; s.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.add_child(s)
	ano = Painel.rot("1500", 76); ano.anchor_top = 1.0; ano.anchor_bottom = 1.0; ano.offset_left = 64; ano.offset_top = -140; ano.offset_bottom = -36; _sombra(ano); raiz.add_child(ano)
	pula = Painel.rot("Clique para pular", 15, Color(1, 1, 1, 0.75)); pula.anchor_left = 1.0; pula.anchor_right = 1.0; pula.anchor_top = 1.0; pula.anchor_bottom = 1.0; pula.offset_left = -260; pula.offset_right = -48; pula.offset_top = -74; pula.offset_bottom = -44; pula.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; raiz.add_child(pula)
	nome = Painel.coluna(0); nome.set_anchors_preset(Control.PRESET_FULL_RECT); nome.anchor_bottom = 0.34; nome.alignment = BoxContainer.ALIGNMENT_CENTER; nome.modulate.a = 0.0; nome.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.add_child(nome)
	for q in [["Marco Zero", 104, Color.WHITE], ["Cinco séculos de cidade", 26, Color(1, 0.9, 0.66)]]: var l := Painel.rot(q[0], q[1], q[2]); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _sombra(l); nome.add_child(l)
	raiz.modulate.a = 0.0; create_tween().tween_property(raiz, "modulate:a", 1.0, 0.7); video.play()
func _sombra(l: Label) -> void: l.add_theme_color_override("font_shadow_color", Color(0.02, 0.04, 0.12, 0.7)); l.add_theme_constant_override("shadow_offset_y", 3); l.add_theme_constant_override("shadow_outline_size", 14)
func _process(dt: float) -> void:
	t += dt; var s := video.stream_position; ano.text = str(ano_em(s)) if video.is_playing() else "2030"; nome.modulate.a = clampf((s - 23.3) / 1.4, 0, 1) if video.is_playing() else nome.modulate.a; pula.modulate.a = clampf(7.0 - t, 0, 1)
	if s > TOTAL - 0.35 or t > TOTAL + 8.0 or (t > 2.0 and not video.is_playing()): sai() # o segundo teste é o seguro de um computador que não toque o filme
func sai() -> void:
	if saindo: return
	saindo = true; video.paused = true; acabou.emit(); var w := create_tween(); w.tween_property(raiz, "modulate:a", 0.0, 0.8); w.tween_callback(queue_free)
func _input(e: InputEvent) -> void:
	if saindo: return
	if e is InputEventKey or e is InputEventMouseButton: get_viewport().set_input_as_handled()
	if (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton) and e.pressed and t > 0.3: sai()

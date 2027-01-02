extends Node3D
class_name Ambiente
## Sol, lua, céu, clima e água. hora vai de 0 a 24; clima: 0 sol, 1 vento antes da chuva, 2 chuva.
var hora := 16.2; var clima := 0; var forca := 1.0; var longe := 1.0; var nublado := 0.32; var vento := 0.30; var molhado := 0.0; var chuva := 0.0; var noite := 0.0
var sol := DirectionalLight3D.new(); var env := Environment.new(); var ceu := ShaderMaterial.new(); var agua := ShaderMaterial.new(); var bairro: Bairro
var espelho := SubViewport.new(); var cam_e := Camera3D.new(); var env_e := Environment.new(); var reflete := 0.5; var gotas := GPUParticles3D.new(); var base_sol := 1.9; var simples := false # simples: o jogo usa a própria água, sem espelho
const H := [0.0, 4.8, 5.8, 6.8, 9.0, 12.0, 15.5, 17.2, 18.2, 19.2, 24.0]
const ZEN := ["#0f1b36", "#142244", "#2b4470", "#3f6ea5", "#2f69b0", "#2a64b0", "#2f69ae", "#3c639c", "#33416f", "#17244a", "#0f1b36"]
const HOR := ["#25365a", "#2c3c66", "#c58f74", "#d9c4a8", "#b9cedd", "#b4cce0", "#bccddb", "#dcbf99", "#cf8460", "#3a4470", "#25365a"]
const SOL_J := ["#8fa6d9", "#8fa6d9", "#ff935a", "#ffc48a", "#ffe6c0", "#ffecce", "#ffe0b4", "#ffbd7c", "#ff8248", "#8fa6d9", "#8fa6d9"] # sol do jogo, mais quente
const SOL := ["#8fa6d9", "#8fa6d9", "#ff9a5c", "#ffd0a0", "#fff0dc", "#fff6ea", "#ffeed4", "#ffcb94", "#ff8a4c", "#8fa6d9", "#8fa6d9"]
const ENE := [0.30, 0.30, 0.5, 1.4, 2.3, 2.5, 2.4, 2.0, 0.6, 0.30, 0.30]

func _ready() -> void:
	ceu.shader = load("res://shaders/ceu.gdshader"); var sk := Sky.new(); sk.sky_material = ceu; sk.radiance_size = Sky.RADIANCE_SIZE_128; sk.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY; env.sky = sk; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_energy = 0.85; env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.05
	env.ssao_radius = 0.8; env.ssao_intensity = 1.8; env.glow_enabled = true; env.glow_intensity = 0.35; env.glow_bloom = 0.02; env.adjustment_enabled = true; env.adjustment_contrast = 1.12; env.adjustment_saturation = 1.08
	env.fog_enabled = true; env.fog_density = 0.00035; env.fog_aerial_perspective = 0.6; env.fog_sky_affect = 0.0; env.fog_sun_scatter = 0.05
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	sol.shadow_enabled = true; sol.light_angular_distance = 0.3; sol.directional_shadow_max_distance = 160.0; sol.directional_shadow_split_1 = 0.07; sol.directional_shadow_split_2 = 0.2; sol.directional_shadow_split_3 = 0.45; sol.directional_shadow_blend_splits = true; sol.shadow_normal_bias = 1.2; add_child(sol)
	if not simples: _espelhado(sk)
	_gotas()

func _espelhado(sk: Sky) -> void:
	agua.shader = load("res://shaders/agua.gdshader"); agua.set_shader_parameter("ondas", Materiais.tex("ondas_normal.png")); agua.set_shader_parameter("ruidos", Materiais.tex("ruidos.png"))
	var a := MeshInstance3D.new(); a.mesh = Relevo.agua(); a.material_override = agua; a.position.y = Relevo.AGUA; a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; a.layers = 4; add_child(a)
	# reflexo: segunda câmera, espelhada embaixo da água, sem capim e sem efeitos
	env_e.background_mode = Environment.BG_SKY; env_e.sky = sk; env_e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env_e.ambient_light_energy = 0.85; env_e.tonemap_mode = Environment.TONE_MAPPER_LINEAR; env_e.fog_enabled = true; env_e.fog_density = 0.00035; env_e.fog_aerial_perspective = 0.6; env_e.fog_sky_affect = 0.0
	espelho.render_target_update_mode = SubViewport.UPDATE_DISABLED; espelho.positional_shadow_atlas_size = 0; espelho.use_hdr_2d = true; espelho.msaa_3d = Viewport.MSAA_DISABLED; espelho.mesh_lod_threshold = 4.0; cam_e.environment = env_e; cam_e.cull_mask = 1; espelho.add_child(cam_e); add_child(espelho); agua.set_shader_parameter("reflexo", espelho.get_texture())

func _gotas() -> void: # chuva em volta da câmera
	var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(18, 1, 18); pm.direction = Vector3(0.12, -1, 0.06); pm.spread = 1.5; pm.initial_velocity_min = 17.0; pm.initial_velocity_max = 21.0; pm.gravity = Vector3.ZERO
	var q := QuadMesh.new(); q.size = Vector2(0.012, 0.55); var mq := StandardMaterial3D.new(); mq.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mq.albedo_color = Color(0.8, 0.86, 0.92, 0.20); mq.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y; mq.roughness = 0.2; q.material = mq
	gotas.process_material = pm; gotas.draw_pass_1 = q; gotas.amount = 5000; gotas.lifetime = 1.1; gotas.visibility_aabb = AABB(Vector3(-30, -30, -30), Vector3(60, 60, 60)); gotas.emitting = false; gotas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; gotas.layers = 2; gotas.local_coords = false; add_child(gotas); aplica()

func na(T: Array, h: float) -> Variant:
	for i in H.size() - 1:
		if h <= H[i + 1]:
			var t: float = (h - H[i]) / (H[i + 1] - H[i]); return lerpf(T[i], T[i + 1], t) if T[i] is float else Color(T[i]).srgb_to_linear().lerp(Color(T[i + 1]).srgb_to_linear(), t).linear_to_srgb()
	return T[-1] if T[-1] is float else Color(T[-1])

func aplica() -> void:
	var a := (hora - 6.0) / 12.0 * PI; var ds := Vector3(-cos(a) * 0.85 * -1.0, sin(a), 0.42 + 0.12 * sin(a)).normalized() # nasce a leste, passa pelo norte da cena e se põe a oeste
	ds.x = cos(a) * 0.9; if simples: ds.y *= 0.72 # no jogo o sol anda mais baixo: sombra comprida dá volume à cidade vista do alto
	ds = ds.normalized(); var lua := Vector3(-0.45, 0.62, 0.5).normalized(); noite = clampf(1.0 - smoothstep(-0.10, 0.10, ds.y), 0.0, 1.0); var d := ds if ds.y > -0.06 else lua; if d == ds: d.y = maxf(d.y, 0.05)
	sol.look_at_from_position(d.normalized() * 50.0, Vector3.ZERO); var nu := nublado; var es := (1.0 - nu * 0.75) if nu > 0.45 else 1.0 - nu * 0.12; var cs: Color = na(SOL_J if simples else SOL, hora)
	sol.light_color = cs; sol.light_energy = na(ENE, hora) * (1.34 if simples else 1.0) * lerpf(es, 0.12, smoothstep(0.6, 1.0, nu)); sol.shadow_opacity = lerpf(1.0, 0.6, nu)
	var hz: Color = na(HOR, hora); var zn: Color = na(ZEN, hora)
	ceu.set_shader_parameter("sol_dir", ds); ceu.set_shader_parameter("lua_dir", lua); ceu.set_shader_parameter("sol_cor", cs if noite < 0.5 else Color("#26304a")); ceu.set_shader_parameter("zenite", zn); ceu.set_shader_parameter("horizonte", hz); ceu.set_shader_parameter("nublado", nu); ceu.set_shader_parameter("clarao", cs * (1.0 - noite)); ceu.set_shader_parameter("brilho", lerpf(1.0, 0.72, smoothstep(0.5, 1.0, nu)))
	for e in [env, env_e]: e.fog_light_color = hz.lerp(Color(0.62, 0.66, 0.70) * (1.0 - noite * 0.93), nu * 0.7); e.fog_light_energy = lerpf(0.9, 0.55, noite); e.fog_density = lerpf(0.0002 if simples else 0.00035, (0.0022 if simples else 0.0062) * longe, chuva)
	if simples: env.ambient_light_energy = lerpf(lerpf(0.50, 0.80, smoothstep(0.4, 0.9, nu)), 0.85, noite); env.adjustment_contrast = lerpf(1.20, 1.10, maxf(nu, noite)); env.adjustment_saturation = lerpf(1.05, 1.02, nu)
	if simples: agua.set_shader_parameter("horizonte", hz); agua.set_shader_parameter("zenite", zn)
	agua.set_shader_parameter("ceu", hz.lerp(zn, 0.4).srgb_to_linear()); agua.set_shader_parameter("sol", (1.0 - noite) * (1.0 - nu)); RenderingServer.global_shader_parameter_set("noite", noite); RenderingServer.global_shader_parameter_set("vento_forca", vento); RenderingServer.global_shader_parameter_set("molhado", molhado)
	var ac := smoothstep(0.35, 0.8, maxf(noite, (nu - 0.75) * 2.6)); Materiais.acende(ac)
	if bairro: for l in bairro.luzes: l.visible = ac > 0.02; l.light_energy = l.get_meta("e") * ac

func _process(dt: float) -> void:
	var alvo: Array = [[0.32, 0.30, 0.0, 0.0], [0.80, 1.05, 0.0, 0.0], [lerpf(0.84, 0.97, forca), lerpf(0.45, 0.85, forca), lerpf(0.65, 1.0, forca), forca]][clima]; var antes := [nublado, vento, molhado, chuva]
	nublado = move_toward(nublado, alvo[0], dt * 0.16); vento = move_toward(vento, alvo[1], dt * 0.2); chuva = move_toward(chuva, alvo[3], dt * 0.25); molhado = move_toward(molhado, alvo[2], dt * (0.14 if alvo[2] > molhado else 0.035))
	if antes != [nublado, vento, molhado, chuva]: aplica()
	var c := get_viewport().get_camera_3d(); if c == null: return
	gotas.emitting = chuva > 0.12; gotas.amount_ratio = chuva; gotas.global_position = c.global_position + Vector3(0, 11, 0) - c.global_basis.z * 8.0
	if simples: return
	var ve := reflete > 0.0 and ve_rio(c); espelho.render_target_update_mode = SubViewport.UPDATE_ALWAYS if ve else SubViewport.UPDATE_DISABLED
	if ve: # espelha a câmera no nível da água
		var t := c.global_transform; var h := 2.0 * Relevo.AGUA; var f := -t.basis.z; var u := t.basis.y; var r := t.basis.x; var m := func(v: Vector3) -> Vector3: return Vector3(v.x, -v.y, v.z)
		cam_e.global_transform = Transform3D(Basis(m.call(r), -m.call(u), -m.call(f)), Vector3(t.origin.x, h - t.origin.y, t.origin.z)); cam_e.fov = c.fov; cam_e.near = 0.1; cam_e.far = 420.0

## O reflexo só é desenhado quando algum trecho do rio está na tela
func ve_rio(c: Camera3D) -> bool:
	for i in 33: for s in [-1.0, 0.0, 1.0]:
		var x := (i - 16) * 11.0; if c.is_position_in_frustum(Vector3(x, Relevo.AGUA, Relevo.rio(x) + s * Relevo.MEIO)): return true
	return false

func tamanho(v: Vector2i) -> void: espelho.size = Vector2i(maxi(64, int(v.x * reflete)), maxi(64, int(v.y * reflete))) if reflete > 0 else Vector2i(64, 64)
func liga_reflexo(f: float) -> void:
	reflete = f; espelho.render_target_update_mode = SubViewport.UPDATE_ALWAYS if f > 0 else SubViewport.UPDATE_DISABLED; agua.set_shader_parameter("tem_reflexo", 1.0 if f > 0 else 0.0); tamanho(get_window().size)

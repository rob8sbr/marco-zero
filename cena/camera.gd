extends Camera3D
class_name CameraLivre
signal clicou(onde: Vector2)
signal cancelou
## Câmera de construtor de cidade: gira em torno de um ponto do chão.
var alvo := Vector3(-6, 1, 18); var giro := 0.35; var inclina := 0.32; var dist := 72.0; var livre := true
var _a := Vector3.ZERO; var _g := 0.0; var _i := 0.0; var _d := 0.0; var segura := 0; var _p := Vector2.ZERO; var _pd := Vector2.ZERO; var no_mapa := false; var ferramenta := false
## nome, ponto olhado, giro, inclinação, distância, campo de visão
const VISTAS := [["Bairro", Vector3(-4, 4, 14), 0.42, 0.42, 112.0, 45.0], ["Largo da igreja", Vector3(-38, 5.0, 2), 0.24, 0.045, 31.0, 58.0], ["Casario", Vector3(-59, 4.0, 21), -0.62, 0.05, 20.0, 58.0], ["Praça", Vector3(50, 4.6, 5), 0.10, 0.13, 27.0, 64.0], ["Prédios", Vector3(40, 15, -4), 0.30, 0.03, 62.0, 58.0], ["Rio e ponte", Vector3(4, 0.8, 62), 1.62, 0.085, 41.0, 52.0], ["Margem", Vector3(27, -1.0, 47), 0.75, 0.13, 8.5, 60.0], ["Telhados", Vector3(-40, 7, 0), -0.9, 0.52, 48.0, 50.0]]

func _ready() -> void: far = 1400.0; near = 0.12; fov = 45.0; vista(0, true)
func vista(i: int, ja := false) -> void:
	var v: Array = VISTAS[i]; alvo = v[1]; giro = v[2]; inclina = v[3]; dist = v[4]; fov = v[5]
	if ja: _a = alvo; _g = giro; _i = inclina; _d = dist
	else: _g = giro + wrapf(_g - giro, -PI, PI)

func _unhandled_input(e: InputEvent) -> void:
	if not livre: return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT and ferramenta: return
		if e.button_index == MOUSE_BUTTON_RIGHT:
			if e.pressed: _pd = e.position
			elif e.position.distance_to(_pd) < 6.0: cancelou.emit()
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed: dist *= 0.90
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed: dist *= 1.11
		elif e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
			segura = e.button_index if e.pressed else 0
			if e.button_index == MOUSE_BUTTON_LEFT:
				if e.pressed: _p = e.position
				elif e.position.distance_to(_p) < 6.0: clicou.emit(e.position)
	elif e is InputEventMouseMotion and segura:
		if segura == MOUSE_BUTTON_LEFT: arrasta(-e.relative.x, -e.relative.y)
		else: giro -= e.relative.x * 0.0045; inclina += e.relative.y * 0.0035
	elif e is InputEventPanGesture: dist *= 1.0 + e.delta.y * 0.03; giro += e.delta.x * 0.02
	elif e is InputEventMagnifyGesture: dist /= e.factor
	inclina = clampf(inclina, -0.12, 1.45); dist = clampf(dist, 2.5, 1500.0 if no_mapa else 230.0)
	if no_mapa: inclina = maxf(inclina, clampf((dist - 160.0) / 900.0, 0.02, 0.62))

func arrasta(x: float, y: float) -> void:
	var k := dist * 0.0016; var f := Vector3(-sin(giro), 0, -cos(giro)); var r := Vector3(cos(giro), 0, -sin(giro)); alvo += (r * x - f * y) * k
	if no_mapa: alvo.x = clampf(alvo.x, 0.0, Mapa.W * Mapa.L); alvo.z = clampf(alvo.z, 0.0, Mapa.H * Mapa.L); alvo.y = maxf(Mapa.altura(alvo.x, alvo.z), 0.0) + 1.5; return
	alvo.x = clampf(alvo.x, -110, 110); alvo.z = clampf(alvo.z, -70, 115)

func _process(dt: float) -> void:
	if livre:
		var v := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down")); for q in [[KEY_A, Vector2.LEFT], [KEY_D, Vector2.RIGHT], [KEY_W, Vector2.UP], [KEY_S, Vector2.DOWN]]: if Input.is_physical_key_pressed(q[0]): v += q[1]
		if v != Vector2.ZERO: arrasta(v.x * dt * 620.0, v.y * dt * 620.0)
		if Input.is_physical_key_pressed(KEY_Q): giro -= dt * 1.2
		if Input.is_physical_key_pressed(KEY_E): giro += dt * 1.2
	var s := 1.0 - exp(-dt * 7.0); _a = _a.lerp(alvo, s); _g = lerpf(_g, giro, s); _i = lerpf(_i, inclina, s); _d = lerpf(_d, dist, s); aponta(_a, _g, _i, _d)

func aponta(a: Vector3, g: float, i: float, d: float) -> void:
	var p := a + Vector3(sin(g) * cos(i), sin(i), cos(g) * cos(i)) * d
	if no_mapa: p.y = maxf(p.y, maxf(Mapa.altura(p.x, p.z), 0.0) + 1.0); look_at_from_position(p, a, Vector3.UP); return
	var chao := maxf(Relevo.altura(p.x, p.z) + 0.5, Relevo.AGUA) + 0.45
	if absf(p.x) < 6.2 and p.z > 42 and p.z < 92: chao = Ruas.alto_ponte(p.z) + 1.2
	p.y = maxf(p.y, chao); look_at_from_position(p, a, Vector3.UP)

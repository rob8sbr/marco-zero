extends RefCounted
## Grava o filme de abertura quadro a quadro. filme:estilo:semente:de:ate:passo (quadros a 20 por segundo; passo > 1 só para prova)
const FPS := 20.0
const TOTAL := 27.0
# [segundo, ano]
const ANOS := [[0.0, 1500.0], [1.2, 1500.0], [6.0, 1640.0], [10.0, 1800.0], [14.5, 1890.0], [18.5, 1950.0], [23.5, 2030.0], [27.0, 2030.0]]
# [segundo, distância, giro, inclinação, avanço do olhar, livre, hora]
const CAMARA := [[0.0, 95.0, 0.35, 0.30, 0.0, 0.0, 6.6], [5.0, 105.0, 0.62, 0.42, 0.0, 0.0, 8.6], [10.0, 165.0, 0.95, 0.50, 0.0, 0.0, 11.0], [15.0, 230.0, 1.30, 0.50, 0.0, 0.0, 14.5], [20.0, 300.0, 1.66, 0.42, 20.0, 0.0, 16.6], [23.5, 345.0, 1.88, 0.33, 75.0, 0.0, 17.5], [27.0, 365.0, 2.0, 0.29, 100.0, 0.0, 18.85]]
static func em(L: Array, t: float, c: int) -> float: # curva suave pelos pontos marcados
	var k := 0
	while k < L.size() - 2 and t > L[k + 1][0]: k += 1
	var a: Array = L[k]; var b: Array = L[k + 1]; var z: Array = L[maxi(k - 1, 0)]; var d: Array = L[mini(k + 2, L.size() - 1)]
	return cubic_interpolate_in_time(a[c], b[c], z[c], d[c], clampf((t - a[0]) / (b[0] - a[0]), 0, 1), b[0] - a[0], minf(z[0] - a[0], -0.01), maxf(d[0] - a[0], b[0] - a[0] + 0.01))
func grava(j: Node, c: PackedStringArray) -> void:
	var giro0 := float(OS.get_environment("GIRO")) if OS.has_environment("GIRO") else 0.0; var onde := OS.get_environment("QUADROS") if OS.has_environment("QUADROS") else "/tmp/filme"; DirAccess.make_dir_recursive_absolute(onde)
	j.ultimo = {}; j.manda({"c": "filme", "estilo": c[1], "sem": int(c[2])})
	while j.ultimo.is_empty(): await j.get_tree().process_frame
	j.fecha_menu(); j.em_jogo = true; j.ui.visible = false; j.get_viewport().disable_3d = false; j.velocidade(0); var ano0 := -1.0
	for q in range(int(c[3]), int(c[4]), int(c[5])):
		var t := q / FPS; var ano := clampf(maxf(ano0, em(ANOS, (q - q % (2 if q < 382 else (4 if q < 416 else 8))) / FPS, 1)), 1500.0, 2030.0) if t < 23.5 else 2030.0; # a curva passa um pouco dos pontos: o ano nunca volta
		var cam: Node3D = j.cam; Engine.time_scale = 0.0
		if ano != ano0:
			ano0 = ano; var tk: Variant = j.ultimo; j.manda({"c": "ano", "a": snappedf(ano, 0.01)})
			while is_same(j.ultimo, tk): await j.get_tree().process_frame
		cam.alvo = Mapa.meio(int(j.ultimo.cen))
		cam.dist = em(CAMARA, t, 1); cam.giro = giro0 + em(CAMARA, t, 2); cam.inclina = em(CAMARA, t, 3); cam.alvo += Vector3(-sin(cam.giro), 0, -cos(cam.giro)) * em(CAMARA, t, 4); cam._a = cam.alvo; cam._d = cam.dist; cam._i = cam.inclina; cam._g = cam.giro; j.amb.hora = em(CAMARA, t, 6); j.amb.aplica()
		RenderingServer.render_loop_enabled = false
		for k in 3: await j.get_tree().process_frame
		while j.cid.trabalhando(): await j.get_tree().process_frame
		RenderingServer.render_loop_enabled = true; Engine.time_scale = 1.0; await j.get_tree().process_frame; await RenderingServer.frame_post_draw; j.get_viewport().get_texture().get_image().save_jpg("%s/q%04d.jpg" % [onde, q], 0.95)

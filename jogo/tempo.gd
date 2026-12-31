class_name Tempo
extends Node3D
## O tempo que faz: sol, vento que anuncia, chuva fina ou temporal de verão, e o sol volta. Segue o mês da partida e o que as regras mandam:
## na seca não chove; quando o rio sobe, chove forte. Só anda com o jogo andando.
var jogo: Node; var auto := true; var fase := 0; var falta := 70.0; var forte := false; var t_raio := 8.0; var clarao := DirectionalLight3D.new(); var brilho := 0.0; var trov := -1.0; var r := RandomNumberGenerator.new(); var teve_cheia := false
# chance de chover em cada mês, de janeiro a dezembro: verão chuvoso, inverno seco
const MES := [1.0, 1.0, 0.9, 0.6, 0.42, 0.3, 0.25, 0.28, 0.5, 0.65, 0.75, 0.95]
func _ready() -> void: r.randomize(); falta = r.randf_range(50.0, 140.0); clarao.shadow_enabled = false; clarao.light_color = Color("#cfdcff"); clarao.light_energy = 0.0; clarao.rotation = Vector3(-1.1, 0.7, 0); clarao.visible = false; add_child(clarao)
func escolhe(k: int) -> void: # -1 deixa sozinho; 0 sol, 1 vento, 2 chuva
	auto = k < 0; if not auto: jogo.amb.clima = k; jogo.amb.forca = 1.0; forte = k == 2
	else: fase = 0; falta = r.randf_range(30.0, 90.0); jogo.amb.clima = 0
func _mes() -> int: return clampi(int(jogo.ultimo.get("mesn", 0)), 0, 11)
func _process(dt: float) -> void:
	_raios(dt)
	if not auto or not jogo.em_jogo or not jogo.fundada or jogo.vel == 0: return
	var seca: bool = int(jogo.ultimo.get("sec", 0)) > 0; var cheia: bool = int(jogo.ultimo.get("chv", 0)) > 0
	if cheia and not teve_cheia: fase = 2; forte = true; falta = r.randf_range(50.0, 80.0); _aplica()
	teve_cheia = cheia; falta -= dt; if falta > 0.0: return
	match fase:
		0:
			if seca or r.randf() > MES[_mes()]: falta = r.randf_range(35.0, 80.0); return # passou sem chover
			fase = 1; falta = r.randf_range(9.0, 15.0); forte = r.randf() < (0.45 if _mes() in [0, 1, 2, 10, 11] else 0.12)
		1:
			if r.randf() < 0.12: fase = 0; falta = r.randf_range(50.0, 110.0) # era só vento
			else: fase = 2; falta = r.randf_range(35.0, 65.0) if forte else r.randf_range(45.0, 100.0)
		2: fase = 0; falta = r.randf_range(110.0, 260.0)
	_aplica()
func _aplica() -> void: jogo.amb.clima = fase; jogo.amb.forca = 1.0 if forte else r.randf_range(0.35, 0.65); t_raio = r.randf_range(4.0, 9.0)
func _raios(dt: float) -> void: # clarão curto e brando; o trovão chega depois
	if trov > 0.0: trov -= dt; if trov <= 0.0 and jogo.em_jogo: jogo.som.trovoa()
	if brilho > 0.0: brilho = maxf(0.0, brilho - dt * 2.6); clarao.light_energy = brilho * brilho * 1.1; clarao.visible = brilho > 0.0
	if jogo.amb.clima != 2 or not forte or jogo.amb.chuva < 0.6 or not jogo.em_jogo: return
	t_raio -= dt; if t_raio > 0.0: return
	t_raio = r.randf_range(9.0, 24.0); brilho = r.randf_range(0.6, 1.0); clarao.rotation.y = r.randf() * TAU; trov = r.randf_range(0.6, 2.6)

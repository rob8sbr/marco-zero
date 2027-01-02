class_name Arvore
## Árvores por receita: tronco, galhos que se dividem e ramos de folhas nas pontas.
## Cor do vértice: r = balanço, g = fase, b = luz (0 dentro da copa, 1 fora), a = tremor.

const ESPECIES := {
	"mangueira": {folha = "folha_mangueira", tronco = "tronco", alt = 3.0, copa = Vector3(5.0, 3.9, 5.0), raio = 0.42, blocos = 30, ramo = 1.9, folhas = 74, tam = 1.15, casca = 0.75},
	"oiti": {folha = "folha_miuda", tronco = "tronco", alt = 2.9, copa = Vector3(3.1, 2.6, 3.1), raio = 0.2, blocos = 17, ramo = 1.35, folhas = 64, tam = 0.85, casca = 0.7},
	"ipe": {folha = "folha_ipe", tronco = "tronco_claro", alt = 3.6, copa = Vector3(3.5, 2.9, 3.5), raio = 0.21, blocos = 19, ramo = 1.15, folhas = 46, tam = 0.72, casca = 0.6},
}

## Árvores ornamentais de rua, sempre verdes, de tronco limpo e copa aparada: altura do tronco, meia copa e quão quadrada ela é (2 = redonda)
const PODA := {"poda_bola": [2.35, Vector3(1.35, 1.28, 1.35), 2.0], "poda_sol": [2.75, Vector3(1.85, 0.78, 1.85), 2.5], "poda_cubo": [2.45, Vector3(1.22, 1.12, 1.22), 7.0]}
static func podada(m: Malha, esp: String, sem: int, detalhe: float) -> void:
	var e: Array = PODA[esp]; var r := RandomNumberGenerator.new(); r.seed = sem * 613 + 11; var z := r.randf_range(0.95, 1.06); var alt: float = e[0] * z; var C: Vector3 = (e[1] as Vector3) * z; var p: float = e[2]; var fase := r.randf(); var longe := detalhe < 0.2; var centro := Vector3(0, alt + C.y * 0.86, 0); var n := 5 if longe else 9
	m.tubo("tronco", [Vector3(0, -0.15, 0), Vector3(0, 0.12, 0), Vector3(0.02, alt * 0.55, 0.01), Vector3(0, alt, 0), centro], [0.17, 0.115, 0.092, 0.085, 0.04], n, [Color(0, fase, 1, 0), Color(0, fase, 1, 0), Color(0.01, fase, 1, 0), Color(0.03, fase, 0.8, 0), Color(0.05, fase, 0.4, 0)])
	if not longe: for k in 5: var a := k * TAU / 5 + 0.4; galho(m, "tronco", Vector3(0, alt - 0.12, 0), centro + Vector3(cos(a) * C.x * 0.6, -C.y * 0.3, sin(a) * C.z * 0.6), 0.045, 0.018, r, fase, 0.03, 0.05, 4)
	var s := m._s("folha_miuda"); var area := C.x * C.z + C.x * C.y * 2.0
	for cam in [[0.74, 0.34, 0.5], [0.95, 1.0, 1.0]]: # por dentro, folhas escuras que fecham a copa; por fora, a superfície aparada
		var nq := int(area * (17 if longe else 74) * (cam[2] as float)); var t0 := 0.95 if longe else 0.52
		for k in nq:
			var y := 1.0 - 2.0 * (k + 0.5) / nq; var rr := sqrt(1.0 - y * y); var a := k * 2.39996 + r.randf() * 0.2; var d := Vector3(cos(a) * rr, y, sin(a) * rr); var q := d * pow(pow(absf(d.x), p) + pow(absf(d.y), p) + pow(absf(d.z), p), -1.0 / p)
			var nn := (Vector3(signf(q.x) * pow(absf(q.x), p - 1.0), signf(q.y) * pow(absf(q.y), p - 1.0), signf(q.z) * pow(absf(q.z), p - 1.0)) / C).normalized(); var o: Vector3 = centro + q * C * ((cam[0] as float) + r.randf_range(-0.02, 0.02)); var lado := nn.cross(Vector3(r.randfn(), r.randfn(), r.randfn())).normalized(); var cr := (nn.cross(lado) + nn * r.randf_range(0.05, 0.42)).normalized(); var t := t0 * r.randf_range(0.8, 1.2)
			var c := Color(0.05, fposmod(fase + r.randf() * 0.5, 1.0), clampf((0.66 + 0.34 * nn.y) * cam[1] + r.randf_range(-0.06, 0.06), 0.1, 1.0), 1.0); var tg := m.T.basis * lado; var k0 := s.v.size(); var ns := (nn + Vector3(0, 0.15, 0)).normalized()
			for v in [[-0.5, -0.5], [0.5, -0.5], [0.5, 0.5], [-0.5, 0.5]]: s.v.append(m.T * (o + cr * v[1] * t + lado * v[0] * t)); s.n.append((m.T.basis * ns).normalized()); s.c.append(c); s.t.append_array([tg.x, tg.y, tg.z, 1.0]); s.uv.append(Vector2(v[0] + 0.5, 0.5 - v[1]))
			s.i.append_array([k0, k0 + 3, k0 + 2, k0, k0 + 2, k0 + 1])

## detalhe: 1 de perto, 0.3 de longe, 0.1 para a mata do horizonte (só tronco e copa)
static func constroi(m: Malha, esp: String, sem: int, detalhe := 1.0) -> void:
	if esp == "palmeira": palmeira(m, sem, detalhe); return
	if PODA.has(esp): podada(m, esp, sem, detalhe); return
	if detalhe < 0.2: simples(m, esp, sem); return
	var e: Dictionary = ESPECIES[esp]; var r := RandomNumberGenerator.new(); r.seed = sem * 977 + 5; var esc := r.randf_range(0.88, 1.14); var alt: float = e.alt * esc; var copa: Vector3 = e.copa * esc; var R: float = e.raio * esc
	var fase := r.randf(); var tor := Vector3(r.randf_range(-0.3, 0.3), 0, r.randf_range(-0.3, 0.3)); var pt := []; var ra := []; var co := []
	for k in 7: var t := k / 6.0; pt.append(Vector3(0, alt * t - 0.1, 0) + tor * sin(t * 2.4)); ra.append(R * (1.0 - 0.36 * t) * (1.0 + 0.7 * pow(1.0 - t, 7.0))); co.append(Color(t * 0.05, fase, 1, 0))
	m.tubo(e.tronco, pt, ra, 14, co)
	var topo: Vector3 = pt[-1]; var centro := topo + Vector3(0, copa.y * 0.62, 0); var nb: int = e.blocos; var pernadas := []
	var np := 5
	for k in np: # galhos mestres
		var a := TAU * (k + r.randf_range(-0.25, 0.25)) / np; var fim := centro + Vector3(cos(a) * copa.x * 0.42, copa.y * r.randf_range(-0.15, 0.3), sin(a) * copa.z * 0.42); pernadas.append(fim); galho(m, e.tronco, topo - Vector3(0, r.randf_range(0.0, 0.25) * alt * 0.4, 0), fim, R * 0.5, R * 0.24, r, fase, 0.05, 0.16, 8)
	for k in nb: # cada bloco da copa tem seu galho e seus ramos de folhas
		var y := 1.0 - 1.55 * (k + 0.5) / nb; var rr := sqrt(maxf(0.0, 1.0 - y * y)); var a := k * 2.39996 + r.randf_range(-0.3, 0.3); var q := centro + Vector3(cos(a) * rr * copa.x, y * copa.y, sin(a) * rr * copa.z) * r.randf_range(0.62, 0.86)
		var ini: Vector3 = pernadas[0]
		for p in pernadas: if p.distance_to(q) < ini.distance_to(q): ini = p
		var bal := 0.16 + 0.16 * (q.y / (alt + copa.y * 1.6)); galho(m, e.tronco, ini, q, R * 0.2, R * 0.05, r, fase, 0.16, bal, 5 if detalhe > 0.9 else 3)
		var rb: float = e.ramo * esc * r.randf_range(0.8, 1.2)
		for s in (3 if detalhe > 0.9 else 0): # raminhos à vista
			var dd := Vector3(r.randfn(), r.randfn() * 0.7, r.randfn()).normalized(); galho(m, e.tronco, q, q + dd * rb * 0.8, R * 0.05, R * 0.015, r, fase, bal, bal * 1.1, 4)
		for f in int(e.folhas * detalhe): ramo(m, e, q, rb, centro, copa, r, fase, bal, esc / sqrt(detalhe), detalhe < 0.9)

static func simples(m: Malha, esp: String, sem: int) -> void:
	var e: Dictionary = ESPECIES[esp].duplicate(); var r := RandomNumberGenerator.new(); r.seed = sem * 977 + 5; var esc := r.randf_range(0.88, 1.14); var alt: float = e.alt * esc; var copa: Vector3 = e.copa * esc; var fase := r.randf(); var centro := Vector3(0, alt + copa.y * 0.62, 0)
	m.tubo(e.tronco, [Vector3(0, -0.2, 0), Vector3(0, alt * 0.6, 0), centro], [e.raio * esc * 1.3, e.raio * esc * 0.85, e.raio * 0.2], 5, [Color(0, fase, 1, 0), Color(0.03, fase, 1, 0), Color(0.12, fase, 1, 0)]); e.tam = copa.x * 0.62
	for k in 72:
		var y := 1.0 - 1.6 * (k + 0.5) / 72; var rr := sqrt(maxf(0.0, 1.0 - y * y)); var a := k * 2.39996; ramo(m, e, centro + Vector3(cos(a) * rr * copa.x, y * copa.y, sin(a) * rr * copa.z) * r.randf_range(0.6, 0.82), 0.5, centro, copa, r, fase, 0.2, 1.0, true)

static func galho(m: Malha, mat: String, a: Vector3, b: Vector3, ra: float, rb: float, r: RandomNumberGenerator, fase: float, ba: float, bb: float, n: int) -> void:
	var pt := []; var ra2 := []; var co := []; var d := b - a; var ar := d.length() * 0.12; var j := Vector3(r.randfn(), r.randfn() * 0.4 + 0.5, r.randfn()) * ar
	for k in 6: var t := k / 5.0; pt.append(a + d * t + j * sin(t * PI) - Vector3(0, ar * 0.6 * sin(t * PI), 0)); ra2.append(lerpf(ra, rb, t)); co.append(Color(lerpf(ba, bb, t), fase, 1, 0))
	m.tubo(mat, pt, ra2, n, co)

static func ramo(m: Malha, e: Dictionary, q: Vector3, rb: float, centro: Vector3, copa: Vector3, r: RandomNumberGenerator, fase: float, bal: float, esc: float, plano := false) -> void:
	var dir := Vector3(r.randfn(), r.randfn() * 0.8 + 0.15, r.randfn()).normalized(); var p := q + dir * rb * pow(r.randf(), 0.45) * Vector3(1, 0.72, 1); var fora := ((p - centro) / copa); var luz := clampf(fora.length() * 0.95 + fora.y * 0.22, 0.12, 1.0)
	var t: float = e.tam * esc * r.randf_range(0.75, 1.2); var cresce := (dir * 0.8 + (p - centro).normalized() * 0.7 + Vector3(0, r.randf_range(-0.5, 0.35), 0)).normalized()
	var lado := cresce.cross(Vector3(r.randfn(), r.randfn(), r.randfn())).normalized(); var n := ((p - centro).normalized() * 0.75 + dir * 0.45 + Vector3(0, 0.25, 0)).normalized()
	var s := m._s(e.folha); var c := Color(bal, fposmod(fase + r.randf() * 0.5, 1.0), luz, 1.0); var fr := cresce.cross(lado); var tg := m.T.basis * lado; var o := p - cresce * t * 0.45
	if plano:
		var k0 := s.v.size()
		for q2 in [[-0.5, 0.0], [0.5, 0.0], [0.5, 1.0], [-0.5, 1.0]]: s.v.append(m.T * (o + cresce * q2[1] * t + lado * q2[0] * t)); s.n.append((m.T.basis * (n + lado * q2[0] * 0.5)).normalized()); s.c.append(c); s.t.append_array([tg.x, tg.y, tg.z, 1.0]); s.uv.append(Vector2(q2[0] + 0.5, 1.0 - q2[1]))
		s.i.append_array([k0, k0 + 3, k0 + 2, k0, k0 + 2, k0 + 1]); return
	var k := s.v.size() # o ramo dobra um pouco no meio, para não parecer cartão
	for v in 3: for u in 2: var y := v * 0.5; var x := u - 0.5; s.v.append(m.T * (o + cresce * y * t + lado * x * t - fr * (absf(y - 0.35) * 0.32) * t)); s.n.append((m.T.basis * (n + lado * x * 0.5)).normalized()); s.c.append(c); s.t.append_array([tg.x, tg.y, tg.z, 1.0]); s.uv.append(Vector2(u, 1.0 - y))
	for v in 2: var b := k + v * 2; s.i.append_array([b, b + 2, b + 3, b, b + 3, b + 1])

static func palmeira(m: Malha, sem: int, detalhe := 1.0) -> void:
	var nk: int = 40 if detalhe > 0.9 else (9 if detalhe > 0.2 else 4); var nf: int = 24 if detalhe > 0.2 else 13; var lados: int = 14 if detalhe > 0.9 else (7 if detalhe > 0.2 else 4); var passo: int = 1 if detalhe > 0.9 else (2 if detalhe > 0.2 else 6); var larg := [1.0, 1.8, 4.6][0 if passo == 1 else (1 if passo == 2 else 2)] as float
	var r := RandomNumberGenerator.new(); r.seed = sem * 31 + 2; var h := r.randf_range(11.5, 15.0); var fase := r.randf(); var pt := []; var ra := []; var co := []
	for k in nk: # tronco cinza com anéis, mais grosso no meio
		var t := k / float(nk - 1); pt.append(Vector3(0.12 * sin(t * 2), h * t - 0.1, 0)); ra.append((0.23 - 0.07 * t + 0.045 * sin(t * PI) + 0.12 * pow(1.0 - t, 12.0)) * (1.0 + 0.035 * (k % 2))); co.append(Color(0.12 * t * t, fase, 1, 0))
	m.tubo("tronco_claro", pt, ra, lados, co); var topo: Vector3 = pt[-1]; var cv := []
	for k in 5: cv.append(Color(0.13, fase, 1, 0))
	m.tubo("tronco_verde", [topo, topo + Vector3(0, 0.3, 0), topo + Vector3(0, 0.9, 0), topo + Vector3(0, 1.5, 0), topo + Vector3(0, 1.9, 0)], [0.17, 0.21, 0.18, 0.12, 0.08], mini(lados, 12), cv); topo += Vector3(0, 1.75, 0)
	for f in nf:
		var a := f * 2.39996; var el := lerpf(1.35, -0.45, f / float(nf - 1)) + r.randf_range(-0.08, 0.08); var L := r.randf_range(4.1, 4.8); var hor := Vector3(cos(a), 0, sin(a)); var lat := Vector3(-sin(a), 0, cos(a)); var P := []
		var p := topo; var an := el
		for k in 25: P.append(p); p += (hor * cos(an) + Vector3.UP * sin(an)) * L / 24.0; an -= 0.075 + 0.02 * k / 24.0
		var rr := []; var cc := []
		for k in 25: rr.append(0.035 * (1.0 - k / 26.0) + 0.004); cc.append(Color(0.13 + 0.25 * pow(k / 24.0, 1.6), fposmod(fase + f * 0.13, 1.0), 1, 0))
		if passo > 1: # raque com menos emendas
			var p2 := []; var r2 := []; var c2 := []; for k in range(0, 25, 6 if passo == 2 else 12): p2.append(P[k]); r2.append(rr[k] * 1.3); c2.append(cc[k])
			m.tubo("tronco_verde", p2, r2, 3, c2)
		else: m.tubo("tronco_verde", P, rr, 5, cc)
		var s := m._s("folha_palma")
		for k in range(3, 48, passo): for l in [-1, 1]: # folíolos
			var t := k / 48.0; var i := int(t * 24); var o: Vector3 = (P[i] as Vector3).lerp(P[mini(i + 1, 24)], t * 24 - i); var tg: Vector3 = ((P[mini(i + 1, 24)] as Vector3) - P[i]).normalized() if i < 24 else hor; var comp := 1.05 * sin(PI * pow(t, 0.62) * 0.94 + 0.12); var up := lat.cross(tg).normalized() * (1.0 if lat.cross(tg).y > 0 else -1.0)
			var d: Vector3 = (lat * l + tg * 0.55 + up * r.randf_range(0.0, 0.35)).normalized(); var w := tg * 0.034 * larg; var n: Vector3 = (up + lat * l * 0.3).normalized(); var c0 := s.v.size(); var bal := 0.13 + 0.25 * pow(t, 1.6)
			for q in ([[0.0, 0.5], [0.4, 1.0], [0.8, 0.6], [1.0, 0.0]] if passo == 1 else [[0.0, 0.6], [0.5, 1.0], [1.0, 0.1]]):
				var g: float = q[0]; var pp: Vector3 = o + d * comp * g - Vector3(0, comp * 0.42 * g * g, 0)
				for z in [-1, 1]: s.v.append(m.T * (pp + w * z * q[1])); s.n.append(n); s.c.append(Color(bal, fposmod(fase + f * 0.13 + t * 0.2, 1.0), 0.55 + 0.45 * clampf(el + 0.6, 0, 1), 0.4 * g)); s.t.append_array([tg.x, tg.y, tg.z, 1.0]); s.uv.append(Vector2(0.5 + z * 0.4, 1.0 - g))
			for q in (3 if passo == 1 else 2): var b := c0 + q * 2; s.i.append_array([b, b + 2, b + 3, b, b + 3, b + 1])

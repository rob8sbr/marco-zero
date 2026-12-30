class_name Placa
extends StyleBox
## Peças da interface desenhadas em camadas, nítidas em qualquer tamanho: azulejo com moldura de ouro, pergaminho, madeira e botões.
var camadas := [] # [StyleBoxFlat ou Texture2D, recuos esquerda/alto/direita/baixo, cor, repetida]
static var _az: Texture2D
static func azulejo() -> Texture2D:
	if _az == null: _az = load("res://interface/azulejo.png")
	return _az
static func liso(c: Color, r: float) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(int(maxf(r, 0))); s.anti_aliasing_size = 0.7; s.corner_detail = 5; return s
static func degrade(a: Color, b: Color) -> Texture2D:
	var g := Gradient.new(); g.set_color(0, a); g.set_color(1, b); var t := GradientTexture2D.new(); t.gradient = g; t.width = 4; t.height = 64; t.fill_from = Vector2(0, 0); t.fill_to = Vector2(0, 1); return t
func poe(o: Variant, v: Vector4, c := Color.WHITE, rep := false) -> Placa: camadas.append([o, v, c, rep]); return self
func _draw(ci: RID, r: Rect2) -> void:
	for q in camadas:
		var v: Vector4 = q[1]; var a := Rect2(r.position + Vector2(v.x, v.y), r.size - Vector2(v.x + v.z, v.y + v.w)); if a.size.x < 2 or a.size.y < 2: continue
		if q[0] is StyleBoxFlat: q[0].draw(ci, a)
		else: RenderingServer.canvas_item_add_texture_rect(ci, a, q[0].get_rid(), q[3], q[2])
static func i4(n: float) -> Vector4: return Vector4(n, n, n, n)
static func faz(t: String, r := 10.0, m := 12.0) -> Placa:
	var p := Placa.new(); p.set_content_margin_all(m)
	match t:
		"azul", "papel": # moldura: sombra, risco escuro, ouro, risco escuro
			var so := liso(Color("#2e1c07"), r + 2); so.shadow_color = Color(0, 0, 0, 0.42); so.shadow_size = 8; so.shadow_offset = Vector2(0, 3); p.poe(so, i4(0)); var ou := liso(Color("#d79c33"), r + 1); ou.border_color = Color("#ffe3a1"); ou.border_width_top = 1; ou.border_width_left = 1; ou.border_blend = true; p.poe(ou, i4(1)); p.poe(liso(Color("#4a2f0b"), r - 1.5), i4(3.6))
			if t == "azul": p.poe(liso(Color("#1d3f86"), r - 2.5), i4(4.6)); p.poe(degrade(Color(0.36, 0.55, 0.95, 0.22), Color(0.0, 0.02, 0.15, 0.42)), i4(5.6)); p.poe(azulejo(), i4(6.5), Color(0.75, 0.86, 1.0, 0.13), true)
			else: p.poe(liso(Color("#f1e4c2"), r - 2.5), i4(4.6)); p.poe(degrade(Color("#fbf4e0"), Color("#ead9ae")), i4(6.0))
		"cabeca": p.poe(liso(Color("#1d3f86"), 0), i4(0)); p.poe(degrade(Color(0.36, 0.55, 0.95, 0.25), Color(0.0, 0.02, 0.15, 0.38)), i4(0)); p.poe(azulejo(), i4(0), Color(0.75, 0.86, 1.0, 0.13), true); p.poe(liso(Color("#e0a93a"), 0), Vector4(0, 9999, 0, -3))
		"madeira": var s := liso(Color("#24120a"), r + 2); s.shadow_color = Color(0, 0, 0, 0.42); s.shadow_size = 7; s.shadow_offset = Vector2(0, 3); p.poe(s, i4(0)); p.poe(liso(Color("#7b4a2b"), r + 1), i4(1)); p.poe(liso(Color("#3b1f11"), r - 1), i4(3)); p.poe(degrade(Color(0.42, 0.24, 0.13, 0.55), Color(0.10, 0.05, 0.02, 0.4)), i4(5))
		"bem": p.poe(liso(Color("#8a6426"), r), i4(0)); p.poe(liso(Color("#fdf5df"), r - 1.2), i4(1.3)); p.poe(degrade(Color("#fdf6e2"), Color("#e9d7a9")), i4(3))
		"bem_falta": p.poe(liso(Color("#8e2c1c"), r), i4(0)); p.poe(liso(Color("#f2a392"), r - 1.2), i4(1.3)); p.poe(degrade(Color("#f7b9ab"), Color("#dd7c69")), i4(3))
		"b_papel": p.poe(liso(Color("#8d6428"), r), i4(0)); p.poe(liso(Color("#fbf3de"), r - 1), Vector4(1.2, 1.2, 1.2, 3.4)); p.poe(degrade(Color("#fdf7e6"), Color("#ecdcb2")), Vector4(3, 3, 3, 5.5))
		"b_papel_h": p.poe(liso(Color("#b27a22"), r), i4(0)); p.poe(liso(Color("#fff9e8"), r - 1), Vector4(1.2, 1.2, 1.2, 3.4))
		"b_papel_off": p.poe(liso(Color(0.62, 0.52, 0.36, 0.45), r), i4(0)); p.poe(liso(Color(0.92, 0.87, 0.75, 0.85), r - 1), Vector4(1.2, 1.2, 1.2, 2.4))
		"b_azul": p.poe(liso(Color("#0b1c42"), r), i4(0)); p.poe(liso(Color("#2a58ad"), r - 1), Vector4(1.2, 1.2, 1.2, 3.4)); p.poe(degrade(Color(0.5, 0.7, 1.0, 0.20), Color(0.0, 0.02, 0.2, 0.30)), Vector4(3, 3, 3, 5.5))
		"b_azul_h": p.poe(liso(Color("#e0a93a"), r), i4(0)); p.poe(liso(Color("#3769c6"), r - 1), Vector4(1.6, 1.6, 1.6, 3.4))
		"b_azul_off": p.poe(liso(Color(0.05, 0.11, 0.26, 0.5), r), i4(0)); p.poe(liso(Color(0.20, 0.30, 0.50, 0.45), r - 1), i4(1.2))
		"ouro": p.poe(liso(Color("#6b4310"), r), i4(0)); p.poe(liso(Color("#f0b84c"), r - 1), Vector4(1.3, 1.3, 1.3, 3.0)); p.poe(degrade(Color(1.0, 0.93, 0.68, 0.75), Color(0.76, 0.48, 0.08, 0.55)), Vector4(3, 3, 3, 5))
		"moeda": p.poe(liso(Color("#6b4310"), r), i4(0)); p.poe(liso(Color("#ffdf92"), r - 1), i4(1.2)); p.poe(liso(Color("#c98f2b"), r - 2.5), i4(3)); p.poe(liso(Color("#e6b14b"), r - 4), i4(4.4))
		"nota": var s := liso(Color(0.065, 0.13, 0.29, 0.94), r); s.border_color = Color(0.88, 0.68, 0.28, 0.55); s.set_border_width_all(1); s.shadow_color = Color(0, 0, 0, 0.35); s.shadow_size = 6; p.poe(s, i4(0))
	return p

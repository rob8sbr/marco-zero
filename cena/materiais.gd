class_name Materiais
## Tabela única de materiais: largura e altura, em metros, que cada foto cobre, e como ela envelhece.

const M := {
	# quadra antiga
	"reboco": {e = [2.4, 2.4], descasca = 1.0, cinza = 1.0}, "reboco_rustico": {e = [2.2, 2.2], descasca = 1.0, cinza = 1.0}, "descascado": {e = [2.4, 2.4]}, "tijolo_velho": {e = [2.0, 1.0]}, "pedra": {e = [2.6, 1.3]},
	"telha": {e = [2.6, 2.6]}, "paralelo": {e = [1.7, 1.7], emenda = 1.0}, "cais": {e = [1.8, 1.8], emenda = 1.0}, "azulejo": {e = [1.2, 1.2], sujeira = 0.5}, "tabua": {e = [1.8, 1.8]}, "tora": {t = "tabua", e = [1.8, 1.8], clara = 2.5, sujeira = 0.4},
	# quadra moderna
	"concreto": {e = [3.6, 1.8]}, "tijolo": {e = [1.5, 1.5], sujeira = 0.6}, "revestimento": {e = [2.6, 2.6], sujeira = 0.6}, "madeira": {e = [1.2, 1.2], sujeira = 0.3}, "parede": {t = "reboco", e = [2.4, 2.4], sujeira = 0.5, cinza = 1.0, relevo = 0.5},
	"asfalto": {e = [3.0, 3.0], emenda = 1.0}, "calcada": {e = [3.0, 3.0], sujeira = 0.6}, "grama": {e = [2.5, 2.5], emenda = 1.0, asp = 2.2}, "areia": {e = [3.0, 3.0]}, "casca": {e = [1.0, 1.0]},
	# complementares
	"palha": {e = [1.6, 1.6], clara = 2.3}, "taipa": {e = [2.0, 2.0], relevo = 1.6}, "zinco": {e = [2.2, 2.2], sujeira = 1.4}, "zinco_velho": {t = "ferrugem", n = "zinco", e = [2.2, 2.2]}, "bloco": {e = [2.0, 2.0]}, "bloco_concreto": {t = "bloco", e = [2.0, 2.0], cinza = 1.0},
	"pastilha": {e = [0.5, 0.5], cinza = 0.8, sujeira = 0.5}, "tabua_pintada": {e = [2.4, 1.2], cinza = 1.0}, "cantaria": {e = [3.0, 3.0]}, "travertino": {e = [2.4, 2.4], sujeira = 0.4}, "marmore": {e = [2.4, 2.4], sujeira = 0.3}, "granito": {e = [1.0, 1.0], sujeira = 0.3},
	"ardosia": {e = [2.6, 2.6]}, "granilite": {e = [0.9, 0.9], sujeira = 0.3}, "metal": {e = [2.0, 2.0], metal = 0.22, asp = 1.1, clara = 1.5}, "pedra_cinza": {e = [2.8, 1.4]}, "musgo": {e = [1.2, 1.2], relevo = 1.8}, "porcelanato": {e = [2.4, 2.4], sujeira = 0.3},
	# peças pintadas e ferragens
	"cal": {t = "reboco", e = [2.4, 2.4], cinza = 1.0, sujeira = 0.8}, "pintada": {t = "reboco", n = "madeira", e = [0.9, 0.9], cinza = 1.0, relevo = 0.35, sujeira = 0.4}, "ferro": {t = "reboco", e = [1.0, 1.0], cinza = 1.0, asp = 0.62, sujeira = 0.0}, "aluminio": {t = "metal", e = [2.0, 2.0], cinza = 1.0, metal = 0.6, asp = 0.6, clara = 2.0, sujeira = 0.0},
	"telha_solta": {t = "barro", e = [1.4, 1.4], cinza = 1.0, clara = 1.9, sujeira = 1.0},
	"vela": {t = "reboco", n = "madeira", e = [1.6, 1.6], cinza = 1.0, relevo = 0.15, sujeira = 0.0, clara = 1.25},
	"grama_lote": {t = "grama", n = "grama", e = [2.5, 2.5], emenda = 1.0, asp = 2.2, clara = 1.75, sujeira = 0.0}, "terra_lote": {t = "terra", n = "terra", e = [2.5, 2.5], emenda = 1.0, clara = 1.5, sujeira = 0.0},
	"rocha": {e = [1.4, 1.4]}, "terra": {e = [2.5, 2.5], emenda = 1.0},
}
static var feitos := {}
static var de_noite := {}  ## materiais que acendem: nome -> brilho máximo

static func acende(n: float) -> void:
	for k in de_noite: feitos[k].emission_energy_multiplier = de_noite[k] * n

static func tex(n: String) -> Texture2D: return load("res://texturas/" + n)

static func de(k: String) -> Material:
	if feitos.has(k): return feitos[k]
	var m := ShaderMaterial.new(); feitos[k] = m
	if k.begins_with("vidro") and k != "vidro_carro":
		m.shader = load("res://shaders/vidro.gdshader")
		if k == "vidro_alto": m.set_shader_parameter("espelho", 0.42); m.set_shader_parameter("tinta", Color(0.62, 0.76, 0.78)); m.set_shader_parameter("comodo", Vector2(4.2, 3.4))
		if k == "vidro_loja": m.set_shader_parameter("comodo", Vector2(6.0, 4.2)); m.set_shader_parameter("fundo", 7.0)
		if k == "vidro_antigo": m.set_shader_parameter("espelho", 0.03); m.set_shader_parameter("comodo", Vector2(2.6, 3.8)); m.set_shader_parameter("tinta", Color(0.66, 0.72, 0.68))
		return m
	if k in ["planta", "bicho", "pata"]: m.shader = load("res://shaders/%s.gdshader" % k); return m
	if k == "borda" or k == "estrada": m.shader = load("res://shaders/%s.gdshader" % k); m.set_shader_parameter("terra_cor", tex("terra_cor.jpg")); m.set_shader_parameter("terra_normal", tex("terra_normal.jpg")); return m
	if k == "espelho": var g := StandardMaterial3D.new(); g.albedo_color = Color("#16323a"); g.roughness = 0.04; g.metallic_specular = 0.8; feitos[k] = g; return g
	if k.begins_with("brasao_"): var g := StandardMaterial3D.new(); g.albedo_texture = load("res://texturas/%s.png" % k); g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; g.alpha_scissor_threshold = 0.4; g.roughness = 0.9; g.metallic_specular = 0.1; g.cull_mode = BaseMaterial3D.CULL_DISABLED; feitos[k] = g; return g
	if k == "piscina": var g := StandardMaterial3D.new(); g.albedo_color = Color("#3fa3b8"); g.roughness = 0.06; g.metallic_specular = 0.6; feitos[k] = g; return g
	if k == "fosso": var g := StandardMaterial3D.new(); g.albedo_color = Color("#2c4038"); g.roughness = 0.08; g.metallic_specular = 0.7; feitos[k] = g; return g
	if k == "gente": m.shader = load("res://shaders/gente.gdshader"); return m
	if k == "fachada": m.shader = load("res://shaders/fachada.gdshader"); return m
	if k == "guarda":
		var g := StandardMaterial3D.new(); g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; g.albedo_color = Color(0.62, 0.76, 0.76, 0.22); g.roughness = 0.04; g.metallic_specular = 0.9; g.cull_mode = BaseMaterial3D.CULL_DISABLED; feitos[k] = g; return g
	if k in ["lataria", "vidro_carro", "borracha", "luz", "luz_gas", "farol", "lanterna"]:
		var g := StandardMaterial3D.new(); g.vertex_color_use_as_albedo = true; feitos[k] = g
		match k:
			"lataria": g.roughness = 0.32; g.metallic = 0.25; g.clearcoat_enabled = true; g.clearcoat = 0.9; g.clearcoat_roughness = 0.06
			"vidro_carro": g.vertex_color_use_as_albedo = false; g.albedo_color = Color("#0d1214"); g.roughness = 0.05; g.metallic_specular = 0.9
			"borracha": g.roughness = 0.85
			"farol", "lanterna": g.roughness = 0.12; g.emission_enabled = true; g.emission = Color(1, 0.93, 0.8) if k == "farol" else Color(1, 0.05, 0.03); g.emission_energy_multiplier = 0.0; de_noite[k] = 5.0 if k == "farol" else 2.0
			"luz_gas": g.vertex_color_use_as_albedo = false; g.albedo_color = Color("#dfe8dc"); g.emission_enabled = true; g.emission = Color(0.86, 0.98, 0.72); g.emission_energy_multiplier = 0.0; de_noite[k] = 9.0
			"luz": g.vertex_color_use_as_albedo = false; g.albedo_color = Color("#e8e2d0"); g.emission_enabled = true; g.emission = Color(1, 0.74, 0.42); g.emission_energy_multiplier = 0.0; de_noite[k] = 7.0
		return g
	if k == "folha_palma" or k == "tronco_verde": # verde liso, sem foto
		var i := Image.create(8, 8, false, Image.FORMAT_RGBA8); i.fill(Color("#5f7a34") if k == "folha_palma" else Color("#7d9150")); i.generate_mipmaps(); var x := ImageTexture.create_from_image(i)
		m.shader = load("res://shaders/folha.gdshader" if k == "folha_palma" else "res://shaders/tronco.gdshader"); m.set_shader_parameter("folha_tex" if k == "folha_palma" else "cor_tex", x); return m
	if k.begins_with("folha"):
		m.shader = load("res://shaders/folha.gdshader"); m.set_shader_parameter("folha_tex", tex(k + ".png"))
		if k == "folha_ipe": m.set_shader_parameter("luz_atras", Color(0.70, 0.72, 0.22))
		return m
	if k.begins_with("tronco"):
		m.shader = load("res://shaders/tronco.gdshader"); var c := "casca" if k == "tronco" else "casca_clara"; m.set_shader_parameter("cor_tex", tex(c + "_cor.jpg")); m.set_shader_parameter("normal_tex", tex(c + "_normal.jpg")); m.set_shader_parameter("tinta", Color(0.50, 0.47, 0.45) if k == "tronco" else Color(0.9, 0.88, 0.84)); return m
	var d: Dictionary = M[k]; var t: String = d.get("t", k); m.shader = load("res://shaders/parede.gdshader")
	m.set_shader_parameter("cor_tex", tex(t + "_cor.jpg")); m.set_shader_parameter("normal_tex", tex(d.get("n", t) + "_normal.jpg")); m.set_shader_parameter("orm_tex", tex(d.get("n", t) + "_orm.jpg"))
	m.set_shader_parameter("escala", Vector2(d.e[0], d.e[1])); m.set_shader_parameter("relevo", d.get("relevo", 1.0)); m.set_shader_parameter("aspereza", d.get("asp", 1.0)); m.set_shader_parameter("metal", d.get("metal", 0.0))
	m.set_shader_parameter("sujeira", d.get("sujeira", 1.0)); m.set_shader_parameter("emenda", d.get("emenda", 0.0)); m.set_shader_parameter("cinza", d.get("cinza", 0.0)); m.set_shader_parameter("clara", d.get("clara", 1.0))
	if d.has("descasca"):
		m.set_shader_parameter("descasca", d.descasca); m.set_shader_parameter("baixo_cor", tex("tijolo_velho_cor.jpg")); m.set_shader_parameter("baixo_normal", tex("tijolo_velho_normal.jpg")); m.set_shader_parameter("escala_baixo", Vector2(2.0, 1.0))
	return m

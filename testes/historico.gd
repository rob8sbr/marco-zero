extends SceneTree
## godot --headless --path . -s res://testes/historico.gd
func _init() -> void:
	var H: GDScript = load("res://cena/historico.gd"); H.arquivo = "user://teste_historicos.json"; H.marcados = {}
	var ok: bool = H.pode_substituir("a") and H.alterna("a") and not H.pode_substituir("a") and H.pode_substituir("b")
	H.marcados = {}; H.carrega(); ok = ok and not H.pode_substituir("a") # continua marcado depois de fechar e abrir
	ok = ok and not H.alterna("a") and H.pode_substituir("a"); DirAccess.remove_absolute(H.arquivo); print("historico: ", "certo" if ok else "ERRO"); quit(0 if ok else 1)

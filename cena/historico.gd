class_name Historico
## Prédios que o jogador tombou. Eles atravessam os anos: nenhuma regra de renovação pode trocá-los.
const ARQUIVO := "user://historicos.json"
static var marcados := {}
static var arquivo := ARQUIVO

static func pode_substituir(id: String) -> bool: return not marcados.has(id)
static func e(id: String) -> bool: return marcados.has(id)
static func alterna(id: String) -> bool: # devolve true se passou a ser histórico
	if marcados.has(id): marcados.erase(id)
	else: marcados[id] = true
	grava(); return marcados.has(id)
static func grava() -> void:
	var f := FileAccess.open(arquivo, FileAccess.WRITE); if f: f.store_string(JSON.stringify(marcados.keys())); f.close()
static func carrega() -> void:
	marcados = {}; if not FileAccess.file_exists(arquivo): return
	var l: Variant = JSON.parse_string(FileAccess.get_file_as_string(arquivo))
	if l is Array: for id in l: marcados[str(id)] = true

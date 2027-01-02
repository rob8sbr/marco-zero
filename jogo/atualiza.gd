extends RefCounted
## Atualizações: um arquivo pequeno (.mzu) traz só o que mudou desde a instalação. Fica na pasta de dados do jogador; a instalação nunca é alterada.
## Este arquivo e inicio.gd rodam antes da atualização ser aberta: valem sempre os da instalação. Não use aqui nenhuma classe do jogo.
const PASTA := "user://atualizacao"
static func base() -> String: return str(ProjectSettings.get_setting("application/config/version")) # lida da instalação, antes de abrir o pacote
static func sistema() -> String: return {"Windows": "windows", "macOS": "macos"}.get(OS.get_name(), OS.get_environment("MZ_SISTEMA") if OS.has_environment("MZ_SISTEMA") else "macos")
static func _soma(b: PackedByteArray) -> String: var h := HashingContext.new(); h.start(HashingContext.HASH_SHA256); h.update(b); return h.finish().hex_encode()
static func info() -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(PASTA + "/info.json")) if FileAccess.file_exists(PASTA + "/info.json") else null
	return v if v is Dictionary else {}
static func grava(i: Dictionary) -> void: var f := FileAccess.open(PASTA + "/info.json", FileAccess.WRITE); if f: f.store_string(JSON.stringify(i))
static func numero(v: String) -> int: var p := v.split("."); return int(p[0]) * 10000 + (int(p[1]) if p.size() > 1 else 0) * 100 + (int(p[2]) if p.size() > 2 else 0)
static func limpa() -> void:
	for a in DirAccess.get_files_at(PASTA) if DirAccess.dir_exists_absolute(PASTA) else PackedStringArray(): DirAccess.remove_absolute(PASTA.path_join(a))
## Confere e guarda a atualização. Devolve "" se deu certo, ou o motivo em palavras simples.
static func aplica(arq: String) -> String:
	var z := ZIPReader.new(); if z.open(arq) != OK or not z.file_exists("info.json"): return "Este arquivo não é uma atualização do Marco Zero."
	var i: Variant = JSON.parse_string(z.read_file("info.json").get_string_from_utf8()); if not i is Dictionary or not i.has("versao"): return "Este arquivo não é uma atualização do Marco Zero."
	if str(i.base) != base(): return "Esta atualização é para a instalação %s, e a sua é a %s. Instale a versão completa mais nova." % [str(i.base).trim_suffix(".0"), base().trim_suffix(".0")]
	var ja := info(); if ja.has("versao") and numero(str(ja.versao)) > numero(str(i.versao)): return "Você já tem uma versão mais nova (%s)." % ja.versao
	var s := sistema(); var q := z.read_file(s + ".pck"); var r := z.read_file("regras.js"); z.close()
	if _soma(q) != str(i.soma.get(s, "")) or _soma(r) != str(i.soma.regras): return "O arquivo chegou incompleto. Baixe de novo."
	DirAccess.make_dir_recursive_absolute(PASTA); var n := "jogo-%s-%d.pck" % [i.versao, Time.get_unix_time_from_system()] # nome novo: o pacote em uso não pode ser regravado no Windows
	for par in [[n, q], ["regras-" + n + ".js", r]]:
		var f := FileAccess.open(PASTA.path_join(par[0]), FileAccess.WRITE); if f == null: return "Não consegui gravar na pasta de dados do jogo."
		f.store_buffer(par[1]); if f.get_error() != OK: return "Faltou espaço no disco."
		f.close()
	grava({"versao": i.versao, "base": i.base, "pck": n, "regras": "regras-" + n + ".js", "tentou": 0}); return ""
## No começo do jogo: abre o pacote guardado. Devolve a versão em uso, ou "" para a da instalação.
static func abre() -> String:
	var i := info(); if i.is_empty(): return ""
	if str(i.get("base", "")) != base(): limpa(); return "" # instalação nova: a atualização antiga não serve mais
	if int(i.get("tentou", 0)) >= 2: limpa(); return "falhou" # abriu duas vezes e não chegou ao menu: volta para a instalação
	for a in DirAccess.get_files_at(PASTA): if a != "info.json" and a != i.pck and a != i.regras: DirAccess.remove_absolute(PASTA.path_join(a))
	if not FileAccess.file_exists(PASTA.path_join(i.regras)) or not ProjectSettings.load_resource_pack(PASTA.path_join(i.pck), true): limpa(); return "falhou"
	OS.set_environment("REGRAS_JS", ProjectSettings.globalize_path(PASTA.path_join(i.regras))); i.tentou = int(i.get("tentou", 0)) + 1; grava(i); return str(i.versao)
static func chegou() -> void: var i := info(); if not i.is_empty() and int(i.get("tentou", 0)) != 0: i.tentou = 0; grava(i)

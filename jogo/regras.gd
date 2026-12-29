class_name Regras
extends Node
## Liga o jogo ao programa das regras, que roda ao lado e conversa por linhas de texto.
signal chegou(m: Dictionary)
var _cano: FileAccess; var _pid := -1; var _fio: Thread; var _fila := []; var _tranca := Mutex.new(); var ocupado := false; var erro := ""

static func caminho() -> String:
	var n := {"Windows": "regras.exe", "macOS": "regras", "Linux": "regras-linux"}[OS.get_name()] as String; var p := OS.get_executable_path().get_base_dir().path_join(n)
	return p if FileAccess.file_exists(p) else OS.get_environment("REGRAS")

func abre() -> bool:
	var c := caminho(); if c == "": erro = "Não achei o programa das regras. Ele precisa ficar na mesma pasta do jogo."; return false
	var r := OS.execute_with_pipe(c, []); if r.is_empty(): erro = "O programa das regras não abriu:\n" + c; return false
	_cano = r.stdio; _pid = r.pid; _fio = Thread.new(); _fio.start(_le); return true

func _le() -> void:
	while _cano.is_open() and _cano.get_error() == OK:
		var l := _cano.get_line()
		if l == "":
			if not OS.is_process_running(_pid): break
			OS.delay_msec(2); continue
		var m: Variant = JSON.parse_string(l)
		if m is Dictionary: _tranca.lock(); _fila.append(m); _tranca.unlock()

func manda(m: Dictionary) -> void: if _cano: _cano.store_line(JSON.stringify(m)); _cano.flush()

func _process(_d: float) -> void:
	_tranca.lock(); var f := _fila; _fila = []; _tranca.unlock()
	for m in f: chegou.emit(m)

func _exit_tree() -> void:
	if _pid > 0:
		manda({"c": "sai"}); OS.delay_msec(60)
		if OS.is_process_running(_pid): OS.kill(_pid)
	if _fio and _fio.is_started(): _fio.wait_to_finish()

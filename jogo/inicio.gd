extends Node
## Primeira cena: abre a atualização guardada, se houver, e só então carrega o jogo.
const Atu := preload("res://jogo/atualiza.gd")
func _ready() -> void:
	var aviso := ""
	for a in OS.get_cmdline_user_args(): if a.to_lower().ends_with(".mzu"): aviso = Atu.aplica(a) # dois cliques no arquivo da atualização, no Windows
	var v := Atu.abre(); if v == "falhou": aviso = "A atualização não abriu, e o jogo voltou à versão instalada. Suas cidades estão a salvo."
	get_tree().root.set_meta("aviso", aviso); get_tree().change_scene_to_file.call_deferred("res://jogo.tscn")

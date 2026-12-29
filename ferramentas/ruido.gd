extends SceneTree
## Empacota /tmp/ruido.bin (512 x 512, dois canais de 16 bits) em texturas/ruido.res
func _init() -> void:
	var i := Image.create_from_data(512, 512, false, Image.FORMAT_RGH, FileAccess.get_file_as_bytes("/tmp/ruido.bin")); i.generate_mipmaps()
	print("ruido: ", ResourceSaver.save(ImageTexture.create_from_image(i), "res://texturas/ruido.res", ResourceSaver.FLAG_COMPRESS)); quit()

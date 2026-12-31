extends SceneTree

func _initialize() -> void:
	var file := FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	file.store_line(Engine.get_license_text())
	var licenses := Engine.get_license_info()
	for item: Dictionary in Engine.get_copyright_info():
		file.store_line("\n"+item.name)
		for part: Dictionary in item.parts:
			file.store_line("\n".join(part.copyright))
			file.store_line(part.license)
	for name: String in licenses:
		file.store_line("\n"+name+"\n"+licenses[name])
	file.close()
	quit()

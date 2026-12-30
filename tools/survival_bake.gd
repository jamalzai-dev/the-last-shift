extends "res://tools/puzzle_review.gd"
## Rebuild only when the station layout changes. All leaves must start closed.
func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_survival_review.tscn"
	await start()
	var floor_data := preload("res://scripts/survival/floor.gd").new()
	var began := Time.get_ticks_usec()
	floor_data.bake(scene)
	print("BAKE ms ",(Time.get_ticks_usec()-began)/1000.0)
	if floor_data.cells.size()-floor_data.cells.count(0)>8000:
		check(ResourceSaver.save(floor_data,"res://scenes/levels/northline_floor.res",ResourceSaver.FLAG_COMPRESS)==OK,"saved route grid")
	else: check(false,"floor coverage")
	await release_station()
	quit(failures)

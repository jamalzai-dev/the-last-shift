extends "res://tools/ui_review.gd"
## Exercise the same native paper, focus return and glyph checks at each supported size.
const Doc := Text.Document
var inquiry: Node

func snap(id: String) -> void:
	await ticks(12)
	await inspect(id,false)
	if "out" in OS.get_cmdline_user_args():
		var path := OS.get_cmdline_user_args()[-1].path_join("%s_%s.png"%[root.size.x,id])
		check(root.get_texture().get_image().save_png(path)==OK,id)


func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_progression_review.tscn"
	setup(true)
	player.set_process_unhandled_input(false)
	shift = scene.get_node("Shift")
	ui = shift.hud
	inquiry = shift.investigation
	await ticks(20)
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().get_size()==root.size, "native "+str(root.size))
	shift._enter(Step.LISTEN)
	ui.line(tr(inquiry.CALL[4][1]))
	await snap("call")
	inquiry.disconnect_call()
	shift._enter(Step.HUNT)
	for light: Light3D in scene.find_children("*","Light3D",true,false):
		if light.is_visible_in_tree():
			check(str(light.get_path()).contains("/Roadside/") or str(light.get_path()).contains("/Crash/"), "independent light "+str(light.name))
	for node: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		if node.is_visible_in_tree() and node.mesh:
			for index in node.mesh.get_surface_count():
				var mat := node.get_active_material(index) as StandardMaterial3D
				if mat and mat.emission_enabled:
					check(str(node.get_path()).contains("/Roadside/") or str(node.get_path()).contains("/Crash/"), "independent emitter "+str(node.name))
	await snap("dark")
	await press(KEY_F)
	for doc: int in Text.Document.values():
		shift.read_paper(doc)
		await ticks(13)
		await inspect(str(doc),false)
		if doc in [Doc.REGISTER,Doc.RECORDING,Doc.BADGE]:
			await snap("page"+str(doc))
		await press(KEY_ESCAPE)
		check(not ui.note.visible and shift.ray.accepts_gameplay_input(),"close "+str(doc))
	await press(KEY_J)
	var journal: Control = shift.journal
	journal._select(2)
	await snap("pages")
	var grid: GridContainer = journal.content.get_child(1)
	check(grid.get_child_count()==Text.Document.size() and journal.content.get_rect().end.y<536,"records within page")
	var entry: Button = grid.get_child(Doc.RECORDING)
	entry.grab_focus()
	await press(KEY_ENTER)
	check(ui.note.visible and not journal.get_node("Page").visible,"replay via journal")
	await press(KEY_ESCAPE)
	check(entry.has_focus() and journal.visible and not inquiry.voice.playing,"restore journal focus")
	await press(KEY_J)
	check(shift.ray.accepts_gameplay_input(),"restore control")
	print("Glyphs checked ",glyphs.size())
	await release_station()
	print("DONE errors=",failures)
	quit(failures)

extends "res://tools/visitor_fit.gd"

func prepare() -> void:
	station_path = "res://scenes/levels/northline_expanded_review.tscn"
	await start()
	# A closed leaf is the closest point in either inward swing.
	for node: CollisionShape3D in scene.find_children("*","CollisionShape3D",true,false):
		if node.get_parent() is AnimatableBody3D and node.shape is BoxShape3D and not node.disabled:
			boxes.append(node)
	director = scene.get_node("Encounters")
	visitor = director.actor
	shift.chapter = Text.Chapter.FAILURE
	shift._enter(Step.WINDOW)

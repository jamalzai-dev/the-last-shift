extends "res://scripts/props/station_lighting.gd"
## Shared by the private F5 station and V2 review. Bind before the actor is ready.
const MODEL := preload("res://assets/models/visitor_v2.glb")


func _enter_tree() -> void:
	var actor := get_node("Encounters/Visitor")
	var original := actor.get_node("Model")
	if original.scene_file_path == MODEL.resource_path:
		return # Re-entering the tree must not move the aisle mark a second time.
	var candidate := MODEL.instantiate()
	if not candidate.has_node("Visitor/Skeleton3D/Raincoat") or not candidate.has_node("AnimationPlayer"):
		candidate.free()
		push_error("Candidate hierarchy mismatch, leaving V1 in place")
		return
	actor.remove_child(original)
	original.free()
	candidate.name = "Model"
	actor.add_child(candidate)
	# Keep the trailing wrist behind Grocery as the actor turns and crosses.
	# Move the local mark so the bearing cue stays with the performer.
	var aisle: Marker3D = $Encounters/Aisle
	aisle.position.z -= 0.16

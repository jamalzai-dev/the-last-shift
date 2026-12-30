extends RefCounted
## Pose offsets in skeleton space on top of an explicitly sampled approved clip.
## The lower body and sole targets stay authored. No changes to the imported skin.
var actor: Node3D
var rig: Skeleton3D
var bones: Dictionary[String, int] = {}


func bind(performer: Node3D) -> void:
	actor = performer
	rig = actor.get_node("Model/Visitor/Skeleton3D")
	for i in rig.get_bone_count():
		bones[rig.get_bone_name(i)] = i


func _rotate(id: String, rotation: Basis) -> void:
	var index := bones[id]
	var parent := rig.get_bone_global_pose(rig.get_bone_parent(index)).basis.orthonormalized()
	var offset := (parent.inverse() * rotation * parent).get_rotation_quaternion()
	rig.set_bone_pose_rotation(index, (offset * rig.get_bone_pose_rotation(index)).normalized())


func _lower(side: String) -> void:
	var upper := "up"+side
	var elbow := "lo"+side
	var hand := "palm"+side
	var s := float(side)
	# Preserve segment lengths and the curled hand, keeping the sleeve clear of the knee.
	for pair: Array in [[upper, elbow, Vector3(.41*s,-.86,-.29)], [elbow, hand, Vector3(.16*s,-.91,.39)]]:
		var a := rig.get_bone_global_pose(bones[pair[0]]).origin
		var b := rig.get_bone_global_pose(bones[pair[1]]).origin
		_rotate(pair[0], Basis(Quaternion(a.direction_to(b), (pair[2] as Vector3).normalized())))


func sample(style: String, seconds := 0.0, retreat := 0.0) -> void:
	match style:
		"cross":
			actor.pose(&"Walk", seconds)
		"snap":
			actor.pose(&"HeadSnap", minf(.56,seconds+.12))
		_:
			actor.pose(&"Observation", 0.0)
	match style:
		"observer", "cross":
			_lower("-1")
			_lower("1")
			_rotate("lumbar", Basis(Vector3.RIGHT,-.21))
		"hunch":
			_lower("-1")
			_rotate("chest", Basis(Vector3.RIGHT,.26))
			_rotate("neck", Basis(Vector3.RIGHT,-.24))
		"tilt":
			_lower("1")
			_rotate("head", Basis(Vector3.BACK,.44))
		"peek", "hand":
			var side := 1.0 if style == "peek" else -1.0
			_lower("-1" if side > 0 else "1")
			_rotate("lumbar", Basis(Vector3.BACK, side*lerpf(.25,-.21,retreat)))
			_rotate("neck", Basis(Vector3.UP,side*lerpf(.31,-.12,retreat)))
			_rotate("head", Basis(Vector3.BACK,side*.18))


func points() -> PackedVector3Array:
	var result := PackedVector3Array()
	for name: String in ["head","neck","chest","lumbar","palm1","palm-1","up1","up-1","shin1","shin-1"]:
		var point := rig.get_bone_global_pose(bones[name]).origin
		if name == "head":
			point += Vector3(0,.105,.04)
		result.append(rig.global_transform * point)
	return result

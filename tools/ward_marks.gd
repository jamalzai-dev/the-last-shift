extends "res://tools/progression_review.gd"
## Clearance sweep and partial sightline finder. In-memory standing points only.
func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_horror_review.tscn"
	await boot()
	director._manual = true
	var sight: RefCounted = director.sight
	print("Doors ",sight.doors.size())
	for name: String in director.pace.slots:
		var p: Vector3 = director.pace.slots[name]
		var valid := 0
		for i in 8:
			if sight.clear(Transform3D(Basis(Vector3.UP,i*PI/4),p),"signature"): valid+=1
		print("MARK ",name," ",p," valid ",valid," last ",sight.rejection)
	for id: String in ["shelf","cars","glass"]:
		for name: String in director.pace.events[id].sites:
			var p: Vector3 = director.pace.slots[name]
			var found := 0
			for z in range(-9,10):
				for x in range(-8,9):
					var at := p + Vector3(x*.82,0,z*.82)
					if at.distance_to(p)<2.6 or at.distance_to(p)>7.9: continue
					if id=="glass" and (at.z< -3.8 or at.z>1): continue
					if id=="cars" and (at.x<11 or at.x>29): continue
					if id=="shelf" and (at.z< -4 or at.z>8 or absf(at.x)>9): continue
					var yaw := atan2(at.x-p.x,at.z-p.z)
					if id=="shelf": yaw = 0 if z>0 else PI
					if id=="glass": yaw = 0
					var transform := Transform3D(Basis(Vector3.UP,yaw),p)
					var style := "peek" if id=="shelf" else ("tilt" if id=="glass" else "hand")
					if not sight.clear(transform,style): continue
					visitor.global_transform = transform
					director.poses.sample(style)
					var samples: PackedVector3Array = director.poses.points()
					var count := 0
					for point in samples:
						if sight.path(at+Vector3.UP*1.65,point) and (id!="glass" or sight.through=="port"):
							count+=1
					if count<2 or count>6 or not sight.path(at+Vector3.UP*1.65,samples[0]): continue
					if id=="glass" and sight.through!="port": continue
					var q := PhysicsShapeQueryParameters3D.new()
					var body := CapsuleShape3D.new()
					body.radius=.33
					body.height=1.8
					q.shape=body
					q.transform=Transform3D(Basis.IDENTITY,at+Vector3.UP*.94)
					if not player.get_world_3d().direct_space_state.intersect_shape(q,1).is_empty(): continue
					print("VIEW ",id," ",name," ",at," ",count)
					found+=1
					if found>=4: break
				if found>=4: break
	visitor.disappear()
	await release_station()
	quit(failures)

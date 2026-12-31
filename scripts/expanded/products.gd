extends "res://scripts/props/stock_shelves.gd"
## Fictional grocery atlas. One shared silhouette per SKU, instanced within each bay.
var assortment := 0
var cache: Dictionary

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5147 + assortment
	var mixed := get_parent().get_parent().has_node("Finale")
	var groups := {}
	for side: int in [-1,1]:
		for row in 4:
			var product := (assortment*5 + row + (4 if side<0 else 0))%16
			if not groups.has(product):
				groups[product] = []
			var spacing := 0.107 if product<8 else 0.154
			var count := floori(1.15/spacing)
			for col in count:
				if rng.randf() < (0.27 if row==0 else 0.1):
					continue
				# Keep the shelf price and package profile, mix flavours at the facing break.
				var sku := product
				if mixed and col>=4+(assortment+row)%3:
					sku = (product & ~3) + (product+1+assortment%3)%4
					if not groups.has(sku): groups[sku] = []
				for rank in rng.randi_range(1,2):
					var height := rng.randf_range(0.94,1.04)
					var p := Vector3((col-(count-1)*0.5)*spacing,SHELVES[row],side*((0.39 if row==0 else 0.33)-rank*0.122))
					var basis := Basis(Vector3.UP,(0.0 if side>0 else PI)+rng.randf_range(-0.11,0.11))
					groups[sku].append(Transform3D(basis.scaled(Vector3(1,height,1)),p))
			_add_price(row,side,0.0 if side>0 else PI,product%4)
	for id: int in groups:
		if not cache.has(id):
			cache[id] = _package(id)
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = cache[id]
		batch.instance_count = groups[id].size()
		for j in batch.instance_count:
			batch.set_instance_transform(j,groups[id][j])
		var items := MultiMeshInstance3D.new()
		items.layers = 4
		items.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		items.visibility_range_end = 12
		items.multimesh = batch
		add_child(items)

func _package(id: int) -> ArrayMesh:
	# Height, half width and depth. Crimped bags, screw caps and shoulder rings.
	var profile: Array = [
		[Vector3(0,.041,.041),Vector3(.17,.042,.042),Vector3(.214,.02,.02),Vector3(.253,.019,.019),Vector3(.259,.022,.022),Vector3(.28,.022,.022)],
		[Vector3(0,.043,.043),Vector3(.131,.046,.046),Vector3(.145,.04,.04),Vector3(.166,.045,.045)],
		[Vector3(0,.066,.018),Vector3(.07,.061,.05),Vector3(.21,.067,.044),Vector3(.25,.071,.008),Vector3(.269,.071,.008)],
		[Vector3(0,.066,.045),Vector3(.259,.066,.045)]
	][id>>2]
	var n := 10 if id<8 else 4
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in profile.size():
		var row: Vector3 = profile[j]
		for i in n+1:
			var u := float(i)/n
			var angle := TAU*u-PI
			var x := sin(angle) if n>4 else (-1.0 if i%4 in [0,3] else 1.0)
			var z := cos(angle) if n>4 else (1.0 if i%4<2 else -1.0)
			var t := u*2 if n>4 else float(i%2)
			if n>4:
				t = (u*2-0.5)
				t = clampf(t,0,1)
			var uv := Vector2(id%4,id>>2)+Vector2(lerpf(0.01,0.99,t),lerpf(0.99,0.01,row.x/profile.back().x))
			surface.set_uv(uv/4)
			surface.add_vertex(Vector3(row.y*x,row.x,row.z*z))
			if i<n and j>0:
				var a := (j-1)*(n+1)+i
				for idx: int in [a,a+n+1,a+1,a+1,a+n+1,a+n+2]:
					surface.add_index(idx)
	var top := (profile.size()-1)*(n+1)
	for i in range(1,n-1):
		for idx: int in [top,top+i+1,top+i]:
			surface.add_index(idx)
	surface.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = preload("res://assets/textures/expanded/labels.png")
	mat.roughness = 0.34 if id<8 else 0.59
	surface.set_material(mat)
	return surface.commit()

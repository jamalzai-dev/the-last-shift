extends RefCounted
## Entry and egress run on physics ticks. Recheck the whole sweep before moving.
var game: Node3D
var player: CharacterBody3D
var entering := false
var time := 0.0
var start := Vector3.ZERO
var finish := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var height := 0.0
var beam := false
var locked := false
var exit_requested := false


func begin(unit: Node3D, inside: bool) -> bool:
	if locked or player.seating or game.protected(): return false
	if inside:
		var p: Vector3 = unit.to_local(player.position)
		if player.shelter or p.z<.78 or p.z>2.45 or absf(p.x)>.52 or player.basis.z.dot(unit.basis.z)<.56:
			game.menu.hint("Face the handle from directly in front.")
			return false
		if unit.open>0 or not unit.clear_path(player.position,unit.position):
			game.menu.hint("Move in front of the shutter.")
			return false
		player.stance(false)
		if player.low: return false
		beam = game.director.sight.beam.visible
		game.director.sight.beam.visible = false
		player.shelter = unit
		player.look_center = unit.rotation.y+PI
		game.shift.ray.gameplay_input_enabled = false
	elif not unit.clear_path(unit.position,unit.approach):
		game.menu.hint("Something blocks the door.")
		return false
	locked = true
	# Disabling the ray clears its current target synchronously.
	player.seating = true
	entering = inside
	finish = unit.position if entering else unit.approach
	start = player.position
	yaw = player.rotation.y
	pitch = player.head.rotation.x
	height = player.head.position.y
	time = 0
	unit.sound.pitch_scale = .89
	unit.sound.play()
	game.hunter.hear(unit.approach,5.2,"latch")
	game.menu.hint("")
	return true


func update(delta: float) -> void:
	var unit: Node3D = player.shelter
	if not unit: return
	if exit_requested:
		exit_requested = false
		begin(unit,false)
	if not locked: return
	time+=delta
	var t := smoothstep(.36,1.04,time)
	if time<.36:
		unit.lift(time/.36)
		return
	if time<=1.04:
		unit.lift(1)
		if not unit.clear_path(player.position,finish):
			# Roll back to the clear side of the shutter if an approaching body cuts in.
			entering = not entering
			finish = start
			start = player.position
			yaw = player.rotation.y
			pitch = player.head.rotation.x
			height = player.head.position.y
			time = .36
			return
		var rotation := lerp_angle(yaw,player.look_center,t) if entering else yaw
		player.shelter_motion(start.lerp(finish,t),rotation,lerpf(pitch,-.035,t),lerpf(height,1.65,t))
		if game.menu.still.button_pressed and entering: game.menu.shade.color.a = sin(t*PI)*.94
		return
	player.global_position = finish
	unit.lift(1-(time-1.04)/.34)
	if time<1.38: return
	unit.lift(0)
	unit.sound.pitch_scale = .7
	unit.sound.play()
	game.menu.shade.color.a = 0
	locked = false
	player.seating = false
	if entering:
		game.menu.hint("E    /    Step out",3600)
	else:
		game.director.sight.beam.visible = beam
		player.shelter = null
		game.shift.ray.gameplay_input_enabled = true
	entering = false


func reset() -> void:
	for unit in game.shelters:
		unit.lift(0)
		unit.sound.stop()
	locked = false
	exit_requested = false
	entering = false
	game.menu.hint("")

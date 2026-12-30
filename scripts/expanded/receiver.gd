extends AudioStreamPlayer3D
## A single local clock drives the graphic and short retuning burst.
var screen := ShaderMaterial.new()
var page := 0.0

func _ready() -> void:
	screen.shader = preload("res://assets/materials/station/bulletin.gdshader")
	screen.set_shader_parameter("broadcast",preload("res://assets/textures/expanded/bulletin.png"))
	var panel := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.672,0.504)
	panel.mesh = quad
	panel.material_override = screen
	panel.layers = 4
	panel.position.z = 0.307
	add_child(panel)
	stream = preload("res://assets/audio/receiver.wav")
	bus = &"Ambience"
	max_distance = 7.5
	unit_size = 2
	volume_db = -13
	finished.connect(_flip)
	switch(true)

func _flip() -> void:
	page = 9.0-page
	if is_processing():
		play()

func switch(on: bool) -> void:
	set_process(on)
	screen.set_shader_parameter("power",float(on))
	if on and (AudioServer.get_driver_name() != "Dummy" or not Engine.get_write_movie_path().is_empty()):
		play()
	else:
		stop()

func _process(_delta: float) -> void:
	if playing:
		screen.set_shader_parameter("phase",page+minf(8.999,get_playback_position()))

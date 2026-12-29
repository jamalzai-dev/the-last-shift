extends Control
## A recovered card and the local recorder share the paper modal's input and close action.
const IVORY := Color("eae5d2")
const STEEL := Color("aebeb5")
const DARK := Color("192829")
const RED := Color("a73729")
const LCD := Color("bfdfb8")
var badge := false
var elapsed := 0.0
var counter: Label
var peaks := PackedFloat32Array()


func show_item(card: bool, data: AudioStreamWAV) -> void:
	badge = card
	for node in get_children():
		remove_child(node)
		node.queue_free()
	size = Vector2(620,368)
	set_anchors_and_offsets_preset(Control.PRESET_CENTER,Control.PRESET_MODE_KEEP_SIZE)
	position.y -= 18
	show()
	if badge:
		_type("NORTHLINE",76,23,42,IVORY,"PaperHeading")
		_type("EMPLOYEE ACCESS",402,41,16,IVORY,"ObjectCaption")
		_type("Eli Ward",46,110,53,DARK,"PaperHeading")
		_type("Night attendant    /    Food Mart",48,178,24,DARK)
		_type("031",439,100,80,DARK,"Heading")
		_type("INACTIVE",436,215,27,RED,"PaperHeading")
		_type("Uniform returned. One item outstanding.",48,229,19,DARK)
		_type("If found, return to the station office.",48,307,18,DARK)
	else:
		_type("DASHCAM",41,21,35,IVORY,"Heading")
		_type("IMPACT     /     CH  01",408,32,17,STEEL,"ObjectCaption")
		_type("23:59:58    /    AUDIO RECOVERED",49,92,16,LCD,"ObjectCaption")
		counter = _type("",415,89,18,LCD,"Action")
		_type("[Rain against glass. Ragged breathing.]",49,213,20,STEEL)
		_type("“I can see the lights.”   [Metal buckles.]",49,247,23,IVORY,"Action")
		_type("“I’m almost there.”",49,281,23,IVORY,"Action")
		if peaks.is_empty() and data and data.format == AudioStreamWAV.FORMAT_16_BITS:
			var pcm := data.data
			for i in 104:
				var level := 0
				for j in range(i*pcm.size()/208,(i+1)*pcm.size()/208,16):
					level = maxi(level,absi(pcm.decode_s16(j*2)))
				peaks.append(clampf(level/19000.0,0,1))
		seek(0)
	queue_redraw()


func seek(seconds: float) -> void:
	elapsed = seconds
	counter.text = tr("END OF FILE") if elapsed>=6.57 else tr("PLAY    00:0%d / 00:06") % int(elapsed)
	queue_redraw()


func _type(words: String, x: float, y: float, pixels: int, tint: Color, role := "Direction") -> Label:
	var line := Label.new()
	line.theme_type_variation = role
	line.text = tr(words)
	line.position = Vector2(x,y)
	line.add_theme_color_override("font_color",tint)
	line.add_theme_color_override("font_outline_color",Color.TRANSPARENT)
	line.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
	line.add_theme_font_size_override("font_size",pixels)
	add_child(line)
	return line


func _draw() -> void:
	var plate := StyleBoxFlat.new()
	plate.set_corner_radius_all(17)
	plate.shadow_size = 18
	plate.shadow_color = Color(0,0,0,.57)
	plate.bg_color = IVORY if badge else Color("252c2c")
	draw_style_box(plate,Rect2(Vector2.ZERO,size))
	if badge:
		draw_rect(Rect2(0,16,620,74),DARK)
		draw_rect(Rect2(0,90,620,6),RED)
		for i in 3:
			draw_line(Vector2(23+i*13,67),Vector2(31+i*13,37),IVORY,7)
		draw_line(Vector2(46,282),Vector2(575,282),DARK,1)
		draw_rect(Rect2(412,211,153,48),RED,false,3)
		for i in 43:
			draw_rect(Rect2(393+i*4,302,1+(i*17)%3,34),DARK)
	else:
		draw_circle(Vector2(578,44),6,Color("db775f"))
		draw_rect(Rect2(27,74,566,260),Color("0c1717"))
		draw_line(Vector2(48,199),Vector2(571,199),Color("435755"))
		for i in peaks.size():
			var level := 3+peaks[i]*28
			var tint := LCD if i*6.58/104 <= elapsed else Color("496665")
			draw_rect(Rect2(49+i*5,156-level,3,2*level),tint)

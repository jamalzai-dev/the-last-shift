"""Encode the 12 fps verification sequence from visitor_fit.gd, silent."""
import bpy, sys
from pathlib import Path

frames = Path(sys.argv[-2]).resolve()
output = Path(sys.argv[-1]).resolve()
files = sorted(frames.glob('*.png'))
assert len(files)==135 and not output.exists()
scene = bpy.context.scene
seq = scene.sequence_editor_create()
strip = seq.strips.new_image("Visitor V2",str(files[0]),channel=1,frame_start=1)
for file in files[1:]:
    strip.elements.append(file.name)
strip.frame_final_duration = len(files)
scene.frame_start,scene.frame_end = 1,len(files)
r = scene.render
r.resolution_x,r.resolution_y = 960,540
r.resolution_percentage = 100
r.fps = 12
r.use_sequencer = True
scene.view_settings.view_transform = 'Standard'
if hasattr(r.image_settings,'media_type'):
    r.image_settings.media_type = 'VIDEO'
r.image_settings.file_format = 'FFMPEG'
r.ffmpeg.format = 'MPEG4'
r.ffmpeg.codec = 'H264'
r.ffmpeg.constant_rate_factor = 'HIGH'
r.ffmpeg.audio_codec = 'NONE'
r.filepath = str(output)
bpy.ops.render.render(animation=True)
assert output.is_file()
movie = seq.strips.new_movie("Verify",str(output),channel=2,frame_start=1)
print('Movie length',movie.frame_duration,movie.fps)
assert movie.frame_duration==len(files) and movie.fps==12

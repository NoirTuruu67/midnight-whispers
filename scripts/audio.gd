extends Node
var guides=false
var loops={}
var bank={}
var voice
var samples=PackedByteArray()
var samplerate=22050
var active_clips=[]
var compression=AudioEffectCompressor.new()
var radio_pos=Vector3(-1,1,-3)
var room_fx=AudioEffectReverb.new()
func _ready():
	for id in ["Ambience","Music","Voices","Foley","Radio","Horror","UI","Behind"]:
		if AudioServer.get_bus_index(id)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,id)
	var i=AudioServer.get_bus_index("Behind")
	AudioServer.set_bus_send(i,"Voices")
	var lp=AudioEffectLowPassFilter.new()
	lp.cutoff_hz=1160
	AudioServer.add_bus_effect(i,lp)
	room_fx.wet=.065
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Foley"),room_fx)
	compression.threshold=-25
	compression.ratio=3
	AudioServer.add_bus_effect(0,compression)
	var limiter=AudioEffectLimiter.new()
	limiter.ceiling_db=-6
	AudioServer.add_bus_effect(0,limiter)
	for bus in ["Horror","Radio","Foley","Ambience","UI"]:
		var soft=AudioEffectLowPassFilter.new()
		soft.cutoff_hz=3600 if bus=="Radio" else 5600
		AudioServer.add_bus_effect(AudioServer.get_bus_index(bus),soft)
	loop("wind","Ambience")
	loop("drone","Music")
	loop("wire","Music")
	loop("hiss","Radio",radio_pos)
	loop("song","Radio",radio_pos)
	loop("buzz","Ambience",Vector3(4.2,1,-4))
	loop("ember","Ambience",Vector3(2.2,.4,.3))
func stream(id):
	if bank.has(id): return bank[id]
	for suffix in [".wav",".ogg"]:
		var path="res://assets/audio/"+id+suffix
		if ResourceLoader.exists(path):
			bank[id]=load(path)
			return bank[id]
	return null
func play(id,pos=null,db=-12.,bus="Foley",speed=1.,repeat=false):
	var audio=stream(id)
	if audio==null: return null
	if repeat:
		audio=audio.duplicate()
		audio.loop_mode=AudioStreamWAV.LOOP_FORWARD
		audio.loop_end=int(audio.get_length()*audio.mix_rate)
	var a
	if pos==null: a=AudioStreamPlayer.new()
	else:
		a=AudioStreamPlayer3D.new()
		a.position=pos
		a.unit_size=1.8
		a.panning_strength=.65
		a.max_db=-15. if repeat else minf(-12.,db)
		a.attenuation_model=AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		a.max_distance=28
		a.attenuation_filter_cutoff_hz=4700
	add_child(a)
	a.bus=bus
	a.stream=audio
	a.pitch_scale=speed
	a.volume_db=db - (5. if bus=="Horror" else 0.)
	if not repeat:
		active_clips=active_clips.filter(func(x):return is_instance_valid(x))
		if active_clips.size()>17:
			var old=active_clips.pop_front()
			old.queue_free()
		active_clips.append(a)
		a.finished.connect(a.queue_free)
	a.play()
	return a
func loop(id,bus,pos=null):
	loops[id]=play(id,pos,-64,bus,1.,true)
func mix_scene(d,s,loc,focus,talk,menu,quiet):
	var t=s.tension
	var duck=16. if talk else 0.
	var radio=linear_to_db(max(.0001,s.volume))
	var audible=s.on and not menu
	var values={
		"wind":-29 if menu or loc=="yard" else (-49 if s.curtain else -40),
		"drone":-43 if menu else -64+24*t-duck,
		"wire":-80+40*t-duck,
		"ember":-30 if s.fuel>0 else -55,
		"buzz":-48 if s.power else -80,
		"hiss":(-58 if s.freq in [90,96,101,103] else -39)+radio-duck if audible else -80,
		"song":-21+radio if audible and s.freq==90 else -80}
	room_fx.room_size=.27 if loc in ["store","bath"] else .65
	room_fx.wet=.03 if loc=="yard" else .08
	for k in values:
		var a=loops[k]
		if not is_instance_valid(a): continue
		var target=values[k]
		if quiet: target=-74
		if focus and k in ["wind","wire","drone"]: target-=12
		if loc in ["bed","store","bath"] and k in ["hiss","song","buzz","ember"]:
			target-=9
			a.attenuation_filter_cutoff_hz=980
		elif a is AudioStreamPlayer3D: a.attenuation_filter_cutoff_hz=4700
		if a is AudioStreamPlayer3D: a.max_db=minf(-18.,float(target)+2.)
		a.volume_db=lerp(a.volume_db,float(target),min(1.,d*(6 if quiet else 2.4)))
func configure(opt):
	guides=opt.guides
	for bus in ["Master","Voices","Ambience","Foley","Horror","Music","UI","Radio"]:
		var key="volume" if bus=="Master" else ("voices" if bus=="Voices" else "effects")
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus),linear_to_db(opt[key])-({"UI":9.,"Horror":6.,"Foley":5.,"Radio":3.,"Ambience":2.,"Music":3.}.get(bus,0.)))
	AudioServer.set_bus_effect_enabled(0,0,opt.compress)
func stop_voice():
	if is_instance_valid(voice): voice.queue_free()
	voice=null
	samples.clear()
func say(line,where,closed=false,volume=1.):
	stop_voice()
	var id=line.id if stream(line.id)!=null else "guide"+str(int(line.guide))
	voice=play(id,where,(-23. if id.begins_with("guide") else -13.)+linear_to_db(volume),"Behind" if closed else "Voices")
	if not is_instance_valid(voice): return
	if id.begins_with("guide") and not guides: voice.volume_db=-100.
	if voice.stream is AudioStreamWAV:
		samples=voice.stream.data
		samplerate=voice.stream.mix_rate
func amplitude():
	if not is_instance_valid(voice) or not voice.playing: return 0.
	var t=voice.get_playback_position()
	if samples.size()<512: return abs(sin(t*12))*.65
	var index=int(t*samplerate)*2
	var peak=0
	for i in range(index,min(index+768,samples.size()-1),8):
		peak=max(peak,abs(samples.decode_s16(i)))
	return clamp(peak/13500.,0.,1.)
func pause_all(value):
	for a in get_children(): a.stream_paused=value
func step(p,material):
	var id=("snow" if material=="yard" else "step")+str(randi()%3)
	play(id,p,-30 if material=="rug" else -23,"Foley",randf_range(.87,1.12))

func _exit_tree():
	for a in get_children():
		a.stop()
		a.stream=null

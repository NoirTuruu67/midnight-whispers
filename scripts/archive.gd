extends RefCounted
const FILE="user://night01.json"
const PREFS="user://options.json"
const KEYS={"forward":KEY_W,"back":KEY_S,"left":KEY_A,"right":KEY_D,"run":KEY_SHIFT,"crouch":KEY_CTRL,"use":KEY_E,"light":KEY_F,"inspect":KEY_R,"journal":KEY_TAB,"listen":KEY_Q}
const DEFAULT={"volume":.62,"effects":.62,"voices":.79,"guides":false,"waypoint":true,"sensitivity":1.,"size":23,"quality":2,"light":1.,"distortion":.54,"motion":true,"flicker":false,"compress":true,"bindings":KEYS,"endings":[]}
static func fresh():
	return {"version":1,"night":1,"scene":"house","phase":0,"pos":[0.,.02,9.5],"yaw":0.,"pitch":0.,"time":0.,"trust":0,"checks":0,"tension":.08,"choice":"","evidence":[],"questions":[],"history":[],"flags":[],"inventory":["Гар чийдэн","Гэрийн түлхүүр"],"battery":100.,"fuel":0.,"temp":8.,"curtain":false,"television":true,"power":true,"on":false,"freq":94,"volume":.8,"locked":false,"result":""}
static func read_json(path):
	if not FileAccess.file_exists(path): return null
	var parser=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path))!=OK: return null
	return parser.data
static func valid(s):
	if not s is Dictionary: return false
	var schema=fresh()
	for k in schema:
		if not s.has(k): return false
		if typeof(schema[k]) in [TYPE_INT,TYPE_FLOAT]:
			if typeof(s[k]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(s[k]): return false
		elif typeof(schema[k])!=typeof(s[k]): return false
	if s.version!=1 or s.phase<0 or s.phase>9 or s.phase!=int(s.phase) or s.pos.size()!=3: return false
	for v in s.pos:
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or abs(v)>12: return false
	for key in ["flags","history","inventory","evidence","questions"]:
		for v in s[key]:
			if not v is String: return false
	return s.pos[1]>=-.1 and s.pos[1]<2
static func resume(path=FILE):
	for suffix in ["",".bak"]:
		var data=read_json(path+suffix)
		if valid(data):
			data.phase=int(data.phase)
			data.freq=int(data.freq)
			return data
	return null
static func settings():
	var opts=DEFAULT.duplicate(true)
	var data=read_json(PREFS)
	if data is Dictionary:
		for k in opts:
			if not data.has(k): continue
			if typeof(opts[k])==TYPE_BOOL and data[k] is bool: opts[k]=data[k]
			elif typeof(opts[k]) in [TYPE_INT,TYPE_FLOAT] and typeof(data[k]) in [TYPE_INT,TYPE_FLOAT]:
				opts[k]=clamp(data[k],0.,36.)
			elif k=="bindings" and data[k] is Dictionary:
				for b in KEYS:
					if typeof(data[k].get(b)) in [TYPE_INT,TYPE_FLOAT]: opts.bindings[b]=int(data[k][b])
			elif k=="endings" and data[k] is Array:
				opts.endings=data[k].filter(func(k):return k in ["dawn","host","empty"])
	opts.quality=clampi(int(opts.quality),0,2)
	opts.size=clampi(int(opts.size),17,30)
	for k in ["volume","voices","effects","distortion"]: opts[k]=min(1.,opts[k])
	opts.sensitivity=clamp(opts.sensitivity,.2,3.)
	opts.light=clamp(opts.light,.65,1.6)
	return opts
static func write(data,path=FILE):
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if f==null: return false
	f.store_string(JSON.stringify(data))
	f.flush()
	f.close()
	if path!=PREFS and not valid(read_json(path+".tmp")): return false
	if FileAccess.file_exists(path) and (path==PREFS or valid(read_json(path))):
		DirAccess.copy_absolute(path,path+".bak")
	return DirAccess.rename_absolute(path+".tmp",path)==OK
static func outcome(s,opened):
	var proof=0
	for key in ["sideA","sideB","fence","call","diary","signal","original"]:
		if key in s.evidence: proof+=1
	if proof>=3 and not opened: return "dawn"
	if s.choice=="in" and (opened or proof<2): return "host"
	return "empty"

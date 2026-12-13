extends "res://scripts/build.gd"
var grid=[]
var curtains=[]
var chair
var bulb
var stove
var dial
var env
var tv
var lamp
var gate
var moon
var clock_hand
var snow
var window_light
var door
var planks=["wood","walnut","cedar"]
func _ready():
	texture("paper",1,"eee2cc",Vector2(2,1.6))
	texture("rug",2)
	texture("photo",3)
	texture("wood",4,"986341")
	texture("walnut",4,"673d2c")
	texture("cedar",4,"805433")
	texture("grain",4,"ae8c6e")
	tv=texture("tv",5,"161727")
	var glass=ShaderMaterial.new()
	glass.shader=preload("res://shaders/frost.gdshader")
	materials.glass=glass
	env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("172439")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("98aed6")
	env.ambient_light_energy=.26
	env.fog_enabled=true
	env.fog_light_color=Color("425273")
	env.fog_density=.006
	env.fog_sky_affect=.1
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.18
	env.glow_enabled=true
	env.glow_intensity=.64
	env.ssao_enabled=true
	env.ssao_radius=.7
	env.ssao_intensity=2.6
	var world=WorldEnvironment.new()
	world.environment=env
	add_child(world)
	exterior()
	interior()
	furniture()
func exterior():
	box(at(0,-.13,0),at(90,.23,90),"a5b4cd",true)
	for side in [-1,1]:
		solid(at(side*9,1,0),at(.2,3,25))
		solid(at(0,1,side*11.5),at(18,3,.2))
		for i in range(84):
			var h=randf_range(1.48,1.7)
			var p=at(side*9,h/2,-11.5+i*.275)
			box(p,at(.13,h,.26),planks.pick_random())
			box(p+at(0,h/2,0),at(.165,.055,.27),"94a3bc")
		for i in range(65):
			var x=-8.85+i*.277
			var h=randf_range(1.36,1.54)
			if abs(x)<1.05: h=1.67
			box(at(x,h/2,side*11.5),at(.26,h,.14),"walnut" if abs(x)>1.05 else "315566")
			box(at(x,h,side*11.5),at(.28,.063,.16),"8393a8")
		for y in [.4,1.14]:
			box(at(0,y,11.39),at(18,.13,.1),"wood")
		var roof=box(at(side*3.12,3.53,-.25),at(6.77,.23,10.68),"afb8ce")
		roof.rotation.z=-side*.268
		box(at(side*3.12,3.39,-.25),at(6.77,.24,10.7),"walnut").rotation.z=-side*.268
		for i in range(13):
			box(at(side*6.04,.11+.213*i,-.25),at(.15,.202,9.65),planks.pick_random())
		for i in range(16):
			box(at(side*1.6+randf_range(-.23,.23),.002,4.9+i*.39),at(.115,.006,.29),"7889a3").rotation.y=randf_range(-.25,.25)
	for i in range(8):
		box(at(0,2.79+i*.199,4.52),at(11.9-i*1.49,.19,.15),planks.pick_random())
	for i in range(13):
		for x in [-5.1,-1.13,1.13,5.1]:
			var width=1.8 if abs(x)>4 else .96
			box(at(x,.105+i*.21,4.61),at(width,.202,.1),planks.pick_random())
	for x in [-2.78,2.78]:
		for i in [0,1,2,3,4,11,12]:
			box(at(x,.105+i*.21,4.61),at(2.85,.202,.1),"wood")
	for x in [-6,-.7,.7,6]:
		box(at(x,1.37,4.68),at(.18,2.79,.17),"walnut")
	box(at(0,2.52,4.95),at(2.5,.14,1.04),"wood")
	box(at(0,2.6,4.95),at(2.55,.08,1.08),"adbed2")
	oval(at(0,2.29,4.96),at(.115,.16,.115),"+ffba5a")
	light(at(0,2.11,5.05),"ffc084",1.3,4,true)
	for x in [-7.1,6.9,17]:
		var p=at(x,0,8 if x>0 else 3)
		cyl(p+at(0,3,0),.11,6.3,"wood",.081)
		box(p+at(0,5.6,0),at(1.48,.12,.14),"46332b")
		rod(p+at(0,4.1,0),p+at(-.74,4.7,0),.039,"24201e")
		cyl(p+at(-.74,4.66,0),.26,.14,"2a2520",.11)
		oval(p+at(-.74,4.56,0),at(.21,.18,.21),"+ffc275")
		light(p+at(-.74,4.34,0),"ffab58",3.6,7,true)
		for offset in [-.5,.5]:
			var prev=p+at(offset,5.68,0)
			for i in range(1,13):
				var q=p+at(offset,5.68-sin(PI*i/12)*1.35,-i*1.7)
				rod(prev,q,.019,"100f10")
				prev=q
	for i in range(26):
		var a=i*TAU/26
		var p=at(sin(a)*randf_range(18,27),0,cos(a)*randf_range(19,28))
		if i%3==1:
			cyl(p+at(0,.82,0),2.65,1.64,"a1947f")
			cyl(p+at(0,2.1,0),2.8,.94,"c0c2c3",.65)
			cyl(p+at(0,1.26,0),2.67,.09,"293249")
			cyl(p+at(0,2.8,0),.1,1.6,"2a2421")
		else:
			box(p+at(0,1.3,0),at(5.4,2.6,4),"walnut")
			box(p+at(0,2.7,0),at(5.9,.25,4.4),"919eb4")
			for s in [-1,1]:
				box(p+at(s*2.71,1.54,0),at(.04,.66,.91),"+975328")
				box(p+at(0,1.54,s*2.01),at(1,.62,.04),"+86462a")
		oval(p*1.9+at(0,-2,0),at(26,randf_range(12,22),24),"141a26")
	moon=oval(at(-4,14,-31),at(8.8,8.8,8.8),"+881514")
	snow=CPUParticles3D.new()
	snow.amount=2300
	snow.lifetime=7
	snow.preprocess=7
	snow.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents=at(13,.2,4.9)
	snow.direction=at(.26,-1,.08)
	snow.spread=16
	snow.gravity=at(.04,-.1,0)
	snow.initial_velocity_min=1.1
	snow.initial_velocity_max=1.6
	snow.mesh=SphereMesh.new()
	snow.mesh.radial_segments=5
	snow.mesh.rings=3
	snow.mesh.radius=.011
	snow.mesh.height=.032
	snow.mesh.material=mat("aabacb")
	snow.position=at(-2,7,9.6)
	add_child(snow)
func wall(x,z,w,d):
	box(at(x,1.36,z),at(w,2.72,d),"paper",true)
	for y in [.08,2.62]:
		box(at(x,y,z),at(w+.046,.16,d+.04),"walnut")
func interior():
	solid(at(0,-.07,-.25),at(12,.14,9.5))
	for i in range(39):
		box(at(0,-.026,-4.875+i*.244),at(12,.05,.241),planks.pick_random())
	box(at(0,2.77,-.25),at(12.1,.1,9.69),"a09176")
	for i in range(7): box(at(0,2.66,-4.86+i*1.52),at(12,.16,.13),"walnut")
	wall(0,-5,12,.17)
	for s in [-1,1]:
		wall(6*s,-.25,.16,9.5)
		wall(4.73*s,.8,2.45,.14)
		for seg in [[-3.71,2.58],[.42,2.44],[3.91,1.18]]:
			wall(3.53*s,seg[0],.15,seg[1])
		for z in [-1.6,2.48]:
			box(at(3.53*s,2.43,z),at(.19,.58,1.82),"wood",true)
			for offset in [-.79,.79]:
				box(at(3.53*s,1.09,z+offset),at(.24,2.18,.12),"walnut",true)
		wall(5.05*s,4.5,1.95,.16)
		wall(1.06*s,4.5,.87,.16)
		var x=s*2.78
		box(at(x,.5,4.5),at(2.63,1,.18),"paper",true)
		box(at(x,2.52,4.5),at(2.63,.4,.18),"wood",true)
		solid(at(x,1.66,4.5),at(2.64,1.31,.1),"window" if s==1 else "small_window")
		quad(at(x,1.66,4.51),2.64,1.32,"glass")
		for y in [1,1.93,2.33]: box(at(x,y,4.51),at(2.78,.073,.32),"wood")
		for off in [-1.29,-.44,.44,1.29]: box(at(x+off,1.66,4.5),at(.082,1.36,.32),"walnut")
		box(at(x,1,4.32),at(2.78,.07,.32),"grain")
		for off in [-1,1]:
			for i in range(5):
				box(at(x+off*(1.12+i*.082),1.54,4.23+sin(i*2.)*.05),at(.095,1.99,.094),"6b3932" if i%2 else "824b42")
		if s==1:
			for i in range(24):
				curtains.append(box(at(x-1.15+i*.1,1.56,4.2+sin(i*2.)*.05),at(.11,1.94,.08),"64322b" if i%2 else "713935"))
	box(at(0,2.47,4.5),at(1.4,.5,.21),"wood",true)
	door=Node3D.new()
	add_child(door)
	door.position=at(-.64,0,4.5)
	box(at(.64,1.12,0),at(1.28,2.24,.17),"walnut",false,"",door)
	for s in [-1,1]:
		for y in [.59,1.64]:
			box(at(.64,y,.094*s),at(1.03,.86,.035),"wood",false,"",door)
			box(at(.64,y,.121*s),at(.91,.74,.03),"walnut",false,"",door)
		oval(at(1.11,1,.18*s),at(.11,.11,.1),"bc9760",door)
		oval(at(.64,1.57,.14*s),at(.051,.051,.03),"c7a36b",door)
	solid(at(0,1.12,4.5),at(1.28,2.24,.36),"door")
	for x in [-4.75,4.75]:
		for z in [-2.3,2.7]:
			grid.append(light(at(x,2.23,z),"ffd394" if z<0 else "96b5da",.86,3.8,true))
			cyl(at(x,2.52,z),.21,.19,"9d865a",.08)
			oval(at(x,2.4,z),at(.16,.16,.16),"d7b880")
	bulb=light(at(.19,2.2,.6),"ffbf7c",1.31,5.8,true)
	grid.append(bulb)
	cyl(at(.19,2.5,.6),.015,.49,"221b19")
	cyl(at(.19,2.33,.6),.38,.24,"a17b42",.14)
	oval(at(.19,2.23,.6),at(.18,.15,.18),"f9cf86")
	window_light=light(at(2.55,1.9,4.13),"719dff",.85,3.9)
	quad(at(0,.008,.3),4.45,5.97,"rug",at(-PI/2,0,0))
	quad(at(-1.66,1.57,-4.884),3.4,1.94,"rug")
	quad(at(-3.439,1.55,.1),2.83,1.83,"rug",at(0,PI/2,0))
func table(x,z,w,d,y=.82):
	box(at(x,y-.043,z),at(w,.086,d),"wood")
	solid(at(x,y/2,z),at(w,y,d))
	for s in [-1,1]:
		for a in [-1,1]:
			box(at(x+s*(w/2-.088),y/2,z+a*(d/2-.085)),at(.093,y,.093),"walnut")
func furniture():
	table(-1.58,-3.05,2.63,1.25)
	box(at(-1.58,.813,-3.05),at(2.67,.041,1.29),"rug")
	for x in [-2.91,-.25]: box(at(x,.635,-3.05),at(.025,.41,1.29),"rug")
	var p=at(-1.03,1.041,-2.96)
	box(p,at(.78,.4,.255),"wood",true,"radio")
	box(p+at(0,0,.135),at(.735,.36,.034),"201b18")
	for i in range(16):
		box(p+at(-.097,-.14+i*.018,.157),at(.469,.007,.008),"8e7050")
	for y in [-.08,.071]:
		rod(p+at(.26,y,.148),p+at(.26,y,.211),.055,"c8a971")
		rod(p+at(.26,y,.212),p+at(.26,y,.218),.04,"42352f")
	box(p+at(-.096,.145,.157),at(.46,.039,.008),"+cc7f2d")
	dial=box(p+at(0,.145,.165),at(.006,.048,.008),"491411")
	rod(p+at(.32,.199,-.08),p+at(.54,.89,-.17),.007,"827e74")
	box(at(-1.72,.85,-2.62),at(.39,.014,.31),"efdbad").rotation.y=-.16
	solid(at(-1.72,.895,-2.62),at(.46,.13,.38),"note",2)
	for i in range(7):
		box(at(-1.72,.858,-2.71+i*.027),at(randf_range(.16,.28),.002,.003),"4a3927")
	cyl(at(-2.22,.88,-3.12),.145,.09,"3c2921",.09)
	cyl(at(-2.22,.994,-3.12),.074,.16,"a7803c",.046)
	oval(at(-2.22,1.15,-3.12),at(.148,.23,.148),"+ffae3b")
	cyl(at(-2.22,1.29,-3.12),.05,.12,"+ffc970",.035)
	cyl(at(-2.22,1.36,-3.12),.066,.018,"735132")
	lamp=light(at(-2.22,1.2,-3.04),"ff9e43",1.64,3.66,true)
	cyl(at(-2.51,.918,-2.7),.071,.165,"dfd6b7",.087)
	cyl(at(-2.51,1.002,-2.7),.077,.004,"41251d")
	oval(at(-2.615,.928,-2.7),at(.078,.095,.026),"d2c5a3")
	chair=Node3D.new()
	add_child(chair)
	chair.position=at(-2.3,0,-1.73)
	for x in [-.2,.2]:
		for z in [-.21,.21]:
			var h=.48 if z<0 else 1.04
			box(at(x,h/2,z),at(.051,h,.051),"wood",false,"",chair)
	box(at(0,.47,0),at(.5,.058,.53),"wood",false,"",chair)
	box(at(0,.9,.21),at(.43,.17,.06),"wood",false,"",chair)
	solid(at(-2.3,.43,-1.73),at(.49,.86,.49))
	box(at(1.51,1.57,-4.86),at(1.66,1.31,.14),"walnut",true,"portrait")
	box(at(1.51,1.57,-4.78),at(1.54,1.2,.036),"ae844d")
	quad(at(1.51,1.57,-4.753),1.48,1.14,"photo")
	grid.append(light(at(1.65,2,-3.23),"ffd19a",1.04,3.8,true))
	table(1.75,-4.23,2.55,.78,.68)
	box(at(1.16,.763,-4.12),at(.455,.16,.333),"29251f",true,"phone")
	cyl(at(1.16,.854,-4.068),.123,.03,"ae946d")
	for i in range(10):
		cyl(at(1.16+.092*cos(i*.628),.872,-4.068+.092*sin(i*.628)),.019,.01,"30221b")
	box(at(1.16,.92,-4.21),at(.526,.071,.098),"191611")
	for s in [-1,1]: oval(at(1.16+.205*s,.89,-4.21),at(.15,.14,.16),"211b17")
	box(at(2.45,1.028,-4.23),at(.812,.69,.531),"wood",true,"tv")
	box(at(2.42,1.028,-3.952),at(.692,.61,.036),"191718")
	quad(at(2.38,1.044,-3.93),.54,.48,"tv")
	for s in [0,1]:
		rod(at(2.716,.93+s*.14,-3.96),at(2.716,.93+s*.14,-3.91),.048,"85735a")
		rod(at(2.47,1.36,-4.26),at(2.22+s*.51,1.84,-4.26),.007,"565451")
	box(at(2.83,.415,.33),at(.94,.81,.8),"302722",true,"stove")
	cyl(at(3.08,1.8,.1),.118,2.1,"453830")
	for y in [.9,1.52,2.23]: cyl(at(3.08,y,.1),.132,.047,"211e1e")
	box(at(2.351,.41,.33),at(.04,.34,.59),"151313")
	for i in range(5): box(at(2.325,.32+i*.039,.33),at(.012,.017,.364),"+fe5923")
	stove=light(at(2.14,.4,.33),"ff6c21",1.12,2.5)
	cyl(at(2.71,.95,.43),.196,.244,"ada593",.149)
	cyl(at(2.71,1.094,.43),.153,.05,"898574",.114)
	rod(at(2.59,.93,.43),at(2.39,1.125,.43),.049,"827d72")
	for side in [-1,1]:
		rod(at(2.71,1,.43+side*.16),at(2.71,1.27,.43+side*.12),.016,"35271c")
	rod(at(2.71,1.27,.31),at(2.71,1.27,.55),.027,"463425")
	side_rooms()

func side_rooms():
	# Bedroom
	box(at(-5.19,.29,-1.28),at(1.36,.56,2.39),"walnut",true)
	box(at(-5.19,.603,-1.28),at(1.39,.17,2.41),"ac946e")
	box(at(-5.19,.701,-.93),at(1.41,.083,1.78),"rug")
	oval(at(-5.17,.74,-2.13),at(1.12,.25,.49),"ded3bc")
	box(at(-4.74,1.14,-4.56),at(1.91,2.28,.7),"walnut",true,"wardrobe")
	for s in [-1,1]:
		box(at(-4.74+s*.461,1.16,-4.18),at(.898,2.14,.095),"wood")
		box(at(-4.74+s*.461,1.16,-4.126),at(.757,1.96,.035),"walnut")
		oval(at(-4.74+s*.102,1.17,-4.065),at(.085,.085,.092),"cfa963")
	table(-4.58,.36,1.94,.62)
	box(at(-4.66,.94,.36),at(.59,.24,.32),"393733",true,"tape")
	box(at(-4.66,.954,.188),at(.308,.151,.024),"c4bfa3")
	for x in [-4.73,-4.59]:
		rod(at(x,.951,.17),at(x,.951,.155),.041,"251e19")
	for i in range(6): box(at(-4.8+i*.054,1.075,.34),at(.042,.034,.08),"c4b99d")
	box(at(-5.24,.89,.31),at(.33,.11,.31),"5b3024",true,"diary")
	# Bathroom
	box(at(-5.64,.47,2.55),at(.5,.9,1.25),"4d655e",true)
	oval(at(-5.54,.94,2.55),at(.8,.19,1.04),"c3b896")
	box(at(-5.864,1.573,2.55),at(.116,1.04,.811),"walnut",true,"mirror")
	box(at(-5.795,1.573,2.55),at(.024,.968,.75),"657687")
	cyl(at(-4.38,.246,1.45),.31,.476,"b7b69f",.374)
	# Kitchen
	box(at(5.54,.45,-2.26),at(.72,.9,3.24),"52635b",true)
	box(at(5.54,.91,-2.26),at(.745,.09,3.26),"ac9569")
	for i in range(7):
		box(at(5.161,.46,-3.62+i*.455),at(.035,.81,.425),"435049")
		oval(at(5.12,.64,-3.62+i*.455),at(.063,.066,.063),"b58849")
		cyl(at(5.64,1.081,-3.61+i*.307),.103,randf_range(.2,.31),["a8895b","754329","b8ad91"].pick_random())
	box(at(4.23,.97,-4.46),at(.953,1.94,.807),"a7ac93",true,"fridge")
	box(at(4.23,1.423,-4.043),at(.952,.038,.026),"343432")
	box(at(4.59,1.18,-4.012),at(.041,.32,.072),"474336")
	box(at(4.49,1.535,.696),at(.655,.853,.054),"e2cd9d",true,"calendar")
	letters(at(4.49,1.55,.661),"2007   •   I\n\n  14  \n\nНЯМ","6c1f19",.0021,PI)
	# Entry clock and utility cupboard
	rod(at(2.498,2.217,4.202),at(2.498,2.217,4.1),.3,"392316")
	rod(at(2.498,2.217,4.092),at(2.498,2.217,4.076),.258,"cab997")
	clock_hand=box(at(2.498,2.32,4.062),at(.014,.211,.018),"151413")
	solid(at(2.498,2.217,4.085),at(.55,.55,.12),"clock",2)
	box(at(5.82,1.48,2.56),at(.21,.737,.559),"50625b",true,"fuse")
	box(at(5.704,1.48,2.56),at(.036,.542,.431),"161c1b")
	for i in range(3):
		box(at(5.66,1.48,2.425+i*.136),at(.09,.3,.091),"d4c392")
		box(at(5.586,1.524,2.425+i*.136),at(.086,.084,.086),"812d26" if i==1 else "353233")
	oval(at(5.68,1.792,2.56),at(.051,.052,.052),"+ff371a")
	table(4.71,1.216,1.974,.64)
	for i in range(5):
		box(at(4.21,.856+i*.064,1.21),at(.395,.06,.29),planks.pick_random()).rotation.y=randf_range(-.15,.15)
	box(at(5.14,.909,1.248),at(.426,.182,.218),"614a29",true,"cells")
	for i in range(3): cyl(at(5.05+i*.079,1.024,1.27),.032,.121,"b99f74")
	for i in range(3):
		box(at(4.35,.237+i*.447,3.907),at(1.12,.44,.614),"wood",true)
		box(at(4.35,.237+i*.447,3.59),at(.163,.063,.028),"302320")
func apply_state(s):
	for l in grid: l.visible=s.power
	for c in curtains: c.visible=s.curtain
	tv.set_shader_parameter("active",float(s.power and s.television))
	materials.photo.set_shader_parameter("changed",float(s.phase>=5))
	window_light.light_energy=.19 if s.curtain else .86
	chair.rotation.y=2.45 if s.phase>=6 else -.21
	dial.position.x=-1.346+.435*(s.freq-88)/20
	clock_hand.rotation.z=.13 if s.phase<2 else -.08
	stove.light_energy=.32 if s.fuel<=0 else 1.14
func quality(level,amount):
	env.ssao_enabled=level>0
	env.glow_enabled=level>0
	for l in grid: l.shadow_enabled=level>0
	for m in materials.values():
		if m is ShaderMaterial and m.shader==skin:
			m.set_shader_parameter("snap",amount*.25)

extends "res://scripts/build.gd"
var ice
var cold_light
var doors=[]
var hinges={}
var power_on=true
var mirror_cam
var reflection
var mist_boxes=[]
var marks=[]
var clock_short
var curtains_peek=false
var rack
func finishes():
	glaze("steel","a4a7a2",.55,.32)
	glaze("bronze","ca9554",.59,.33)
	glaze("stove_iron","332f2d",.52,.49)
	glaze("enamel","bac4aa",.17,.37)
	glaze("pottery","c8b596",.09,.27)
	glaze("bottle","36544a",.14,.19)
	glaze("handle","3c2d24",.24,.37)
func mist(env):
	env.volumetric_fog_enabled=true
	env.volumetric_fog_density=0.
	env.volumetric_fog_length=39.
	env.volumetric_fog_detail_spread=2.15
	env.volumetric_fog_temporal_reprojection_amount=.79
	for data in [[at(0,4,19),at(63,15,28.6),.208],[at(0,4,-19),at(63,15,27),.16],[at(-15,4,0),at(17,15,12),.18],[at(15,4,0),at(17,15,12),.18]]:
		var v=FogVolume.new()
		v.shape=RenderingServer.FOG_VOLUME_SHAPE_BOX
		v.size=data[1]
		v.material=ShaderMaterial.new()
		v.material.shader=preload("res://shaders/mist.gdshader")
		v.material.set_shader_parameter("strength",data[2])
		add_child(v)
		v.position=data[0]
		mist_boxes.append(v)
	# Lower pockets collect around the fence and recede up the road.
	for i in range(13):
		var base=at(-8.+i*1.37,0,11.1)
		oval(base,at(2.4,randf_range(.24,.74),1.5),"9faec7")
	for p in [at(6,0,9.4),at(-7.6,0,7.6),at(-4.4,0,14.2),at(8.6,0,13)]:
		var top=p+at(.13,randf_range(4.,6.1),.14)
		rod(p,top,.073,"392d26")
		for j in range(13):
			var a=p.lerp(top,randf_range(.33,.97))
			var b=a+at(randf_range(-1.42,1.42),randf_range(.56,1.5),randf_range(-1.2,1.2))
			rod(a,b,.024,"40352d")
			for f in [-1,1]:
				rod(a.lerp(b,.55),b+at(f*.35,.41,-.1),.011,"352c26")
	var pole=at(3.9,0,10.84)
	cyl(pole+at(0,2.,0),.087,4.2,"walnut")
	rod(pole+at(0,3.48,0),pole+at(-.83,4.,0),.028,"steel")
	cyl(pole+at(-.83,3.96,0),.245,.16,"handle",.075)
	oval(pole+at(-.83,3.87,0),at(.17,.16,.17),"+ffa459")
	var pool=light(pole+at(-.83,3.67,0),"ffb568",3.,5.4,true)
	pool.light_volumetric_fog_energy=3.2
	for j in range(2):
		var prev=pole+at(0,4+j*.08,0)
		for i in range(1,14):
			var q=prev+at(-1.,-.24*cos((i-1)*.26)+j*.015,0.)
			rod(prev,q,.012,"1c1c20")
			prev=q
func jar(parent,p,r,h,c,lid="bronze"):
	cyl(p+at(0,h*.43,0),r,h*.83,c,-1,parent)
	cyl(p+at(0,h*.895,0),r,h*.11,c,r*.73,parent)
	cyl(p+at(0,h*.98,0),r*.79,h*.085,lid,-1,parent)
	cyl(p+at(0,h*.51,0),r+.001,h*.31,"cdbb92",-1,parent)
	cyl(p+at(0,h*.61,0),r+.002,.008,"92362c",-1,parent)
func flask(parent,p,h,c):
	cyl(p+at(0,h*.32,0),.051,h*.64,c,-1,parent)
	cyl(p+at(0,h*.71,0),.051,h*.15,c,.023,parent)
	cyl(p+at(0,h*.876,0),.023,h*.19,c,-1,parent)
	cyl(p+at(0,h*.975,0),.026,.025,"ad7c51",-1,parent)
	cyl(p+at(0,h*.34,0),.052,h*.32,"e5d9b4",-1,parent)
	cyl(p+at(0,h*.37,0),.053,.026,"38667e",-1,parent)
func refrigerator():
	var base=pivot(at(4.23,0,-4.46))
	solid(at(4.23,.97,-4.46),at(.953,1.94,.84),"fridge")
	var ice_color="enamel"
	for s in [-1,1]:
		bevel(at(s*.444,.989,0),at(.072,1.88,.78),.028,ice_color,base)
		bevel(at(0,.989+s*.896,0),at(.932,.092,.78),.037,ice_color,base)
		cyl(at(.35*s,.043,0),.048,.095,"282525",-1,base)
	box(at(0,1.,-.355),at(.878,1.76,.05),"a4b4aa",false,"",base)
	bevel(at(0,1.709,.021),at(.807,.279,.681),.026,"bccaba",base)
	box(at(0,1.68,.375),at(.263,.03,.018),"steel",false,"",base)
	for y in [.43,.87,1.236,1.55]:
		for j in range(14):
			var x=-.39+j*.06
			rod(at(x,y,-.31),at(x,y,.32),.006,"steel",base)
		rod(at(-.42,y,.321),at(.42,y,.321),.015,"steel",base)
	bevel(at(0,.268,.004),at(.789,.208,.614),.034,"798777",base)
	bevel(at(0,.323,.32),at(.32,.035,.046),.015,"steel",base)
	for i in range(3):
		flask(base,at(-.31+i*.135,.448,.11),.352 if i==1 else .297,["bottle","e7d9bf","5b3421"][i])
	for j in range(2):
		jar(base,at(.125+.165*j,.448,.095),.073,.21+.025*j,"803526" if j else "56653e")
		bevel(at(-.18+.357*j,1.311,-.038),at(.314,.126,.413),.044,"e2c699",base)
		box(at(-.18+.357*j,1.311,-.038),at(.012,.132,.424),"672d29",false,"",base)
	cyl(at(-.154,1.014,.02),.176,.231,"pottery",.202,base)
	cyl(at(-.154,1.139,.02),.206,.031,"305560",-1,base)
	oval(at(-.154,1.181,.02),at(.09,.055,.09),"handle",base)
	for i in range(4):
		oval(at(.206+.077*(i%2),.946,float(i/2)*.115+.02),at(.096,.129,.088),"ded2b9",base)
	cold_light=light(at(4.22,1.44,-4.075),"e4f1ff",.57,1.65)
	cold_light.light_volumetric_fog_energy=0.
	cold_light.visible=false
	bevel(at(0,1.469,-.272),at(.33,.044,.061),.018,"+c5e4e4",base)
	ice=pivot(at(.47,0,.395),base)
	bevel(at(-.47,.99,.064),at(.94,1.88,.122),.047,"enamel",ice)
	box(at(-.47,1.45,.123),at(.89,.021,.01),"36443b",false,"",ice)
	for y in [.23,1.66]:
		cyl(at(-.001,y,.043),.026,.18,"steel",-1,ice)
	for y in [.98,1.29]:
		rod(at(-.811,y,.11),at(-.811,y,.198),.021,"steel",ice)
	rod(at(-.811,.979,.198),at(-.811,1.29,.198),.022,"handle",ice)
	for y in [.43,1.07]:
		bevel(at(-.47,y,-.071),at(.69,.11,.153),.018,"919e8d",ice)
		rod(at(-.815,y+.126,-.144),at(-.126,y+.126,-.144),.012,"steel",ice)
	for j in range(3):
		jar(ice,at(-.25-.18*j,1.13,-.078),.06,.167,"81552e")
		flask(ice,at(-.239-.186*j,.49,-.072),.325,"bottle")
	var badge=letters(at(4.32,1.718,-3.934),"М И Н С К","384136",.0012)
	badge.reparent(ice)
func wardrobe():
	var base=pivot(at(-4.74,0,-4.56))
	solid(at(-4.74,1.14,-4.56),at(1.91,2.28,.70),"wardrobe")
	box(at(0,1.15,-.319),at(1.86,2.15,.053),"walnut",false,"",base)
	for y in [.147,1.88,2.222]:
		box(at(0,y,0),at(1.88,.063,.675),"wood",false,"",base)
	for y in [.085,2.26]:
		bevel(at(0,y,.017),at(2.017,.093,.823),.021,"walnut",base)
		box(at(0,y+.047,.013),at(1.986,.014,.803),"bronze",false,"",base)
	rod(at(-.91,1.774,.03),at(.91,1.774,.03),.024,"bronze",base)
	for j in range(5):
		var p=at(-.68+j*.341,0,0)
		bevel(p+at(0,2.026,0),at(.308,.192,.48),.035,"wood" if j==3 else "665543",base)
		box(p+at(0,2.063,.241),at(.304,.018,.008),"36281b",false,"",base)
		box(p+at(0,2.008,.25),at(.081,.035,.011),"b99767",false,"",base)
	for j in range(7):
		var px=[-.778,-.625,-.48,-.298,.436,.603,.75][j]
		var coat=pivot(at(px,1.7,.018),base)
		coat.rotation.y=randf_range(-.19,.17)
		var col=["4e3c2c","292e33","782d21","665e54","3d5043","4b3230","282523"][j]
		rod(at(0,.092,0),at(0,-.039,0),.01,"steel",coat)
		for side in [-1,1]:
			rod(Vector3.ZERO,at(0,-.12,.21*side),.016,"wood",coat)
			oval(at(0,-.436,.166*side),at(.146,.725,.155),col,coat)
		var length1=1.05+.153*sin(float(j)*3.43)
		bevel(at(0,-length1*.5-.093,0),at(.145,length1,.346),.066,col,coat)
		rod(at(-.023,-.12,.193),at(-.023,-length1,.193),.009,"91734e",coat)
		for n in range(4): oval(at(0,-.26-n*.112,.194),at(.024,.024,.016),"bronze",coat)
	for s in [-1,1]:
		box(at(.918*s,1.143,0),at(.076,2.202,.697),"walnut",false,"",base)
		var panel=pivot(at(.914*s,0,.362),base)
		doors.append(panel)
		var x=-.45*s
		bevel(at(x,1.148,0),at(.9,2.087,.067),.023,"walnut",panel)
		for y in [.608,1.676]:
			bevel(at(x,y,.049),at(.765,.896,.052),.019,"wood",panel)
			box(at(x,y,.083),at(.687,.817,.029),"walnut",false,"",panel)
			for a in [-1,1]:
				box(at(x+.332*a,y,.099),at(.006,.794,.006),"bronze",false,"",panel)
				box(at(x,y+.393*a,.099),at(.664,.006,.006),"bronze",false,"",panel)
			var tile=box(at(x,y,.101),at(.164,.164,.014),"wood",false,"",panel)
			tile.rotation.z=PI*.25
			arch(at(x,y,.115),.053,.053,.008,"bronze",0,TAU,panel)
		for y in [.187,1.192,2.071]: cyl(at(0,y,.028),.017,.099,"bronze",-1,panel)
		bevel(at(-.826*s,1.15,.092),at(.041,.196,.022),.01,"bronze",panel)
		oval(at(-.826*s,1.183,.141),at(.068,.068,.079),"bronze",panel)
		arch(at(-.826*s,1.121,.169),.041,.061,.008,"bronze",0,TAU,panel)
	for j in range(3):
		rod(at(.02*j,.843,-.275),at(.081+.023*j,1.07,-.275),.006,"bb9260",base)
	bevel(at(.036,.308,.03),at(.47,.218,.464),.029,"5b3924",base)
	box(at(.036,.339,.271),at(.086,.071,.01),"bronze",false,"",base)
func swing(id,opened,instant=false):
	if hinges.has(id) and hinges[id].is_valid(): hinges[id].kill()
	var nodes=[ice] if id=="fridge" else doors
	var t=null
	if not instant:
		t=create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		hinges[id]=t
	for i in nodes.size():
		var target=(1.78 if id=="fridge" else (-1.6 if i==0 else 1.6)) if opened else 0.
		if instant: nodes[i].rotation.y=target
		else: t.tween_property(nodes[i],"rotation:y",target,.86 if opened else .61)
func _process(_delta):
	if ice: cold_light.visible=ice.rotation.y>.16 and power_on

func ink(p,text,color,px,turn=false):
	var l=letters(p,text,color,px)
	l.rotation=at(-PI/2,PI if turn else 0.,0)
	l.shaded=false
	l.modulate=Color(color)
	l.line_spacing=11
	l.font=SystemFont.new()
	l.font.font_names=["Georgia","Times New Roman"]
	return l
func papers():
	box(at(-1.72,.851,-2.644),at(.418,.013,.353),"ddcca7")
	solid(at(-1.72,.888,-2.644),at(.462,.139,.399),"note",2)
	ink(at(-1.72,.859,-2.66),"Миний хүү,\n\nЗуухандаа нүүрс нэмээд, үүднийхээ\nхажуугийн цонхыг шалгаарай.\nШөнө дундаас хойш хүн тогшвол\nхаалгаа шууд тайлж болохгүй шүү.\n\nРадио асвал 96.0 дээр тааруулаарай.","29190e",.000457)
	ink(at(-1.615,.86,-2.507),"Эмээ нь","652819",.000565)
	box(at(-1.902,.859,-2.666),at(.001,.001,.285),"a05a40")
	rod(at(-1.971,.851,-2.799),at(-1.995,.851,-2.556),.007,"783020")
func book():
	bevel(at(-5.239,.869,.325),at(.576,.091,.425),.013,"512419")
	solid(at(-5.239,.887,.325),at(.584,.13,.443),"diary",2)
	for side in [-1,1]:
		var pos=at(-5.239+.134*side,.926,.325)
		bevel(pos,at(.266,.033,.393),.009,"d4bd92")
		var copy="I сарын 3\n\nДоржийнхон нүүжээ.\nХөрш айл нь хаалгыг нь\nтүлээнд авсан гэнэ.\nЦэнхэр будгийнх нь\nүнэр одоо ч арилаагүй." if side==1 else "Хүү утасдав.\n\nХуурцгаа нуух хэрэгтэй.\nХүү минь Б талыг нь\nбитгий л сонсоосой.\n\nАрхив   101.0 МГц"
		ink(pos+at(0,.018,0),copy,"29190f",.000523,true)
func calendar():
	letters(at(4.49,1.864,.655),"2007    •    НЭГДҮГЭЭР САР","54281d",.00118,PI)
	letters(at(4.49,1.615,.654),"14","81281c",.0088,PI)
	letters(at(4.49,1.411,.654),"НЯМ ГАРАГ","482f28",.00147,PI)
	letters(at(4.49,1.257,.654),"Хүү ирнэ.\nХуучин нэвтрүүлгүүд   101.0 МГц","301f17",.000927,PI)
	box(at(4.49,1.345,.654),at(.56,.006,.004),"85492d")
func looking_glass():
	reflection=SubViewport.new()
	reflection.size=Vector2i(414,534)
	reflection.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(reflection)
	mirror_cam=Camera3D.new()
	reflection.add_child(mirror_cam)
	mirror_cam.position=at(-6.94,1.573,2.55)
	mirror_cam.rotation.y=-PI/2
	mirror_cam.near=1.17
	mirror_cam.fov=47
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color("a3a9ac")
	m.albedo_texture=reflection.get_texture()
	m.uv1_scale=at(-1.,1.,1.)
	m.uv1_offset=at(1,0,0)
	quad(at(-5.796,1.573,2.55),.747,.968,m,at(0,PI/2,0))
	quad(at(-5.789,1.573,2.55),.749,.97,"glass",at(0,PI/2,0))
func dress():
	instrument_detail()
	# Coal scuttle and the stove's two raised iron bands.
	for y in [.101,.762]:
		bevel(at(2.83,y,.33),at(.97,.049,.832),.017,"handle")
	for z in [.039,.618]:
		for y in [.237,.563]: oval(at(2.321,y,z),at(.024,.033,.033),"bronze")
	cyl(at(2.191,.19,1.018),.151,.376,"stove_iron",.224)
	for i in range(26):
		oval(at(2.191+randf_range(-.123,.123),.38+randf_range(-.012,.046),1.018+randf_range(-.122,.122)),at(.112,.089,.121),"211d1c")
	arch(at(2.191,.32,1.018),.227,.244,.009,"steel",0,PI)
	# Wall shelf. Lidded jars, plates and an enamel teapot.
	for y in [1.44,1.99]:
		box(at(5.754,y,-2.42),at(.34,.055,2.93),"wood")
		for i in [0,1,2,3]:
			jar(self,at(5.753,y+.03,-3.594+i*.345),.111,.22+.057*(i%2),["592a23","4c5440","b09661","936445"][i])
		for z in [-3.64,-1.237]:
			rod(at(5.88,y-.27,z),at(5.624,y-.04,z),.017,"stove_iron")
		for i in range(6): cyl(at(5.731,y+.06+i*.037,-1.42),.122,.037,"pottery",.156)
	for k in range(3): flask(self,at(5.722,2.023,-2.12+k*.217),.391,"bottle")
	for j in range(2):
		cyl(at(5.444,.994,-1.22-.37*j),.105,.077,"pottery",.138)
		cyl(at(5.444,1.035,-1.22-.37*j),.119,.006,"6c4025")
	# Upholstered headboard, folded blanket and bedside bench.
	bevel(at(-5.19,.637,-2.451),at(1.413,1.002,.118),.047,"walnut")
	for j in range(8):
		bevel(at(-5.76+j*.164,.909,-2.384),at(.132,.333,.03),.009,"wood")
	for i in range(3):
		bevel(at(-5.18,.796+.071*i,-.388),at(1.151,.08,.433),.031,["4d3234","7a452c","795938"][i])
	# Bathroom fixtures.
	rod(at(-5.706,.921,2.57),at(-5.706,1.179,2.57),.031,"steel")
	rod(at(-5.706,1.179,2.57),at(-5.512,1.179,2.57),.029,"steel")
	oval(at(-5.441,1.008,2.57),at(.394,.058,.676),"4e6259")
	oval(at(-5.418,1.037,2.57),at(.063,.014,.065),"steel")
	# A telephone cord and a photograph in a carved, gilded mount.
	for i in range(34):
		var a=i*.72
		rod(at(1.368+.011*i,.707+.017*cos(a),-4.204+.037*sin(a)),at(1.379+.011*i,.707+.017*cos(a+.72),-4.204+.037*sin(a+.72)),.009,"231b16")
	for i in range(12):
		var u=i*PI/6
		var p=at(2.498+.225*sin(u),2.217+.225*cos(u),4.059)
		box(p,at(.009,.042,.008),"382622").rotation.z=-u
	box(at(2.417,2.267,4.047),at(.18,.021,.012),"431814").rotation.z=-.51
	oval(at(2.498,2.217,4.041),at(.039,.039,.016),"bronze")
	# The print appears in the frost after the second knock.
	var print_mat=ShaderMaterial.new()
	print_mat.shader=preload("res://shaders/hand.gdshader")
	marks.append(quad(at(1.982,1.567,4.493),.18,.243,print_mat))

func instrument_detail():
	for i in range(41):
		box(at(-1.336+.0105*i,1.173,-2.798),at(.0016,.014 if i%4==0 else .007,.001),"40260c")
	for i in range(6):
		letters(at(-1.336+.084*i,1.192,-2.797),str(88+i*4),"301908",.00036)
	for y in [.961,1.112]:
		box(at(-.781,y+.022,-2.74),at(.004,.028,.004),"ebc483").rotation.z=.44
		for i in range(11):
			var a=PI*(i*.126-.13)
			box(at(-.77+.065*cos(a),y+.065*sin(a),-2.805),at(.003,.008,.003),"b6a481").rotation.z=a-PI/2
	letters(at(-.77,1.194,-2.803),"АЛТАЙ • 204","e3ba79",.00037)
	for x in [-1.38,-.68]:
		for y in [.88,1.201]: rod(at(x,y,-2.81),at(x,y,-2.805),.006,"steel")
	for i in range(10):
		var a=i*.628
		ink(at(1.16+.092*cos(a),.879,-4.068+.092*sin(a)),str((11-i)%10),"ffe5b0",.00053)
	cyl(at(1.16,.872,-4.068),.062,.009,"29221c")
	cyl(at(1.16,.878,-4.068),.05,.005,"cab998")
	ink(at(1.16,.882,-4.068),"32–04–17","342724",.00044)
	for i in range(45):
		var a=i*.71
		var x=1.41+i*.006
		rod(at(x,.894-i*.004+sin(a)*.019,-4.21+.019*cos(a)),at(x+.006,.89-i*.004+sin(a+.71)*.019,-4.21+.019*cos(a+.71)),.006,"211a15")
	for y in [.93,1.07]:
		box(at(2.715,y+.019,-3.906),at(.004,.033,.005),"27180e")
	for y in [.789,1.3]: bevel(at(2.38,y,-3.923),at(.568,.029,.026),.009,"302826")
	for x in [2.095,2.66]: bevel(at(x,1.044,-3.923),at(.029,.526,.026),.009,"302826")
	letters(at(2.38,.756,-3.931),"Г О Р И З О Н Т","c6b28e",.00048)
	for i in range(8): box(at(2.72,1.161+i*.019,-3.93),at(.073,.006,.01),"100f10")
	for x in [-4.73,-4.59]:
		rod(at(x,.951,.156),at(x,.951,.151),.022,"steel")
		for i in range(3):
			box(at(x,.951,.15),at(.005,.036,.004),"322923").rotation.z=i*PI/3
	for x in [-4.876,-4.444]:
		for i in range(12): box(at(x,.86+i*.014,.199),at(.079,.007,.007),"171613")
	letters(at(-4.66,1.01,.174),"A      •      60     MIN","3c2216",.00056,PI)
	box(at(-4.66,.899,.174),at(.285,.012,.003),"913625")
	box(at(-4.8,1.094,.34),at(.042,.005,.08),"963123")
	for i in range(3):
		var x=5.05+i*.079
		cyl(at(x,1.076,1.27),.033,.023,"bronze")
		cyl(at(x,1.092,1.27),.013,.012,"steel")
		cyl(at(x,.983,1.27),.033,.012,"1c1815")
	letters(at(5.14,.912,1.36),"1.5 V    •    R20","f0deac",.00094)

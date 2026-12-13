extends Node3D
# Shared metric primitives. Collision lives only on gameplay solids.
var materials={}
var meshes={}
var points={}
var bodies={}
var atlas=preload("res://assets/atlas.png")
var skin=preload("res://shaders/surface.gdshader")
func mat(key):
	if key is Material: return key
	if materials.has(key): return materials[key]
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(key.trim_prefix("+"))
	if key.begins_with("+"):
		m.emission_enabled=true
		m.emission=m.albedo_color
		m.emission_energy_multiplier=2.4
	materials[key]=m
	return m
func texture(id,kind,dye="ffffff",repeat=Vector2.ONE):
	var m=ShaderMaterial.new()
	m.shader=skin
	m.set_shader_parameter("sheet",atlas)
	m.set_shader_parameter("kind",kind)
	m.set_shader_parameter("dye",Color(dye))
	m.set_shader_parameter("repeats",repeat)
	materials[id]=m
	return m
func mesh_at(parent,shape,p,m):
	var a=MeshInstance3D.new()
	a.mesh=shape
	a.material_override=mat(m)
	parent.add_child(a)
	a.position=p
	return a
func solid(p,size,id="",layer=1):
	var b=StaticBody3D.new()
	add_child(b)
	b.position=p
	b.collision_layer=layer
	var c=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=size
	b.add_child(c)
	if id!="":
		points[id]=p
		bodies[id]=b
		b.set_meta("use",id)
	return b
func box(p,size,m,hit=false,id="",parent=self):
	if not meshes.has(size):
		var shape=BoxMesh.new()
		shape.size=size
		meshes[size]=shape
	var a=mesh_at(parent,meshes[size],p,m)
	if hit: solid(p,size,id)
	return a
func cyl(p,r,h,m,top=-1.0,parent=self):
	var shape=CylinderMesh.new()
	shape.radial_segments=16
	shape.rings=1
	shape.top_radius=r if top<0 else top
	shape.bottom_radius=r
	shape.height=h
	return mesh_at(parent,shape,p,m)
func oval(p,size,m,parent=self):
	var shape=SphereMesh.new()
	shape.radial_segments=16
	shape.rings=9
	var a=mesh_at(parent,shape,p,m)
	a.scale=size
	return a
func rod(a,b,r,m,parent=self):
	var o=cyl((a+b)*.5,r,a.distance_to(b),m,-1,parent)
	o.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return o
func light(p,hue,strength,r,shadow=false):
	var l=OmniLight3D.new()
	l.light_color=Color(hue)
	l.light_energy=strength
	l.omni_range=r
	l.omni_attenuation=1.48
	l.shadow_enabled=shadow
	add_child(l)
	l.position=p
	return l
func letters(p,s,col="e9d4ae",px=.001,angle=0.0):
	var l=Label3D.new()
	l.text=s
	l.font_size=40
	l.outline_size=0
	l.pixel_size=px
	l.modulate=Color(col)
	l.rotation.y=angle
	l.double_sided=false
	add_child(l)
	l.position=p
	return l
func quad(p,w,h,m,rotation3=Vector3.ZERO):
	var q=QuadMesh.new()
	q.size=Vector2(w,h)
	var a=mesh_at(self,q,p,m)
	a.rotation=rotation3
	return a
func at(x,y,z):
	return Vector3(x,y,z)

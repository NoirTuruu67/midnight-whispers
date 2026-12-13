extends CharacterBody3D
var cam=Camera3D.new()
var torch=SpotLight3D.new()
var ray=RayCast3D.new()
var distance=0.
var phase=0.
var bindings={}
var body=CapsuleShape3D.new()
var collider=CollisionShape3D.new()
signal footfall(pos,material)
func _ready():
	body.radius=.273
	body.height=1.76
	collider.shape=body
	collider.position.y=.89
	add_child(collider)
	add_child(cam)
	cam.position.y=1.59
	cam.near=.032
	cam.fov=73
	cam.add_child(torch)
	torch.position=Vector3(.12,-.13,-.07)
	torch.spot_angle=31
	torch.spot_angle_attenuation=1.63
	torch.light_color=Color("ffe5b8")
	torch.light_energy=5.3
	torch.spot_range=8.
	torch.shadow_enabled=true
	torch.visible=false
	cam.add_child(ray)
	ray.target_position=Vector3(0,0,-2.65)
	ray.add_exception(self)
	ray.collision_mask=3
func aim(delta,sensitivity):
	rotate_y(-delta.x*.0021*sensitivity)
	cam.rotation.x=clamp(cam.rotation.x-delta.y*.0021*sensitivity,-1.39,1.39)
func subject():
	ray.force_raycast_update()
	if ray.is_colliding(): return ray.get_collider().get_meta("use","")
	return ""
func held(key):
	return Input.is_physical_key_pressed(int(bindings[key]))
func walk(d,opt):
	var u=Vector2(float(held("right"))-float(held("left")),float(held("back"))-float(held("forward"))).normalized()
	var crouch=held("crouch")
	var speed=1.32 if crouch or held("listen") else (4.05 if held("run") else 2.47)
	var wanted=basis*Vector3(u.x,0,u.y)*speed
	velocity=velocity.move_toward(wanted,d*13.)
	velocity.y=-1.3
	move_and_slide()
	var advance=Vector2(velocity.x,velocity.z).length()*d
	phase+=advance*4.28
	distance+=advance
	if distance>.736:
		distance=0.
		var ground=room()
		if abs(position.x)<2.2 and abs(position.z-.3)<2.97: ground="rug"
		footfall.emit(position+Vector3.UP*.17,ground)
	body.height=move_toward(body.height,1.14 if crouch else 1.76,d*3)
	collider.position.y=body.height/2+.01
	cam.position.y=body.height-.17+(.013*sin(phase) if opt.motion else 0.)
	cam.fov=move_toward(cam.fov,57 if held("listen") else 73,70*d)
func room():
	if position.z>4.5 or abs(position.x)>6 or position.z< -5: return "yard"
	if position.x< -3.53: return "bed" if position.z<.8 else "bath"
	if position.x>3.53: return "kitchen" if position.z<.8 else "store"
	return "hall" if position.z>2.1 else "living"

shader_type spatial;
render_mode cull_disabled;
uniform float frost=.6;
void fragment(){
 vec2 p=abs(UV-.5)*2.;
 float n=fract(sin(dot(floor(UV*170.),vec2(47.21,91.51)))*4534.42);
 float rim=smoothstep(.49,1.,max(p.x,p.y)+.19*n);
 ALBEDO=vec3(.20,.33,.47);
 EMISSION=vec3(.04,.078,.14)*(.22+rim);
 ALPHA=.12+rim*n*frost;
 ROUGHNESS=.22;
}

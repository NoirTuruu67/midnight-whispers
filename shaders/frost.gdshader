shader_type spatial;
render_mode cull_disabled;
uniform float frost=.6;
float hash(vec2 p) { return fract(sin(dot(p,vec2(57.312,19.779)))*4375.234); }
float cloud(vec2 p) {
 vec2 a=floor(p); vec2 b=smoothstep(vec2(0.),vec2(1.),fract(p));
 return mix(mix(hash(a),hash(a+vec2(1.,0.)),b.x),mix(hash(a+vec2(0.,1.)),hash(a+vec2(1.,1.)),b.x),b.y);
}
void fragment(){
 vec2 p=abs(UV-.5)*2.;
 float grain=hash(floor(UV*2600.));
 float n=cloud(UV*14.)*.56+cloud(UV*64.)*.25+cloud(UV*167.)*.19;
 float rim=smoothstep(.72,1.11,max(p.x,p.y)+.21*(n-.3));
 float snow=frost*rim*(.21+.76*grain+.33*n);
 ALBEDO=vec3(.39,.48,.63);
 EMISSION=vec3(.075,.103,.164)*(.12+rim);
 ALPHA=.035+.024*n+snow;
 ROUGHNESS=.33;
 SPECULAR=.19;
}

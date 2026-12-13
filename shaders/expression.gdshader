shader_type spatial;
render_mode cull_disabled;
uniform sampler2D skin : source_color,filter_linear_mipmap;
uniform vec4 expression; // brow, smile, eye openness, cheek
uniform float blink;
uniform vec2 gaze;
uniform float jaw;
float lens(vec2 p,vec2 center,vec2 size){
 vec2 d=(p-center)/size;
 return exp(-dot(d,d));
}
void fragment(){
 vec2 p=UV;
 vec2 q=p;
 float eyes=0.;
 for(int i=0;i<2;i++){
  float s=i==0?-1.:1.;
  vec2 o=vec2(.513+s*.191,.276);
  float e=lens(p,o,vec2(.071,.032));
  q-=gaze*smoothstep(.07,.55,e)*(1.-blink);
  q.y+=(p.y-o.y)*(blink*3.6-expression.z*.36)*lens(p,o,vec2(.112,.046));
  q.y+=expression.x*(.048+s*(p.x-o.x)*.24)*lens(p,o-vec2(0.,.10),vec2(.16,.082));
  q.y+=expression.y*.049*lens(p,vec2(.516+s*.138,.737),vec2(.102,.085));
  q.y+=expression.w*.023*lens(p,vec2(.516+s*.24,.51),vec2(.18,.18));
  eyes=max(eyes,lens(p,o,vec2(.104,.032)));
 }
 float w=lens(p,vec2(.514,.733),vec2(.138,.101));
 q.y-=jaw*w*smoothstep(.721,.757,p.y)*.068;
 vec3 c=texture(skin,.004+.492*clamp(q,vec2(0.),vec2(1.))).rgb;
 c=mix(c,texture(skin,vec2(q.x,.222)*.492+.004).rgb,clamp(blink*eyes*1.8,0.,1.));
 float gap=abs(p.y-.732-jaw*.019+.012*expression.y*pow(abs(p.x-.51)*7.,2.));
 float mouth=1.-smoothstep(.0,.004,gap-.031*jaw*max(0.,1.-pow(abs(p.x-.515)*7.4,2.)));
 ALBEDO=mix(c,vec3(.023,.006,.005),mouth*step(.04,jaw)*w*1.15);
 ROUGHNESS=.83;
}

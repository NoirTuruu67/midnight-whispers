shader_type spatial;
uniform sampler2D sheet : source_color, filter_linear_mipmap, repeat_disable;
uniform int kind=0;
uniform vec3 dye : source_color=vec3(1.);
uniform vec2 repeats=vec2(1.);
uniform float snap=0.0;
uniform float changed=0.0;
uniform float active=1.0;
varying vec3 wp;
float hash(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec4 p=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
 if(p.w>.1) p.xy=mix(p.xy,round(p.xy/p.w*480.)*p.w/480.,snap);
 POSITION=p;
}
void fragment(){
 vec2 uv=UV*repeats;
 vec2 t=fract(uv+.0003*snap*sin(uv.yx*17.));
 vec2 f=t*.492+.004;
 vec3 c=dye;
 float grain=hash(floor(uv*215.));
 if(kind==1){c*=texture(sheet,f+vec2(.5,.5)).rgb;}
 if(kind==2){c*=texture(sheet,f+vec2(0.,.5)).rgb;}
 if(kind==3){
  c*=texture(sheet,f+vec2(.5,0.)).rgb;
  vec2 v=(t-vec2(.80,.284))*vec2(11.,8.);
  float face=1.-smoothstep(.84,1.,length(v));
  float coat=1.-smoothstep(.13,.18,abs(t.x-.8)+max(.397-t.y,0.)*.9+max(t.y-.84,0.)*3.);
  vec3 ghost=texture(sheet,clamp(v*.47+.5,0.,1.)*.49).rgb;
  vec3 head=vec3(.83,.59,.37)*dot(ghost,vec3(.28,.62,.1));
  c=mix(c,vec3(.039,.022,.018),coat*changed*.84);
  c=mix(c,head,changed*face*.85);
 }
 if(kind==4){
  float a=uv.y*59.+sin(uv.x*3.+wp.z*2.)*1.6+sin(uv.x*7.+uv.y*16.);
  c*=.71+.16*sin(a)+.16*hash(floor(vec2(uv.x*4.,a*2.)))+.15*sin(a*.34);
 }
 if(kind==5){
  float tv=hash(floor(UV*vec2(170,120))+floor(TIME*16.));
  EMISSION=vec3(.36,.48,.84)*tv*active*(.65+.25*sin(UV.y*425.)) ;
 }
 ALBEDO=c*(.91+.16*grain);
 ROUGHNESS=.87;
}

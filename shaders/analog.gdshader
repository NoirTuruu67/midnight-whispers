shader_type canvas_item;
uniform sampler2D picture : hint_screen_texture, filter_linear;
uniform float stress=0.0;
uniform float amount=0.5;
uniform float light=1.0;
uniform float menu=0.0;
uniform float eye=0.0;
uniform float talk=0.0;
uniform float bars=0.0;
uniform float flash=0.0;
float hash(vec2 p){return fract(sin(dot(p,vec2(41.31,289.17)))*43758.5453);}
void fragment(){
 vec2 p=SCREEN_UV, q=p-.5;
 float r=dot(q,q);
 float band=exp(-abs(fract(p.y+.27*TIME)-.5)*90.);
 float tear=amount*stress*band;
 vec2 center=mix(vec2(.5),vec2(.262,.5),talk);
 vec2 local=(p-center)*vec2(1.77778,1.);
 float radius=length(local);
 float edge=mix(.452,.403,talk);
 if(eye>.0){
  vec2 view=(p-center)*(.75+radius*radius*2.9);
  p=mix(p,vec2(.5)+view,eye);
 }
 p+=q*r*amount*.018;
 p.x+=tear*.017*sin(p.y*320.+TIME*7.);
 vec2 shift=vec2((.0006+.003*stress)*amount,0);
 vec3 c=texture(picture,p).rgb;
 c.r=texture(picture,p+shift).r;
 c.b=texture(picture,p-shift).b;
 float g=hash(floor(FRAGCOORD.xy/1.3)+floor(TIME*17.));
 float d=mod(floor(FRAGCOORD.x)+mod(floor(FRAGCOORD.y),2.)*2.,4.);
 c=mix(c,vec3(dot(c,vec3(.28,.58,.14))),.12);
 c*=light*max(.24,1.13-r*1.76)*(1.-menu*.83*(1.-smoothstep(.1,.65,p.x)));
 c+=amount*((g-.5)*.067+.008*sin(FRAGCOORD.y*3.14159)+tear*.068);
 c=mix(c,floor(c*78.+d*.25)/78.,amount*.58);
 if(eye>.0){
  float rim=radius-edge;
  float metal=smoothstep(.002,.006,rim)-smoothstep(.011,.014,rim);
  float shine=.33+.66*abs(sin(atan(local.y,local.x)*1.5-.5));
  c*=1.-.74*smoothstep(edge-.095,edge,radius);
  c=mix(c,vec3(.012,.009,.008),smoothstep(-.008,.001,rim));
  c+=vec3(.29,.195,.095)*metal*shine*(.7+.3*g);
  c+=vec3(.27,.20,.154)*shine*(1.-smoothstep(.0004,.002,abs(rim-.018)));
  c+=vec3(.055,.09,.12)*exp(-length(local-vec2(-.145,-.23))*14.)*step(radius,edge);
 }
 c*=smoothstep(bars-.002,bars+.002,min(SCREEN_UV.y,1.-SCREEN_UV.y));
 COLOR=vec4(max(vec3(.009),c*(1.-flash)),1.);
}

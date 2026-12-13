shader_type canvas_item;
uniform vec4 ink:source_color=vec4(.043,.033,.029,.93);
uniform float paper=0.;
uniform float fade=0.;
uniform float seed=1.;
float hash(vec2 p){return fract(sin(dot(p,vec2(72.42,19.23)))*33856.227);}
void fragment(){
 vec2 uv=UV;
 float g=hash(floor(FRAGCOORD.xy)+seed);
 float grain=hash(floor(FRAGCOORD.xy*.31));
 float crease=exp(-uv.x*65.)+.55*exp(-(1.-uv.x)*57.);
 float mask=1.-smoothstep(.63,1.,uv.x)*fade;
 float fiber=.02*grain+.032*g;
 vec3 base=ink.rgb+vec3(fiber-.023);
 base*=1.-paper*(.24*crease+.06*uv.y+.024*sin(uv.x*237.));
 COLOR=vec4(base,ink.a*mask);
}

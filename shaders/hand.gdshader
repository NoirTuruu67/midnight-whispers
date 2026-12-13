shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never;
float grain(vec2 p){return fract(sin(dot(floor(p),vec2(66.387,82.17)))*43758.5);}
float smudge(vec2 p,vec2 origin,vec2 size,float angle){
 vec2 q=p-origin;
 float a=cos(angle), b=sin(angle);
 q=mat2(vec2(a,b),vec2(-b,a))*q/size;
 float d=length(q);
 return (1.-smoothstep(.66,1.,d))*(.79+.17*cos(d*33.+q.y*6.));
}
void fragment(){
 vec2 p=UV;
 float dust=grain(p*315.);
 p+=vec2(dust-.5,grain(p*104.)-.5)*.019;
 float m=smudge(p,vec2(.38,.59),vec2(.15,.215),-.46);
 m+=smudge(p,vec2(.64,.64),vec2(.112,.25),.21);
 m+=smudge(p,vec2(.52,.485),vec2(.237,.089),.06);
 m+=smudge(p,vec2(.207,.493),vec2(.072,.176),-.52);
 m+=smudge(p,vec2(.365,.258),vec2(.059,.181),-.16);
 m+=smudge(p,vec2(.493,.218),vec2(.058,.19),-.04);
 m+=smudge(p,vec2(.621,.253),vec2(.055,.17),.09);
 m+=smudge(p,vec2(.747,.315),vec2(.05,.144),.27);
 float gap=smoothstep(.01,.03,abs(fract(p.y*7.5+p.x*.44)-.45));
 ALBEDO=vec3(.37,.48,.54);
 ALPHA=min(m,1.)*(.14+.49*dust+.14*grain(p*69.))*mix(gap,1.,smoothstep(.38,.47,p.y));
}

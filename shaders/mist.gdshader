shader_type fog;
uniform float strength=.15;
void fog(){
 vec3 w=WORLD_POSITION;
 vec3 p=w*.89+vec3(TIME*.096,0.,TIME*.042);
 float n=.67+.16*sin(p.x+cos(p.z*1.4))+.11*sin(p.z*2.4+p.y+sin(p.x*1.9));
 float k=smoothstep(0.,1.3,-SDF)*strength*n*(.54+exp(-abs(w.y-.64)*.74));
 DENSITY=k;
 ALBEDO=vec3(.71,.76,.83);
 EMISSION=vec3(.096,.128,.146)*k*3.5;
}

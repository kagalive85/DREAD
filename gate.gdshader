shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform vec3 tint : source_color = vec3(1.,.055,.01);
void fragment(){
 vec2 p=(UV-.5)*2.;
 float r=length(p),a=atan(p.y,p.x);
 float m=0.;
 for(float k=1.;k<6.;k++){
  float w=sin(a*3.+TIME*1.5+k*2.+r*11.)*.042+sin(a*11.-k+TIME)*.015;
  m+=.003/max(.002,abs(r-.67+w+.12*sin(k+TIME)));
 }
 m+=pow(1.-min(r,1.),3.)*(1.+sin(a*13.+8.*r-TIME*2.)*.36);
 ALBEDO=tint*m*3.;
 ALPHA=1.-smoothstep(.81,1.,r);
}

shader_type canvas_item;
uniform sampler2D image : hint_screen_texture, filter_linear, repeat_disable;
uniform float hurt;
uniform float veil;
uniform float rush;
uniform float fx = 1.;
uniform float low;
uniform float pulse;
uniform vec2 motion;
float hash(vec2 co) {
 return fract(52.982*fract(dot(co,vec2(.06711056,.00583715))));
}
void fragment(){
 vec2 p=SCREEN_UV-.5;
 float r=dot(p,p);
 vec2 u=SCREEN_UV-p*(.034*r*fx+.012*veil*sin(4.*TIME+14.*r)+rush*.018);
 vec2 fr=p*r*(.005*fx+.024*hurt+.008*veil);
 vec3 c=vec3(texture(image,u+fr).r,texture(image,u).g,texture(image,u-fr).b);
 vec2 blur=motion*fx+p*rush*.035;
 c=c*.60+.1*(texture(image,u+blur).rgb+texture(image,u-blur).rgb+texture(image,u+.5*blur).rgb+texture(image,u-.5*blur).rgb);
 float lum=dot(c,vec3(.21,.72,.07));
 c=mix(c,vec3(.24,.72,.94)*lum+vec3(.43,.04,.23)*lum*lum,veil*.70);
 c*=1.-r*(.78+.42*fx);
 c+=vec3(.76,.021,.004)*(r*(hurt*2.+low*(.45+.21*sin(TIME*7.)))+.054*hurt);
 c+=fx*(hash(FRAGCOORD.xy+fract(TIME)*532.4)-.5)*.031;
 c+=vec3(.72,.86,1.)*pulse*.25;
 COLOR=vec4(c,1.);
}

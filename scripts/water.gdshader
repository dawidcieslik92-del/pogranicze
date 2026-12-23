shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
void fragment() {
	vec2 uv = UV * vec2(5.0, 25.0);
	float a=sin(uv.y*4.0+uv.x*2.0-TIME*.9);
	float b=sin(uv.x*5.0+uv.y+TIME*.5);
	float wave=a*b;
	float rip = smoothstep(.60,1.0,wave);
	ALBEDO = mix(vec3(.045,.075,.078),vec3(.11,.155,.145),rip*.48);
	ROUGHNESS = .58;
	SPECULAR = .26;
	NORMAL_MAP=vec3(.5+.027*a,.5+.026*b,1.0);
	NORMAL_MAP_DEPTH=.22;
}

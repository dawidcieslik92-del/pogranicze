shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grass : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D dirt : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D stone : source_color, filter_linear_mipmap, repeat_enable;
varying vec2 world_xz;
void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	vec2 away=max(abs(world_xz)-vec2(33.0),vec2(0.0));
	float rise=smoothstep(0.0,55.0,length(away));
	VERTEX.y += rise*(5.0+1.5*sin(world_xz.x*0.09)*cos(world_xz.y*0.06));
}
void fragment() {
	vec2 p = world_xz;
	float n = sin(p.x*1.1 + sin(p.y*0.52))*sin(p.y*1.3)*0.45;
	float horizontal = abs(p.y + 2.3*sin(p.x*0.10));
	float vertical = abs(p.x + sin(p.y*0.13)*2.5);
	float road = 1.0-smoothstep(2.2, 4.0, min(horizontal, vertical)+n);
	float square = 1.0-smoothstep(0.78,1.08,length(p/vec2(9.0,7.0))+n*0.035);
	vec3 g=texture(grass,p/5.0).rgb*vec3(0.74,0.78,0.67);
	vec3 d=texture(dirt,p/4.0).rgb*0.58;
	vec3 s=texture(stone,p/3.5).rgb*0.74;
	float fade=smoothstep(26.0, 40.0,max(abs(p.x),abs(p.y)));
	ALBEDO=mix(mix(mix(g,d,road),s,square*0.92), mix(g,d,0.25),fade);
	ROUGHNESS=0.93;
}

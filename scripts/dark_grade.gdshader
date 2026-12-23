shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float strength : hint_range(0.0,1.0) = 1.0;
void fragment() {
	vec3 original = texture(screen_texture, SCREEN_UV).rgb;
	float luminosity = dot(original,vec3(0.2126,0.7152,0.0722));
	vec3 muted = mix(vec3(luminosity),original,0.66);
	// Cool shadows, neutral highlights. Preserve combat telegraphs.
	float dark = 1.0-smoothstep(0.1,0.7,luminosity);
	muted *= mix(vec3(0.95,0.98,1.01),vec3(0.89,0.96,1.06),dark);
	muted = clamp((muted-0.42)*1.055+0.42,0.0,1.0);
	vec2 edge = (SCREEN_UV-vec2(0.5))*vec2(1.0,0.78);
	muted *= 1.0-0.16*smoothstep(0.22,0.67,length(edge));
	COLOR=vec4(mix(original,muted,strength),1.0);
}

shader_type spatial;
// Inverted-hull ink line for heroes (next_pass of hero_toon): constant width in screen pixels, coloured as a dark,
// warm version of the painted texture beneath it rather than flat black, so it reads as a brush line.
render_mode unshaded, cull_front, shadows_disabled, depth_draw_opaque;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform bool has_albedo = true;
uniform vec4 base_color : source_color = vec4(1.0);
uniform float width_px = 1.4;
uniform float max_width = 0.012;                 // metres: thin parts (fingers, blade) never swell
uniform vec3 ink : source_color = vec3(0.16, 0.11, 0.14);
uniform float ink_mix = 0.72;
void vertex() {
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec3 nv = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec2 nd = (PROJECTION_MATRIX * vec4(nv, 0.0)).xy;
	float len = length(nd);
	if (len > 1e-5) {
		vec2 off = nd / len * width_px * 2.0 / VIEWPORT_SIZE * clip.w;
		// cap the push in world units (the hero is ~1.8 m; far zoom keeps the line thin)
		float px_world = width_px * 2.0 / VIEWPORT_SIZE.y * clip.w / PROJECTION_MATRIX[1][1];
		off *= min(1.0, max_width / max(px_world, 1e-5));
		clip.xy += off;
	}
	POSITION = clip;
}
void fragment() {
	vec3 c = base_color.rgb;
	if (has_albedo) c *= texture(albedo_tex, UV).rgb;
	ALBEDO = mix(c * 0.35, ink, ink_mix);
}

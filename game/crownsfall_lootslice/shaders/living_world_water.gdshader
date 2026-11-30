shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;

uniform bool falls = false;
uniform float phase = 0.0;
uniform float intensity : hint_range(0.0, 1.0) = 0.17;

void fragment() {
	vec2 p = UV;
	vec2 border = min(p, vec2(1.0) - p);
	float feather = smoothstep(0.02, 0.22, min(border.x, border.y));
	float highlight;
	if (falls) {
		float stream = pow(0.5 + 0.5 * sin(p.x * 81.0 + p.y * 3.0), 3.0);
		float motion = 0.5 + 0.5 * sin(p.y * 28.0 - phase * 5.8 + sin(p.x * 34.0) * 1.3);
		highlight = stream * smoothstep(0.35, 0.98, motion);
	} else {
		float ripple = length((p - 0.5) * vec2(1.0, 0.86));
		highlight = pow(0.5 + 0.5 * sin(ripple * 46.0 - phase * 3.1), 8.0);
	}
	ALBEDO = mix(vec3(0.25, 0.64, 0.70), vec3(0.83, 0.97, 1.0), highlight);
	ALPHA = intensity * feather * highlight;
}

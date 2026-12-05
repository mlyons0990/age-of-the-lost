shader_type spatial;
// Painterly anime hero shading (step 1 of the 12-05 roadmap): the painted texture stays the source of colour; light
// is quantised into a lit band and a cool, soft-edged shade band (no muddy gradients), with a small sharp highlight on
// metal and a thin warm rim on the lit edge. Also carries the armour-tier recolour (was hero_armor.gdshader) and the
// item tint / glow, so gear styling and toon shading are one material.
render_mode diffuse_lambert, specular_disabled, cull_disabled;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform bool has_albedo = true;
uniform vec4 base_color : source_color = vec4(1.0);
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap;     // glTF ORM: G roughness, B metallic
uniform bool has_orm = false;
uniform float metallic_v = 0.0;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap;
uniform bool has_normal = false;
uniform float normal_depth = 0.6;
// toon
uniform float band = 0.08;                       // where lit turns to shade (N.L)
uniform float band_soft = 0.10;                  // painted edge width
uniform vec3 shade_tint : source_color = vec3(0.70, 0.68, 0.86);   // cool lavender shade, never black
uniform float shade_floor = 0.55;                // shade band brightness relative to lit
uniform float rim_strength = 0.22;
uniform vec3 rim_color : source_color = vec3(1.0, 0.93, 0.80);
uniform float spec_strength = 0.55;
uniform float saturation = 1.06;
uniform float lit_gain = 0.86;                  // keeps painted whites off the clip point
// gear
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 glow : source_color = vec4(0.0);    // a = strength
uniform vec4 cloth : source_color = vec4(0.0);
uniform vec4 metal : source_color = vec4(0.0);
varying float metal_mask;

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-10)), d / (q.x + 1e-10), q.x);
}
vec3 hsv2rgb(vec3 c) {
	vec3 p = abs(fract(c.xxx + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0);
	return c.z * clamp(p - 1.0, 0.0, 1.0);
}

void fragment() {
	vec3 c = base_color.rgb;
	if (has_albedo) c *= texture(albedo_tex, UV).rgb;
	vec3 hsv = rgb2hsv(c);
	if (cloth.a > 0.0) {
		float m = smoothstep(0.50, 0.56, hsv.x) * (1.0 - smoothstep(0.70, 0.76, hsv.x)) * smoothstep(0.22, 0.38, hsv.y);
		vec3 ch = rgb2hsv(cloth.rgb);
		c = mix(c, hsv2rgb(vec3(ch.x, mix(hsv.y, ch.y, 0.7), hsv.z * mix(1.0, ch.z * 1.6, 0.6))), m * cloth.a);
	}
	float steel = (1.0 - smoothstep(0.12, 0.26, hsv.y)) * smoothstep(0.35, 0.6, hsv.z);
	if (metal.a > 0.0) c = mix(c, c * metal.rgb * 1.15, steel * metal.a * 0.85);
	c *= tint.rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = max(mix(vec3(l), c, saturation), vec3(0.0));
	float met = metallic_v;
	if (has_orm) met *= texture(orm_tex, UV).b;
	// painted bodies have no metal map: treat bright, unsaturated trim as metal for the highlight only
	metal_mask = has_orm ? met : steel * 0.6;
	ALBEDO = c;
	if (has_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
		NORMAL_MAP_DEPTH = normal_depth;
	}
	ROUGHNESS = 1.0;
	if (glow.a > 0.0) EMISSION = glow.rgb * (0.04 + glow.a * 0.16) + glow.rgb * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0) * glow.a * 0.5;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float lit = smoothstep(band - band_soft, band + band_soft, ndl) * smoothstep(0.15, 0.55, ATTENUATION);
	vec3 shade = shade_tint * shade_floor;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit_gain * mix(shade, vec3(1.0), lit);
	// anime highlight: one crisp lobe on metal
	vec3 h = normalize(LIGHT + VIEW);
	float s = smoothstep(0.90, 0.93, dot(NORMAL, h)) * lit * metal_mask * spec_strength;
	// thin rim on the lit side of the silhouette
	float rim = smoothstep(0.62, 0.70, 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0)) * smoothstep(-0.1, 0.3, ndl) * rim_strength;
	SPECULAR_LIGHT += LIGHT_COLOR / PI * (rim_color * rim + vec3(s));
}

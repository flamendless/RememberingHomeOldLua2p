extern Image tex_vignette;

extern number time;
extern number opacity;
extern number palette;
extern number fade_top;
extern number intensity;
extern number noise_intensity;
extern number min_shade;
extern number tint;
extern number shade_strength;
extern number highlight;
extern number shadow;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(a, b, u.x)
		+ (c - a) * u.y * (1.0 - u.x)
		+ (d - b) * u.x * u.y;
}

vec2 rotate(vec2 uv, float angle) {
	float s = sin(angle);
	float c = cos(angle);
	return mat2(c, -s, s, c) * uv;
}

vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {
	float pulse = sin(time * 0.55) * 0.5 + 0.5;
	vec2 flow = vec2(time * 0.14 + pulse * 0.02, time * 0.03);
	vec2 brush_uv = vec2(uv.x * 5.5 + flow.x, uv.y * 1.8 + flow.y);

	vec2 warp = vec2(
		noise(brush_uv * vec2(3.0, 1.2)) - 0.5,
		noise(brush_uv * vec2(3.0, 1.2) + vec2(2.3, 1.7)) - 0.5
	);
	vec2 wuv = brush_uv + warp * 0.18;

	float streak1 = noise(wuv * vec2(22.0, 4.0) + vec2(time * 0.2, 0.0));
	float streak2 = noise(wuv * vec2(14.0, 3.0) - vec2(time * 0.12, sin(time * 0.25) * 0.08));
	float body = smoothstep(0.08, 0.55, streak1 * 0.65 + streak2 * 0.45);

	float topNoise = noise(vec2(uv.x * 9.0 + time * 0.08, uv.y * 4.0));
	float topEdge = smoothstep(0.0, fade_top + topNoise * 0.12, uv.y);
	float cover = mix(topEdge, 1.0, smoothstep(0.35, 0.92, uv.y));

	float splat = 0.0;
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float angle = fi * 1.4 + sin(time * 0.35 + fi) * 0.12;
		vec2 corner = uv - vec2(0.5, 0.5);
		vec2 corner_uv = corner;
		corner_uv += vec2(
			sin(time * 0.07 + fi) * 0.015,
			cos(time * 0.05 + fi) * 0.015
		);
		corner_uv = rotate(corner_uv, angle);
		corner_uv *= 1.35 + fi * 0.08;
		corner_uv += vec2(0.5, 0.5);

		vec2 noise_uv = corner_uv * 5.5 + vec2(time * 0.025, -time * 0.018) + fi * 11.7;
		vec2 distortion = vec2(noise(noise_uv), noise(noise_uv + 19.3)) - 0.5;
		float anim = clamp(sin(time * 0.45) * 0.5 + 0.5, 0.25, 0.45);
		distortion *= noise_intensity * anim;
		vec2 distorted_uv = corner_uv + distortion;

		vec4 organic = Texel(tex_vignette, distorted_uv);
		float corner_w = max(
			smoothstep(0.55, 0.05, length(corner * vec2(1.15, 1.0))),
			smoothstep(0.55, 0.05, length((uv - vec2(0.5, 1.0)) * vec2(1.15, 0.85)))
		);
		float layer = (1.0 - organic.a * 0.8) * corner_w * (0.14 - fi * 0.03);
		splat += layer;
	}

	float shade = clamp((body * cover + splat * intensity) * shade_strength, min_shade, 1.0);

	vec3 lightCol;
	vec3 darkCol;
	if (palette >= 0.5) {
		lightCol = vec3(0.10, 0.10, 0.10);
		darkCol = vec3(0.0, 0.0, 0.0);
	} else {
		lightCol = vec3(0.42, 0.10, 0.10);
		darkCol = vec3(0.12, 0.02, 0.02);
	}
	lightCol *= highlight;
	darkCol *= shadow;
	vec3 col = mix(lightCol, darkCol, shade) * tint;

	float alpha = shade * opacity * color.a;
	return vec4(col * color.rgb, alpha);
}

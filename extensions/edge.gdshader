shader_type canvas_item;

void fragment() {
	vec2 step_x = vec2(TEXTURE_PIXEL_SIZE.x, 0.0);
	vec2 step_y = vec2(0.0, TEXTURE_PIXEL_SIZE.y);
	float inside = min(texture(TEXTURE, UV - step_y).a,
		min(texture(TEXTURE, UV - step_x).a, texture(TEXTURE, UV + step_x).a));
	COLOR.rgb *= mix(0.90, 1.0, inside);
}

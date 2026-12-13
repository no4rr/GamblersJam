shader_type canvas_item;

uniform vec4 back_color : source_color = vec4(0.085, 0.085, 0.11, 1.0);
uniform vec4 line_color : source_color = vec4(0.2, 0.2, 0.2, 1.0);
uniform float line_brightness = 0.2;

void fragment() {
	float line = clamp(texture(TEXTURE, UV).r / line_brightness, 0.0, 1.0);
	COLOR.rgb = mix(back_color.rgb, line_color.rgb, line);
}

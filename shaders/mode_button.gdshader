shader_type canvas_item;

// The highlight and lower edge follow the vertical stops in the Play design.
uniform vec2 button_size = vec2(300.0, 88.0);
uniform vec4 highlight : source_color;
uniform vec4 face : source_color;
uniform vec4 edge : source_color;

void fragment() {
	float radius = 30.0;
	vec2 corner = abs(UV - 0.5) * button_size - (button_size * 0.5 - radius);
	float distance_to_edge = length(max(corner, vec2(0.0))) - radius;
	float coverage = clamp(0.5 - distance_to_edge / max(fwidth(distance_to_edge), 0.001), 0.0, 1.0);
	vec4 paint = mix(highlight, face, clamp(UV.y / 0.18061, 0.0, 1.0));
	paint = mix(paint, edge, clamp((UV.y - 0.93648) / 0.02930, 0.0, 1.0));
	COLOR *= vec4(paint.rgb, coverage);
}

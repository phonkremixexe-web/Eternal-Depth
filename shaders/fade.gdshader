shader_type canvas_item;

uniform float alpha : hint_range(0.0, 1.0) = 0.0;
uniform vec3 color : source_color = vec3(0.0, 0.0, 0.0);

void fragment() {
	COLOR = vec4(color, alpha);
}
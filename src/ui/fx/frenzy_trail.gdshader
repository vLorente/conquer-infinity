// Frenzy afterimage: the sprite's silhouette in one flat colour, faded by strength.
// Flat palette colours keep the ghosts pixel art (docs/art/referencias/vfx/vfx_m3.md).
shader_type canvas_item;

uniform vec4 tint : source_color = vec4(0.682, 0.137, 0.204, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	float alpha = texture(TEXTURE, UV).a;
	COLOR = vec4(tint.rgb, step(0.5, alpha) * strength * tint.a);
}

shader_type canvas_item;
// Death dissolve (docs/art/m2 §3): pixels vanish in the order of a palette noise texture,
// with an ember rim on the edge that is about to go. `progress` runs from 0 (whole) to 1 (gone).
// The noise is read per local pixel (not per UV, which spans the packed sheet), so the
// effect keeps the pixel grid.

uniform sampler2D noise : filter_nearest, repeat_enable;
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float rim : hint_range(0.0, 0.5) = 0.12;
uniform vec4 rim_color : source_color = vec4(0.976, 0.588, 0.09, 1.0);

varying vec2 local_pixel;

void vertex() {
	local_pixel = VERTEX;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec2 cell = (floor(local_pixel) + 0.5) / vec2(textureSize(noise, 0));
	float n = texture(noise, cell).r;
	if (n < progress) {
		discard;
	}
	bool edge = progress > 0.0 && n < progress + rim;
	COLOR = edge ? vec4(rim_color.rgb, base.a) : base;
}

uniform vec2 color_uv;

vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
    vec4 tex = Texel(texture, texture_coords);
    vec4 col = Texel(texture, color_uv);
    return color*vec4(col.rgb, tex.a);
}
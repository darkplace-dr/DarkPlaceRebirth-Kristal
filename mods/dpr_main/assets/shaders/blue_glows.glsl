extern Image tex;

vec2 pixel = vec2(1.0/320.0, 1.0/240.0);

vec3 palette(float b)
{
    vec3 c0  = vec3(0.015, 0.015, 0.08); // Near black
    vec3 c1  = vec3(0.08, 0.04, 0.30);   // Dark purple
    vec3 c2  = vec3(0.25, 0.10, 0.65);   // Violet
    vec3 c3  = vec3(0.12, 0.22, 0.85);   // Blue
    vec3 c4  = vec3(0.0, 0.65, 1.0);     // Azure
    vec3 c5  = vec3(0.0, 0.9, 1.0);      // Cyan
    vec3 c6  = vec3(0.25, 1.0, 0.8);     // Turquoise
    vec3 c7  = vec3(0.65, 1.0, 0.85);    // Mint
    vec3 c8  = vec3(1.0, 0.75, 0.72);    // Peach
    vec3 c9  = vec3(1.0, 0.9, 0.88);     // Warm white
    vec3 c10 = vec3(1.0);                // White

    if (b < 0.10) return mix(c0, c1, b / 0.10);
    if (b < 0.22) return mix(c1, c2, (b - 0.10) / 0.12);
    if (b < 0.36) return mix(c2, c3, (b - 0.22) / 0.14);
    if (b < 0.48) return mix(c3, c4, (b - 0.36) / 0.12);
    if (b < 0.60) return mix(c4, c5, (b - 0.48) / 0.12);
    if (b < 0.72) return mix(c5, c6, (b - 0.60) / 0.12);
    if (b < 0.82) return mix(c6, c7, (b - 0.72) / 0.10);
    if (b < 0.92) return mix(c7, c8, (b - 0.82) / 0.10);
    if (b < 0.98) return mix(c8, c9, (b - 0.92) / 0.06);

    return mix(c9, c10, (b - 0.98) / 0.02);
}

vec4 effect(vec4 color, Image texture, vec2 uv, vec2 screen_coords)
{
    vec4 base = Texel(texture, uv);

    float brightness = dot(base.rgb, vec3(0.299, 0.587, 0.114));

    vec3 result = palette(brightness);

    float redDominance = base.r - max(base.g, base.b);

    float redMask = smoothstep(0.45, 0.70, redDominance);

    float redSaturation = base.r - min(base.g, base.b);
    
    redMask *= smoothstep(0.50, 0.75, redSaturation);

    vec3 redColor = vec3(0.85, 0.025, 0.06) * (0.55 + brightness * 0.45);

    result = mix(result, redColor, redMask * 0.65); 

    result = mix(result, redColor, redMask * 0.9);

    result *= smoothstep(0.0, 0.025, brightness);

    vec2 pixel = vec2(1.0 / 320.0, 1.0 / 240.0);

    float glow = 0.0;

    for (int x = -4; x <= 4; x++)
    {
        for (int y = -4; y <= 4; y++)
        {
            vec2 offset = vec2(float(x), float(y)) * pixel * 2.0;

            vec3 sampleCol = Texel(texture, uv + offset).rgb;

            float b = dot(sampleCol, vec3(0.299, 0.587, 0.114));

            float highlight = smoothstep(0.80, 1.0, b);

            float weight = max(1.0 - length(vec2(x, y)) / 6.0, 0.0);

            glow += highlight * weight;
        }
    }

    glow /= 25.0;

    result += vec3(glow * 0.4);

    return vec4(result, base.a) * color;
}
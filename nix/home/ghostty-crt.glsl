// Subtle CRT for Ghostty: scanlines and a tight phosphor bloom around bright
// text. No colour fringing, no curvature, no flicker.
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 px = 1.0 / iResolution.xy;

    vec4 base = texture(iChannel0, uv);
    vec3 col = base.rgb;

    // bloom: 8 taps around the pixel, only the bright parts bleed
    vec3 glow = vec3(0.0);
    for (int i = 0; i < 8; i++) {
        float a = float(i) * 0.785398;
        vec3 s = texture(iChannel0, uv + vec2(cos(a), sin(a)) * px * 2.5).rgb;
        glow += max(s - 0.55, 0.0);
    }
    col += glow / 8.0 * vec3(0.85, 0.95, 0.86) * 0.9;

    // scanlines every 3 device pixels
    col *= 0.94 + 0.06 * sin(fragCoord.y * 2.0944);

    fragColor = vec4(col, base.a);
}

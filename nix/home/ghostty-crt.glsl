// Subtle CRT for Ghostty: scanlines, RGB fringing toward the edges and a
// tight phosphor bloom around bright text. No curvature, no flicker.
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 px = 1.0 / iResolution.xy;

    // chromatic aberration, stronger near the edges
    vec2 d = (uv - 0.5) * 2.0;
    float ca = 0.5 + 0.7 * dot(d, d);
    vec4 base = texture(iChannel0, uv);
    vec3 col = vec3(
        texture(iChannel0, uv + vec2(ca * px.x, 0.0)).r,
        base.g,
        texture(iChannel0, uv - vec2(ca * px.x, 0.0)).b);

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

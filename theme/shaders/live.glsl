// ============================================================================
// Kiseki Terminal — Rei Ayanami Porcelain Line-Art Live Shader (Ghostty)
//
// Drifting cyan & orchid ink-confetti splatters, living cobalt hair-linework
// shimmer, aspect-locked ruby gaze halo, and translucent watercolor bokeh —
// composited via light-mode pigment blending while dark code glyphs remain
// razor sharp via `kiseki_bg_mask` and narrow split-pane fade.
//
// Cross-platform guarantees:
//   * Canonical top-left origin (`uv.y = 0` at top) for macOS Metal, Linux
//     OpenGL (auto-bridged by kiseki-shader), and WebGL2 preview.
//   * Aspect-locked top-right cover `imgUV` keeps eye halos aligned across
//     16:9, 16:10, 4:3, and 21:9 displays.
//   * All smoothstep(a, b, x) edges strictly satisfy a < b.
// ============================================================================

float kiseki_hash21(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 34.5);
    return fract(p.x * p.y);
}

vec3 kiseki_unpremul(vec4 texel) {
    return texel.rgb / max(texel.a, 0.001);
}

// Project screen UV to the top-right cover 16:9 wallpaper coordinate space.
vec2 kiseki_rei_img_uv(vec2 uv, vec2 res) {
    float screenAspect = res.x / max(res.y, 1.0);
    float imgAspect = 1.7777778;
    vec2 outUV = uv;
    if (screenAspect > imgAspect) {
        float visH = imgAspect / max(screenAspect, 0.001);
        outUV.y = uv.y * visH;
    } else {
        float visW = screenAspect * 0.5625;
        outUV.x = (1.0 - visW) + uv.x * visW;
    }
    return clamp(outUV, 0.0, 1.0);
}

// Gently drifting cyan & orchid ink-confetti splatters (top-left origin:
// subtracting iTime from p.y moves flecks calmly downward, +x drifts left).
vec2 kiseki_confetti_layer(vec2 dipUV, float gridScale, float speed, float seed, float fleckSize) {
    vec2 p = vec2(dipUV.x * 0.96 + dipUV.y * 0.28, -dipUV.x * 0.28 + dipUV.y * 0.96) * gridScale;
    p.x += iTime * speed * 0.24;
    p.y -= iTime * speed * 0.52;

    vec2 id = floor(p);
    vec2 f = fract(p) - 0.5;
    float h = kiseki_hash21(id + seed);
    if (h < 0.64) {
        return vec2(0.0);
    }

    float h2 = kiseki_hash21(id * 1.83 + seed * 11.3);
    float phase = h * 21.0 + iTime * (0.95 + h2 * 1.05);
    vec2 offset = vec2(sin(phase * 0.68) * 0.20, cos(phase * 0.74) * 0.17);
    vec2 q = f - offset;

    float ang = (h2 - 0.5) * 2.4 + sin(phase * 0.45) * 0.35;
    float ca = cos(ang);
    float sa = sin(ang);
    vec2 rq = vec2(q.x * ca - q.y * sa, q.x * sa + q.y * ca);

    // Organic painterly ink-splatter diamond/droplet silhouette
    float s = fleckSize * (0.62 + 0.72 * h2);
    float oval = length(vec2(rq.x * 0.85, rq.y * 1.65));
    float diamond = abs(rq.x) * 0.90 + abs(rq.y) * 1.55;
    float shape = mix(oval, diamond, step(0.45, h2) * 0.65);
    float core = 1.0 - smoothstep(0.0, max(s, 0.008), shape);
    float halo = (1.0 - smoothstep(0.0, max(s * 2.4, 0.018), length(rq))) * 0.24;
    float breathe = 0.62 + 0.38 * sin(phase * 1.25);

    return vec2((core + halo) * breathe, h2);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 res = max(iResolution.xy, vec2(1.0));
    vec2 uv = fragCoord / res;
    vec4 term = texture(iChannel0, uv);
    vec3 col = kiseki_unpremul(term);

    float bgMask = kiseki_bg_mask(term, uv);
    float narrow = kiseki_narrow_factor(res);
    vec2 imgUV = kiseki_rei_img_uv(uv, res);

    // Keep left codeSafeZone serene while right portrait half breathes softly
    float zoneFade = mix(
        0.14,
        1.0,
        smoothstep(KISEKI_SAFE_ZONE_END_X - 0.14, KISEKI_SAFE_ZONE_END_X + 0.16, uv.x)
    );

    float refUnit = kiseki_dip_unit(res);
    vec2 dipUV = fragCoord / refUnit;
    vec2 dipSize = res / refUnit;

    float speed = KISEKI_PARAM_CONFETTI_SPEED;
    float cOp = KISEKI_PARAM_CONFETTI_OPACITY;
    vec3 cyanInk = KISEKI_PARAM_CYAN_TINT;
    vec3 orchidInk = KISEKI_PARAM_ORCHID_TINT;

    // --- 1. Cobalt hair linework breathing & dual ruby-eye gaze glint -------
    vec3 inkDelta = max(KISEKI_BASE_BG - col, vec3(0.0));
    float inkStrength = clamp(length(inkDelta) * 2.1, 0.0, 1.0);
    float blueHair = smoothstep(0.04, 0.22, col.b - col.r) * inkStrength;
    float artZone = smoothstep(0.46, 0.62, imgUV.x) * bgMask * narrow;
    float hairWave = 0.5 + 0.5 * sin(iTime * KISEKI_PARAM_GAZE_PULSE_HZ + imgUV.x * 3.2 + imgUV.y * 1.9);
    col = mix(col, KISEKI_ACCENT_PRIMARY, clamp(blueHair * artZone * (0.14 * hairWave), 0.0, 0.26));

    // Aspect-locked subtle ruby gaze shimmer on main right eye & left eye
    float eyeDistR = length((imgUV - vec2(0.7787, 0.2595)) * vec2(1.7778, 1.0));
    float eyeDistL = length((imgUV - vec2(0.6607, 0.3498)) * vec2(1.7778, 1.0));
    float eyeHalo = (exp(-eyeDistR * 22.0) + exp(-eyeDistL * 26.0) * 0.65) * narrow;
    float eyePulse = 0.55 + 0.45 * sin(iTime * (KISEKI_PARAM_GAZE_PULSE_HZ * 1.2) + 0.6);
    col = mix(col, KISEKI_ACCENT_SECONDARY, clamp(eyeHalo * (0.095 * eyePulse) * bgMask, 0.0, 0.16));

    // --- 2. Far drifting cyan & orchid ink-confetti flecks (All profiles) ---
    vec2 farC = kiseki_confetti_layer(dipUV, 6.8, 0.28 * speed, 4.3, 0.036);
    vec3 farPigment = mix(cyanInk, orchidInk, step(0.50, farC.y));
    float farMix = clamp(farC.x * (cOp * 0.68) * zoneFade * bgMask, 0.0, 0.52);
    col = mix(col, farPigment, farMix);

#if KISEKI_QUALITY_LEVEL >= 2
    // --- 3. Near tumbling watercolor confetti petals (Balanced / Ultra) -----
    vec2 nearC = kiseki_confetti_layer(dipUV, 4.1, 0.44 * speed, 17.7, 0.052);
    vec3 nearCyanOrchid = mix(cyanInk, orchidInk, step(0.46, nearC.y));
    vec3 nearPigment = mix(nearCyanOrchid, KISEKI_ACCENT_PRIMARY, step(0.78, nearC.y) * 0.72);
    float nearMix = clamp(nearC.x * (cOp * 0.88) * zoneFade * bgMask * narrow, 0.0, 0.58);
    col = mix(col, nearPigment, nearMix);

    // --- 4. Ethereal translucent cyan, orchid & cobalt bokeh washes ---------
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        vec2 center = vec2(
            0.44 + 0.52 * fract(sin(fi * 19.17 + 1.9) * 43758.5453),
            0.14 + 0.74 * fract(sin(fi * 61.73 + 3.7) * 43758.5453)
        );
        vec2 drift = vec2(
            sin(iTime * (0.22 + fi * 0.04) + fi * 2.3) * 0.050,
            cos(iTime * (0.19 + fi * 0.04) + fi * 1.5) * 0.042
        );
        vec2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float orbPulse = pow(0.5 + 0.5 * sin(iTime * (0.95 + fi * 0.21) + fi * 3.1), 2.0);
        float orb = exp(-d * 95.0) * 0.22 + exp(-d * 24.0) * 0.075;
        vec3 orbCol = (i == 0 || i == 3)
            ? cyanInk
            : ((i == 1 || i == 4) ? orchidInk : KISEKI_ACCENT_PRIMARY);
        col = mix(col, orbCol, clamp(orb * orbPulse * zoneFade * bgMask * narrow, 0.0, 0.34));
    }
#else
    for (int i = 0; i < 2; i++) {
        float fi = float(i);
        vec2 center = vec2(
            0.54 + 0.38 * fract(sin(fi * 19.17 + 1.9) * 43758.5453),
            0.20 + 0.60 * fract(sin(fi * 61.73 + 3.7) * 43758.5453)
        );
        vec2 drift = vec2(
            sin(iTime * (0.22 + fi * 0.04) + fi * 2.3) * 0.040,
            cos(iTime * (0.19 + fi * 0.04) + fi * 1.5) * 0.036
        );
        vec2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float orbPulse = pow(0.5 + 0.5 * sin(iTime * (0.95 + fi * 0.21) + fi * 3.1), 2.0);
        float orb = exp(-d * 95.0) * 0.18 + exp(-d * 24.0) * 0.060;
        vec3 orbCol = (i == 0) ? cyanInk : orchidInk;
        col = mix(col, orbCol, clamp(orb * orbPulse * zoneFade * bgMask * narrow, 0.0, 0.28));
    }
#endif

#if KISEKI_QUALITY_LEVEL >= 3
    // --- 5. Ultra fine glacial snow-mote & ruby prism micro-dust ------------
    vec2 dustC = kiseki_confetti_layer(dipUV, 11.0, 0.18 * speed, 31.4, 0.024);
    vec3 dustBase = mix(KISEKI_ACCENT_PRIMARY, orchidInk, dustC.y);
    vec3 dustCol = mix(dustBase, KISEKI_ACCENT_SECONDARY, step(0.86, dustC.y) * 0.78);
    float dustMix = clamp(dustC.x * (cOp * 0.58) * zoneFade * bgMask * narrow, 0.0, 0.42);
    col = mix(col, dustCol, dustMix);
#endif

    vec3 outRgb = clamp(col, 0.0, 1.0);
    fragColor = vec4(outRgb * term.a, term.a);
}

// ============================================================================
// Kiseki Terminal — Rei Ayanami Porcelain Line-Art Live Shader (Windows Terminal)
//
// Drifting cyan & orchid ink-confetti splatters, living cobalt hair-linework
// shimmer, aspect-locked ruby gaze halo, and translucent watercolor bokeh —
// code glyphs stay pixel-exact via `shaderTexture.Load` and Porter-Duff
// Source-Over compositing (100% compatible with both v2.0.0 direct mode and
// the Kiseki transparent delta-overlay bridge).
// ============================================================================

Texture2D shaderTexture : register(t0);
Texture2D imageTexture : register(t1);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
    float Time;
    float Scale;
    float2 Resolution;
    float4 Background;
};

float kiseki_hash21(float2 p) {
    p = frac(p * float2(127.1, 311.7));
    p += dot(p, p + 34.5);
    return frac(p.x * p.y);
}

float3 kiseki_sample_wall(float2 sampleUV, float2 imgSize, float texelPerPx) {
    float3 result;
#if KISEKI_QUALITY_LEVEL >= 2
    if (texelPerPx > 1.35) {
        float2 stepUV = texelPerPx / max(imgSize, float2(1.0, 1.0));
        float3 c0 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(-0.125, -0.375) * stepUV)).rgb;
        float3 c1 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(0.375, -0.125) * stepUV)).rgb;
        float3 c2 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(-0.375, 0.125) * stepUV)).rgb;
        float3 c3 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(0.125, 0.375) * stepUV)).rgb;
        result = 0.25 * (c0 + c1 + c2 + c3);
    } else {
        result = imageTexture.Sample(samplerState, saturate(sampleUV)).rgb;
    }
#else
    result = imageTexture.Sample(samplerState, saturate(sampleUV)).rgb;
#endif
    return result;
}

float2 kiseki_confetti_layer(float2 dipUV, float gridScale, float speed, float seed, float fleckSize) {
    float2 p = float2(dipUV.x * 0.96 + dipUV.y * 0.28, -dipUV.x * 0.28 + dipUV.y * 0.96) * gridScale;
    p.x += Time * speed * 0.24;
    p.y -= Time * speed * 0.52;

    float2 id = floor(p);
    float2 f = frac(p) - 0.5;
    float h = kiseki_hash21(id + seed);
    if (h < 0.64) {
        return float2(0.0, 0.0);
    }

    float h2 = kiseki_hash21(id * 1.83 + seed * 11.3);
    float phase = h * 21.0 + Time * (0.95 + h2 * 1.05);
    float2 offset = float2(sin(phase * 0.68) * 0.20, cos(phase * 0.74) * 0.17);
    float2 q = f - offset;

    float ang = (h2 - 0.5) * 2.4 + sin(phase * 0.45) * 0.35;
    float ca = cos(ang);
    float sa = sin(ang);
    float2 rq = float2(q.x * ca - q.y * sa, q.x * sa + q.y * ca);

    float s = fleckSize * (0.62 + 0.72 * h2);
    float oval = length(float2(rq.x * 0.85, rq.y * 1.65));
    float diamond = abs(rq.x) * 0.90 + abs(rq.y) * 1.55;
    float shape = lerp(oval, diamond, step(0.45, h2) * 0.65);
    float core = 1.0 - smoothstep(0.0, max(s, 0.008), shape);
    float halo = (1.0 - smoothstep(0.0, max(s * 2.4, 0.018), length(rq))) * 0.24;
    float breathe = 0.62 + 0.38 * sin(phase * 1.25);

    return float2((core + halo) * breathe, h2);
}

float4 main(float4 pos : SV_POSITION, float2 tex : TEXCOORD) : SV_TARGET {
    float texW, texH;
    shaderTexture.GetDimensions(texW, texH);
    float2 texSize = max(float2(texW, texH), float2(1.0, 1.0));
    float2 uv = saturate(pos.xy / texSize);
    float4 term = shaderTexture.Load(int3(pos.xy, 0));

    float imgW, imgH;
    imageTexture.GetDimensions(imgW, imgH);
    float2 imgSize = max(float2(imgW, imgH), float2(1.0, 1.0));
    float coverage, texelPerPx;
    float2 imgUV = kiseki_wallpaper_uv(uv, texSize, imgSize, coverage, texelPerPx);

    float narrow = kiseki_narrow_factor(texSize);
    float bgOpacity = KISEKI_BG_OPACITY * lerp(0.28, 1.0, narrow) * coverage;

    float3 wall = kiseki_sample_wall(imgUV, imgSize, texelPerPx);
    float3 animBg = lerp(KISEKI_BASE_BG, wall, bgOpacity);

    float zoneFade = lerp(
        0.14,
        1.0,
        smoothstep(KISEKI_SAFE_ZONE_END_X - 0.14, KISEKI_SAFE_ZONE_END_X + 0.16, uv.x)
    );

    float refUnit = kiseki_dip_unit(texSize, Scale);
    float2 dipUV = pos.xy / refUnit;
    float2 dipSize = texSize / refUnit;

    float speed = KISEKI_PARAM_CONFETTI_SPEED;
    float cOp = KISEKI_PARAM_CONFETTI_OPACITY;
    float3 cyanInk = KISEKI_PARAM_CYAN_TINT;
    float3 orchidInk = KISEKI_PARAM_ORCHID_TINT;

    // --- 1. Cobalt hair linework breathing & dual ruby-eye gaze glint -------
    float3 inkDelta = max(KISEKI_BASE_BG - animBg, float3(0.0, 0.0, 0.0));
    float inkStrength = saturate(length(inkDelta) * 2.1);
    float blueHair = smoothstep(0.04, 0.22, animBg.b - animBg.r) * inkStrength;
    float artZone = smoothstep(0.46, 0.62, imgUV.x) * narrow * coverage;
    float hairWave = 0.5 + 0.5 * sin(Time * KISEKI_PARAM_GAZE_PULSE_HZ + imgUV.x * 3.2 + imgUV.y * 1.9);
    animBg = lerp(animBg, KISEKI_ACCENT_PRIMARY, clamp(blueHair * artZone * (0.14 * hairWave), 0.0, 0.26));

    // Aspect-locked subtle ruby gaze shimmer on main right eye & left eye
    float eyeDistR = length((imgUV - float2(0.7787, 0.2595)) * float2(1.7778, 1.0));
    float eyeDistL = length((imgUV - float2(0.6607, 0.3498)) * float2(1.7778, 1.0));
    float eyeHalo = (exp(-eyeDistR * 22.0) + exp(-eyeDistL * 26.0) * 0.65) * narrow * coverage;
    float eyePulse = 0.55 + 0.45 * sin(Time * (KISEKI_PARAM_GAZE_PULSE_HZ * 1.2) + 0.6);
    animBg = lerp(animBg, KISEKI_ACCENT_SECONDARY, clamp(eyeHalo * (0.095 * eyePulse), 0.0, 0.16));

    // --- 2. Far drifting cyan & orchid ink-confetti flecks (All profiles) ---
    float2 farC = kiseki_confetti_layer(dipUV, 6.8, 0.28 * speed, 4.3, 0.036);
    float3 farPigment = lerp(cyanInk, orchidInk, step(0.50, farC.y));
    float farMix = clamp(farC.x * (cOp * 0.68) * zoneFade, 0.0, 0.52);
    animBg = lerp(animBg, farPigment, farMix);

#if KISEKI_QUALITY_LEVEL >= 2
    // --- 3. Near tumbling watercolor confetti petals (Balanced / Ultra) -----
    float2 nearC = kiseki_confetti_layer(dipUV, 4.1, 0.44 * speed, 17.7, 0.052);
    float3 nearCyanOrchid = lerp(cyanInk, orchidInk, step(0.46, nearC.y));
    float3 nearPigment = lerp(nearCyanOrchid, KISEKI_ACCENT_PRIMARY, step(0.78, nearC.y) * 0.72);
    float nearMix = clamp(nearC.x * (cOp * 0.88) * zoneFade * narrow, 0.0, 0.58);
    animBg = lerp(animBg, nearPigment, nearMix);

    // --- 4. Ethereal translucent cyan, orchid & cobalt bokeh washes ---------
    [unroll]
    for (int i = 0; i < 5; i++) {
        float fi = (float)i;
        float2 center = float2(
            0.44 + 0.52 * frac(sin(fi * 19.17 + 1.9) * 43758.5453),
            0.14 + 0.74 * frac(sin(fi * 61.73 + 3.7) * 43758.5453)
        );
        float2 drift = float2(
            sin(Time * (0.22 + fi * 0.04) + fi * 2.3) * 0.050,
            cos(Time * (0.19 + fi * 0.04) + fi * 1.5) * 0.042
        );
        float2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float orbPulse = pow(0.5 + 0.5 * sin(Time * (0.95 + fi * 0.21) + fi * 3.1), 2.0);
        float orb = exp(-d * 95.0) * 0.22 + exp(-d * 24.0) * 0.075;
        float3 orbCol = (i == 0 || i == 3)
            ? cyanInk
            : ((i == 1 || i == 4) ? orchidInk : KISEKI_ACCENT_PRIMARY);
        animBg = lerp(animBg, orbCol, clamp(orb * orbPulse * zoneFade * narrow, 0.0, 0.34));
    }
#else
    [unroll]
    for (int i = 0; i < 2; i++) {
        float fi = (float)i;
        float2 center = float2(
            0.54 + 0.38 * frac(sin(fi * 19.17 + 1.9) * 43758.5453),
            0.20 + 0.60 * frac(sin(fi * 61.73 + 3.7) * 43758.5453)
        );
        float2 drift = float2(
            sin(Time * (0.22 + fi * 0.04) + fi * 2.3) * 0.040,
            cos(Time * (0.19 + fi * 0.04) + fi * 1.5) * 0.036
        );
        float2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float orbPulse = pow(0.5 + 0.5 * sin(Time * (0.95 + fi * 0.21) + fi * 3.1), 2.0);
        float orb = exp(-d * 95.0) * 0.18 + exp(-d * 24.0) * 0.060;
        float3 orbCol = (i == 0) ? cyanInk : orchidInk;
        animBg = lerp(animBg, orbCol, clamp(orb * orbPulse * zoneFade * narrow, 0.0, 0.28));
    }
#endif

#if KISEKI_QUALITY_LEVEL >= 3
    // --- 5. Ultra fine glacial snow-mote & ruby prism micro-dust ------------
    float2 dustC = kiseki_confetti_layer(dipUV, 11.0, 0.18 * speed, 31.4, 0.024);
    float3 dustBase = lerp(KISEKI_ACCENT_PRIMARY, orchidInk, dustC.y);
    float3 dustCol = lerp(dustBase, KISEKI_ACCENT_SECONDARY, step(0.86, dustC.y) * 0.78);
    float dustMix = clamp(dustC.x * (cOp * 0.58) * zoneFade * narrow, 0.0, 0.42);
    animBg = lerp(animBg, dustCol, dustMix);
#endif

    // --- 6. Exact Porter-Duff Source-Over compositing -----------------------
    float4 bgPremul = float4(saturate(animBg) * KISEKI_WINDOW_ALPHA, KISEKI_WINDOW_ALPHA);
    float4 outColor;
    outColor.rgb = term.rgb + bgPremul.rgb * (1.0 - term.a);
    outColor.a = term.a + bgPremul.a * (1.0 - term.a);
    return saturate(outColor);
}

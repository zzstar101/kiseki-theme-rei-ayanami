# Rei Ayanami · 绫波丽 (`@zzstar101/rei-ayanami`) — Kiseki Terminal v2 Theme

> **零号機 绫波丽 · 雪瓷蓝墨线稿、绯红星瞳与 EVA 明朝体**
> Porcelain cobalt line-art, crimson gaze, drifting cyan/orchid ink-confetti live shaders & EVA Mincho typography — a cross-platform **universal (Terminal + Coding Agent)** light theme pack for Kiseki Terminal v2, crafted as the serene light-mode twin to [`@zzstar101/asuka-langley`](https://github.com/zzstar101/kiseki-theme-asuka-langley).

![Rei Ayanami Terminal Preview](./theme/previews/preview.png)

![Rei Ayanami Coding Agent Preview](./theme/previews/agent.png)

## Highlights

- **Porcelain Cobalt · Crimson · Cyan Light Palette (WCAG 2.1 Zero-Warning Verified)**: Calm snow-porcelain canvas (`#F7F8FC`, zero-delta pixel match to the wallpaper backdrop) with deep midnight ink (`#161E33`, **15.61:1 AAA**), Rei cobalt (`#2B5CD9`), ruby-crimson gaze (`#C91C36`), glacial cyan (`#087A99`), Ksmks orchid (`#A62C96`), and Unit-00 prototype amber (`#9E5B00`). Every required & recommended contrast check (including all 6 ANSI colors and all 9 Coding Agent / Markdown pairs) passes AA+ with zero warnings.
- **AI Super-Resolved 4K Top-Right Framed Wallpaper**: Neural 4× super-resolved from the 2K source via `realesrgan-x4plus-anime` and supersampled to razor-sharp 3840×2160 (`alignment: "top-right"`, `fit: "cover"`) with a calm `0%–54%` left `codeSafeZone`. Anchoring `top-right` preserves Rei's face, hair, and ruby eyes cleanly across **16:9** monitors, **16:10** MacBook Pro Retina screens, **4:3** splits, **21:9** ultrawide monitors, and centered-cover terminals (**Kitty**, **iTerm2**).
- **3-Tier Dual-Backend Light-Mode Shaders (`GLSL` + `HLSL`)**: Built natively with pigment blending (`mix`/`lerp`, never white-clipping additive glow), featuring drifting cyan & orchid ink-confetti flecks, cobalt hair linework shimmer, and **aspect-ratio-locked** dual ruby-eye halos validated by `naga` across `eco`, `balanced`, and `ultra` tiers on **Windows Terminal** (compatible with both v2.0.0 direct Porter-Duff and the transparent delta-overlay bridge), **Ghostty on macOS Metal**, **Ghostty on Linux OpenGL**, and **WebGL2**.
- **Universal Coding Agent Tuning**: Hand-tuned `markdown`, `agent`, `diff`, and per-agent overrides (`claudeCode` with `"base": "light"`, `opencode`, `pi`, and `codex`), defaulting to `surfaceMode: "transparent"` (switchable anytime via `kiseki agent surface solid`).
- **EVA Unit-00 Prompt, Lance of Longinus × Blue Moon Pixel Logo & Cross-Platform Typography**: `shrine-ribbon` prompt (`「 零号機·00 」` badge, `綾波レイ ◇` ready indicator, `「信号消失」` error ribbon), flat jewel-tone TrueColor Lance of Longinus × floating pale-blue full moon Fastfetch emblem (`2.6 KiB`, zero-gap half-blocks), and cross-platform catalog font stack (`jetbrains-mono-nf` → `EVA Mincho 90` → `maple-mono-nf-cn`) auto-installed on Windows, macOS, and Linux.

## Cross-Platform Adaptation Matrix

| Platform / Target | Support | Key Adaptation Details |
| :--- | :---: | :--- |
| **Windows Terminal** (Windows 10/11) | Live Shader + Wallpaper | HLSL `live.hlsl` (`shaderTexture.Load` pixel-exact 4K text, 4-tap rotated-grid AA `kiseki_sample_wall`, `topRight` cover, Acrylic 95%, light `applicationTheme`, full overlay-bridge compatibility) |
| **Ghostty** (macOS Metal & Linux OpenGL) | Live Shader + Wallpaper | GLSL `live.glsl` (canonical top-left origin, automatic Linux OpenGL bridge, `kiseki_bg_mask` light-mode glyph protection, transparent macOS titlebar, `top-right` cover) |
| **WezTerm** (Windows / macOS / Linux) | Wallpaper + Backdrop | Exact Porter-Duff base+wallpaper layering toward `#F7F8FC`, `Right`/`Top` alignment, `font_with_fallback` with `EVA Mincho 90` |
| **Kitty & iTerm2** (macOS / Linux) | Wallpaper + Palette | Single-font `JetBrainsMono Nerd Font` lead, centered-cover-safe portrait margin, light-mode `background_tint` / `Blend` |
| **Alacritty** (Windows / macOS / Linux) | Palette + Typography | Crisp light porcelain palette, `JetBrainsMono Nerd Font`, blur & padding |
| **Coding Agents** (Claude Code / OpenCode / Codex / Pi / Gemini CLI / Crush) | Native Light TUI | Explicit `claudeCode.base = "light"`, AA+ diff & markdown contrast, `transparent` canvas default |

## Install

### Via Kiseki Gallery (recommended)

```bash
kiseki theme install @zzstar101/rei-ayanami
kiseki use rei-ayanami
```

### Direct from GitHub

```bash
kiseki theme install github:zzstar101/kiseki-theme-rei-ayanami#theme
kiseki use rei-ayanami
```

### 5-Layer Mix Examples (`compose`)

```bash
# Use Rei's porcelain light palette with solid Coding Agent cards
kiseki use rei-ayanami --target agent --surface solid

# Pair Rei's porcelain cobalt palette with another atmosphere
kiseki compose --palette rei-ayanami --atmosphere shinkai-rain

# Switch instantly between light Rei (Unit-00) and dark Asuka (Unit-02)
kiseki use rei-ayanami   # Daylight · Unit-00 Light
kiseki use asuka-langley # Night    · Unit-02 Dark
```

## Palette

| Role | Token | Hex | Contrast vs Base |
| :--- | :--- | :--- | :---: |
| Base Surface | `surfaces.base` | `#F7F8FC` | — |
| Elevated Surface | `surfaces.surface0` | `#EAEEF8` | — |
| Primary Text | `text.primary` | `#161E33` | 15.61:1 (AAA) |
| Primary Accent | `accents.primary` | `#2B5CD9` | 5.44:1 (AA+) |
| Secondary Accent | `accents.secondary` | `#C91C36` | 5.34:1 (AA+) |
| Tertiary Accent | `accents.tertiary` | `#087A99` | 4.65:1 (AA+) |
| Keyword | `syntax.keyword` | `#C91C36` | 5.34:1 (AA+) |
| Function | `syntax.function` | `#2B5CD9` | 5.44:1 (AA+) |
| String | `syntax.string` | `#0E785D` | 5.12:1 (AA+) |
| Number / Warning | `syntax.number` | `#9E5B00` | 5.01:1 (AA+) |
| Operator / Hint | `syntax.operator` | `#A62C96` | 5.78:1 (AA+) |

## Credits & License

Theme definitions, shaders, pixel logo, and preview renders are licensed under the [MIT License](./LICENSE). See [theme/CREDITS.md](./theme/CREDITS.md) for wallpaper artist attribution (Ksmks / Steam Workshop `#3494234413`) and open-source font references.

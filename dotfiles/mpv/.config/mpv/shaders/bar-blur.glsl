// Blurs the part of the video behind the control bar. scripts/oldworld.lua turns it on while
// the bar is showing, and sets bar_height. Needs vo=gpu-next, which is mpv's default

//!PARAM bar_height
//!DESC Part of the video covered by the control bar
//!TYPE float
//!MINIMUM 0.0
//!MAXIMUM 1.0
0.0

//!HOOK OUTPUT
//!BIND HOOKED
//!SAVE BAR_SMALL
//!WIDTH HOOKED.w 8 /
//!HEIGHT HOOKED.h 8 /
//!DESC bar blur: shrink
vec4 hook() {
    vec4 sum = vec4(0.0);
    for (int x = 0; x < 4; x++)
        for (int y = 0; y < 4; y++)
            sum += HOOKED_tex(HOOKED_pos + HOOKED_pt * (vec2(x, y) * 2.0 - 3.0));
    return sum / 16.0;
}

//!HOOK OUTPUT
//!BIND BAR_SMALL
//!SAVE BAR_WIDE
//!WIDTH BAR_SMALL.w
//!HEIGHT BAR_SMALL.h
//!DESC bar blur: horizontal
vec4 hook() {
    vec4 sum = vec4(0.0);
    float total = 0.0;
    for (int i = -10; i <= 10; i++) {
        float weight = exp(-float(i * i) / 40.0);
        sum += BAR_SMALL_tex(BAR_SMALL_pos + BAR_SMALL_pt * vec2(i, 0)) * weight;
        total += weight;
    }
    return sum / total;
}

//!HOOK OUTPUT
//!BIND BAR_WIDE
//!SAVE BAR_BLUR
//!WIDTH BAR_WIDE.w
//!HEIGHT BAR_WIDE.h
//!DESC bar blur: vertical
vec4 hook() {
    vec4 sum = vec4(0.0);
    float total = 0.0;
    for (int i = -10; i <= 10; i++) {
        float weight = exp(-float(i * i) / 40.0);
        sum += BAR_WIDE_tex(BAR_WIDE_pos + BAR_WIDE_pt * vec2(0, i)) * weight;
        total += weight;
    }
    return sum / total;
}

//!HOOK OUTPUT
//!BIND HOOKED
//!BIND BAR_BLUR
//!DESC bar blur: apply
vec4 hook() {
    return HOOKED_pos.y > 1.0 - bar_height ? BAR_BLUR_tex(BAR_BLUR_pos) : HOOKED_tex(HOOKED_pos);
}

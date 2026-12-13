//!HOOK OUTPUT
//!BIND HOOKED
//!DESC Dim, soften highlights, subtly desaturate, and apply a soft vignette

vec4 hook() {
    vec4 color = HOOKED_tex(HOOKED_pos);

    // Subtle desaturation (18%) so the unlock ring stands out cleanly
    float luma = dot(color.rgb, vec3(0.2126, 0.7152, 0.0722));
    color.rgb = mix(color.rgb, vec3(luma), 0.18);

    // Smooth highlight-aware dim (keeps pure blacks deep while taming glare)
    color.rgb = pow(max(color.rgb, 0.0), vec3(1.12)) * 0.70;

    // Soft aspect-aware radial vignette (darkens edges slightly more)
    vec2 uv = HOOKED_pos - 0.5;
    uv.x *= HOOKED_size.x / max(HOOKED_size.y, 1.0);
    float vig = 1.0 - smoothstep(0.32, 1.08, length(uv)) * 0.35;
    color.rgb *= vig;

    return color;
}

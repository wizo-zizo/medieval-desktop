// A letter folded in three: the upper part lies still and the other two open below it. p: 0 folded, 1 flat.
vec4 letter(sampler2D tex, vec2 uv, float p, vec3 paper, float strength) {
    float turn = (1.0 - p) * 1.5708, c = cos(turn), s = sin(turn), third = 1.0 / 3.0; vec2 q = uv; float light = 1.0;
    if (uv.y > third) {
        float d = (uv.y - third) / max(0.0001, c), part = d / third; q.y = third + d; if (q.y > 1.0) return vec4(0.0);
        float lift = part < 1.0 ? part : 2.0 - part; float wide = 1.0 - 0.07 * s * lift; q.x = 0.5 + (uv.x - 0.5) / wide; if (q.x < 0.0 || q.x > 1.0) return vec4(0.0);
        light = part < 1.0 ? 1.0 - 0.42 * s : 1.0 - 0.16 * s;
    }
    vec4 ink = texture2D(tex, q); float crease = (1.0 - p * p) * (exp(-abs(q.y - third) * 70.0) + exp(-abs(q.y - 2.0 * third) * 70.0));
    vec3 leaf = mix(mix(ink.rgb, paper * ink.a, step(0.95, ink.a)), ink.rgb, mix(1.0, smoothstep(0.3, 0.9, p), strength));
    return vec4(leaf * light * (1.0 - 0.22 * crease), ink.a) * smoothstep(0.0, 0.15, p);
}

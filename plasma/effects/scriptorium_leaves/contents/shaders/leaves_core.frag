#version 140
uniform sampler2D sampler;
uniform float leaf;
uniform vec3 paper;
in vec2 texcoord0;
out vec4 fragColor;
vec4 at(sampler2D t, vec2 q) { return texture(t, vec2(q.x, 1.0 - q.y)); }
// A codex opening. The two leaves stand half raised from the spine and settle flat; the page is the window itself from the first moment, never blank.
// p: 0 raised, 1 flat. uv: 0 to 1 over the window; the result has premultiplied alpha.
vec4 leaves(sampler2D tex, vec2 uv, float p, vec3 paper, float strength) {
    float a = (1.0 - p) * 0.96, c = cos(a), s = sin(a) * 0.34, k = 1.0 - 0.11 * sin(a);      // 55 degrees at most; k keeps the raised edges inside the window's own room
    float x = abs(uv.x - 0.5) * 2.0, t = x / max(0.0001, c * k + x * s), f = k / (1.0 - t * s), v = 0.5 + (uv.y - 0.5) / f;
    if (t > 1.0 || v < 0.0 || v > 1.0) return vec4(0.0);
    vec4 ink = at(tex, vec2(0.5 + sign(uv.x - 0.5) * t * 0.5, v));
    float gutter = 1.0 - 0.5 * sin(a) * exp(-t * 7.0), fall = 1.0 - 0.16 * sin(a) * t;      // shadow in the fold, and the raised edges a little out of the light
    return vec4(ink.rgb * gutter * fall, ink.a) * smoothstep(0.0, 0.45, p);
}
void main() {
    vec2 uv = vec2(texcoord0.x, 1.0 - texcoord0.y); float p = leaf;
    vec4 c = leaves(sampler, uv, p, paper, 1.0);
    fragColor = c;
}

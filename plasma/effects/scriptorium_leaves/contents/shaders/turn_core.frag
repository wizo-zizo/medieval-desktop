#version 140
uniform sampler2D sampler;
uniform float leaf;
uniform vec3 paper;
in vec2 texcoord0;
out vec4 fragColor;
vec4 at(sampler2D t, vec2 q) { return texture(t, vec2(q.x, 1.0 - q.y)); }
// One leaf turned over: it hangs on the spine at its left side and swings up towards the reader. p: 0 upright, 1 flat; from 2 to 3 the same with the spine on the right.
vec4 turn(sampler2D tex, vec2 uv, float p, vec3 paper) {
    bool right = p > 1.5; if (right) p -= 2.0;
    float a = (1.0 - p) * 1.5708, c = cos(a), s = sin(a) * 0.38, k = 1.0 - 0.16 * sin(a), x = right ? 1.0 - uv.x : uv.x;
    float t = x / max(0.0001, c * k + x * s), f = k / (1.0 - t * s), v = 0.5 + (uv.y - 0.5) / f;
    if (t > 1.0 || v < 0.0 || v > 1.0) return vec4(0.0);
    vec4 ink = at(tex, vec2(right ? 1.0 - t : t, v)); float bend = 0.5 + 0.5 * cos(t * 3.14159 * (1.0 - p));      // light runs over the curve of the sheet
    vec3 leaf = ink.rgb;
    return vec4(leaf * mix(0.5 + 0.35 * bend, 1.0, c), ink.a) * smoothstep(0.0, 0.4, p);
}
void main() {
    vec2 uv = vec2(texcoord0.x, 1.0 - texcoord0.y); float p = leaf;
    vec4 c = turn(sampler, uv, p, paper);
    fragColor = c;
}

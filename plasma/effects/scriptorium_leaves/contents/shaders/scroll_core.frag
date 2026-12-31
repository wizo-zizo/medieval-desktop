#version 140
uniform sampler2D sampler;
uniform float leaf;
uniform vec3 paper;
in vec2 texcoord0;
out vec4 fragColor;
vec4 at(sampler2D t, vec2 q) { return texture(t, vec2(q.x, 1.0 - q.y)); }
// A scroll let down from its rod: what is unrolled lies still, and the roll at its end grows thinner as it goes.
// p: 0 rolled up, 1 open. From 2 to 3 the same, but it opens upwards. one: a pixel, as a share of the height.
vec4 scroll(sampler2D tex, vec2 uv, float p, vec3 paper, float one) {
    float y = uv.y; if (p > 1.5) { p -= 2.0; y = 1.0 - y; }
    float thick = min(0.3, 17.0 * one) * (1.0 - 0.45 * p) * smoothstep(1.0, 0.93, p), foot = p + thick * (1.0 - p);
    if (y > foot) return vec4(0.0);
    vec4 ink = at(tex, uv); float turn = (y - (foot - thick)) / max(0.0001, thick);
    if (thick < 0.0001 || turn < 0.0) return vec4(ink.rgb * (1.0 - 0.35 * exp((y - foot + thick) / max(0.0001, 9.0 * one)) * step(0.0001, thick)), ink.a);      // the roll throws a shadow on the sheet
    float round = sin(3.14159 * turn); vec3 back = paper * (0.42 + 0.58 * round) * (turn > 0.44 && turn < 0.5 ? 0.86 : 1.0);
    return vec4(mix(ink.rgb, back * ink.a, step(0.95, ink.a)), ink.a);
}
void main() {
    vec2 uv = vec2(texcoord0.x, 1.0 - texcoord0.y); float p = leaf;
    vec4 c = scroll(sampler, uv, p, paper, fwidth(uv.y));
    fragColor = c;
}

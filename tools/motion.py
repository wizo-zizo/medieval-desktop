"""Puts the movements in motion/ into the KWin effect and the Cinnamon extension, each with the few lines its host wants."""
import os
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); rd = lambda n: open(f"{R}/motion/{n}.glsl").read()
CALL = {"leaves": "leaves(%s, uv, p, paper, 1.0)", "letter": "letter(%s, uv, p, paper, 1.0)", "scroll": "scroll(%s, uv, p, paper, fwidth(uv.y))", "turn": "turn(%s, uv, p, paper)"}
for n, call in CALL.items():
    body = "uniform sampler2D sampler;\nuniform float leaf;\nuniform vec3 paper;\n"
    end = f"    vec2 uv = vec2(texcoord0.x, 1.0 - texcoord0.y); float p = leaf;\n    vec4 c = {call % 'sampler'};\n"
    flip = rd(n).replace("texture2D(tex, ", "at(tex, "); at = "vec4 at(sampler2D t, vec2 q) { return %s(t, vec2(q.x, 1.0 - q.y)); }\n"
    if n != "letter":
        d = f"{R}/plasma/effects/scriptorium_leaves/contents/shaders"; os.makedirs(d, exist_ok=True)
        open(f"{d}/{n}.frag", "w").write("#version 110\n" + body + "varying vec2 texcoord0;\n" + at % "texture2D" + flip + "void main() {\n" + end + "    gl_FragColor = c;\n}\n")
        open(f"{d}/{n}_core.frag", "w").write("#version 140\n" + body + "in vec2 texcoord0;\nout vec4 fragColor;\n" + at % "texture" + flip + "void main() {\n" + end + "    fragColor = c;\n}\n")
    d = f"{R}/motion/cinnamon/motus@scriptorium"; os.makedirs(d, exist_ok=True)      # Cinnamon wants the declarations and the body apart
    open(f"{d}/{n}.json", "w").write(__import__("json").dumps({"declarations": "uniform float p;\nuniform vec3 paper;\n" + ("" if n != "scroll" else "uniform float one;\n") + "\n".join(l for l in rd(n).split("\n") if not l.startswith("//")), "body": f"vec2 uv = cogl_tex_coord_in[0].xy; cogl_color_out = {call.replace('fwidth(uv.y)', 'one') % 'cogl_sampler0'};"}))

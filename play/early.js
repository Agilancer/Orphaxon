// Runs in the page before the engine (tools/phone_build.py puts it there).
// For every material Godot's Compatibility renderer also builds a version of the shader with every kind of light in it,
// which this game never draws with: 96 programs, and two thirds of the time it takes to load. The browser is not given
// them. They are told by what they say at their head: they tone the picture themselves, and they leave the lightmaps in.
// If one is wanted after all it is said in the console, and what it would have drawn is missing; tools/light/phone_test.mjs
// prints that, so walk every room with it after a change of engine version.
(() => {
  const P = WebGL2RenderingContext.prototype;
  const idle = new WeakSet();          // the shaders and programs that were never handed on
  const parts = new WeakMap();
  const met = new WeakSet();           // the engine takes a program up once as it is made; a second time is to draw
  let skipped = 0;
  const unused = (t) => /#define APPLY_TONEMAPPING\b/.test(t) && /#define (BASE_PASS|MODE_RENDER_DEPTH)\b/.test(t) && !/#define DISABLE_LIGHTMAP\b/.test(t);
  const over = (name, f) => { const was = P[name]; P[name] = function (...a) { return f.call(this, was, ...a); }; };
  over("shaderSource", function (was, s, t) { if (unused(t)) idle.add(s); else was.call(this, s, t); });
  over("compileShader", function (was, s) { if (!idle.has(s)) was.call(this, s); });
  over("getShaderParameter", function (was, s, w) { return idle.has(s) && w === this.COMPILE_STATUS ? true : was.call(this, s, w); });
  over("attachShader", function (was, p, s) { if (idle.has(s)) parts.set(p, true); was.call(this, p, s); });
  over("linkProgram", function (was, p) { if (parts.has(p)) { idle.add(p); window.orphaxonSkipped = ++skipped; } else was.call(this, p); });
  over("getProgramParameter", function (was, p, w) { return idle.has(p) ? (w === this.LINK_STATUS ? true : 0) : was.call(this, p, w); });
  over("getUniformLocation", function (was, p, n) { return idle.has(p) ? null : was.call(this, p, n); });
  over("getUniformBlockIndex", function (was, p, n) { return idle.has(p) ? this.INVALID_INDEX : was.call(this, p, n); });
  over("uniformBlockBinding", function (was, p, i, b) { if (!idle.has(p)) was.call(this, p, i, b); });
  over("useProgram", function (was, p) {
    if (!p || !idle.has(p)) { was.call(this, p); return; }
    if (met.has(p)) console.error("a shader that was left out (early.js) is wanted");
    met.add(p);
    was.call(this, null);
  });
})();

// Opens the phone build in a browser of its own, set up as a phone lying on its side, and drives it with fingers:
//   node tools/light/phone_test.mjs <page address, or the folder of the build> <folder for pictures> [script.mjs]
// CHIP=high,low is the LUID of the graphics chip to use (the weak one in the processor is nearer to a phone's);
// AT=store:35:3 begins there with everything found; SLOW=4 makes the processor four times slower; FORM=etc2 hands it the
// phones' pictures (drawn by the processor, so very slowly: for the look of it only); LOUD=1 prints all it says;
// DESK=1 is a PC's browser instead, 1600 by 900, with p.key(code, key, ms) for its keyboard.
// The script is a module whose default export is async (p) => {...}; see phone_play.mjs. No profile of yours is used.
import { spawn } from "node:child_process";
import { createServer } from "node:http";
import { mkdtempSync, mkdirSync, rmSync, writeFileSync, existsSync, readFileSync, statSync, readdirSync, copyFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";

const [, , where, out, script] = process.argv;
let page = where;
if (!where.startsWith("http")) {
  const kind = { html: "text/html", js: "text/javascript", wasm: "application/wasm", png: "image/png", json: "application/json" };
  const s = createServer((q, r) => {
    const f = join(where, new URL(q.url, "http://x").pathname.slice(1) || "index.html");
    if (!existsSync(f) || statSync(f).isDirectory()) { r.writeHead(404).end(); return; }
    let b = readFileSync(f);
    if (f.endsWith("index.html") && (process.env.AT || process.env.SAY)) {
      const say = ["--", ...(process.env.AT ? ["--at=" + process.env.AT] : []), ...(process.env.SAY ?? "").split(" ").filter(Boolean)];
      b = Buffer.from(b.toString().replace('"args":[]', '"args":' + JSON.stringify(say)));
    }
    r.writeHead(200, { "Content-Type": kind[f.split(".").pop()] ?? "application/octet-stream", "Content-Length": b.length }).end(b);
  });
  await new Promise((ok) => s.listen(0, "127.0.0.1", ok));
  page = `http://127.0.0.1:${s.address().port}/index.html`;
}
const exe = [process.env.CHROME, "C:/Program Files/Google/Chrome/Application/chrome.exe",
  "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"].find((f) => f && existsSync(f));
mkdirSync(out, { recursive: true });
const port = 9300 + (process.pid % 600);              // so that two of these do not talk to one browser
const dir = mkdtempSync(join(tmpdir(), "phone-"));
const b = spawn(exe, ["--headless=new", `--remote-debugging-port=${port}`, `--user-data-dir=${dir}`, "--no-first-run",
  `--use-angle=${process.env.ANGLE ?? (process.env.FORM === "etc2" ? "swiftshader" : "d3d11")}`, ...(process.env.FORM === "etc2" ? ["--enable-unsafe-swiftshader"] : []), "--enable-gpu", ...(process.env.CHIP ? [`--use-adapter-luid=${process.env.CHIP}`] : []), "--ignore-gpu-blocklist", "--mute-audio", ...(process.env.CHATTER ? ["--enable-logging=stderr", "--v=0"] : []), "--window-size=915,412", "about:blank"], { stdio: ["ignore", "ignore", process.env.CHATTER ? "inherit" : "ignore"] });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let tab;
for (let i = 0; i < 60 && !tab; i++) {
  await sleep(250);
  try { tab = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find((t) => t.type === "page"); } catch {}
}
const ws = new WebSocket(tab.webSocketDebuggerUrl);
await new Promise((r) => ws.addEventListener("open", r));
let id = 0;
const wait = new Map();
const log = [];
ws.addEventListener("message", (m) => {
  const d = JSON.parse(m.data);
  if (d.id) { wait.get(d.id)?.(d); wait.delete(d.id); return; }
  if (d.method === "Runtime.consoleAPICalled") {
    const s = d.params.args.map((a) => a.value ?? a.description ?? "").join(" ");
    log.push(s);
    if (process.env.LOUD || /error|warn/i.test(s) && !/invalid UID/.test(s)) console.log("  |", s.slice(0, 400));
  }
  if (d.method === "Inspector.targetCrashed") { console.log("THE PAGE CRASHED"); done(1); }
});
const send = (method, params = {}) => new Promise((r) => { const n = ++id; wait.set(n, r); ws.send(JSON.stringify({ id: n, method, params })); });
async function done(code) {                              // the browser's folder goes with it: each is a hundred megabytes
  if (code) await sleep(1500);
  const r = join(dir, "Crashpad", "reports");
  for (const f of existsSync(r) ? readdirSync(r).filter((f) => f.endsWith(".dmp")) : []) { copyFileSync(join(r, f), join(out, f)); console.log("a crash dump:", f); }
  try { b.kill(); } catch {}
  for (let i = 0; i < 20; i++) {
    await sleep(250);
    try { rmSync(dir, { recursive: true, force: true }); break; } catch {}
  }
  process.exit(code);
}
await send("Runtime.enable"); await send("Page.enable"); await send("Inspector.enable");
const desk = !!process.env.DESK;
if (desk) await send("Emulation.setDeviceMetricsOverride", { width: 1600, height: 900, deviceScaleFactor: +(process.env.DPR ?? 1), mobile: false });
else await send("Emulation.setDeviceMetricsOverride", { width: 915, height: 412, deviceScaleFactor: +(process.env.DPR ?? 2.625), mobile: true,
  screenOrientation: { type: "landscapePrimary", angle: 90 } });
if (!desk) await send("Emulation.setTouchEmulationEnabled", { enabled: true, maxTouchPoints: 5 });
if (!desk) await send("Emulation.setUserAgentOverride", { userAgent: "Mozilla/5.0 (Linux; Android 15; Pixel 9) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Mobile Safari/537.36", platform: "Linux armv8l" });
if (process.env.SLOW) await send("Emulation.setCPUThrottlingRate", { rate: +process.env.SLOW });
let shots = 0;
const fingers = new Map();
const touch = (type) => send("Input.dispatchTouchEvent", { type, touchPoints: [...fingers].map(([i, [x, y]]) => ({ x, y, id: i })) });
const p = {
  sleep, log, send,
  eval: async (e) => {
    const r = (await send("Runtime.evaluate", { expression: e, awaitPromise: true, returnByValue: true })).result;
    if (r?.exceptionDetails) console.log("eval:", r.exceptionDetails.exception?.description ?? r.exceptionDetails.text);
    return r?.result?.value;
  },
  shot: async (name) => {
    const r = await send("Page.captureScreenshot", { format: "jpeg", quality: 88 });
    const f = join(out, String(shots++).padStart(2, "0") + "_" + name + ".jpg");
    writeFileSync(f, Buffer.from(r.result.data, "base64"));
    return f;
  },
  down: async (i, x, y) => { fingers.set(i, [x, y]); await touch("touchStart"); },
  move: async (i, x, y) => { fingers.set(i, [x, y]); await touch("touchMove"); },
  up: async (i) => { fingers.delete(i); await touch(fingers.size ? "touchMove" : "touchEnd"); },   // an end lifts them all
  key: async (code, key, ms = 90) => {
    const k = { code, key, windowsVirtualKeyCode: { Space: 32, ArrowRight: 39, ArrowLeft: 37, ArrowUp: 38, Enter: 13, Tab: 9 }[code] ?? key.toUpperCase().charCodeAt(0) };
    await send("Input.dispatchKeyEvent", { type: "rawKeyDown", ...k }); await sleep(ms); await send("Input.dispatchKeyEvent", { type: "keyUp", ...k });
  },
  tap: async (x, y, ms = 90) => { await p.down(9, x, y); await sleep(ms); await p.up(9); },
  fps: async (ms = 3000) => p.eval(`new Promise(r=>{let n=0,w=0,l=performance.now();const t=l;(function f(){const q=performance.now();w=Math.max(w,q-l);l=q;n++;if(q-t>${ms})r(Math.round(n*1000/(q-t))+" frames a second, longest "+Math.round(w)+" ms");else requestAnimationFrame(f)})()})`),
  until: async (re, s = 120) => { const t = Date.now(); while (Date.now() - t < s * 1000) { if (log.some((l) => re.test(l))) return (Date.now() - t) / 1000; await sleep(200); } return -1; },
};
const t0 = Date.now();
if (process.env.FORM === "etc2") await send("Page.addScriptToEvaluateOnNewDocument", { source: `{ const P = WebGL2RenderingContext.prototype, no = /s3tc|bptc|rgtc/;
  const ge = P.getExtension; P.getExtension = function (n) { return no.test(n) ? null : ge.call(this, n); };
  const gs = P.getSupportedExtensions; P.getSupportedExtensions = function () { return gs.call(this).filter((n) => !no.test(n)); }; }` });
// SHADERS=1 keeps a list of every program the browser builds in window.built, with what it cost and how often it drew
if (process.env.SHADERS) await send("Page.addScriptToEvaluateOnNewDocument", { source: `
  window.built = []; { const P = WebGL2RenderingContext.prototype, src = new WeakMap(), att = new WeakMap();
  const ss = P.shaderSource; P.shaderSource = function (s, t) { src.set(s, t); return ss.call(this, s, t); };
  const at = P.attachShader; P.attachShader = function (p, s) { (att.get(p) ?? att.set(p, []).get(p)).push(s); return at.call(this, p, s); };
  const known = new WeakMap(), up = P.useProgram; P.useProgram = function (p) { const k = p && known.get(p); now = k; return up.call(this, p); }; let now; for (const f of ['drawElements', 'drawElementsInstanced', 'drawArrays', 'drawArraysInstanced']) { const o = P[f]; P[f] = function (...a) { if (now) now.used++; return o.apply(this, a); }; }
  const gp = P.getProgramParameter; P.getProgramParameter = function (p, w) { const t = performance.now(), r = gp.call(this, p, w), d = performance.now() - t;
    if (w === 35714) { const s = src.get(att.get(p)?.[0]) ?? "", f = src.get(att.get(p)?.[1]) ?? "";
      const me = { used: 0, t: Math.round(t), d: Math.round(d), def: [...s.matchAll(/^#define ([A-Z0-9_]+)\s*$/gm)].map((m) => m[1]).join(" "), n: f.length, h: (f.match(/m_[a-z_]+/g) ?? []).slice(0, 4).join(" ") }; known.set(p, me); window.built.push(me); }
    return r; }; }` });
await send("Page.navigate", { url: page });
try {
  await (await import(pathToFileURL(resolve(script ?? "tools/light/phone_play.mjs")).href)).default(p);
} catch (e) { console.log("FAIL", e); }
writeFileSync(join(out, "console.txt"), log.join("\n"));
console.log(`done in ${Math.round((Date.now() - t0) / 1000)} s`);
await done(0);

// Capture management-portal screenshots with Edge headless + CDP (no npm deps).
const { spawn } = require("node:child_process");
const fs = require("node:fs");
const path = require("node:path");

const EDGE = "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe";
const PORT = 9222;
const OUT = "D:\\code\\BodyPlan\\doc\\shots-web";
const BASE = "http://127.0.0.1:5174";

const SHOTS = [
  {
    name: "coach-student.png",
    url: BASE + "/coach/students",
    ls: { "bodyplan-role": "COACH", "bodyplan-display-name": "林教练", "bodyplan-token": process.env.TOKEN_COACH },
  },
  {
    name: "admin-coaches.png",
    url: BASE + "/admin/coaches",
    ls: { "bodyplan-role": "ADMIN", "bodyplan-display-name": "系统管理员", "bodyplan-token": process.env.TOKEN_ADMIN },
  },
  {
    name: "admin-foods.png",
    url: BASE + "/admin/foods",
    ls: { "bodyplan-role": "ADMIN", "bodyplan-display-name": "系统管理员", "bodyplan-token": process.env.TOKEN_ADMIN },
  },
  {
    name: "admin-users.png",
    url: BASE + "/admin/users",
    ls: { "bodyplan-role": "ADMIN", "bodyplan-display-name": "系统管理员", "bodyplan-token": process.env.TOKEN_ADMIN },
  },
  {
    name: "admin-stats.png",
    url: BASE + "/admin/stats",
    ls: { "bodyplan-role": "ADMIN", "bodyplan-display-name": "系统管理员", "bodyplan-token": process.env.TOKEN_ADMIN },
  },
];

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function main() {
  fs.mkdirSync(OUT, { recursive: true });
  const profile = path.join(process.env.TEMP, "edge-shots-profile");
  const edge = spawn(EDGE, [
    "--headless=new",
    `--remote-debugging-port=${PORT}`,
    `--user-data-dir=${profile}`,
    "--no-first-run",
    "--no-default-browser-check",
    "--disable-gpu",
    "--hide-scrollbars",
    "--window-size=1440,900",
    "about:blank",
  ], { stdio: "ignore" });

  let target = null;
  for (let i = 0; i < 40 && !target; i++) {
    await sleep(250);
    try {
      const res = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const list = await res.json();
      target = list.find((t) => t.type === "page" && t.webSocketDebuggerUrl);
    } catch { /* not up yet */ }
  }
  if (!target) { console.error("no devtools target"); process.exit(1); }

  const ws = new WebSocket(target.webSocketDebuggerUrl);
  await new Promise((r) => ws.addEventListener("open", r, { once: true }));
  let seq = 0;
  const pending = new Map();
  ws.addEventListener("message", (ev) => {
    const msg = JSON.parse(ev.data);
    if (msg.id && pending.has(msg.id)) {
      pending.get(msg.id)(msg);
      pending.delete(msg.id);
    }
  });
  const send = (method, params = {}) =>
    new Promise((resolve, reject) => {
      const id = ++seq;
      pending.set(id, (m) => (m.error ? reject(new Error(method + ": " + JSON.stringify(m.error))) : resolve(m.result)));
      ws.send(JSON.stringify({ id, method, params }));
    });

  await send("Page.enable");
  await send("Runtime.enable");
  await send("Emulation.setDeviceMetricsOverride", {
    width: 1440, height: 900, deviceScaleFactor: 1, mobile: false,
  });

  for (const shot of SHOTS) {
    if (!shot.ls["bodyplan-token"]) { console.error("missing token for", shot.name); continue; }
    // seed storage on the origin, then load the route
    await send("Page.navigate", { url: BASE + "/login" });
    await sleep(1200);
    const entries = Object.entries(shot.ls);
    const expr = entries.map(([k, v]) => `localStorage.setItem(${JSON.stringify(k)}, ${JSON.stringify(v)});`).join("");
    await send("Runtime.evaluate", { expression: expr });
    await send("Page.navigate", { url: shot.url });
    for (let i = 0; i < 40; i++) {
      await sleep(250);
      const st = await send("Runtime.evaluate", { expression: "document.readyState", returnByValue: true });
      if (st.result.value === "complete") break;
    }
    await sleep(2600);          // let tables, charts and images settle
    const metrics = await send("Runtime.evaluate", {
      expression: "document.querySelectorAll('canvas').length + ':' + document.body.innerText.length",
      returnByValue: true,
    });
    const png = await send("Page.captureScreenshot", { format: "png", captureBeyondViewport: false });
    fs.writeFileSync(path.join(OUT, shot.name), Buffer.from(png.data, "base64"));
    console.log(shot.name, "->", metrics.result.value);
  }

  ws.close();
  edge.kill();
}

main().catch((e) => { console.error(e); process.exit(1); });
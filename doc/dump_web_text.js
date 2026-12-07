// Dump the rendered text of portal pages (to verify the captures are not empty states).
const { spawn } = require("node:child_process");
const path = require("node:path");

const EDGE = "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe";
const PORT = 9223;
const BASE = "http://127.0.0.1:5174";

const PAGES = [
  ["COACH", "/coach/students"],
  ["ADMIN", "/admin/coaches"],
  ["ADMIN", "/admin/foods"],
  ["ADMIN", "/admin/users"],
  ["ADMIN", "/admin/stats"],
  ["ADMIN", "/admin/body-data"],
  ["ADMIN", "/admin/tags"],
];

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function main() {
  const profile = path.join(process.env.TEMP, "edge-text-profile");
  const edge = spawn(EDGE, [
    "--headless=new", `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`,
    "--no-first-run", "--no-default-browser-check", "--disable-gpu", "--window-size=1440,900", "about:blank",
  ], { stdio: "ignore" });

  let target = null;
  for (let i = 0; i < 40 && !target; i++) {
    await sleep(250);
    try {
      const list = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json();
      target = list.find((t) => t.type === "page" && t.webSocketDebuggerUrl);
    } catch { /* wait */ }
  }
  if (!target) throw new Error("no target");

  const ws = new WebSocket(target.webSocketDebuggerUrl);
  await new Promise((r) => ws.addEventListener("open", r, { once: true }));
  let seq = 0;
  const pending = new Map();
  ws.addEventListener("message", (ev) => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); }
  });
  const send = (method, params = {}) => new Promise((res, rej) => {
    const id = ++seq;
    pending.set(id, (m) => (m.error ? rej(new Error(JSON.stringify(m.error))) : res(m.result)));
    ws.send(JSON.stringify({ id, method, params }));
  });

  await send("Page.enable");
  await send("Runtime.enable");
  for (const [role, route] of PAGES) {
    const token = role === "COACH" ? process.env.TOKEN_COACH : process.env.TOKEN_ADMIN;
    await send("Page.navigate", { url: BASE + "/login" });
    await sleep(900);
    await send("Runtime.evaluate", {
      expression: `localStorage.setItem('bodyplan-role','${role}');
        localStorage.setItem('bodyplan-display-name','${role === "COACH" ? "林教练" : "系统管理员"}');
        localStorage.setItem('bodyplan-token','${token}');`,
    });
    await send("Page.navigate", { url: BASE + route });
    await sleep(3000);
    const r = await send("Runtime.evaluate", {
      expression: "document.body.innerText.replace(/\\n{2,}/g,'\\n').slice(0,520)",
      returnByValue: true,
    });
    console.log("\n=== " + route + " ===\n" + r.result.value);
  }
  ws.close();
  edge.kill();
}

main().catch((e) => { console.error(e); process.exit(1); });
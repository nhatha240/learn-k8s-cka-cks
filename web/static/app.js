// k8s-exam-lab web UI. Polls /api/state; every action goes through the local server, which runs bin/lab.
"use strict";
import { renderMarkdown } from "./md.js";

const TOKEN = document.querySelector('meta[name="lab-token"]').content;
const POLL_MS = 2000;
const LATE_S = 15 * 60;
const EXAM_S = 2 * 3600;
const DOMAINS = {
  "troubleshooting": "Troubleshooting", "cluster-architecture": "Cluster Architecture",
  "services-networking": "Services & Networking", "workloads-scheduling": "Workloads & Scheduling",
  "storage": "Storage", "cluster-setup": "Cluster Setup", "cluster-hardening": "Cluster Hardening",
  "system-hardening": "System Hardening", "microservice-vulnerabilities": "Microservice Vulns",
  "supply-chain-security": "Supply Chain", "monitoring-logging-runtime": "Monitoring & Runtime",
};
const JOB_TITLES = { restart: "Đang làm lại từ đầu: dọn phiên cũ rồi dựng lại cùng đề", exam: "Đang dựng đề thi", practice: "Đang dựng bài luyện", grade: "Đang chấm điểm",
  end: "Đang dọn dẹp phiên", restore: "Đang khôi phục cụm về snapshot sạch" };
const PASS = { cka: 66, cks: 67 };

const $ = (s) => document.querySelector(s);
const el = (tag, attrs = {}, ...kids) => {
  const n = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) {
    if (k === "class") n.className = v; else if (k === "style") Object.assign(n.style, v); else if (k.startsWith("on")) n.addEventListener(k.slice(2), v);
    else if (v !== false && v != null) n.setAttribute(k, v === true ? "" : v);
  }
  for (const k of kids.flat()) if (k != null) n.append(k);
  return n;
};
const domainName = (d) => DOMAINS[d] || d || "";
const fmt = (s) => { const a = Math.abs(s); return `${Math.floor(a / 3600)}:${String(Math.floor(a % 3600 / 60)).padStart(2, "0")}:${String(a % 60).padStart(2, "0")}`; };

/** @type {{state: any, cur: number, exam: string, bank: any[], cache: Map<string,string>, jobSeen: number|null, clockSkew: number}} */
const ui = { state: null, cur: 1, exam: "cka", set: "", bank: [], cache: new Map(), jobSeen: Number(sessionStorage.getItem("jobSeen")) || null, clockSkew: 0 };

async function api(path, body) {
  const opts = { headers: { "X-Lab-Token": TOKEN } };
  if (body) Object.assign(opts, { method: "POST", body: JSON.stringify(body), headers: { ...opts.headers, "Content-Type": "application/json" } });
  const r = await fetch(path, opts);
  const data = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(data.error || `HTTP ${r.status}`);
  return data;
}

function toast(msg, isErr = false) {
  const t = $("#toast");
  t.textContent = msg; t.className = "toast" + (isErr ? " err" : ""); t.hidden = false;
  clearTimeout(toast.h); toast.h = setTimeout(() => { t.hidden = true; }, 4000);
}

async function run(action, extra = {}) {
  try { await api("/api/run", { action, ...extra }); ui.jobSeen = null; await poll(); }
  catch (e) { toast(e.message, true); }
}

// Two-step confirm for destructive buttons: first click arms, second click (within 3s) acts.
function armed(btn, label, fn) {
  if (btn.dataset.armed) { delete btn.dataset.armed; fn(); return; }
  const orig = btn.textContent;
  btn.dataset.armed = "1"; btn.textContent = label;
  setTimeout(() => { if (btn.dataset.armed) { delete btn.dataset.armed; btn.textContent = orig; } }, 3000);
}

/* ---------------- top band ---------------- */
function renderTop() {
  const s = ui.state.session;
  const stats = $("#stats"), ctl = $("#ctl");
  stats.replaceChildren(); ctl.replaceChildren();
  if (!s) {
    $("#eyebrow").textContent = "k8s-exam-lab";
    $("#title").textContent = "Phòng thi Kubernetes";
    $("#lede").hidden = false;
    return;
  }
  $("#lede").hidden = true;
  const exam = (s.exam || "").toUpperCase();
  $("#eyebrow").textContent = s.mode === "exam" ? `Thi thử ${exam} · ${s.set ? `bộ ${s.set}` : `seed ${s.seed ?? "?"}`}` : "Luyện tập";
  $("#title").textContent = s.mode === "exam" ? `${s.tasks.length} bài, 2 tiếng` : (s.tasks[0]?.id || "Bài luyện");
  const flagged = s.tasks.filter((t) => t.flagged).length;
  const max = s.tasks.reduce((a, t) => a + t.weight, 0);
  const got = s.tasks.reduce((a, t) => a + (t.score ? t.score.points : 0), 0);
  stats.append(el("span", {}, el("b", {}, `${flagged}`), "gắn cờ"));
  stats.append(el("span", {}, el("b", {}, s.graded ? `${Math.floor(100 * got / max)}%` : "–"), "điểm"));
  const busy = ui.state.job.running;
  ctl.append(el("button", { type: "button", class: "main", disabled: busy, onclick: () => run("grade") }, s.graded ? "Chấm lại" : "Chấm điểm"));
  ctl.append(el("button", { type: "button", disabled: busy, title: "Dọn phiên này rồi dựng lại đúng đề này từ đầu",
    onclick: (e) => armed(e.currentTarget, "Bấm lần nữa: mất hết bài đang làm", () => run("restart")) }, "Làm lại từ đầu"));
  ctl.append(el("button", { type: "button", disabled: busy, onclick: (e) => armed(e.currentTarget, "Bấm lần nữa để kết thúc", () => run("end")) }, "Kết thúc phiên"));
}

function tickClock() {
  if (!ui.state) return;
  const s = ui.state.session, c = $("#clock");
  const now = Math.floor(Date.now() / 1000) + ui.clockSkew;
  if (!s || !s.deadline) {
    c.textContent = s ? "∞" : fmt(EXAM_S); c.className = "clock idle"; return;
  }
  const left = s.graded && s.graded < s.deadline ? s.deadline - s.graded : s.deadline - now;
  c.textContent = (left < 0 ? "+" : "") + fmt(left);
  c.className = "clock" + (left < 0 ? " over" : left < LATE_S ? " late" : "");
}

/* ---------------- job panel ---------------- */
function renderJob() {
  const j = ui.state.job, box = $("#job");
  const show = j.action && (j.running || ui.jobSeen !== j.started);
  box.hidden = !show;
  if (!show) return;
  box.className = "job" + (j.running ? "" : j.rc === 0 ? " done" : " fail");
  $("#jobTitle").textContent = j.running ? JOB_TITLES[j.action] || "Đang chạy"
    : j.rc === 0 ? "Xong" : `Lỗi (mã ${j.rc}) - xem log bên dưới`;
  $("#jobTime").textContent = j.running ? `${Math.floor((Date.now() / 1000 + ui.clockSkew - j.started) / 60)} phút` : "";
  const log = $("#jobLog"), atEnd = log.scrollTop + log.clientHeight >= log.scrollHeight - 8;
  log.textContent = j.log;
  if (atEnd) log.scrollTop = log.scrollHeight;
  if (!j.running && !box.querySelector(".close")) {
    $(".job-head").append(el("button", { type: "button", class: "close", onclick: () => { ui.jobSeen = j.started; sessionStorage.setItem("jobSeen", String(j.started)); box.querySelector(".close").remove(); renderJob(); } }, "Đóng"));
  }
}

/* ---------------- home: start exam, practice list, history ---------------- */
async function renderHome() {
  if (!ui.bank.length) {
    ui.bank = (await api("/api/bank")).questions;
    const count = (e) => ui.bank.filter((q) => q.exam === e).length;
    $("#bankCka").textContent = `${count("cka")} bài trong ngân hàng`;
    $("#bankCks").textContent = count("cks") ? `${count("cks")} bài trong ngân hàng` : "Đang soạn";
    const doms = [...new Set(ui.bank.map((q) => q.domain))];
    $("#domainFilter").replaceChildren(el("option", { value: "" }, "Tất cả domain"), ...doms.map((d) => el("option", { value: d }, domainName(d))));
    renderPractice();
    renderHistory();
  }
  const busy = ui.state.job.running;
  $("#bExam").disabled = busy || !ui.bank.some((q) => q.exam === ui.exam);
  document.querySelectorAll(".qlist button").forEach((b) => { b.disabled = busy; });
}

function renderPractice() {
  const f = $("#domainFilter").value;
  $("#qlist").replaceChildren(...ui.bank.filter((q) => !f || q.domain === f).map((q) => el("li", {},
    el("div", {}, el("div", { class: "qid" }, q.id), el("div", { class: "qd" }, `${q.exam.toUpperCase()} · ${domainName(q.domain)} · ${q.time}`)),
    el("span", { class: "dots", title: `Độ khó ${q.difficulty}/3`, "aria-label": `Độ khó ${q.difficulty}/3` }, "●".repeat(q.difficulty) + "○".repeat(3 - q.difficulty)),
    el("button", { type: "button", disabled: ui.state?.job.running, onclick: () => run("practice", { id: q.id }) }, "Luyện"))));
}

async function renderHistory() {
  const res = (await api("/api/history")).results;
  $("#history").hidden = !res.length;
  if (!res.length) return;
  const exams = res.filter((r) => r.mode === "exam").sort((a, b) => b.graded - a.graded).slice(0, 8);
  $("#runs").replaceChildren(...(exams.length ? exams : []).map((r) => el("li", {},
    el("span", { class: "pct " + (r.passed ? "pass" : "fail") }, `${r.percent}%`),
    el("span", {}, `${r.exam.toUpperCase()} · seed ${r.seed} · ${new Date(r.graded * 1000).toLocaleDateString("vi-VN")}`),
    el("span", { class: r.passed ? "pass" : "fail" }, r.passed ? "ĐẠT" : "TRƯỢT"))));
  if (!exams.length) $("#runs").append(el("li", {}, el("span", { class: "mute" }, "Chưa có lần thi thử nào.")));
  const agg = {};
  for (const r of res) for (const t of r.tasks) {
    const k = `${r.exam}/${t.domain}`;
    agg[k] = agg[k] || { w: 0, p: 0, exam: r.exam, d: t.domain };
    agg[k].w += t.weight; agg[k].p += t.points;
  }
  $("#bars").replaceChildren(...Object.values(agg).map((a) => {
    const pct = Math.round(100 * a.p / a.w), mark = PASS[a.exam] || 66;
    return el("div", { class: "bar" }, el("span", {}, domainName(a.d)),
      el("span", { class: "track", role: "img", "aria-label": `${pct}%` },
        el("span", { class: "fill" + (pct < mark ? " low" : ""), style: { transform: `scaleX(${pct / 100})` } }),
        el("span", { class: "mark", style: { left: `${mark}%` }, title: `Mức đạt ${mark}%` })),
      el("span", { class: "v" }, `${pct}%`));
  }));
}

/* ---------------- exam room ---------------- */
function sessionKey() { const s = ui.state.session; return `${s.mode}-${s.seed}-${s.created}`; }

function renderSide() {
  const s = ui.state.session;
  $("#side").replaceChildren(...s.tasks.map((t) => {
    const sc = t.score, cls = ["qb", t.flagged && "flag", sc && (sc.ok === sc.checks ? "pass" : "fail")].filter(Boolean).join(" ");
    return el("button", { type: "button", class: cls, "aria-current": String(t.n === ui.cur), onclick: () => { ui.cur = t.n; renderSheet(); renderSide(); } },
      el("span", { class: "n" }, String(t.n)), el("span", { class: "t" }, domainName(t.domain)),
      el("span", { class: "f", "aria-label": t.flagged ? "đã gắn cờ" : null }, "⚑"),
      el("span", { class: "p" }, sc ? `${sc.points}/${t.weight}` : `${t.weight}đ`));
  }));
}

async function cached(kind, n) {
  const key = `${sessionKey()}-${ui.state.session.graded || 0}-${kind}-${n}`;
  if (!ui.cache.has(key)) {
    const d = await api(`/api/${kind}?n=${n}`);
    ui.cache.set(key, kind === "check" ? d.text : d.md);
  }
  return ui.cache.get(key);
}

async function renderSheet() {
  const s = ui.state.session, t = s.tasks.find((x) => x.n === ui.cur) || s.tasks[0];
  if (!t) return;
  ui.cur = t.n;
  const sheet = $("#sheet");
  const meta = el("div", { class: "meta" }, el("span", { class: "tag" }, `${t.weight} điểm`), el("span", { class: "tag" }, domainName(t.domain)),
    el("span", { class: "tag" }, `~${t.time}`), t.context !== "lab-main" ? el("span", { class: "tag hot" }, `context ${t.context}`) : null,
    t.id ? el("span", { class: "tag" }, t.id) : null);
  const body = el("div", { class: "md" });
  try { body.innerHTML = renderMarkdown(await cached("task", t.n)); } // renderMarkdown escapes all input
  catch (e) { body.textContent = `Không tải được đề: ${e.message}`; }
  const acts = el("div", { class: "acts" },
    el("button", { type: "button", disabled: t.n === 1, onclick: () => go(t.n - 1) }, "← Bài trước"),
    el("button", { type: "button", onclick: () => flag(t.n) }, t.flagged ? "Bỏ cờ" : "Gắn cờ ⚑"),
    el("span", { class: "sp" }),
    el("button", { type: "button", disabled: t.n === s.tasks.length, onclick: () => go(t.n + 1) }, "Bài sau →"));
  const parts = [el("h2", {}, `Bài ${t.n}`), meta, body, acts];
  if (s.graded) parts.push(await gradePanel(t), await solutionPanel(t));
  else parts.push(el("div", { class: "panel sol-gate" }, el("p", {}, "Lời giải mở sau khi chấm điểm, giống cách luyện trên killer.sh.")));
  if (ui.cur === t.n) sheet.replaceChildren(...parts);
}

async function gradePanel(t) {
  const text = await cached("check", t.n).catch(() => "");
  const items = text.split("\n").map((l) => l.trim()).filter((l) => /^[✓✗]/.test(l))
    .map((l) => el("li", { class: l.startsWith("✓") ? "y" : "x" }, l.slice(1).trim()));
  const sc = t.score;
  return el("div", { class: "panel" }, el("h3", {}, sc ? `Kết quả: ${sc.ok}/${sc.checks} tiêu chí · ${sc.points}/${t.weight} điểm` : "Kết quả"),
    items.length ? el("ul", { class: "checks" }, items) : el("pre", {}, text || "Không có output."));
}

async function solutionPanel(t) {
  const box = el("div", { class: "panel" });
  const show = async () => {
    try { const md = el("div", { class: "md" }); md.innerHTML = renderMarkdown((await cached("solution", t.n)).replace(/^# Solution\s*\n/, "")); box.replaceChildren(el("h3", {}, "Lời giải"), md); }
    catch (e) { toast(e.message, true); }
  };
  box.append(el("div", { class: "sol-gate" }, el("p", {}, "Tự sửa lại trên terminal trước, rồi mới xem lời giải."),
    el("button", { type: "button", onclick: show }, "Xem lời giải")));
  return box;
}

function go(n) { ui.cur = n; renderSide(); renderSheet(); $("#sheet").scrollTop = 0; }
async function flag(n) {
  try { await api("/api/flag", { n }); await poll(); renderSheet(); } catch (e) { toast(e.message, true); }
}

function renderTerminal() {
  const url = ui.state.terminal, f = $("#term");
  $("#termOff").hidden = !!url; f.hidden = !url;
  if (url && f.getAttribute("src") !== url) { f.src = url; $("#termPop").href = url; }
}

/* ---------------- main loop ---------------- */
let lastKey = "";
async function poll() {
  try { ui.state = await api("/api/state"); }
  catch (e) { toast(`Mất kết nối tới lab web: ${e.message}`, true); return; }
  ui.clockSkew = ui.state.now - Math.floor(Date.now() / 1000);
  const s = ui.state.session;
  $("#top").classList.toggle("compact", !!s);
  $("#home").hidden = !!s; $("#exam").hidden = !s; $("#history").hidden = !!s || $("#history").hidden;
  renderTop(); renderJob(); tickClock();
  document.documentElement.style.setProperty("--top-h", `${$("#top").offsetHeight + ($("#job").hidden ? 0 : $("#job").offsetHeight)}px`);
  if (!s) { lastKey = ""; ui.bank.length ? renderHome() : await renderHome(); return; }
  const key = `${sessionKey()}-${s.graded || 0}-${s.tasks.map((t) => `${t.flagged}${t.score?.points}`).join()}`;
  if (key !== lastKey) {
    if (!lastKey.startsWith(sessionKey())) ui.cur = 1;
    if (!lastKey.startsWith(sessionKey())) loadNotes();
    lastKey = key; renderSide(); renderSheet(); renderTerminal();
  }
}

document.addEventListener("click", (e) => {
  const c = e.target.closest("[data-copy]");
  if (c) {
    navigator.clipboard.writeText(c.parentElement.querySelector("pre").textContent)
      .then(() => { c.textContent = "Đã copy"; setTimeout(() => { c.textContent = "Copy"; }, 1400); })
      .catch(() => toast("Không copy được, hãy bôi đen rồi copy", true));
  }
  const opt = e.target.closest(".set-opt");
  if (opt) {
    ui.set = opt.dataset.set;
    document.querySelectorAll(".set-opt").forEach((b) => b.setAttribute("aria-pressed", String(b === opt)));
    $("#seedBox").hidden = !!ui.set;
  }
  const card = e.target.closest(".exam-card");
  if (card) { ui.exam = card.dataset.exam; document.querySelectorAll(".exam-card").forEach((b) => b.setAttribute("aria-pressed", String(b === card))); renderHome(); }
});
$("#bExam").addEventListener("click", () => {
  const seed = $("#seed").value.trim();
  if (seed && !/^\d{1,6}$/.test(seed)) { toast("Seed phải là số (tối đa 6 chữ số)", true); return; }
  run("exam", ui.set ? { exam: ui.exam, set: ui.set } : { exam: ui.exam, seed });
});

// Notepad (like the exam's): kept per session in this browser only, never sent anywhere
function notesKey() { return ui.state?.session ? `lab-notes-${sessionKey()}` : null; }
$("#notepad").addEventListener("input", () => { const k = notesKey(); if (k) localStorage.setItem(k, $("#notepad").value); });
function loadNotes() { const k = notesKey(); $("#notepad").value = (k && localStorage.getItem(k)) || ""; }
$("#domainFilter").addEventListener("change", renderPractice);

poll();
setInterval(poll, POLL_MS);
setInterval(tickClock, 1000);

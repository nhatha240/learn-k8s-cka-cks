// Minimal Markdown renderer for task.md / solution.md (headings, lists, tables, fences, `code`, **bold**).
// Escapes every character of input first, so the output only contains tags generated here.
"use strict";

const esc = (s) => s.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);

function inline(s) {
  const parts = esc(s).split(/(`[^`]+`)/g);
  return parts
    .map((p) => (p.startsWith("`") && p.endsWith("`") && p.length > 1
      ? `<code>${p.slice(1, -1)}</code>`
      : p.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>")))
    .join("");
}

function table(rows) {
  const cells = (r) => r.replace(/^\||\|$/g, "").split("|").map((c) => c.trim());
  const [head, , ...body] = rows;
  const th = cells(head).map((c) => `<th>${inline(c)}</th>`).join("");
  const tb = body.map((r) => `<tr>${cells(r).map((c) => `<td>${inline(c)}</td>`).join("")}</tr>`).join("");
  return `<div class="tbl"><table><thead><tr>${th}</tr></thead><tbody>${tb}</tbody></table></div>`;
}

export function renderMarkdown(src) {
  const lines = src.replace(/\r/g, "").split("\n");
  const out = [];
  let i = 0;
  while (i < lines.length) {
    const l = lines[i];
    if (/^```/.test(l)) {
      const lang = l.slice(3).trim();
      const buf = [];
      i++;
      while (i < lines.length && !/^```/.test(lines[i])) buf.push(lines[i++]);
      i++;
      out.push(`<div class="code"><button type="button" class="copy" data-copy>Copy</button><pre data-lang="${esc(lang)}"><code>${esc(buf.join("\n"))}</code></pre></div>`);
      continue;
    }
    if (/^#{1,4} /.test(l)) {
      const lvl = Math.min(l.match(/^#+/)[0].length + 2, 5);
      out.push(`<h${lvl}>${inline(l.replace(/^#+ /, ""))}</h${lvl}>`);
      i++;
      continue;
    }
    if (/^\|/.test(l)) {
      const rows = [];
      while (i < lines.length && /^\|/.test(lines[i])) rows.push(lines[i++]);
      out.push(rows.length >= 2 ? table(rows) : `<p>${inline(rows[0])}</p>`);
      continue;
    }
    const li = l.match(/^(\s*)([-*]|\d+\.) /);
    if (li) {
      const ordered = /\d/.test(li[2]);
      const items = [];
      while (i < lines.length) {
        const m = lines[i].match(/^(\s*)([-*]|\d+\.) (.*)$/);
        if (m) { items.push(inline(m[3])); i++; continue; }
        if (/^\s{2,}\S/.test(lines[i]) && items.length) { items[items.length - 1] += " " + inline(lines[i].trim()); i++; continue; }
        break;
      }
      const tag = ordered ? "ol" : "ul";
      out.push(`<${tag}>${items.map((t) => `<li>${t}</li>`).join("")}</${tag}>`);
      continue;
    }
    if (!l.trim()) { i++; continue; }
    const para = [];
    while (i < lines.length && lines[i].trim() && !/^(```|#{1,4} |\||\s*([-*]|\d+\.) )/.test(lines[i])) para.push(lines[i++]);
    out.push(`<p>${inline(para.join(" "))}</p>`);
  }
  return out.join("\n");
}

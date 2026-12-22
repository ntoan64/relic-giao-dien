const NGON_NGU = (() => { try { return localStorage.getItem("relic_ngon_ngu") || "vi"; } catch { return "vi"; } })();
const laEN = NGON_NGU === "en" && typeof DICH_EN === "object";
const dich = (s) => (laEN && typeof s === "string" ? DICH_EN[s.trim()] ?? s : s);
const dichTin = (s) => (laEN && typeof s === "string" && typeof MAU_TIN_EN !== "undefined" ? MAU_TIN_EN.reduce((x, [r, t]) => x.replace(r, t), DICH_EN[s.trim()] ?? s) : s);

if (laEN) {
  document.documentElement.lang = "en";
  const THUOC_TINH = ["placeholder", "aria-label", "title"];
  const doiNut = (n) => {
    const BO = ".bong, .hd-tin, [data-khong-dich]";
    if (n.nodeType === 3) {
      if (n.parentElement?.closest(BO)) return;
      const goc = n.nodeValue, t = goc.trim();
      if (t && DICH_EN[t] && DICH_EN[t] !== t) n.nodeValue = goc.replace(t, DICH_EN[t]);
      return;
    }
    if (n.nodeType !== 1 || n.closest?.(BO)) return;
    for (const a of THUOC_TINH) { const v = n.getAttribute?.(a); if (v && DICH_EN[v.trim()] && DICH_EN[v.trim()] !== v.trim()) n.setAttribute(a, DICH_EN[v.trim()]); }
    for (const c of n.childNodes) doiNut(c);
  };
  const chay = () => doiNut(document.body);
  new MutationObserver((ds) => { for (const d of ds) { if (d.type === "characterData") doiNut(d.target); else d.addedNodes.forEach(doiNut); } })
    .observe(document.documentElement, { childList: true, subtree: true, characterData: true });
  document.readyState === "loading" ? document.addEventListener("DOMContentLoaded", chay) : chay();
  const aGoc = window.alert.bind(window), cGoc = window.confirm.bind(window);
  window.alert = (s) => aGoc(dich(s)); window.confirm = (s) => cGoc(dich(s));
}

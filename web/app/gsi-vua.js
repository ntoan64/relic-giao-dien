(() => {
  const CHON = 'iframe[src*="accounts.google.com/gsi/button"]';
  const hopCua = (f) => f.closest("[data-gsi-vua]") ?? f.closest("flt-platform-view");
  const vua = (f) => {
    const hop = hopCua(f);
    if (!hop) return;
    const h = hop.getBoundingClientRect();
    f.style.transform = "none";
    const r = f.getBoundingClientRect();
    if (!h.width || !h.height || !r.width || !r.height) return;
    f.style.transformOrigin = "0 0";
    f.style.transform = `translate(${h.left - r.left}px, ${h.top - r.top}px) scale(${h.width / r.width}, ${h.height / r.height})`;
  };
  const tatCa = () => document.querySelectorAll(CHON).forEach(vua);
  let hen = 0;
  const sau = () => { cancelAnimationFrame(hen); hen = requestAnimationFrame(tatCa); };
  const doiCo = new ResizeObserver(sau), daTheo = new WeakSet();
  const theo = () => {
    for (const f of document.querySelectorAll(CHON)) {
      if (daTheo.has(f)) continue;
      daTheo.add(f); doiCo.observe(f);
      const hop = hopCua(f);
      if (hop) doiCo.observe(hop);
    }
    sau();
  };
  new MutationObserver(theo).observe(document.documentElement, { childList: true, subtree: true });
  addEventListener("resize", sau);
  window.vuaNutGoogle = theo;
})();

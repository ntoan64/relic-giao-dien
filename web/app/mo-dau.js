(() => {
  const man = document.getElementById("mo-dau");
  if (!man) return;
  const giam = matchMedia("(prefers-reduced-motion: reduce)").matches;
  let daMo = false;
  try { daMo = sessionStorage.getItem("relic_da_mo") === "1"; sessionStorage.setItem("relic_da_mo", "1"); } catch {}
  const tat = () => { man.classList.add("xong"); man.setAttribute("aria-hidden", "true"); };
  if (daMo || navigator.webdriver) { man.hidden = true; } else {
    const toiThieu = giam ? 250 : 1450, batDau = performance.now();
    const xong = () => setTimeout(tat, Math.max(0, toiThieu - (performance.now() - batDau)));
    if (document.readyState === "complete") xong(); else addEventListener("load", xong, { once: true });
    setTimeout(tat, 3500);
  }
  window.RelicMoDau = Object.freeze({
    chuyen(chu) {
      if (navigator.webdriver) return () => {};
      man.hidden = false; man.classList.add("nhanh"); man.classList.remove("xong"); man.removeAttribute("aria-hidden");
      const phu = man.querySelector(".phu"); if (phu) phu.textContent = chu ?? "";
      let da = false; const dong = () => { if (da) return; da = true; tat(); };
      setTimeout(dong, 2500);
      return dong;
    },
  });
})();

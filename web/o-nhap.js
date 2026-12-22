(() => {
  if (window.__oNhap) return;
  window.__oNhap = true;
  const EN = () => (document.documentElement.lang || "").startsWith("en");
  const nhanCua = (o) => {
    const l = o.id && document.querySelector(`label[for="${CSS.escape(o.id)}"]`);
    return ((l && [...l.childNodes].filter((n) => n.nodeType === 3).map((n) => n.textContent).join(" ")) || o.placeholder || o.getAttribute("aria-label") || "").replace(/\s+/g, " ").replace(/\(.*\)/, "").trim();
  };
  const chuLoi = (o) => {
    const v = o.validity, en = EN(), nhan = nhanCua(o), thuong = nhan.charAt(0).toLowerCase() + nhan.slice(1);
    if (o.type === "checkbox") return en ? "Tick this box to continue." : "Đánh dấu ô này để tiếp tục.";
    if (v.valueMissing) return en ? (/^(re-?)?enter\b/i.test(nhan) ? `${nhan}.` : nhan ? `Enter your ${thuong}.` : "Fill in this field.") : (/^nhập\b/i.test(nhan) ? `${nhan}.` : nhan ? `Điền ${thuong}.` : "Điền ô này.");
    if (v.typeMismatch && o.type === "email") return en ? "Check the email, e.g. name@gmail.com." : "Email chưa đúng, ví dụ ten@gmail.com.";
    if (v.tooShort) return en ? `Use at least ${o.minLength} characters.` : `Cần ít nhất ${o.minLength} ký tự.`;
    if (v.patternMismatch && o.title) return o.title;
    return en ? "Check this field." : "Xem lại ô này.";
  };
  const xoa = (o) => {
    if (!o.__loi) return;
    o.__loi.remove(); o.__loi = null;
    o.removeAttribute("aria-invalid"); o.removeAttribute("aria-describedby"); o.style.borderColor = o.__vienCu ?? "";
  };
  let dangBao = false;
  document.addEventListener("invalid", (ev) => {
    const o = ev.target;
    ev.preventDefault();
    if (dangBao) return;
    dangBao = true; setTimeout(() => { dangBao = false; });
    o.form?.querySelectorAll("[aria-invalid='true']").forEach(xoa);
    const p = document.createElement("p"), sau = o.closest(".o-mk") ?? o;
    p.id = `loi-${Math.random().toString(36).slice(2, 8)}`; p.setAttribute("role", "alert"); p.textContent = chuLoi(o);
    Object.assign(p.style, { color: "#E5484D", fontSize: "13px", margin: "6px 2px 0", lineHeight: "1.4" });
    sau.after(p);
    o.__loi = p; o.__vienCu = o.style.borderColor; o.style.borderColor = "#E5484D";
    o.setAttribute("aria-invalid", "true"); o.setAttribute("aria-describedby", p.id);
    o.focus({ preventScroll: false });
  }, true);
  const bo = (ev) => { const o = ev.target; if (o?.__loi && o.checkValidity()) xoa(o); };
  document.addEventListener("input", bo, true);
  document.addEventListener("change", bo, true);
  document.addEventListener("submit", (ev) => ev.target.querySelectorAll?.("[aria-invalid='true']").forEach(xoa), true);
})();

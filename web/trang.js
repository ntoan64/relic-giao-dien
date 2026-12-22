  try { const gt = new URLSearchParams(location.search).get("gt"); if (/^[a-z2-9]{6}$/.test(gt ?? "")) localStorage.setItem("relic_gt", gt); } catch {}
  const EN = document.documentElement.lang === "en";
  const T = EN ? {
    khongThay: 'Nothing found. Try "record", "price", "reminder".', bamThu: "Try the two buttons on the device",
    listen: "Record: recording the meeting…", action: "Action: Relic is listening to you…", dangGui: "Sending…",
    daDat: (ma) => `Reservation #${ma} received. Relic will contact you to confirm soon. Thank you!`,
    loiMang: "Network error, please try again.", camOn: "Thank you. Relic will be in touch soon.", loi: "Please check your details and try again.",
  } : {
    khongThay: 'Không thấy. Thử "ghi âm", "giá", "nhắc việc".', bamThu: "Bấm thử hai nút trên máy",
    listen: "Record: đang ghi cuộc họp…", action: "Action: Relic đang nghe bạn nói…", dangGui: "Đang gửi…",
    daDat: (ma) => `Đã nhận giữ chỗ #${ma}. Relic sẽ gọi bạn xác nhận sớm. Cảm ơn bạn!`,
    loiMang: "Lỗi mạng, bạn thử lại nha.", camOn: "Cảm ơn bạn. Relic sẽ liên hệ sớm.", loi: null,
  };
  const qs = new IntersectionObserver((ds) => ds.forEach((d) => { if (d.isIntersecting) { d.target.classList.add("da"); qs.unobserve(d.target); } }), { threshold: 0.15 });
  document.querySelectorAll(".hien, .ud").forEach((el, i) => { if (el.closest(".hero")) el.style.transitionDelay = i * 0.08 + "s"; qs.observe(el); });
  const song = document.getElementById("song");
  if (song) for (let i = 0; i < 48; i++) { const v = document.createElement("i"); v.style.setProperty("--h", 6 + Math.round(Math.abs(Math.sin(i * 0.7)) * 20) + "px"); v.style.animationDelay = (i % 12) * -0.13 + "s"; song.append(v); }
  const cacMuc = document.querySelectorAll(".muc"), laPC = matchMedia("(hover:hover) and (min-width:801px)");
  const dong = (tru) => cacMuc.forEach((m) => { if (m !== tru) { m.classList.remove("mo-ra"); m.querySelector("button").setAttribute("aria-expanded", "false"); } });
  cacMuc.forEach((m) => {
    const b = m.querySelector("button"), dat = (mo) => { dong(m); m.classList.toggle("mo-ra", mo); b.setAttribute("aria-expanded", mo); };
    b.addEventListener("click", () => dat(!m.classList.contains("mo-ra")));
    m.addEventListener("mouseenter", () => laPC.matches && dat(true));
    m.addEventListener("mouseleave", () => laPC.matches && dat(false));
  });
  const menu = document.querySelector(".menu"), nutMenu = document.getElementById("nut-menu");
  nutMenu.addEventListener("click", () => nutMenu.setAttribute("aria-expanded", menu.classList.toggle("mo")));
  document.querySelectorAll(".menu a").forEach((a) => a.addEventListener("click", () => { menu.classList.remove("mo"); dong(); }));
  addEventListener("keydown", (e) => e.key === "Escape" && dong());
  const ghiMay = document.getElementById("may-ghi");
  document.querySelectorAll(".vong").forEach((v) => v.addEventListener("click", () => {
    const dang = v.classList.toggle("chay");
    document.querySelectorAll(".vong").forEach((k) => k !== v && k.classList.remove("chay"));
    ghiMay.textContent = !dang ? T.bamThu : v.dataset.cheDo === "listen" ? T.listen : T.action;
  }));
  let sl = 0;
  try { sl = Math.max(0, Math.min(10, parseInt(localStorage.getItem("relic_gio")) || 0)); } catch {}
  const gio = document.getElementById("gio"), man = document.getElementById("man");
  const veGio = () => {
    try { localStorage.setItem("relic_gio", sl); } catch {}
    document.getElementById("so-gio").hidden = !sl; document.getElementById("so-gio").textContent = sl;
    document.getElementById("sl").textContent = sl;
    document.getElementById("gio-trong").hidden = !!sl; document.getElementById("gio-co").hidden = !sl;
  };
  const moGio = (mo) => { gio.classList.toggle("mo", mo); gio.setAttribute("aria-hidden", !mo); man.hidden = !mo; };
  document.getElementById("nut-gio").onclick = () => moGio(true);
  document.getElementById("dong-gio").onclick = man.onclick = document.getElementById("xem-may").onclick = () => moGio(false);
  const nutGiu = document.getElementById("them-gio");
  if (nutGiu) nutGiu.onclick = () => { sl = Math.min(10, sl + 1); veGio(); moGio(true); };
  document.querySelectorAll(".cong-cu a.nut").forEach((a) => a.onclick = (e) => { e.preventDefault(); sl = Math.max(1, sl); veGio(); moGio(true); });
  document.getElementById("them").onclick = () => { sl = Math.min(10, sl + 1); veGio(); };
  document.getElementById("bot").onclick = () => { sl = Math.max(0, sl - 1); veGio(); };
  addEventListener("keydown", (e) => e.key === "Escape" && moGio(false));
  veGio();
  document.getElementById("form-dh").addEventListener("submit", async (e) => {
    e.preventDefault();
    const f = e.target, kq = document.getElementById("dh-kq"), nut = f.querySelector("button.nut");
    nut.disabled = true; kq.textContent = T.dangGui;
    try {
      const r = await fetch("/api/dat-hang", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ ...Object.fromEntries(new FormData(f)), hang: [{ ma: "may-relic", sl }] }) });
      const d = await r.json();
      if (r.ok) { f.reset(); sl = 0; veGio(); document.getElementById("gio-trong").textContent = T.daDat(d.ma); }
      else kq.textContent = T.loi ?? d.loi;
    } catch { kq.textContent = T.loiMang; }
    nut.disabled = false;
  });
  const formDk = document.getElementById("form-dk");
  document.querySelectorAll("a[data-goi]").forEach((a) => { const u = new URL(a.href, location.href); u.searchParams.set("goi", a.dataset.goi); a.href = u.pathname + u.search + u.hash; });
  const goiChon = new URLSearchParams(location.search).get("goi");
  const oGoi = goiChon && formDk?.querySelector(`input[name="goi"][value="${CSS.escape(goiChon)}"]`);
  if (oGoi) oGoi.checked = true;
  document.querySelectorAll(".menu a, .tha a").forEach((a) => { if (new URL(a.href).pathname === location.pathname.replace(/\.html$/, "")) { a.setAttribute("aria-current", "page"); a.closest(".muc")?.classList.add("dang-xem"); } });
  formDk?.addEventListener("submit", async (e) => {
    e.preventDefault();
    const f = e.target, kq = document.getElementById("dk-kq"), nut = f.querySelector("button");
    nut.disabled = true; kq.textContent = T.dangGui;
    try {
      const r = await fetch("/api/dang-ky", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(Object.fromEntries(new FormData(f))) });
      const d = await r.json();
      kq.textContent = r.ok ? T.camOn : (T.loi ?? d.loi);
      if (r.ok) f.reset();
    } catch { kq.textContent = T.loiMang; }
    nut.disabled = false;
  });

(() => {
  if (location.pathname.startsWith("/app")) return;
  const EN = document.documentElement.lang === "en";
  const T = EN
    ? { nut: "Ask Relic", chao: "Hi! Ask me anything about Relic: the device, pricing, privacy…", goi: ["What does Relic do?", "Is my data private?", "How much is it?"],
        dap: ["Relic records your meetings, writes the notes, finds who owns which task and reminds you before the deadline. Tap ▶︎ to hear the exact moment it was said.", "Yes. Relic only records when you press, encrypts your data with your own key, logs which AI read it, and you can delete everything any time.", "Relic works with the Relic device: every device includes Pro on activation, then the Owner plan (300 minutes a month), Pro or Ultra. Pricing will be announced at launch. Reserving is free."], o: "Type your question", gui: "Send", loi: "Network error, please try again.", dang: "Relic is thinking…" }
    : { nut: "Hỏi Relic", chao: "Chào bạn! Hỏi gì về Relic cũng được: máy, giá, bảo mật…", goi: ["Relic làm được gì?", "Dữ liệu có riêng tư không?", "Giá bao nhiêu?"],
        dap: ["Relic ghi cuộc họp, viết biên bản, tìm ai nhận việc gì và nhắc trước hạn. Bấm ▶︎ là nghe lại đúng câu đã nói.", "Có. Relic chỉ ghi khi bạn bấm, mã hoá dữ liệu bằng khoá riêng của bạn, ghi lại AI nào đã đọc, và bạn xoá được mọi thứ bất cứ lúc nào.", "Relic dùng kèm máy Relic: mua máy được tặng Pro khi kích hoạt, sau đó về gói Chủ thẻ (300 phút/tháng) hoặc nâng Pro, Ultra. Giá công bố khi mở bán. Giữ chỗ miễn phí."], o: "Nhập câu hỏi", gui: "Gửi", loi: "Lỗi mạng, bạn thử lại nha.", dang: "Relic đang nghĩ…" };
  const TRANG = EN
    ? { "/may-relic": "Relic card", "/relic-ai": "Relic AI", "/ung-dung": "App", "/bang-gia": "Pricing", "/ket-noi-ai": "Connect an AI", "/ho-tro": "Support", "/dang-ky": "Sign up", "/app/?xem-thu": "Try the app", "/app/": "Open Relic" }
    : { "/may-relic": "Máy Relic", "/relic-ai": "Relic AI", "/ung-dung": "Ứng dụng", "/bang-gia": "Bảng giá", "/ket-noi-ai": "Kết nối AI", "/ho-tro": "Hỗ trợ", "/dang-ky": "Đăng ký", "/app/?xem-thu": "Xem thử app", "/app/": "Mở Relic" };
  const DUONG = /(?:\/en)?\/(?:app\/\?xem-thu|app\/|may-relic|relic-ai|ung-dung|bang-gia|ket-noi-ai|ho-tro|dang-ky)(?![\w\/-])/g;
  const ghiTra = (p, chu) => {
    p.textContent = ""; let i = 0;
    for (const m of String(chu).matchAll(DUONG)) {
      p.append(chu.slice(i, m.index));
      const a = document.createElement("a"); a.href = m[0]; a.textContent = TRANG[m[0].replace(/^\/en/, "")] ?? m[0]; p.append(a); i = m.index + m[0].length;
    }
    p.append(chu.slice(i));
  };
  const goc = document.createElement("div");
  goc.className = "bong-chat";
  goc.innerHTML = `<button class="bc-nut" aria-expanded="false" aria-controls="bc-khung"><svg class="bc-logo" viewBox="0 0 36 16" aria-hidden="true"><circle cx="7" cy="8" r="5.5" fill="none" stroke="#3B6BFF" stroke-width="2.5"/><rect x="15" y="7" width="6" height="2" rx="1" fill="#2BD46B"/><circle cx="29" cy="8" r="5.5" fill="none" stroke="#FF8A1F" stroke-width="2.5"/></svg><span>${T.nut}</span></button>
    <div class="bc-khung" id="bc-khung" role="dialog" hidden aria-label="${T.nut}">
      <div class="bc-dau"><b>relic.</b><span>${EN ? "AI assistant" : "Trợ lý AI"}</span><button type="button" class="bc-dong" aria-label="Đóng">×</button></div>
      <div class="bc-tin" role="log" aria-live="polite"></div>
      <div class="bc-goi"></div>
      <form class="bc-form"><input maxlength="500" placeholder="${T.o}" aria-label="${T.o}" autocomplete="off"><button>${T.gui}</button></form>
    </div>`;
  document.body.append(goc);
  let cho = 0;
  const xem = () => {
    cho = 0;
    const n = goc.querySelector(".bc-nut").getBoundingClientRect();
    const de = [...document.querySelectorAll(".hero-dt, .hero-hinh > img, #ud-kq, .ba-luoi .dt")].some((el) => { const r = el.getBoundingClientRect(); return r.left < n.right && n.left < r.right && r.top < n.bottom && n.top < r.bottom; });
    goc.classList.toggle("nhuong", de && goc.querySelector(".bc-khung").hidden);
  };
  const henXem = () => { cho ||= requestAnimationFrame(xem); };
  addEventListener("scroll", henXem, { passive: true }); addEventListener("resize", henXem);
  new MutationObserver(henXem).observe(document.body, { attributes: true, attributeFilter: ["class"] });
  setTimeout(xem, 0);
  const $b = (s) => goc.querySelector(s), tin = $b(".bc-tin"), lichSu = [];
  const them = (chu, ai) => { const p = document.createElement("p"); p.className = ai ? "bc-ai" : "bc-ban"; p.textContent = chu; tin.append(p); tin.scrollTop = tin.scrollHeight; return p; };
  const mo = (bat) => { $b(".bc-khung").hidden = !bat; xem(); $b(".bc-nut").setAttribute("aria-expanded", bat); if (bat) { if (!tin.childElementCount) them(T.chao, true); $b("input").focus(); } };
  $b(".bc-nut").onclick = () => mo($b(".bc-khung").hidden);
  $b(".bc-dong").onclick = () => mo(false);
  async function hoi(cau) {
    cau = cau.trim(); if (!cau) return;
    them(cau, false); $b(".bc-goi").hidden = true;
    const cho = them(T.dang, true); cho.classList.add("bc-cho");
    try {
      const r = await fetch("/api/hoi-gioi-thieu", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ cau, en: EN, lich_su: lichSu.slice(-4) }) });
      const d = await r.json();
      cho.classList.remove("bc-cho"); ghiTra(cho, d.tra_loi ?? d.loi ?? T.loi);
      if (d.tra_loi) lichSu.push({ chu: cau }, { chu: d.tra_loi, ai: true });
    } catch { cho.classList.remove("bc-cho"); cho.textContent = T.loi; }
  }
  T.goi.forEach((g, i) => { const b = document.createElement("button"); b.type = "button"; b.textContent = g; b.onclick = () => { $b(".bc-goi").hidden = true; them(g, false); them(T.dap[i], true); lichSu.push({ chu: g }, { chu: T.dap[i], ai: true }); }; $b(".bc-goi").append(b); });
  $b(".bc-form").onsubmit = (e) => { e.preventDefault(); const o = $b("input"); hoi(o.value); o.value = ""; };
})();

(() => {
  const en = document.documentElement.lang === "en";
  const T = en ? {
    kv: "Set your shopping region", kvMo: "Tell us where you are so we can show the right shipping and delivery time.", qg: "Country / region", vn: "Vietnam", khac: "Other country", ok: "Confirm",
    ngoai: "Relic currently ships within Vietnam only. Leave your email on the sign-up page and we will tell you when we ship to your country.",
    ck: "About cookies", ckMo: "Relic only uses what the site needs to work: sign-in, cart, language. No advertising or tracking cookies.", ckThietYeu: "Essential (always on)", ckDoLuong: "Anonymous usage stats (currently not used)",
    ckMot: "Only essential cookies, no ads.", chiTiet: "Details", dongY: "OK",
    tatCa: "Accept all", chiThietYeu: "Essential only", tuyChon: "Manage choices", luu: "Save choices", csach: "Privacy policy", doiKv: "Change region",
  } : {
    kv: "Thiết lập khu vực mua hàng", kvMo: "Cho Relic biết bạn ở đâu để hiện đúng phí giao và thời gian nhận hàng.", qg: "Quốc gia / Khu vực", vn: "Việt Nam", khac: "Quốc gia khác", ok: "Xác nhận",
    ngoai: "Relic hiện chỉ giao hàng trong Việt Nam. Để lại email ở trang Đăng ký, Relic sẽ báo bạn khi giao được tới nước bạn.",
    ck: "Về cookie", ckMo: "Relic chỉ dùng những gì cần để trang chạy được: đăng nhập, giỏ hàng, ngôn ngữ. Không có cookie quảng cáo hay theo dõi.", ckThietYeu: "Thiết yếu (luôn bật)", ckDoLuong: "Thống kê lượt dùng ẩn danh (hiện chưa dùng)",
    ckMot: "Chỉ dùng cookie cần thiết, không quảng cáo.", chiTiet: "Chi tiết", dongY: "Đồng ý",
    tatCa: "Chấp nhận tất cả", chiThietYeu: "Chỉ thiết yếu", tuyChon: "Quản lý tuỳ chọn", luu: "Lưu lựa chọn", csach: "Chính sách bảo mật", doiKv: "Đổi khu vực",
  };
  const doc = (k) => { try { return localStorage.getItem(k); } catch { return null; } };
  const ghi = (k, v) => { try { localStorage.setItem(k, v); } catch {} };
  const tao = (tag, cls, chu) => { const e = document.createElement(tag); if (cls) e.className = cls; if (chu) e.textContent = chu; return e; };

  function apKhuVuc() {
    const gio = document.getElementById("form-dh");
    if (!gio) return;
    let bao = document.getElementById("kv-bao");
    if (en) {
      if (!bao) { bao = tao("p", "kv-bao", T.ngoai); bao.id = "kv-bao"; gio.prepend(bao); }
    } else bao?.remove();
  }

  function hoiCookie() {
    if (doc("relic_cookie")) return;
    const thanh = tao("div", "ck-thanh"); thanh.setAttribute("role", "region"); thanh.setAttribute("aria-label", T.ck);
    const chu = tao("p", "ck-chu", T.ckMot); const lk = tao("a", "", T.chiTiet); lk.setAttribute("aria-label", T.csach); lk.href = "/chinh-sach-bao-mat"; chu.append(lk);
    const luu = (dl) => { ghi("relic_cookie", JSON.stringify({ do_luong: dl, luc: Date.now() })); thanh.remove(); document.body.classList.remove("co-cookie"); };
    const n2 = tao("button", "nut vien", T.chiThietYeu); n2.type = "button"; n2.onclick = () => luu(false);
    const n1 = tao("button", "nut", T.dongY); n1.type = "button"; n1.onclick = () => luu(true);
    const nut = tao("div", "ck-nut"); nut.append(n2, n1); thanh.append(chu, nut); document.body.append(thanh); document.body.classList.add("co-cookie");
  }

  function goiYNgonNgu() {
    const trang = en ? "en" : "vi", tb = (navigator.language || "").toLowerCase().startsWith("vi") ? "vi" : "en";
    if (doc("relic_ngon_ngu") || tb === trang) return;
    const lk = document.querySelector(`link[rel=alternate][hreflang=${tb}]`); if (!lk) return;
    const thanh = tao("div", "nn-thanh"); thanh.setAttribute("role", "region"); thanh.setAttribute("aria-label", tb === "en" ? "Language" : "Ngôn ngữ");
    thanh.lang = tb;
    const a = tao("a", "nut vien", tb === "en" ? "English" : "Tiếng Việt"); a.href = new URL(lk.href).pathname; a.onclick = () => ghi("relic_ngon_ngu", tb);
    const x = tao("button", "nn-dong", "×"); x.type = "button"; x.setAttribute("aria-label", tb === "en" ? "Close" : "Đóng"); x.onclick = () => { ghi("relic_ngon_ngu", trang); thanh.remove(); };
    thanh.append(tao("span", "", tb === "en" ? "View this page in English?" : "Xem trang này bằng tiếng Việt?"), a, x);
    document.body.prepend(thanh);
  }


  function hoiKhuVuc() {
    const nen = tao("div", "kv-nen"), hop = tao("div", "kv-hop");
    hop.setAttribute("role", "dialog"); hop.setAttribute("aria-modal", "true"); hop.setAttribute("aria-labelledby", "kv-tieu");
    const h = tao("h2", "", "Chọn ngôn ngữ · Choose language"); h.id = "kv-tieu";
    const chon = (nn) => {
      ghi("relic_ngon_ngu", nn);
      const lk = document.querySelector(`link[rel=alternate][hreflang=${nn}]`);
      if (nn !== (en ? "en" : "vi") && lk) { location.href = new URL(lk.href).pathname; return; }
      nen.remove(); apKhuVuc(); hoiCookie();
    };
    const vi = tao("button", "nut", "Tiếng Việt"); vi.type = "button"; vi.lang = "vi"; vi.onclick = () => chon("vi");
    const eng = tao("button", "nut vien", "English"); eng.type = "button"; eng.lang = "en"; eng.onclick = () => chon("en");
    const hang = tao("div", "kv-nut"); hang.append(...(navigator.language?.startsWith("vi") || !en ? [vi, eng] : [eng, vi]));
    hop.append(h, hang); nen.append(hop); document.body.append(nen);
    hang.firstChild.focus();
  }

  goiYNgonNgu(); apKhuVuc(); hoiCookie();
  const hn = new Date(), thang = hn.getMonth() + 1;
  for (const o of document.querySelectorAll("[data-hom-nay]")) o.textContent = o.dataset.homNay === "ngan"
    ? (en ? hn.toLocaleDateString("en-GB", { day: "numeric", month: "short" }) : `${hn.getDate()} thg ${thang}`)
    : (en ? hn.toLocaleDateString("en-GB", { weekday: "long", day: "numeric", month: "long" }) : `${["Chủ nhật", "Thứ Hai", "Thứ Ba", "Thứ Tư", "Thứ Năm", "Thứ Sáu", "Thứ Bảy"][hn.getDay()]}, ${hn.getDate()} tháng ${thang}`);
  window.relicDoiKhuVuc = () => { try { localStorage.removeItem("relic_ngon_ngu"); } catch {} hoiKhuVuc(); };
})();

(() => {
  const EN = document.documentElement.lang === "en";
  const hn = new Date(); hn.setHours(0, 0, 0, 0);
  const THU = EN ? ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"] : ["CN", "T2", "T3", "T4", "T5", "T6", "T7"];
  const ngayToi = (n) => {
    const d = new Date(hn); d.setDate(d.getDate() + n);
    if (n === 0) return EN ? "Today" : "Hôm nay";
    if (n === 1) return EN ? "Tomorrow" : "Mai";
    if (n < 7) return THU[d.getDay()];
    return EN ? d.toLocaleDateString("en-GB", { day: "numeric", month: "short" }) : `${d.getDate()}/${d.getMonth() + 1}`;
  };
  const toiThu = (t) => (t - hn.getDay() + 7) % 7 || 7;
  for (const o of document.querySelectorAll("[data-ngay-toi]")) o.textContent = `${ngayToi(Number(o.dataset.ngayToi))} · ${o.textContent}`;

  const goc = document.querySelector("[data-ung-dung]");
  if (!goc) return;
  const R = "r", A = "a";
  const D = EN ? {
    nhom: { [R]: ["Record", "Press the record button and let the card capture the whole session. Press again to save."], [A]: ["Action", "Press the record button, say one short sentence, press again."] },
    tom: "Summary", viec: "To do", thanh: "Becomes in Action", minh: "Illustrative example.",
    ds: [
      [R, "Team meeting", "Launch planning", "40 min · 3 people", "Launch date for the trial agreed. Ad budget unchanged. The content team owns the posts.", [["Send the equipment quote", 2, "17:00", "Supplier → you", "We'll send the equipment quote in two days.", "12:40"], ["Finish the demo", 4, "09:00", "You", "I'll have the demo done before the review.", "25:10"]]],
      [R, "Class", "Microeconomics, lecture 7", "90 min", "Price elasticity of demand, with the petrol price example. The exam has one elasticity question.", [["Hand in chapter 4 exercises", 3, "23:59", "You", "Chapter 4 exercises are due in three days.", "84:05"]]],
      [R, "Interview", "Designer interview", "35 min · 2 people", "Three years of experience, strong on app interfaces. Can start in two weeks.", [["Send the design test", 0, "17:00", "You → candidate", "I'll send you a short test this afternoon.", "31:20"]]],
      [R, "Client visit", "Café owner visit", "25 min · 2 people", "Needs two devices for the café and a company invoice. Asked about a discount from five units.", [["Send the quote", 1, "10:00", "You → client", "I'll send you the quote tomorrow morning.", "18:45"], ["Ask accounting about the invoice", 3, "09:00", "You", "Let me check the invoice with accounting.", "20:02"]]],
      [R, "Phone call", "Call with the supplier", "12 min · 2 people", "Three sample units quoted, delivery within ten days. They need the delivery address.", [["Send the delivery address", 0, "16:00", "You → supplier", "I'll text you the address today.", "09:30"]]],
      [R, "Online meeting", "Partner call", "50 min · 4 people", "One-month trial agreed. The partner needs a sample contract before signing.", [["Send the sample contract", 2, "10:00", "You → partner", "We'll send the contract in two days.", "41:15"]]],
      [R, "Doctor visit", "Check-up", "8 min · 2 people", "Medicine after breakfast and dinner for seven days. Come back if the fever stays.", [["Evening medicine", 0, "20:00", "You", "Take it after dinner, every evening.", "05:10"]]],
      [R, "Parents' meeting", "Class 3A parents' meeting", "45 min", "Class fund this month. Field trip next month, consent form needed.", [["Sign the field trip form", 5, "08:00", "You", "Please return the signed form this week.", "22:40"]]],
      [R, "Site visit", "Site visit with the builder", "18 min · 2 people", "Short of 20 bags of cement and 3 steel bars. The owner wants grey floor tiles.", [["Order 20 bags of cement", 1, "07:00", "You", "Order twenty more bags first thing tomorrow.", "06:30"], ["Quote grey tiles for the owner", 3, "14:00", "You → owner", "I'll price the grey tiles for you.", "12:15"]]],
      [A, "Quick reminder", "Remind me to call the client at 9 tomorrow.", ["Call the client", 1, "09:00", ""]],
      [A, "Remember this", "Parked on level B2, pillar C14.", ["Note: parked on B2, pillar C14", 0, "08:12", "Saved, no task"]],
      [A, "Customer order", "Ms Hoa ordered 3 boxes size M, deliver to District 7 by 5 pm.", ["Prepare Ms Hoa's order: 3 boxes size M", 0, "17:00", "You → Ms Hoa"]],
      [A, "Chores", "Remind me to change the water filter this weekend.", ["Change the water filter", toiThu(6), "09:00", ""]],
      [A, "Journal", "Closed the quote with the workshop today, send the contract tomorrow.", ["Send the contract", 1, "09:00", "From your journal"]],
    ],
  } : {
    nhom: { [R]: ["Record", "Bấm nút ghi, để thẻ ghi cả buổi, xong bấm lần nữa để lưu."], [A]: ["Action", "Bấm nút ghi, nói một câu ngắn, bấm lần nữa."] },
    tom: "Tóm tắt", viec: "Việc cần làm", thanh: "Thành việc trong Action", minh: "Ví dụ minh hoạ.",
    ds: [
      [R, "Họp nhóm", "Họp kế hoạch ra mắt", "40 phút · 3 người", "Chốt ngày ra mắt bản thử. Ngân sách quảng cáo giữ nguyên. Nhóm nội dung phụ trách bài viết.", [["Gửi báo giá thiết bị", 2, "17:00", "Nhà cung cấp → bạn", "Ngày kia bên em gửi báo giá thiết bị nhé.", "12:40"], ["Hoàn thiện bản demo", 4, "09:00", "Bạn", "Bản demo anh làm xong trước buổi duyệt.", "25:10"]]],
      [R, "Đi học", "Kinh tế vi mô, buổi 7", "90 phút", "Độ co giãn của cầu theo giá, ví dụ giá xăng. Bài thi có một câu tính độ co giãn.", [["Nộp bài tập chương 4", 3, "23:59", "Bạn", "Ba hôm nữa nộp bài tập chương 4 nhé.", "84:05"]]],
      [R, "Phỏng vấn", "Phỏng vấn ứng viên thiết kế", "35 phút · 2 người", "Ba năm kinh nghiệm, mạnh về giao diện ứng dụng. Đi làm được sau hai tuần.", [["Gửi bài test cho ứng viên", 0, "17:00", "Bạn → ứng viên", "Chiều nay chị gửi em bài test ngắn nha.", "31:20"]]],
      [R, "Gặp khách", "Gặp khách mở quán cà phê", "25 phút · 2 người", "Cần hai máy cho quán, muốn xuất hoá đơn công ty. Hỏi giảm giá khi mua từ năm máy.", [["Gửi báo giá cho khách", 1, "10:00", "Bạn → khách", "Sáng mai em gửi báo giá cho anh nha.", "18:45"], ["Hỏi kế toán về hoá đơn", 3, "09:00", "Bạn", "Để em hỏi kế toán vụ hoá đơn.", "20:02"]]],
      [R, "Gọi điện", "Gọi cho nhà cung cấp", "12 phút · 2 người", "Báo giá ba máy mẫu, giao trong mười ngày. Bên xưởng cần địa chỉ nhận hàng.", [["Gửi địa chỉ nhận hàng", 0, "16:00", "Bạn → xưởng", "Hôm nay em nhắn địa chỉ cho anh.", "09:30"]]],
      [R, "Họp online", "Họp online với đối tác", "50 phút · 4 người", "Thống nhất thử nghiệm một tháng. Đối tác cần hợp đồng mẫu trước khi ký.", [["Gửi hợp đồng mẫu", 2, "10:00", "Bạn → đối tác", "Ngày kia bên em gửi hợp đồng mẫu.", "41:15"]]],
      [R, "Đi khám", "Đi khám, bác sĩ dặn dò", "8 phút · 2 người", "Uống thuốc sau ăn sáng và tối trong bảy ngày. Còn sốt thì tái khám.", [["Uống thuốc buổi tối", 0, "20:00", "Bạn", "Tối nào cũng uống sau khi ăn nha.", "05:10"]]],
      [R, "Họp phụ huynh", "Họp phụ huynh lớp 3A", "45 phút", "Đóng quỹ lớp tháng này. Tháng sau đi dã ngoại, cần ký giấy đồng ý.", [["Ký giấy đồng ý dã ngoại", 5, "08:00", "Bạn", "Phụ huynh ký giấy gửi lại trong tuần nha.", "22:40"]]],
      [R, "Công trình", "Đi công trình với anh thợ", "18 phút · 2 người", "Thiếu 20 bao xi măng và 3 cây sắt phi 12. Chủ nhà muốn đổi gạch nền sang màu xám.", [["Đặt thêm 20 bao xi măng", 1, "07:00", "Bạn", "Sáng mai đặt thêm hai chục bao xi măng.", "06:30"], ["Báo giá gạch xám cho chủ nhà", 3, "14:00", "Bạn → chủ nhà", "Để em báo giá gạch xám cho chị.", "12:15"]]],
      [A, "Nhắc nhanh", "Mai 9 giờ nhắc mình gọi khách.", ["Gọi khách", 1, "09:00", ""]],
      [A, "Nhớ giùm", "Xe gửi tầng B2, cột C14.", ["Ghi nhớ: xe ở tầng B2, cột C14", 0, "08:12", "Ghi nhớ, không tạo việc"]],
      [A, "Khách đặt hàng", "Chị Hoa đặt 3 hộp size M, giao Quận 7 trước 5 giờ chiều.", ["Lên đơn cho chị Hoa: 3 hộp size M", 0, "17:00", "Bạn → chị Hoa"]],
      [A, "Việc nhà", "Cuối tuần nhắc mình thay lõi lọc nước.", ["Thay lõi lọc nước", toiThu(6), "09:00", ""]],
      [A, "Nhật ký", "Hôm nay chốt báo giá với xưởng, mai gửi hợp đồng.", ["Gửi hợp đồng", 1, "09:00", "Từ nhật ký"]],
    ],
  };

  if (goc.dataset.ungDung === "gon") { const gon = EN ? ["Team meeting", "Client visit", "Class", "Quick reminder", "Remember this", "Chores"] : ["Họp nhóm", "Gặp khách", "Đi học", "Nhắc nhanh", "Nhớ giùm", "Việc nhà"]; D.ds = D.ds.filter((x) => gon.includes(x[1])).sort((a, b) => gon.indexOf(a[1]) - gon.indexOf(b[1])); }
  const tao = (the, lop, chu) => { const e = document.createElement(the); if (lop) e.className = lop; if (chu != null) e.textContent = chu; return e; };
  const dong = ([viec, n, gio, nguoi, cau, moc]) => {
    const v = tao("div", "dt-v"), noi = tao("div"), the = tao("span");
    v.append(tao("i"), noi);
    noi.append(tao("b", "", viec), the);
    the.append(tao("em", "", `${ngayToi(n)} · ${gio}`));
    if (nguoi) the.append(tao("em", "", nguoi));
    if (cau) { const q = tao("q", "", `"${cau}"`); q.append(tao("span", "dt-nguon", `▶︎ ${moc}`)); noi.append(q); }
    return v;
  };

  const chon = tao("div", "ud-chon"), kq = tao("div", "ud-kq dt-app"), tabs = [];
  kq.id = "ud-kq"; kq.setAttribute("role", "tabpanel"); kq.tabIndex = 0;
  for (const loai of [R, A]) {
    const [ten, cach] = D.nhom[loai], nhom = tao("div", `ud-nhom ud-${loai === R ? "record" : "action"}`), nhan = tao("p", "ud-nhan", ten), ds = tao("div", "ud-the");
    nhan.id = `ud-nhan-${loai}`; nhan.prepend(tao("i"));
    ds.setAttribute("role", "tablist"); ds.setAttribute("aria-labelledby", nhan.id);
    for (const [i, x] of D.ds.entries()) {
      if (x[0] !== loai) continue;
      const b = tao("button", "", x[1]); b.type = "button"; b.id = `ud-t${i}`; b.dataset.i = i;
      b.setAttribute("role", "tab"); b.setAttribute("aria-controls", kq.id);
      ds.append(b); tabs.push(b);
    }
    nhom.append(nhan, tao("p", "ud-cach", cach), ds);
    chon.append(nhom);
  }
  const ve = (i) => {
    const x = D.ds[i], ra = [];
    if (x[0] === R) {
      const dau = tao("div", "dt-tieu-hang"); dau.append(tao("b", "", x[2]));
      ra.push(dau, tao("p", "dt-ngay", x[3]), tao("p", "dt-muc", D.tom), tao("p", "dt-doan", x[4]), tao("p", "dt-muc", D.viec), ...x[5].map(dong));
    } else ra.push(tao("p", "ud-noi", `"${x[2]}"`), tao("p", "ud-thanh", D.thanh), dong(x[3]));
    kq.dataset.loai = x[0] === R ? "record" : "action";
    kq.replaceChildren(...ra);
  };
  const giam = matchMedia("(prefers-reduced-motion: reduce)");
  let hen;
  const bat = (b, tieuDiem) => {
    for (const t of tabs) { const co = t === b; t.setAttribute("aria-selected", co); t.tabIndex = co ? 0 : -1; }
    kq.setAttribute("aria-labelledby", b.id);
    if (tieuDiem) b.focus();
    clearTimeout(hen);
    if (giam.matches || !kq.childElementCount) return ve(Number(b.dataset.i));
    kq.classList.add("doi");
    hen = setTimeout(() => { ve(Number(b.dataset.i)); kq.classList.remove("doi"); }, 150);
  };
  chon.addEventListener("click", (e) => { const b = e.target.closest("[role=tab]"); if (b) bat(b); });
  chon.addEventListener("keydown", (e) => {
    const i = tabs.indexOf(document.activeElement);
    if (i < 0) return;
    const toi = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[e.key];
    const j = toi ? (i + toi + tabs.length) % tabs.length : e.key === "Home" ? 0 : e.key === "End" ? tabs.length - 1 : null;
    if (j == null) return;
    e.preventDefault(); bat(tabs[j], true);
  });
  goc.replaceChildren(chon, tao("div", "ud-ben"));
  goc.lastChild.append(kq, tao("p", "mo ud-chu", D.minh));
  bat(tabs[0]);
})();

(() => { if (document.querySelector("script[src=\"/o-nhap.js\"]")) return; const s = document.createElement("script"); s.src = "/o-nhap.js"; document.head.append(s); })();

(() => {
  const PHAM_VI = "https://www.googleapis.com/auth/calendar.events";
  const hop = document.createElement("dialog");
  hop.id = "lich-gg";
  hop.innerHTML = `<form method="dialog" class="lich-gg">
    <h3>Thêm vào Google Calendar</h3>
    <label>Tên sự kiện<input id="lg-ten" required maxlength="200"></label>
    <label>Bắt đầu<input id="lg-luc" type="datetime-local" required></label>
    <label>Thời lượng<select id="lg-dai"><option value="15">15 phút</option><option value="30" selected>30 phút</option><option value="60">1 giờ</option><option value="90">1 giờ 30 phút</option><option value="120">2 giờ</option></select></label>
    <label>Mời thêm (không bắt buộc)<input id="lg-moi" type="text" inputmode="email" placeholder="email1@gmail.com, email2@gmail.com"></label>
    <small class="mo">Có email thì Google gửi lời mời tới những người này.</small>
    <p id="lg-tt" class="mo" role="status"></p>
    <div class="hang-nut"><button type="button" class="nut phu nho" id="lg-huy">Huỷ</button><button type="submit" class="nut nho" id="lg-ok">Xác nhận</button></div>
  </form>`;
  document.body.append(hop);
  const o = (id) => document.getElementById(id), bao = (s) => { o("lg-tt").textContent = dich(s); };
  o("lg-huy").addEventListener("click", () => hop.close());
  let token = null, hetHan = 0;
  const napGsi = () => window.google?.accounts?.oauth2 ? Promise.resolve() : new Promise((xong, loi) => {
    const sc = Object.assign(document.createElement("script"), { src: "https://accounts.google.com/gsi/client", async: true });
    sc.onload = xong; sc.onerror = () => loi(new Error(dich("Chưa tải được Google, thử lại sau nha.")));
    document.head.append(sc);
  });
  const xinQuyen = async () => {
    if (token && Date.now() < hetHan) return token;
    if (!window.RELIC_GOOGLE_ID) throw new Error(dich("Chưa bật Google cho Relic."));
    await napGsi();
    return new Promise((xong, loi) => {
      google.accounts.oauth2.initTokenClient({
        client_id: window.RELIC_GOOGLE_ID, scope: PHAM_VI,
        callback: (r) => {
          if (r.error || !google.accounts.oauth2.hasGrantedAllScopes(r, PHAM_VI)) return loi(new Error(dich("Bạn chưa cho Relic thêm sự kiện vào Google Calendar.")));
          token = r.access_token; hetHan = Date.now() + (r.expires_in - 60) * 1000; xong(token);
        },
        error_callback: () => loi(new Error(dich("Bạn đã đóng cửa sổ Google."))),
      }).requestAccessToken({ prompt: "" });
    });
  };
  const cong = (luc, phut) => {
    const d = new Date(luc + ":00Z"); d.setUTCMinutes(d.getUTCMinutes() + phut);
    return d.toISOString().slice(0, 19);
  };
  hop.querySelector("form").addEventListener("submit", async (ev) => {
    ev.preventDefault();
    const ten = o("lg-ten").value.trim(), luc = o("lg-luc").value;
    const moi = o("lg-moi").value.split(/[\s,;]+/).filter(Boolean);
    if (!ten || !luc) return bao("Điền tên và giờ bắt đầu giúp mình nha.");
    if (moi.some((e) => !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(e))) return bao("Có email chưa đúng.");
    o("lg-ok").disabled = true; bao("Đang thêm vào lịch…");
    try {
      const tk = await xinQuyen();
      const r = await fetch(`https://www.googleapis.com/calendar/v3/calendars/primary/events${moi.length ? "?sendUpdates=all" : ""}`, {
        method: "POST", headers: { Authorization: `Bearer ${tk}`, "Content-Type": "application/json" },
        body: JSON.stringify({ summary: ten, start: { dateTime: luc.slice(0, 16) + ":00", timeZone: "Asia/Ho_Chi_Minh" }, end: { dateTime: cong(luc.slice(0, 16), Number(o("lg-dai").value)), timeZone: "Asia/Ho_Chi_Minh" }, attendees: moi.map((email) => ({ email })), source: { title: "Relic", url: location.origin + "/app/" } }),
      });
      if (r.status === 401) { token = null; throw new Error(dich("Quyền Google đã hết hạn, bấm Xác nhận lần nữa nha.")); }
      if (!r.ok) throw new Error(dich("Google chưa nhận sự kiện này, thử lại sau nha."));
      const d = await r.json();
      bao(moi.length ? "Đã thêm vào Google Calendar và gửi lời mời." : "Đã thêm vào Google Calendar.");
      if (d.htmlLink) o("lg-tt").append(" ", Object.assign(document.createElement("a"), { href: d.htmlLink, target: "_blank", rel: "noopener", textContent: dich("Mở sự kiện") }));
      o("lg-huy").textContent = dich("Đóng"); o("lg-ok").hidden = true;
    } catch (e) { bao(e.message); } finally { o("lg-ok").disabled = false; }
  });
  window.moLichGoogle = (ten, luc) => {
    if (DEMO) return alert(dich("Đăng nhập để thêm việc vào Google Calendar."));
    o("lg-ten").value = ten ?? ""; o("lg-luc").value = (luc ?? "").replace(" ", "T").slice(0, 16); o("lg-dai").value = "30"; o("lg-moi").value = ""; o("lg-huy").textContent = dich("Huỷ"); o("lg-ok").hidden = false; bao("");
    hop.showModal();
  };
  window.themVaoLich = (loai, id) => {
    const m = loai === "nhac" ? duLieu?.nhacDs?.find((x) => x.id === id) : duLieu?.hua?.find((x) => x.id === id);
    if (m) moLichGoogle(m.viec ?? m.noi_dung, m.luc ?? m.han);
  };
})();

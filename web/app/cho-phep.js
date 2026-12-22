(() => {
  const en = (() => { try { return localStorage.getItem("relic_ngon_ngu") === "en"; } catch { return false; } })();
  const t = (vi, e) => (en ? e : vi);
  document.documentElement.lang = en ? "en" : "vi";
  document.title = t("Kết nối AI với Relic", "Connect an AI to Relic");
  const q = new URLSearchParams(location.search);
  const thamSo = { client_id: q.get("client_id"), redirect_uri: q.get("redirect_uri"), code_challenge: q.get("code_challenge"), code_challenge_method: q.get("code_challenge_method"), state: q.get("state"), resource: q.get("resource") || undefined };
  const o = document.getElementById("noi-dung");
  const ma = (() => { try { return localStorage.getItem("relic_ma"); } catch { return null; } })();
  const ve = (html) => { o.innerHTML = html; };
  const an = (s) => String(s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);

  if (q.get("response_type") !== "code" || !thamSo.client_id || !thamSo.redirect_uri) {
    ve(`<h1>${t("Yêu cầu kết nối không hợp lệ", "Invalid connection request")}</h1><p class="mo">${t("Hãy thử kết nối lại từ ứng dụng AI của bạn.", "Please start the connection again from your AI app.")}</p>`);
    return;
  }
  if (!ma) {
    ve(`<h1>${t("Đăng nhập Relic trước", "Sign in to Relic first")}</h1><p class="mo">${t("Đăng nhập xong, bạn sẽ quay lại đây để cho phép kết nối.", "After you sign in, you'll come back here to approve the connection.")}</p><div class="hang"><button class="chinh" id="dn">${t("Đăng nhập", "Sign in")}</button></div>`);
    document.getElementById("dn").onclick = () => { try { localStorage.setItem("relic_sau_dang_nhap", location.pathname + location.search); } catch {} location.href = "/app/"; };
    return;
  }
  fetch(`/oauth/thong-tin?client_id=${encodeURIComponent(thamSo.client_id)}&redirect_uri=${encodeURIComponent(thamSo.redirect_uri)}`)
    .then((r) => r.json().then((d) => ({ ok: r.ok, d })))
    .then(({ ok, d }) => {
      if (!ok) return ve(`<h1>${t("Không kết nối được", "Can't connect")}</h1><p class="mo">${t("Ứng dụng AI này không hợp lệ. Hãy thử kết nối lại từ ứng dụng của bạn.", "This AI app isn't valid. Please start again from your app.")}</p>`);
      const quen = /(^|\.)(claude\.ai|claude\.com|anthropic\.com|chatgpt\.com|openai\.com|gemini\.google\.com|perplexity\.ai|cursor\.com)$/i.test(String(d.may ?? ""));
      ve(`<h1><b class="may">${an(d.may)}</b> ${t("muốn kết nối với Relic", "wants to connect to Relic")}</h1>
        <p class="mo">${t("Ứng dụng tự giới thiệu là", "The app calls itself")} “${an(d.ten)}”. ${t("Sau khi cho phép, bạn sẽ được đưa về", "After you approve, you'll be sent back to")} <span class="may">${an(d.may)}</span>.</p>
        ${quen ? "" : `<p class="canh-bao" role="note">${t("Relic chưa biết trang này. Chỉ cho phép nếu chính bạn vừa bấm kết nối từ một ứng dụng AI bạn tin.", "Relic doesn't recognise this site. Only allow it if you just started the connection from an AI app you trust.")}</p>`}
        <ul><li>${t("AI đọc được bản ghi, biên bản, việc và lời nhắc của bạn.", "The AI can read your recordings, notes, tasks and reminders.")}</li>
        <li>${t("AI không xoá được gì, không đổi được mật khẩu hay tài khoản.", "The AI can't delete anything or change your password or account.")}</li>
        <li>${t("Bạn ngắt kết nối bất cứ lúc nào trong Relic → Hồ sơ → Kết nối AI.", "You can disconnect any time in Relic → Profile → AI connections.")}</li>
        <li>${t("Không dùng 90 ngày thì kết nối tự ngắt.", "The connection ends by itself after 90 days without use.")}</li></ul>
        <fieldset>
          <label><input type="radio" name="quyen" value="doc" checked><span>${t("Chỉ đọc", "Read only")}<small>${t("Khuyên dùng", "Recommended")}</small></span></label>
          <label><input type="radio" name="quyen" value="de_xuat"><span>${t("Đọc và sắp xếp việc, nhắc", "Read and manage tasks and reminders")}<small>${t("AI sửa việc, đặt hoặc dời nhắc, tóm tắt lại bản ghi khi bạn nhờ, có ghi tên AI và hoàn tác được 10 phút. Thêm việc, huỷ nhắc, đánh dấu xong và nhớ giùm thì chờ bạn xác nhận.", "When you ask, the AI can edit tasks, set or move reminders and re-summarize recordings, labeled with its name and undoable for 10 minutes. New tasks, cancelled reminders, tasks marked done and saved notes wait for you to confirm.")}</small></span></label>
        </fieldset>
        <p class="loi" id="loi" role="alert"></p>
        <div class="hang"><button id="tu-choi">${t("Từ chối", "Deny")}</button><button class="chinh" id="cho-phep">${t("Cho phép", "Allow")}</button></div>`);
      const gui = async (tuChoi) => {
        document.querySelectorAll("button").forEach((b) => (b.disabled = true));
        try {
          const r = await fetch("/oauth/cho-phep", { method: "POST", headers: { "Content-Type": "application/json", "X-Khoa": ma }, body: JSON.stringify({ ...thamSo, quyen: document.querySelector("input[name=quyen]:checked")?.value, tu_choi: tuChoi }) });
          const k = await r.json();
          if (!r.ok || !k.chuyen) throw new Error(k.loi || t("Chưa kết nối được, thử lại nha.", "Couldn't connect. Please try again."));
          location.replace(k.chuyen);
        } catch (e) {
          document.getElementById("loi").textContent = e.message;
          document.querySelectorAll("button").forEach((b) => (b.disabled = false));
        }
      };
      fetch("/api/ai/quyen-mac-dinh", { headers: { "X-Khoa": ma } }).then((r) => r.json()).then((q) => { if (q?.quyen === "de_xuat") document.querySelector("input[name=quyen][value=de_xuat]").checked = true; }).catch(() => {});
      document.getElementById("cho-phep").onclick = () => gui(false);
      document.getElementById("tu-choi").onclick = () => gui(true);
    })
    .catch(() => ve(`<p class="loi">${t("Lỗi mạng, tải lại trang thử nha.", "Network error. Please reload the page.")}</p>`));
})();

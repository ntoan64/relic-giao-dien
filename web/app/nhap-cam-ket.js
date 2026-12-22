(() => {
  const hop = document.getElementById("o-nhap-cam-ket"), chu = document.getElementById("nhap-ck-chu");
  const nguon = document.getElementById("nhap-ck-nguon"), chep = document.getElementById("nhap-ck-chep");
  const trangThai = document.getElementById("nhap-ck-trang-thai");
  let lan = 0;
  const bao = (s) => { trangThai.textContent = dich(s); };
  hop.addEventListener("close", () => { if (!hop.open) { lan++; chu.value = ""; nguon.replaceChildren(); } });
  document.getElementById("nhap-ck-dong").addEventListener("click", () => hop.close());
  const gui = document.createElement("div");
  gui.className = "hang-nut";
  gui.innerHTML = (navigator.share ? '<button type="button" class="nut nho" data-k="share">Gửi…</button>' : "") + '<button type="button" class="nut phu nho" data-k="sms">iMessage / SMS</button><button type="button" class="nut phu nho" data-k="zalo">Zalo</button>';
  gui.addEventListener("click", (ev) => {
    const k = ev.target.dataset?.k, noiDung = chu.value;
    if (!k || !noiDung.trim()) return;
    ({ share: guiTinChiaSe, sms: guiTinSms, zalo: guiTinZalo })[k](noiDung);
  });
  chep.after(gui);
  chu.addEventListener("input", () => { chep.disabled = !chu.value.trim(); bao(""); });
  window.moNhapCamKet = async (id) => {
    if (DEMO) return alert("Đăng nhập để soạn tin từ công việc của bạn.");
    const hienTai = ++lan;
    chu.value = ""; chu.disabled = true; chep.disabled = true; nguon.replaceChildren();
    document.getElementById("nhap-ck-tieu").textContent = dich("Soạn tin nhắc");
    bao("Đang lấy thông tin cam kết…");
    if (!hop.open) hop.showModal();
    try {
      const d = await api(`/api/cam-ket/${id}/nhap?ngon_ngu=${laEN ? "en" : "vi"}`);
      if (hienTai !== lan || !hop.open) return;
      document.getElementById("nhap-ck-tieu").textContent = dich(d.minh_lam ? "Soạn tin trao đổi tiến độ" : "Soạn tin nhắc");
      const dong = (nhan, noiDung, the = "p") => {
        const el = document.createElement(the); el.textContent = (nhan ? dich(nhan) + " " : "") + noiDung; nguon.append(el);
      };
      dong("Người nhận:", d.nguoi_nhan || dich("Chưa xác định — bạn chọn người nhận khi tự gửi."));
      dong("Cam kết:", d.noi_dung);
      if (d.cau_goc) dong("", d.cau_goc, "q");
      chu.value = d.nhap; chu.disabled = false; chep.disabled = !chu.value.trim();
      bao("Kiểm tra nội dung và hạn trước khi sao chép.");
    } catch (e) { if (hienTai === lan && hop.open) bao(e.message || "Chưa tạo được bản nháp. Bạn thử lại nhé."); }
  };
  chep.addEventListener("click", async () => {
    const noiDung = chu.value, hienTai = lan;
    if (!noiDung.trim()) return;
    try {
      await navigator.clipboard.writeText(noiDung);
      if (hienTai === lan && hop.open) bao("Đã sao chép. Bạn dán vào ứng dụng nhắn tin để tự gửi.");
    } catch {
      if (hienTai !== lan || !hop.open) return;
      chu.focus(); chu.select();
      bao("Chưa sao chép được. Nội dung đã được chọn để bạn sao chép thủ công.");
    }
  });
})();

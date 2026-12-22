(() => {
  const RATE = 16000, MAX_GIAY = 15, IM_GIAY = 0.8, NGAN_GIAY = 0.4;
  const t = (vi, en) => (typeof laEN !== "undefined" && laEN ? en : vi);
  let stream = null, ctx = null, proc = null, the = null, noiLaiThe = null, giaiMa = null, dangChay = false, dangNoi = false, imLang = 0, nen = 0.004, buf = [], truocDem = [], so = 0, gan = [];
  let ban = (() => { try { return localStorage.getItem("relic_pd_ban") || ""; } catch { return ""; } })();
  const el = (id) => document.getElementById(id);
  const an = (s) => String(s ?? "").replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);

  function giamMau(f, sr) {
    if (sr === RATE) return Float32Array.from(f);
    const tl = sr / RATE, n = Math.floor(f.length / tl), o = new Float32Array(n);
    for (let i = 0; i < n; i++) { const a = Math.floor(i * tl), b = Math.min(f.length, Math.floor((i + 1) * tl)); let s = 0; for (let j = a; j < b; j++) s += f[j]; o[i] = s / Math.max(1, b - a); }
    return o;
  }
  function wav(khung) {
    const n = khung.reduce((a, x) => a + x.k.length, 0), b = new DataView(new ArrayBuffer(44 + n * 2));
    const chu = (o, s) => { for (let i = 0; i < 4; i++) b.setUint8(o + i, s.charCodeAt(i)); };
    chu(0, "RIFF"); b.setUint32(4, 36 + n * 2, true); chu(8, "WAVE"); chu(12, "fmt "); b.setUint32(16, 16, true); b.setUint16(20, 1, true); b.setUint16(22, 1, true);
    b.setUint32(24, RATE, true); b.setUint32(28, RATE * 2, true); b.setUint16(32, 2, true); b.setUint16(34, 16, true); chu(36, "data"); b.setUint32(40, n * 2, true);
    let o = 44; for (const { k } of khung) for (const x of k) { b.setInt16(o, Math.max(-1, Math.min(1, x)) * 0x7fff, true); o += 2; }
    return new Blob([b], { type: "audio/wav" });
  }
  const giay = (khung) => khung.reduce((a, x) => a + x.k.length, 0) / RATE;
  const amCuaCau = (khung) => khung.every((x) => x.g) && window.TheBle?._oggOpus ? TheBle._oggOpus(khung.map((x) => x.g)) : wav(khung);

  function trangThai(s) { el("pd-tt").textContent = s; }
  function veTen() {
    el("pd-ten-ban").textContent = ban ? t(`Người kia: ${tenNN(ban)}`, `Other person: ${tenNN(ban)}`) : t("Người kia: Relic tự nhận khi họ nói", "Other person: detected when they speak");
  }
  const TEN = { vi: "Tiếng Việt", en: "English", zh: "中文", ja: "日本語", ko: "한국어", th: "ไทย", fr: "Français", de: "Deutsch", es: "Español", ru: "Русский", id: "Indonesia" };
  const tenNN = (nn) => TEN[nn] ?? nn;

  function themDong(i) {
    const d = document.createElement("div"); d.className = "pd-cau cho"; d.id = `pd-${i}`; d.innerHTML = `<b>…</b>`;
    el("pd-ds").append(d); el("pd-ds").scrollTop = el("pd-ds").scrollHeight;
  }
  function veDong(i, kq) {
    const d = el(`pd-${i}`); if (!d) return;
    const toiNoi = kq.ai_noi === "toi";
    const nhan = toiNoi ? t("Bạn", "You") : `${t("Người kia", "Other person")} · ${kq.ten_nn ?? tenNN(kq.nn)}`;
    const chinh = toiNoi ? kq.chu : kq.dich || kq.chu, phu = toiNoi ? kq.dich : kq.dich ? kq.chu : "";
    d.className = `pd-cau ${toiNoi ? "minh" : "kia"}`;
    d.innerHTML = `<i>${an(nhan)}</i><b>${an(chinh)}</b>${phu ? `<small>${an(phu)}</small>` : ""}`;
    el("pd-ds").scrollTop = el("pd-ds").scrollHeight;
  }
  function boDong(i) { el(`pd-${i}`)?.remove(); }

  async function gui(khung) {
    const i = ++so; themDong(i);
    try {
      const am = amCuaCau(khung);
      const r = await fetch("/api/dich/cau", { method: "POST", body: am, headers: { "X-Khoa": window.ma ?? (typeof ma !== "undefined" ? ma : ""), "Content-Type": am.type || "audio/wav", "X-Toi": typeof NGON_NGU !== "undefined" ? NGON_NGU : "vi", "X-Ban": ban, "X-Truoc": encodeURIComponent(JSON.stringify(gan.slice(-3))) } });
      const kq = await r.json();
      if (!r.ok) { boDong(i); trangThai(kq.loi || t("Chưa dịch được câu này.", "Could not translate this sentence.")); if (kq.het_luot) dung(); return; }
      if (!kq.chu) return boDong(i);
      if (kq.ban && kq.ai_noi === "ban") { ban = kq.ban; try { localStorage.setItem("relic_pd_ban", ban); } catch {} veTen(); }
      gan.push(kq.chu); gan = gan.slice(-3);
      veDong(i, kq);
    } catch { boDong(i); trangThai(t("Mất mạng, câu vừa rồi chưa dịch được.", "Network error, the last sentence was not translated.")); }
  }

  function chot() {
    const khung = buf, noi = giay(buf) - imLang; buf = []; dangNoi = false; imLang = 0;
    if (noi >= NGAN_GIAY) gui(khung);
    trangThai(t("Đang nghe…", "Listening…"));
  }
  let nangLuong = 0;
  function khung(f, sr, g) {
    let s = 0; for (const x of f) s += x * x;
    const dt = f.length / sr, a = 1 - Math.exp(-dt / 0.12), k = { k: giamMau(f, sr), g };
    nangLuong = nangLuong * (1 - a) + (s / f.length) * a;
    const muc = Math.sqrt(nangLuong);
    nen = muc < nen ? nen * 0.7 + muc * 0.3 : nen * (1 - dt * 0.05) + muc * dt * 0.05;
    const coTieng = muc > (dangNoi ? Math.max(0.01, nen * 2.5) : Math.max(0.02, nen * 4));
    truocDem.push(k); while (truocDem.length > 1 && giay(truocDem) > 0.35) truocDem.shift();
    if (coTieng) {
      if (!dangNoi) { dangNoi = true; buf = [...truocDem]; trangThai(t("Đang nghe câu nói…", "Hearing speech…")); } else buf.push(k);
      imLang = 0;
    } else if (dangNoi) { buf.push(k); imLang += dt; if (imLang >= IM_GIAY) chot(); }
    if (dangNoi && giay(buf) >= MAX_GIAY) chot();
  }

  async function batThe() {
    if (!window.AudioDecoder || !window.TheBle?.coDuoc()) { trangThai(t("Trình duyệt này chưa nhận âm từ thẻ được. Dùng Chrome hoặc Edge trên máy tính.", "This browser can't take audio from the card. Use Chrome or Edge on a computer.")); return false; }
    try {
      const tb = await noiThe(false, trangThai);
      if (!tb) { trangThai(t("Chưa thấy thẻ. Bật thẻ, rút cáp sạc, để gần máy tính rồi bấm Bắt đầu lại.", "Card not found. Turn it on, unplug the charging cable, keep it near the computer and tap Start again.")); return false; }
      const choGoi = [];
      const moGiaiMa = () => {
        choGoi.length = 0;
        const d = new AudioDecoder({
          output: (a) => { const f = new Float32Array(a.numberOfFrames); a.copyTo(f, { planeIndex: 0, format: "f32-planar" }); const sr = a.sampleRate; a.close(); khung(f, sr, choGoi.shift()); },
          error: () => { if (dangChay && giaiMa === d) giaiMa = moGiaiMa(); },
        });
        d.configure({ codec: "opus", sampleRate: 48000, numberOfChannels: 1 });
        return d;
      };
      giaiMa = moGiaiMa();
      let ts = 0, coAm = false;
      const tuGhi = await tb.batDauGhi();
      const nghe = async (thietBi) => {
        const s = await thietBi.truyenTrucTiep((goi) => {
          coAm = true;
          if (giaiMa?.state === "configured") { choGoi.push(goi); giaiMa.decode(new EncodedAudioChunk({ type: "key", timestamp: ts, data: goi })); }
          ts += 20000;
        });
        s.thietBi = thietBi; s.tuGhi = tuGhi;
        return s;
      };
      the = await nghe(tb);
      noiLaiThe = async (moi) => {
        if (!dangChay || !the) return;
        try { the = await nghe(moi); trangThai(t("Đã nối lại thẻ, Relic nghe tiếp.", "Card reconnected, Relic is listening again.")); }
        catch { trangThai(t("Chưa nối lại được thẻ. Bấm Dừng rồi Bắt đầu lại.", "Couldn't reconnect the card. Tap Stop, then Start again.")); }
      };
      setTimeout(() => { if (dangChay && the && !coAm) trangThai(t("Thẻ chưa gửi âm thanh. Rút cáp sạc khỏi thẻ rồi bấm Dừng, Bắt đầu lại.", "The card isn't sending audio. Unplug its charging cable, then tap Stop and Start again.")); }, 4000);
      return true;
    } catch (e) { trangThai(e?.name === "NotFoundError" ? t("Chưa chọn thẻ.", "No card selected.") : t("Chưa kết nối được thẻ.", "Could not connect to the card.")); return false; }
  }
  async function batDau() {
    if (dangChay) return dung();
    dangChay = true;
    const ok = await batThe();
    if (!ok) { dangChay = false; return; }
    navigator.wakeLock?.request("screen").catch(() => {});
    el("pd-nut").textContent = t("Dừng", "Stop"); el("pd-nut").classList.add("dang");
    trangThai(t("Thẻ đang nghe…", "The card is listening…"));
  }
  async function dung() {
    if (dangNoi) chot();
    dangChay = false;
    const tuThe = !!the;
    proc?.disconnect(); ctx?.close().catch(() => {}); stream?.getTracks().forEach((x) => x.stop());
    if (the) { await the.dung(); if (the.tuGhi) await the.thietBi.luuGhi().catch(() => {}); }
    try { if (giaiMa?.state !== "closed") giaiMa?.close(); } catch {}
    stream = ctx = proc = the = giaiMa = noiLaiThe = null; dangNoi = false;
    if (el("pd-nut")) { el("pd-nut").textContent = t("Bắt đầu", "Start"); el("pd-nut").classList.remove("dang"); }
    trangThai(tuThe ? t("Đã dừng. Cuộc nói chuyện được lưu trên thẻ, đồng bộ như bản ghi thường.", "Stopped. The conversation is saved on the card and syncs like any other recording.") : t("Đã dừng.", "Stopped."));
  }

  window.moPhienDich = () => {
    if (DEMO) return alert(dich("Đây là bản xem thử. Đăng ký để dùng Phiên dịch."));
    const pd = el("pd");
    if (!pd.open) pd.showModal();
    pd.onclose = () => { if (dangChay) dung(); };
    el("pd-ds").dataset.trong = t("Bấm Bắt đầu rồi nói chuyện bình thường. Người kia nói gì, bản dịch tiếng Việt hiện ở đây. Bạn nói gì, Relic dịch sang tiếng của họ ngay bên dưới để bạn đọc hoặc đưa họ xem.", "Tap Start and talk as usual. What the other person says appears here in your language. What you say is translated into theirs right below, so you can read it out or show them.");
    veTen();
    if (!dangChay) trangThai("");
  };
  window.dongPhienDich = async () => { if (dangChay) await dung(); if (el("pd").open) el("pd").close(); };
  window.batPhienDich = batDau;
  window.dangPhienDich = () => dangChay;
  window.theDangNoiLai = (dang) => {
    if (!dangChay || !the) return;
    trangThai(dang ? t("Mất sóng Bluetooth với thẻ, Relic đang tự nối lại…", "Lost the Bluetooth link to the card, Relic is reconnecting…")
      : t("Chưa nối lại được thẻ. Để thẻ gần máy rồi bấm Dừng, Bắt đầu lại.", "Couldn't reconnect the card. Keep it close, then tap Stop and Start again."));
  };
  window.theDaNoiLai = (moi) => noiLaiThe?.(moi);
  window.lamMoiPhienDich = () => { ban = ""; try { localStorage.removeItem("relic_pd_ban"); } catch {} gan = []; el("pd-ds").innerHTML = ""; veTen(); };
})();

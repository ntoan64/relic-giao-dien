(() => {
  let moDB;
  const tam = new Map(), khoaTam = (id, chu) => chu + ":" + id;
  const boSung = b => { const t = tam.get(khoaTam(b.id, b.chu)); return t ? { ...b, ...t.sua, byte: b.byte + t.manh.reduce((s, x) => s + x.size, 0), loi: "Bộ nhớ lưu bị lỗi. Giữ app mở để gửi hoặc tải bản lưu trước khi thoát." } : b; };
  const ketQua = (r) => new Promise((ok, loi) => { r.onsuccess = () => ok(r.result); r.onerror = () => loi(r.error); });
  const db = () => moDB ??= new Promise((ok, loi) => {
    const r = indexedDB.open("relic-ban-ghi-cho", 1);
    r.onupgradeneeded = () => {
      r.result.createObjectStore("ban", { keyPath: "id" }).createIndex("chu", "chu");
      r.result.createObjectStore("manh", { keyPath: ["id", "so"] }).createIndex("ban", "id");
    };
    r.onsuccess = () => ok(r.result); r.onerror = () => { moDB = null; loi(r.error); };
    r.onblocked = () => { moDB = null; loi(new Error("Đóng tab Relic cũ rồi thử lại.")); };
  });
  async function chay(cheDo, viec) {
    const t = (await db()).transaction(["ban", "manh"], cheDo);
    const xong = new Promise((ok, loi) => { t.oncomplete = ok; t.onabort = t.onerror = () => loi(t.error || new Error("Chưa lưu được bản ghi.")); });
    try { const ra = await viec(t.objectStore("ban"), t.objectStore("manh")); await xong; return ra; }
    catch (e) { try { t.abort(); } catch {} await xong.catch(() => {}); throw e; }
  }
  const cua = async (ban, id, chu) => { const b = await ketQua(ban.get(id)); if (!b || !chu || b.chu !== chu) throw new Error("Không có bản lưu của tài khoản này."); return b; };
  window.khoGhiAm = {
    tao: (chu, loai) => chay("readwrite", async ban => {
      if (!chu) throw new Error("Cần đăng nhập trước khi ghi.");
      const b = { id: crypto.randomUUID(), chu, loai, luc: Date.now(), giay: 0, so: 0, byte: 0, dau: [], trang_thai: "dang_ghi" };
      await ketQua(ban.add(b)); return b;
    }),
    them: (id, chu, am, sua) => chay("readwrite", async (ban, manh) => {
      const b = await cua(ban, id, chu);
      await ketQua(manh.add({ id, so: b.so, am }));
      await ketQua(ban.put({ ...b, ...sua, id, chu, byte: b.byte + am.size, so: b.so + 1 }));
    }),
    sua: (id, chu, sua) => chay("readwrite", async ban => { const b = await cua(ban, id, chu); await ketQua(ban.put({ ...b, ...sua, id, chu })); }),
    giuTam: (id, chu, am, sua) => { const k = khoaTam(id, chu), t = tam.get(k) || { manh: [] }; t.manh.push(am); t.sua = sua; tam.set(k, t); },
    ds: chu => chay("readonly", ban => ketQua(ban.index("chu").getAll(chu))).then(ds => ds.map(boSung)),
    am: (id, chu) => chay("readonly", async (ban, manh) => {
      const b = await cua(ban, id, chu), ds = await ketQua(manh.index("ban").getAll(id));
      return { ...boSung(b), am: new Blob([...ds.sort((a, b) => a.so - b.so).map(x => x.am), ...(tam.get(khoaTam(id, chu))?.manh || [])], { type: b.loai }) };
    }),
    xoa: (id, chu) => chay("readwrite", async (ban, manh) => {
      await cua(ban, id, chu);
      for (const k of await ketQua(manh.index("ban").getAllKeys(id))) manh.delete(k);
      await ketQua(ban.delete(id));
    }).then(() => tam.delete(khoaTam(id, chu))),
  };
  window.chuKhoGhiAm = async () => {
    if (!ma) throw new Error("Cần đăng nhập trước khi ghi.");
    const bam = async s => Array.from(new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s))), x => x.toString(16).padStart(2, "0")).join("");
    const maCu = ma, phien = await bam(maCu);
    if (!duLieu || duLieuMa !== maCu) {
      let cu; try { cu = JSON.parse(nho.lay("relic_chu_ban_luu") || "null"); } catch {}
      if (cu?.phien === phien && typeof cu.chu === "string" && ma === maCu) return cu.chu;
      await taiTongQuan(false);
    }
    if (!duLieu || duLieuMa !== maCu || ma !== maCu) throw new Error("Chưa xác định được tài khoản của bản lưu. Bạn thử lại sau khi đăng nhập.");
    const chu = await bam(duLieu.taiKhoan?.email || maCu);
    nho.dat("relic_chu_ban_luu", JSON.stringify({ phien, chu })); return chu;
  };
  const dangGui = new Set(); let amCho = null;
  window.veBanGhiCho = async () => {
    const o = document.getElementById("ban-ghi-cho"); if (!o || !ma || DEMO) { if (o) o.hidden = true; return; }
    const maCu = ma;
    try {
      const ds = (await khoGhiAm.ds(await chuKhoGhiAm())).sort((a, b) => b.luc - a.luc);
      if (ma !== maCu) return;
      o.hidden = !ds.length;
      document.getElementById("ds-ban-ghi-cho").innerHTML = ds.map(b => `<div class="dong"><div class="noi"><b>${an(new Date(b.luc).toLocaleString(laEN ? "en-GB" : "vi-VN"))}</b><p class="mo">${Math.round(b.byte / 1024)} KB · ${Math.round(b.giay)}s</p>${b.trang_thai === "dang_ghi" ? `<p class="mo">${dich("Bản ghi bị gián đoạn. Bạn nghe lại trước khi gửi.")}</p>` : ""}${b.loi ? `<p class="mo" role="status">${an(b.loi)}</p>` : ""}<div class="hang-nut" style="margin-top:8px;margin-bottom:0"><button class="nut phu nho" data-goi="ngheBanGhiCho" data-a0="${an(b.id)}">${dich("Nghe lại")}</button><button class="nut nho" data-goi="guiBanGhiCho" data-a0="${an(b.id)}" ${dangGui.has(b.id) ? "disabled" : ""}>${dich(dangGui.has(b.id) ? "Đang gửi…" : "Gửi bản ghi")}</button><button class="nut phu nho" data-goi="boBanGhiCho" data-a0="${an(b.id)}" ${dangGui.has(b.id) ? "disabled" : ""}>${dich("Bỏ bản lưu")}</button></div></div></div>`).join("");
      o.querySelectorAll('[data-goi="ngheBanGhiCho"]').forEach(n => {
        const b = document.createElement("button"); b.className = "nut phu nho"; b.dataset.goi = "taiBanGhiCho"; b.dataset.a0 = n.dataset.a0; b.textContent = dich("Tải bản lưu"); n.after(b);
      });
    } catch { o.hidden = true; }
  };
  window.ngheBanGhiCho = async id => {
    try {
      if (amCho) { amCho.pause(); URL.revokeObjectURL(amCho.src); }
      const b = await khoGhiAm.am(id, await chuKhoGhiAm());
      amCho = new Audio(URL.createObjectURL(b.am)); const a = amCho;
      a.onended = () => URL.revokeObjectURL(a.src); await a.play();
    } catch { alert("Chưa phát được bản lưu này."); }
  };
  window.taiBanGhiCho = async id => {
    try {
      const b = await khoGhiAm.am(id, await chuKhoGhiAm());
      const a = document.createElement("a"), u = URL.createObjectURL(b.am); a.href = u;
      a.download = `relic-${id}.${b.loai.includes("mp4") ? "m4a" : "webm"}`; a.click(); setTimeout(() => URL.revokeObjectURL(u), 5000);
    } catch { alert("Chưa tải được bản lưu. Kiểm tra tài khoản rồi thử lại."); }
  };
  window.boBanGhiCho = async id => {
    if (dangGui.has(id) || !await hoi("Bỏ bản lưu trên máy? Nếu chưa gửi, bạn sẽ mất bản ghi này.")) return;
    await khoGhiAm.xoa(id, await chuKhoGhiAm()); veBanGhiCho();
  };
  const khoaSoPhan = (p) => `relic_so_phan:${p}`;
  async function guiPhanDai(b, id, chu, maCu) {
    if (Number.isInteger(b.so_phan)) nho.dat(khoaSoPhan(b.phien_dai), String(b.so_phan));
    const r = await fetch("/api/ghi-am/phan", { method: "POST", headers: { "X-Khoa": maCu, "X-Ban-Gui": b.phien_dai, "X-Phan": String(b.phan), "X-Giay": String(Math.max(1, Math.round(b.giay))), "Content-Type": b.loai, ...(b.im_lang ? { "X-Im-Lang": "1" } : {}) }, body: b.am });
    const d = await r.json().catch(() => ({}));
    if (!r.ok) throw new Error(dich(d.loi) || dich("Chưa gửi được bản ghi."));
    await khoGhiAm.xoa(id, chu);
    const so = Number(nho.lay(khoaSoPhan(b.phien_dai)));
    const con = (await khoGhiAm.ds(chu)).some((x) => x.phien_dai === b.phien_dai);
    if (!so || con || ma !== maCu) return true;
    const x = await fetch("/api/ghi-am/xong", { method: "POST", headers: { "X-Khoa": maCu, "Content-Type": "application/json" }, body: JSON.stringify({ ban_gui: b.phien_dai, so_phan: so }) });
    const kq = await x.json().catch(() => ({}));
    if (x.status === 409) return true;
    if (!x.ok) throw new Error(dich(kq.loi) || dich("Chưa gửi được bản ghi."));
    nho.xoa?.(khoaSoPhan(b.phien_dai));
    const ds = dangXuLy(); ds.push({ luc: Number(kq.luc_gui) || Date.now(), giay: 0, ban_gui_id: b.phien_dai });
    nho.dat("relic_dang_xu_ly", JSON.stringify(ds)); bong(kq.chu, "bot"); hienChoHuy(kq); trangThai(""); taiTongQuan();
    return true;
  }
  window.guiBanGhiCho = async id => {
    if (dangGui.has(id)) return false;
    let chu;
    try { chu = await chuKhoGhiAm(); } catch { alert("Chưa xác định được tài khoản của bản lưu. Bạn thử lại sau khi đăng nhập."); return false; }
    const maCu = ma; dangGui.add(id); veBanGhiCho();
    try {
      const b = await khoGhiAm.am(id, chu);
      if (!b.am.size) throw new Error(dich("Bản lưu chưa có âm thanh."));
      if (b.phien_dai) return await guiPhanDai(b, id, chu, maCu);
      const r = await fetch("/api/ghi-am", { method: "POST", headers: { "X-Khoa": maCu, "X-Ban-Gui": id, "X-Nguon": "dien-thoai", "X-Giay": String(b.giay), "Content-Type": b.loai, ...(b.im_lang ? { "X-Im-Lang": "1" } : {}), ...(b.dau.length ? { "X-Danh-Dau": b.dau.join(",") } : {}), ...(b.go?.length ? { "X-Ghi-Chu-Moc": encodeURIComponent(JSON.stringify(b.go)) } : {}) }, body: b.am });
      const d = await r.json(); if (!r.ok) throw new Error(dich(d.loi) || dich("Chưa gửi được bản ghi."));
      await khoGhiAm.xoa(id, chu);
      if (ma === maCu) {
        const ds = dangXuLy(); if (!ds.some(x => x.ban_gui_id === id)) ds.push({ luc: Number(d.luc_gui) || Date.now(), giay: b.giay, ban_gui_id: id });
        nho.dat("relic_dang_xu_ly", JSON.stringify(ds)); bong(d.chu, "bot"); hienChoHuy(d); taiTongQuan();
      }
      return true;
    } catch (e) {
      await khoGhiAm.sua(id, chu, { loi: e.message || dich("Chưa gửi được bản ghi."), trang_thai: "cho_gui" }).catch(() => {});
      if (ma === maCu) trangThai(tam.has(khoaTam(id, chu)) ? "Bộ nhớ lưu bị lỗi. Giữ app mở để gửi hoặc tải bản lưu trước khi thoát." : "Bản ghi vẫn được giữ trên máy. Vào Bản ghi để gửi lại.");
      return false;
    } finally { dangGui.delete(id); veBanGhiCho(); }
  };
})();

(function (g) {
  function taoMayGiaLap(layGio = Date.now) {
    const nghe = new Map(), cho = [];
    let noi = false, ghi = false, giu = null, dangDongBo = null;
    const loi = () => { if (!noi) throw new Error('Máy giả lập đang ngắt kết nối.'); };
    const phat = async (ten, du) => {
      const ds = nghe.get(ten);
      if (!ds?.size) throw new Error('Chưa có bên nhận sự kiện máy.');
      for (const ham of ds) if (await ham(du) === false) throw new Error('Chưa gửi được bản ghi từ máy.');
    };
    const dongBo = () => {
      if (dangDongBo) return dangDongBo;
      dangDongBo = (async () => { while (noi && cho.length) { const f = cho[0]; await phat(f.ten, f.du); cho.shift(); } })()
        .finally(() => { dangDongBo = null; });
      return dangDongBo;
    };
    const gui = async (ten, du) => {
      if (ten === 'file') { cho.push({ ten, du }); if (noi) await dongBo(); }
      else if (noi) await phat(ten, du);
    };
    return {
      laGiaLap: true,
      async timMay() { return { ds: [{ ma_may: 'RELIC-GIA-LAP', ten: 'Máy Relic giả lập' }] }; },
      async ghep() { noi = true; },
      async trangThai() { return { pin: 80, dang_ket_noi: noi, dang_ghi: ghi, cho_dong_bo: cho.length }; },
      addListener(ten, ham) {
        if (!nghe.has(ten)) nghe.set(ten, new Set());
        nghe.get(ten).add(ham);
        return { remove: () => nghe.get(ten).delete(ham) };
      },
      ngat() { noi = false; giu = null; },
      async noiLai() { noi = true; await dongBo(); },
      batListen() { loi(); if (ghi) throw new Error('Record đang ghi.'); ghi = true; },
      async dungListen(am) {
        if (!ghi) throw new Error('Record chưa bắt đầu.');
        if (!am?.base64) throw new Error('Chọn file âm thanh thử trước.');
        ghi = false; await gui('file', am);
      },
      giuAction() { loi(); if (giu !== null) return; giu = layGio(); },
      async thaAction(am, huy = false) {
        const tu = giu; giu = null;
        if (tu === null || huy || !noi || layGio() - tu < 300) return false;
        if (!am?.base64) throw new Error('Chọn file âm thanh thử trước.');
        await gui('action', am); return true;
      }
    };
  }
  if (typeof module === 'object' && module.exports) module.exports = { taoMayGiaLap };
  if (!g.document || !['localhost', '127.0.0.1', '[::1]'].includes(g.location.hostname)
    || new URLSearchParams(g.location.search).get('gia-lap-may') !== '1' || g.Capacitor?.isNativePlatform?.()) return;
  const may = taoMayGiaLap();
  g.Capacitor = { ...g.Capacitor, Plugins: { ...g.Capacitor?.Plugins, RelicMay: may } };
  g.document.addEventListener('DOMContentLoaded', () => {
    const the = g.document.getElementById('kq-ket-noi')?.parentElement;
    if (!the) return;
    const o = g.document.createElement('fieldset'); o.id = 'may-gia-lap';
    const chu = (s) => typeof dich === 'function' ? dich(s) : s;
    const them = (ten, noiDung) => { const n = g.document.createElement(ten); n.textContent = chu(noiDung); o.append(n); return n; };
    them('legend', 'Máy giả lập — chỉ thử local');
    them('p', 'Chọn âm thanh có sẵn để thử sự kiện máy. Không thu micro, không mô phỏng chất lượng Bluetooth. File được gửi tới máy chủ local khi dừng Record hoặc thả Action.');
    const nhanFile = them('label', 'File âm thanh thử');
    const file = g.document.createElement('input'); file.type = 'file'; file.accept = 'audio/*'; nhanFile.append(file);
    let am = null;
    const tt = them('p', 'Chưa kết nối'); tt.setAttribute('role', 'status');
    const thongBao = (s) => { tt.textContent = chu(s); };
    const nut = (s, ham) => { const n = them('button', s); n.type = 'button'; n.className = 'nut phu nho'; n.addEventListener('click', async () => { try { await ham(); } catch (e) { thongBao(e.message); } }); return n; };
    file.addEventListener('change', async () => {
      am = null; const f = file.files[0]; if (!f) return;
      if (f.size > 20 * 1024 * 1024 || !f.size) return thongBao('Chọn file âm thanh từ 1 byte đến 20 MB.');
      const duocChon = f;
      const base64 = await new Promise((resolve, reject) => { const r = new FileReader(); r.onload = () => resolve(String(r.result).split(',')[1]); r.onerror = reject; r.readAsDataURL(f); }).catch(() => null);
      if (file.files[0] !== duocChon) return;
      if (!base64) return thongBao('Không đọc được file âm thanh.');
      am = { base64, loai: f.type || 'application/octet-stream' }; thongBao('Đã chọn file thử.');
    });
    nut('Kết nối giả lập', async () => { await may.noiLai(); thongBao('Đã kết nối giả lập.'); });
    nut('Ngắt giả lập', () => { may.ngat(); thongBao('Đã ngắt giả lập. Record vẫn giữ trạng thái ghi.'); });
    nut('Bắt đầu Record', () => { if (!am) throw new Error('Chọn file âm thanh thử trước.'); may.batListen(); thongBao('Record đang ghi (giả lập).'); });
    nut('Dừng Record', async () => { await may.dungListen(am); thongBao((await may.trangThai()).dang_ket_noi ? 'Đã phát sự kiện file thử.' : 'File thử chờ kết nối lại.'); });
    const action = them('button', 'Giữ để thử Action'); action.type = 'button'; action.className = 'nut';
    const giu = () => { try { if (!am) throw new Error('Chọn file âm thanh thử trước.'); may.giuAction(); thongBao('Đang giữ Action (giả lập).'); } catch (e) { thongBao(e.message); } };
    const tha = async (huy = false) => { try { const daGui = await may.thaAction(am, huy); thongBao(daGui ? 'Đã phát sự kiện Action thử.' : 'Action đã bỏ qua.'); } catch (e) { thongBao(e.message); } };
    action.addEventListener('pointerdown', (e) => { if (e.button !== 0) return; action.setPointerCapture(e.pointerId); giu(); });
    action.addEventListener('pointerup', () => tha());
    action.addEventListener('pointercancel', () => tha(true));
    action.addEventListener('keydown', (e) => { if (!e.repeat && [' ', 'Enter'].includes(e.key)) { e.preventDefault(); giu(); } });
    action.addEventListener('keyup', (e) => { if ([' ', 'Enter'].includes(e.key)) { e.preventDefault(); tha(); } });
    action.addEventListener('blur', () => tha(true));
    g.addEventListener('blur', () => tha(true));
    the.append(o);
  });
})(typeof window === 'object' ? window : globalThis);

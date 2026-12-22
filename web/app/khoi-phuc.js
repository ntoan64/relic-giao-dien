(() => {
  if (window.RelicKhoiPhuc) return;
  const url = new URL(location.href);
  let ve = url.searchParams.get('dat_lai') || '';
  if (ve) {
    url.searchParams.delete('dat_lai');
    history.replaceState(history.state, '', url.pathname + url.search + url.hash);
  }
  let moTrang;
  window.RelicKhoiPhuc = Object.freeze({ mo: () => moTrang?.() });
  function khoiTao() {
    const vao = document.getElementById('vao'), dangNhap = vao?.querySelector('.vao-hop');
    if (!vao || !dangNhap) return;
    const chu = (vi, en) => document.documentElement.lang === 'en' ? en : vi;
    const el = (ten, lop, noi) => { const x = document.createElement(ten); if (lop) x.className = lop; if (noi) x.textContent = noi; return x; };
    const nut = (noi, lop = 'nut rong') => { const n = el('button', lop, noi); n.type = 'button'; return n; };
    const trang = el('section', 'relic-khoi-phuc'); trang.id = 'relic-khoi-phuc'; trang.hidden = true; trang.setAttribute('aria-labelledby', 'khoi-phuc-tieu');
    const quayLai = nut(chu('Quay lại đăng nhập', 'Back to sign in'), 'khoi-phuc-quay-lai');
    const mui = el('span', '', '‹'); mui.setAttribute('aria-hidden', 'true'); quayLai.prepend(mui);
    const than = el('div', 'khoi-phuc-than');
    const bieu = el('div', 'khoi-phuc-bieu'); bieu.setAttribute('aria-hidden', 'true');
    bieu.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><rect x="5" y="10" width="14" height="11" rx="3"/><path d="M8 10V7a4 4 0 0 1 8 0v3M12 14v3"/></svg>';
    const tieu = el('h1'); tieu.id = 'khoi-phuc-tieu'; tieu.tabIndex = -1;
    const moTa = el('p', 'khoi-phuc-mo-ta');
    const form = el('form'); form.id = 'form-khoi-phuc';
    const nhanEmail = el('label', '', chu('Email tài khoản', 'Account email')); nhanEmail.htmlFor = 'khoi-phuc-email';
    const email = el('input'); email.id = 'khoi-phuc-email'; email.type = 'email'; email.required = true; email.autocomplete = 'email'; email.inputMode = 'email'; email.autocapitalize = 'none'; email.spellcheck = false; email.placeholder = chu('ten@gmail.com', 'name@gmail.com'); email.maxLength = 254;
    const hangEmail = el('div', 'khoi-phuc-email'); hangEmail.append(nhanEmail, email);
    const matKhau = el('div', 'khoi-phuc-mat-khau');
    function taoO(id, ten) {
      const nhan = el('label', '', ten); nhan.htmlFor = id;
      const o = el('input'); o.id = id; o.type = 'password'; o.required = true; o.minLength = 8; o.maxLength = 128; o.autocomplete = 'new-password';
      matKhau.append(nhan, o); return o;
    }
    const mk = taoO('khoi-phuc-mk', chu('Mật khẩu mới', 'New password'));
    const goiY = el('p', 'khoi-phuc-goi-y', chu('Ít nhất 8 ký tự. Nên kết hợp chữ, số và ký hiệu.', 'Use at least 8 characters. A mix of letters, numbers and symbols is recommended.')); goiY.id = 'khoi-phuc-goi-y'; mk.setAttribute('aria-describedby', goiY.id); mk.after(goiY);
    const mk2 = taoO('khoi-phuc-mk2', chu('Nhập lại mật khẩu mới', 'Confirm new password'));
    const hien = nut(chu('Hiện mật khẩu', 'Show passwords'), 'khoi-phuc-hien'); hien.setAttribute('aria-pressed', 'false'); matKhau.append(hien);
    hien.addEventListener('click', () => { const bat = mk.type === 'password'; mk.type = mk2.type = bat ? 'text' : 'password'; hien.setAttribute('aria-pressed', String(bat)); hien.textContent = bat ? chu('Ẩn mật khẩu', 'Hide passwords') : chu('Hiện mật khẩu', 'Show passwords'); });
    const loi = el('p', 'loi-form'); loi.id = 'khoi-phuc-loi'; loi.setAttribute('role', 'alert');
    const gui = nut(''); gui.type = 'submit'; gui.id = 'khoi-phuc-gui';
    const ketNoi = el('div', 'ket-noi-khac'); ketNoi.hidden = true;
    form.append(hangEmail, matKhau, ketNoi, loi, gui);
    async function veKetNoi() {
      ketNoi.hidden = true; ketNoi.textContent = '';
      const r = await fetch('/api/tk/ket-noi-ve', { method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify({ ve }) }).catch(() => null);
      const ds = (await r?.json().catch(() => null))?.ds ?? [];
      if (!ds.length || cheDo !== 'dat-lai') return;
      const ngay = (x) => x ? `${x.slice(8, 10)}/${x.slice(5, 7)}/${x.slice(0, 4)}` : '';
      const ten = { 'Phím tắt': chu('Phím tắt', 'Shortcut'), 'Link lịch': chu('Link lịch', 'Calendar link') };
      ketNoi.append(el('p', 'mo', chu('Các kết nối khác đang vào được tài khoản này:', 'Other connections that can open this account:')));
      const ul = el('ul'); for (const k of ds) { const li = el('li'); li.append(el('b', '', ten[k.ten] ?? k.ten), ' ', el('small', 'mo', k.lan_cuoi ? `${chu('dùng lần cuối', 'last used')} ${ngay(k.lan_cuoi)}` : '')); ul.append(li); }
      const nhan = el('label', 'chon-dong'), o = document.createElement('input'); o.type = 'checkbox'; o.checked = true; o.id = 'khoi-phuc-tat'; nhan.append(o, ' ', chu('Tắt luôn các kết nối này', 'Turn these off too'));
      ketNoi.append(ul, nhan); ketNoi.hidden = false;
    }
    const kq = el('div', 'khoi-phuc-kq'); kq.hidden = true; kq.setAttribute('role', 'status'); kq.setAttribute('aria-live', 'polite');
    const kqTen = el('h2'), kqChu = el('p'), meo = el('p', 'khoi-phuc-meo', chu('Chưa thấy thư? Kiểm tra mục Spam hoặc Quảng cáo. Liên kết có hiệu lực trong 1 giờ.', 'No email yet? Check Spam or Promotions. The link is valid for 1 hour.'));
    const guiLai = nut(chu('Gửi lại liên kết', 'Resend link'), 'nut phu rong');
    const doiEmail = nut(chu('Dùng email khác', 'Use another email'), 'lk');
    const vaoApp = nut(chu('Vào Relic', 'Continue to Relic'));
    kq.append(kqTen, kqChu, meo, guiLai, doiEmail, vaoApp);
    const linkMoi = nut(chu('Yêu cầu liên kết mới', 'Request a new link'), 'lk'); linkMoi.hidden = true;
    const hoTro = el('p', 'khoi-phuc-ho-tro', chu('Cần trợ giúp thêm? ', 'Need more help? '));
    const linkHoTro = el('a', '', chu('Trung tâm hỗ trợ', 'Help center')); linkHoTro.href = '/ho-tro'; linkHoTro.target = '_blank'; linkHoTro.rel = 'noopener'; hoTro.append(linkHoTro);
    than.append(bieu, tieu, moTa, form, kq, linkMoi, hoTro); trang.append(quayLai, than); vao.append(trang);
    let cheDo = 'yeu-cau', daDay = false, luot = 0, dangGui = false, huy, dem, conLai = 0, phienMoi = '';
    const datLoi = s => { loi.textContent = s; };
    function dungDem() { clearInterval(dem); dem = null; conLai = 0; }
    function batDem() {
      dungDem(); conLai = 60;
      const capNhat = () => { guiLai.disabled = conLai > 0 || dangGui; guiLai.textContent = conLai > 0 ? chu(`Gửi lại sau ${conLai} giây`, `Resend in ${conLai}s`) : chu('Gửi lại liên kết', 'Resend link'); };
      capNhat(); dem = setInterval(() => { conLai--; capNhat(); if (conLai <= 0) { clearInterval(dem); dem = null; } }, 1000);
    }
    function hienTrang(c) {
      cheDo = c; luot++; huy?.abort(); dangGui = false; dungDem();
      vao.hidden = false; document.getElementById('chao')?.setAttribute('hidden', ''); dangNhap.hidden = true; trang.hidden = false; vao.classList.add('dang-khoi-phuc');
      form.hidden = false; kq.hidden = true; linkMoi.hidden = true; hangEmail.hidden = c !== 'yeu-cau'; email.disabled = c !== 'yeu-cau'; matKhau.hidden = c !== 'dat-lai'; mk.disabled = mk2.disabled = c !== 'dat-lai'; mk.value = mk2.value = ''; mk.type = mk2.type = 'password'; hien.setAttribute('aria-pressed', 'false'); hien.textContent = chu('Hiện mật khẩu', 'Show passwords'); gui.disabled = false; datLoi('');
      tieu.textContent = c === 'yeu-cau' ? chu('Đặt lại mật khẩu', 'Reset password') : chu('Đặt mật khẩu mới', 'Set a new password');
      moTa.textContent = c === 'yeu-cau' ? chu('Nhập email tài khoản. Relic gửi liên kết đặt mật khẩu mới, hết hạn sau 1 giờ.', 'Enter your account email. Relic sends a link to set a new password; it expires in 1 hour.') : chu('Chọn mật khẩu mới cho tài khoản Relic của bạn.', 'Choose a new password for your Relic account.');
      gui.textContent = c === 'yeu-cau' ? chu('Gửi liên kết', 'Send link') : chu('Lưu mật khẩu mới', 'Save new password');
      ketNoi.hidden = true; if (c === 'dat-lai' && ve) veKetNoi();
      vao.scrollTop = 0; requestAnimationFrame(() => tieu.focus({ preventScroll:true }));
    }
    moTrang = () => {
      if (!trang.hidden && cheDo === 'yeu-cau') return;
      email.value = document.getElementById('vao-email')?.value.trim() || email.value;
      ve = ''; phienMoi = ''; hienTrang('yeu-cau');
      if (location.hash !== '#quen-mat-khau') { history.pushState(history.state, '', '#quen-mat-khau'); daDay = true; }
    };
    function dongTrang() {
      luot++; huy?.abort(); dungDem(); ve = phienMoi = ''; mk.value = mk2.value = ''; trang.hidden = true; dangNhap.hidden = false; vao.classList.remove('dang-khoi-phuc');
      if (email.value) document.getElementById('vao-email').value = email.value;
      window.cheDoVao?.('dn'); document.getElementById('vao-email')?.focus({ preventScroll:true });
    }
    quayLai.addEventListener('click', () => { dongTrang(); if (daDay && location.hash === '#quen-mat-khau') { daDay = false; history.back(); } else if (location.hash === '#quen-mat-khau') history.replaceState(history.state, '', location.pathname + location.search); });
    window.addEventListener('hashchange', () => { if (location.hash === '#quen-mat-khau') { if (trang.hidden) hienTrang('yeu-cau'); } else if (!trang.hidden) dongTrang(); });
    doiEmail.addEventListener('click', () => { hienTrang('yeu-cau'); email.focus(); });
    linkMoi.addEventListener('click', () => { ve = ''; moTrang(); });
    vaoApp.addEventListener('click', () => { const ma = phienMoi; dongTrang(); if (location.hash === '#quen-mat-khau') history.replaceState(history.state, '', location.pathname + location.search); if (ma) window.luuMa?.(ma); });
    async function guiYeuCau() {
      if (dangGui || !form.reportValidity()) return;
      if (cheDo === 'dat-lai' && mk.value !== mk2.value) { datLoi(chu('Hai mật khẩu chưa giống nhau. Vui lòng nhập lại.', 'The passwords do not match. Please try again.')); mk2.focus(); return; }
      const lan = ++luot, dangDat = cheDo === 'dat-lai'; dangGui = true; gui.disabled = guiLai.disabled = true; gui.textContent = chu('Đang xử lý…', 'Working…'); datLoi('');
      huy = new AbortController(); const hetGio = setTimeout(() => huy.abort(), 15000);
      try {
        const r = await fetch(dangDat ? '/api/tk/dat-lai-mk' : '/api/tk/quen-mk', { method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify(dangDat ? {ve, mat_khau:mk.value, tat_ket_noi: document.getElementById('khoi-phuc-tat')?.checked !== false} : {email:email.value.trim().toLowerCase()}), signal:huy.signal });
        const d = await r.json().catch(() => ({}));
        if (lan !== luot) return;
        if (!r.ok) {
          if (dangDat && r.status === 400) linkMoi.hidden = false;
          let thongBao = d.loi;
          if (r.status === 429) thongBao = chu('Bạn đã gửi nhiều yêu cầu. Vui lòng thử lại sau.', 'Too many requests. Please try again later.');
          else if (thongBao === 'Chưa bật gửi mail. Liên hệ Relic để đặt lại mật khẩu.') thongBao = chu('Chức năng gửi email hiện chưa sẵn sàng. Vui lòng liên hệ Trung tâm hỗ trợ.', 'Password reset emails are not available yet. Please contact the Help center.');
          else if (dangDat && r.status === 400) thongBao = chu('Liên kết đã hết hạn hoặc đã dùng. Hãy yêu cầu liên kết mới.', 'This link has expired or has already been used. Request a new link.');
          throw new Error(thongBao || chu('Chưa xử lý được yêu cầu. Vui lòng thử lại.', 'We could not process your request. Please try again.'));
        }
        if (dangDat && !d.ma) throw new Error(chu('Chưa xử lý được yêu cầu. Vui lòng thử lại.', 'We could not process your request. Please try again.'));
        form.hidden = true; kq.hidden = false; meo.hidden = guiLai.hidden = doiEmail.hidden = dangDat; vaoApp.hidden = !dangDat;
        if (dangDat) { phienMoi = d.ma; ve = ''; mk.value = mk2.value = ''; kqTen.textContent = chu('Đã đổi mật khẩu', 'Password updated'); kqChu.textContent = chu('Bạn có thể tiếp tục dùng Relic với mật khẩu mới.', 'You can now continue with your new password.'); }
        else { kqTen.textContent = chu('Kiểm tra email của bạn', 'Check your email'); kqChu.textContent = chu('Nếu email này có tài khoản Relic, bạn sẽ nhận được liên kết đặt lại mật khẩu.', 'If this email has a Relic account, you will receive a password reset link.'); batDem(); }
      } catch (e) {
        if (lan !== luot) return;
        form.hidden = false; kq.hidden = true;
        datLoi(e.name === 'AbortError' || e instanceof TypeError ? chu('Không thể kết nối. Kiểm tra mạng rồi thử lại.', 'Cannot connect. Check your connection and try again.') : e.message);
      } finally {
        clearTimeout(hetGio);
        if (lan === luot) { dangGui = false; gui.disabled = false; guiLai.disabled = conLai > 0; gui.textContent = dangDat ? chu('Lưu mật khẩu mới', 'Save new password') : chu('Gửi liên kết', 'Send link'); }
      }
    }
    form.addEventListener('submit', e => { e.preventDefault(); guiYeuCau(); });
    guiLai.addEventListener('click', () => { if (conLai <= 0) guiYeuCau(); });
    window.quenMatKhau = () => moTrang();
    const nutQuen = document.getElementById('vao-quen');
    if (nutQuen) { nutQuen.hidden = false; new MutationObserver(() => { if (nutQuen.hidden) nutQuen.hidden = false; }).observe(nutQuen, {attributes:true, attributeFilter:['hidden']}); }
    if (ve) hienTrang('dat-lai'); else if (location.hash === '#quen-mat-khau') hienTrang('yeu-cau');
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', khoiTao, {once:true}); else khoiTao();
})();

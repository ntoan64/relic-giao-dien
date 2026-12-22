let quyenGoi = null;
const linkChatAI = (ten) => /claude/i.test(ten) ? "https://claude.ai/new" : /chatgpt|openai|gpt/i.test(ten) ? "https://chatgpt.com/" : /gemini/i.test(ten) ? "https://gemini.google.com/app" : /grok/i.test(ten) ? "https://grok.com/" : "";
let khoaRiengCo = null;
const moCheDo = (m) => m === "relic" || !quyenGoi || (m.startsWith("rieng-") ? !!quyenGoi.khoa_rieng && (!khoaRiengCo || !!khoaRiengCo[m.slice(6)]) : quyenGoi.che_do_cao);
const LA_APP = !!window.Capacitor?.isNativePlatform?.();
document.documentElement.classList.toggle("la-web", !LA_APP);
const $ = (id) => document.getElementById(id);
const tien = (n) => laEN || duLieu?.ai?.ngon_ngu === "en" ? Math.round(n || 0).toLocaleString("en-US", { style: "currency", currency: "VND" }) : Math.round(n || 0).toLocaleString("vi-VN") + "đ";
const an = (s) => String(s ?? "").replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
const nho = { lay: (k) => { try { return localStorage.getItem(k); } catch { return null; } }, dat: (k, v) => { try { localStorage.setItem(k, v); } catch {} }, xoa: (k) => { try { localStorage.removeItem(k); } catch {} } };
const maCho = { lay: () => { try { return sessionStorage.getItem("relic_ma_may"); } catch { return null; } }, dat: (v) => { try { sessionStorage.setItem("relic_ma_may", v); } catch {} }, xoa: () => { try { sessionStorage.removeItem("relic_ma_may"); } catch {} } };
try { localStorage.removeItem("relic_ma_may"); } catch {}
let duLieu = null, duLieuMa = null, tongQuanDangTai = null, tongQuanCanTai = false, tongQuanDaTai = 0;
const mucHoSoDangTai = new Map();
const trong = (bieu, tieu, mo) => `<div class="trong">${bieu ? `<div class="bieu">${bieu}</div>` : ""}<b>${tieu}</b>${mo}</div>`;

const MA_MAY_LINK = /^relic[-\s]?[a-z0-9]{4}[-\s]?[a-z0-9]{4}$/i;
(() => {
  const q = new URLSearchParams(location.search), trongHash = /^#ma=/.test(location.hash), maLink = trongHash ? decodeURIComponent(location.hash.slice(4)) : q.get("ma");
  if (maLink === null) return;
  if (MA_MAY_LINK.test(maLink)) maCho.dat(maLink.trim().toUpperCase());
  q.delete("ma");
  history.replaceState(null, "", location.pathname + (q.size ? "?" + q : "") + (trongHash ? "" : location.hash));
})();
let ma = nho.lay("relic_ma");
function luuMa(m) { if (!m?.trim()) return; if (ma !== m.trim()) { duLieu = null; duLieuMa = null; tongQuanDaTai = 0; } ma = m.trim(); nho.dat("relic_ma", ma); luuMaChoSW();
  const sau = new URLSearchParams(location.search).get("sau"); if (sau && /^\/[a-z0-9-]*$/.test(sau)) return location.replace(sau);
  history.replaceState(null, "", location.pathname + location.hash); $("vao").hidden = true; taiTongQuan(false); moKetNoiAI();
  const maMoi = maCho.lay();
  if (maMoi) setTimeout(() => hoi(laEN ? `Add this card (${maMoi}) to your account?` : `Thêm thẻ này (${maMoi}) vào tài khoản?`, laEN ? "Add card" : "Thêm thẻ").then((co) => co ? kichHoat(maMoi, true) : maCho.xoa()));
  setTimeout(nhanLoiMoi); }
function vaoApp(m) {
  const sau = nho.lay("relic_sau_dang_nhap"); nho.xoa("relic_sau_dang_nhap");
  if (sau && /^\/app\/cho-phep\.html\?[^#]*$/.test(sau)) { luuMa(m); return location.replace(sau); }
  const dong = window.RelicMoDau?.chuyen(dich("Đang mở Relic…"));
  luuMa(m);
  Promise.race([taiTongQuan(false), new Promise((r) => setTimeout(r, 2000))]).finally(() => setTimeout(() => dong?.(), 350));
}
function moKetNoiAI() {
  if (location.hash !== "#ket-noi-ai" || !ma || DEMO) return;
  moTab("cai"); chonMuc("ai");
  [500, 1500].forEach((t) => setTimeout(() => $("cai-ai").scrollIntoView({ block: "start" }), t));
}
window.addEventListener("hashchange", moKetNoiAI);
setTimeout(moKetNoiAI, 600);
const HD_AI = { chung: "Mở phần kết nối (Connectors hoặc MCP) trong AI bạn đang dùng, chọn thêm kết nối tuỳ chỉnh rồi dán link." };
const TEN_NK = { dang_nhap: "Đăng nhập", ai_doc: "AI đọc dữ liệu", ai_ghi: "AI sửa hoặc đề xuất", ai_noi: "Tạo link kết nối AI", ai_ngat: "Ngắt kết nối AI", kich_hoat: "Kích hoạt máy Relic", ghep_may: "Ghép thẻ Relic", lich_link: "Tạo link lịch Google", chia_se_link: "Tạo link xem bản ghi", tat_link: "Tắt link xem bản ghi", vao_nhom: "Vào nhóm", doi_mat_khau: "Đã đổi mật khẩu", dat_lai_mat_khau: "Đã đặt lại mật khẩu", dang_xuat_het: "Đã đăng xuất khỏi mọi thiết bị", gan_dang_nhap: "Gắn cách đăng nhập", go_dang_nhap: "Gỡ cách đăng nhập" };
const ICON_NK = { dang_nhap: "nk_dang_nhap", ai_doc: "nk_ai_doc", ai_ghi: "nk_ai_ghi", ai_noi: "nk_ai_noi", ai_ngat: "nk_ai_ngat", kich_hoat: "nk_kich_hoat", ghep_may: "nk_ghep_may", lich_link: "lich", chia_se_link: "nk_chia_se", tat_link: "nk_tat_link", vao_nhom: "nhom", doi_mat_khau: "nk_doi_mk", dat_lai_mat_khau: "nk_doi_mk", dang_xuat_het: "nk_dang_xuat_het", gan_dang_nhap: "nk_dang_nhap", go_dang_nhap: "nk_dang_nhap" };
const CONG_CU_AI = { tim_ban_ghi: "tìm bản ghi", xem_ban_ghi: "xem bản ghi", trich_nguon: "trích câu gốc", tong_ket: "xem tổng kết", viec_dang_theo_doi: "xem việc theo dõi", them_viec_theo_doi: "đề xuất việc", sua_viec_theo_doi: "sửa việc", bo_viec_theo_doi: "bỏ việc", xong_viec_theo_doi: "đánh dấu xong việc", nhac_sap_toi: "xem nhắc sắp tới" };
const chiTietNK = (c) => String(c ?? "").replace(/[a-z]+(?:_[a-z]+)+/g, (t) => CONG_CU_AI[t] ? dich(CONG_CU_AI[t]) : t);
async function doiNhatKy(n) {
  if (n === "0" && !await hoi("Không lưu nhật ký hoạt động? Nhật ký cũ sẽ bị xoá và bạn sẽ không xem lại được ai đã đăng nhập hay AI nào đã đọc dữ liệu.")) return veNhatKy();
  try { await guiJSON("/api/nhat-ky", { ngay: Number(n) }); } catch (e) { alert(e.message); }
  veNhatKy();
}
async function veNhatKy() {
  const d = await api("/api/nhat-ky").catch(() => null);
  if (d) $("nk-ngay").value = String(d.ngay);
  $("ds-nhat-ky").innerHTML = d?.ds?.length ? d.ds.map((k) => `<div class="cong-tac nk-dong"><i class="nk-icon" aria-hidden="true">${window.ICON_RELIC ? ICON_RELIC(ICON_NK[k.loai] ?? "nk_ai_doc", 7) : ""}</i><span>${an(dich(TEN_NK[k.loai] ?? k.loai))}${k.chi_tiet && k.chi_tiet !== "AI" ? `<small>${an(chiTietNK(k.chi_tiet))}</small>` : ""}</span><small class="mo">${an(k.luc.slice(8, 10) + "/" + k.luc.slice(5, 7) + " " + k.luc.slice(11, 16))}</small></div>`).join("") : '<p class="mo" style="font-size:14px">Chưa có hoạt động nào.</p>';
}
let dsNhom = [];
async function veNhom() {
  const d = await api("/api/nhom").catch(() => null);
  dsNhom = d?.ds ?? [];
  $("cv-so-nhom").textContent = dsNhom.length || "";
  $("ds-nhom").innerHTML = dsNhom.map((n) => `<div class="nhom-o">
    <h4>${an(n.ten)} ${n.la_chu ? '<small class="mo">· bạn tạo</small>' : ""}</h4>
    <p class="mo">${n.thanh_vien.map((t) => an(t.la_ban ? "Bạn" : t.ten)).join(", ")}</p>
    ${n.ban_ghi.length ? n.ban_ghi.slice(0, 5).map((b) => `<button class="bg-nhom" data-goi="moBanGhi" data-a0="${b.id}">${an(b.tieu_de)} <span class="mo">· ${an(b.nguoi)} · ${an(b.luc.slice(5, 10).replace("-", "/"))}</span></button>`).join("") : '<p class="mo">Chưa có bản ghi nào được chia sẻ.</p>'}
    <div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:8px"><input id="moi-email-${n.id}" type="email" placeholder="Gmail người muốn mời" style="flex:1 1 180px"><button class="nut nho" data-goi="moiNhom" data-a0="${n.id}" data-a1="true">Mời qua email</button><button class="nut phu nho" data-goi="moiNhom" data-a0="${n.id}" data-a1="false">Tạo link mời</button></div>
    <div id="moi-kq-${n.id}" hidden style="margin-top:8px"><input readonly style="width:100%" data-goi="chonHet" data-a0="$this"><p class="mo"></p></div>
    <button class="lk" style="margin-top:8px;font-size:13px" data-goi="roiNhomNay" data-a0="${n.id}" data-a1="${n.la_chu}">${n.la_chu ? "Xoá nhóm" : "Rời nhóm"}</button>
  </div>`).join("") || '<p class="mo" style="font-size:14px">Bạn chưa ở nhóm nào.</p>';
}
async function taoNhomMoi() {
  try { await guiJSON("/api/nhom", { ten: $("ten-nhom").value }); $("ten-nhom").value = ""; veNhom(); } catch (e) { alert(e.message); }
}
async function moiNhom(id, quaEmail) {
  const email = quaEmail ? $("moi-email-" + id).value.trim() : "";
  if (quaEmail && !email) return alert("Nhập Gmail của người muốn mời nha.");
  try {
    const d = await guiJSON(`/api/nhom/${id}/moi`, { email });
    const k = $("moi-kq-" + id); k.hidden = false; k.querySelector("input").value = d.link;
    k.querySelector("p").textContent = d.da_gui ? (laEN ? `Invitation sent to ${d.email}. The link expires in 7 days.` : `Đã gửi thư mời tới ${d.email}. Link hết hạn sau 7 ngày.`)
      : d.email ? (laEN ? `Send this link to ${d.email}. Only that account can use it, and it expires in 7 days.` : `Gửi link này cho ${d.email} (chỉ tài khoản đó vào được). Hết hạn sau 7 ngày.`) : "Ai có link này đều vào được nhóm (dùng 1 lần, hết hạn sau 7 ngày).";
    navigator.clipboard?.writeText(d.link).catch(() => {});
  } catch (e) { alert(e.message); }
}
async function roiNhomNay(id, laChu) {
  if (!await hoi(laChu ? "Xoá nhóm? Mọi bản ghi trong nhóm thôi chia sẻ (bản ghi của từng người vẫn còn)." : "Rời nhóm? Bản ghi bạn đã chia sẻ vào nhóm sẽ thôi chia sẻ.")) return;
  try { await guiJSON(`/api/nhom/${id}/roi`, {}); veNhom(); } catch (e) { alert(e.message); }
}
async function chiaSe(id, nhomId) {
  try { await guiJSON(`/api/ban-ghi/${id}/chia-se`, { nhom_id: nhomId ? Number(nhomId) : null }); trangThai(nhomId ? "Đã chia sẻ cho nhóm" : "Đã thôi chia sẻ"); } catch (e) { alert(e.message); }
}
async function nhanLoiMoi() {
  const m = /^#nhom=([A-Za-z0-9_-]{16,})$/.exec(location.hash);
  if (!m || !ma || DEMO) return;
  history.replaceState(null, "", location.pathname);
  try { const d = await guiJSON("/api/nhom/vao", { ma: m[1] }); alert(d.da_o_trong ? "Bạn đã ở trong nhóm này rồi." : "Đã vào nhóm. Bản ghi nhóm chia sẻ nằm trong Action → Nhóm."); moTab("home"); chonMucCV("nhom"); }
  catch (e) { alert(e.message); }
}
setTimeout(nhanLoiMoi, 700);
async function moTuLink() {
  const m = /^#ban-ghi=(\d+)&t=(\d+)$/.exec(location.hash);
  if (!m || !ma || DEMO) return;
  history.replaceState(null, "", location.pathname);
  await moBanGhi(Number(m[1]));
  const a = $("am"); if (!a?.src) return;
  const tua = () => { a.currentTime = Math.max(0, Number(m[2]) - 1); a.play().catch(() => {}); };
  a.readyState ? tua() : a.addEventListener("loadedmetadata", tua, { once: true });
}
setTimeout(moTuLink, 700);
window.addEventListener("hashchange", moTuLink);
const MUC_CU = { "tai-khoan": "thong-tin", "bao-mat": "thong-tin", "cai-dat": "thong-tin" };
const TEN_MUC = { "thong-tin": "Thông tin", may: "Thẻ", "thong-bao": "Thông báo", "noi-chuyen": "Relic nói chuyện", "tri-nho": "Trí nhớ", lich: "Lịch", ai: "Kết nối AI", "con-lam": "Relic còn làm được", "gop-y": "Trợ giúp" };
let mucHoSo = "";
function chonMuc(m) {
  m = MUC_CU[m] ?? m ?? "";
  if (m && !TEN_MUC[m]) m = "";
  if (m !== mucHoSo && $("ai-them")) delete $("ai-them").dataset.daDat;
  mucHoSo = m;
  document.querySelectorAll("#tab-cai [data-muc]").forEach((x) => x.toggleAttribute("data-an", x.dataset.muc !== m));
  document.querySelector("#tab-cai .ds-ho-so").hidden = !!m;
  document.querySelector("#tab-cai .ho-so-con").hidden = !m;
  $("ho-so-muc-ten").textContent = m ? dich(TEN_MUC[m]) : "";
  if (m) scrollTo({ top: 0 });
  taiMucHoSo();
}
function taiMucHoSo() {
  if (!$("tab-cai").classList.contains("hien")) return;
  if (DEMO) { veThongTin().catch(() => {}); return; }
  if (!ma) return;
  const m = mucHoSo || "ds";
  const ham = { ds: veDongHoSo, ai: veDsAI, may: veMay, "gop-y": veGopY, "tri-nho": veTriNho, "thong-tin": () => Promise.all([veGioiThieu(), veThongTin(), veNhatKy(), veTkNhan()]) }[m];
  if (!ham) return;
  const k = ma + ":" + m; if (mucHoSoDangTai.has(k)) return;
  mucHoSoDangTai.set(k, true);
  Promise.resolve().then(ham).catch(() => {}).finally(() => mucHoSoDangTai.delete(k));
}
document.querySelectorAll(".ds-ho-so [data-chon]").forEach((b) => b.onclick = () => chonMuc(b.dataset.chon));
chonMuc("");
function veDongHoSo() {
  const d = duLieu, s = d?.su_dung, g = s?.ghi_am_phut;
  const dat = (id, chu) => { const o = $(id); if (o) o.textContent = chu ?? ""; };
  dat("hs-phu-tt", d?.taiKhoan?.email ?? "");
  if (s) dat("hs-phu-goi", `${dich(s.ten_goi)}${g ? ` · ${laEN ? `${Math.max(0, g.toi_da - g.da).toLocaleString("en-US")} min left` : `còn ${Math.max(0, g.toi_da - g.da).toLocaleString("vi-VN")} phút`}` : ""}`);
  dat("hs-phu-the", theWeb || theDay ? dich("Đang kết nối") : "");
  const kenh = [$("kn-day")?.checked && dich("Trên máy"), $("kn-email")?.checked && "Email", $("bat-ban-tin")?.checked && dich("Bản tin sáng")].filter(Boolean);
  dat("hs-phu-tb", kenh.length ? kenh.join(", ") : dich("Chưa bật"));
  const ten = $("ai-ten")?.value?.trim();
  dat("hs-phu-nc", ten && !/^(bạn|you)$/i.test(ten) ? (laEN ? `Calls you ${ten}` : `Gọi bạn là ${ten}`) : "");
  return Promise.resolve();
}
const TEN_GY = { them: "Muốn thêm", bot: "Muốn bớt", loi: "Báo lỗi", khac: "Khác" };
async function veGopY() {
  const d = await api("/api/gop-y").catch(() => null);
  $("ds-gop-y").innerHTML = (d?.ds ?? []).map((g) => `<div class="cong-tac" style="align-items:flex-start"><span>${an(TEN_GY[g.loai] ?? g.loai)}: ${an(g.noi_dung)}<small>${g.tra_loi ? "Relic: " + an(g.tra_loi) : "Đã gửi " + an(g.luc.slice(5, 16).replace("-", "/")) + ", chờ trả lời"}</small></span></div>`).join("");
}
async function guiGopY() {
  try { await guiJSON("/api/gop-y", { loai: $("gy-loai").value, noi_dung: $("gy-noi-dung").value }); $("gy-noi-dung").value = ""; $("gy-kq").textContent = "✓ Đã gửi. Cảm ơn bạn!"; veGopY(); }
  catch (e) { $("gy-kq").textContent = e.message; }
}
const MAY = window.Capacitor?.Plugins?.RelicMay;
const ngayEN = (t, nam = true) => new Date(`${t.slice(0, 10)}T00:00:00`).toLocaleDateString("en-GB", { day: "numeric", month: "short", ...(nam ? { year: "numeric" } : {}) });
const lucMay = (t) => !t ? (laEN ? "never" : "chưa") : laEN ? `${ngayEN(t, false)}, ${t.slice(11, 16)}` : `${t.slice(8, 10)}/${t.slice(5, 7)} ${t.slice(11, 16)}`;
function moThemMay() { themMay(); }
async function veMay() {
  const d = await api("/api/may").catch(() => null);
  $("ds-may").innerHTML = (d?.ds ?? []).map((m) => `<div class="cong-tac"><span>${an(m.ten)}<small>${m.pin != null ? `${laEN ? "Battery" : "Pin"} ${m.pin}% · ` : ""}${laEN ? "Last connected" : "Lần cuối kết nối"}: ${lucMay(m.lan_cuoi)}</small></span><button class="nut phu nho" data-goi="ngatMay" data-a0="${m.id}">${dich("Gỡ khỏi tài khoản")}</button></div>`).join("")
    || '<p class="mo" style="font-size:14px">Chưa ghép máy nào.</p>';
  const coMay = (d?.ds ?? []).length > 0; $("kh-may-them").hidden = coMay; $("nut-them-may").hidden = !coMay;
}
let theWeb = null, theDaNoi = false;
const matRelic = {
  dat(tt) { document.querySelectorAll(".mat-relic").forEach((m) => { m.classList.remove("nghe", "lam"); if (tt) m.classList.add(tt); }); },
  mot(c) { document.querySelectorAll(".mat-relic").forEach((m) => { m.classList.remove(c); void m.getBoundingClientRect(); m.classList.add(c); setTimeout(() => m.classList.remove(c), 700); }); },
};
setInterval(() => { if (!document.hidden) matRelic.mot("chop"); }, 7000);
const datMatRelic = (bat) => { document.documentElement.classList.toggle("mat-tat", !bat); nho.dat("relic_mat_relic", bat ? "1" : "0"); const o = $("bat-mat-relic"); if (o) o.checked = bat; };
datMatRelic(nho.lay("relic_mat_relic") !== "0");
requestAnimationFrame(() => $("bat-mat-relic")?.addEventListener("change", (e) => datMatRelic(e.target.checked)));
document.addEventListener("change", (e) => { if (e.target?.name === "ai-quyen" && !DEMO) guiJSON("/api/ai/quyen-mac-dinh", { quyen: e.target.value }).catch(() => {}); });
let theDay = false, theMoi = 0;
async function theBen() { const tm = await khoThuMuc.lay().catch(() => null); return tm && window.showDirectoryPicker ? layQuaDay() : ketNoiMay(); }
const nutThe = () => {
  const daNoi = !!theWeb || theDay;
  if (daNoi !== theDaNoi) { theDaNoi = daNoi; if (theDaNoi) matRelic.mot("chop"); }
  const n = $("nut-the"); if (n) n.textContent = dich(theWeb ? "Đồng bộ thẻ Relic" : "Kết nối thẻ Relic");
  const b = $("ben-the"); if (!b) return;
  b.classList.toggle("noi", daNoi);
  b.querySelector("span").textContent = theMoi ? `Relic Card · ${laEN ? `${theMoi} new recording${theMoi > 1 ? "s" : ""}` : `${theMoi} bản ghi mới`}` : theWeb ? `Relic Card · ${dich("đã kết nối")}${theWeb.pinCuoi != null ? ` · ${dich("pin")} ${theWeb.pinCuoi}%` : ""}` : theDay ? `Relic Card · ${dich("đang cắm dây")}` : `Relic Card · ${dich("chưa kết nối")}`;
};
requestAnimationFrame(() => nutThe());
function popThe(ten, pin) {
  document.querySelector(".pop-the")?.remove();
  const p = document.createElement("div");
  p.className = "pop-the"; p.setAttribute("role", "status");
  p.innerHTML = `<svg viewBox="0 0 36 16" aria-hidden="true"><circle cx="7" cy="8" r="5.5" fill="none" stroke="#3B6BFF" stroke-width="2.5"/><rect x="15" y="7" width="6" height="2" rx="1" fill="#2BD46B"/><circle cx="29" cy="8" r="5.5" fill="none" stroke="#FF8A1F" stroke-width="2.5"/></svg><div><b>${laEN ? "Connected" : "Đã kết nối"} ${an(ten)}</b><small>${pin != null ? (pin > 100 ? dich("Đang sạc") : `${laEN ? "Battery" : "Pin"} ${pin}%`) + " · " : ""}${dich("Relic đang lấy bản ghi mới")}</small></div>`;
  document.body.append(p);
  navigator.vibrate?.(60);
  setTimeout(() => { p.classList.add("di"); setTimeout(() => p.remove(), 400); }, 3200);
}
const lucTuTenThe = (ten) => { const m = String(ten).match(/(20\d\d)(\d\d)(\d\d)[-_T ]?(\d\d)(\d\d)(\d\d)/); return m ? `${m[1]}-${m[2]}-${m[3]} ${m[4]}:${m[5]}:${m[6]}` : null; };
const daGuiThe = () => { try { return new Set(JSON.parse(nho.lay("relic_the_da_gui") || "[]")); } catch { return new Set(); } };
async function noiThe(chonMoi = false, bao = () => {}) {
  if (theWeb) return theWeb;
  const daBiet = !chonMoi && navigator.bluetooth.getDevices ? await navigator.bluetooth.getDevices().catch(() => []) : [];
  if (daBiet.length) {
    bao(dich("Đang kết nối lại thẻ…"));
    theWeb = await TheBle.ketNoiLai();
    if (!theWeb) return null;
  } else {
    bao(dich("Chọn thẻ Relic trong danh sách trình duyệt hiện ra…"));
    theWeb = await TheBle.ketNoi();
  }
  giuThe(theWeb);
  try { await guiJSON("/api/may/ghep", { ma_may: theWeb.id, ten: theWeb.ten }); }
  catch (e) { const t = theWeb; theWeb = null; try { t.ngat(); } catch {} nutThe(); throw e; }
  await theWeb.dongBoGio().catch(() => {});
  return theWeb;
}
const NOI_LAI_MS = [500, 1000, 2000, 4000, 8000, 15000, 30000];
let NHIP_THE_MS = 3000;
async function kiemFileMoi(tb) {
  const cu = daGuiThe(), ds = await Promise.resolve().then(() => tb.danhSach()).catch(() => []);
  if (ds.some((f) => f.ten && !cu.has(f.ten) && !daGuiTrucTiep(f.ten) && !choDuyet.has(f.ten)) && !ketNoiTheWeb.dang) ketNoiTheWeb(false, "tu-dong");
}
function giuThe(tb) {
  let nhip = 0, truoc = null, khongTraLoi = 0, ban = false;
  const giu = setInterval(async () => {
    if (ban || theWeb !== tb) return;
    ban = true;
    try {
      nhip++;
      if (nhip % 8 === 0) tb.pin().then((p) => { tb.pinCuoi = Math.min(p, 100); }).catch(() => {});
      if (window.dangPhienDich?.() || ketNoiTheWeb.dang) return;
      const tt = khongTraLoi >= 3 ? null : await tb.trangThaiGhi?.() ?? null;
      if (tt == null) { khongTraLoi++; if (nhip % 5 === 0 && !tb.trucTiep) await kiemFileMoi(tb); return; }
      khongTraLoi = 0;
      if (tt === 1 && truoc !== 1) batTrucTiep(tb);
      if (truoc === 1 && tt === 2) {
        if (tb.trucTiep) chotTrucTiep(tb);
        else { clearTimeout(noiThe.hen); noiThe.hen = setTimeout(() => ketNoiTheWeb(false, true), 1500); }
      }
      truoc = tt;
    } finally { ban = false; }
  }, NHIP_THE_MS);
  tb.khiSuKien((t, c) => {
    if (t !== 3 || window.dangPhienDich?.()) return;
    if (c === 1) return batTrucTiep(tb);
    if (c !== 3) return;
    if (tb.trucTiep) return chotTrucTiep(tb);
    clearTimeout(noiThe.hen); noiThe.hen = setTimeout(() => ketNoiTheWeb(false, true), 2500);
  });
  tb.khiNgat(async (chuDong) => {
    clearInterval(giu);
    if (theWeb !== tb) return;
    theWeb = null; nutThe();
    const kq = $("kq-ket-noi");
    if (chuDong) { if (kq) kq.textContent = dich("Thẻ đã ngắt kết nối."); return; }
    window.theDangNoiLai?.(true);
    if (kq) kq.textContent = dich("Mất sóng Bluetooth với thẻ, Relic đang tự nối lại…");
    for (let i = 0; i < NOI_LAI_MS.length + 18; i++) {
      await new Promise((r) => setTimeout(r, NOI_LAI_MS[i] ?? 30000));
      if (theWeb) return;
      try {
        const moi = await TheBle.ketNoi(tb.dv);
        if (theWeb) { try { moi.ngat(); } catch {} return; }
        theWeb = moi; moi.pinCuoi = tb.pinCuoi; giuThe(moi); nutThe();
        await moi.dongBoGio().catch(() => {});
        if (kq) kq.textContent = dich("Đã nối lại thẻ.");
        window.theDaNoiLai?.(moi);
        if (!window.dangPhienDich?.()) ketNoiTheWeb(false, true);
        return;
      } catch {}
    }
    if (kq) kq.textContent = dich("Thẻ đã ngắt kết nối. Để thẻ gần máy rồi bấm Kết nối thẻ Relic.");
    window.theDangNoiLai?.(false);
  });
}
const msTuTenThe = (ten) => { const l = lucTuTenThe(ten); return l ? new Date(l.replace(" ", "T") + "+07:00").getTime() : 0; };
function vaoChatTuThe() {
  if (Date.now() - (luuTinChat.lucCuoi ?? 0) < 10 * 60e3) moTab("noi");
  else hoiMoi("the");
}
const PHAN_WAV_BYTE = 10 * 60 * 32000;
const dauThe = (maThe, quaDay) => maThe ? { "X-Ma-May": maThe } : quaDay ? { "X-Nguon-The": "day" } : {};
function xuLyTheBiChan(d) { if (d?.can_ghep) setTimeout(() => moChoNay("cai:may"), 100); }
async function guiWavDaiThe(tep, { khoa, msGhi, cuocGoi, maThe, quaDay }) {
  const than = tep.size - 44, soPhan = Math.ceil(than / PHAN_WAV_BYTE), phien = `the-dai-${khoa}`.slice(0, 64), dauGoc = await tep.slice(0, 44).arrayBuffer();
  for (let i = 0; i < soPhan; i++) {
    const manh = tep.slice(44 + i * PHAN_WAV_BYTE, Math.min(tep.size, 44 + (i + 1) * PHAN_WAV_BYTE)), giay = Math.max(1, Math.round(manh.size / 32000));
    const dau = dauGoc.slice(0), v = new DataView(dau); v.setUint32(4, 36 + manh.size, true); v.setUint32(40, manh.size, true);
    trangThai(laEN ? `Sending part ${i + 1}/${soPhan}…` : `Đang gửi phần ${i + 1}/${soPhan}…`);
    const r = await fetch("/api/ghi-am/phan", { method: "POST", headers: { "X-Khoa": ma, "X-Ban-Gui": phien, "X-Phan": String(i), "X-Giay": String(giay), "Content-Type": "audio/wav", ...dauThe(maThe, quaDay) }, body: new Blob([dau, manh], { type: "audio/wav" }) });
    if (!r.ok) { const d = await r.json().catch(() => ({})); xuLyTheBiChan(d); throw new Error(d.loi || dich("Chưa gửi được bản ghi từ thẻ.")); }
  }
  const x = await fetch("/api/ghi-am/xong", { method: "POST", headers: { "X-Khoa": ma, "Content-Type": "application/json" }, body: JSON.stringify({ ban_gui: phien, so_phan: soPhan, nguon: "may", cuoc_goi: cuocGoi, ...(msGhi ? { luc_ghi: msGhi } : {}) }) });
  const d = await x.json().catch(() => ({}));
  if (!x.ok) throw new Error(d.loi || dich("Chưa gửi được bản ghi từ thẻ."));
  return d;
}
async function guiBanGhiThe(am, { khoa, giay, msGhi, cuocGoi = false, tuNut = false, maThe = null, quaDay = false }) {
  const ngan = !cuocGoi && giay && giay <= 20;
  if (tuNut === "tu-dong") tuNut = !!msGhi && Date.now() - msGhi < 5 * 60e3;
  if (ngan && tuNut) { vaoChatTuThe(); return guiAm(am, true, false, { maLenh: `the-lenh-${khoa}`.slice(0, 64), lucGhi: msGhi, tuThe: true, maThe, quaDay }); }
  if (ngan) return guiAm(am, true, true, { maLenh: `the-lenh-${khoa}`.slice(0, 64), lucGhi: msGhi, maThe, quaDay });
  let d;
  if (/wav/i.test(am.type) && am.size > PHAN_WAV_BYTE + 44) d = await guiWavDaiThe(am, { khoa, msGhi, cuocGoi, maThe, quaDay });
  else {
    const r = await fetch("/api/ghi-am", { method: "POST", headers: { "X-Khoa": ma, "X-Nguon": "may", "Content-Type": am.type, "X-Ban-Gui": `the-${khoa}-0`, ...dauThe(maThe, quaDay), ...(cuocGoi ? { "X-Cuoc-Goi": "1" } : {}), ...(msGhi ? { "X-Luc-Ghi": String(msGhi) } : {}), ...(giay ? { "X-Giay": String(giay) } : {}) }, body: am });
    d = await r.json().catch(() => ({}));
    if (!r.ok) { xuLyTheBiChan(d); throw new Error(d.loi || "Chưa gửi được bản ghi từ thẻ."); }
  }
  nho.dat("relic_dang_xu_ly", JSON.stringify([...dangXuLy(), { luc: Date.now(), giay, ban_gui_id: d.ban_gui_id }]));
  hienChoHuy(d);
}
const dsTrucTiep = () => { try { return JSON.parse(nho.lay("relic_the_truc_tiep") || "[]"); } catch { return []; } };
const goiTenThe = (ten) => String(ten ?? "").replace(/\.(wav|opus)$/i, "");
function daGuiTrucTiep(ten) {
  const ds = dsTrucTiep();
  if (ds.some((x) => x.ten && goiTenThe(x.ten) === goiTenThe(ten))) return true;
  const ms = msTuTenThe(ten);
  return !!ms && ds.some((x) => !x.ten && ms >= x.tu - 15000 && ms <= x.den + 5000);
}
async function batTrucTiep(tb) {
  if (tb.trucTiep) return;
  const tt = { goi: [], tu: Date.now(), ten: null, s: null };
  tb.trucTiep = tt;
  const chu = dich("Thẻ đang ghi, âm thanh gửi thẳng lên Relic…");
  if ($("kq-ket-noi")) $("kq-ket-noi").textContent = chu;
  trangThai(chu);
  try { tt.s = await tb.truyenTrucTiep((p) => tt.goi.push(p)); } catch { if (tb.trucTiep === tt) tb.trucTiep = null; }
  tt.ten = await tb.fileDangGhi?.().catch(() => null) ?? null;
}
async function chotTrucTiep(tb) {
  const tt = tb.trucTiep; tb.trucTiep = null;
  await tt.s?.dung().catch(() => {});
  const giay = Math.round(tt.goi.length * 0.02);
  if (giay <= 20) { trangThai(""); clearTimeout(noiThe.hen); noiThe.hen = setTimeout(() => ketNoiTheWeb(false, true), 1500); return; }
  const dau = { ten: tt.ten, tu: tt.tu, den: Date.now() }, boDau = () => nho.dat("relic_the_truc_tiep", JSON.stringify(dsTrucTiep().filter((x) => x.tu !== dau.tu)));
  nho.dat("relic_the_truc_tiep", JSON.stringify([...dsTrucTiep().slice(-49), dau]));
  const kq = $("kq-ket-noi"), dangGui = dich("Đang gửi bản ghi từ thẻ lên Relic…");
  if (kq) kq.textContent = dangGui;
  trangThai(dangGui);
  try {
    await guiBanGhiThe(TheBle._oggOpus(tt.goi), { khoa: tt.ten ?? `song-${tt.tu}`, giay, msGhi: tt.tu, cuocGoi: /^call/i.test(tt.ten ?? ""), tuNut: true, maThe: theWeb?.id });
    if (kq) kq.textContent = dich("Đã gửi bản ghi từ thẻ.");
    if ($("trang-thai")?.textContent === dangGui) trangThai("");
    taiTongQuan();
  } catch (e) { boDau(); if (kq) kq.textContent = e.message; trangThai(e.message); }
}
async function ketNoiTheWeb(chonMoi = false, tuNut = false) {
  if (DEMO) return alert(dich("Đây là bản xem thử. Đăng ký và kích hoạt máy Relic để kết nối thẻ."));
  const kq = $("kq-ket-noi");
  if (window.dangPhienDich?.()) return kq.textContent = dich("Thẻ đang dùng cho Phiên dịch. Dừng phiên dịch rồi đồng bộ.");
  if (ketNoiTheWeb.dang) { if (tuNut) ketNoiTheWeb.lai = true; return; }
  ketNoiTheWeb.dang = true;
  let moiNoi = false;
  try {
    if (!theWeb) {
      if (!(await noiThe(chonMoi, (s) => (kq.textContent = s)))) return kq.textContent = dich("Chưa thấy thẻ. Bật thẻ, để gần máy tính rồi bấm Kết nối thẻ Relic lại. Thẻ khác thì bấm Chọn thẻ khác.");
      moiNoi = true; nho.dat("relic_noi_the", "1");
    }
    const pin = await theWeb.pin().catch(() => null);
    if (pin != null) theWeb.pinCuoi = Math.min(pin, 100);
    if (moiNoi) popThe(theWeb.ten, pin);
    nutThe();
    if (pin != null) await guiJSON("/api/may/trang-thai", { ma_may: theWeb.id, pin: Math.min(pin, 100) }).catch(() => {});
    veMay();
    kq.textContent = "Đang xem thẻ có bản ghi mới không…";
    const cu = daGuiThe(), tren = await theWeb.danhSach(), giayCua = (f) => f.giay > 0 && f.giay < 6 * 3600 ? f.giay : 0;
    const daGiu = (f) => { const g = choDuyet.get(f.ten); return !!g && (!f.kt || !g.kt || g.kt === f.kt); };
    const moi = tren.filter((f) => f.ten && !cu.has(f.ten) && !daGiu(f)).sort((a, b) => (loaiBanThe(a.ten, giayCua(a)) === "lenh" ? 0 : 1) - (loaiBanThe(b.ten, giayCua(b)) === "lenh" ? 0 : 1));
    const daCho = tren.filter((f) => f.ten && !cu.has(f.ten) && daGiu(f)).length;
    datFileThe(tren.map((f) => f.ten).filter(Boolean), cu);
    let so = 0, boQua = 0, cho = daCho, hangGui = Promise.resolve();
    for (const [i, f] of moi.entries()) {
      tienDoThe(i, moi.length);
      if (daGuiTrucTiep(f.ten)) { cu.add(f.ten); nho.dat("relic_the_da_gui", JSON.stringify([...cu])); trangThaiFile(f.ten, "da"); continue; }
      kq.textContent = (laEN ? `Getting ${f.ten} from the card…` : `Đang lấy ${f.ten} từ thẻ…`);
      let am;
      try { am = await theWeb.tai(f, (n) => { kq.textContent = `${laEN ? "Getting" : "Đang lấy"} ${f.ten}: ${f.kt ? Math.min(100, Math.round(n * 100 / f.kt)) : 0}%`; }); }
      catch (e) { if (!e.khongCo) throw e; boQua++; continue; }
      const giay = giayCua(f);
      if (loaiBanThe(f.ten, giay) === "cho") { choDuyet.set(f.ten, { am, giay, kt: f.kt, msGhi: msTuTenThe(f.ten), cuocGoi: /^call/i.test(f.ten) }); trangThaiFile(f.ten, "cho"); cho++; continue; }
      trangThaiFile(f.ten, "dang");
      hangGui = hangGui.then(async () => {
      await guiBanGhiThe(am, { khoa: f.ten, giay, msGhi: msTuTenThe(f.ten), cuocGoi: /^call/i.test(f.ten), tuNut, maThe: theWeb?.id });
      cu.add(f.ten); nho.dat("relic_the_da_gui", JSON.stringify([...cu])); trangThaiFile(f.ten, "da"); so++; taiTongQuan();
      });
    }
    kq.textContent = dich("Đang gửi nốt bản ghi lên Relic…");
    await hangGui;
    tienDoThe(moi.length, moi.length);
    kq.textContent = laEN ? `✓ Connected to ${theWeb.ten}${pin != null ? `, battery ${Math.min(pin, 100)}%` : ""}. ${so ? `Sent ${so} new recording${so > 1 ? "s" : ""}; the notes will be ready in a few minutes.` : "No new recordings."}${cho ? ` ${cho} long recording${cho > 1 ? "s are" : " is"} waiting for your review in Profile → Card.` : ""}${boQua ? ` ${boQua} file${boQua > 1 ? "s" : ""} could not be read from the card and ${boQua > 1 ? "were" : "was"} skipped.` : ""} Tap again to check for new recordings.`
      : `✓ Đã kết nối ${theWeb.ten}${pin != null ? `, pin ${Math.min(pin, 100)}%` : ""}. ${so ? `Đã gửi ${so} bản ghi mới, vài phút nữa có biên bản.` : "Không có bản ghi mới."}${cho ? ` ${cho} bản ghi dài đang chờ bạn duyệt ở Hồ sơ → Thẻ.` : ""}${boQua ? (laEN ? ` ${boQua} file(s) could not be read from the card and were skipped.` : ` Bỏ qua ${boQua} file thẻ không đọc được.`) : ""} Bấm lại để lấy bản ghi mới.`;
    veDuyetThe();
    if (so) taiTongQuan();
  } catch (e) {
    tienDoThe();
    for (const [goc, tt] of fileThe) if (tt === "dang") fileThe.set(goc, "loi");
    veFileThe();
    kq.textContent = e?.name === "NotFoundError" ? dich("Chưa chọn thẻ. Bật thẻ, để gần máy tính rồi bấm lại.") : dich(e.message || "Chưa kết nối được thẻ.") + (laEN ? " Your recordings are still on the card." : " Bản ghi vẫn còn trên thẻ.");
  } finally {
    ketNoiTheWeb.dang = false;
    if (ketNoiTheWeb.lai) { ketNoiTheWeb.lai = false; ketNoiTheWeb(false, true); }
  }
}
const khoThuMuc = {
  mo: () => new Promise((ok, loi) => { const r = indexedDB.open("relic-the-day", 1); r.onupgradeneeded = () => r.result.createObjectStore("h"); r.onsuccess = () => ok(r.result); r.onerror = () => loi(r.error); }),
  async lay() { try { const db = await this.mo(); return await new Promise((ok) => { const g = db.transaction("h").objectStore("h").get("record"); g.onsuccess = () => ok(g.result ?? null); g.onerror = () => ok(null); }); } catch { return null; } },
  async dat(h) { try { const db = await this.mo(); db.transaction("h", "readwrite").objectStore("h").put(h, "record"); } catch {} },
};
const TRANG_KET_NOI = { claude: "https://claude.ai/settings/connectors", chatgpt: "https://chatgpt.com/#settings/Connectors", gemini: "https://gemini.google.com/app", grok: "https://grok.com/connectors" };
function moAICuaBan(ai) {
  navigator.clipboard?.writeText(location.origin + "/mcp").catch(() => {});
  if (TRANG_KET_NOI[ai]) return void window.open(TRANG_KET_NOI[ai], "_blank", "noopener");
  const n = document.querySelector(`[data-goi="moAICuaBan"][data-a0="${ai}"]`); if (!n) return;
  const cu = n.textContent; n.textContent = dich("Đã chép địa chỉ kết nối. Mở trang Kết nối của AI rồi dán."); setTimeout(() => (n.textContent = cu), 4000);
}
function chepDiaChiMcp() { navigator.clipboard?.writeText(location.origin + "/mcp").then(() => alert(dich("Đã chép địa chỉ kết nối."))).catch(() => {}); }
requestAnimationFrame(() => { const o = document.getElementById("dc-mcp"); if (o) o.value = location.origin + "/mcp"; });
function laWavThe(b) {
  if (!(b instanceof Uint8Array) || b.length < 44) return false;
  const v = new DataView(b.buffer, b.byteOffset, b.byteLength), chu = (i) => String.fromCharCode(b[i], b[i + 1], b[i + 2], b[i + 3]);
  return chu(0) === "RIFF" && chu(8) === "WAVE" && chu(12) === "fmt " && v.getUint16(20, true) === 1 && v.getUint16(22, true) === 1 && v.getUint32(24, true) === 16000 && v.getUint16(34, true) === 16;
}
const laBanGhiMoi = (ten, h, cu) => { const goc = ten.replace(/\.wav$/i, ""); return h.kind === "file" && /\.wav$/i.test(ten) && !!lucTuTenThe(ten) && !cu.has(goc) && !cu.has(goc + ".") && !choDuyet.has(goc); };
async function tuLayQuaDay() {
  if (DEMO || !ma || !window.showDirectoryPicker || layQuaDay.dang || document.hidden) return;
  const tm = await khoThuMuc.lay();
  if (!tm || (await tm.queryPermission({ mode: "read" }).catch(() => "denied")) !== "granted") return;
  const cu = daGuiThe(), doiThe = (co) => { if (theDay !== co) { theDay = co; nutThe(); } };
  try {
    let coMoi = false, soMoi = 0;
    const tatCa = [];
    for await (const [ten, h] of tm.entries()) { if (h.kind === "file" && /\.wav$/i.test(ten) && lucTuTenThe(ten)) tatCa.push(ten); if (laBanGhiMoi(ten, h, cu)) { coMoi = true; soMoi++; } }
    if (theMoi !== soMoi) { theMoi = soMoi; nutThe(); }
    if (!layQuaDay.dang) datFileThe(tatCa, cu);
    doiThe(true);
    if (coMoi) return layQuaDay(true);
  } catch { doiThe(false); }
}
setInterval(tuLayQuaDay, 10_000);
document.addEventListener("visibilitychange", () => { if (!document.hidden) { tuLayQuaDay(); if (ma && !DEMO) taiTongQuan(false); } });
async function layQuaDay(tuDong = false) {
  if (DEMO) return tuDong ? undefined : alert(dich("Đây là bản xem thử. Đăng ký và kích hoạt máy Relic để kết nối thẻ."));
  const kq = $("kq-ket-noi"), bao = (s) => { if (kq) kq.textContent = s; trangThai(s); };
  if (!window.showDirectoryPicker) return tuDong ? undefined : alert(dich("Trình duyệt này chưa lấy được bản ghi qua dây. Dùng Chrome hoặc Edge trên máy tính."));
  if (layQuaDay.dang) return; layQuaDay.dang = true;
  try {
    let tm = await khoThuMuc.lay();
    if (tuDong) { if (!tm || (await tm.queryPermission({ mode: "read" })) !== "granted") return; }
    else {
      if (tm && (await tm.queryPermission({ mode: "read" })) !== "granted" && (await tm.requestPermission({ mode: "read" })) !== "granted") tm = null;
      if (!tm) {
        tm = await window.showDirectoryPicker({ id: "relic-the", mode: "read" });
        if (String(tm.name).toLowerCase() !== "record") return bao(dich("Đây không phải thư mục record của thẻ Relic. Relic không đọc thư mục này. Bấm lại và chọn thư mục record trên ổ của thẻ."));
        await khoThuMuc.dat(tm); nho.dat("relic_noi_the", "1");
      }
    }
    if (tuDong) bao(dich("Thấy thẻ Relic vừa cắm, đang tự lấy bản ghi mới…"));
    const cu = daGuiThe(), moi = [], tatCa = [];
    for await (const [ten, h] of tm.entries()) {
      if (h.kind !== "file" || !/\.wav$/i.test(ten) || !lucTuTenThe(ten)) continue;
      const goc = ten.replace(/\.wav$/i, "");
      tatCa.push(goc);
      if (cu.has(goc) || cu.has(goc + ".")) continue;
      moi.push({ goc, h });
    }
    datFileThe(tatCa, cu);
    if (!moi.length) return bao(dich("Không có bản ghi mới trên thẻ."));
    moi.sort((a, b) => a.goc.localeCompare(b.goc));
    const daXong = (goc) => { cu.add(goc); nho.dat("relic_the_da_gui", JSON.stringify([...cu])); };
    let so = 0, boQua = 0, cho = 0;
    for (const [i, x] of moi.entries()) {
      tienDoThe(i, moi.length);
      const tep = await x.h.getFile();
      if (!laWavThe(new Uint8Array(await tep.slice(0, 44).arrayBuffer()))) { daXong(x.goc); boQua++; continue; }
      const am = new Blob([tep], { type: "audio/wav" }), giay = Math.round(Math.max(0, tep.size - 44) / 32000);
      const lucGhi = lucTuTenThe(x.goc), msGhi = lucGhi ? new Date(lucGhi.replace(" ", "T") + "+07:00").getTime() : 0;
      const cuocGoi = /^call/i.test(x.goc), loai = loaiBanThe(x.goc, giay), ngan = loai === "lenh";
      if (loai === "cho") { choDuyet.set(x.goc, { am, giay, msGhi, cuocGoi }); trangThaiFile(x.goc, "cho"); cho++; continue; }
      bao(laEN ? `Sending ${x.goc}…` : `Đang gửi ${x.goc}…`);
      trangThaiFile(x.goc, "dang");
      if (ngan) { vaoChatTuThe(); await guiAm(am, true, false, { maLenh: `the-lenh-${x.goc}`.slice(0, 64), lucGhi: msGhi, tuThe: true }); }
      else await guiBanGhiThe(am, { khoa: x.goc, giay, msGhi, cuocGoi, quaDay: true });
      daXong(x.goc); trangThaiFile(x.goc, "da"); so++;
    }
    tienDoThe(moi.length, moi.length);
    veDuyetThe();
    const chu = [];
    if (so || !cho) chu.push(laEN ? `Sent ${so} recording${so === 1 ? "" : "s"} from the card.` : `Đã gửi ${so} bản ghi từ thẻ.`);
    if (cho) chu.push(laEN ? `${cho} long recording${cho > 1 ? "s" : ""} waiting for your review in Profile → Card.` : `${cho} bản ghi dài đang chờ bạn duyệt ở Hồ sơ → Thẻ.`);
    if (boQua) chu.push(laEN ? `Skipped ${boQua} file${boQua > 1 ? "s" : ""} that ${boQua > 1 ? "aren't" : "isn't a"} Relic card recording${boQua > 1 ? "s" : ""}.` : `Bỏ qua ${boQua} file không phải bản ghi của thẻ Relic.`);
    bao(chu.join(" "));
    if (so) taiTongQuan();
  } catch (e) {
    tienDoThe();
    for (const [goc, tt] of fileThe) if (tt === "dang") fileThe.set(goc, "loi");
    veFileThe();
    if (e?.name !== "AbortError") bao(dich(e.message || "Chưa lấy được bản ghi từ thẻ."));
  } finally { veDuyetThe(); layQuaDay.dang = false; setTimeout(() => trangThai(""), 4000); }
}
const choDuyet = new Map();
const fileThe = new Map();
function tienDoThe(xong, tong) {
  const o = $("tien-do-the"); if (!o) return;
  clearTimeout(tienDoThe.an);
  if (!tong) { o.hidden = true; return; }
  o.hidden = false;
  o.querySelector("span").textContent = xong < tong ? (laEN ? `Getting ${xong + 1}/${tong} from the card` : `Đang lấy ${xong + 1}/${tong} từ thẻ`)
    : (laEN ? `Got ${tong} recording${tong > 1 ? "s" : ""} from the card` : `Đã lấy ${tong} bản ghi từ thẻ`);
  o.querySelector("b").style.width = `${Math.round((Math.min(xong, tong) / tong) * 100)}%`;
  if (xong >= tong) tienDoThe.an = setTimeout(() => (o.hidden = true), 2500);
}
const TT_FILE = { the: "Chỉ trên thẻ", dang: "Đang lên", cho: "Chờ bạn duyệt", da: "Đã lên Relic", loi: "Chưa lên được, thử lại" };
function datFileThe(ds, cu) {
  fileThe.clear();
  for (const ten of ds) { const goc = ten.replace(/\.wav$/i, ""); fileThe.set(goc, cu.has(goc) || cu.has(goc + ".") ? "da" : choDuyet.has(goc) ? "cho" : "the"); }
  veFileThe();
}
function trangThaiFile(goc, tt) { if (fileThe.has(goc)) { fileThe.set(goc, tt); veFileThe(); } }
function veFileThe() {
  const o = $("ds-file-the"); if (!o) return;
  const ds = [...fileThe.entries()].sort((a, b) => b[0].localeCompare(a[0]));
  o.hidden = !ds.length;
  o.innerHTML = !ds.length ? "" : `<h4>${laEN ? `On the card (${ds.length})` : `Trên thẻ (${ds.length})`}</h4>` + ds.map(([goc, tt]) => {
    const l = lucTuTenThe(goc);
    return `<div class="file-the ${tt}"><span>${an(l ? (laEN ? ngayEN(l, false) + ", " + l.slice(11, 16) : `${l.slice(8, 10)}/${l.slice(5, 7)} · ${l.slice(11, 16)}`) : goc)}</span><small>${dich(TT_FILE[tt])}</small></div>`;
  }).join("");
}
const loaiBanThe = (ten, giay) => !/^call/i.test(ten) && giay > 0 && giay <= 20 ? "lenh" : theTuGui() ? "gui" : "cho";
const theTuGui = () => nho.lay("relic_the_tu_gui") === "1";
function datTheTuGui(el) { nho.dat("relic_the_tu_gui", el.checked ? "1" : "0"); }
function veDuyetThe() {
  const o = $("duyet-the"); if (!o) return;
  const ds = [...choDuyet.entries()];
  o.hidden = !ds.length;
  o.innerHTML = !ds.length ? "" : `<p class="mo" style="font-size:14px;margin:0 0 4px">${laEN ? `${ds.length} long recording${ds.length > 1 ? "s" : ""} on the card ${ds.length > 1 ? "are" : "is"} waiting for your review. Send the ones you need, skip the rest.` : `${ds.length} bản ghi dài trên thẻ đang chờ bạn duyệt. Gửi bản cần, bỏ qua bản không cần.`}</p>${ds.map(([goc, x]) =>
    `<div class="file" style="cursor:default"><div class="noi"><b>${an(goc)}</b><div class="meta"><span>${an((lucTuTenThe(goc) ?? "").slice(0, 16))}</span><i class="vach"></i><span>${Math.max(1, Math.round(x.giay / 60))} ${dich("phút")}</span>${x.cuocGoi ? `<i class="vach"></i><span>${dich("Cuộc gọi")}</span>` : ""}</div></div><button class="nut nho" data-goi="guiDuyetThe" data-a0="${an(goc)}">${dich("Gửi")}</button><button class="nut phu nho" data-goi="boDuyetThe" data-a0="${an(goc)}">${dich("Bỏ qua")}</button></div>`).join("")}${ds.length > 1 ? `<button class="nut phu rong" style="margin-top:8px" data-goi="guiHetDuyetThe">${dich("Gửi tất cả")}</button>` : ""}`;
}
function boDuyetThe(goc) {
  choDuyet.delete(goc); trangThaiFile(goc, "da");
  const cu = daGuiThe(); cu.add(goc); nho.dat("relic_the_da_gui", JSON.stringify([...cu]));
  veDuyetThe();
}
async function guiDuyetThe(goc) {
  const x = choDuyet.get(goc), kq = $("kq-ket-noi"); if (!x) return;
  try {
    trangThai(laEN ? `Sending ${goc}…` : `Đang gửi ${goc}…`);
    await guiBanGhiThe(x.am, { khoa: goc, giay: x.giay, msGhi: x.msGhi, cuocGoi: x.cuocGoi, quaDay: true });
    boDuyetThe(goc);
    if (kq) kq.textContent = laEN ? `Sent ${goc}.` : `Đã gửi ${goc}.`;
    taiTongQuan();
  } catch (e) { if (kq) kq.textContent = dich(e.message || "Chưa gửi được bản ghi từ thẻ."); }
  finally { setTimeout(() => trangThai(""), 4000); }
}
async function guiHetDuyetThe() { for (const goc of [...choDuyet.keys()]) await guiDuyetThe(goc); }
const laIOS = () => /iPhone|iPad|iPod/.test(navigator.userAgent) || (navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1);
const CHU_KHONG_NOI = {
  ios: "iPhone chưa nối thẻ trực tiếp được. Lấy bản ghi bằng máy tính: mở Relic trên Chrome hoặc Edge, cắm dây hoặc bấm Kết nối thẻ. Bản ghi và việc sẽ hiện ở đây.",
  android: "Trình duyệt này chưa nối thẻ được. Mở Relic bằng Chrome.",
  khac: "Trình duyệt này chưa nối thẻ được. Mở Relic bằng Chrome hoặc Edge trên máy tính hay Android.",
  tat: "Máy này chưa bật Bluetooth hoặc không có Bluetooth. Bật Bluetooth, hoặc cắm thẻ vào máy tính bằng dây.",
};
async function lyDoKhongNoiThe() {
  if (MAY) return null;
  if (laIOS()) return "ios";
  if (!navigator.bluetooth) return /Android/.test(navigator.userAgent) ? "android" : "khac";
  try { if (navigator.bluetooth.getAvailability && !(await navigator.bluetooth.getAvailability())) return window.showDirectoryPicker ? "tat" : "khac"; } catch {}
  return null;
}
async function veTheKhongNoi() {
  const ly = await lyDoKhongNoiThe(), hop = $("the-khong-noi");
  if (!hop) return ly;
  hop.hidden = !ly;
  if (ly) $("the-khong-noi-chu").textContent = dich(CHU_KHONG_NOI[ly]);
  for (const id of ["nut-the", "nut-the-khac"]) if ($(id)) $(id).hidden = !!ly && ly !== "tat";
  for (const id of ["nut-the-day", "the-day-chu"]) if ($(id)) $(id).hidden = !window.showDirectoryPicker;
  return ly;
}
async function guiLinkMayTinh() {
  const link = location.origin + "/app/", kq = $("the-khong-noi-kq");
  try {
    if (navigator.share) { await navigator.share({ title: "Relic", text: dich("Mở Relic trên máy tính để lấy bản ghi từ thẻ."), url: link }); return; }
    await navigator.clipboard.writeText(link);
    if (kq) kq.textContent = dich("Đã chép link. Dán vào Chrome hoặc Edge trên máy tính.");
  } catch (e) { if (e?.name !== "AbortError" && kq) kq.textContent = link; }
}
requestAnimationFrame(() => veTheKhongNoi());
async function ketNoiMay(chonMoi) {
  if (DEMO) return alert(dich("Đây là bản xem thử. Đăng ký và kích hoạt máy Relic để kết nối thẻ."));
  const ly = await veTheKhongNoi();
  if (ly && ly !== "tat") { moChoNay("cai:may"); return; }
  if (!MAY && window.TheBle?.coDuoc()) return ketNoiTheWeb(chonMoi === true);
  if (!MAY) return $("kq-ket-noi").textContent = dich(CHU_KHONG_NOI.khac);
  try {
    $("kq-ket-noi").textContent = "Đang tìm máy ở gần…";
    const { ds } = await MAY.timMay();
    if (!ds?.length) return $("kq-ket-noi").textContent = "Chưa thấy máy. Bật máy, để gần điện thoại rồi thử lại.";
    const m = ds[0];
    if (!await hoi(laEN ? `Pair "${m.ten}" with your account?` : `Ghép "${m.ten}" với tài khoản của bạn?`)) return;
    await MAY.ghep({ ma_may: m.ma_may });
    await guiJSON("/api/may/ghep", m);
    $("kq-ket-noi").textContent = "✓ Đã ghép máy."; nho.dat("relic_noi_the", "1"); veMay(); baoPin();
  } catch (e) { $("kq-ket-noi").textContent = e?.code === "CHUA_CO_SDK" ? "App chưa có phần kết nối máy (đang chờ SDK của xưởng)." : e.message; }
}
async function ngatMay(id) {
  if (!await hoi(dich("Gỡ máy này khỏi tài khoản? Bản ghi đã đồng bộ vẫn ở tài khoản của bạn. Bản ghi CHƯA đồng bộ còn trên máy sẽ không lấy về được nữa, hãy đồng bộ trước. Gỡ xong, người khác mới ghép được máy này."), dich("Gỡ máy"))) return;
  try { await guiJSON(`/api/may/${id}/ngat`, {}); veMay(); } catch (e) { alert(e.message); }
}
async function baoPin() {
  if (!MAY || !ma) return;
  for (const m of (await api("/api/may").catch(() => null))?.ds ?? [])
    try { const t = await MAY.trangThai({ ma_may: m.ma_may }); if (t.dang_ket_noi) await guiJSON("/api/may/trang-thai", { ma_may: m.ma_may, pin: t.pin }); } catch {}
}
const tuBase64 = (b) => Uint8Array.from(atob(b), (c) => c.charCodeAt(0));
if (MAY) {
  MAY.addListener("file", async (f) => {
    try {
      const r = await fetch("/api/ghi-am", { method: "POST", headers: { "X-Khoa": ma, "X-Nguon": "may", "Content-Type": f.loai || "audio/ogg",
        ...(f.giay ? { "X-Giay": String(f.giay) } : {}), ...(f.cuoc_goi ? { "X-Cuoc-Goi": "1" } : {}), ...(f.danh_dau?.length ? { "X-Danh-Dau": f.danh_dau.join(",") } : {}) }, body: tuBase64(f.base64) });
      if (!r.ok) throw new Error((await r.json()).loi || "Chưa gửi được bản ghi từ máy.");
      trangThai("Đã nhận bản ghi từ máy Relic, đang chép lời…");
      return true;
    } catch (e) { trangThai(e.message || "Chưa gửi được bản ghi từ máy."); return false; }
  });
  MAY.addListener("action", async (a) => {
    await guiAm(new Blob([tuBase64(a.base64)], { type: a.loai || "audio/ogg" }), true);
  });
  setTimeout(baoPin, 1500);
}
async function veDsAI() {
  napKhoaRieng();
  api("/api/ai/quyen-mac-dinh").then((q) => { const o = document.querySelector(`input[name=ai-quyen][value=${q?.quyen === "de_xuat" ? "de_xuat" : "doc"}]`); if (o) o.checked = true; }).catch(() => {});
  const d = await api("/api/ma-ai").catch(() => null);
  const gio = (l) => l ? lucMay(l) : "";
  if ($("ai-them") && !$("ai-them").dataset.daDat) { $("ai-them").open = !(d?.ds ?? []).some((k) => k.lan_cuoi); $("ai-them").dataset.daDat = "1"; }
  $("ds-ai").innerHTML = d?.ds?.length ? d.ds.map((k) => {
    const ten = /^AI( \S+)?$/.test(k.ten) || !k.lan_cuoi && !k.ten ? dich("Link mới") : k.ten;
    const quyen = dich(k.pham_vi === "ai_doc" ? "Chỉ đọc" : "Đọc + sắp xếp việc") + (k.nguon === "link" ? ` · ${dich("Qua link")}` : "");
    const tt = k.lan_cuoi ? `${dich("Kết nối lúc")} ${gio(k.luc)} · ${dich("Dùng lần cuối")} ${gio(k.lan_cuoi)}` : `${dich("Chờ AI kết nối")} · ${dich("tạo")} ${gio(k.luc)}`;
    const hd = k.hoat_dong ?? { hom_nay: 0, ban_ghi: [], gan_day: [] };
    const dongHd = hd.hom_nay ? `<span class="ai-hd">${laEN ? `Today: ${hd.hom_nay} requests` : `Hôm nay: ${hd.hom_nay} lần hỏi Relic`}${hd.ban_ghi.length ? (laEN ? ", read recordings " : ", đã đọc bản ghi ") + hd.ban_ghi.map((i) => `<a href="#" data-goi="moBanGhi" data-a0="${i}">#${i}</a>`).join(", ") : ""}</span>` : (k.lan_cuoi ? `<span class="ai-hd">${dich("Hôm nay chưa đọc gì.")}</span>` : "");
    return `<div class="ai-dong ${k.lan_cuoi ? "" : "cho"}"><i class="cham" aria-hidden="true"></i><span class="ten"><b data-khong-dich>${an(ten)}</b><small>${quyen} · ${an(tt)}</small>${dongHd}</span>${linkChatAI(ten) ? `<a class="nut nho" href="${linkChatAI(ten)}" target="_blank" rel="noopener">${dich("Mở chat")}</a>` : ""}<button class="nut phu nho" data-goi="khoaLinkAI" data-a0="${k.id}" data-a1="${an(ten)}">${dich("Ngắt")}</button></div>`;
  }).join("") : `<p class="mo" style="font-size:14px">${dich("Chưa có AI nào kết nối.")}</p>`;
  $("ds-ai").innerHTML += (d?.da_ngat ?? []).map((k) => `<div class="ai-dong cho"><i class="cham" aria-hidden="true"></i><span class="ten"><b data-khong-dich>${an(/^AI( \S+)?$/.test(k.ten) ? dich("Link mới") : k.ten)}</b><small>${an(dich(k.ly_do_chu))} · ${an(gio(k.khoa_luc))}${k.lan_cuoi ? ` · ${dich("Dùng lần cuối")} ${an(gio(k.lan_cuoi))}` : ""}</small></span></div>`).join("");
  if ($("ai-cau-thu")) $("ai-cau-thu").textContent = d?.cau_thu ?? "";
}
function chepCauThu(nut) { navigator.clipboard?.writeText($("ai-cau-thu").textContent); }
async function taoLinkAI() {
  const quyen = document.querySelector("input[name=ai-quyen]:checked")?.value ?? "doc";
  const d = await guiJSON("/api/ma-ai", { ten: "", quyen }).catch((e) => ({ loi: e?.message }));
  if (!d?.link) return baoTam(d?.loi || dich("Chưa tạo được link, thử lại sau nha."));
  $("link-ai-o").value = d.link; $("link-ai-hd").innerHTML = Object.values(HD_AI).map((c) => `<li>${an(dich(c))}</li>`).join(""); $("link-ai").hidden = false;
  veDsAI();
}
const maGT = () => { try { const u = new URLSearchParams(location.search).get("gt"); if (/^[a-z2-9]{6}$/.test(u ?? "")) localStorage.setItem("relic_gt", u); return localStorage.getItem("relic_gt") || undefined; } catch { return undefined; } };
queueMicrotask(() => { const m = maGT(), o = document.getElementById("vao-moi"); if (m && o && !o.value) o.value = m; });
maGT();
async function veGioiThieu() {
  const d = await api("/api/gioi-thieu").catch(() => null); if (!d || !$("gt-link")) return;
  $("gt-link").value = d.link;
  $("gt-tt").textContent = d.so_nguoi ? (laEN ? `${d.so_nguoi} ${d.so_nguoi > 1 ? "people have" : "person has"} joined through your link · you get ${d.phut_thuong} extra recording minutes a month (up to ${d.tran}).` : `Đã có ${d.so_nguoi} người tham gia qua link của bạn · bạn được thêm ${d.phut_thuong} phút ghi âm mỗi tháng (tối đa ${d.tran}).`) : (laEN ? `For each friend you invite, you both get ${d.moi_nguoi} extra recording minutes a month (up to ${d.tran} for you).` : `Mỗi người bạn mời: cả hai được thêm ${d.moi_nguoi} phút ghi âm mỗi tháng (bạn được tối đa ${d.tran} phút).`);
}
function chiaSeGT(nut) { const l = $("gt-link").value; if (navigator.share) navigator.share({ title: "Relic", text: "Mình đang dùng Relic: nghĩ ra, bấm nút, xong. Đăng ký qua link này cả hai được thêm phút ghi âm:", url: l }).catch(() => {}); else { navigator.clipboard?.writeText(l); nut.textContent = "Đã chép link"; } }
async function demLinkBG(id) { const d = await api(`/api/ban-ghi/${id}/link`).catch(() => null); if ($("tat-link")) $("tat-link").hidden = !d?.so_link; }
async function taoLinkBG(id) {
  const d = await guiJSON(`/api/ban-ghi/${id}/link`, {}).catch(() => null);
  if (!d?.link) return alert("Chưa tạo được link, thử lại sau nha.");
  $("link-bg-o").value = d.link; $("link-bg").hidden = false; $("tat-link").hidden = false;
  if (navigator.share) navigator.share({ title: "Biên bản Relic", url: d.link }).catch(() => {});
}
function chepLinkBG(nut) { navigator.clipboard?.writeText($("link-bg-o").value); nut.textContent = "Đã chép"; }
async function tatLinkBG(id) {
  if (!await hoi("Tắt mọi link chia sẻ của bản ghi này? Người đã có link sẽ không xem được nữa.")) return;
  await fetch(`/api/ban-ghi/${id}/link`, { method: "DELETE", headers: { "X-Khoa": ma } }).catch(() => {});
  $("link-bg").hidden = true; $("tat-link").hidden = true;
}
const NHAN_TT = { SUCCEEDED: "Xong", NEEDS_INPUT: "Relic cần bạn trả lời", RUNNING: "Đang làm", FAILED: "Chưa làm được" };
async function veViecVuaNho() {
  const o = $("viec-vua-nho"); if (!o || !ma) return;
  const homNay = new Date(Date.now() + 7 * 3600e3).toISOString().slice(0, 10);
  const ds = ((await api("/api/tac-vu").catch(() => null))?.ds ?? []).filter((t) => NHAN_TT[t.trang_thai] && String(t.luc_tao ?? "").slice(0, 10) === homNay && t.cau_lenh && !String(t.cau_lenh).endsWith("lệnh giọng nói"));
  o.hidden = !ds.length;
  $("ds-vua-nho").innerHTML = ds.slice(0, 3).map((t) => `<li><b>${an(t.cau_lenh)}</b><small class="mo">${dich(NHAN_TT[t.trang_thai] ?? t.trang_thai)} · ${an((t.luc_tao ?? "").slice(11, 16))}</small>${(t.tin ?? []).filter((x) => x.chu && !x.chu.startsWith("🎤")).map((x) => { const tin = x.chu.match(/^(?:✍️ )?(?:Tin nhắn gửi |Message for |Tin nhắn soạn sẵn|Draft message)[^\n]*\n\n([\s\S]+)$/); return tin ? `<span>${an(boEmoji(x.chu.split("\n")[0].replace(/ \(.*\)/, "")))}</span>${khoiTin(tin[1])}` : `<span>${an(boEmoji(x.chu.replace(/\*\*/g, "")))}</span>`; }).join("")}${(t.tin ?? []).map((x) => htmlViecNgoai(x)).filter(Boolean).map((h) => `<div class="hang-nut">${h}</div>`).join("")}</li>`).join("");
}
const KHO_LENH = "relic-lenh";
async function luuLenhCho(id, am) {
  try { await (await caches.open(KHO_LENH)).put("/__lenh/" + id, new Response(am, { headers: { "Content-Type": am.type || "audio/webm", "X-Luc": new Date().toISOString() } })); }
  catch { return bong("Mất mạng và chưa lưu được lệnh, bạn nói lại khi có mạng nha.", "bot"); }
  navigator.vibrate?.(400);
  bong("Mất mạng. Relic đã giữ lệnh này trên điện thoại, có mạng lại bạn chọn gửi hay bỏ ở tab Công việc.", "bot");
  veLenhCho();
}
async function veLenhCho() {
  const o = $("lenh-cho"); if (!o) return;
  let ds = [];
  try { const kho = await caches.open(KHO_LENH); ds = await Promise.all((await kho.keys()).map(async (k) => ({ id: new URL(k.url).pathname.slice(8), luc: (await kho.match(k)).headers.get("X-Luc") }))); } catch {}
  o.hidden = !ds.length;
  $("ds-lenh-cho").innerHTML = ds.map((l) => `<li><small class="mo">${laEN ? "Said at" : "Nói lúc"} ${an(new Date(l.luc).toLocaleString(laEN ? "en-GB" : "vi-VN", { hour: "2-digit", minute: "2-digit", day: "2-digit", month: "2-digit" }))}</small><div class="hang-nut"><button class="nut phu nho" data-goi="ngheLenhCho" data-a0="${an(l.id)}">▶ Nghe</button><button class="nut nho" data-goi="guiLenhCho" data-a0="${an(l.id)}">Gửi</button><button class="nut phu nho" data-goi="boLenhCho" data-a0="${an(l.id)}">Bỏ</button></div></li>`).join("");
}
const layLenhCho = async (id) => (await caches.open(KHO_LENH)).match("/__lenh/" + id);
async function ngheLenhCho(id) { const r = await layLenhCho(id); if (r) new Audio(URL.createObjectURL(await r.blob())).play(); }
async function boLenhCho(id) { await (await caches.open(KHO_LENH)).delete("/__lenh/" + id); veLenhCho(); }
function nutHoiLai(t) {
  const b = [...document.querySelectorAll(".bong.bot")].pop();
  if (!b) return;
  const h = document.createElement("div");
  h.className = "hang-nut hoi-lai";
  h.setAttribute("data-khong-dich", "");
  h.innerHTML = t.lua_chon.slice(0, 4).map((x) => `<button type="button" class="nut phu nho" data-goi="chonHoiLai" data-a0="$this" data-a1="${an(`${t.cau_goc ?? ""} — ${x}`.replace(/^ — /, ""))}">${an(x)}</button>`).join("");
  b.after(h);
}
function chonHoiLai(nut, chu) { nut.closest(".hoi-lai")?.remove(); guiChu(chu); }
function nutLapNhac(id) {
  const b = [...document.querySelectorAll(".bong.bot")].pop();
  if (!b) return;
  const h = document.createElement("div");
  h.className = "hang-nut lap-nhac";
  h.innerHTML = `<small class="mo">Muốn nhắc mấy lần?</small>` + LAP_NHAC.map(([k, t]) => `<button type="button" class="nut ${k ? "phu" : ""} nho" data-goi="chonLapNhac" data-a0="$this" data-a1="${id}" data-a2="${k}">${t}</button>`).join("");
  b.after(h);
}
async function chonLapNhac(nut, id, lap) {
  const h = nut.closest(".lap-nhac");
  try {
    await guiJSON(`/api/nhac/${id}/lap`, { lap });
    h.innerHTML = `<small class="mo">✓ ${lap ? (laEN ? "Repeats " : "Sẽ nhắc ") + dich(LAP_NHAC.find((x) => x[0] === lap)[1]).toLowerCase() : dich("Nhắc một lần")}</small>`
      + ($("nhac-truoc")?.value === "0" ? `<button type="button" class="nut phu nho" data-goi="batBaoTruoc" data-a0="$this">Báo trước 15 phút</button>` : "");
    taiTongQuan();
  } catch (e) { alert(e.message); }
}
async function batBaoTruoc(nut) {
  try {
    await guiJSON("/api/cai-dat-ai", { nhac_truoc: 15 });
    $("nhac-truoc").value = "15";
    nut.outerHTML = `<small class="mo">✓ Các nhắc sau sẽ báo trước 15 phút (đổi trong Cài đặt)</small>`;
  } catch (e) { alert(e.message); }
}
const LINK_MAPS = /^https:\/\/(?:maps\.google\.com\/|www\.google\.com\/maps\/)/;
const LINK_ANH = /^data:image\/(?:jpeg|png|webp);base64,[A-Za-z0-9+/=]+$/;
const linkTimMaps = (q) => `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(q)}`;
let CHO_VI_TRI = 20000;
const layViTri = () => new Promise((xong) => {
  if (!navigator.geolocation) return xong(null);
  setTimeout(() => xong(null), CHO_VI_TRI);
  navigator.geolocation.getCurrentPosition((p) => xong({ lat: Math.round(p.coords.latitude * 1000) / 1000, lng: Math.round(p.coords.longitude * 1000) / 1000 }), () => xong(null), { timeout: 12000, maximumAge: 600000 });
});
async function timQuanh(h, { tu_khoa: q = "", khu_vuc: kv = "" } = {}) {
  h.classList.add("dia-diem");
  h.innerHTML = `<small class="mo">${dich(kv ? "Relic đang tìm…" : "Relic cần vị trí của bạn để tìm chỗ gần nhất. Bấm Cho phép khi được hỏi nha.")}</small>`;
  const vt = kv ? null : await layViTri();
  h.innerHTML = `<small class="mo">${dich("Relic đang tìm…")}</small>`;
  const d = await guiJSON("/api/dia-diem", { q, khu_vuc: kv, ...(vt ?? {}), en: laEN }).catch(() => null);
  h.innerHTML = veDiaDiem(d, q, kv, vt);
}
function veDiaDiem(d, q, kv, vt) {
  const maps = LINK_MAPS.test(d?.maps ?? "") ? d.maps : linkTimMaps(kv ? `${q} ${kv}` : q);
  const so = (n) => Number(n || 0).toLocaleString(laEN ? "en-US" : "vi-VN");
  const ds = (d?.ds ?? []).map((p) => `<li>${LINK_ANH.test(p.anh ?? "") ? `<img src="${an(p.anh)}" alt="${an(p.ten)}" loading="lazy" width="84" height="84">` : ""}<div>${LINK_MAPS.test(p.link ?? "") ? `<a class="ten" target="_blank" rel="noopener" href="${an(p.link)}">${an(p.ten)}</a>` : `<b>${an(p.ten)}</b>`}<small class="mo">${p.sao ? `★ ${Number(p.sao).toFixed(1)} · ${so(p.so_danh_gia)} ${dich("đánh giá")}` : dich("Chưa có đánh giá")}${p.km != null ? ` · ${Number(p.km).toLocaleString(laEN ? "en-US" : "vi-VN")} km` : ""}${p.mo_cua === true ? ` · ${dich("Đang mở")}` : p.mo_cua === false ? ` · ${dich("Đang đóng")}` : ""}</small>${p.dia_chi ? `<small class="mo">${an(p.dia_chi)}</small>` : ""}${p.anh && p.anh_tac_gia ? `<small class="mo">${dich("Ảnh")}: ${an(p.anh_tac_gia)}</small>` : ""}<span class="hang-nut">${LINK_MAPS.test(p.chi_duong ?? "") ? `<a class="nut phu nho" target="_blank" rel="noopener" href="${an(p.chi_duong)}">${dich("Chỉ đường")}</a>` : ""}${p.dt ? `<a class="nut phu nho" href="tel:${an(String(p.dt).replace(/[^\d+]/g, ""))}">${dich("Gọi")} ${an(p.dt)}</a>` : ""}</span></div></li>`).join("");
  const ghi = !d ? "Chưa tìm được, bạn mở Google Maps xem nha." : d.het_luot ? "Hôm nay bạn đã tìm nhiều lần, mở Google Maps để xem tiếp nha." : !kv && !vt ? "Relic chưa có vị trí của bạn nên kết quả có thể không gần. Bật quyền vị trí cho trang này, hoặc nói kèm khu vực, vd \"tiệm cắt tóc ở quận 3\"." : !ds ? "Mở Google Maps để xem các chỗ gần bạn, xếp theo đánh giá." : "";
  return `${ds ? `<ol class="ds-dia-diem">${ds}</ol><small class="mo">${dich("Nguồn: Google Maps")}</small>` : ""}${ghi ? `<small class="mo">${dich(ghi)}</small>` : ""}<a class="nut phu nho" target="_blank" rel="noopener" href="${an(maps)}">${dich("Xem thêm trên Google Maps")}</a>`;
}
const TIEN_ICH = ["tim_quanh", "nhan_tien"];
let tienIchNay = {};
function moiBatTienIch(h, { ten, viec } = {}) {
  h.classList.add("tk-nhanh");
  h.innerHTML = `<button class="nut nho" type="button">${dich(ten === "tim_quanh" ? "Đồng ý, bật Tìm quanh đây" : "Đồng ý, bật Mã QR nhận tiền")}</button><small class="mo" role="status"></small>`;
  const nut = h.querySelector("button");
  nut.onclick = async () => {
    nut.disabled = true;
    try {
      const d = await guiJSON("/api/tien-ich", { ten, bat: true });
      hienTienIch(d.tien_ich);
      h.classList.remove("tk-nhanh");
      if (ten === "tim_quanh") return void timQuanh(h, viec.tim_dia_diem);
      const q = await guiJSON("/api/ma-qr", viec.nhan_tien);
      if (q.tk_nhan_moi) return formTkNhanh(h, q.tk_nhan_moi);
      h.innerHTML = `<small>${an(boEmoji(dichTin(q.chu ?? "")))}</small>${htmlViecNgoai(q)}`;
    } catch (e) { h.querySelector("small").textContent = dich(e.message); nut.disabled = false; }
  };
}
function hienTienIch(ti) {
  tienIchNay = { ...tienIchNay, ...(ti ?? {}) };
  if (duLieu?.ai) duLieu.ai.tien_ich = { ...duLieu.ai.tien_ich, ...tienIchNay };
  if ($("ti-nhan-tien")) { $("ti-nhan-tien").checked = !!tienIchNay.nhan_tien; $("tk-nhan-mo").hidden = !tienIchNay.nhan_tien; }
  if ($("ti-tim-quanh")) $("ti-tim-quanh").checked = !!tienIchNay.tim_quanh;
  if ($("the-tim-quanh")) $("the-tim-quanh").hidden = !tienIchNay.tim_quanh;
  if ($("the-tk-nhan")) $("the-tk-nhan").hidden = !tienIchNay.nhan_tien;
}
async function doiTienIch(o, ten) {
  const bat = o.checked;
  if (!bat && ten === "nhan_tien" && !(await hoi(dich("Tắt Mã QR nhận tiền sẽ xoá tài khoản nhận tiền đã lưu. Tắt nhé?"), dich("Tắt")))) { o.checked = true; return; }
  try { hienTienIch((await guiJSON("/api/tien-ich", { ten, bat })).tien_ich); if (ten === "nhan_tien") veTkNhan(); }
  catch (e) { o.checked = !bat; alert(e.message); }
}
function formTkNhanh(h, viec) {
  h.classList.add("tk-nhanh");
  h.innerHTML = `<form><select required aria-label="${an(dich("Ngân hàng"))}">${$("tkn-nh")?.innerHTML ?? ""}</select><input inputmode="numeric" autocomplete="off" maxlength="24" required placeholder="${an(dich("Số tài khoản"))}" aria-label="${an(dich("Số tài khoản"))}"><input maxlength="50" autocomplete="off" placeholder="${an(dich("Tên chủ tài khoản"))}" aria-label="${an(dich("Tên chủ tài khoản"))}"><small class="mo">${dich("Số tài khoản được mã hoá, chỉ dùng để tạo mã QR. Tắt Mã QR nhận tiền trong Cài đặt là xoá.")}</small><button class="nut nho">${dich("Lưu và tạo mã")}</button><small class="mo" role="status"></small></form>`;
  const f = h.querySelector("form"), [chon, so, ten] = f.querySelectorAll("select, input"), bao = f.querySelector("small[role=status]"), nut = f.querySelector("button");
  f.onsubmit = async (ev) => {
    ev.preventDefault(); nut.disabled = true; bao.textContent = "";
    try {
      hienTkNhan((await guiJSON("/api/tk-nhan", { ngan_hang: chon.value, so_tk: so.value, ten: ten.value })).tk);
      const q = await guiJSON("/api/ma-qr", viec);
      h.classList.remove("tk-nhanh");
      h.innerHTML = `<small>${an(boEmoji(dichTin(q.chu ?? "")))}</small>${htmlViecNgoai(q)}`;
    } catch (e) { bao.textContent = dich(e.message); nut.disabled = false; }
  };
}
function htmlViecNgoai(t) {
  if (t.mua_them) { setTimeout(() => { veThanhHetCau(true); if (!moHetCau.daTuMo) moHetCau(t.mua_them); }, 0); return `<button class="nut nho" data-goi="moHetCau" data-a0="${an(t.mua_them)}">${dich("Nạp thêm câu hỏi")}</button>`; }
  if (t.tim_dia_diem) return `<a class="nut phu nho" target="_blank" rel="noopener" href="${an(linkTimMaps([t.tim_dia_diem.tu_khoa, t.tim_dia_diem.khu_vuc].filter(Boolean).join(" ")))}">${dich("Xem trên Google Maps")}</a>`;
  if (/^data:image\/svg\+xml;base64,[A-Za-z0-9+/=]+$/.test(t.qr ?? "")) return `<img src="${an(t.qr)}" alt="${an(dich("Mã QR nhận tiền"))}" width="240" height="240" style="border-radius:12px;max-width:100%;height:auto">`;
  if (/^https:\/\/venmo\.com\//.test(t.venmo ?? "")) return `<a class="nut nho" target="_blank" rel="noopener" href="${an(t.venmo)}">${dich("Mở Venmo")}</a>`;
  return "";
}
function nutViecNgoai(t) {
  const b = [...document.querySelectorAll(".bong.bot")].pop();
  if (!b) return;
  if (t.nhe) { b.classList.add("tra-loi-nhe"); b.dataset.nhe = dich("Trả lời nhanh, ít sâu hơn"); }
  const h = document.createElement("div"); h.className = "hang-nut viec-ngoai";
  if (t.tim_dia_diem) { b.after(h); return void timQuanh(h, t.tim_dia_diem); }
  if (t.tk_nhan_moi) { b.after(h); return formTkNhanh(h, t.tk_nhan_moi); }
  if (t.bat_tien_ich) { if (!TIEN_ICH.includes(t.bat_tien_ich.ten) || !t.bat_tien_ich.viec) return; b.after(h); return moiBatTienIch(h, t.bat_tien_ich); }
  const html = htmlViecNgoai(t);
  if (!html) return;
  h.innerHTML = html; b.after(h);
}
async function veTkNhan() {
  hienTienIch(duLieu?.ai?.tien_ich);
  if (duLieu?.ai?.tien_ich?.nhan_tien !== true) return hienTkNhan(null);
  const d = await api("/api/tk-nhan").catch(() => null);
  hienTkNhan(d?.tk);
}
function hienTkNhan(tk) {
  const o = $("tk-nhan-dang"); if (!o) return;
  o.hidden = !tk; $("tk-xoa").hidden = !tk; $("tk-nhan-loi").textContent = "";
  if (tk) o.textContent = `${dich("Đang dùng")}: ${tk.ngan_hang} ${dich("đuôi")} ${tk.so_tk_cuoi}${tk.ten ? " · " + tk.ten : ""}`;
}
$("form-tk-nhan")?.addEventListener("submit", async (ev) => {
  ev.preventDefault();
  try {
    const d = await guiJSON("/api/tk-nhan", { ngan_hang: $("tkn-nh").value, so_tk: $("tkn-so").value, ten: $("tkn-ten").value });
    hienTkNhan(d.tk); $("tkn-so").value = ""; $("tk-nhan-loi").textContent = dich("Đã lưu.");
  } catch (e) { $("tk-nhan-loi").textContent = e.message; }
});
async function xoaTkNhan() {
  if (!await hoi("Xoá tài khoản nhận tiền? Relic sẽ không tạo mã QR được nữa cho tới khi bạn thêm lại.")) return;
  try { await guiJSON("/api/tk-nhan", {}); hienTkNhan(null); } catch (e) { alert(e.message); }
}
function nutHoanTac(id) {
  const b = [...document.querySelectorAll(".bong.bot")].pop();
  if (!b) return;
  const n = document.createElement("button");
  n.type = "button"; n.className = "nut phu nho"; n.textContent = dich("Hoàn tác");
  n.dataset.goi = "hoanTacLenh"; n.dataset.a0 = "$this"; n.dataset.a1 = String(id);
  b.after(n);
}
async function deXuatLich(tao) {
  const b = [...document.querySelectorAll(".bong.bot")].pop();
  const tim = () => tao.map((t) => t.bang === "nhac" ? duLieu?.nhacDs?.find((x) => x.id === t.id) : t.bang === "loi_hua" ? duLieu?.hua?.find((x) => x.id === t.id) : null).find((x) => (x?.luc ?? x?.han)?.length > 10);
  await taiTongQuan();
  let m = tim();
  if (!m) { await taiTongQuan(); m = tim(); }
  if (!m || !b) return;
  const n = document.createElement("button");
  n.type = "button"; n.className = "nut phu nho"; n.textContent = dich("Thêm vào Google Calendar?");
  n.addEventListener("click", () => moLichGoogle(m.viec ?? m.noi_dung, m.luc ?? m.han));
  b.after(n);
}
async function hoanTacLenh(nut, id) {
  nut.disabled = true;
  try { bong(dichTin((await guiJSON(`/api/tac-vu/${id}/hoan-tac`, {})).chu), "bot"); nut.remove(); veViecVuaNho(); }
  catch (e) { nut.disabled = false; alert(e.message || "Chưa hoàn tác được, thử lại sau nha."); }
}
async function guiLenhCho(id) {
  const r = await layLenhCho(id); if (!r) return veLenhCho();
  const am = await r.blob();
  try {
    const kq = await fetch("/api/tac-vu", { method: "POST", headers: { "X-Khoa": ma, "Content-Type": am.type || "audio/webm", "X-Command-Id": id }, body: am });
    if (!kq.ok) throw new Error((await kq.json().catch(() => ({}))).loi || "Lỗi");
    await boLenhCho(id); veViecVuaNho();
  } catch (e) { alert(navigator.onLine ? "Chưa gửi được: " + e.message : "Vẫn chưa có mạng, thử lại sau nha."); }
}
addEventListener("online", veLenhCho);
async function taoLinkLich() {
  if ($("link-lich").hidden === false && !await hoi("Tạo link mới? Link cũ sẽ ngừng cập nhật trên lịch.")) return;
  const d = await guiJSON("/api/lich-google", {}).catch(() => null);
  if (!d?.link) return alert("Chưa tạo được link, thử lại sau nha.");
  $("link-lich-o").value = d.link; $("link-lich").hidden = false;
  $("link-lich-gg").href = "https://calendar.google.com/calendar/r?cid=" + encodeURIComponent(d.link.replace(/^https:/, "webcal:"));
  $("link-lich-apple").href = d.link.replace(/^https:/, "webcal:");
}
async function khoaLinkAI(id, ten) {
  if (!await hoi(laEN ? `Disconnect ${ten}? This AI will no longer be able to read Relic.` : `Ngắt kết nối ${ten}? AI này sẽ không đọc được Relic nữa.`)) return;
  await guiJSON("/api/ma-ai/khoa", { id }).catch(() => null);
  $("link-ai").hidden = true; veDsAI();
}
async function dangXuat() { if (!await hoi("Đăng xuất Relic khỏi máy này?")) return; await fetch("/api/tk/dang-xuat", { method: "POST", headers: { "X-Khoa": ma } }).catch(() => {}); nho.xoa("relic_ma"); maCho.xoa(); ma = null; try { await (await caches.open("relic")).delete("/__ma"); } catch {} location.reload(); }

async function dangXuatHet() {
  if (!await hoi("Đăng xuất Relic trên mọi điện thoại và máy tính? Bạn sẽ phải đăng nhập lại ở máy này.")) return;
  try { await guiJSON("/api/tk/dang-xuat-het", {}); } catch {}
  nho.xoa("relic_ma"); ma = null; try { await (await caches.open("relic")).delete("/__ma"); } catch {} location.reload();
}
function veNutGoogle() {
  if (!window.google?.accounts?.id || !$("nut-google")) return;
  $("nut-google").replaceChildren();
  google.accounts.id.renderButton($("nut-google"), { theme: "outline", shape: "pill", size: "large", logo_alignment: "center", width: Math.max(200, Math.min(400, $("vao-google").offsetWidth || 200)), text: "continue_with", locale: laEN ? "en" : "vi" });
}
let credGoogle = null, veAppleCho = null, sanApple = null, duongMa = "email";
const MAN_VAO = ["vao-v1", "form-vao", "form-ma"];
function manVao(id) { MAN_VAO.forEach((x) => { $(x).hidden = x !== id; }); xoaLoiVao(); }
function xoaLoiVao() { ["v1-loi", "loi-email", "loi-mk", "vao-loi", "loi-ma", "loi-dy", "ma-loi"].forEach((x) => { if ($(x)) $(x).textContent = ""; }); }
function hienMkLai(nut) { const o = $("vao-mk-lai"), hien = o.type === "password"; o.type = hien ? "text" : "password"; nut.textContent = dich(hien ? "Ẩn" : "Hiện"); nut.setAttribute("aria-pressed", hien); }
function hienLoiVao(d, chung) { $({ email: "loi-email", mk: "loi-mk", ma: "loi-ma", dong_y: "loi-dy", mk_lai: "loi-mk-lai" }[d.o] ?? chung).textContent = d.loi || dich("Relic đang bận. Thử lại sau ít phút."); }
function veV1() { credGoogle = null; veAppleCho = null; manVao("vao-v1"); if (maCho.lay()) moNhapMaDau(false); try { google.accounts.id.disableAutoSelect(); } catch {} }
function moNhapMaDau(tro = true) { $("vao-nhap-ma").hidden = false; $("vao-co-ma").hidden = true; const o = $("o-ma-dau"); o.value = maCho.lay() ?? ""; veMaDau(); if (tro) o.focus(); }
function veMaDau() { $("ma-dau-chu").textContent = dich(MA_MAY_LINK.test($("o-ma-dau").value.trim()) ? "Đã nhận mã. Giờ chọn Google hoặc email ở trên." : "Nhập mã rồi chọn Google hoặc email ở trên để tạo tài khoản."); }
$("o-ma-dau")?.addEventListener("input", (e) => { const v = e.target.value.trim().toUpperCase(); v ? maCho.dat(v) : maCho.xoa(); veMaDau(); });
function moVaoEmail() { manVao("form-vao"); $("vao-email").focus(); }
async function guiTk(duong, du) {
  let r;
  try { r = await fetch(duong, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ ...du, gt: maGT(), ngon_ngu: NGON_NGU }) }); }
  catch { return { loi: dich("Chưa gửi được. Kiểm tra mạng rồi bấm lại.") }; }
  const d = await r.json().catch(() => ({}));
  if (r.status >= 500 && !d.loi) d.loi = dich("Relic đang bận. Thử lại sau ít phút.");
  return d;
}
function moManMa(duong, email) {
  duongMa = duong; manVao("form-ma");
  const them = duong === "them";
  $("ma-tieu").textContent = dich(them ? "Thêm máy Relic" : "Mã in trong hộp");
  $("ma-phu").textContent = dich(them ? "Nhập mã in trong hộp của thẻ mới." : "Mỗi thẻ Relic có một mã, dùng một lần. Kích hoạt là được tặng Pro.");
  $("ma-nut").textContent = dich(them ? "Nhập mã máy trong hộp" : "Mở Relic");
  $("ma-huy").textContent = dich(them ? "Huỷ" : "Dùng tài khoản khác");
  $("ma-tk").hidden = them; $("ma-dy").hidden = them; $("ma-chua").hidden = them;
  $("ma-mk-lai").hidden = duong !== "email"; $("vao-mk-lai").value = "";
  $("ma-email").textContent = email ?? (duong === "apple" ? dich("Email ẩn qua Apple") : "");
  $("o-kh").value = maCho.lay() ?? "";
  $("vao-dy").checked = false;
  setTimeout(() => $($("o-kh").value ? "vao-dy" : "o-kh").focus(), 50);
}
function huyMa() { if (duongMa === "them") { $("vao").hidden = true; return; } maCho.xoa(); veV1(); }
function themMay() { moManMa("them"); $("vao").hidden = false; }
$("form-vao").addEventListener("submit", async (ev) => {
  ev.preventDefault(); xoaLoiVao();
  if (!$("vao-email").value.trim()) return hienLoiVao({ o: "email", loi: dich("Điền email.") });
  if (!$("vao-mk").value) return hienLoiVao({ o: "mk", loi: dich("Điền mật khẩu.") });
  $("vao-nut").disabled = true;
  try {
    const d = await guiTk("/api/tk/vao", { email: $("vao-email").value, mat_khau: $("vao-mk").value });
    if (d.ma) return vaoApp(d.ma);
    if (d.can_ma_may) return moManMa("email", d.email);
    hienLoiVao(d, "vao-loi");
  } finally { $("vao-nut").disabled = false; }
});
$("form-ma").addEventListener("submit", async (ev) => {
  ev.preventDefault(); xoaLoiVao();
  const maMay = $("o-kh").value.trim();
  if (!maMay) return hienLoiVao({ o: "ma", loi: dich("Nhập mã in trong hộp.") });
  if (duongMa === "email" && $("vao-mk-lai").value !== $("vao-mk").value) return hienLoiVao({ o: "mk_lai", loi: dich("Hai mật khẩu chưa giống nhau. Bạn nhập lại nha.") });
  if (duongMa !== "them" && !$("vao-dy").checked) return hienLoiVao({ o: "dong_y", loi: dich("Tích ô đồng ý để tiếp tục.") });
  $("ma-nut").disabled = true;
  try {
    if (duongMa === "them") {
      try {
        const d = await guiJSON("/api/kich-hoat", { ma: maMay });
        maCho.xoa(); $("vao").hidden = true;
        $("kq-may").textContent = dich(d.da_dung ? "Đã thêm máy. Mã này đã tặng Pro trước đó nên không cộng thêm." : "Đã thêm máy vào tài khoản.");
        taiTongQuan();
      } catch (e) { hienLoiVao({ o: "ma", loi: e.message }); }
      return;
    }
    const d = duongMa === "google"
      ? await guiTk("/api/tk/google", { credential: credGoogle, ma_may: maMay, dong_y: true })
      : duongMa === "apple" ? await guiTk("/api/tk/apple", { ve: veAppleCho, ma_may: maMay, dong_y: true })
      : await guiTk("/api/tk/vao", { email: $("vao-email").value, mat_khau: $("vao-mk").value, mat_khau_lai: $("vao-mk-lai").value, ma_may: maMay, dong_y: true });
    if (d.ma) { maCho.xoa(); credGoogle = null; veAppleCho = null; return vaoApp(d.ma); }
    hienLoiVao(d.o ? d : { ...d, o: "ma" }, "ma-loi");
  } finally { $("ma-nut").disabled = false; }
});
async function dangNhapGoogle(credential) {
  xoaLoiVao();
  const d = await guiTk("/api/tk/google", { credential });
  if (d.ma) return vaoApp(d.ma);
  if (d.can_ma_may) { credGoogle = credential; return moManMa("google", d.email); }
  $("v1-loi").textContent = d.loi || dich("Chưa vào được bằng Google. Thử lại hoặc dùng email.");
}
function quenMatKhau() { window.RelicKhoiPhuc?.mo(); }
async function chuanBiApple(lienKet = false) {
  const s = lienKet ? await guiJSON("/api/tk/apple/bat-dau", { lien_ket: true }) : await guiTk("/api/tk/apple/bat-dau", {});
  if (!s?.state) throw new Error(s?.loi || dich("Chưa vào được bằng Apple. Thử lại hoặc dùng cách khác."));
  return { ...s, luc: Date.now() };
}
function napAppleJS() {
  if (window.AppleID) return Promise.resolve();
  return napAppleJS.cho ??= new Promise((xong, hong) => document.head.append(Object.assign(document.createElement("script"), { src: `https://appleid.cdn-apple.com/appleauth/static/jsapi/appleid/1/${laEN ? "en_US" : "vi_VN"}/appleid.auth.js`, async: true, onload: xong, onerror: hong })));
}
async function moApple(s) {
  await napAppleJS();
  AppleID.auth.init({ clientId: s.client_id, scope: "name email", redirectURI: s.redirect_uri, state: s.state, nonce: s.nonce, usePopup: true });
  const r = await AppleID.auth.signIn();
  if (r?.authorization?.state !== s.state) throw new Error(dich("Chưa vào được bằng Apple. Thử lại hoặc dùng cách khác."));
  return { id_token: r.authorization.id_token, code: r.authorization.code, state: s.state, ten: [r.user?.name?.firstName, r.user?.name?.lastName].filter(Boolean).join(" ") };
}
const appleDong = (e) => e?.error === "popup_closed_by_user" || e?.error === "user_cancelled_authorize";
async function vaoApple() {
  xoaLoiVao();
  try {
    const s = sanApple && Date.now() - sanApple.luc < 480_000 ? sanApple : await chuanBiApple();
    sanApple = null;
    const d = await guiTk("/api/tk/apple", await moApple(s));
    if (d.ma) return vaoApp(d.ma);
    if (d.can_ma_may) { veAppleCho = d.ve; return moManMa("apple", d.email); }
    $("v1-loi").textContent = d.loi || dich("Chưa vào được bằng Apple. Thử lại hoặc dùng cách khác.");
  } catch (e) { if (!appleDong(e)) $("v1-loi").textContent = e?.error === "popup_blocked_by_browser" ? dich("Trình duyệt đã chặn cửa sổ Apple. Cho phép cửa sổ bật lên rồi bấm lại.") : e?.message || dich("Chưa vào được bằng Apple. Thử lại hoặc dùng cách khác."); }
  finally { chuanBiApple().then((s) => { sanApple = s; }).catch(() => {}); }
}
const CACH_VAO = [["email", "Email và mật khẩu"], ["google", "Google"], ["apple", "Apple"]];
function veCachVao(tk) {
  const o = $("cach-vao"); if (!o || !tk) return;
  const c = window.RELIC_CAU_HINH ?? {}, co = { email: !!tk.co_mat_khau, google: !!tk.co_google, apple: !!tk.co_apple }, so = Object.values(co).filter(Boolean).length;
  o.innerHTML = CACH_VAO.filter(([k]) => co[k] || (k === "email") || (k === "google" && c.google_client_id) || (k === "apple" && c.apple_client_id)).map(([k, ten]) => {
    const phu = k === "email" ? (tk.email_an ? `${dich("Email ẩn qua Apple")}. ${dich("Thư đặt lại mật khẩu sẽ đi qua địa chỉ chuyển tiếp của Apple.")}` : an(tk.email ?? "")) : dich(co[k] ? "Đã gắn" : "Chưa gắn");
    const nut = co[k] ? (so > 1 ? `<button class="nut phu nho" data-goi="goCachVao" data-a0="${k}">${dich("Gỡ")}</button>` : `<small class="mo">${dich("Cách đăng nhập duy nhất")}</small>`)
      : k === "email" ? `<button class="nut phu nho" data-goi="datMatKhau">${dich("Đặt mật khẩu")}</button>`
      : k === "apple" ? `<button class="nut phu nho" data-goi="ganApple">${dich("Gắn")}</button>` : `<span class="gan-google"><span class="nut phu nho" aria-hidden="true">${dich("Gắn")}</span><span id="gan-google" data-gsi-vua></span></span>`;
    return `<div class="dong"><div class="noi"><b>${dich(ten)}</b><small class="mo">${phu}</small></div>${nut}</div>`;
  }).join("");
  if (!co.google && c.google_client_id && $("gan-google")) napGoogle(c.google_client_id).then(() => {
    google.accounts.id.initialize({ client_id: c.google_client_id, callback: async ({ credential }) => {
      try { await guiJSON("/api/tk/google", { credential, lien_ket: true, ngon_ngu: NGON_NGU }); trangThai(dich("Đã gắn Google.")); } catch (e) { alert(e.message); }
      taiTongQuan();
    } });
    google.accounts.id.renderButton($("gan-google"), { theme: "outline", shape: "pill", size: "large", width: 200, text: "continue_with", locale: laEN ? "en" : "vi" });
  }).catch(() => {});
}
async function datMatKhau() {
  try { const d = await guiJSON("/api/tk/dat-mk-gui", { ngon_ngu: NGON_NGU }); alert(dich(d.email_an ? "Đã gửi link đặt mật khẩu qua email ẩn của Apple. Link hết hạn sau 1 giờ." : "Đã gửi link đặt mật khẩu tới email của bạn. Link hết hạn sau 1 giờ.")); } catch (e) { alert(e.message); }
}
async function goCachVao(k) {
  const ten = dich(CACH_VAO.find((x) => x[0] === k)?.[1] ?? k);
  if (!await hoi(laEN ? `Remove ${ten} from your account? You won't be able to sign in with it until you link it again.` : `Gỡ ${ten} khỏi tài khoản? Bạn sẽ không vào bằng cách này được nữa cho tới khi gắn lại.`, dich("Gỡ"))) return;
  try { await guiJSON("/api/tk/go", { cach: k, ngon_ngu: NGON_NGU }); } catch (e) { alert(e.message); }
  taiTongQuan();
}
async function ganApple() {
  try { const d = await guiJSON("/api/tk/apple", await moApple(await chuanBiApple(true))); if (d.lien_ket) trangThai(dich("Đã gắn Apple.")); }
  catch (e) { if (!appleDong(e)) alert(e.message); }
  taiTongQuan();
}
function napGoogle() {
  if (window.google?.accounts?.id) return Promise.resolve();
  return napGoogle.cho ??= new Promise((xong, hong) => document.head.append(Object.assign(document.createElement("script"), { src: "https://accounts.google.com/gsi/client", async: true, onload: xong, onerror: hong })));
}
fetch("/api/tk/cau-hinh").then((r) => r.json()).then(async (c) => {
  window.RELIC_GOOGLE_ID = c.google_client_id; window.RELIC_CAU_HINH = c;
  if (duLieu?.taiKhoan) veCachVao(duLieu.taiKhoan);
  if (!c.google_client_id && !c.apple_client_id) return;
  $("vao-nha").hidden = false;
  $("vao-google").hidden = !c.google_client_id;
  $("vao-apple").hidden = !c.apple_client_id;
  $("vao-google").querySelector(".nut > span").textContent = dich(c.apple_client_id ? "Google" : "Tiếp tục với Google");
  if ($("vao").hidden) { await new Promise((xong) => { const q = new MutationObserver(() => { if (!$("vao").hidden) { q.disconnect(); xong(); } }); q.observe($("vao"), { attributes: true, attributeFilter: ["hidden"] }); }); }
  if (c.apple_client_id) { napAppleJS().catch(() => {}); chuanBiApple().then((s) => { sanApple = s; }).catch(() => {}); }
  if (!c.google_client_id) return;
  await napGoogle();
  google.accounts.id.initialize({ client_id: c.google_client_id, callback: async ({ credential }) => {
    await dangNhapGoogle(credential);
  } });
  veNutGoogle();
}).catch(() => {});
(() => {
  const q = new URLSearchParams(location.search), xn = q.get("xac_nhan");
  if (xn) { history.replaceState(null, "", location.pathname); setTimeout(() => daiXacNhan(xn === "ok" ? "xong" : "het_han"), 300); }
})();
let DEMO = false;
const CHU_XEM_THU = "Bản xem thử. Kích hoạt thẻ để dùng.";
function xemThu() {
  DEMO = true; ma = "xem-thu"; $("vao").hidden = true; $("dai-xem-thu").hidden = false;
  const o = $("o-go"); o.readOnly = true; o.placeholder = dich(CHU_XEM_THU); o.setAttribute("aria-label", o.placeholder);
  const mau = taoDuLieuMau(), json = (d, st = 200) => new Response(JSON.stringify(d), { status: st, headers: { "Content-Type": "application/json" } });
  const fetchGoc = window.fetch.bind(window);
  window.fetch = async (url, opt = {}) => {
    const u = new URL(url, location.href);
    if (!u.pathname.startsWith("/api/")) return fetchGoc(url, opt);
    if (u.pathname === "/api/tong-quan") return json(mau);
    if (u.pathname === "/api/tai-khoan") return json({ taiKhoan: { ten: laEN ? "Demo user" : "Người dùng mẫu", email: "ban@relic.vn" }, hoSo: { vai_tro: [], noi_dung: [] } });
    const bg = u.pathname.match(/^\/api\/ban-ghi\/(\d+)$/);
    if (bg && (opt.method ?? "GET") === "GET") {
      const b = mau.banGhi.find((x) => x.id === Number(bg[1]));
      if (!b) return json({ loi: "Không có bản ghi này" }, 404);
      const x = BAN_GHI_MAU[b.id] ?? {}, dong = String(x.chep_loi ?? "").split("\n").filter((l) => l.trim());
      return json({ ...b, ...x, la_cua_ban: true, tach_giong: true, co_am: true, doan: dong.map((l, i) => [i * 7 + (i ? 3 : 0), l.replace(/^\[[^\]]+\]\s*/, "")]) });
    }
    if (/^\/api\/ban-ghi\/\d+\/am$/.test(u.pathname)) {
      const giay = 60, b = new Uint8Array(44 + 8000 * giay).fill(128), v = new DataView(b.buffer), chu = (i, t) => [...t].forEach((c, k) => { b[i + k] = c.charCodeAt(0); });
      chu(0, "RIFF"); v.setUint32(4, 36 + 8000 * giay, true); chu(8, "WAVEfmt "); v.setUint32(16, 16, true); v.setUint16(20, 1, true); v.setUint16(22, 1, true);
      v.setUint32(24, 8000, true); v.setUint32(28, 8000, true); v.setUint16(32, 1, true); v.setUint16(34, 8, true); chu(36, "data"); v.setUint32(40, 8000 * giay, true);
      return new Response(b, { headers: { "Content-Type": "audio/wav" } });
    }
    const ck = u.pathname.match(/^\/api\/ban-ghi\/(\d+)\/cam-ket$/);
    if (ck) return json({ ds: mau.hua.filter((h) => h.nguon === `bản ghi #${ck[1]}` && h.trang_thai === "mo") });
    if (u.pathname === "/api/loi-hua" && opt.method === "POST") { const d = JSON.parse(opt.body ?? "{}"), h = mau.hua.find((x) => x.id === d.id); if (h && d.trang_thai) h.trang_thai = d.trang_thai; return json({ ok: true }); }
    if (u.pathname === "/api/xong" || u.pathname === "/api/mo-lai") {
      const d = JSON.parse(opt.body ?? "{}"), xong = u.pathname === "/api/xong";
      if (d.loai === "viec") { const h = mau.hua.find((x) => x.id === d.id); if (h) h.trang_thai = xong ? "xong" : "mo"; }
      else if (xong) { mau.boNhac = [...(mau.boNhac ?? []), ...mau.nhacDs.filter((n) => n.id === d.id)]; mau.nhacDs = mau.nhacDs.filter((n) => n.id !== d.id); }
      else { mau.nhacDs = [...mau.nhacDs, ...(mau.boNhac ?? []).filter((n) => n.id === d.id)]; mau.boNhac = (mau.boNhac ?? []).filter((n) => n.id !== d.id); }
      return json({ ok: true });
    }
    if (/^\/api\/so\/nhac\/\d+$/.test(u.pathname) && opt.method === "DELETE") { mau.nhac = (mau.nhac ?? []).filter((n) => n.id !== Number(u.pathname.split("/").pop())); return json({ ok: true }); }
    if (/^\/api\/ban-ghi\/\d+\/hoi$/.test(u.pathname)) return json({ tra_loi: laEN ? "The launch planning meeting set the pilot launch date and kept the ad budget unchanged. The supplier promised the equipment quote [#1@0:10]." : "Buổi họp kế hoạch ra mắt chốt ngày ra mắt bản thử và giữ nguyên ngân sách quảng cáo. Nhà cung cấp hứa gửi báo giá thiết bị [#1@0:10]." });
    if (u.pathname === "/api/noi") {
      const cau = String(JSON.parse(opt.body ?? "{}").chu ?? "").trim();
      const hoi = !LA_LENH_VIEC.test(cau) && (/[?？]\s*$/.test(cau) || /^(?:ai|gì|sao|vì sao|tại sao|bao nhiêu|khi nào|ở đâu|mấy|buổi|tuần|tháng|hôm|what|who|when|where|why|how|which|did|does|do|is|are|was)(?![\p{L}])/iu.test(cau));
      return json({ tin: [{ chu: hoi
        ? (laEN ? "The launch planning meeting set the pilot launch date and kept the ad budget unchanged. The supplier promised the equipment quote [#1@0:10]. Still open: the equipment delivery day, Hung wants Fri Nov 13 and Lan wants Mon Nov 16."
          : "Buổi họp kế hoạch ra mắt chốt ngày ra mắt bản thử và giữ nguyên ngân sách quảng cáo. Nhà cung cấp hứa gửi báo giá thiết bị [#1@0:10]. Còn mở: ngày giao thiết bị, anh Hùng muốn thứ Sáu 13/11, chị Lan muốn thứ Hai 16/11.")
        : (laEN ? "This is the demo, so Relic didn't really do it. With a card, this becomes a task with a reminder." : "Bản mẫu nên Relic chưa làm thật. Có thẻ thì câu này thành việc có nhắc.") }] });
    }
    return json({ loi: laEN ? "You need a Relic card for this" : "Cần thẻ Relic để dùng thật", can_the: (opt.method ?? "GET") !== "GET" }, 403);
  };
  taiTongQuan(false); setTimeout(() => moTab("home"));
}
{ ma = null; xemThu(); const bgMau = Number(new URLSearchParams(location.search).get("ban-ghi")); if (bgMau) setTimeout(() => moBanGhi(bgMau), 300); }
if (location.hash === "#huong-dan") setTimeout(moHuongDan, 400);
async function api(duong, opt = {}) {
  const dungSom = duong === "/api/tong-quan" && !opt.method && window.__tqSom?.ma === ma;
  const som = dungSom ? await window.__tqSom.r : null;
  if (duong === "/api/tong-quan") window.__tqSom = null;
  if (dungSom && !som) throw new TypeError("Lỗi mạng");
  let r;
  try { r = som ?? await fetch(duong, { ...(!opt.method && !opt.signal && typeof AbortSignal !== "undefined" && AbortSignal.timeout ? { signal: AbortSignal.timeout(30000) } : {}), ...opt, headers: { "X-Khoa": ma, ...(opt.headers || {}) } }); }
  catch (e) { if (e?.name === "AbortError" || e?.name === "TimeoutError") throw e; throw Object.assign(new TypeError(dich(navigator.onLine === false ? "Bạn đang ngoại tuyến. Chữ bạn gõ vẫn còn, có mạng thì thử lại." : "Mạng chập chờn, Relic chưa gửi được. Chữ bạn gõ vẫn còn, bạn thử lại nha.")), { matMang: true }); }
  if (r.status === 401) { giuNhap(); if (ma) { nho.xoa("relic_ma"); ma = null; caches.open("relic").then((c) => c.delete("/__ma")).catch(() => {}); } $("vao").hidden = false; throw new Error("Phiên đăng nhập đã hết, bạn đăng nhập lại nha."); }
  const d = await r.json().catch(() => ({}));
  if (d.can_the) { $("o-can-the").showModal?.(); throw Object.assign(new Error(d.loi), { daBao: true }); }
  if (d.can_ma_may) setTimeout(() => moChoNay("cai:may"), 100);
  if (!r.ok && d.mua_them) { setTimeout(() => moHetCau(d.mua_them), 0); throw Object.assign(new Error(d.loi), { daBao: true, du: d }); }
  if (!r.ok) throw Object.assign(new Error(d.loi || "Lỗi mạng"), { du: d });
  return d;
}
function daiXacNhan(loai) {
  const o = $("dai-xn"); if (!o) return;
  if (!loai) { o.hidden = true; return; }
  $("dai-xn-chu").textContent = dich({ chua: "Xác nhận email để nhận nhắc qua thư.", da_gui: "Đã gửi. Xem cả mục Spam.", xong: "Đã xác nhận email.", het_han: "Link xác nhận đã hết hạn. Bấm Gửi lại để nhận link mới." }[loai]);
  $("dai-xn-nut").hidden = !["chua", "het_han"].includes(loai);
  o.hidden = false;
  clearTimeout(daiXacNhan.hen);
  if (["xong", "da_gui"].includes(loai)) daiXacNhan.hen = setTimeout(() => { o.hidden = true; }, 4000);
}
async function guiLaiXacNhan() {
  const chu = (s) => { $("dai-xn-chu").textContent = s; if ($("xn-chu")) $("xn-chu").textContent = s; };
  try { await guiJSON("/api/xac-nhan-lai"); daiXacNhan("da_gui"); chu(dich("Đã gửi. Xem cả mục Spam.")); } catch (e) { chu(e.message); }
}
const maGui = () => (crypto.randomUUID ? crypto.randomUUID() : String(Date.now()) + Math.random());
const NN_DICH = [["vi", "Tiếng Việt"], ["en", "English"], ["zh", "中文"], ["ja", "日本語"], ["ko", "한국어"], ["th", "ไทย"], ["fr", "Français"], ["de", "Deutsch"], ["es", "Español"], ["id", "Bahasa Indonesia"]];
const nnDichMacDinh = (b) => (/[ăâđêôơưạảấầẩẫậắằẳẵặẹẻẽếềểễệỉịọỏốồổỗộớờởỡợụủứừửữựỳỵỷỹ]/i.test(String(b.chep_loi ?? "").slice(0, 3000)) ? "en" : "vi");
async function dichBG(id) {
  const kq = $("kq-dich"), sang = $("dich-sang").value, nut = $("the-dich").querySelector("button");
  nut.disabled = true; kq.innerHTML = `<p class="mo">${dich("Relic đang dịch, bản ghi dài có thể mất một phút…")}</p>`;
  try {
    const d = await guiJSON(`/api/ban-ghi/${id}/dich`, { sang });
    const ds = (a) => `<ul style="padding-left:18px">${a.map((x) => `<li>${an(x)}</li>`).join("")}</ul>`;
    kq.innerHTML = `<div data-khong-dich lang="${an(sang)}" style="margin-top:12px"><h4 style="margin:0 0 6px">${an(d.tieu_de)}</h4><p>${an(d.tom_tat)}</p>${d.y_chinh.length ? ds(d.y_chinh) : ""}${d.viec.length ? `<b>${dich("Việc cần làm")}</b>${ds(d.viec)}` : ""}<details><summary>${dich("Lời chép đã dịch")}</summary><div class="chep-dich">${an(d.chep_loi)}</div></details></div>`;
  } catch (e) { kq.innerHTML = `<p class="mo">${an(e.message)}</p>`; }
  finally { nut.disabled = false; }
}
const guiJSON = (duong, du, them = {}) => api(duong, { method: "POST", headers: { "Content-Type": "application/json", "X-Ma-Gui": maGui() }, body: JSON.stringify(du ?? {}), ...them });

// ---- Tabs ----
function moTab(ten) {
  if (ten === "hua") ten = "home";
  document.querySelectorAll("nav button").forEach((x) => x.classList.toggle("chon", (x.dataset.tab === ten && (x.dataset.loai === undefined || x.dataset.loai === $("loc-loai").value)) || (ten === "chi-tiet" && x.dataset.tab === "ghi" && !x.dataset.loai)));
  document.querySelectorAll(".tab").forEach((t) => t.classList.toggle("hien", t.id === "tab-" + ten));
  if (ten !== "noi") taiTongQuan(false);
  if (ten === "ghi") { if (duLieu) veFiles(); veBanGhiCho(); }
  if (ten === "cai") taiMucHoSo();
  if (ten === "home" && mucCV === "nhom") veNhom();
  scrollTo(0, 0);
}
document.querySelectorAll("nav button[data-tab]").forEach((b) => b.onclick = () => { if (b.dataset.loai !== undefined) $("loc-loai").value = b.dataset.loai; moTab(b.dataset.tab); });


try { $("ben-bg").open = nho.lay("relic_ben_bg") === "1"; $("ben-bg").addEventListener("toggle", () => nho.dat("relic_ben_bg", $("ben-bg").open ? "1" : "0")); } catch {}
function moAction(cv) { moTab("home"); chonMucCV(cv === "xong" ? "xong" : "viec"); }
const THU = laEN ? ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"] : ["Chủ nhật", "Thứ 2", "Thứ 3", "Thứ 4", "Thứ 5", "Thứ 6", "Thứ 7"];
const LAP_NHAC = [["", "Một lần"], ["ngay", "Hằng ngày"], ["ngay_thuong", "Ngày thường (T2–T6)"], ["tuan", "Hằng tuần"], ["thang", "Hằng tháng"]];
const FORM = {
  "giao-dich": { ten: "khoản thu chi", truong: [
    ["loai", "Loại", "chon", [["chi", "Chi"], ["thu", "Thu"]]], ["so_tien", "Số tiền", "text", "40k hoặc 40000"],
    ["mo_ta", "Mô tả", "text", "Trưa ăn bún"], ["nhom", "Nhóm", "text", "ăn uống"]] },
  "loi-hua": { ten: "việc", truong: [
    ["noi_dung", "Nội dung", "text", "Gửi báo giá"], ["han", "Hạn", "datetime-local"]] },
  nhac: { ten: "nhắc việc", truong: [["viec", "Việc", "text", "Gọi khách"], ["luc", "Lúc", "datetime-local"], ["lap", "Lặp lại", "chon", LAP_NHAC]] },
  lich: { ten: "lịch tuần", truong: [
    ["thu", "Thứ", "chon", [1, 2, 3, 4, 5, 6, 0].map((i) => [i, THU[i]])], ["gio_phut", "Giờ", "time"], ["viec", "Việc", "text", "Học Java"]] },
  "doi-mk": { ten: "đổi mật khẩu", url: "/api/tk/doi-mk", truong: [["mat_khau", "Mật khẩu hiện tại", "password"], ["mat_khau_moi", "Mật khẩu mới (ít nhất 8 ký tự)", "password"]] },
  "xoa-tk": { ten: "xoá tài khoản: mọi bản ghi, file âm thanh, việc theo dõi, nhắc việc sẽ bị xoá hẳn, không khôi phục được", url: "/api/tk/xoa-tk", truong: [["mat_khau", "Nhập mật khẩu để xác nhận", "password"]] },
  "xoa-tk-gg": { ten: "xoá tài khoản: mọi dữ liệu sẽ bị xoá hẳn, không khôi phục được", url: "/api/tk/xoa-tk", truong: [["mat_khau", "Gõ email của bạn để xác nhận", "text", "ban@email.com"]] },
  "tai-chinh": { ten: "cài đặt tài chính", truong: [
    ["so_du", "Số dư hiện tại (để trống nếu không đổi)", "text", "5tr"], ["thu_nhap_thang", "Thu nhập mỗi tháng", "text", "8tr"],
    ["tiet_kiem_thang", "Muốn để dành mỗi tháng", "text", "2tr"], ["muc_tieu", "Mục tiêu tiết kiệm", "text", "30tr"], ["han", "Hạn đạt mục tiêu", "month"]] },
};
function docTien(v) {
  const m = String(v).trim().toLowerCase().replace(/\s/g, "").match(/^(\d+(?:[.,]\d+)*)(k|ng|nghìn|ngàn|tr|triệu|m|tỷ|ty|b)?$/);
  if (!m) return 0;
  const so = m[2] ? Number(m[1].replace(",", ".")) : Number(m[1].replace(/[.,]/g, ""));
  return Math.round(so * ({ k: 1e3, ng: 1e3, "nghìn": 1e3, "ngàn": 1e3, tr: 1e6, "triệu": 1e6, m: 1e6, "tỷ": 1e9, ty: 1e9, b: 1e9 }[m[2]] ?? 1));
}
const hoi = (chu, nut = "Đồng ý") => new Promise((xong) => {
  const d = $("o-hoi"); $("o-hoi-chu").textContent = chu; $("o-hoi-co").textContent = nut; $("o-hoi-o").hidden = true;
  d.querySelectorAll("button").forEach((b) => b.onclick = (ev) => { ev.preventDefault(); d.close(); xong(b.value === "co"); });
  d.oncancel = () => xong(false); d.showModal();
});
const hoiNhap = (chu, cu = "", nut = dich("Lưu")) => new Promise((xong) => {
  const d = $("o-hoi"), o = $("o-hoi-o"); $("o-hoi-chu").textContent = chu; $("o-hoi-co").textContent = nut;
  o.hidden = false; o.value = cu ?? "";
  const xongVoi = (v) => { d.close(); o.hidden = true; xong(v); };
  d.querySelectorAll("button").forEach((b) => b.onclick = (ev) => { ev.preventDefault(); xongVoi(b.value === "co" ? o.value : null); });
  o.onkeydown = (ev) => { if (ev.key === "Enter" && !ev.isComposing) { ev.preventDefault(); xongVoi(o.value); } };
  d.oncancel = (ev) => { ev.preventDefault(); xongVoi(null); }; d.showModal(); o.focus(); o.select();
});
let dangSua = null, nhapDo = null;
function giuNhap() {
  if ($("o-sua")?.open && dangSua) nhapDo = { loai: dangSua.loai, id: dangSua.id, gt: Object.fromEntries(new FormData($("form-sua"))), email: duLieu?.taiKhoan?.email ?? null, cho: true };
  document.querySelectorAll("dialog[open]").forEach((d) => d.close());
}
function moForm(loai, cu = {}) {
  const f = FORM[loai];
  dangSua = { loai, id: cu.id };
  $("o-sua-tieu").textContent = dich((cu.id ? "Sửa " : f.url || loai === "tai-chinh" ? "" : "Thêm ") + f.ten); $("o-sua-tieu").style.textTransform = "none";
  $("o-sua-truong").innerHTML = f.truong.map(([k, nhan, kieu, them]) => `<label for="f-${k}">${nhan}</label>` + (kieu === "chon"
    ? `<select id="f-${k}" name="${k}">${them.map(([v, t]) => `<option value="${v}">${t}</option>`).join("")}</select>`
    : `<input id="f-${k}" name="${k}" type="${kieu}" ${them ? `placeholder="${an(them)}"` : ""}${k === "nhom" ? ` list="ds-nhom" autocomplete="off"` : ""}>`
      + (k === "nhom" ? `<datalist id="ds-nhom">${[...new Set((duLieu?.giaoDich ?? []).map((g) => g.nhom).filter(Boolean))].map((n) => `<option value="${an(n)}">`).join("")}</datalist>` : "")
      + (/^(so_tien|so_du|thu_nhap_thang|tiet_kiem_thang|muc_tieu)$/.test(k) ? `<small class="mo xem-tien" data-cho="f-${k}"></small>` : ""))).join("");
  $("o-sua-truong").querySelectorAll(".xem-tien").forEach((x) => { const o = $(x.dataset.cho), cap = () => { const n = docTien(o.value); x.textContent = n ? "= " + tien(n) : ""; }; o.addEventListener("input", cap); setTimeout(cap); });
  for (const [k] of f.truong) if (cu[k] != null) $("f-" + k).value = cu[k];
  if (nhapDo?.loai === loai && nhapDo.id === cu.id) { for (const [k, v] of Object.entries(nhapDo.gt)) if ($("f-" + k)) $("f-" + k).value = v; nhapDo = null; }
  $("o-sua-loi").textContent = ""; $("nut-xoa").hidden = !cu.id;
  $("o-sua").showModal();
  if (loai === "doi-mk") { $("o-sua-truong").insertAdjacentHTML("beforeend", `<p class="mo doi-mk-thoat">${dich("Mọi máy và trình duyệt khác đang đăng nhập tài khoản này sẽ bị đăng xuất.")}</p>`); veKetNoiKhac($("o-sua-truong"), () => guiJSON("/api/tk/ket-noi", {})); }
}
async function veKetNoiKhac(noi, lay) {
  const ds = (await lay().catch(() => null))?.ds ?? [];
  if (!ds.length) return;
  const hop = document.createElement("div"); hop.className = "ket-noi-khac";
  const ngay = (x) => x ? `${x.slice(8, 10)}/${x.slice(5, 7)}/${x.slice(0, 4)}` : "";
  hop.innerHTML = `<p class="mo">${dich("Các kết nối khác đang vào được tài khoản này:")}</p><ul>${ds.map((k) => `<li><b>${an(dich(k.ten))}</b> <small class="mo">${k.lan_cuoi ? `${dich("dùng lần cuối")} ${ngay(k.lan_cuoi)}` : k.luc ? `${dich("tạo")} ${ngay(k.luc)}` : ""}</small></li>`).join("")}</ul>`
    + `<label class="chon-dong"><input type="checkbox" name="tat_ket_noi" checked> ${dich("Tắt luôn các kết nối này")}</label>`;
  noi.append(hop);
}
function moFormTaiChinh() {
  const c = duLieu.taiChinh, t = duLieu.tien;
  moForm("tai-chinh", { thu_nhap_thang: c.THU_NHAP_THANG ?? t.THU_NHAP_THANG, tiet_kiem_thang: c.TIET_KIEM_THANG ?? t.TIET_KIEM_THANG, muc_tieu: c.MUC_TIEU ?? t.MUC_TIEU, han: String(c.HAN ?? t.HAN).slice(0, 7) });
}
$("form-sua").addEventListener("submit", async (ev) => {
  if (ev.submitter?.value !== "luu") return;
  ev.preventDefault();
  const du = Object.fromEntries(new FormData($("form-sua")));
  if (dangSua.loai === "doi-mk") du.tat_ket_noi = du.tat_ket_noi === "on" || !$("form-sua").querySelector('[name="tat_ket_noi"]');
  if (dangSua.loai === "lich") { const [g, p] = (du.gio_phut || "").split(":"); Object.assign(du, { gio: g, phut: p }); }
  if (dangSua.id) du.id = dangSua.id;
  const nutLuu = $("nut-luu"); if (nutLuu.disabled) return;
  let kqLuu;
  nutLuu.disabled = true;
  try { kqLuu = await guiJSON(FORM[dangSua.loai].url ?? (dangSua.loai === "tai-chinh" ? "/api/so/tai-chinh" : "/api/so/" + dangSua.loai), du); }
  catch (loi) { return ($("o-sua-loi").textContent = loi.message); }
  finally { nutLuu.disabled = false; }
  if (dangSua.loai.startsWith("xoa-tk")) { $("o-sua").close(); nho.xoa("relic_ma"); alert("Đã xoá tài khoản và toàn bộ dữ liệu."); return location.reload(); }
  if (dangSua.loai === "doi-mk") { $("o-sua").close(); return alert(dich("Đã đổi mật khẩu.") + (kqLuu?.da_tat ? " " + (laEN ? `Turned off ${kqLuu.da_tat} other connection${kqLuu.da_tat > 1 ? "s" : ""}.` : `Đã tắt ${kqLuu.da_tat} kết nối khác.`) : du.tat_ket_noi === false ? " " + dich("Các kết nối khác vẫn giữ.") : "")); }
  $("o-sua").close(); taiTongQuan();
});
$("nut-xoa").onclick = async () => {
  if (!await hoi("Xoá mục này?")) return;
  try { await api(`/api/so/${dangSua.loai}/${dangSua.id}`, { method: "DELETE" }); }
  catch (loi) { return ($("o-sua-loi").textContent = loi.message); }
  $("o-sua").close(); taiTongQuan();
};
document.addEventListener("click", (e) => {
  const d = e.target.closest("[data-sua]"); if (!d || e.target.closest("button")) return;
  const [loai, i] = d.dataset.sua.split(":"), m = { "giao-dich": duLieu.giaoDich, "loi-hua": duLieu.hua, nhac: duLieu.nhacDs, lich: duLieu.lichDs }[loai][i];
  moForm(loai, { ...m, han: m.han?.replace(" ", "T"), luc: m.luc?.replace(" ", "T"), gio_phut: m.gio != null ? `${String(m.gio).padStart(2, "0")}:${String(m.phut).padStart(2, "0")}` : undefined });
});
function veSoTay(d) {
  $("ds-giao-dich").innerHTML = d.giaoDich.slice(0, 20).map((g, i) => `<div class="dong sua" data-sua="giao-dich:${i}"><span class="nhan">${an(g.luc.slice(5, 10))}</span><div class="noi">${an(g.mo_ta || g.nhom)}<div class="mo">${an(g.nhom)}</div></div><b class="${g.loai === "thu" ? "tien-thu" : ""}">${g.loai === "thu" ? "+" : "−"}${tien(g.so_tien)}</b></div>`).join("")
    || trong("", "Chưa có giao dịch", 'Bấm "+ Thêm thu chi" hoặc nói "trưa ăn bún 40k".');
  $("ds-nhac").innerHTML = d.nhacDs.map((n, i) => `<div class="dong sua" data-sua="nhac:${i}"><span class="nhan">${an(n.luc.slice(5))}</span><div class="noi">${an(n.viec)}${n.lap ? ` <small class="mo">🔁 ${an((LAP_NHAC.find((x) => x[0] === n.lap) ?? [, ""])[1].toLowerCase())}</small>` : ""}</div></div>`).join("")
    || trong("", "Chưa có nhắc việc", 'Bấm "+ Thêm nhắc việc" hoặc nói "mai 9h nhắc mình họp".');
}


const daXemNhac = () => { try { return JSON.parse(nho.lay("relic_nhac_da_xem") || "[]"); } catch { return []; } };
function veNhacToiGio(d) {
  const xem = daXemNhac(), ds = (d.nhacToiGio ?? []).filter((n) => !xem.includes(n.id));
  $("bang-nhac").hidden = !ds.length;
  $("bang-nhac").innerHTML = ds.map((n) => `<div class="nhac-toi"><span></span><div><b>${an(n.viec)}</b><small>${an(n.luc.slice(11))} ${laEN ? `on ${ngayEN(n.luc, false)}` : `hôm ${n.luc.slice(8, 10)}/${n.luc.slice(5, 7)}`}</small></div><button class="nut phu nho" data-goi="xemNhac" data-a0="${n.id}">Đã xem</button></div>`).join("");
  const daBao = JSON.parse(nho.lay("relic_nhac_da_bao") || "[]");
  for (const n of ds.filter((n) => !daBao.includes(n.id))) {
    if ("Notification" in window && Notification.permission === "granted") try { new Notification("Relic nhắc bạn", { body: n.viec, icon: "/app/icon-192.png", tag: "nhac-" + n.id }); } catch {}
    daBao.push(n.id);
  }
  nho.dat("relic_nhac_da_bao", JSON.stringify(daBao.slice(-100)));
  if ($("nut-bao") && "serviceWorker" in navigator) navigator.serviceWorker.ready.then((dk) => dk.pushManager?.getSubscription()).then((sub) => { $("nut-bao").hidden = !!sub; if (sub) luuMaChoSW(); }).catch(() => {});
}
function xemNhac(id) { nho.dat("relic_nhac_da_xem", JSON.stringify([...daXemNhac(), id].slice(-100))); veNhacToiGio(duLieu); }
const b64ToU8 = (b) => Uint8Array.from(atob(b.replace(/-/g, "+").replace(/_/g, "/") + "===".slice((b.length + 3) % 4)), (c) => c.charCodeAt(0));
async function batThongBao(im) {
  const bao = (chu, ok = false) => { chu = dich(chu); if (!im) alert(chu); return { ok, chu }; };
  if (!("Notification" in window) || !("serviceWorker" in navigator) || !("PushManager" in window))
    return bao("Trình duyệt này chưa nhận được thông báo. Trên iPhone: mở Relic bằng Safari, Chia sẻ → Thêm vào Màn hình chính, rồi mở Relic từ màn hình chính và bật lại.");
  if (await Notification.requestPermission() !== "granted") return bao("Trình duyệt đang chặn thông báo, nên Relic chưa nhắc được. Bật lại trong cài đặt trình duyệt rồi bấm Bật thông báo ở Hồ sơ > Thông báo.");
  try {
    const dk = await navigator.serviceWorker.ready;
    const sub = (await dk.pushManager.getSubscription()) ?? await dk.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey: b64ToU8(duLieu.kenhNhac.vapid) });
    await guiJSON("/api/day/dang-ky", { endpoint: sub.endpoint });
    if (!duLieu.kenhNhac.day) await guiJSON("/api/kenh-nhac", { day: true, email: duLieu.kenhNhac.email, xong_ban_ghi: duLieu.kenhNhac.xong_ban_ghi === true });
    await luuMaChoSW();
    taiTongQuan();
    return bao("Đã bật thông báo. Tới giờ, Relic sẽ báo kể cả khi app đang đóng.", true);
  } catch (e) { taiTongQuan(); return bao(dich("Chưa bật được thông báo: ") + e.message); }
}
async function luuMaChoSW() { try { if (ma) await (await caches.open("relic")).put("/__ma", new Response(ma)); } catch {} }
async function doiKenh(k, bat) {
  const kenh = { ...duLieu.kenhNhac, [k]: bat };
  try { await guiJSON("/api/kenh-nhac", { day: kenh.day, email: kenh.email, xong_ban_ghi: kenh.xong_ban_ghi === true }); taiTongQuan(); } catch (e) { alert(e.message); }
}
setInterval(() => { if (document.visibilityState === "visible" && ma) taiTongQuan(); }, 60_000);

function baoBienBanMoi(ds) {
  const ids = (ds ?? []).map((b) => b.id), lon = Math.max(0, ...ids), cu = Number(nho.lay("relic_bg_lon_nhat") || 0);
  nho.dat("relic_bg_lon_nhat", String(Math.max(lon, cu)));
  if (!cu || DEMO) return;
  const moi = ds.filter((b) => b.id > cu);
  if (!moi.length) return;
  document.querySelector(".tb-ban-ghi")?.remove();
  const p = document.createElement("div");
  p.className = "tb-ban-ghi"; p.setAttribute("role", "status");
  p.innerHTML = `<div><b>${moi.length > 1 ? (laEN ? `${moi.length} notes are ready` : `${moi.length} biên bản đã sẵn sàng`) : dich("Biên bản đã sẵn sàng")}</b><small>${an(moi.length > 1 ? moi.map((b) => b.tieu_de).slice(0, 2).join(", ") + (moi.length > 2 ? "…" : "") : moi[0].tieu_de)}</small></div><button class="nut nho">${moi.length > 1 ? dich("Xem bản ghi") : dich("Xem biên bản")}</button><button class="tb-dong" aria-label="Đóng">×</button>`;
  const dong = () => { p.classList.add("di"); setTimeout(() => p.remove(), 350); };
  p.querySelector(".nut").onclick = () => { dong(); moi.length > 1 ? moTab("ghi") : moBanGhi(moi[0].id); };
  p.querySelector(".tb-dong").onclick = dong;
  document.body.append(p);
  setTimeout(dong, 9000);
}
function taiTongQuan(ep = true) {
  if (!ma) return Promise.resolve(null);
  if (tongQuanDangTai) { if (ep) tongQuanCanTai = true; return tongQuanDangTai; }
  if (!ep && duLieu && Date.now() - tongQuanDaTai < 1500) return Promise.resolve(duLieu);
  tongQuanDangTai = thucSuTaiTongQuan().finally(() => {
    tongQuanDangTai = null;
    if (tongQuanCanTai) { tongQuanCanTai = false; taiTongQuan(); }
  });
  return tongQuanDangTai;
}
function theoNgonNguTaiKhoan(nn) {
  if (DEMO || (nn !== "vi" && nn !== "en") || nn === NGON_NGU) return false;
  nho.dat("relic_ngon_ngu", nn); location.reload(); return true;
}
const laMatMang = () => navigator.onLine === false;
const laLoiMang = (e) => e instanceof TypeError || e?.name === "TimeoutError" || e?.name === "AbortError";
function baoTai(loai) {
  const o = $("dai-tai"); if (!o) return;
  o.hidden = !loai; if (!loai) return;
  $("dai-tai-chu").textContent = dich({ dang: "Đang tải dữ liệu của bạn…", loi: "Relic chưa tải được dữ liệu. Dữ liệu của bạn vẫn còn, bấm Thử lại.", mat_mang: "Bạn đang ngoại tuyến. Relic sẽ tải lại khi có mạng." }[loai]);
  $("dai-tai-nut").hidden = loai !== "loi";
}
function thuTaiLai() { baoTai("dang"); taiTongQuan(); }
addEventListener("online", () => { if (ma && !DEMO) taiTongQuan(); });
addEventListener("offline", () => { if (ma && !DEMO) baoTai("mat_mang"); });
async function thucSuTaiTongQuan() {
  veViecVuaNho(); veLenhCho();
  if (!ma) return;
  const maCu = ma;
  const henDang = duLieu ? null : setTimeout(() => { if (!duLieu && ma === maCu) baoTai("dang"); }, 800);
  let loi = null;
  const d = await api("/api/tong-quan").catch((e) => { loi = e; return null; });
  clearTimeout(henDang);
  if (ma !== maCu) return;
  if (!d) { baoTai(!ma || loi?.daBao ? null : laMatMang(loi) ? "mat_mang" : "loi"); return; }
  baoTai(null);
  if (d.hoiLanDau && !DEMO && !moHoiLanDau.da) { moHoiLanDau.da = true; setTimeout(moHoiLanDau, 600); }
  if (nhapDo?.cho) { if (nhapDo.email && d.taiKhoan?.email === nhapDo.email) { nhapDo.cho = false; setTimeout(() => moForm(nhapDo.loai, { id: nhapDo.id }), 0); } else nhapDo = null; }
  duLieu = d; duLieuMa = maCu; tongQuanDaTai = Date.now();
  if (theoNgonNguTaiKhoan(d?.ai?.ngon_ngu)) return;
  veBanGhiCho(); veCamKetBanGhi(); baoBienBanMoi(d.banGhi); veTrangThaiXuLy(); if (!veGanDay.ds) veGanDay();
  const t = d.tien ?? { nganSachNgay: 0, chiHomNay: 0, chiThang: 0, tietKiem: 0, MUC_TIEU: 1, conThieu: 0, canDeDanhThang: 0 }, bayGio = new Date(Date.now() + 7 * 3600e3).toISOString().slice(0, 16).replace("T", " ");
  $("ho-so-ten").textContent = d.taiKhoan?.ten || d.ai.ten_goi || "";
  if (d.taiKhoan) $("ho-so-email").textContent = d.taiKhoan.email_an ? dich("Email ẩn qua Apple") : d.taiKhoan.email;
  veCachVao(d.taiKhoan);
  $("the-tai-khoan").hidden = !d.taiKhoan; $("nut-doi-mk").hidden = !d.taiKhoan?.co_mat_khau;
  veNhacToiGio(d);
  $("kn-day").checked = d.kenhNhac.day; $("kn-email").checked = d.kenhNhac.email; $("kn-xong").checked = d.kenhNhac.xong_ban_ghi === true; if ($("the-tu-gui")) $("the-tu-gui").checked = theTuGui(); veTelegram();
  $("kn-email").disabled = !d.kenhNhac.co_email || !d.taiKhoan; $("kn-email-chu").textContent = !d.taiKhoan ? "Cần đăng nhập bằng email." : !d.kenhNhac.co_email ? "Relic chưa bật gửi email." : "";
  $("kn-email-toi").textContent = d.taiKhoan?.email ? `(${laEN ? "to" : "tới"} ${d.taiKhoan.email})` : "";
  $("tu-dien").innerHTML = d.tuDien.map((x) => `<div class="dong"><div class="noi">${an(x.sai)} → <b>${an(x.dung)}</b></div><button class="nut phu nho" data-sai="${an(x.sai)}" data-goi="xoaTuDien" data-a0="$ds:sai">Xoá</button></div>`).join("") || '<p class="mo">Chưa có chữ nào.</p>';

  $("ngan-sach").textContent = tien(Math.max(0, t.nganSachNgay - t.chiHomNay));
  $("da-chi").textContent = laEN ? `Spent ${tien(t.chiHomNay)} / ${tien(t.nganSachNgay)} · this month ${tien(t.chiThang)}` : `Đã chi ${tien(t.chiHomNay)} / ${tien(t.nganSachNgay)} · tháng này ${tien(t.chiThang)}`;
  $("tiet-kiem").textContent = `${tien(t.tietKiem)} / ${tien(t.MUC_TIEU)}`;
  $("thanh-tk").style.width = Math.min(100, (t.tietKiem / t.MUC_TIEU) * 100) + "%";
  $("con-thieu").textContent = laEN ? `${tien(t.conThieu)} to go · save about ${tien(t.canDeDanhThang)}/month` : `Còn thiếu ${tien(t.conThieu)} · cần để dành ~${tien(t.canDeDanhThang)}/tháng`;
  $("theo-nhom").textContent = d.nhom;

  veFiles();
  veSoTay(d);
  $("ds-hua").innerHTML = d.hua.map((h, i) => `<div class="dong sua" data-sua="loi-hua:${i}"><div class="noi"><b style="font-weight:500">${an(h.ai_hua)}</b>${h.cho_ai ? ` <span class="mo">→ ${an(h.cho_ai)}</span>` : ""}<div>${an(h.noi_dung)}</div><div style="margin-top:6px">${h.han ? `<span class="nhan ${h.han < bayGio ? "tre" : ""}">${dich(h.han < bayGio ? "quá hạn" : "hạn")} ${an(h.han)}</span>` : `<span class="mo">${dich("chưa có hạn")}</span>`}</div></div><button class="nut phu nho" data-goi="xongHua" data-a0="${h.id}">Xong</button></div>`).join("")
    || trong("", "Không có việc nào đang theo dõi", 'Relic tự ghi việc từ bản ghi. Hoặc nói "thứ 6 nhà cung cấp gửi báo giá".');
  veCaiDat(d);
  veLoc(d); veBen(d); veHome(d); veMau(d); veGoi(d); veNutModel(); veConLam($("con-lam-ds"));
}

async function veTriNho() {
  const d = await api("/api/tri-nho").catch(() => null);
  if (!d || !$("tn-nho")) return;
  const ngay = (t) => laEN ? ngayEN(t) : `${t.slice(8, 10)}/${t.slice(5, 7)}/${t.slice(0, 4)}`;
  $("tn-nho").innerHTML = [...d.ho_so.map((x) => `<div class="dong"><div class="noi">${an(x)}</div><button class="nut phu nho" data-chu="${an(x)}" data-goi="xoaNho" data-a0="ho_so" data-a1="$ds:chu">${dich("Xoá")}</button></div>`),
    ...d.su_kien.map((x) => `<div class="dong"><div class="noi">${an(x.chu)}<div class="mo">${an(ngay(x.ngay))}</div></div><button class="nut phu nho" data-goi="xoaNho" data-a0="su_kien" data-a1="${Number(x.id)}">${dich("Xoá")}</button></div>`)].join("")
    || `<p class="mo">${dich("Chưa có gì. Relic nhớ dần sau mỗi bản ghi.")}</p>`;
  $("nguoi-quen").innerHTML = (d.nguoi_quen ?? []).map((x) => `<div class="dong"><div class="noi"><b>${an(x.cach_goi ? `${x.cach_goi} ${x.ten}` : x.ten)}</b><div class="mo">${an([x.vai_tro, laEN ? `${x.lan} recording${x.lan > 1 ? "s" : ""}` : `${x.lan} bản ghi`].filter(Boolean).join(" · "))}</div></div><button class="nut phu nho" data-ten="${an(x.ten)}" data-goi="xoaNguoiQuen" data-a0="$ds:ten">Xoá</button></div>`).join("") || `<p class="mo">${dich("Chưa có ai. Relic tự nhớ khi nhận ra tên người nói trong bản ghi.")}</p>`;
  $("ds-bai-hoc").innerHTML = d.bai_hoc.length
    ? d.bai_hoc.slice().reverse().map((b) => `<div class="cong-tac"><span>${an(b.chu)}<small>${an(b.luc)}</small></span><button class="nut phu nho" data-goi="xoaBaiHoc" data-a0="${an(b.id)}">${dich("Xoá")}</button></div>`).join("")
    : `<p class="mo" style="font-size:13px">${dich("Chưa có gì. Relic sẽ học dần khi bạn sửa.")}</p>`;
}
async function xoaNho(loai, gt) { await guiJSON("/api/tri-nho/xoa", { [loai]: gt }).catch((e) => alert(e.message)); veTriNho(); }
async function xoaBaiHoc(id) { await guiJSON("/api/bai-hoc/xoa", { id: String(id) }).catch((e) => alert(e.message)); veTriNho(); }
async function xoaHetTriNho() {
  if (!(await hoi(dich("Xoá hết những gì Relic nhớ về bạn, người quen và điều Relic đã học? Không khôi phục được."), dich("Xoá hết")))) return;
  await guiJSON("/api/tri-nho/xoa", { tat_ca: true }).catch((e) => alert(e.message));
  veTriNho();
}
function veCaiDat(d) {
  const a = d.ai, s = d.su_dung;
  $("ai-ten").value = a.ten_goi; $("ai-xung-ho").value = a.xung_ho; $("ai-giong").value = a.giong; $("ai-do-dai").value = a.do_dai; $("ai-ngon-ngu").value = a.ngon_ngu; $("ai-huong-dan").value = a.huong_dan; taiMucHoSo(); veDongHoSo();
  $("td-nhac-viec").checked = a.tu_dong.nhac_viec; $("td-tom-tat").checked = a.tu_dong.tom_tat_ngay; $("nhac-truoc").value = String(a.nhac_truoc ?? 0); $("bat-ban-tin").checked = !!a.ban_tin_sang; $("ban-tin-sang").value = a.ban_tin_sang || "07:00"; $("gio-tom-tat").value = a.gio_tom_tat || "20:00"; anDongGio();
  const muc = (ten, m, don) => { if (!m) return ""; const p = Math.min(100, (m.da / m.toi_da) * 100); return `<div class="muc-dung"><div class="hang"><span>${ten}</span><span class="mo">${don === "phút" ? (laEN ? `${Math.max(0, m.toi_da - m.da).toLocaleString("en-US")} of ${m.toi_da.toLocaleString("en-US")} min left` : `Còn ${Math.max(0, m.toi_da - m.da).toLocaleString("vi-VN")} / ${m.toi_da.toLocaleString("vi-VN")} phút`) : (laEN ? `${Math.round(p)}% used` : `Đã dùng ${Math.round(p)}%`)} · ${dich(m.ky === "thang" ? "làm mới đầu tháng" : m.ky === "tuan" ? "làm mới 15h Chủ nhật" : "làm mới mỗi ngày")}</span></div><div class="thanh"><i class="${p >= 80 ? "gan-het" : ""}" style="width:${p}%"></i></div></div>`; };
  $("goi-su-dung").innerHTML = muc("Ghi âm", s.ghi_am_phut, "phút") + muc("Hỏi Relic", s.ai, "câu") + muc("Suy nghĩ kỹ", s.suy_nghi, "câu") + muc("Nghe lại đoạn gốc", s.nghe_goc, "lần");
  $("goi-bang").innerHTML = Object.entries(s.bang_goi).map(([k, g]) => `<div class="${k === s.goi ? "dang-dung" : ""}" data-nhan="${dich("Đang dùng")}"><b>${dich(g.ten)}</b><span>${g.ghi_am_phut.toLocaleString(laEN ? "en-US" : "vi-VN")} ${dich("phút ghi âm/tháng")}</span><span>${g.ghi_toi_da_phut >= 60 ? g.ghi_toi_da_phut / 60 + " " + (laEN && g.ghi_toi_da_phut === 60 ? "hour" : dich("tiếng")) : (g.ghi_toi_da_phut ?? 30) + " " + dich("phút")} ${dich("mỗi lần ghi")}</span><span>${g.ai.toLocaleString(laEN ? "en-US" : "vi-VN")} ${dich("câu hỏi Relic/tuần")}</span></div>`).join("");
}

async function luuCaiDat() {
  const kq = $("luu-ai-kq");
  clearTimeout(luuCaiDat.an);
  try {
    await guiJSON("/api/cai-dat-ai", {
      ten_goi: $("ai-ten").value, xung_ho: $("ai-xung-ho").value, giong: $("ai-giong").value, do_dai: $("ai-do-dai").value, ngon_ngu: $("ai-ngon-ngu").value, huong_dan: $("ai-huong-dan").value,
      tu_dong: { loi_hua: false, nhac_viec: $("td-nhac-viec").checked, tom_tat_ngay: $("td-tom-tat").checked },
      nhac_truoc: Math.max(0, Math.min(1440, Math.round(Number($("nhac-truoc").value) || 0))), ban_tin_sang: $("bat-ban-tin").checked ? $("ban-tin-sang").value || "07:00" : "", gio_tom_tat: $("gio-tom-tat").value || "20:00",
    });
    kq.textContent = dich("Đã lưu"); kq.classList.remove("loi");
    veDongHoSo();
    theoNgonNguTaiKhoan($("ai-ngon-ngu").value);
  } catch (e) { kq.textContent = dich("Chưa lưu được") + ": " + e.message; kq.classList.add("loi"); }
  kq.classList.add("hien");
  luuCaiDat.an = setTimeout(() => kq.classList.remove("hien"), kq.classList.contains("loi") ? 5000 : 1600);
}
let henLuu = null;
for (const id of ["ai-ten", "ai-xung-ho", "ai-giong", "ai-do-dai", "ai-ngon-ngu", "ai-huong-dan", "td-nhac-viec", "td-tom-tat", "nhac-truoc", "bat-ban-tin", "ban-tin-sang", "gio-tom-tat"])
  $(id)?.addEventListener("change", () => { if (DEMO) return; clearTimeout(henLuu); henLuu = setTimeout(luuCaiDat, 300); });
const LINK_PHIM_TAT = "";
const laIphone = /iPhone|iPad|iPod/.test(navigator.userAgent);
const moTuManHinhChinh = navigator.standalone === true || matchMedia("(display-mode: standalone)").matches;
const TAM_AN_ACTION_IPHONE = true;
if (!TAM_AN_ACTION_IPHONE && LINK_PHIM_TAT && laIphone && moTuManHinhChinh && !nho.lay("relic_moi_action")) $("moi-action").hidden = false;
function anMoiAction() { $("moi-action").hidden = true; nho.dat("relic_moi_action", "1"); }
async function ganNutAction() {
  anMoiAction();
  if (!LINK_PHIM_TAT) { moTab("cai"); $("buoc-action").hidden = false; $("kq-action").textContent = ""; setTimeout(() => $("cai-action").scrollIntoView({ behavior: "smooth" }), 50); return; }
  try { await navigator.clipboard.writeText(ma ?? ""); } catch {}
  $("kq-action").textContent = "✓ Đã sao chép mã Relic. Dán vào khi iPhone hỏi, rồi vào Cài đặt → Nút Tác vụ → Phím tắt → Relic.";
  location.href = LINK_PHIM_TAT;
}
async function saoChep(chu, nut) {
  try { await navigator.clipboard.writeText(chu ?? ""); const cu = nut.textContent; nut.textContent = "✓ Đã sao chép"; setTimeout(() => nut.textContent = cu, 2000); }
  catch { await hoiNhap(dich("Sao chép thủ công:"), chu ?? "", dich("Đóng")); }
}
async function kichHoat(maMay, im) {
  if (!maMay?.trim()) return;
  try {
    const d = await guiJSON("/api/kich-hoat", { ma: maMay });
    maCho.xoa(); const tb = laEN ? (d.da_dung ? `The device is now on your account. Its free Pro period was already used, so no extra time was added. You're on the ${dich(d.ten_goi)} plan.` : `Relic device activated. You're on the ${dich(d.ten_goi)} plan.`) : d.da_dung ? `Đã gắn máy vào tài khoản. Máy này đã nhận Pro tặng kèm trước đó nên không cộng thêm. Bạn đang dùng gói ${d.ten_goi}.` : `Đã kích hoạt máy Relic. Bạn đang dùng gói ${d.ten_goi}.`;
    $("kq-may").textContent = "✓ " + tb;
    if (im) alert(tb);
    taiTongQuan();
  } catch (e) { if (im) { maCho.xoa(); return; } $("kq-may").textContent = e.message; }
}
async function xongHua(id) { await guiJSON("/api/loi-hua", { id, trang_thai: "xong" }); taiTongQuan(); }

const THU_VIEN_MAU = [
  ["tu_dong", "Chung", "Tự động", "Relic tự nhận ra đây là họp, gọi điện hay bài giảng rồi chọn cách viết."],
  ["hop", "Công việc", "Biên bản họp", "Quyết định đã chốt, con số, ai làm gì trước khi nào."],
  ["dao_tao", "Công việc", "Đào tạo nội bộ", "Quy trình, quy định, mẹo thực hành, viết thành tài liệu hướng dẫn."],
  ["phong_van", "Công việc", "Phỏng vấn", "Từng câu hỏi chính và ý trả lời, điểm mạnh, điểm cần làm rõ."],
  ["gap_khach", "Bán hàng", "Gặp khách hàng", "Khách cần gì, băn khoăn gì, mình nhận gửi gì."],
  ["cuoc_goi", "Bán hàng", "Cuộc gọi", "Lý do gọi, giá, số lượng, ngày giờ đã chốt, ai gọi lại."],
  ["tu_van", "Bán hàng", "Buổi tư vấn", "Tình huống, các phương án kèm ưu nhược điểm, khuyến nghị."],
  ["bai_giang", "Học tập", "Bài giảng", "Khái niệm, công thức, ví dụ, lời dặn về bài thi, dàn ý để ôn."],
  ["kham_benh", "Sức khoẻ", "Buổi khám", "Triệu chứng, chẩn đoán, thuốc và liều dùng đúng lời bác sĩ, ngày tái khám."],
  ["y_tuong", "Cá nhân", "Ghi ý tưởng", "Nói một mình: tách từng ý, nhóm theo chủ đề, việc tự nhắc mình làm."],
  ["nho_giup", "Cá nhân", "Nhớ giùm", "Một thông tin ngắn cần nhớ (chỗ gửi xe, mật mã cửa), sau hỏi Relic là ra."],
  ["nhat_ky", "Cá nhân", "Nhật ký", "Kể lại một ngày: đã làm gì, thấy sao, mai làm gì."],
];
let nhomMau = "Tất cả";
const NHOM_MAU_EN = { "Tất cả": "All", Chung: "General", "Công việc": "Work", "Bán hàng": "Sales", "Học tập": "Study", "Sức khoẻ": "Health", "Cá nhân": "Personal" };
const tenNhomMau = (n) => laEN ? NHOM_MAU_EN[n] ?? n : n;
function veMau(d) {
  const nhom = ["Tất cả", ...new Set(THU_VIEN_MAU.map((m) => m[1]))];
  $("mau-nhom").innerHTML = nhom.map((n) => `<button class="${n === nhomMau ? "chon" : ""}" data-goi="chonNhomMau" data-a0="${n}">${tenNhomMau(n)}</button>`).join("");
  $("mau-luoi").innerHTML = THU_VIEN_MAU.filter((m) => nhomMau === "Tất cả" || m[1] === nhomMau).map(([k, n, ten, mo]) => `<div class="mau-the ${d.mau === k ? "chon" : ""}"><span class="mo">${tenNhomMau(n)}</span><b>${ten}</b><p>${mo}</p><button class="nut ${d.mau === k ? "phu" : ""} nho" data-goi="chonMau" data-a0="${k}" ${d.mau === k ? "disabled" : ""}>${d.mau === k ? "Đang dùng" : "Dùng mẫu này"}</button></div>`).join("");
}
function veGoi(d) {
  quyenGoi = d.su_dung.quyen ?? quyenGoi;
  if ($("ai-khoa")) $("ai-khoa").hidden = !quyenGoi?.khoa_rieng;
  if (quyenGoi?.khoa_rieng && !khoaRiengCo && ma && !DEMO) napKhoaRieng();
  if (!moCheDo(cheDoTraLoi)) cheDoTraLoi = "relic";
  veNutModel();
  const lt = d.su_dung.luu_tru;
  if (lt && $("goi-luu-tru")) { const gb = (b) => (b / 1e9).toLocaleString(laEN ? "en-US" : "vi-VN", { maximumFractionDigits: b < 1e10 ? 1 : 0 }); const pt = lt.da / (lt.toi_da || 1); $("goi-luu-tru").textContent = (laEN ? `Storage: ${gb(lt.da)} of ${gb(lt.toi_da)} GB used` : `Lưu trữ: đã dùng ${gb(lt.da)} / ${gb(lt.toi_da)} GB`) + (pt >= 1 ? (laEN ? ". Over the plan amount; Relic keeps saving and never locks your files." : ". Đã vượt mức gói; Relic vẫn lưu, không khoá file.") : ""); }
  const cq = d.su_dung.ai, sn = d.su_dung.suy_nghi;
  if (cq && $("credit-con")) {
    const so = (n) => n.toLocaleString(laEN ? "en-US" : "vi-VN"), con = Math.max(0, cq.toi_da - cq.da), them = d.su_dung.ai_them?.luot ?? 0;
    const dong = [laEN ? `${so(con)} of ${so(cq.toi_da)} questions left` : `Còn ${so(con)} / ${so(cq.toi_da)} câu`];
    if (d.su_dung.quyen?.che_do_cao && sn?.toi_da) dong.push(laEN ? `Think deeper ${so(Math.max(0, sn.toi_da - sn.da))} / ${so(sn.toi_da)}` : `Suy nghĩ kỹ ${so(Math.max(0, sn.toi_da - sn.da))} / ${so(sn.toi_da)}`);
    if (them) dong.push(laEN ? `+${so(them)} added` : `+${so(them)} câu đã nạp`);
    $("credit-con").textContent = dong.join(" · ");
    $("credit-thanh").style.width = Math.min(100, (cq.da / (cq.toi_da || 1)) * 100) + "%";
    const lm = String(cq.lam_moi ?? ""), ngay = new Date(lm.slice(0, 10) + "T00:00:00Z");
    $("credit-lam-moi").textContent = !lm ? "" : laEN ? `Refills Sunday ${ngay.toLocaleDateString("en-GB", { day: "numeric", month: "short", timeZone: "UTC" })}, 3pm` : `Làm mới 15h Chủ nhật ${lm.slice(8, 10)}/${lm.slice(5, 7)}`;
  }
  const s = d.su_dung, g = s.ghi_am_phut, tk = d.thongKe ?? { so: 0, giay: 0, ngay: 0 };
  const thangSau = new Date(); thangSau.setMonth(thangSau.getMonth() + 1, 1);
  $("goi-phu").textContent = (laEN ? dich(s.ten_goi) + " plan" : "Gói " + s.ten_goi) + (s.thu_pro_den ? (laEN ? ` · comes with your Relic device, until ${ngayEN(s.thu_pro_den)}` : ` · tặng kèm máy Relic, dùng đến ${s.thu_pro_den.slice(8, 10)}/${s.thu_pro_den.slice(5, 7)}/${s.thu_pro_den.slice(0, 4)}`) : "");
  $("goi-con").textContent = laEN ? `${Math.max(0, g.toi_da - g.da).toLocaleString("en-US")} / ${g.toi_da.toLocaleString("en-US")} min` : `${Math.max(0, g.toi_da - g.da).toLocaleString("vi-VN")} / ${g.toi_da.toLocaleString("vi-VN")} phút`;
  $("goi-thanh").style.width = Math.min(100, (g.da / g.toi_da) * 100) + "%";
  $("goi-lam-moi").textContent = (laEN ? "Resets on " : "Làm mới ngày ") + (laEN ? thangSau.toLocaleDateString("en-US", { month: "short", day: "numeric", year: "numeric" }) : thangSau.toLocaleDateString("vi-VN"));
  $("tk-ngay").textContent = tk.ngay; $("tk-so").textContent = tk.so; $("tk-gio").textContent = (tk.giay / 3600).toFixed(1);
  veMuaThem(s);
  const ls = d.lichSuDung ?? [];
  $("goi-lich-su").innerHTML = ls.length ? ls.map((x) => `<div class="dong"><div class="noi">${an(laEN ? ngayEN(x.ngay, false) : x.ngay.slice(8, 10) + "/" + x.ngay.slice(5, 7))}</div><span class="mo">${laEN ? `${x.so} recording${x.so > 1 ? "s" : ""} · ${Number(x.phut).toLocaleString("en-US")} min` : `${x.so} bản ghi · ${Number(x.phut).toLocaleString("vi-VN")} phút`}</span></div>`).join("") : '<p class="mo">Chưa có bản ghi nào trong 30 ngày qua.</p>';
}
const tienVN = (n) => {
  const tg = Number(duLieu?.su_dung?.ty_gia_usd) || 0;
  if (!laEN) return `${Number(n).toLocaleString("vi-VN")}đ`;
  return `${Number(n).toLocaleString("en-US")} VND` + (tg ? ` (≈ $${(Number(n) / tg).toFixed(2)})` : "");
};
const ngayMua = (n) => laEN ? new Date(n + "T00:00:00Z").toLocaleDateString("en-GB", { day: "numeric", month: "short", year: "numeric", timeZone: "UTC" }) : `${n.slice(8, 10)}/${n.slice(5, 7)}/${n.slice(0, 4)}`;
function veMuaThem(s) {
  const goi = s.goi_them ?? {}, ds = $("mua-ds");
  if (!ds) return;
  ds.innerHTML = Object.entries(goi).map(([k, g]) => `<div class="mua-dong"><div><b>${an(laEN ? g.ten_en : g.ten)}</b><small>${tienVN(g.gia)}</small></div><button type="button" class="nut nho" data-goi="muaThem" data-a0="${an(k)}">${dich("Mua")}</button></div>`).join("");
  const pm = s.phut_mua, ai = s.ai_them, dong = [];
  if (pm?.con) dong.push(laEN ? `Extra minutes left: ${pm.con.toLocaleString("en-US")} (first batch expires ${ngayMua(pm.het_som)})` : `Phút mua thêm còn: ${pm.con.toLocaleString("vi-VN")} (lô gần nhất hết hạn ${ngayMua(pm.het_som)})`);
  if (ai?.luot) dong.push(laEN ? `${ai.luot} extra AI questions left, until ${ngayMua(ai.den)}` : `Còn ${ai.luot} câu hỏi AI đã nạp, dùng tới ${ngayMua(ai.den)}`);
  $("mua-con").textContent = dong.join(" · ");
}
function lucLamMoi() {
  const lm = String(duLieu?.su_dung?.ai?.lam_moi ?? "");
  if (!lm) return laEN ? "Sunday at 3pm" : "15h Chủ nhật";
  return laEN ? `Sunday ${new Date(lm.slice(0, 10) + "T00:00:00Z").toLocaleDateString("en-GB", { day: "numeric", month: "short", timeZone: "UTC" })} at 3pm` : `15h Chủ nhật ${lm.slice(8, 10)}/${lm.slice(5, 7)}`;
}
function veThanhHetCau(het) { const t = $("het-cau-thanh"); if (t) t.hidden = !het; }
function moHetCau(ma = "ai_7_ngay") {
  const d = $("o-het-cau"); if (!d || d.open) return;
  moHetCau.daTuMo = true;
  const g = duLieu?.su_dung?.goi_them?.[ma];
  $("het-cau-chu").textContent = laEN ? `You've used this week's AI questions. They refill ${lucLamMoi()}. To keep asking before then:` : `Bạn đã dùng hết câu hỏi AI tuần này. Câu hỏi sẽ làm mới lúc ${lucLamMoi()}. Để hỏi tiếp trước lúc đó:`;
  if (g) $("het-cau-mua").textContent = laEN ? `Add ${g.luot} questions · ${tienVN(g.gia)}` : `Nạp ${g.luot} câu · ${tienVN(g.gia)}`;
  $("het-cau-doi").textContent = laEN ? `Wait until ${lucLamMoi()}` : `Đợi đến ${lucLamMoi()}`;
  d.querySelectorAll("button").forEach((b) => b.onclick = (ev) => { ev.preventDefault(); d.close(); if (b.value === "mua") muaThem(ma); });
  d.showModal();
}
let muaDang = null;
async function muaThem(ma) {
  if (DEMO) return alert(dich("Đây là bản xem thử. Đăng ký để mua thêm."));
  let d;
  try { d = await guiJSON("/api/mua-them", { ma }); } catch (e) { return alert(e.message); }
  const goi = duLieu?.su_dung?.goi_them?.[ma];
  $("mua-tieu").textContent = goi ? (laEN ? goi.ten_en : goi.ten) : dich("Mua thêm");
  $("mua-gia").textContent = laEN ? "Scan with your banking app. Relic adds it automatically once the transfer arrives." : "Quét bằng app ngân hàng. Tiền về là Relic tự cộng, không cần báo.";
  $("mua-qr").src = d.qr ?? ""; $("mua-qr").hidden = !d.qr;
  $("mua-nh").textContent = d.ngan_hang?.ma ?? ""; $("mua-stk").textContent = d.ngan_hang?.stk ?? ""; $("mua-chu").textContent = d.ngan_hang?.ten ?? "";
  $("mua-tien").textContent = tienVN(d.so_tien); $("mua-nd").textContent = d.noi_dung ?? "";
  $("mua-tt").textContent = dich("Đang chờ tiền về…");
  $("o-mua").showModal();
  const lan = { id: d.id, tu: Date.now() }; muaDang = lan;
  while (muaDang === lan && $("o-mua").open && Date.now() - lan.tu < 20 * 60e3) {
    await new Promise((r) => setTimeout(r, 4000));
    if (muaDang !== lan || !$("o-mua").open) return;
    const x = await api("/api/mua-them/" + lan.id).catch(() => null);
    if (x?.trang_thai === "da_tra") { $("mua-tt").textContent = dich("Đã nhận tiền, Relic đã cộng vào tài khoản của bạn."); $("mua-qr").hidden = true; taiTongQuan(); muaDang = null; return; }
  }
  if (muaDang === lan && $("o-mua").open) $("mua-tt").textContent = dich("Chưa thấy tiền về. Chuyển xong rồi thì đợi vài phút, Relic sẽ tự cộng và báo bạn.");
}
function dongMua() { muaDang = null; $("o-mua").close(); }
function chepMua(id) { const t = $(id)?.textContent ?? ""; navigator.clipboard?.writeText(t).then(() => { const n = document.querySelector(`[data-goi="chepMua"][data-a0="${id}"]`); if (n) { n.textContent = dich("Đã chép"); setTimeout(() => (n.textContent = dich("Chép")), 1500); } }).catch(() => {}); }
function locBen(v) {
  if (![...$("loc-loai").options].some((o) => o.value === v)) $("loc-loai").add(new Option(v, v));
  $("loc-loai").value = v; moTab("ghi");
}
const dsThuMuc = (d) => d?.thu_muc ?? [...new Set((d?.banGhi ?? []).map((b) => b.thu_muc).filter(Boolean))].map((ten) => ({ ten, so: (d?.banGhi ?? []).filter((b) => b.thu_muc === ten).length }));
const racCua = (d) => d?.thung_rac ?? (d?.thungRac ?? []).map((b) => ({ loai: "ban_ghi", ...b }));
function veLoc(d) {
  const cu = $("loc-loai").value, thuMuc = dsThuMuc(d);
  $("loc-loai").innerHTML = `<option value="">${dich("Tất cả bản ghi")}</option>` + thuMuc.map((t) => `<option value="tm:${an(t.ten)}">${an(t.ten)}</option>`).join("") + `<option value="rac" hidden>${dich("Thùng rác")}</option><option value="__moi">${dich("Thư mục mới")}</option>`;
  $("loc-loai").value = [...$("loc-loai").options].some((o) => o.value === cu && cu !== "__moi") ? cu : "";
  veLoc.cu = $("loc-loai").value; veMenuLoc();
  $("ben-thu-muc").innerHTML = thuMuc.map((t) => `<button class="phu" data-goi="locBen" data-a0="tm:${an(t.ten)}">${an(t.ten)}<b>${t.so || ""}</b></button>`).join("");
  const soRac = racCua(d).length;
  $("ben-so-rac").textContent = soRac || ""; $("ben-rac").hidden = !soRac;
  document.querySelectorAll(".so-rac").forEach((x) => (x.textContent = soRac ? ` ${soRac}` : ""));
}
const MUI_TEN = '<svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2.4" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>';
function lamNgayGio(o) {
  if (o.dataset.menu) return; o.dataset.menu = "1";
  const pad = (n) => String(n).padStart(2, "0"), ngayCua = (d) => `${d.getUTCFullYear()}-${pad(d.getUTCMonth() + 1)}-${pad(d.getUTCDate())}`;
  const homNay = new Date(Date.now() + 7 * 3600e3), THU = laEN ? ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"] : ["CN", "T2", "T3", "T4", "T5", "T6", "T7"];
  const tenNgay = (k, i) => i === 0 ? dich("Hôm nay") : i === 1 ? dich("Ngày mai") : (() => { const d = new Date(k + "T00:00:00Z"); return `${THU[d.getUTCDay()]}, ${d.getUTCDate()}/${d.getUTCMonth() + 1}`; })();
  const sNgay = document.createElement("select"), sGio = document.createElement("select"), hang = document.createElement("div");
  hang.className = "hang-nut ngay-gio"; sNgay.setAttribute("aria-label", dich("Ngày")); sGio.setAttribute("aria-label", dich("Giờ"));
  const veLua = () => {
    const [d, t] = String(o.value || "").split("T"), ngay = [];
    for (let i = 0; i < 60; i++) ngay.push(ngayCua(new Date(homNay.getTime() + i * 864e5)));
    if (d && !ngay.includes(d)) ngay.push(d);
    sNgay.innerHTML = `<option value="">${dich("Chưa chọn ngày")}</option>` + ngay.sort().map((k) => `<option value="${k}">${an(tenNgay(k, ngay.indexOf(k)))}</option>`).join("");
    const gio = []; for (let p = 0; p < 24 * 60; p += 15) gio.push(`${pad(Math.floor(p / 60))}:${pad(p % 60)}`);
    const tt = (t || "").slice(0, 5); if (tt && !gio.includes(tt)) gio.push(tt);
    sGio.innerHTML = gio.sort().map((k) => `<option value="${k}">${k}</option>`).join("");
    sNgay.value = d || ""; sGio.value = tt || "09:00"; sGio.disabled = !d;
  };
  const ghi = () => { const v = sNgay.value ? `${sNgay.value}T${sGio.value || "09:00"}` : ""; sGio.disabled = !sNgay.value; gocDat.call(o, v); o.dispatchEvent(new Event("input", { bubbles: true })); o.dispatchEvent(new Event("change", { bubbles: true })); };
  sNgay.addEventListener("change", ghi); sGio.addEventListener("change", ghi);
  const mo = Object.getOwnPropertyDescriptor(Object.getPrototypeOf(o), "value"), gocDat = mo.set;
  Object.defineProperty(o, "value", { configurable: true, get() { return mo.get.call(this); }, set(v) { mo.set.call(this, v); veLua(); } });
  o.hidden = true; o.setAttribute("aria-hidden", "true"); o.tabIndex = -1;
  hang.append(sNgay, sGio); o.after(hang); veLua();
}
let nguoiMoAI = false;
$("ai-them")?.querySelector("summary")?.addEventListener("click", () => { nguoiMoAI = !$("ai-them").open; });
$("ai-them")?.addEventListener("toggle", (e) => {
  const doNguoi = nguoiMoAI; nguoiMoAI = false;
  if (!e.target.open || !doNguoi) return;
  const nut = e.target.querySelector('[data-goi="moAICuaBan"]'), hang = nut?.parentElement, muc = hang?.previousElementSibling?.matches(".ai-tieu") ? hang.previousElementSibling : hang;
  if (!nut || !muc) return;
  requestAnimationFrame(() => {
    muc.style.scrollMarginTop = `${Math.max(0, document.querySelector("header")?.getBoundingClientRect().bottom ?? 0) + 12}px`;
    muc.scrollIntoView({ block: "start" });
    nut.focus({ preventScroll: true });
  });
});
function datChoMenu(nut, ds) {
  const r = nut.getBoundingClientRect(), le = 8, duoi = innerHeight - r.bottom - le, tren = r.top - le;
  const rong = Math.min(Math.max(r.width, 240), 320, innerWidth - le * 2), len = duoi < 220 && tren > duoi;
  Object.assign(ds.style, { position: "fixed", zIndex: "1000", width: `${rong}px`, minWidth: `${rong}px`, left: `${Math.min(Math.max(r.left, le), innerWidth - rong - le)}px`, right: "auto",
    top: len ? "auto" : `${r.bottom + 6}px`, bottom: len ? `${innerHeight - r.top + 6}px` : "auto", maxHeight: `${Math.max(120, (len ? tren : duoi) - 6)}px` });
}
addEventListener("scroll", (e) => { for (const m of document.querySelectorAll("details.menu-chon[open]")) if (!m.contains(e.target)) m.open = false; }, true);
addEventListener("resize", () => document.querySelectorAll("details.menu-chon[open]").forEach((m) => (m.open = false)));
function lamMenuChon(o) {
  if (!o || o.dataset.menu || o.id === "loc-loai" || o.closest("[data-giu-goc]")) return;
  if (o.tagName === "INPUT" && o.type === "datetime-local") return lamNgayGio(o);
  const laGio = o.tagName === "INPUT" && o.type === "time";
  if (o.tagName !== "SELECT" && !laGio) return;
  o.dataset.menu = "1";
  const m = document.createElement("details"); m.className = "bb-menu menu-chon";
  m.innerHTML = `<summary class="o-chon" aria-haspopup="menu"><span></span>${MUI_TEN}</summary><div class="ds-model bb-menu-ds" role="menu"></div>`;
  const nut = m.querySelector("summary"), ds = m.querySelector("[role=menu]");
  const nhan = o.getAttribute("aria-label") || o.labels?.[0]?.textContent?.trim() || "";
  const gioDs = () => { const v = o.value, ds2 = []; for (let p = 5 * 60; p < 24 * 60; p += 30) ds2.push(`${String(Math.floor(p / 60)).padStart(2, "0")}:${String(p % 60).padStart(2, "0")}`); if (v && !ds2.includes(v)) ds2.push(v); return ds2.sort().map((x) => [x, x]); };
  const lua = () => laGio ? gioDs() : [...o.options].filter((x) => !x.hidden).map((x) => [x.value, dich(x.text)]);
  const ve = () => {
    const v = o.value, chon = lua().find(([k]) => k === v);
    nut.firstChild.textContent = chon?.[1] ?? (v || (laGio ? dich("Chưa chọn giờ") : ""));
    nut.setAttribute("aria-label", nhan ? `${nhan}: ${nut.firstChild.textContent}` : nut.firstChild.textContent);
    ds.innerHTML = lua().map(([k, t]) => `<button type="button" role="menuitemradio" aria-checked="${k === v}" data-v="${an(k)}"><b>${an(t)}</b></button>`).join("");
  };
  ds.addEventListener("click", (e) => {
    const b = e.target.closest("[data-v]"); if (!b) return;
    o.value = b.dataset.v; o.dispatchEvent(new Event("input", { bubbles: true })); o.dispatchEvent(new Event("change", { bubbles: true }));
    setTimeout(() => { m.open = false; nut.focus(); });
  });
  m.addEventListener("toggle", () => { if (m.open) { ve(); datChoMenu(nut, ds); (ds.querySelector('[aria-checked="true"]') ?? ds.querySelector("[role^=menuitem]"))?.focus(); } });
  const goc = Object.getOwnPropertyDescriptor(Object.getPrototypeOf(o), "value");
  Object.defineProperty(o, "value", { configurable: true, get() { return goc.get.call(this); }, set(v) { goc.set.call(this, v); ve(); } });
  o.hidden = true; o.setAttribute("aria-hidden", "true"); o.tabIndex = -1;
  o.after(m); ve();
}
const lamMenuTrong = (goc) => goc.querySelectorAll?.("select, input[type=time], input[type=datetime-local]").forEach(lamMenuChon);
lamMenuTrong(document);
new MutationObserver((ds) => { for (const d of ds) for (const n of d.addedNodes) if (n.nodeType === 1) { if (n.matches?.("select, input[type=time], input[type=datetime-local]")) lamMenuChon(n); lamMenuTrong(n); } }).observe(document.body, { childList: true, subtree: true });
const soViecMo = (d) => (d?.nhacDs?.length ?? 0) + (d?.hua?.length ?? 0);
const datCongTac = (id, v) => { const o = $(id); if (!o) return; o.checked = !!v; o.dispatchEvent(new Event("change", { bubbles: true })); };
const datGiaTri = (id, v) => { const o = $(id); if (!o) return; o.value = v; o.dispatchEvent(new Event("change", { bubbles: true })); };
const CON_LAM = [
  { ma: "thong_bao", icon: "thong_bao", ten: "Nhắc đúng giờ (thông báo)", cau: "Relic báo trên máy này khi tới giờ việc bạn đã đặt. Không quảng cáo.", bat: (d) => d?.kenhNhac?.day === true, doi: async (v) => { if (v) return batThongBao(true); await doiKenh("day", false); } },
  { ma: "tom_tat", ten: "Tổng kết mỗi tối 20:00", cau: "Mỗi tối Relic tóm tắt việc trong ngày, Chủ nhật tóm tắt cả tuần.", bat: (d) => d?.ai?.tu_dong?.tom_tat_ngay === true, doi: (v) => datCongTac("td-tom-tat", v) },
  { ma: "bao_truoc", ten: "Báo trước giờ hẹn", cau: "Nhắc sớm 15 phút trước mỗi lịch hẹn. Đổi số phút ở Hồ sơ > Thông báo.", bat: (d) => Number(d?.ai?.nhac_truoc) > 0, doi: (v) => datGiaTri("nhac-truoc", v ? "15" : "0") },
  { ma: "lich", icon: "lich", ten: "Lịch (Google / Apple Calendar)", cau: "Việc có hạn và lời nhắc hiện trong lịch bạn đang dùng.", mo: () => moChoNay("cai:lich") },
  { ma: "ai", icon: "ket_noi_ai", ten: "Kết nối AI", cau: "Cách chính để dùng AI của bạn với Relic: Claude, ChatGPT, Gemini, Grok hay Muse đọc bản ghi và việc của bạn.", mo: () => moChoNay("cai:ai") },
  { ma: "nang_cao", icon: "cai_dat", ten: "Công cụ nâng cao", cau: "Từ điển riêng, người quen, xuất danh sách bản ghi, nhóm, tìm quanh đây.", bat: () => $("bat-nang-cao")?.checked === true, doi: (v) => datCongTac("bat-nang-cao", v) },
  { ma: "khoa_rieng", ten: "AI riêng của bạn (API key)", cau: "Hỏi Relic bằng Claude hoặc GPT trên tài khoản API của bạn, không trừ lượt Relic.", co: () => !!quyenGoi?.khoa_rieng, mo: () => { moChoNay("cai:ai"); setTimeout(() => $("ai-khoa")?.scrollIntoView({ block: "start" }), 300); } },
  { ma: "suy_nghi", ten: "Suy nghĩ kỹ", cau: "Cho câu cần viết, phân tích hay so sánh, trả lời chậm hơn. Chọn ở ô hỏi: Nhanh, Bình thường, Suy nghĩ kỹ.", co: () => !!quyenGoi?.che_do_cao, mo: () => { moTab("noi"); setTimeout(() => $("phan-doan")?.querySelector('[aria-checked="true"]')?.focus(), 50); } },
];
function veConLam(o, boThongBao = false) {
  if (!o) return;
  o.innerHTML = CON_LAM.filter((f) => (!f.co || f.co()) && !(boThongBao && f.ma === "thong_bao")).map((f) => f.doi
    ? `<label class="cong-tac"><span><b>${f.icon ? `<i class="icon-relic" data-icon="${f.icon}" aria-hidden="true"></i>` : ""}${an(dich(f.ten))}</b><small>${an(dich(f.cau))}</small></span><input type="checkbox" data-con-lam="${f.ma}"${f.bat(duLieu) ? " checked" : ""}></label>`
    : `<div class="cong-tac"><span><b>${f.icon ? `<i class="icon-relic" data-icon="${f.icon}" aria-hidden="true"></i>` : ""}${an(dich(f.ten))}</b><small>${an(dich(f.cau))}</small></span><button class="nut phu nho" type="button" data-con-lam-mo="${f.ma}">${dich("Mở")}</button></div>`).join("");
}
document.addEventListener("change", async (e) => {
  const ma = e.target?.dataset?.conLam; if (!ma || DEMO) return;
  const f = CON_LAM.find((x) => x.ma === ma); const kq = await f?.doi?.(e.target.checked);
  if (kq?.chu && $("cl-tt")) $("cl-tt").textContent = kq.chu;
  setTimeout(async () => { await taiTongQuan(); veConLam($("con-lam-ds")); if ($("o-con-lam")?.open) veConLam($("cl-ds"), true); }, 800);
});
document.addEventListener("click", (e) => {
  const ma = e.target?.closest?.("[data-con-lam-mo]")?.dataset.conLamMo; if (!ma) return;
  $("o-con-lam")?.open && $("o-con-lam").close();
  CON_LAM.find((x) => x.ma === ma)?.mo?.();
});
function moHoiLanDau() {
  const d = $("o-con-lam"); if (!d || d.open) return;
  veConLam($("cl-ds"), true); $("cl-tt").textContent = "";
  $("cl-bat").onclick = async () => { const kq = await batThongBao(true); $("cl-tt").textContent = kq?.chu ?? ""; $("cl-bat").hidden = !!kq?.ok; $("cl-sau").textContent = dich(kq?.ok ? "Xong" : "Để sau"); taiTongQuan(); };
  d.addEventListener("close", () => { if (!DEMO && ma) guiJSON("/api/hoi-lan-dau", {}).catch(() => {}); }, { once: true });
  $("cl-bat").hidden = false; $("cl-sau").textContent = dich("Để sau");
  d.showModal();
}
function veMenuLoc() {
  const s = $("loc-loai"); if (!s || !$("loc-ds")) return;
  $("loc-ten").textContent = s.options[s.selectedIndex]?.text ?? dich("Tất cả bản ghi");
  $("loc-ds").innerHTML = [...s.options].filter((o) => !o.hidden || o.selected).map((o) => o.value === "__moi"
    ? `<button type="button" role="menuitem" data-goi="chonMenuLoc" data-a0="__moi">${an(o.text)}</button>`
    : `<button type="button" role="menuitemradio" aria-checked="${o.selected}" data-goi="chonMenuLoc" data-a0="${an(o.value)}"><b>${an(o.text)}</b></button>`).join("");
}
function chonMenuLoc(v) { $("loc-loai").value = v; doiLoc(); setTimeout(() => { $("loc-menu").open = false; $("loc-nut").focus(); }); }
addEventListener("keydown", (e) => {
  const m = e.target.closest?.(".bb-menu"); if (!m?.open) return;
  if (e.key === "Escape") { m.open = false; m.querySelector("summary")?.focus(); e.preventDefault(); e.stopImmediatePropagation(); return; }
  if (e.key !== "ArrowDown" && e.key !== "ArrowUp") return;
  const ds = [...m.querySelectorAll('[role^="menuitem"]')].filter((x) => x.offsetParent !== null); if (!ds.length) return;
  const i = ds.indexOf(document.activeElement);
  ds[(i + (e.key === "ArrowDown" ? 1 : ds.length - 1)) % ds.length].focus(); e.preventDefault();
}, true);
document.addEventListener("toggle", (e) => { if (e.target.id === "loc-menu" && e.target.open) (e.target.querySelector('[aria-checked="true"]') ?? e.target.querySelector('[role^="menuitem"]'))?.focus(); }, true);
function doiLoc() {
  if ($("loc-loai").value === "__moi") { $("loc-loai").value = veLoc.cu ?? ""; return void taoThuMuc(); }
  veLoc.cu = $("loc-loai").value; veFiles();
}
async function taoThuMuc() {
  const t = ((await hoiNhap(dich("Tên thư mục mới:"))) || "").trim().slice(0, 40); if (!t) return;
  try { const d = await guiJSON("/api/thu-muc", { ten: t }); await taiTongQuan(); locBen(`tm:${d.thu_muc.ten}`); } catch (e) { alert(e.message); }
}
const thuMucDangXem = () => { const v = $("loc-loai").value; return v.startsWith("tm:") ? dsThuMuc(duLieu).find((t) => t.ten === v.slice(3)) : null; };
async function doiTenThuMucDangXem() {
  const t = thuMucDangXem(); if (!t?.id) return;
  const moi = ((await hoiNhap(dich("Tên mới cho thư mục:"), t.ten)) || "").trim().slice(0, 40); if (!moi || moi === t.ten) return;
  try { const d = await guiJSON(`/api/thu-muc/${t.id}`, { ten: moi }); await taiTongQuan(); locBen(`tm:${d.thu_muc.ten}`); } catch (e) { alert(e.message); }
}
async function xoaThuMucDangXem() {
  const t = thuMucDangXem(); if (!t?.id) return;
  if (!await hoi(laEN ? `Delete the folder "${t.ten}"? Its recordings stay and move back to All recordings.` : `Xoá thư mục "${t.ten}"? Bản ghi vẫn còn, chuyển về Tất cả bản ghi.`, dich("Xoá thư mục"))) return;
  try { await api(`/api/thu-muc/${t.id}`, { method: "DELETE" }); $("loc-loai").value = ""; await taiTongQuan(); moTab("ghi"); } catch (e) { alert(e.message); }
}
function moThungRac() { document.querySelectorAll(".ghi-menu").forEach((m) => (m.open = false)); locBen("rac"); }
async function khoiPhucNhac(id) { try { await guiJSON(`/api/thung-rac/nhac/${id}/khoi-phuc`, {}); await taiTongQuan(); veFiles(); } catch (e) { alert(e.message); } }
async function xoaHanNhac(id) {
  if (!await hoi(dich("Xoá hẳn lời nhắc này? Không khôi phục được."), dich("Xoá hẳn"))) return;
  try { await api(`/api/thung-rac/nhac/${id}`, { method: "DELETE" }); await taiTongQuan(); veFiles(); } catch (e) { alert(e.message); }
}
async function doiThuMuc(id, cu) {
  const co = dsThuMuc(duLieu).map((t) => t.ten);
  const t = await hoiNhap((laEN ? "Folder name (leave empty to remove from the folder):" : "Tên thư mục (để trống để bỏ khỏi thư mục):") + (co.length ? (laEN ? " Existing: " : " Đang có: ") + co.join(", ") : ""), cu); if (t === null) return;
  try { await guiJSON(`/api/ban-ghi/${id}/thu-muc`, { thu_muc: t }); moBanGhi(id); } catch (e) { alert(e.message); }
}
async function khoiPhuc(id) { try { await guiJSON(`/api/ban-ghi/${id}/khoi-phuc`, {}); taiTongQuan(); } catch (e) { alert(e.message); } }
async function xoaHan(id) {
  if (!await hoi("Xoá hẳn bản ghi #" + id + " và file âm thanh? Không khôi phục được.")) return;
  try { await api("/api/ban-ghi/" + id, { method: "DELETE" }); taiTongQuan(); } catch (e) { alert(e.message); }
}
async function xuatExcel(loai) {
  const ten = { "giao-dich": "giao dịch tài chính", "loi-hua": "việc theo dõi", "ban-ghi": "danh sách bản ghi", viec: "việc cần làm từ các bản ghi" }[loai];
  const r = await fetch("/api/xuat/excel?loai=" + loai, { headers: { "X-Khoa": ma } });
  if (!r.ok) return alert("Chưa xuất được file Excel, thử lại sau nha.");
  const a = Object.assign(document.createElement("a"), { href: URL.createObjectURL(await r.blob()), download: `relic-${loai}.xls` });
  a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 5000);
}
function veBen(d) {
  veGoiYVaAI(d);
  const s = d.su_dung.ghi_am_phut ?? { da: 0, toi_da: 1 };
  $("ben-so-hua").textContent = soViecMo(d) || ""; $("ben-so-ghi").textContent = d.banGhi.length || "";
  const thu = d.su_dung.thu_pro_den;
  $("ben-goi-ten").textContent = thu ? (laEN ? `Pro plan · until ${ngayEN(thu)}` : `Gói Pro · đến ${thu.slice(8, 10)}/${thu.slice(5, 7)}/${thu.slice(0, 4)}`) : (laEN ? dich(d.su_dung.ten_goi) + " plan" : "Gói " + d.su_dung.ten_goi);
  const tenTk = DEMO ? "Bản xem thử" : d.taiKhoan?.ten || d.ai.ten_goi || (d.taiKhoan?.email ?? "").split("@")[0] || "Tài khoản của bạn";
  $("ben-tk-ten").textContent = tenTk; $("ben-tk-chu").textContent = tenTk.trim()[0]?.toUpperCase() ?? "R";
  $("ben-tk-email").textContent = DEMO ? "Đăng ký để dùng thật" : d.taiKhoan?.email ?? "Hồ sơ và cài đặt";
  $("ben-goi-thanh").style.width = Math.min(100, (s.da / s.toi_da) * 100) + "%";
  const cq = d.su_dung.ai;
  veThanhHetCau(!!cq && cq.da >= cq.toi_da && !(d.su_dung.ai_them?.luot > 0));
  if (cq && $("ben-credit")) { const pt = Math.min(100, Math.round((cq.da / (cq.toi_da || 1)) * 100)), con = Math.max(0, cq.toi_da - cq.da) + (d.su_dung.ai_them?.luot ?? 0); $("ben-credit-thanh").style.width = pt + "%"; $("ben-credit-thanh").style.background = pt >= 80 ? "#FF8A1F" : ""; $("ben-credit").textContent = laEN ? `${con} AI questions left this week` : `Còn ${con} câu hỏi AI tuần này`; }
  $("ben-goi-thanh").style.background = s.da / s.toi_da >= 0.8 ? "#FF8A1F" : "";
  $("ben-goi-con").textContent = laEN ? `${(s.toi_da - s.da).toLocaleString("en-US")} recording minutes left this month` : `Còn ${(s.toi_da - s.da).toLocaleString("vi-VN")} phút ghi âm tháng này`;
}
const CO_TIEN = /(\d[\d.,]*\s*(k|nghìn|ngàn|tr|triệu|tỷ|đ|đồng|vnđ|vnd|usd)(?![\p{L}])|[$₫]\s?\d)/iu;
function dongViec(v) {
  const nguon = /^bản ghi #(\d+)$/.exec(v.nguon ?? "");
  const gio = v.luc ? (v.luc.slice(0, 10) === ngayVNHomNay() ? v.luc.slice(11, 16) : lucMay(v.luc)) : "";
  const nguoi = v.ai && v.ai !== "Bạn" ? v.ai : "";
  const phu = [gio ? `<span class="cv-gio${v.tre ? " tre" : v.sap ? " sap" : ""}">${gio}</span>` : "", nguoi ? `<span class="cv-nguoi">${an(nguoi)}</span>` : "", v.ai_sua ? `<span class="cv-nguoi">${dich("do AI")} ${an(v.ai_sua)}</span>` : ""].join("");
  const nghe = v.cau_goc && nguon && Number.isInteger(v.giay_goc) ? `<button class="nghe-goc" data-goi="ngheGoc" data-a0="$this" data-a1="${nguon[1]}" data-a2="${v.giay_goc}" aria-label="${dich("Nghe lại đoạn gốc")}">▶</button>` : "";
  const nutMo = v.yeu_cau ? "" : v.de_xuat
    ? `<button data-goi="suaViec" data-a0="${v.loai}" data-a1="${v.id}">${dich("Sửa")}</button>`
    : `<button data-goi="hoanViec" data-a0="${v.loai}" data-a1="${v.id}" data-a2="60" data-a3="${an(v.luc ?? "")}">+1 giờ</button><button data-goi="hoanViec" data-a0="${v.loai}" data-a1="${v.id}" data-a2="1440" data-a3="${an(v.luc ?? "")}">${dich("+1 ngày")}</button><button data-goi="suaViec" data-a0="${v.loai}" data-a1="${v.id}">${dich("Sửa")}</button><button data-goi="hoiVeViec" data-a0="${an(v.chu)}">${dich("Hỏi Relic")}</button>${v.luc?.length > 10 ? `<button data-goi="themVaoLich" data-a0="${v.loai}" data-a1="${v.id}">Google Calendar</button>` : ""}`;
  const chiTiet = `${nguon ? `<button class="lk" data-goi="moBanGhi" data-a0="${nguon[1]}">${laEN ? "Recording" : "Bản ghi"} #${nguon[1]}</button>` : ""}<div class="viec-nut">${v.ai_bo ? `<button data-goi="hoanTacAI" data-a0="${v.loai === "nhac" ? "nhac" : "loi_hua"}" data-a1="${v.id}">${dich("Hoàn tác")}</button>` : ""}${nutMo}</div>`;
  return `<div class="viec${choXong.has(`${v.loai}:${v.id}`) ? " da-xong" : ""}" data-k="${v.loai}:${v.id}">
    ${v.de_xuat || v.yeu_cau ? "" : `<button class="viec-tick" data-goi="xongViec" data-a0="${v.loai}" data-a1="${v.id}" aria-label="${dich("Xong")}: ${an(v.chu)}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m6 12.5 4 4 8-9"/></svg></button>`}
    <details class="viec-noi"><summary><b>${an(v.chu)}</b>${phu ? `<small>${phu}</small>` : ""}${v.cau_goc ? `<q>${nghe}${an(v.cau_goc)}</q>` : ""}${CO_TIEN.test(v.chu ?? "") ? `<small class="mo">${dich("Số do Relic nghe, đối chiếu trước khi chuyển tiền.")}</small>` : ""}</summary>${chiTiet}</details>
    ${v.yeu_cau ? `<div class="viec-chot"><button class="nut nho" data-goi="traLoiAI" data-a0="${v.id}" data-a1="dong-y">${dich("Xác nhận")}</button><button class="nut phu nho" data-goi="traLoiAI" data-a0="${v.id}" data-a1="bo">${dich("Bỏ")}</button></div>` : ""}
    ${v.de_xuat ? `<div class="viec-chot"><button class="nut nho" data-goi="camKet" data-a0="${v.id}" data-a1="xac-nhan">${dich("Xác nhận")}</button><button class="nut phu nho" data-goi="camKet" data-a0="${v.id}" data-a1="bo">${dich("Bỏ")}</button></div>` : ""}
  </div>`;
}
const amGoc = {}; let dangPhat = null;
async function ngheGoc(nut, id, giay) {
  if (dangPhat) { dangPhat.pause(); dangPhat.nut.textContent = "▶"; if (dangPhat.nut === nut) return (dangPhat = null); }
  nut.textContent = "…";
  try {
    const r = await fetch(`/api/ban-ghi/${id}/am?goc=1&t=${giay}`, { headers: { "X-Khoa": ma } });
    if (!r.ok) throw new Error((await r.json().catch(() => ({}))).loi ?? "");
    const dau = Number(r.headers.get("X-Bat-Dau")) || 0, k = `${id}:${r.headers.get("X-Phan") ?? 0}`;
    amGoc[k] ??= URL.createObjectURL(await r.blob());
    const tu = giay - dau, a = new Audio(amGoc[k]); a.nut = nut; dangPhat = a;
    a.currentTime = Math.max(0, tu - 1); await a.play(); nut.textContent = "❚❚";
    const dung = () => { a.pause(); nut.textContent = "▶"; if (dangPhat === a) dangPhat = null; };
    a.ontimeupdate = () => a.currentTime > tu + 7 && dung(); a.onended = dung;
  } catch (e) { nut.textContent = "▶"; alert(e?.message || "Chưa phát được đoạn ghi âm này."); }
}
const ngayVNHomNay = () => new Date(Date.now() + 7 * 3600e3).toISOString().slice(0, 10);
function veCongViec(d) {
  veBatDau(d);
  const bayGio = new Date(Date.now() + 7 * 3600e3).toISOString().slice(0, 16).replace("T", " ");
  const ai = (h) => `${laBan(h.ai_hua) ? "Bạn" : h.ai_hua}${h.cho_ai ? ` → ${laBan(h.cho_ai) ? "bạn" : h.cho_ai}` : ""}`;
  const aiBo = new Set(d.aiBo ?? []);
  const viec = [...d.nhacDs.map((n) => ({ loai: "nhac", id: n.id, chu: n.viec, luc: n.luc, ai_sua: n.ai_sua, ai_bo: aiBo.has(`nhac:${n.id}`) })),
    ...d.hua.map((h) => ({ loai: "loi-hua", id: h.id, chu: h.noi_dung, luc: h.han, ai: ai(h), cau_goc: h.cau_goc, giay_goc: h.giay_goc, nguon: h.nguon, ai_sua: h.ai_sua, ai_bo: aiBo.has(`loi_hua:${h.id}`) }))].sort((a, b) => (a.luc ?? "9") < (b.luc ?? "9") ? -1 : 1);
  const deXuat = d.deXuat.map((h) => ({ loai: "loi-hua", id: h.id, chu: h.noi_dung, luc: h.han, ai: [h.ai_hua ? ai(h) : dich("Chưa rõ ai làm"), h.han ? "" : dich("Chưa có hạn"), h.nguon === "tin nhắn" ? dich("Từ tin nhắn") : /^AI: /.test(h.nguon ?? "") ? `${dich("Từ")} ${h.nguon.slice(4)}` : ""].filter(Boolean).join(" · "), cau_goc: h.cau_goc, giay_goc: h.giay_goc, nguon: h.nguon, de_xuat: true }));
  const MUON = { huy_nhac: "muốn huỷ nhắc", xong_viec: "muốn đánh dấu xong", ghi_nho: "muốn Relic nhớ" };
  deXuat.unshift(...(d.yeuCauAI ?? []).map((y) => ({ loai: "yeu-cau", id: y.id, chu: `${y.ten_ai} ${dich(MUON[y.loai])}: ${y.viec}`, luc: y.luc_nhac ?? null, yeu_cau: true })));
  const sau2Gio = new Date(Date.now() + 9 * 3600e3).toISOString().slice(0, 16).replace("T", " ");
  const ds = viec.map((v) => ({ ...v, tre: v.luc && v.luc < bayGio, sap: v.luc?.length > 10 && v.luc >= bayGio && v.luc <= sau2Gio })), homNay = ngayVNHomNay();
  const soMo = $("cv-so-viec"); soMo.textContent = soViecMo(d) || ""; soMo.classList.toggle("tre", ds.some((v) => v.tre));
  if (mucCV === "xong") return veDaXong(d);
  const chon = ds;
  const soHom = chon.filter((v) => !v.tre && v.luc?.slice(0, 10) === homNay).length, soSap = chon.filter((v) => !v.tre && v.luc && v.luc.slice(0, 10) > homNay).length;
  $("home-dem").textContent = laEN ? `${soHom} today · ${soSap} coming up` : `${soHom} việc hôm nay · ${soSap} việc sắp tới`;
  const nhom = [["Chờ xác nhận", deXuat], ["Quá hạn", chon.filter((v) => v.tre)], ["Hôm nay", chon.filter((v) => !v.tre && v.luc?.slice(0, 10) === homNay)],
    ["Sắp tới", chon.filter((v) => !v.tre && v.luc && v.luc.slice(0, 10) > homNay)], ["Chưa có hạn", chon.filter((v) => !v.luc)]].filter(([, x]) => x.length);
  $("cv-ds").innerHTML = nhom.map(([ten, x]) => `<div class="nhom-viec${ten === "Quá hạn" ? " qua-han" : ""}"><h3>${dich(ten)}<span>${x.length}</span></h3>${x.map(dongViec).join("")}</div>`).join("")
    || `<div class="cv-trong"><b>${dich("Chưa có việc nào")}</b><p class="mo">${dich("Nói với Relic “thứ 6 gửi báo giá cho xưởng”, hoặc ghi một cuộc họp, Relic tự tìm việc cho bạn.")}</p></div>`;
}
const DAU_TICH = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m6 12.5 4 4 8-9"/></svg>';
function veDaXong(d) {
  const ds = d.da_xong ?? [];
  $("cv-ds").innerHTML = ds.length
    ? `<div class="nhom-viec">${ds.map((h) => { const huy = h.trang_thai === "huy"; return `<div class="viec da-xong" data-k="xong:${h.id}"><button class="viec-tick" data-goi="moLaiViec" data-a0="${h.id}" aria-label="${dich("Mở lại")}: ${an(h.noi_dung)}">${huy ? "–" : DAU_TICH}</button><div class="viec-noi"><b>${an(h.noi_dung)}</b><small>${huy ? dich("Đã huỷ") : dich("Xong")} ${ngayNgan(h.xong_luc)}</small></div></div>`; }).join("")}</div><p class="mo" style="font-size:13px">${dich("Bấm vào ô để mở lại.")}</p>`
    : `<div class="cv-trong"><b>${dich("Chưa có gì ở Đã xong")}</b><p class="mo">${dich("Việc xong và việc huỷ sẽ nằm ở đây.")}</p></div>`;
}
async function moLaiViec(id) { try { await guiJSON("/api/loi-hua/mo-lai", { id }); await taiTongQuan(); } catch (e) { alert(e.message); } }
let mucCV = "viec";
function chonMucCV(m) {
  const tabMo = document.querySelector('.cv-muc [data-cv="viec"]'); if (tabMo?.firstChild) tabMo.firstChild.textContent = laEN ? "Open" : "Đang mở";
  mucCV = m === "nhom" ? "nhom" : m === "xong" ? "xong" : "viec";
  $("tab-home").dataset.cv = mucCV === "xong" ? "viec" : mucCV;
  document.querySelectorAll(".cv-muc button").forEach((b) => b.setAttribute("aria-selected", b.dataset.cv === mucCV));
  $("cv-them-chu").textContent = dich(mucCV === "nhom" ? "Tạo nhóm" : "Thêm việc");
  if (mucCV === "nhom") { if ($("tab-home").classList.contains("hien")) veNhom(); } else if (duLieu) veCongViec(duLieu);
}
function themTheoMuc() { mucCV === "nhom" ? $("ten-nhom").focus() : moForm("loi-hua"); }
document.querySelectorAll(".cv-muc button").forEach((b) => b.onclick = () => { chonMucCV(b.dataset.cv); if (!matchMedia("(prefers-reduced-motion: reduce)").matches) $(mucCV === "nhom" ? "cai-nhom" : "cv-ds").animate([{ opacity: 0, transform: "translateY(4px)" }, { opacity: 1, transform: "none" }], { duration: 200, easing: "ease-out" }); });
chonMucCV(mucCV);
const laBan = (t) => !t || /^(bạn|ban|mình|tôi|em|người dùng)$/i.test(String(t).trim());
async function xoaTuDien(sai) { try { await guiJSON("/api/tu-dien/xoa", { sai }); taiTongQuan(); } catch (e) { alert(e.message); } }
async function camKet(id, viec) {
  try {
    await guiJSON(`/api/cam-ket/${id}/${viec}`, {}); taiTongQuan(); if (banGhiDangMo) veCamKetBanGhi();
    baoHoanTac(dich(viec === "bo" ? "Đã bỏ việc đề xuất" : "Đã thêm vào việc đang mở"), [], async () => { await guiJSON(`/api/cam-ket/${id}/hoan-tac`, {}).catch(() => {}); if (banGhiDangMo) veCamKetBanGhi(); }, "Hoàn tác được trong 10 phút");
  } catch (e) { alert(e.message); }
}
async function traLoiAI(id, viec) {
  try {
    await guiJSON(`/api/yeu-cau-ai/${id}/${viec}`, {}); taiTongQuan();
    baoHoanTac(dich(viec === "bo" ? "Đã bỏ yêu cầu" : "Đã làm theo yêu cầu"), [], async () => { await guiJSON(`/api/yeu-cau-ai/${id}/hoan-tac`, {}).catch(() => {}); }, "Hoàn tác được trong 10 phút");
  } catch (e) { alert(e.message); }
}
async function hoanTacAI(bang, id) {
  try { await guiJSON(`/api/hoan-tac-ai/${bang}/${id}`, {}); taiTongQuan(); if (banGhiDangMo) moBanGhi(banGhiDangMo); } catch (e) { alert(e.message); }
}
const choXong = new Map(), dangXong = new Map();
const guiXongConDo = () => { for (const than of dangXong.values()) fetch("/api/xong", { method: "POST", keepalive: true, headers: { "Content-Type": "application/json", "X-Khoa": ma, "X-Ma-Gui": maGui() }, body: JSON.stringify(than) }).catch(() => {}); };
addEventListener("pagehide", guiXongConDo);
document.addEventListener("visibilitychange", () => document.visibilityState === "hidden" && guiXongConDo());
function xongViec(loai, id) {
  const k = `${loai}:${id}`; if (choXong.has(k)) return;
  const moi = (f) => document.querySelectorAll(`.viec[data-k="${k}"]`).forEach(f), than = { loai: loai === "nhac" ? "nhac" : "viec", id };
  const gui = guiJSON("/api/xong", than, { keepalive: true });
  dangXong.set(k, than);
  gui.then(() => dangXong.delete(k), () => dangXong.delete(k));
  const thu = () => {
    if (!choXong.has(k)) return;
    clearTimeout(choXong.get(k).hen); choXong.delete(k);
    moi((d) => { d.style.maxHeight = d.scrollHeight + "px"; void d.offsetHeight; d.classList.add("thu"); });
    taiTongQuan();
  };
  choXong.set(k, { hen: setTimeout(thu, 4000) });
  moi((d) => d.classList.add("da-xong"));
  gui.catch((e) => { clearTimeout(choXong.get(k)?.hen); choXong.delete(k); moi((d) => { d.classList.remove("da-xong", "thu"); d.style.maxHeight = ""; }); baoTam(dich(e.message)); taiTongQuan(); });
  document.querySelector(".tb-hoan-tac")?.remove();
  const p = document.createElement("div");
  p.className = "tb-ban-ghi tb-hoan-tac"; p.setAttribute("role", "status");
  p.innerHTML = `<div><b>${dich("Đã xong")}</b></div><button class="nut nho">${dich("Hoàn tác")}</button>`;
  const tat = () => { p.classList.add("di"); setTimeout(() => p.remove(), 350); };
  p.querySelector(".nut").onclick = async () => {
    clearTimeout(choXong.get(k)?.hen); choXong.delete(k); moi((d) => { d.classList.remove("da-xong", "thu"); d.style.maxHeight = ""; }); tat();
    try { await gui; await guiJSON("/api/mo-lai", than, { keepalive: true }); } catch (e) { alert(e.message); }
    taiTongQuan();
  };
  document.body.append(p);
  setTimeout(tat, 4000);
}
async function hoanViec(loai, id, phut, goc) { try { await guiJSON("/api/cong-viec/hoan", { loai: loai === "nhac" ? "nhac" : "loi-hua", id, phut, ...(goc ? { luc_goc: goc } : {}) }, { keepalive: true }); taiTongQuan(); } catch (e) { alert(e.message); } }
function suaViec(loai, id) {
  const m = loai === "nhac" ? duLieu.nhacDs.find((x) => x.id === id) : [...duLieu.hua, ...duLieu.deXuat].find((x) => x.id === id);
  if (m) moForm(loai, { ...m, han: m.han?.replace(" ", "T"), luc: m.luc?.replace(" ", "T") });
}
function veHome(d) {
  const n = new Date(Date.now() + 7 * 3600e3), thu = ["Chủ nhật", "Thứ Hai", "Thứ Ba", "Thứ Tư", "Thứ Năm", "Thứ Sáu", "Thứ Bảy"][n.getUTCDay()];
  $("home-ngay").textContent = laEN ? n.toLocaleDateString("en-GB", { weekday: "long", day: "numeric", month: "short", timeZone: "UTC" }).replace(/^(\w+) /, "$1, ") : `${thu}, ${n.getUTCDate()} tháng ${n.getUTCMonth() + 1}`;
  veCongViec(d);
}
async function veTelegram() {
  if (DEMO) return;
  try {
    const d = await api("/api/telegram");
    $("tg-tt").textContent = d.da_ket_noi ? "Đã kết nối: Relic gửi nhắc việc và biên bản vào Telegram, bạn nhắn lệnh cho bot được." : "Nhận nhắc việc, biên bản, và nhắn lệnh cho Relic qua Telegram.";
    $("tg-buoc").hidden = d.da_ket_noi; $("tg-huy").hidden = !d.da_ket_noi;
    if (d.da_ket_noi) tgCho = false;
  } catch {}
}
let tgCho = false;
async function ketNoiTelegram() {
  if (DEMO) return alert("Bản xem thử chưa kết nối Telegram được. Đăng ký để dùng thật nha.");
  const w = window.open("", "_blank");
  try {
    const d = await guiJSON("/api/telegram/ket-noi", {});
    if (w) w.location.href = d.link;
    $("tg-link").href = d.link; $("tg-link").hidden = false;
    $("tg-xong").textContent = laEN ? `Relic notices automatically once you're connected. The link works for ${d.han_phut} minutes.` : `Relic tự nhận ra khi bạn đã kết nối. Link dùng được trong ${d.han_phut} phút.`;
    tgCho = true;
  } catch (e) { w?.close(); alert(e.message); }
}
async function huyTelegram() {
  if (!await hoi("Ngắt Telegram? Relic sẽ không gửi nhắc vào Telegram nữa.", "Ngắt")) return;
  try { await guiJSON("/api/telegram/huy", {}); veTelegram(); } catch (e) { alert(e.message); }
}
window.addEventListener("focus", () => { if (tgCho) veTelegram(); });
async function chonMau(k) { try { await guiJSON("/api/cai-dat", { mau_tom_tat: k }); taiTongQuan(); } catch (e) { alert(e.message); } }

const thoiLuong = (g) => !g ? "" : g < 60 ? `${g}s` : g < 3600 ? `${Math.round(g / 60)}m` : `${Math.floor(g / 3600)}h${String(Math.round((g % 3600) / 60)).padStart(2, "0")}`;
const ngayNgan = (luc) => { const [n, g] = luc.split(" "); const [, t, d] = n.split("-"); return `${d}/${t} · ${g.slice(0, 5)}`; };
const THANG_EN = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
const khoiNgay = (ngay) => { const [d, t] = String(ngay ?? "").split(" · ")[0].split("/"); return d && t ? `<span class="khoi-ngay" aria-hidden="true"><span>${Number(d)}</span>${laEN ? THANG_EN[Number(t) - 1] : "Th" + Number(t)}</span>` : ""; };
const dangXuLy = () => { try { return JSON.parse(nho.lay("relic_dang_xu_ly") || "[]").filter((x) => Date.now() - x.luc < 30 * 60e3); } catch { return []; } };
async function xuLyLaiBanGhi(nut) {
  nut.disabled = true;
  try {
    const d = await guiJSON("/api/ghi-am/xu-ly-lai", {});
    duLieu.ghi_am_ket_qua = null;
    nho.dat("relic_dang_xu_ly", JSON.stringify([...dangXuLy(), { luc: d.luc_gui ?? Date.now(), giay: 0 }]));
    veFiles(); taiTongQuan();
  } catch (e) { nut.disabled = false; alert(e.message); }
}
function chonLoc(v) { $("loc-loai").value = String(v); veFiles(); }
const chonBG = { bat: false, ds: new Set(), hien: [] };
function batChonBG() { chonBG.bat = !chonBG.bat; chonBG.ds.clear(); veFiles(); }
function tichBG(id) { id = Number(id); chonBG.ds.has(id) ? chonBG.ds.delete(id) : chonBG.ds.add(id); veFiles(); }
function chonHetBG() { const het = chonBG.hien.every((id) => chonBG.ds.has(id)); chonBG.hien.forEach((id) => het ? chonBG.ds.delete(id) : chonBG.ds.add(id)); veFiles(); }
function veThanhChon() {
  const t = $("thanh-chon"), n = chonBG.ds.size;
  $("nut-chon").textContent = dich(chonBG.bat ? "Xong" : "Chọn");
  t.hidden = !chonBG.bat;
  t.innerHTML = `<span>${n ? (laEN ? `${n} selected` : `Đã chọn ${n}`) : dich("Chạm bản ghi để chọn")}</span><button class="lk" data-goi="chonHetBG">${chonBG.hien.length && chonBG.hien.every((id) => chonBG.ds.has(id)) ? dich("Bỏ chọn hết") : dich("Chọn tất cả")}</button>${$("loc-loai").value === "rac" ? `<button class="nut phu nho" data-goi="khoiPhucNhieu"${n ? "" : " disabled"}>${dich("Khôi phục")}</button><button class="nut nguy nho" data-goi="xoaNhieuBG"${n ? "" : " disabled"}>${dich("Xoá hẳn")}</button>` : `<button class="nut nguy nho" data-goi="xoaNhieuBG"${n ? "" : " disabled"}>${dich("Bỏ vào thùng rác")}</button>`}`;
}
async function khoiPhucNhieu() {
  const ids = [...chonBG.ds]; if (!ids.length) return;
  let loi = 0;
  for (const id of ids) await guiJSON(`/api/ban-ghi/${id}/khoi-phuc`, {}).catch(() => loi++);
  chonBG.bat = false; chonBG.ds.clear();
  if (loi) alert(laEN ? `${loi} recordings couldn't be restored. Please try again.` : `Còn ${loi} bản ghi chưa khôi phục được, thử lại sau nha.`);
  await taiTongQuan();
}
async function xoaNhieuBG() {
  const ids = [...chonBG.ds];
  if ($("loc-loai").value === "rac") {
    if (!ids.length || !await hoi(laEN ? `Permanently delete ${ids.length} recordings and their audio? This can't be undone.` : `Xoá hẳn ${ids.length} bản ghi và file âm thanh? Không khôi phục được.`, dich("Xoá hẳn"))) return;
    let loi = 0;
    for (const id of ids) await api("/api/ban-ghi/" + id, { method: "DELETE" }).catch(() => loi++);
    chonBG.bat = false; chonBG.ds.clear();
    if (loi) alert(laEN ? `${loi} recordings couldn't be deleted. Please try again.` : `Còn ${loi} bản ghi chưa xoá được, thử lại sau nha.`);
    return taiTongQuan();
  }
  if (!ids.length || !await hoi(laEN ? `Move ${ids.length} recordings to Trash? You can restore them from Trash for 30 days.` : `Bỏ ${ids.length} bản ghi vào thùng rác? Bạn khôi phục được trong mục Thùng rác trong 30 ngày.`, dich("Bỏ vào thùng rác"))) return;
  let loi = 0;
  for (const id of ids) await api("/api/ban-ghi/" + id, { method: "DELETE" }).catch(() => loi++);
  chonBG.bat = false; chonBG.ds.clear();
  if (loi) alert(`Còn ${loi} bản ghi chưa xoá được, thử lại sau nha.`);
  await taiTongQuan();
  if (ids.length > loi) { baoHoanTac(laEN ? `Moved ${ids.length - loi} recordings to Trash` : `Đã bỏ ${ids.length - loi} bản ghi vào thùng rác`, ids); }
}
const BUOC_XU_LY = { chep_loi: ["Đang chép lời…", 45], tom_tat: ["Đang viết biên bản…", 80], thu_lai: ["AI đang bận, Relic đang thử lại…", 45] };
function banGhiDangCho() {
  if (!duLieu) return [];
  const kq = duLieu.ghi_am_ket_qua, bu = duLieu.ghi_am_buoc, tatCa = dangXuLy();
  const cho = tatCa.filter((x) => !duLieu.banGhi.some((b) => new Date(b.luc.replace(" ", "T") + "+07:00").getTime() >= x.luc - 60e3) && !(kq && kq.luc >= x.luc));
  nho.dat("relic_dang_xu_ly", JSON.stringify(cho));
  if (!cho.length && bu && Date.now() - bu.luc < 15 * 60e3 && !(kq && kq.luc >= bu.luc)) return [{ luc: bu.luc, giay: 0, noiKhac: true }];
  return cho;
}
function veTrangThaiXuLy() {
  if (!duLieu || DEMO) return;
  const kq = duLieu.ghi_am_ket_qua, bu = duLieu.ghi_am_buoc, cho = banGhiDangCho();
  let o = document.querySelector(".tb-xu-ly");
  const tao = () => { o = document.createElement("div"); o.className = "tb-ban-ghi tb-xu-ly"; o.setAttribute("role", "status"); document.body.append(o); };
  if (cho.length) {
    const b = bu && bu.luc >= cho[0].luc - 5e3 ? bu : null, [chu, pt] = (b && BUOC_XU_LY[b.buoc]) || ["Đã nhận, chờ xử lý…", 15];
    if (!o) tao();
    o.dataset.kieu = "dang";
    o.innerHTML = `<div><b>${cho.length > 1 ? (laEN ? `Processing ${cho.length} recordings` : `Đang xử lý ${cho.length} bản ghi`) : dich("Đang xử lý bản ghi")}</b><small>${dich(chu)} ${dich("Thường mất 1–3 phút, bạn cứ làm việc khác.")}</small><div class="tien-do"><i style="width:${pt}%"></i></div></div>`;
    if (!veTrangThaiXuLy.doi) veTrangThaiXuLy.doi = setTimeout(() => { veTrangThaiXuLy.doi = null; taiTongQuan(); }, 6000);
    return;
  }
  if (o?.dataset.kieu === "dang") { o.remove(); o = null; }
  if (kq?.chu && !kq.chu.startsWith("📝") && Date.now() - kq.luc < 24 * 3600e3 && nho.lay("relic_kq_da_bao") !== String(kq.luc)) {
    if (!o) tao();
    o.dataset.kieu = "loi";
    const rac = /Thùng rác/.test(kq.chu);
    o.innerHTML = `<div><b>${dich(rac ? "Bản ghi không nghe ra lời" : "Bản ghi chưa xử lý được")}</b><small class="tb-dai">${dich(rac ? "Relic chỉ nghe thấy im lặng hoặc tiếng ồn nên đã cất vào Thùng rác. File vẫn còn 30 ngày, bạn mở ra nghe lại được." : "File âm thanh vẫn được giữ nguyên. Mở Bản ghi để xử lý lại.")}</small></div><button class="nut nho">${dich(rac ? "Mở Thùng rác" : "Xem bản ghi")}</button><button class="tb-dong" aria-label="${dich("Đóng")}">×</button>`;
    const dong = () => { nho.dat("relic_kq_da_bao", String(kq.luc)); o.remove(); };
    o.querySelector(".nut").onclick = () => { dong(); rac ? locBen("rac") : moTab("ghi"); };
    o.querySelector(".tb-dong").onclick = dong;
  }
}
function veFiles() {
  veMenuLoc();
  if (!duLieu) return;
  const loai = $("loc-loai").value, q = $("tim-file").value.trim().toLowerCase();
  if (veFiles.loai !== undefined && veFiles.loai !== (loai === "rac")) { chonBG.ds.clear(); chonBG.bat = false; }
  veFiles.loai = loai === "rac";
  const kq = duLieu.ghi_am_ket_qua, cho = banGhiDangCho();
  const hang = (b, xong) => `<div class="file${chonBG.bat && xong ? " dang-chon" : ""}" ${xong ? `data-goi="${chonBG.bat ? "tichBG" : "moBanGhi"}" data-a0="${b.id}"` : ""}>${chonBG.bat && xong ? `<span class="o-tich${chonBG.ds.has(b.id) ? " da" : ""}" role="checkbox" aria-checked="${chonBG.ds.has(b.id)}"></span>` : ""}${khoiNgay(b.ngay)}<div class="noi"><b>${an(b.tieu_de)}</b><div class="meta"><span>${String(b.ngay).split(" · ")[1] ?? b.ngay}</span>${b.tl ? `<i class="vach"></i><span>${b.tl}</span>` : ""}${xong ? "" : `<span class="tt dang"><i></i>Đang xử lý</span>`}</div></div>${xong && !chonBG.bat ? `<button class="ba-cham" aria-label="Tuỳ chọn" data-goi="moBanGhi" data-dung="1" data-a0="${b.id}">···</button>` : ""}</div>`;
  $("tm-dang-xem").hidden = !loai.startsWith("tm:");
  if (loai.startsWith("tm:")) $("tm-dang-xem-ten").textContent = loai.slice(3);
  if (loai === "rac") {
    const nhacRac = racCua(duLieu).filter((x) => x.loai === "nhac");
    chonBG.hien = duLieu.thungRac.map((b) => b.id); veThanhChon();
    $("ds-ghi").innerHTML = chonBG.bat ? duLieu.thungRac.map((b) => `<div class="file dang-chon" data-goi="tichBG" data-a0="${b.id}"><span class="o-tich${chonBG.ds.has(b.id) ? " da" : ""}" role="checkbox" aria-checked="${chonBG.ds.has(b.id)}"></span><div class="noi"><b>${an(b.tieu_de)}</b><div class="meta"><span>${laEN ? "Deleted" : "Xoá lúc"} ${ngayNgan(b.xoa_luc)}</span></div></div></div>`).join("") : duLieu.thungRac.map((b) => `<div class="file"><div class="noi"><b>${an(b.tieu_de)}</b><div class="meta"><span>${laEN ? "Deleted" : "Xoá lúc"} ${ngayNgan(b.xoa_luc)}</span></div></div><button class="nut phu nho" data-goi="khoiPhuc" data-a0="${b.id}">Khôi phục</button><button class="nut nguy nho" data-goi="xoaHan" data-a0="${b.id}">Xoá hẳn</button></div>`).join("")
      || (nhacRac.length ? "" : trong("", "Thùng rác trống", "Mục bạn xoá nằm ở đây 30 ngày rồi xoá hẳn, khôi phục được trong thời gian đó."));
    if (!chonBG.bat && nhacRac.length) $("ds-ghi").insertAdjacentHTML("beforeend", nhacRac.map((n) => `<div class="file"><div class="noi"><b>${dich("Nhắc")}: ${an(n.viec)}</b><div class="meta"><span>${lucMay(n.luc)}${n.lap ? ` · ${dich("lặp lại")}` : ""}</span><span>${laEN ? "Deleted" : "Xoá lúc"} ${ngayNgan(n.xoa_luc)}</span></div></div><button class="nut phu nho" data-goi="khoiPhucNhac" data-a0="${n.id}">${dich("Khôi phục")}</button><button class="nut nguy nho" data-goi="xoaHanNhac" data-a0="${n.id}">${dich("Xoá hẳn")}</button></div>`).join(""));
    return;
  }
  const hop = (b) => !loai || (loai.startsWith("tm:") ? b.thu_muc === loai.slice(3) : loai.startsWith("ng:") ? b.nguon === loai.slice(3) : b.loai === loai);
  const ds = duLieu.banGhi.filter((b) => hop(b) && (!q || b.tieu_de.toLowerCase().includes(q)));
  clearTimeout(veFiles.tim);
  if (q && !loai && (duLieu.thongKe?.so ?? 0) > duLieu.banGhi.length) veFiles.tim = setTimeout(async () => {
    const d = await api(`/api/ban-ghi/tim?q=${encodeURIComponent(q)}`).catch(() => null);
    if ($("tim-file").value.trim().toLowerCase() !== q || !d?.ds?.length) return;
    const da = new Set(ds.map((b) => b.id)), them = d.ds.filter((b) => !da.has(b.id));
    if (!da.size && them.length) $("ds-ghi").innerHTML = "";
    $("ds-ghi").insertAdjacentHTML("beforeend", them.map((b) => hang({ ...b, ngay: ngayNgan(b.luc), tl: thoiLuong(b.thoi_luong) }, true)).join(""));
  }, 350);
  const bu = duLieu.ghi_am_buoc, buoc = (x) => (bu && bu.luc >= x.luc - 5e3 ? bu : null);
  const BUOC = BUOC_XU_LY;
  const tienDo = (x) => { const b = buoc(x), [chu, pt] = (b && BUOC[b.buoc]) || ["Đã nhận, chờ xử lý…", 15]; return `<div class="tien-do"><i style="width:${pt}%"></i></div><small class="mo">${chu}</small>`; };
  const xuLyLai = !loai && !q && kq?.loi && kq.xu_ly_lai ? `<div class="file"><div class="noi"><b>${dich("Bản ghi chưa xử lý được")}</b><div class="meta"><span>${dich("File âm thanh vẫn được giữ nguyên.")}</span></div></div><button class="nut nho" data-goi="xuLyLaiBanGhi" data-a0="$this">${dich("Xử lý lại")}</button></div>` : "";
  $("ds-ghi").innerHTML = xuLyLai + (loai || q ? "" : cho.map((x) => hang({ tieu_de: "Bản ghi mới", ngay: ngayNgan(new Date(x.luc + 7 * 3600e3).toISOString().slice(0, 16).replace("T", " ")), tl: thoiLuong(x.giay) }, false).replace("</div></div>", `</div>${tienDo(x)}</div>`)).join(""))
    + ds.map((b) => hang({ ...b, ngay: ngayNgan(b.luc), tl: thoiLuong(b.thoi_luong) }, true)).join("")
    || (loai || q ? trong("", "Không thấy bản ghi nào", "Thử bỏ bộ lọc hoặc tìm bằng từ khác.") : trong("", "Chưa có bản ghi nào", laEN ? "Press the button on your Relic card to record. Recordings arrive here once the card is connected." : "Bấm nút trên thẻ Relic để ghi. Bản ghi sẽ về đây khi thẻ được nối."));
  chonBG.hien = ds.map((b) => b.id); veThanhChon();
  $("nut-chon").hidden = !ds.length && !chonBG.bat;
  if (!loai && !q && !DEMO && (duLieu.thongKe?.so ?? 0) > duLieu.banGhi.length) $("ds-ghi").insertAdjacentHTML("beforeend", `<button class="nut phu xem-them" data-goi="xemThemBanGhi">${dich("Xem thêm")} (${duLieu.thongKe.so - duLieu.banGhi.length})</button>`);
}
async function xemThemBanGhi(nut) {
  nut = nut ?? document.querySelector(".xem-them"); if (nut) nut.disabled = true;
  try {
    const truoc = Math.min(...duLieu.banGhi.map((b) => b.id));
    const d = await api(`/api/ban-ghi?truoc=${truoc}&so=50`);
    const co = new Set(duLieu.banGhi.map((b) => b.id));
    duLieu.banGhi.push(...d.ds.filter((b) => !co.has(b.id)));
    if (!d.con_nua && duLieu.thongKe) duLieu.thongKe.so = duLieu.banGhi.length;
    veFiles();
  } catch (e) { alert(e.message); if (nut) nut.disabled = false; }
}

let urlAm = null, banGhiDangMo = null, lanMoBanGhi = 0, chepGoc = "";
function hoiVeViec(chu) { hoiMoi(); const o = $("o-go"); o.value = `${laEN ? "About the task" : "Về việc"} "${chu}": `; o.focus(); }
function thongKeNoi(b) {
  const nguoi = new Map(); let truoc = null, chuoi = 0;
  for (const l of chepCoTen(b).split("\n")) {
    const m = /^\[([^\]]+)\]\s?(.*)$/.exec(l.trim()); if (!m) continue;
    const tu = m[2].split(/\s+/).filter(Boolean).length, x = nguoi.get(m[1]) ?? { ten: m[1], tu: 0, luot: 0, hoi: 0, dai: 0 };
    chuoi = m[1] === truoc ? chuoi + tu : tu; if (m[1] !== truoc) x.luot++;
    x.tu += tu; x.hoi += (m[2].match(/\?/g) ?? []).length; x.dai = Math.max(x.dai, chuoi); truoc = m[1]; nguoi.set(m[1], x);
  }
  return [...nguoi.values()].sort((a, c) => c.tu - a.tu);
}
function veThongKe(b) {
  const ds = thongKeNoi(b), tong = ds.reduce((a, x) => a + x.tu, 0), nhan = [];
  let so = "";
  if (ds.length >= 2 && tong) {
    so = `<div class="tk-noi">${ds.slice(0, 6).map((x) => { const p = Math.round((x.tu / tong) * 100); return `<div class="tk-dong"><span>${an(x.ten)}</span><i><b style="width:${p}%"></b></i><em>${p}%</em><small>${x.luot} ${dich("lượt nói")}${x.hoi ? ` · ${x.hoi} ${dich("câu hỏi")}` : ""}</small></div>`; }).join("")}</div>`;
    const dau = ds[0], p = Math.round((dau.tu / tong) * 100), it = ds.filter((x) => x.tu / tong < 0.08), hoi = ds.reduce((a, x) => a + x.hoi, 0);
    if (p >= 65) nhan.push(laEN ? `${dau.ten} said ${p}% of the words.` : `${dau.ten} nói ${p}% số lời.`);
    if (it.length) nhan.push(laEN ? `${it.map((x) => x.ten).join(", ")} barely spoke.` : `${it.map((x) => x.ten).join(", ")} gần như không nói.`);
    if (hoi) { const nhieu = [...ds].sort((a, c) => c.hoi - a.hoi)[0]; nhan.push(laEN ? `${hoi} questions, most from ${nhieu.ten}.` : `${hoi} câu hỏi, nhiều nhất là ${nhieu.ten}.`); }
  } else if (tong) {
    const phut = (b.thoi_luong || 0) / 60;
    so = `<p class="mo" style="margin:0">${tong.toLocaleString(laEN ? "en-US" : "vi-VN")} ${dich("chữ")}${phut >= 1 ? ` · ${Math.round(tong / phut)} ${dich("chữ mỗi phút")}` : ""}</p>`;
  }
  return `<div class="the"><h3>${dich("Phân tích")}</h3>${so}${nhan.length ? `<ul class="tk-nhan">${nhan.map((x) => `<li>${an(x)}</li>`).join("")}</ul>` : ""}${so ? `<p class="mo tk-ghi">${dich("Tính theo số chữ trong lời chép.")}</p>` : ""}
    <div class="hang-nut tk-nut"><button class="nut nho" data-goi="phanTichSau" data-a0="${b.id}">${dich("Phân tích sâu")}</button><span id="ds-ky-nang" class="hang-nut" style="margin:0"></span><button class="nut phu nho" data-goi="moKhungKyNang">${dich("+ Tạo kỹ năng")}</button></div>
    <div id="khung-ky-nang" hidden></div></div>`;
}
let dsKyNangCache = [];
async function napKyNang(id) {
  const d = await api("/api/ky-nang").catch(() => null); dsKyNangCache = d?.ds ?? [];
  const o = $("ds-ky-nang"); if (!o) return;
  o.innerHTML = dsKyNangCache.map((k) => `<button class="nut phu nho" data-goi="chayKyNang" data-a0="${id}" data-a1="${an(k.id)}">${an(k.ten)}</button>`).join("");
  veKhungKyNang();
}
const MAU_KY_NANG = [
  ["Biên bản bán hàng", "Liệt kê: khách cần gì, khách băn khoăn gì, giá và số lượng đã nói, bước tiếp theo, ai làm gì trước khi nào."],
  ["Chấm buổi phỏng vấn", "Chấm ứng viên theo 5 tiêu chí: chuyên môn, giao tiếp, thái độ, kinh nghiệm phù hợp, mong muốn về lương. Mỗi tiêu chí cho điểm 1 đến 5 kèm câu gốc."],
  ["Email cảm ơn khách", "Soạn email cảm ơn khách sau buổi gặp: nhắc lại điểm đã thống nhất và bước tiếp theo, giọng lịch sự, ngắn gọn."],
];
const MAU_KY_NANG_EN = [
  ["Sales notes", "List: what the client needs, their concerns, prices and quantities mentioned, next steps, who does what by when."],
  ["Interview scorecard", "Score the candidate on 5 criteria: expertise, communication, attitude, relevant experience, salary expectations. Give each a score from 1 to 5 with the original quote."],
  ["Thank-you email", "Write a thank-you email to the client after the meeting: recap what was agreed and the next steps, polite and short."],
];
function veKhungKyNang() {
  const k = $("khung-ky-nang"); if (!k) return;
  const mau = laEN ? MAU_KY_NANG_EN : MAU_KY_NANG;
  k.innerHTML = `<p class="mo" style="margin:10px 0 8px">${dich("Kỹ năng là cách phân tích riêng của bạn, dùng lại cho mọi bản ghi.")}</p>
    <div class="hang-nut" style="margin:0 0 8px">${mau.map(([t], i) => `<button class="nut phu nho" type="button" data-goi="dungMauKyNang" data-a0="${i}">${an(t)}</button>`).join("")}</div>
    <input id="kn-ten" maxlength="40" placeholder="${dich("Tên kỹ năng, vd: Biên bản bán hàng")}" style="width:100%;margin-bottom:8px">
    <textarea id="kn-loi-dan" rows="4" maxlength="1500" placeholder="${dich("Relic cần làm gì với bản ghi?")}" style="width:100%"></textarea>
    <div class="hang-nut" style="margin-top:8px"><button class="nut nho" type="button" data-goi="luuKyNang">${dich("Lưu kỹ năng")}</button></div>
    ${dsKyNangCache.length ? `<ul class="kn-ds">${dsKyNangCache.map((x) => `<li><span>${an(x.ten)}</span><button class="lk nguy" type="button" data-goi="xoaKyNang" data-a0="${an(x.id)}">${dich("Xoá")}</button></li>`).join("")}</ul>` : ""}`;
}
function moKhungKyNang() { if (DEMO) return alert(dich("Đây là bản xem thử. Đăng ký để dùng tính năng này.")); const k = $("khung-ky-nang"); k.hidden = !k.hidden; if (!k.hidden) $("kn-ten")?.focus(); }
function dungMauKyNang(i) { const [t, l] = (laEN ? MAU_KY_NANG_EN : MAU_KY_NANG)[Number(i)]; $("kn-ten").value = t; $("kn-loi-dan").value = l; }
async function luuKyNang() {
  try { await guiJSON("/api/ky-nang", { ten: $("kn-ten").value, loi_dan: $("kn-loi-dan").value }); $("khung-ky-nang").hidden = true; napKyNang(banGhiHien?.id); }
  catch (e) { alert(e.message); }
}
async function xoaKyNang(kid) { if (!confirm(dich("Xoá kỹ năng này?"))) return; try { await api("/api/ky-nang/" + kid, { method: "DELETE" }); napKyNang(banGhiHien?.id); } catch (e) { alert(e.message); } }
async function chayTrenBanGhi(id, tieuDe, than) {
  if (DEMO) return alert(dich("Đây là bản xem thử. Đăng ký để dùng tính năng này."));
  const tieu = $("tab-chi-tiet").querySelector("h2")?.firstChild?.textContent?.trim() || "#" + id;
  hoiMoi(); bong(`${tieuDe} "${tieu}" [#${id}]`, "toi");
  const nghi = dangNghi();
  try { const d = await guiJSON(`/api/ban-ghi/${id}/hoi`, { ...than, en: laEN }); nghi.xong(); bong(d.tra_loi, "bot"); if (d.nhe) nutViecNgoai({ nhe: true }); if (d.bao_nhe) bong(d.bao_nhe, "bot"); }
  catch (e) { nghi.xong(); bong(String(e.message || "Lỗi mạng"), "bot"); }
}
function phanTichSau(id) { return chayTrenBanGhi(id, dich("Phân tích sâu"), { phan_tich: true }); }
function chayKyNang(id, kid) { return chayTrenBanGhi(id, dsKyNangCache.find((k) => k.id === kid)?.ten ?? dich("Kỹ năng"), { ky_nang: kid }); }
async function kiemTraBienBan(id) {
  const tieu = $("tab-chi-tiet").querySelector("h2")?.firstChild?.textContent?.trim() || "#" + id;
  hoiMoi(); bong(`${dich("Kiểm tra biên bản")} "${tieu}" [#${id}]`, "toi");
  const nghi = dangNghi();
  try { const d = await guiJSON(`/api/ban-ghi/${id}/hoi`, { kiem_tra: true, en: laEN }); nghi.xong(); bong(d.tra_loi, "bot"); }
  catch (e) { nghi.xong(); bong(String(e.message || "Lỗi mạng"), "bot"); }
}
function hoiGoiY(id, cau) { const f = document.querySelector("#tab-chi-tiet .hoi-bg"); if (!f) return; f.cau.value = cau; hoiTrongBanGhi(id, f); }
async function hoiTrongBanGhi(id, form) {
  const cau = form.cau.value.trim(); if (!cau) return;
  const tieu = $("tab-chi-tiet").querySelector("h2")?.firstChild?.textContent?.trim() || "#" + id;
  form.cau.value = "";
  hoiMoi(); bong(`${laEN ? "About" : "Về bản ghi"} "${tieu}" [#${id}]: ${cau}`, "toi");
  const nghi = dangNghi();
  try { const d = await guiJSON(`/api/ban-ghi/${id}/hoi`, { cau }); nghi.xong(); bong(d.tra_loi, "bot"); if (d.nhe) nutViecNgoai({ nhe: true }); if (d.bao_nhe) bong(d.bao_nhe, "bot"); }
  catch (e) { nghi.xong(); bong(String(e.message || "Lỗi mạng"), "bot"); }
}
const DEM_GOI = { phanTichSau: "phan_tich", chayKyNang: "ky_nang", ngheTu: "nghe_lai", ngheGoc: "nghe_lai", themViecTuBG: "them_viec_bg", nhacChot: "nhac_chot", moSoDo: "mo_so_do", kiemTraBienBan: "kiem_tra_bb", hoiTrongBanGhi: "hoi_bg", hoiGoiY: "hoi_goi_y", hoiVeViec: "hoi_viec", moThuTruoc: "thu_truoc", soanTinSauHop: "soan_tin", dichBG: "dich_bg", taiWord: "xuat_file", taiPDF: "xuat_file", taiPPT: "xuat_file", thayTu: "thay_tu", luuChep: "sua_chep", taoLinkBG: "chia_se_link", baoAISai: "bao_sai", tomTatLaiBG: "tom_tat_lai" };
function demDung(ten) { if (!ma || DEMO) return; fetch("/api/dung", { method: "POST", keepalive: true, headers: { "Content-Type": "application/json", "X-Khoa": ma }, body: JSON.stringify({ ten }) }).catch(() => {}); }
function moBgMenu(viec) {
  document.querySelector(".bb-menu")?.removeAttribute("open");
  const o = $(viec === "hoi" ? "hoi-bg" : "bb-cong-cu"); if (!o) return;
  o.hidden = false; if (viec !== "hoi") o.open = true;
  o.scrollIntoView({ behavior: "smooth", block: "center" });
  if (viec === "hoi") o.querySelector("input")?.focus();
}
async function moBanGhi(id) {
  demDung("mo_ban_ghi");
  const lan = ++lanMoBanGhi; banGhiDangMo = null;
  const t = $("tab-chi-tiet");
  document.querySelectorAll(".tab").forEach((x) => x.classList.toggle("hien", x === t));
  t.classList.remove("hien-dan");
  t.innerHTML = '<div class="khung-xuong" aria-busy="true" aria-label="Đang tải"><i class="ngan"></i><i class="tieu"></i><i></i><i></i><i class="ngan"></i><i class="khoi"></i><i class="khoi"></i></div>';
  const b = await api("/api/ban-ghi/" + id).catch((e) => ({ loi: laMatMang() || laLoiMang(e) ? dich(navigator.onLine === false ? "Bạn đang ngoại tuyến. Có mạng thì bấm Thử lại." : "Relic chưa mở được bản ghi này. Bạn thử lại nha.") : e.message, thuLai: true }));
  if (lan !== lanMoBanGhi || !t.classList.contains("hien")) return;
  if (b.loi) return t.innerHTML = `<p class="mo">${an(b.loi)}</p>${b.thuLai ? `<button class="nut phu nho" type="button" data-goi="moBanGhi" data-a0="${Number(id)}">${dich("Thử lại")}</button>` : ""}`;
  if (b.la_cua_ban) await veNhom();
  if (lan !== lanMoBanGhi || !t.classList.contains("hien")) return;
  const ds = (a) => a.map((x) => `<li>${an(x)}</li>`).join("");
  t.innerHTML = `<button class="lk bb-ve" data-goi="moTab" data-a0="ghi">‹ Record</button>
    <h2 class="tieu bb-dau" style="margin-top:14px"><span class="bb-tieu-chu">${an(b.tieu_de)}</span> ${b.la_cua_ban ? `<button class="nut phu nho" data-goi="suaTieuDe" data-a0="${b.id}" aria-label="Sửa tiêu đề">Sửa</button>` : ""}<details class="bb-menu"><summary class="nut phu nho" aria-label="${dich("Thêm")}">⋯</summary><div class="ds-model bb-menu-ds" role="menu">
      <button data-goi="kiemTraBienBan" data-a0="${b.id}">${dich("Kiểm tra biên bản")}</button>
      <button data-goi="soanTinSauHop" data-a0="${b.id}">${dich("Soạn tin cho từng người")}</button>
      ${b.la_cua_ban ? `<button data-goi="guiNhomZalo" data-a0="${b.id}">${dich("Gửi vào nhóm Zalo")}</button>` : ""}
      <button data-goi="moBgMenu" data-a0="cong-cu" data-a1="${b.id}">${dich("Chia sẻ, dịch, xuất file")}</button>
    </div></details></h2>
    <p class="phu-de">${[ngayNgan(b.luc), thoiLuongDai(b.thoi_luong), b.nguoi_tham_gia?.length > 1 ? `${b.nguoi_tham_gia.length} ${dich("người")}` : "", b.ai_sua ? `${dich("do AI")} ${an(b.ai_sua)}` : ""].filter(Boolean).join(" · ")}</p>
    ${b.ai_bo ? `<div class="the bao-cu"><span>${dich("Thay đổi gần nhất")} ${dich("do AI")} ${an(b.ai_sua ?? "AI")}.</span><button class="nut phu nho" data-goi="hoanTacAI" data-a0="ban_ghi" data-a1="${b.id}">${dich("Hoàn tác")}</button></div>` : ""}
    ${b.co_am ? `<div class="bb-phat" id="bb-phat"><audio id="am" controls preload="none"></audio><div class="hang-nut"><button class="nut phu nho" type="button" data-goi="tuaAm" data-a0="-10" aria-label="${dich("Lùi 10 giây")}">−10s</button><button class="nut phu nho" type="button" data-goi="tuaAm" data-a0="10" aria-label="${dich("Tới 10 giây")}">+10s</button><select id="toc-do" aria-label="${dich("Tốc độ phát")}" data-goi-change="datTocDo" data-a0="$value">${["0.75", "1", "1.25", "1.5", "2"].map((x) => `<option value="${x}"${x === (nho.lay("relic_toc_do") || "1") ? " selected" : ""}>${x}x</option>`).join("")}</select></div></div>` : ""}
    <div class="bb-nhay" role="navigation" aria-label="${dich("Đi tới")}"><button class="lk" type="button" data-goi="nhayToi" data-a0="bb-tom-tat">${dich("Tóm tắt")}</button> · <button class="lk" type="button" data-goi="nhayToi" data-a0="bb-loi-chep">${dich("Lời chép")}</button>${b.dan_y?.trim() ? ` · <button class="lk" type="button" data-goi="nhayToi" data-a0="bb-so-do">${dich("Sơ đồ ý")}</button>` : ""}</div>
    ${b.la_cua_ban ? (dsNhom.length ? `<label class="chia-se-nhom">Chia sẻ cho nhóm <select data-goi-change="chiaSe" data-a0="${b.id}" data-a1="$value"><option value="">Không chia sẻ</option>${dsNhom.map((n) => `<option value="${n.id}" ${n.id === b.nhom_id ? "selected" : ""}>${an(n.ten)}</option>`).join("")}</select></label>` : "")
      : '<p class="mo" style="margin-bottom:12px">Bản ghi được chia sẻ trong nhóm, bạn chỉ xem.</p>'}
    ${b.tom_tat_cu && b.la_cua_ban ? `<div class="the bao-cu"><span>${dich("Lời chép đã được sửa. Tóm tắt bên dưới có thể chưa khớp.")}</span><button class="nut phu nho" data-goi="tomTatLaiBG" data-a0="${b.id}">${dich("Tóm tắt lại")}</button></div>` : ""}
    <div class="${b.la_cua_ban ? "" : "an-chi-xem"}">
    <div class="bb">
    <div id="bb-tom-tat"><h3>${dich("Tóm tắt")}</h3><p class="bb-tom">${an(b.tom_tat)}</p></div>
    ${(() => {
      const yc = b.y_chinh.map((x, i) => ({ x, i })), mo = yc.filter((o) => MO_BAN.test(o.x)), chot = yc.filter((o) => !MO_BAN.test(o.x)), ks = Array.isArray(b.kiem_so) ? b.kiem_so : [];
      const dong = (o, them = "") => `<li>${an(o.x.replace(MO_BAN, "").replace(/^\p{Ll}/u, (c) => c.toUpperCase()))}${b.co_am && Number.isInteger(b.moc_y?.[o.i]) ? `<button class="lk moc-y" data-goi="ngheTu" data-a0="${b.moc_y[o.i]}" aria-label="${dich("Nghe đoạn này")}">▶ ${phutGiay(b.moc_y[o.i])}</button>` : ""}${them}</li>`;
      return (chot.length ? `<div class="the"><h3>Ý chính</h3><ul class="bb-y">${chot.map((o) => dong(o)).join("")}</ul></div>` : "")
        + (mo.length || ks.length ? `<div class="the can-chot"><h3>${dich("Cần chốt")}</h3><ul class="bb-y">${mo.map((o) => dong(o, b.la_cua_ban ? `<button class="nut phu nho" data-goi="nhacChot" data-a0="$this" data-a1="${o.i}">${dich("Nhắc mình chốt")}</button>` : "")).join("")}${ks.map((x) => `<li>${dich("Khác bản ghi trước")}: ${an(x.gia_nay)} ${dich("ở bản này")}, ${an(x.gia_cu)} ${dich("ở")} <button class="lk" data-goi="moBanGhi" data-a0="${Number(x.ban_ghi_cu?.id)}">${an(x.ban_ghi_cu?.tieu_de ?? "")}</button> (${an(String(x.ban_ghi_cu?.luc ?? "").slice(0, 10))})<br><small class="mo">“${an(x.cau_nay)}” · “${an(x.cau_cu)}”</small></li>`).join("")}</ul></div>` : "");
    })()}
    ${b.viec.length || b.la_cua_ban ? `<div class="the bb-viec-the"${b.viec.length ? "" : " hidden"}><h3>${dich("Việc cần làm")}</h3><div id="cam-ket-ban-ghi">${goiYViecBG(b, new Set())}</div>${b.la_cua_ban ? `<button class="lk" data-goi="boHetViecBG" data-a0="${b.id}">${dich("Bỏ hết việc của bản ghi này")}</button>` : ""}</div>` : ""}
${(b.goi_y ?? []).length ? `<div class="goi-y-bg" aria-label="${dich("Câu hỏi gợi ý")}">${b.goi_y.map((c) => `<button type="button" class="nut phu nho" data-goi="hoiGoiY" data-a0="${b.id}" data-a1="${an(c)}">${an(c)}</button>`).join("")}</div>` : ""}
    <details class="bb-them"><summary>${tenThemChiTiet(b)}</summary>
    ${veThongKe(b)}
    ${b.tach_giong && b.nguoi_tham_gia?.length ? `<div class="the"><h3>${dich("Ai nói gì")}</h3>${b.nguoi_tham_gia.map((n) => veNguoiNoi(b, n)).join("")}</div>` : ""}
    <details class="the bb-mo" id="bb-so-do"><summary data-goi="moSoDo">${dich("Sơ đồ ý")}</summary><button class="lk" style="font-size:13px;margin:10px 0" data-goi="doiSoDo" data-a0="$this">Đổi dạng chữ / hình</button><div class="so-do">${veSoDo(b.tieu_de, b.dan_y)}</div><pre hidden class="dan-y-chu">${an(String(b.dan_y ?? "").split("\n").filter((l) => l.trim()).map((l) => { const c = Math.floor(l.match(/^\s*/)[0].length / 2), t = l.replace(/^\s*[-*•]\s*/, "").trim(); return "    ".repeat(c) + (c ? "·  " : "") + t; }).join("\n"))}</pre></details>
    </details>
    <div class="the" id="bb-loi-chep"><h3>Lời chép đầy đủ <button class="nut phu nho chi-chu" style="margin-left:6px;text-transform:none;letter-spacing:0" id="nut-sua-chep" data-goi="suaChep">Sửa</button><button class="nut phu nho chi-chu" style="margin-left:6px;text-transform:none;letter-spacing:0" data-goi="moThayTu">${dich("Thay từ nghe nhầm")}</button></h3>
      <div class="chi-chu" id="khung-thay-tu" hidden><div style="display:flex;gap:8px;flex-wrap:wrap"><input id="thay-tu" placeholder="Từ sai, vd: nhà cung cắp" style="flex:1 1 140px"><input id="thay-thanh" placeholder="Sửa thành, vd: nhà cung cấp" style="flex:1 1 140px"><button class="nut nho" data-goi="thayTu" data-a0="${b.id}">Thay hết</button></div>
      <p class="mo" style="margin:6px 0 14px">Đổi ở mọi chỗ: lời chép, tóm tắt, việc đề xuất.</p></div>
      <div class="tim-chep"><input id="tim-chep" type="search" placeholder="${dich("Tìm trong lời chép")}" aria-label="${dich("Tìm trong lời chép")}" data-goi-input="timChep" data-a0="$value"><span id="tim-chep-dem" class="mo" aria-live="polite"></span><button class="nut phu nho" type="button" data-goi="nhayKetQua" data-a0="-1" aria-label="${dich("Kết quả trước")}">‹</button><button class="nut phu nho" type="button" data-goi="nhayKetQua" data-a0="1" aria-label="${dich("Kết quả sau")}">›</button></div>
      <div class="chep-dep gon" id="chep">${veLoiChep(b)}</div><button class="lk" id="nut-chep-het" data-goi="moHetChep" hidden>${dich("Xem hết lời chép")}</button>
      <div id="khung-sua-chep" hidden><textarea id="o-chep" rows="12"></textarea>
        <div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:8px"><button class="nut phu nho" data-goi="luuChep" data-a0="${b.id}" data-a1="false">Lưu</button><button class="nut nho" data-goi="luuChep" data-a0="${b.id}" data-a1="true">Lưu và tóm tắt lại</button><button class="nut phu nho" data-goi="moBanGhi" data-a0="${b.id}">Huỷ</button></div></div></div>
    <button class="lk bao-sai" data-goi="baoAISai" data-a0="${b.id}">${dich("Relic hiểu sai chỗ nào? Báo cho đội Relic")}</button>
    </div>
    <form class="hoi-bg hoi-ghim" id="hoi-bg" data-goi-submit="hoiTrongBanGhi" data-a0="${b.id}" data-a1="$this"><input name="cau" maxlength="500" placeholder="${dich(DEMO ? CHU_XEM_THU : "Hỏi về buổi này…")}" aria-label="${dich(DEMO ? CHU_XEM_THU : "Hỏi về buổi này")}" autocomplete="off"${DEMO ? " readonly" : ""}><button class="nut gui-tron" aria-label="${dich("Hỏi")}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 19V5M6 11l6-6 6 6"/></svg></button></form>
    <div id="tin-sau-hop"></div>
    <details class="bb-cong-cu" id="bb-cong-cu" hidden><summary>${dich("Chia sẻ, dịch, xuất file")}</summary>
    ${b.la_cua_ban ? `<div class="the" id="the-link"><h3>Chia sẻ bằng link</h3><p class="mo" style="font-size:14px">Người có link xem được tóm tắt, ý chính và việc cần làm. Không có lời chép và âm thanh. Link hết hạn sau 30 ngày.</p>
      <div class="hang-nut" style="margin-top:10px"><button class="nut nho" data-goi="taoLinkBG" data-a0="${b.id}">Tạo link</button><button class="nut phu nho" id="tat-link" hidden data-goi="tatLinkBG" data-a0="${b.id}">Tắt mọi link</button></div>
      <div id="link-bg" hidden style="margin-top:10px"><input id="link-bg-o" readonly style="width:100%" data-goi="chonHet" data-a0="$this"><button class="nut phu nho" style="margin-top:8px" data-goi="chepLinkBG" data-a0="$this">Chép link</button></div></div>` : ""}
    <div class="the" id="the-dich"><h3>${dich("Dịch bản ghi")}</h3><div class="hang-nut" style="margin:0" data-khong-dich><select id="dich-sang" aria-label="${dich("Dịch sang")}" style="width:auto">${NN_DICH.map(([k, t]) => `<option value="${k}"${k === nnDichMacDinh(b) ? " selected" : ""}>${t}</option>`).join("")}</select><button class="nut phu nho" data-goi="dichBG" data-a0="${b.id}">${dich("Dịch")}</button></div><div id="kq-dich"></div></div>
    <div class="the"><h3>Xuất file</h3><div class="xuat">
      <button data-goi="taiWord" data-a0="${b.id}"><span class="xem xem-doc"><b>${an(b.tieu_de)}</b><i></i><i></i><i class="ngan"></i><em>Ý chính</em><i></i><i class="ngan"></i></span><span class="ten-xuat">Word<small>Sửa tiếp được</small></span></button>
      <button data-goi="taiPDF" data-a0="${b.id}"><span class="xem xem-doc"><b>${an(b.tieu_de)}</b><i></i><i></i><i class="ngan"></i><em>Việc cần làm</em><i></i><i class="ngan"></i><s>PDF</s></span><span class="ten-xuat">PDF<small>Gửi, in ấn</small></span></button>
      <button data-goi="taiPPT" data-a0="${b.id}"><span class="xem xem-ppt"><b>${an(b.tieu_de)}</b><span class="o-ppt"><i></i><i></i><i></i><i></i></span></span><span class="ten-xuat">PowerPoint<small>Trình chiếu</small></span></button>
    </div></div>
    </details>
    <div class="hd-phu"><button class="lk chi-chu" data-goi="tomTatLaiBG" data-a0="${b.id}">Tóm tắt lại từ lời chép</button><button class="lk chi-chu" data-goi="doiThuMuc" data-a0="${b.id}" data-a1="${an(b.thu_muc ?? "")}">${b.thu_muc ? `${dich("Thư mục")}: ${an(b.thu_muc)}` : dich("Cho vào thư mục")}</button><button class="lk nguy chi-chu" data-goi="xoaBanGhi" data-a0="${b.id}">Bỏ vào thùng rác</button></div></div>`;
  banGhiDangMo = b.la_cua_ban ? b.id : null; chepGoc = b.chep_loi ?? ""; banGhiHien = b;
  [...t.children].forEach((x, i) => x.style.setProperty("--i", Math.min(i, 8))); t.classList.add("hien-dan");
  t.querySelectorAll(".sd").forEach(xepSoDo); canhChep();
  document.fonts?.ready.then(() => t.querySelectorAll(".sd").forEach(xepSoDo));
  if (b.la_cua_ban) { demLinkBG(b.id); veCamKetBanGhi(); }
  if (!DEMO) napKyNang(b.id);
  if (b.co_am) {
    const r = await fetch(`/api/ban-ghi/${id}/am`, { headers: { "X-Khoa": ma } });
    if (lan !== lanMoBanGhi || !t.classList.contains("hien")) return;
    if (urlAm) URL.revokeObjectURL(urlAm);
    if (r.ok && $("am")) { $("am").src = urlAm = URL.createObjectURL(await r.blob()); apTocDo(); }
  }
  scrollTo(0, 0);
}
const chuanViec = (x) => String(x ?? "").trim().toLowerCase().replace(/\s+/g, " ");
function goiYViecBG(b, daCo) {
  const con = b.viec.map((v, i) => ({ v, i })).filter(({ v }) => !daCo.has(chuanViec(v.viec)));
  if (!con.length) return "";
  return `<ul class="bb-viec">${con.map(({ v, i }) => `<li><span>${an(v.viec)}${v.nguoi ? ` <em>${an(v.nguoi)}</em>` : ""}</span>${v.han ? `<small>${an(v.han)}</small>` : ""}${b.la_cua_ban ? `<button class="nut phu nho" data-goi="themViecTuBG" data-a0="$this" data-a1="${i}">${dich("+ Action")}</button>` : ""}</li>`).join("")}</ul>`;
}
function tenThemChiTiet(b) {
  const p = [b.tach_giong && b.nguoi_tham_gia?.length ? "Ai nói gì" : "", "Sơ đồ ý", "Lời chép"].filter(Boolean).map((x, i) => i ? dich(x).toLowerCase() : dich(x));
  return p.join(", ");
}
const thoiLuongDai = (g) => !g ? "" : g < 60 ? (laEN ? `${g} sec` : `${g} giây`) : g < 3600 ? (laEN ? `${Math.round(g / 60)} min` : `${Math.round(g / 60)} phút`)
  : (laEN ? `${Math.floor(g / 3600)} h ${Math.round((g % 3600) / 60)} min` : `${Math.floor(g / 3600)} giờ ${Math.round((g % 3600) / 60)} phút`);
async function veCamKetBanGhi() {
  const o = $("cam-ket-ban-ghi"), id = banGhiDangMo, b = banGhiHien;
  if (!o || !id || !$("tab-chi-tiet").classList.contains("hien")) return;
  const d = await api(`/api/ban-ghi/${id}/cam-ket`).catch(() => null);
  if (id !== banGhiDangMo || o !== $("cam-ket-ban-ghi") || !d) return;
  const ds = d.ds.filter((h) => h.trang_thai !== "xong" || choXong.has(`loi-hua:${h.id}`));
  const daCo = new Set(d.ds.map((h) => chuanViec(h.noi_dung)));
  o.innerHTML = ds.map((h) => dongViec({ loai: "loi-hua", id: h.id, chu: h.noi_dung, luc: h.han,
    ai: `${h.ai_hua}${h.cho_ai ? " → " + h.cho_ai : ""}`, cau_goc: h.cau_goc, giay_goc: h.giay_goc, nguon: h.nguon,
    de_xuat: h.trang_thai === "de_xuat", tre: h.han && h.han < ngayVNHomNay() })).join("") + goiYViecBG(b, daCo);
  o.closest(".the").hidden = !o.innerHTML.trim();
}
const suaBG = (id, viec, du) => guiJSON(`/api/ban-ghi/${id}/${viec}`, du);
async function suaTieuDe(id) { const t = await hoiNhap(dich("Tiêu đề mới:")); if (!t?.trim()) return; try { await suaBG(id, "sua", { tieu_de: t }); moBanGhi(id); } catch (e) { alert(e.message); } }
async function thayTu(id) {
  const tu = $("thay-tu").value, thanh = $("thay-thanh").value;
  if (!tu.trim()) return alert("Nhập từ sai cần thay nha.");
  try { const d = await suaBG(id, "thay", { tu, thanh }); alert(laEN ? (d.so_cho ? `Replaced ${d.so_cho} place${d.so_cho > 1 ? "s" : ""}.` : `"${tu}" wasn't found in this recording.`) : d.so_cho ? `Đã thay ${d.so_cho} chỗ.` : `Không thấy "${tu}" trong bản ghi.`); moBanGhi(id); } catch (e) { alert(e.message); }
}
const LOAI_BANG_CHUNG = { tu_gioi_thieu: "tự giới thiệu", duoc_goi: "được gọi tên rồi đáp lời", lenh_relic: "ra lệnh cho Relic" };
const phutGiay = (g) => g >= 3600 ? `${Math.floor(g / 3600)}:${String(Math.floor(g / 60) % 60).padStart(2, "0")}:${String(g % 60).padStart(2, "0")}` : `${String(Math.floor(g / 60)).padStart(2, "0")}:${String(g % 60).padStart(2, "0")}`;
function doCaoDau() { const d = document.querySelector("header"), p = $("bb-phat"); if (d) document.documentElement.style.setProperty("--cao-dau", d.offsetHeight + "px"); if (p) document.documentElement.style.setProperty("--cao-phat", p.offsetHeight + 12 + "px"); }
addEventListener("resize", doCaoDau);
doCaoDau();
function tuaAm(giay) { const a = $("am"); if (!a?.src) return; a.currentTime = Math.max(0, Math.min(a.duration || Infinity, a.currentTime + Number(giay))); }
function apTocDo() { doCaoDau(); const a = $("am"), t = Number(nho.lay("relic_toc_do") || 1); if (a) { a.defaultPlaybackRate = t; a.playbackRate = t; } }
function datTocDo(v) { nho.dat("relic_toc_do", String(Number(v) || 1)); apTocDo(); }
function nhayToi(id) { const o = $(id); if (!o) return; doCaoDau(); for (let p = o; p; p = p.parentElement) if (p.tagName === "DETAILS") p.open = true; if (id === "bb-loi-chep") moHetChep(); requestAnimationFrame(() => o.scrollIntoView({ behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth", block: "start" })); }
const boDauTim = (s) => String(s).normalize("NFD").replace(/\p{M}/gu, "").replace(/đ/g, "d").replace(/Đ/g, "D").toLowerCase();
let ketQuaChep = [], viTriChep = -1;
function timChep(q) {
  const khung = $("chep"); if (!khung) return;
  khung.querySelectorAll("mark.tim").forEach((m) => m.replaceWith(document.createTextNode(m.textContent)));
  khung.normalize();
  ketQuaChep = []; viTriChep = -1;
  const k = boDauTim(q.trim());
  if (k.length >= 2) {
    moHetChep();
    const di = document.createTreeWalker(khung, NodeFilter.SHOW_TEXT), nut = [];
    while (di.nextNode()) nut.push(di.currentNode);
    for (const n of nut) {
      const goc = n.nodeValue, bo = boDauTim(goc);
      if (bo.length !== goc.length) continue;
      let i = bo.indexOf(k), cuoi = n;
      const cat = [];
      while (i >= 0) { cat.push(i); i = bo.indexOf(k, i + k.length); }
      for (const vt of cat.reverse()) { const sau = cuoi.splitText(vt); sau.splitText(k.length); const m = document.createElement("mark"); m.className = "tim"; m.textContent = sau.nodeValue; sau.replaceWith(m); ketQuaChep.unshift(m); }
    }
    ketQuaChep.sort((a, b) => a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING ? -1 : 1);
  }
  $("tim-chep-dem").textContent = !k || k.length < 2 ? "" : ketQuaChep.length ? `${ketQuaChep.length ? 1 : 0}/${ketQuaChep.length}` : dich("Không thấy");
  if (ketQuaChep.length) nhayKetQua(1);
}
function nhayKetQua(buoc) {
  if (!ketQuaChep.length) return;
  ketQuaChep[viTriChep]?.classList.remove("dang");
  viTriChep = (viTriChep + Number(buoc) + ketQuaChep.length) % ketQuaChep.length;
  const m = ketQuaChep[viTriChep]; m.classList.add("dang"); m.scrollIntoView({ block: "center" });
  $("tim-chep-dem").textContent = `${viTriChep + 1}/${ketQuaChep.length}`;
}
function veNguoiNoi(b, n) {
  const bc = n.bang_chung, sua = b.la_cua_ban && n.nhan;
  const chung = bc ? `<div class="mo" style="margin-top:4px;font-size:13px">${Number.isInteger(bc.giay) && b.co_am ? `<button class="lk" data-goi="ngheTu" data-a0="${bc.giay}" aria-label="Nghe đoạn này">${phutGiay(bc.giay)}</button> ` : ""}“${an(bc.trich)}” · ${dich(LOAI_BANG_CHUNG[bc.loai] ?? "")}</div>`
    : n.ban_dat ? '<div class="mo" style="margin-top:4px;font-size:13px">Bạn đã đặt tên này</div>' : "";
  const goiY = n.goi_y && sua ? `<div class="mo" style="margin-top:4px;font-size:13px">${laEN ? "Could it be" : "Có thể là"} ${an(n.goi_y)}?${n.goi_y.includes(" hoặc ") ? "" : ` <button class="lk" data-goi="datTenNguoi" data-a0="${b.id}" data-a1="${an(n.nhan)}" data-a2="${an(n.goi_y)}">Đúng rồi</button>`}</div>` : "";
  return `<div class="dong"><span class="nhan">${an(n.ten)}</span><div class="noi">${n.vai_tro ? `<div class="mo">${an(n.vai_tro)}</div>` : ""}${an(n.y_kien)}${chung}${goiY}</div>${sua ? `<button class="nut phu nho" data-goi="datTenNguoi" data-a0="${b.id}" data-a1="${an(n.nhan)}">${n.ten === n.nhan ? "Đặt tên" : "Sửa tên"}</button>` : ""}</div>`;
}
function moHetChep() { $("chep").classList.remove("gon"); $("nut-chep-het").hidden = true; }
function canhChep() { const c = $("chep"); if (!c) return; const dai = c.scrollHeight > 520; c.classList.toggle("gon", dai); $("nut-chep-het").hidden = !dai; }
let banGhiHien = null;
function anDongGio() { $("dong-ban-tin").hidden = !$("bat-ban-tin").checked; $("dong-tom-tat").hidden = !$("td-tom-tat").checked; }
requestAnimationFrame(() => { $("bat-ban-tin")?.addEventListener("change", anDongGio); $("td-tom-tat")?.addEventListener("change", anDongGio); });
function moThayTu() { const k = $("khung-thay-tu"); k.hidden = !k.hidden; if (!k.hidden) $("thay-tu").focus(); }
function moSoDo() { setTimeout(() => $("tab-chi-tiet").querySelectorAll(".sd").forEach(xepSoDo), 30); }
const MO_BAN = /^\s*(?:Mới bàn|Chưa chốt|Còn treo|Under discussion|Not decided|Undecided|Open|Pending)\s*:\s*/i;
async function nhacChot(nut, i) {
  const y = String(banGhiHien?.y_chinh?.[Number(i)] ?? "").replace(MO_BAN, ""); if (!y) return;
  const chuDe = y.split(/\s[([]/)[0].replace(/[\s:,.;]+$/, "").slice(0, 90);
  const mai = new Date(Date.now() + 7 * 3600e3 + 864e5).toISOString().slice(0, 10);
  nut.disabled = true;
  try {
    await guiJSON("/api/so/loi-hua", { noi_dung: `${dich("Chốt")}: ${chuDe}`, han: `${mai} 09:00` });
    nut.textContent = dich("Mai 9h Relic nhắc"); taiTongQuan();
  } catch (e) { nut.disabled = false; alert(e.message); }
}
async function themViecTuBG(nut, i) {
  const v = banGhiHien?.viec?.[Number(i)]; if (!v) return;
  nut.disabled = true;
  try {
    await guiJSON("/api/so/loi-hua", { noi_dung: v.viec, ...(/^\d{4}-\d\d-\d\d/.test(v.han ?? "") ? { han: v.han.length > 10 ? v.han : v.han + " 09:00" } : {}) });
    nut.textContent = dich("Đã thêm"); await taiTongQuan(); veCamKetBanGhi();
  } catch (e) { nut.disabled = false; alert(e.message); }
}
const gopLap = (t) => String(t ?? "").replace(/(\p{L}+)(?:[\s,.]+\1){3,}/giu, "$1 $1…");
function mocLuot(b) {
  const d = Array.isArray(b.doan) ? b.doan : [];
  if (!b.co_am || d.length < 2) return null;
  const bo = (x) => String(x ?? "").normalize("NFD").replace(/\p{M}/gu, "").toLowerCase().replace(/[^\p{L}\p{N}]+/gu, " ").trim();
  let k = 0;
  return (chu) => {
    const dau = bo(chu).split(" ").slice(0, 4).join(" ");
    if (dau.length < 4) return null;
    for (let j = k; j < d.length; j++) if (bo(d[j][1]).includes(dau)) { k = j; return Math.floor(d[j][0]); }
    return null;
  };
}
function veLoiChep(b) {
  const d = Array.isArray(b.doan) ? b.doan : [], dai = d.reduce((n, x) => n + String(x[1] ?? "").length, 0), goc = String(b.chep_loi ?? "").length;
  if (!b.co_am || b.tach_giong || d.length < 2 || !goc || Math.abs(dai - goc) > goc * 0.15) return veChep(chepCoTen(b), mocLuot(b));
  return d.map(([giay, chu]) => `<div class="dong-moc"><button class="lk" data-goi="ngheTu" data-a0="${Math.floor(giay)}" aria-label="${dich("Nghe đoạn này")}">${phutGiay(Math.floor(giay))}</button><p>${an(gopLap(chu))}</p></div>`).join("");
}
function veChep(chu, moc) {
  const dong = String(chu ?? "").split(/\n(?=\[[^\]]+\] )/).map((l) => l.trim()).filter(Boolean);
  const cau = (t) => an(gopLap(t));
  const MAU = ["#3B6BFF", "#FF8A1F", "#2BD46B", "#A855F7", "#E11D48", "#0EA5E9"], ten = new Map();
  return dong.map((l) => {
    const m = l.match(/^\[([^\]]+)\] ([\s\S]*)$/);
    if (!m) return `<p>${cau(l)}</p>`;
    if (!ten.has(m[1])) ten.set(m[1], MAU[ten.size % MAU.length]);
    const g = moc?.(m[2]);
    return `<div class="luot" style="--m:${ten.get(m[1])}"><b>${an(m[1])}${Number.isInteger(g) ? ` <button class="lk moc-luot" data-goi="ngheTu" data-a0="${g}" aria-label="${dich("Nghe từ đây")}">${phutGiay(g)}</button>` : ""}</b><p>${cau(m[2])}</p></div>`;
  }).join("");
}
const chepCoTen = (b) => { const m = new Map((b.nguoi_tham_gia ?? []).filter((n) => n.nhan && n.ten !== n.nhan).map((n) => [n.nhan, n.ten])); return String(b.chep_loi ?? "").replace(/^\[(Người \d+)\]/gm, (k, x) => m.has(x) ? `[${m.get(x)}]` : k); };
function ngheTu(giay) { const a = $("am"); if (!a?.src) return alert("Âm thanh đang tải, thử lại sau giây lát nha."); a.currentTime = giay; a.play(); }
async function datTenNguoi(id, nhan, goiY) {
  const ten = goiY ?? await hoiNhap(`${nhan} là ai? Vd: khách, đối tác, hoặc "Bạn" nếu là chính bạn. Để trống nếu không rõ.`);
  if (ten == null) return;
  try { await suaBG(id, "nguoi-noi", { nhan, ten }); moBanGhi(id); } catch (e) { alert(e.message); }
}
async function xoaNguoiQuen(ten) { try { await guiJSON("/api/nguoi-quen/xoa", { ten }); veTriNho(); } catch (e) { alert(e.message); } }
function suaChep() { $("o-chep").value = chepGoc; $("chep").hidden = true; $("nut-sua-chep").hidden = true; $("khung-sua-chep").hidden = false; $("o-chep").focus(); }
async function luuChep(id, tomTatLai) {
  try { await suaBG(id, "sua", { chep_loi: $("o-chep").value }); if (tomTatLai) await suaBG(id, "tom-tat-lai"); moBanGhi(id); }
  catch (e) { alert(e.message); }
}
function veSoDo(goc, danY) {
  const dong = String(danY ?? "").split("\n").map((l) => ({ cap: Math.floor((l.match(/^\s*/)[0].length) / 2), chu: l.replace(/^\s*[-*•]\s*/, "").trim() })).filter((x) => x.chu);
  if (!dong.length) return '<p class="mo">Chưa có dàn ý.</p>';
  const nut = [{ chu: goc, cap: 0, cha: -1, mau: "" }], ngan = [{ cap: -1, i: 0 }], MAU = ["var(--chu)", "var(--chu)", "var(--chu)"];
  for (const d of dong) {
    while (ngan.length > 1 && ngan.at(-1).cap >= d.cap) ngan.pop();
    const cha = ngan.at(-1).i, cap = nut[cha].cap + 1;
    nut.push({ chu: d.chu, cap, cha, mau: cap === 1 ? MAU[nut.filter((x) => x.cap === 1).length % MAU.length] : nut[cha].mau });
    ngan.push({ cap: d.cap, i: nut.length - 1 });
  }
  return `<div class="sd"><svg aria-hidden="true"></svg>${nut.map((n) => `<div class="sd-nut sd-c${Math.min(n.cap, 3)}" data-cha="${n.cha}"${n.mau ? ` style="--m:${n.mau}"` : ""}>${an(n.chu)}</div>`).join("")}</div>`;
}
function xepSoDo(sd) {
  const ds = [...sd.querySelectorAll(".sd-nut")].map((el) => ({ el, cha: Number(el.dataset.cha), w: el.offsetWidth, h: el.offsetHeight, con: [] }));
  if (!ds[0]?.w) return;
  ds.forEach((n, i) => { n.cap = i ? ds[n.cha].cap + 1 : 0; if (i) ds[n.cha].con.push(n); });
  const rong = [], x = [0];
  for (const n of ds) rong[n.cap] = Math.max(rong[n.cap] ?? 0, n.w);
  rong.forEach((w, c) => x.push(x[c] + w + (c ? 32 : 44)));
  const cach = (n) => (n.cap ? 8 : 14), tongCon = (n) => n.con.reduce((s, c, k) => s + cao(c) + (k ? cach(n) : 0), 0);
  const cao = (n) => (n.cao ??= Math.max(n.h, tongCon(n)));
  const dat = (n, y) => {
    n.x = x[n.cap]; n.y = y + (cao(n) - n.h) / 2;
    let yc = y + (cao(n) - tongCon(n)) / 2;
    for (const c of n.con) { dat(c, yc); yc += cao(c) + cach(n); }
  };
  dat(ds[0], 0);
  const W = Math.ceil(Math.max(...ds.map((n) => n.x + n.w))), H = Math.ceil(cao(ds[0]));
  const neo = (n, phai) => [n.x + (phai ? n.w : 0), n.cap >= 2 ? n.y + n.h - 1 : n.y + n.h / 2];
  Object.assign(sd.style, { width: `${W}px`, height: `${H}px` });
  for (const n of ds) Object.assign(n.el.style, { left: `${n.x}px`, top: `${n.y}px` });
  const svg = sd.querySelector("svg");
  svg.setAttribute("width", W); svg.setAttribute("height", H);
  svg.innerHTML = ds.slice(1).map((n) => {
    const [sx, sy] = neo(ds[n.cha], true), [ex, ey] = neo(n, false), m = (ex - sx) / 2;
    return `<path d="M${sx} ${sy}C${sx + m} ${sy} ${ex - m} ${ey} ${ex} ${ey}" style="stroke:${n.el.style.getPropertyValue("--m")}"/>`;
  }).join("");
}
async function taiPDF(id) {
  const r = await fetch(`/api/ban-ghi/${id}/word`, { headers: { "X-Khoa": ma } });
  if (!r.ok) return alert("Chưa mở được bản in, thử lại sau nha.");
  const w = window.open(URL.createObjectURL(new Blob([await r.text()], { type: "text/html" })));
  if (!w) return alert("Trình duyệt chặn cửa sổ mới. Cho phép mở cửa sổ rồi thử lại.");
  w.addEventListener("load", () => setTimeout(() => w.print(), 300));
}
async function taiPPT(id) {
  const r = await fetch(`/api/ban-ghi/${id}/pptx`, { headers: { "X-Khoa": ma } });
  if (!r.ok) return alert("Chưa tải được file PowerPoint, thử lại sau nha.");
  const a = Object.assign(document.createElement("a"), { href: URL.createObjectURL(await r.blob()), download: `relic-ban-ghi-${id}.pptx` });
  a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 5000);
}
async function taiWord(id) {
  const r = await fetch(`/api/ban-ghi/${id}/word`, { headers: { "X-Khoa": ma } });
  if (!r.ok) return alert("Chưa tải được file Word, thử lại sau nha.");
  const a = Object.assign(document.createElement("a"), { href: URL.createObjectURL(await r.blob()), download: `relic-ban-ghi-${id}.doc` });
  a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 5000);
}
const boEmoji = (s) => String(s).replace(/\p{Extended_Pictographic}\uFE0F?\s?/gu, "").replace(/[ \t]{2,}/g, " ").trim();
const khoiTin = (chu) => `<div class="khoi-tin"><blockquote class="tin-soan">${an(chu)}</blockquote>${nutGuiTin(chu)}<div class="viet-lai"><span class="mo">Viết lại:</span><button class="lk" data-goi="vietLaiTin" data-a0="$this" data-a1="trang_trong">Trang trọng hơn</button><button class="lk" data-goi="vietLaiTin" data-a0="$this" data-a1="than">Thân hơn</button><button class="lk" data-goi="vietLaiTin" data-a0="$this" data-a1="ngan">Ngắn hơn</button><button class="lk" data-goi="vietLaiTin" data-a0="$this" data-a1="">Theo ý bạn…</button></div></div>`;
async function vietLaiTin(nut, kieu) {
  const khoi = nut.closest(".khoi-tin"), tin = khoi.querySelector(".tin-soan").textContent;
  const yeuCau = kieu ? "" : await hoiNhap(dich("Bạn muốn sửa tin thế nào? Vd: thêm là em gửi kèm file báo giá"));
  if (!kieu && !yeuCau?.trim()) return;
  khoi.querySelectorAll("button").forEach((b) => (b.disabled = true)); khoi.querySelector(".tin-soan").style.opacity = ".5";
  try { const d = await guiJSON("/api/soan-tin/viet-lai", { tin, kieu, yeu_cau: yeuCau }); khoi.outerHTML = khoiTin(d.chu); }
  catch (e) { alert(e.message); khoi.querySelectorAll("button").forEach((b) => (b.disabled = false)); khoi.querySelector(".tin-soan").style.opacity = ""; }
}
const nutGuiTin = (chu, nhom) => `<div class="hang-nut" style="margin-top:8px">${navigator.share ? `<button class="nut nho" data-goi="guiTinChiaSe" data-a0="${an(chu)}">Gửi…</button>` : ""}<button class="nut phu nho" data-goi="guiTinSms" data-a0="${an(chu)}">iMessage / SMS</button><button class="nut phu nho" data-goi="guiTinZalo" data-a0="${an(chu)}"${nhom ? ' data-a1="nhom"' : ""}>Zalo</button><button class="nut phu nho" data-goi="guiTinApp" data-a0="tg" data-a1="${an(chu)}">Telegram</button><button class="nut phu nho" data-goi="guiTinApp" data-a0="wa" data-a1="${an(chu)}">WhatsApp</button><button class="nut phu nho" data-goi="guiTinGmail" data-a0="${an(chu)}">Gmail</button><button class="nut phu nho" data-goi="chepTin" data-a0="${an(chu)}">Chép</button></div>`;
async function guiTinChiaSe(chu) { try { await navigator.share({ text: chu }); } catch {} }
function guiTinSms(chu) { location.href = `sms:${/iPhone|iPad|Mac/.test(navigator.userAgent) ? "&" : "?"}body=${encodeURIComponent(chu)}`; }
async function chepTin(chu) { try { await navigator.clipboard.writeText(chu); bong("Đã chép tin nhắn.", "bot"); } catch { alert(chu); } }
function guiTinApp(app, chu) { window.open(app === "tg" ? `https://t.me/share/url?url=%20&text=${encodeURIComponent(chu)}` : `https://wa.me/?text=${encodeURIComponent(chu)}`, "_blank", "noopener"); }
function guiTinGmail(chu) { window.open(`https://mail.google.com/mail/?view=cm&fs=1&body=${encodeURIComponent(chu)}`, "_blank", "noopener"); }
async function guiTinZalo(chu, nhom) {
  try { await navigator.clipboard.writeText(chu); } catch {}
  alert(nhom ? dich("Đã chép tin. Chọn nhóm rồi dán.") : "Đã chép tin nhắn. Relic mở Zalo, bạn chọn người nhận rồi dán vào nha.");
  location.href = /Android|iPhone|iPad/.test(navigator.userAgent) ? "zalo://" : "https://chat.zalo.me/";
}
async function guiNhomZalo(id, kem) {
  const o = $("tin-sau-hop");
  if (kem === undefined) o.innerHTML = `<p class="mo">${dich("Đang dựng tin…")}</p>`;
  try {
    const link = kem === true ? (await guiJSON(`/api/ban-ghi/${id}/link`, {})).link ?? "" : "";
    const { chu } = await api(`/api/ban-ghi/${id}/tin-nhom` + (link ? `?link=${encodeURIComponent(link)}` : ""));
    o.innerHTML = `<div class="the"><div class="khoi-tin"><blockquote class="tin-soan">${an(chu)}</blockquote>${nutGuiTin(chu, true)}</div><label class="mo" style="display:block;margin-top:8px;font-size:14px"><input type="checkbox" data-goi-change="guiNhomZalo" data-a0="${id}" data-a1="$checked"${link ? " checked" : ""}> ${dich("Kèm link xem đủ (hết hạn sau 30 ngày)")}</label></div>`;
  } catch (e) { o.innerHTML = `<p class="mo">${an(e.message)}</p>`; }
}
async function soanTinSauHop(id) {
  const o = $("tin-sau-hop");
  o.innerHTML = '<p class="mo">Relic đang soạn tin cho từng người…</p>';
  try {
    const { tin } = await guiJSON(`/api/ban-ghi/${id}/soan-tin`, {});
    o.innerHTML = tin.length ? tin.map((t) => `<div class="the" style="margin-bottom:10px"><b>${an(t.nguoi)}</b>${khoiTin(t.chu)}</div>`).join("") + '<p class="mo" style="font-size:13px">Relic không tự gửi. Bạn xem lại rồi bấm gửi nha.</p>'
      : '<p class="mo">Cuộc này chưa có việc nào giao qua lại với người khác để soạn tin.</p>';
  } catch (e) { o.innerHTML = `<p class="mo">${an(e.message)}</p>`; }
}
async function tomTatLaiBG(id) {
  if (!await hoi(dich("Tóm tắt lại bản ghi này từ lời chép hiện tại? (dùng 1 lượt AI)"), dich("Tóm tắt lại"))) return;
  try { $("tab-chi-tiet").insertAdjacentHTML("afterbegin", '<p class="mo">Đang tóm tắt lại…</p>'); await suaBG(id, "tom-tat-lai"); } catch (e) { alert(e.message); }
  moBanGhi(id);
}
async function xoaBanGhi(id) {
  if (!await hoi(laEN ? `Move recording #${id} to Trash? You can restore it from Trash for 30 days.` : "Bỏ bản ghi #" + id + " vào thùng rác? Bạn khôi phục được trong mục Thùng rác trong 30 ngày.", dich("Bỏ vào thùng rác"))) return;
  try { await api("/api/ban-ghi/" + id, { method: "DELETE" }); await taiTongQuan(); moTab("ghi"); baoHoanTac(dich("Đã bỏ vào thùng rác"), [id]); } catch (e) { alert(e.message); }
}
function baoHoanTac(chu, ids, lam = async () => { for (const id of ids) await guiJSON(`/api/ban-ghi/${id}/khoi-phuc`, {}).catch(() => {}); }, phu = "Khôi phục được trong Thùng rác 30 ngày") {
  document.querySelector(".tb-hoan-tac")?.remove();
  const p = document.createElement("div");
  p.className = "tb-ban-ghi tb-hoan-tac"; p.setAttribute("role", "status");
  p.innerHTML = `<div><b>${an(chu)}</b><small>${dich(phu)}</small></div><button class="nut nho">${dich("Hoàn tác")}</button>`;
  const dong = () => { p.classList.add("di"); setTimeout(() => p.remove(), 350); };
  p.querySelector(".nut").onclick = async () => { dong(); await lam(); taiTongQuan(); };
  document.body.append(p);
  setTimeout(dong, 7000);
}

async function boHetViecBG(id) {
  const d = await guiJSON(`/api/ban-ghi/${id}/bo-het-viec`, {}).catch((e) => ({ chu: e.message }));
  if (!d?.so) return alert(d?.chu ?? dich("Bản ghi này không có việc nào để bỏ."));
  veCamKetBanGhi(); taiTongQuan();
  baoHoanTac(d.chu, [], async () => { await guiJSON(`/api/ban-ghi/${id}/bo-het-viec/hoan-tac`, {}).catch(() => {}); veCamKetBanGhi(); }, "Hoàn tác được trong 10 phút");
}

let hoiThoaiId = null, dangNapHoiThoai = false, hangLuuTin = Promise.resolve(), soPhien = 0;
const idPhien = {}, choTraLoi = {};
const KHUNG_DAU = document.getElementById("khung")?.innerHTML ?? "";
function luuTinChat(vai, chu, phien = soPhien) {
  if (dangNapHoiThoai || DEMO || !ma || !chu) return;
  luuTinChat.lucCuoi = Date.now();
  const nguon = luuTinChat.nguon ?? "chat";
  luuTinChat.cho = (luuTinChat.cho ?? 0) + 1;
  hangLuuTin = hangLuuTin.then(async () => {
    const d = await guiJSON("/api/hoi-thoai", { id: idPhien[phien] ?? null, vai, chu: String(chu), nguon }).catch(() => null).finally(() => { luuTinChat.cho--; });
    if (!d?.id || d.id === idPhien[phien]) return;
    idPhien[phien] = d.id;
    if (phien === soPhien) { hoiThoaiId = d.id; luuTinChat.nguon = null; }
    veGanDay();
  });
}
const luuPhien = (p) => DEMO || !ma ? {} : { "X-Luu-Hoi-Thoai": "1", ...(idPhien[p] ? { "X-Hoi-Thoai": String(idPhien[p]) } : {}) };
const NGHE = /^🎤 Mình nghe: "|"$/g;
function bongLoi(e) {
  dangNapHoiThoai = true;
  try { bong(e instanceof TypeError ? "Mất mạng, Relic chưa nhận được câu này. Bạn gửi lại nha." : e?.message === "Lỗi máy chủ" ? "Relic đang gặp lỗi, bạn thử lại sau chút nha." : "" + (e?.message || "Lỗi mạng"), "bot"); }
  finally { dangNapHoiThoai = false; }
}
async function traLoiVe(phien, d) {
  const tin = d.tin ?? [];
  if (d.hoi_thoai) { const moi = idPhien[phien] !== d.hoi_thoai; idPhien[phien] = d.hoi_thoai; if (phien === soPhien) { hoiThoaiId = d.hoi_thoai; luuTinChat.nguon = null; } if (moi) veGanDay(); }
  else if (phien !== soPhien) { for (const t of tin) if (t.chu) luuTinChat(t.chu.startsWith("🎤 Mình nghe:") ? "toi" : "bot", t.chu.replace(t.chu.startsWith("🎤 Mình nghe:") ? NGHE : /^$/, ""), phien); await hangLuuTin; }
  choTraLoi[phien]?.xong?.();
  const hien = phien === soPhien || (!!idPhien[phien] && idPhien[phien] === hoiThoaiId);
  if (hien) {
    dangNapHoiThoai = !!d.hoi_thoai || phien !== soPhien;
    try { await hienTin(tin); } finally { dangNapHoiThoai = false; }
    const ghiChu = [d.model_du_phong ? dich("Câu này trả lời bằng model dự phòng.") : "", d.suy_nghi_hoan ? dich("Lần này chưa suy nghĩ kỹ được, không trừ lượt.") : ""].filter(Boolean).join(" ");
    const b = ghiChu && [...document.querySelectorAll(".bong.bot")].pop();
    if (b) { b.classList.add("tra-loi-nhe"); b.dataset.nhe = ghiChu; }
  }
  if (d.hoi_thoai || !hien) veGanDay();
  return hien;
}
function hoiMoi(nguon) {
  soPhien++; hoiThoaiId = null; luuTinChat.nguon = typeof nguon === "string" ? nguon : null;
  $("khung").innerHTML = KHUNG_DAU; $("goi-y").hidden = false;
  moTab("noi"); veGanDay(false);
}
async function moHoiThoaiCu(id) {
  const d = await api("/api/hoi-thoai/" + id).catch((e) => (alert(e.message), null));
  if (!d) return;
  $("khung").innerHTML = "";
  dangNapHoiThoai = true;
  try { for (const t of d.tin) bong(t.chu, t.vai === "toi" ? "toi" : "bot"); } finally { dangNapHoiThoai = false; }
  soPhien++; idPhien[soPhien] = hoiThoaiId = d.id; luuTinChat.nguon = null; moTab("noi"); veGanDay(false);
  for (const p in choTraLoi) if (idPhien[p] === d.id) { choTraLoi[p]?.xong?.(); choTraLoi[p] = dangNghi(); }
}
async function xoaHoiThoai(id) {
  if (!await hoi(dich("Xoá cuộc trò chuyện này? Không khôi phục được."), dich("Xoá"))) return;
  await api("/api/hoi-thoai/" + id, { method: "DELETE" }).catch(() => {});
  if (hoiThoaiId === id) hoiMoi();
  veGanDay();
}
async function veGanDay(taiLai = true) {
  const o = $("ben-gan"); if (!o || DEMO || !ma) return;
  if (taiLai || !veGanDay.ds) veGanDay.ds = (await api("/api/hoi-thoai").catch(() => null))?.ds ?? [];
  const homNay = ngayVNHomNay(), homQua = new Date(new Date(homNay + "T00:00:00Z").getTime() - 864e5).toISOString().slice(0, 10);
  const nhan = (n) => n === homNay ? dich("Hôm nay") : n === homQua ? dich("Hôm qua") : laEN ? ngayEN(n + " 00:00", false) : `${n.slice(8, 10)}/${n.slice(5, 7)}`;
  let cu = "", h = "";
  for (const t of veGanDay.ds) {
    const n = String(t.luc_cuoi ?? "").slice(0, 10);
    if (n !== cu) { cu = n; h += `<h4>${an(nhan(n))}</h4>`; }
    h += `<div class="ben-gan-dong${t.id === hoiThoaiId ? " chon" : ""}"><button data-goi="moHoiThoaiCu" data-a0="${t.id}" title="${an(t.tieu_de)}">${an(boEmoji(t.tieu_de || "") || dich("Cuộc trò chuyện"))}</button><button class="xoa" data-goi="xoaHoiThoai" data-a0="${t.id}" aria-label="${dich("Xoá")}">×</button></div>`;
  }
  o.innerHTML = h || `<p class="ben-gan-trong">${dich("Chưa có cuộc trò chuyện. Bấm Hỏi Relic để bắt đầu.")}</p>`;
}
function bong(chu, ai) {
  if (ai === "toi" || ai === "bot") luuTinChat(ai, chu);
  $("goi-y").hidden = true; $("chao-dau")?.remove(); const b = document.createElement("div"); b.className = "bong " + ai;
  if (ai === "bot") chu = dich(String(chu)).replace(/\p{Extended_Pictographic}️?\s?/gu, "");
  const p = String(chu).split(/\[#(\d+)(?:@(\d+):(\d+))?\]/);
  for (let i = 0; i < p.length; i += 4) {
    p[i] && p[i].split(/\*\*(.+?)\*\*/).forEach((c, k) => { if (!c) return; if (k % 2) { const d = document.createElement("strong"); d.textContent = c; b.append(d); } else b.append(c); });
    if (i + 1 >= p.length) break;
    const id = Number(p[i + 1]), giay = p[i + 2] == null ? null : Number(p[i + 2]) * 60 + Number(p[i + 3]);
    const n = document.createElement("button"); n.className = "nguon";
    n.textContent = giay == null ? "#" + id : `#${id} · ${p[i + 2]}:${p[i + 3]}`;
    n.title = "Mở bản ghi #" + id; n.onclick = () => moBanGhi(id);
    b.append(n);
    if (giay != null) {
      const g = document.createElement("button"); g.className = "nguon"; g.textContent = "▶";
      g.setAttribute("aria-label", laEN ? `Play recording #${id} from ${p[i + 2]}:${p[i + 3]}` : `Nghe lại bản ghi #${id} từ ${p[i + 2]}:${p[i + 3]}`); g.onclick = () => ngheGoc(g, id, giay);
      b.append(g);
    }
  }
  $("khung").append(b); b.scrollIntoView({ behavior: "smooth", block: "end" });
  return b;
}
function hienChoHuy(d) {
  if (!d?.cho_huy || !d.ma_huy) return;
  const b = document.createElement("div"), chu = document.createElement("span"), huy = document.createElement("button"), ngay = document.createElement("button");
  b.className = "bong bot cho-huy"; huy.className = ngay.className = "nut phu nho"; huy.type = ngay.type = "button";
  huy.textContent = dich("Huỷ"); ngay.textContent = dich("Xử lý ngay");
  let con = Number(d.cho_huy) || 60;
  const ve = () => { chu.textContent = laEN ? `Long recording (about ${d.phut} min). Relic starts processing in ${con}s. Recorded by mistake? Tap Cancel.` : `Bản ghi dài khoảng ${d.phut} phút. Relic bắt đầu xử lý sau ${con} giây. Ghi nhầm thì bấm Huỷ.`; };
  const dem = setInterval(() => { if (--con <= 0) xong(dich("Relic đang chép lời bản ghi này, xong sẽ hiện ở tab Bản ghi.")); else ve(); }, 1000);
  const xong = (t) => { clearInterval(dem); huy.remove(); ngay.remove(); chu.textContent = t; };
  huy.onclick = async () => {
    huy.disabled = ngay.disabled = true;
    try {
      await guiJSON("/api/ghi-am/huy", { ma_huy: d.ma_huy });
      nho.dat("relic_dang_xu_ly", JSON.stringify(dangXuLy().filter((x) => !d.ban_gui_id || x.ban_gui_id !== d.ban_gui_id)));
      xong(dich("Đã huỷ bản ghi. Không trừ phút, không tốn gì.")); taiTongQuan();
    } catch (e) { xong(dich(e.message || "Relic đã bắt đầu xử lý bản ghi này rồi.")); }
  };
  ngay.onclick = async () => {
    huy.disabled = ngay.disabled = true;
    try { await guiJSON("/api/ghi-am/xu-ly-ngay", { ma_huy: d.ma_huy }); xong(dich("Relic đang chép lời bản ghi này, xong sẽ hiện ở tab Bản ghi.")); }
    catch (e) { xong(dich(e.message || "Relic đã bắt đầu xử lý bản ghi này rồi.")); }
  };
  ve(); b.append(chu, " ", huy, " ", ngay);
  $("goi-y").hidden = true; $("khung").append(b); b.scrollIntoView({ behavior: "smooth", block: "end" });
}
const trangThai = (s) => $("trang-thai").textContent = s;

const TEN_CHE_DO = { relic: "Relic", "suy-nghi": "Suy nghĩ kỹ", "rieng-claude": "Claude của bạn", "rieng-gpt": "GPT của bạn" };
let cheDoTraLoi = /^rieng-/.test(nho.lay("relic_che_do") ?? "") ? nho.lay("relic_che_do") : "relic";
let suyNghiBat = nho.lay("relic_suy_nghi") === "1";
const suyNghiCon = () => { const s = duLieu?.su_dung?.suy_nghi; return s && Number.isFinite(s.toi_da) ? { con: Math.max(0, s.toi_da - (s.da ?? 0)), toi_da: s.toi_da } : null; };
const suyNghiDung = () => !!quyenGoi?.che_do_cao && duLieu?.co_model_manh !== false;
const VONG_XANH = '<circle cx="7" cy="8" r="5.5" fill="none" stroke="#3B6BFF" stroke-width="2.5"/>', GACH = '<rect x="15" y="7" width="6" height="2" rx="1" fill="#2BD46B"/>', VONG_CAM = '<circle cx="29" cy="8" r="5.5" fill="none" stroke="#FF8A1F" stroke-width="2.5"/>';
const LOGO_CHE_DO = {
  nhanh: ['0 0 36 16', '<path d="M3 4.5h8M1 8h10M3 11.5h8" stroke="#3B6BFF" stroke-width="2.2" stroke-linecap="round"/>' + GACH + VONG_CAM],
  "binh-thuong": ['0 0 36 16', VONG_XANH + GACH + VONG_CAM],
  "suy-nghi": ['0 0 46 16', VONG_XANH + GACH + VONG_CAM + '<path d="M38.2 5.2a2.8 2.8 0 1 1 3.9 2.6c-.8.4-1.3 1-1.3 1.9v.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><circle cx="40.8" cy="13.6" r="1.15" fill="currentColor"/>'],
};
const logoMuc = (m) => { const [vb, ve] = LOGO_CHE_DO[m] ?? LOGO_CHE_DO["binh-thuong"]; return `<svg class="logo-muc${vb === "0 0 46 16" ? " rong" : ""}" viewBox="${vb}" aria-hidden="true">${ve}</svg>`; };
const MUC_MAC_DINH = { nhanh: { ten: "Nhanh", ten_en: "Fast", cau: "Trả lời ngay, hợp câu ngắn", cau_en: "Answers right away, for short questions", can_cao: false, luot: "ai" }, binh_thuong: { ten: "Bình thường", ten_en: "Standard", cau: "Hợp hầu hết câu hỏi", cau_en: "Right for most questions", can_cao: true, luot: "ai" }, suy_nghi: { ten: "Suy nghĩ kỹ", ten_en: "Think deeper", cau: "Chậm hơn, để viết, phân tích, so sánh", cau_en: "Slower, for writing, analysis, comparisons", can_cao: true, luot: "suy_nghi" } };
const dsMuc = () => duLieu?.che_do_tra_loi?.ds ?? MUC_MAC_DINH;
const tenMuc = (k) => { const m = dsMuc()[k]; return laEN ? m.ten_en : m.ten; };
let mucChon = null;
const mucDaChon = () => mucChon ?? duLieu?.che_do_tra_loi?.luu ?? (quyenGoi?.che_do_cao ? "binh_thuong" : "nhanh");
const hetSuyNghi = () => { const c = suyNghiCon(); return !!c && c.con <= 0; };
const mucKhoa = (k) => (dsMuc()[k]?.can_cao && !quyenGoi?.che_do_cao) || (k === "suy_nghi" && hetSuyNghi());
const mucHieuLuc = () => { const k = mucDaChon(); if (!mucKhoa(k)) return k; return quyenGoi?.che_do_cao ? "binh_thuong" : "nhanh"; };
function conLuot(k) {
  const c = dsMuc()[k]?.luot === "suy_nghi" ? suyNghiCon() : (() => { const s = duLieu?.su_dung?.ai; return s && Number.isFinite(s.toi_da) ? { con: Math.max(0, s.toi_da - (s.da ?? 0)), toi_da: s.toi_da } : null; })();
  return c ? (laEN ? `${c.con}/${c.toi_da} left this week` : `còn ${c.con}/${c.toi_da} tuần này`) : "";
}
function veNutModel() {
  const o = $("phan-doan"); if (!o) return;
  const chon = mucDaChon(), hl = mucHieuLuc(), rieng = cheDoTraLoi.startsWith("rieng-");
  o.innerHTML = Object.keys(dsMuc()).map((k) => `<button type="button" role="radio" data-muc="${k}" aria-checked="${!rieng && k === hl}" tabindex="${!rieng && k === hl ? 0 : -1}"${mucKhoa(k) ? ' aria-disabled="true"' : ""}>${an(tenMuc(k))}</button>`).join("");
  $("dung-ai-rieng").textContent = rieng ? (laEN ? `Your ${cheDoTraLoi === "rieng-claude" ? "Claude" : "GPT"}` : `${cheDoTraLoi === "rieng-claude" ? "Claude" : "GPT"} của bạn`) : dich("Dùng AI của bạn");
  const d = $("dong-che-do"), m = dsMuc()[hl];
  if (rieng) d.textContent = laEN ? "Answering with your own key. Relic credits are not used." : "Đang trả lời bằng key của bạn, không trừ lượt Relic.";
  else if (chon === "suy_nghi" && hetSuyNghi()) d.innerHTML = laEN ? `Used all ${suyNghiCon().toi_da} Think deeper turns this week. Back at 3 PM Sunday. Using <b>${an(tenMuc(hl))}</b> for now.` : `Đã dùng hết ${suyNghiCon().toi_da} lần Suy nghĩ kỹ tuần này, có lại 15h Chủ nhật. Đang dùng <b>${an(tenMuc(hl))}</b>.`;
  else if (hl !== "nhanh" && duLieu?.co_model_manh === false) d.textContent = laEN ? `${tenMuc(hl)} is resting right now. Relic answers this one with Fast${hl === "suy_nghi" ? " and uses no Think deeper turn" : ""}.` : `${tenMuc(hl)} đang tạm nghỉ. Câu này Relic trả lời bằng Nhanh${hl === "suy_nghi" ? ", không trừ lượt Suy nghĩ kỹ" : ""}.`;
  else d.innerHTML = [`<b>${an(tenMuc(hl))}</b>`, an(laEN ? m.cau_en : m.cau), an(conLuot(hl))].filter(Boolean).join(" · ");
}
veNutModel();
function chonMucTraLoi(k) {
  if (!dsMuc()[k] || mucKhoa(k)) return;
  mucChon = k; cheDoTraLoi = "relic"; nho.dat("relic_che_do", "relic"); veNutModel();
  if (!DEMO && ma) guiJSON("/api/che-do-tra-loi", { che_do: k }).catch(() => {});
}
document.addEventListener("click", (e) => { const b = e.target.closest?.("#phan-doan [data-muc]"); if (b) { chonMucTraLoi(b.dataset.muc); $("phan-doan").querySelector(`[data-muc="${mucHieuLuc()}"]`)?.focus(); } });
document.addEventListener("keydown", (e) => {
  if (!e.target.closest?.("#phan-doan") || !["ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown"].includes(e.key)) return;
  e.preventDefault();
  const ds = Object.keys(dsMuc()).filter((k) => !mucKhoa(k)), i = ds.indexOf(mucHieuLuc()), buoc = e.key === "ArrowLeft" || e.key === "ArrowUp" ? -1 : 1;
  chonMucTraLoi(ds[(i + buoc + ds.length) % ds.length]); $("phan-doan").querySelector(`[data-muc="${mucHieuLuc()}"]`)?.focus();
});
function moAIRieng() { moChoNay("cai:ai"); }
function moModel() {}
const cheDoGui = () => cheDoTraLoi.startsWith("rieng-") ? cheDoTraLoi : { nhanh: "nhanh", binh_thuong: "binh-thuong", suy_nghi: "suy-nghi" }[mucHieuLuc()];
function chonModel(m) { if (m !== "relic" && !moCheDo(m)) return; cheDoTraLoi = m; nho.dat("relic_che_do", m); veNutModel(); }
let dungCho = null;
const LA_LENH_VIEC = /(?<![\p{L}])(?:nhắc|remind|reminder|ghi việc|thêm việc|việc cần làm|add (?:a |new )?(?:task|to-?do)|task:|to-?do)(?![\p{L}])/iu;
function dongNhap(chu) {
  const b = document.createElement("div"); b.className = "dong-nhap dang-doc"; b.setAttribute("role", "status");
  b.innerHTML = '<i class="o" aria-hidden="true"></i><div><b></b><small></small></div>';
  b.querySelector("b").textContent = chu; b.querySelector("small").textContent = dich("Relic đang đọc ngày giờ…");
  $("khung").append(b); b.scrollIntoView({ block: "end", behavior: "smooth" });
  return b;
}
function dienNhap(b, d, chu, loi) {
  if (!b?.isConnected) return;
  const v = d?.viec_moi?.[0], nho = b.querySelector("small");
  b.classList.remove("dang-doc");
  if (v) {
    b.querySelector("b").textContent = v.chu;
    nho.innerHTML = v.luc ? `<span class="cv-gio">${v.luc.slice(0, 10) === ngayVNHomNay() ? v.luc.slice(11, 16) : lucMay(v.luc)}</span>` : "";
    nho.hidden = !v.luc; taiTongQuan().catch(() => {}); return;
  }
  if (!loi && !d?.nhap_id) return b.remove();
  b.classList.add("loi");
  nho.textContent = dich(d?.nhap_id ? "Relic chưa đọc được ngày giờ. Việc vẫn được giữ trong Action." : "Chưa gửi được. Bấm Thử lại.");
  const n = document.createElement("button"); n.type = "button"; n.className = "nut phu nho"; n.textContent = dich("Thử lại");
  n.onclick = () => { b.remove(); guiChu(chu, d?.nhap_id); };
  b.querySelector("div").append(n);
  if (d?.nhap_id) taiTongQuan().catch(() => {});
}
function veNutGui() {
  const n = $("nut-gui"); if (!n) return;
  const dung = !!dungCho && !$("o-go").value.trim();
  n.classList.toggle("dang-cho", dung);
  n.setAttribute("aria-label", dich(dung ? "Dừng" : "Gửi")); n.title = dich(dung ? "Dừng" : "Gửi");
}
$("o-go")?.addEventListener("input", veNutGui);
async function guiChu(chu, nhapId) {
  if (!chu.trim()) return;
  nho.dat("relic_da_hoi", "1");
  if (!ma) return $("vao").hidden = false;
  const phien = soPhien, luuCau = !nhapId && !DEMO && !!ma && !!idPhien[phien];
  if (!nhapId) { dangNapHoiThoai = luuCau; try { bong(chu, "toi"); } finally { dangNapHoiThoai = false; } if (luuCau) luuTinChat.lucCuoi = Date.now(); }
  const nhap = LA_LENH_VIEC.test(chu) && !/[?？]/.test(chu) && !/(?<![\p{L}])(?:đừng|không cần|chưa cần|khỏi|thôi không|không muốn|don't|do not|no need|never mind|stop)(?![\p{L}])/iu.test(chu.replace(/(?:đừng|don't)\s+(?:quên|forget)/giu, "")) ? dongNhap(chu.trim()) : null;
  const mg = maGui(), nghi = dangNghi(mg); choTraLoi[phien] = true;
  const dk = dungCho = new AbortController(); veNutGui();
  const henHet = setTimeout(() => { dk.hetGio = true; dk.abort(); }, 90000);
  try {
    if (luuTinChat.cho) await hangLuuTin;
    const d = await api("/api/noi", { method: "POST", signal: dk.signal, headers: { "Content-Type": "application/json", "X-Ma-Gui": mg, "X-Che-Do": cheDoGui(), ...(nhapId ? { "X-Nhap": String(nhapId) } : {}), ...luuPhien(phien) }, body: JSON.stringify({ chu, ...(luuCau ? { luu_cau: true } : {}) }) });
    nghi.xong();
    dienNhap(nhap, d, chu);
    await traLoiVe(phien, d);
    if (d?.tin?.some?.((t) => t.thu_lai) && phien === soPhien) { const bb = [...document.querySelectorAll("#khung .bong.bot")].at(-1); if (bb) { const n = document.createElement("button"); n.type = "button"; n.className = "nut phu nho"; n.textContent = dich("Thử lại"); n.onclick = () => { n.remove(); guiChu(chu); }; bb.append(n); } }
  }
  catch (e) {
    nghi.xong(); choTraLoi[phien]?.xong?.();
    if (e.name === "AbortError" && dk.hetGio) { nhap?.remove(); if (phien === soPhien) { bong(dich("Relic chưa trả lời kịp câu này. Câu hỏi vẫn còn trong ô, bấm Gửi để thử lại."), "bot"); if (!$("o-go").value) $("o-go").value = chu; } return; }
    if (e.name === "AbortError") nhap?.remove(); else dienNhap(nhap, e.du, chu, true);
    if (phien !== soPhien || e.name === "AbortError") return;
    bongLoi(e);
    if (e instanceof TypeError && !$("o-go").value) $("o-go").value = chu;
  }
  finally { clearTimeout(henHet); delete choTraLoi[phien]; if (dungCho === dk) dungCho = null; veNutGui(); }
}
function chuTienDo(d) {
  if (d?.buoc === "doc") { const t = (duLieu?.banGhi ?? []).find((b) => b.id === d.ban_ghi)?.tieu_de; return t ? `${dich("Relic đang đọc")} «${t}»` : dich("Relic đang đọc bản ghi"); }
  return { hieu: dich("Relic đang hiểu câu hỏi"), tim: dich("Relic đang tìm trong bản ghi"), viet: dich("Relic đang viết câu trả lời") }[d?.buoc] ?? null;
}
function dangNghi(mg) {
  matRelic.dat("lam");
  const b = document.createElement("div"); b.className = "bong bot dang-nghi"; b.setAttribute("role", "status");
  const chu = document.createElement("span"); chu.textContent = dich("Relic đang suy nghĩ, bạn đợi xíu nha");
  const giay = document.createElement("small"); giay.className = "nghi-giay"; giay.setAttribute("aria-hidden", "true");
  b.innerHTML = '<span class="nghi-cham" aria-hidden="true"><i></i><i></i><i></i></span>'; b.append(chu, giay);
  $("khung").append(b); b.scrollIntoView({ block: "end", behavior: "smooth" });
  const batDau = Date.now();
  const dem = setInterval(() => { const s = Math.round((Date.now() - batDau) / 1000); if (s >= 2) giay.textContent = laEN ? `${s}s` : `${s} giây`; }, 1000);
  const t1 = setTimeout(() => chu.textContent = dich("Relic đang xem lại bản ghi và việc của bạn"), 4000);
  const t2 = setTimeout(() => chu.textContent = dich("Sắp xong rồi, thêm chút nữa nha"), 10000);
  const t3 = setTimeout(() => chu.textContent = dich("Câu này cần đọc nhiều, Relic vẫn đang làm"), 25000);
  let hoi = null;
  if (mg && !DEMO && ma) hoi = setInterval(async () => { const c = chuTienDo(await api(`/api/tien-do?ma=${encodeURIComponent(mg)}`).catch(() => null)); if (c) { clearTimeout(t1); clearTimeout(t2); clearTimeout(t3); chu.textContent = c; } }, 800);
  return { xong: () => { clearTimeout(t1); clearTimeout(t2); clearTimeout(t3); clearInterval(dem); clearInterval(hoi); b.remove(); matRelic.dat(""); matRelic.mot("gat"); } };
}

let dangDoc = null;
function hienTin(tin) {
  for (const t of tin) {
    if (t.chu?.startsWith("🎤 Mình nghe:")) bong(t.chu.replace(/^🎤 Mình nghe: "|"$/g, ""), "toi");
    else if (t.chu) { bong(dichTin(t.chu), "bot"); if (t.nhac_moi) nutLapNhac(t.nhac_moi); if (Array.isArray(t.lua_chon) && t.lua_chon.length) nutHoiLai(t); nutViecNgoai(t); }
  }
  return Promise.resolve();
}

let ctxAm = null;
function moAm() {
  ctxAm ??= new (window.AudioContext || window.webkitAudioContext)();
  ctxAm.resume?.();
}
async function guiAm(am, laLenh, im, them = {}) {
  trangThai("Relic đang nghĩ…");
  const phien = soPhien;
  try {
    if (!laLenh) await hangLuuTin;
    const maLenh = laLenh ? them.maLenh ?? (crypto.randomUUID?.() ?? Date.now() + "-" + Math.random().toString(36).slice(2)) : null;
    const goi = () => fetch(laLenh ? "/api/tac-vu" : "/api/noi", { method: "POST", headers: { "X-Khoa": ma, "X-Che-Do": cheDoGui(), "Content-Type": am.type || "audio/webm", ...dauThe(them.maThe, them.quaDay), ...(laLenh ? { "X-Command-Id": maLenh } : {}), ...(im || them.tuThe ? { "X-Nguon": "may" } : {}), ...(them.lucGhi ? { "X-Luc-Ghi": String(them.lucGhi) } : {}), ...(laLenh ? {} : luuPhien(phien)) }, body: am });
    let r;
    try { r = await goi(); } catch {
      if (!laLenh) throw new Error("Lỗi mạng");
      try { r = await goi(); } catch { await luuLenhCho(maLenh, am); trangThai(""); return false; }
    }
    const d = await r.json();
    if (!r.ok) { xuLyTheBiChan(d); throw new Error(d.loi); }
    trangThai("Relic đang trả lời…");
    if (laLenh) navigator.vibrate?.(d.tac_vu?.trang_thai === "SUCCEEDED" ? [40, 60, 40] : d.tac_vu?.trang_thai === "NEEDS_INPUT" ? [40, 80, 160] : 200);
    const hien = await traLoiVe(phien, laLenh ? { tin: d.tac_vu.tin } : d);
    if (laLenh && hien && d.tac_vu?.hoan_tac) nutHoanTac(d.tac_vu.id);
    if (laLenh && document.hidden && "Notification" in window && Notification.permission === "granted") {
      const tom = (d.tac_vu?.tin ?? []).map((t) => t.chu).filter((c) => c && !c.startsWith("🎤")).map(dichTin).join("\n").slice(0, 180);
      if (tom) try { new Notification("Relic", { body: tom, icon: "/app/icon-192.png", tag: "lenh-" + d.tac_vu.id }); } catch {}
    }
    if (laLenh && d.tac_vu?.tao?.length) deXuatLich(d.tac_vu.tao);
    if (laLenh) veViecVuaNho();
    trangThai("");
    return true;
  } catch (e) { if (phien === soPhien) bongLoi(e); trangThai(""); return false; }
}

document.addEventListener("click", (e) => { const m = document.querySelector(".ben-menu"); if (m && !m.hidden && !e.target.closest(".ben-hai .ghi, .ben-menu")) m.hidden = true; });
moTab("home");


const BAM = {
  b1: function (event) { moTab('cai') },
  b4: function (event) { const m = this.parentElement.querySelector(".ben-menu"); if (m) m.hidden = !m.hidden; },
  b7: function (event) { locBen('') },
  b8: function (event) { locBen('rac') },
  b9: function (event) { moTab('goi') },
  b11: function (event) { location.href='/app/' + (maCho.lay() ? '#ma=' + encodeURIComponent(maCho.lay()) : '') },
  b14: function (event) { const o=$('vao-mk'), hien=o.type==='password'; o.type=hien?'text':'password'; this.textContent=hien?'Ẩn':'Hiện'; this.setAttribute('aria-pressed', hien); this.setAttribute('aria-label', hien?'Ẩn mật khẩu':'Hiện mật khẩu') },
  b15: function (event) { xemThu() },
  b16: function (event) { quenMatKhau() },
  b18: function (event) { maCho.dat(this.value.trim()) },
  b22: function (event) { ganNutAction() },
  b23: function (event) { anMoiAction() },
  b24: function (event) { moModel() },
  b27: function (event) { guiChu(this.textContent) },
  b33: function (event) { event.preventDefault(); if (dungCho && !this.chu.value.trim()) return dungCho.abort(); guiChu(this.chu.value); this.chu.value=''; veNutGui(); },
  b34: function (event) { doiLoc() },
  b35: function (event) { xuatExcel('ban-ghi') },
  b37: function (event) { veFiles() },
  b38: function (event) { moForm('loi-hua') },
  b39: function (event) { xuatExcel('loi-hua') },
  b40: function (event) { xuatExcel('viec') },
  b41: function (event) { moForm('nhac') },
  b42: function (event) { moForm('lich') },
  b43: function (event) { batThongBao() },
  b44: function (event) { moForm('giao-dich') },
  b45: function (event) { moFormTaiChinh() },
  b46: function (event) { xuatExcel('giao-dich') },
  b47: function (event) { this.select() },
  b48: function (event) { chiaSeGT(this) },
  b49: function (event) { moTab('lich') },
  b50: function (event) { moTab('lich') },
  b52: function (event) { moTab('mau') },
  b53: function (event) { doiKenh('day', this.checked) },
  b54: function (event) { doiKenh('email', this.checked) },
  tiTimQuanh: function () { doiTienIch(this, 'tim_quanh') },
  tiNhanTien: function () { doiTienIch(this, 'nhan_tien') },
  b55: function (event) { moForm('doi-mk') },
  b56: function (event) { dangXuatHet() },
  b57: function (event) { moForm(duLieu.taiKhoan.co_mat_khau ? 'xoa-tk' : 'xoa-tk-gg') },
  b58: function (event) { taoLinkLich() },
  b59: function (event) { navigator.clipboard?.writeText($('link-lich-o').value); this.textContent='Đã chép' },
  b60: function (event) { luuCaiDat() },
  b61: function (event) { guiGopY() },
  b62: function (event) { taoNhomMoi() },
  b63: function (event) { taoLinkAI() },
  b64: function (event) { navigator.clipboard?.writeText($('link-ai-o').value); this.textContent='Đã chép' },
  b65: function (event) { location.href='shortcuts://' },
  b66: function (event) { saoChep(location.origin + '/api/action', this) },
  b67: function (event) { saoChep(ma, this) },
  b68: function (event) { doiNhatKy(this.value) },
  b69: function (event) { ketNoiMay() },
  b70: function (event) { themMay() },
  b71: function (event) { moHuongDan() },
  b72: function (event) { dangXuat() },
  b74: function (event) { doiKenh('xong_ban_ghi', this.checked) },
};

const thamSo = (el) => { const a = []; for (let i = 0; el.hasAttribute(`data-a${i}`); i++) { const v = el.getAttribute(`data-a${i}`);
  a.push(v === "$this" ? el : v === "$value" ? el.value : v === "$checked" ? el.checked : v.startsWith("$ds:") ? el.dataset[v.slice(4)] : v === "true" ? true : v === "false" ? false : /^-?\d+(\.\d+)?$/.test(v) ? Number(v) : v); } return a; };
for (const loai of ["click", "submit", "input", "change", "keydown"]) document.addEventListener(loai, (ev) => {
  const co = ev.target.closest?.(`[data-on-${loai}]`); if (co) BAM[co.getAttribute(`data-on-${loai}`)]?.call(co, ev);
  const goi = ev.target.closest?.(loai === "click" ? "[data-goi]" : `[data-goi-${loai}]`); if (!goi) return;
  if (goi.dataset.dung) ev.stopPropagation();
  const tenHam = goi.getAttribute(loai === "click" ? "data-goi" : `data-goi-${loai}`); if (DEM_GOI[tenHam]) demDung(DEM_GOI[tenHam]);
  const ham = window[tenHam]; if (typeof ham === "function") { if (loai === "submit") { ev.preventDefault(); ham(...thamSo(goi), ev); } else ham(...thamSo(goi)); }
});
function chonHet(el) { el.select(); }
function chonNhomMau(n) { nhomMau = n; veMau(duLieu); }
function doiSoDo(el) { const t = el.closest(".the"); t.querySelector("pre").hidden ^= 1; t.querySelector(".so-do").hidden ^= 1; }

function moBen(mo) {
  document.documentElement.classList.toggle("mo-ben", mo);
  $("man-ben").hidden = !mo; $("nut-menu-app").setAttribute("aria-expanded", mo);
}
$("nut-menu-app").addEventListener("click", () => moBen(!document.documentElement.classList.contains("mo-ben")));
$("man-ben").addEventListener("click", () => moBen(false));
addEventListener("keydown", (e) => { if (e.key === "Escape") moBen(false); });
$("ben").addEventListener("click", (e) => { if (e.target.closest("[data-tab], .ben-bg summary span, .ben-bg nav button, .ben-goi button, .ben-menu button")) moBen(false); });

function datNangCao(bat) {
  document.documentElement.classList.toggle("nang-cao", bat); $("bat-nang-cao").checked = bat; nho.dat("relic_nang_cao", bat ? "1" : "0");
}
$("bat-nang-cao").addEventListener("change", (e) => datNangCao(e.target.checked));
datNangCao(nho.lay("relic_nang_cao") === "1");

const HD_SAN = [
  ["Ghi cuộc họp thế nào?", "1. Khi bắt đầu họp, bấm nút ghi trên thẻ Relic.\n2. Họp xong bấm nút ghi lần nữa để dừng.\n3. Cắm thẻ vào máy tính hoặc kết nối Bluetooth, bản ghi tự gửi lên.\n4. Vài phút sau biên bản nằm trong Bản ghi: tóm tắt, ý chính, việc cần làm.\nRelic chỉ nhận bản ghi từ thẻ Relic, không nhận file ghi âm từ nơi khác.", "noi"],
  ["Nút Action dùng ra sao?", "Trên thẻ Relic: bấm nút ghi, nói MỘT CÂU dưới 20 giây, bấm nút ghi lần nữa để lưu. Bản ghi ngắn như vậy Relic coi là lệnh và làm ngay khi thẻ kết nối. Ví dụ:\n• \"Mai 9 giờ nhắc mình gọi khách\"\n• \"Ghi việc: thứ 6 gửi file thiết kế\"\n• \"Soạn email xin dời lịch họp\"\n• \"Sáng nào cũng 7 giờ nhắc uống thuốc\" (nhắc lặp, gói Pro)\n• \"Mai 7 rưỡi họp đối tác, 9 giờ qua văn phòng\" (nhiều nhắc một lần)\n• \"Dời nhắc cắt tóc sang 5 giờ chiều\", \"huỷ cái vừa đặt\"\n• \"Thứ 6 nhà cung cấp gửi báo giá\" (việc người khác hứa)\n• \"Gửi hợp đồng xong rồi\" (gạch việc)\n• \"Tuần trước chốt giá bao nhiêu?\" (hỏi lại bản ghi)\nKhông cần giờ chính xác: chiều là 15:00, sáng là 8:00, chỉ có ngày thì 9:00. Kết quả hiện ở ô Việc vừa nhờ Relic trong Action. Mất mạng thì lệnh được giữ lại, có mạng bạn chọn Gửi hoặc Bỏ.", "home"],
  ["Ghi cuộc gọi thế nào?", "1. Gạt công tắc trên thẻ LÊN.\n2. Áp thẻ vào lưng điện thoại.\n3. Bấm nút ghi rồi gọi bình thường.\n4. Gọi xong bấm nút ghi lần nữa để lưu.\nKhông cần kết nối Bluetooth: thẻ thu bằng micro xương và tự giữ file. Khi thẻ kết nối hoặc cắm dây, Relic lấy về làm biên bản. Bản ghi cuộc gọi luôn thành biên bản, dù ngắn. Ghi họp thì gạt công tắc XUỐNG.", "ghi"],
  ["Quản lý việc và nhắc thế nào?", "1. Vào Action: việc và lời nhắc chung một danh sách, xếp theo hạn.\n2. Thêm việc: nói với Relic, vd \"ghi việc: thứ 6 gửi báo giá cho xưởng\", hoặc bấm + Thêm việc.\n3. Trong bản ghi, mục Việc cần làm có nút + Công việc để đưa việc vào danh sách.\n4. Xong việc bấm vào ô tròn; mở việc ra để dời +1 giờ, sang mai, sửa, hoặc bấm Hỏi Relic về việc đó.", "home"],
  ["Hỏi lại cuộc họp cũ", "Vào Hỏi Relic và hỏi tự nhiên, vd \"tuần trước họp với nhà cung cấp chốt giá bao nhiêu?\". Câu trả lời có số [#12] là nguồn, bấm vào để mở đúng bản ghi.", "noi"],
  ["Chia sẻ biên bản", "1. Mở một bản ghi trong Bản ghi.\n2. Mở mục Chia sẻ, dịch, xuất file ở cuối biên bản, bấm Tạo link rồi gửi cho người khác.\nNgười nhận chỉ xem tóm tắt, ý chính, việc đề xuất (không có lời chép, âm thanh). Link hết hạn sau 30 ngày, bấm Tắt mọi link để thu hồi.", "ghi"],
  ["Đưa việc lên Google Calendar", "1. Hồ sơ > Lịch > Tạo link lịch, bấm Chép link.\n2. Trên máy tính mở Google Calendar > Lịch khác (+) > Từ URL > dán link.\nViệc có hạn và lời nhắc sẽ tự hiện; Google cập nhật vài giờ một lần.", "cai:lich"],
  ["Nhận thông báo nhắc việc", "Vào Hồ sơ > Thông báo. Trên điện thoại, cho phép thông báo khi Relic hỏi. Trên máy tính, bấm Bật thông báo trên máy này. iPhone dùng bản web: mở Relic bằng Safari > Chia sẻ > Thêm vào Màn hình chính, mở từ đó rồi bật thông báo.", "cai:thong-bao"],
  ["Làm việc theo nhóm", "1. Bật Công cụ nâng cao ở Hồ sơ > Thông tin, rồi mở Nhóm > Tạo nhóm.\n2. Mời bằng email hoặc gửi link mời.\n3. Mở bản ghi, chọn Chia sẻ cho nhóm. Người ghi tự chọn từng bản ghi để chia sẻ.", "cai:nhom"],
  ["Mời bạn được thêm phút", "Hồ sơ > Thông tin > Mời bạn dùng Relic > Gửi link mời. Mỗi người đăng ký qua link: cả hai được thêm 60 phút ghi âm mỗi tháng (bạn được tối đa 600 phút).", "cai:thong-tin"],
  ["Ghi được bao lâu?", "Gói Chủ thẻ ghi tối đa 1 tiếng mỗi lần, Pro 2 tiếng, Ultra 5 tiếng. Thẻ giữ bản ghi trong bộ nhớ của thẻ, mất mạng cũng không mất. Cắm dây hoặc nối thẻ là bản ghi gửi lên; bản dài được chia nhỏ khi gửi, Relic chép hết lời rồi mới tóm tắt cả buổi.", "ghi"],
  ["Bản ghi xử lý lỗi thì sao?", "File âm thanh vẫn được giữ. Mở bản ghi đó và bấm Xử lý lại, Relic chạy lại đúng bước bị lỗi, không phải ghi lại.", "ghi"],
  ["Nghe lại câu gốc", "Bấm ▶ cạnh nguồn [#12] trong câu trả lời hoặc trong biên bản để nghe đúng đoạn đó. Nghe lại cùng bản ghi trong ngày không tính thêm lượt. Gói Chủ thẻ có 300 lượt nghe lại mỗi tháng.", "noi"],
  ["Relic nhớ gì về mình?", "Hồ sơ > Trí nhớ có đủ những gì Relic giữ về bạn: điều Relic nhớ từ bản ghi, người quen, và điều Relic đã học khi bạn sửa hoặc bỏ một đề xuất. Chỉ bạn thấy. Xoá từng mục, hoặc Xoá hết.", "cai:tri-nho"],
  ["iPhone không thấy thẻ", "iPhone chưa nối thẻ trực tiếp được. Lấy bản ghi bằng máy tính: mở Relic trên Chrome hoặc Edge, cắm dây hoặc bấm Kết nối thẻ. Bản ghi và việc sẽ hiện trên iPhone. Việc, biên bản và Hỏi Relic trên iPhone vẫn dùng bình thường.", "cai:may"],
  ["Máy Relic và tài khoản", "Cần mã máy Relic (in trong hộp) để tạo tài khoản. Một máy chỉ thuộc một tài khoản, một tài khoản dùng được nhiều máy (tối đa 10). Mua thêm máy cũng được tặng Pro khi kích hoạt. Gỡ máy ở Hồ sơ > Thẻ.", "cai:may"],
  ["Thông tin và vai trò của bạn", "Ở Hồ sơ > Thông tin, bạn sửa tên và chọn vai trò, nơi hay dùng Relic (văn phòng, gọi khách, lớp học...). Relic dựa vào đó để gợi ý cho hợp.", "cai:thong-tin"],
  ["Đổi giao diện sáng tối", "Vào Hồ sơ > Thông tin, mục Giao diện: chọn sáng, tối hoặc Theo thiết bị để tự đổi theo máy.", "cai"],
  ["Tính năng nâng cao có gì?", "Bật Công cụ nâng cao ở Hồ sơ > Thông tin. Gồm: từ điển riêng để chép tên riêng đúng hơn, người quen, xuất danh sách bản ghi, nhóm và tìm quanh đây.", "cai:thong-tin"],
];
const HD_SAN_EN = [
  ["How do I record a meeting?", "1. When the meeting starts, press the record button on the Relic card.\n2. Press it again when the meeting ends.\n3. Plug the card into your computer or connect over Bluetooth and the recording uploads by itself.\n4. A few minutes later the notes are in Recordings: summary, key points, follow-ups.\nRelic only takes recordings from the Relic card, not audio files from elsewhere."],
  ["How does the Action button work?", "On the Relic card: press record, say ONE sentence under 20 seconds, press again to save. Relic treats a short recording like that as a command and runs it when the card connects. For example:\n• \"Remind me to call the client at 9am tomorrow\"\n• \"Add a task: send the design file on Friday\"\n• \"Draft an email to move the meeting\"\n• \"Remind me every morning at 7 to take my medicine\" (repeating, Pro plan)\n• \"Partner meeting at 7:30 tomorrow, office at 9\" (several at once)\n• \"Move the haircut reminder to 5pm\", \"cancel the last one\"\n• \"The supplier sends the quote on Friday\" (someone else's promise)\n• \"Sent the contract\" (ticks the task off)\n• \"What price did we agree last week?\" (asks your recordings)\nNo exact time needed: afternoon is 15:00, morning 8:00, a date alone 9:00. Results appear under Recent requests in Action. Offline, the command is kept and you choose Send or Discard later."],
  ["How do I record a phone call?", "1. Slide the switch on the card UP.\n2. Hold the card against the back of your phone.\n3. Press record, then make your call as usual.\n4. When the call ends, press record again to save.\nNo Bluetooth needed: the card records through its bone-conduction mic and keeps the file. When the card connects or is plugged in, Relic picks it up and writes the notes. Call recordings always become notes, however short. For meetings, slide the switch DOWN."],
  ["How do I manage tasks and reminders?", "1. Open Action: tasks and reminders share one list, sorted by due time.\n2. Add a task: tell Relic, e.g. \"add a task: send the quote to the factory on Friday\", or tap + Add task.\n3. In a recording, To-dos has a + Tasks button to put a task on your list.\n4. Tap the circle when it's done; open a task to snooze +1 hour or to tomorrow, edit it, or tap Ask Relic about it."],
  ["Ask about an old meeting", "Open Ask Relic and ask naturally, e.g. \"what price did we agree with the supplier last week?\". Numbers like [#12] are sources: tap to open that recording."],
  ["Share meeting notes", "1. Open a recording in Recordings.\n2. Open Share, translate, export at the end of the notes, press Create link and send it.\nRecipients only see the summary, key points and suggested tasks (no transcript or audio). Links expire after 30 days; Turn off all links revokes them."],
  ["Add tasks to Google Calendar", "1. Profile > Calendar > Create calendar link, then Copy link.\n2. On a computer open Google Calendar > Other calendars (+) > From URL > paste.\nDated follow-ups and reminders appear automatically; Google refreshes every few hours."],
  ["Get reminder notifications", "Go to Profile > Notifications. On a phone, allow notifications when Relic asks. On a computer, tap Turn on notifications on this device. iPhone uses the web version: open Relic in Safari > Share > Add to Home Screen, open it from there, then turn notifications on."],
  ["Work as a team", "1. Turn on Advanced tools in Profile > Info, then open Team > Create team.\n2. Invite by email or send the invite link.\n3. Open a recording and choose Share with team. Each person chooses which recordings to share."],
  ["Invite friends for more minutes", "Profile > Info > Invite friends to Relic > Send invite link. For each person who signs up through your link, you both get 60 more recording minutes a month (up to 600 for you)."],
  ["How long can I record?", "The Owner plan records up to 1 hour per session, Pro 2 hours, Ultra 5 hours. The card keeps recordings in its own memory, so nothing is lost offline. Plug it in or connect it and the recording uploads; long ones are split as they upload, and Relic transcribes everything before summarising the whole session.", "ghi"],
  ["A recording failed to process", "The audio is kept. Open that recording and tap Process again: Relic reruns only the step that failed, no need to record again.", "ghi"],
  ["Replay the original quote", "Tap ▶ next to a source like [#12] in an answer or the notes to hear that exact part. Replaying the same recording on the same day does not count again. The Owner plan includes 300 replays a month.", "noi"],
  ["What does Relic remember about me?", "Profile > Memory has everything Relic keeps about you: what Relic remembers from your recordings, your people, and what Relic learned when you corrected it or dismissed a suggestion. Only you can see it. Delete items one by one, or Delete all.", "cai:tri-nho"],
  ["iPhone can't find the card", "iPhone can't connect to the card directly yet. Get your recordings with a computer: open Relic in Chrome or Edge, plug in the cable or press Connect Relic Card. Recordings and tasks then show up on your iPhone. Tasks, notes and Ask Relic work as usual on iPhone.", "cai:may"],
  ["Relic device and account", "You need a Relic device code (printed in the box) to create an account. One device belongs to one account; one account can use several devices (up to 10). Each extra device also comes with Pro on activation. Remove a device in Profile > Card.", "cai"],
  ["Your info and role", "In Profile > Info you can edit your name and pick your role and where you use Relic (office, client calls, classes...). Relic uses it to make better suggestions.", "cai"],
  ["Switch light and dark mode", "Go to Profile > Info, Appearance: choose light, dark or System to follow your device.", "cai"],
  ["What are the advanced features?", "Turn on Advanced tools in Profile > Info. They include a personal dictionary for names, people you know, recording list export, team and nearby search."],
];
const TEN_MO = { noi: "Mở Hỏi Relic", home: "Mở Action", ghi: "Mở Record", "cai-dat": "Mở Cài đặt", "tai-khoan": "Mở Tài khoản", nhom: "Mở Nhóm", ai: "Mở Kết nối AI", "bao-mat": "Mở Bảo mật", "gop-y": "Mở Góp ý", may: "Mở Máy" };
let lichSuHD = [];
function tinHD(chu, ai, mo) {
  const d = document.createElement("div"); d.className = "hd-tin " + (ai ? "bot" : "toi"); d.textContent = chu;
  if (mo) { const n = document.createElement("button"); n.className = "nut nho"; n.textContent = dich(TEN_MO[mo.replace(/^cai:/, "")] ?? "Mở chỗ này"); n.onclick = () => moChoNay(mo); d.append(document.createElement("br"), n); }
  if (ai) { const h = document.createElement("div"); h.className = "hd-hang"; h.innerHTML = `<span class="hd-huy">${document.querySelector(".hd-dau .hd-logo").outerHTML}</span>`; h.append(d); $("hd-khung").append(h); }
  else $("hd-khung").append(d);
  d.scrollIntoView({ block: "end", behavior: "smooth" });
  lichSuHD.push({ ai, chu }); lichSuHD = lichSuHD.slice(-8);
}
function moChoNay(mo) {
  dongHuongDan(); moBen(false);
  if (mo === "cai:nhom") { moTab("home"); return chonMucCV("nhom"); }
  if (!mo.startsWith("cai:")) return moTab(mo);
  moTab("cai"); chonMuc(mo.slice(4));
  document.querySelectorAll("nav button").forEach((x) => x.classList.toggle("chon", x.dataset.a0 === mo));
}
function moHuongDan() {
  moBen(false); $("hd").hidden = false;
  if (!$("hd-khung").children.length) {
    tinHD(laEN ? "Hi! Pick a question below, or type how you want to use Relic." : "Chào bạn. Chọn một câu bên dưới, hoặc gõ câu hỏi về cách dùng Relic.", true);
    const san = (laEN ? HD_SAN_EN : HD_SAN).map(([c], i) => `<button type="button" data-goi="hoiHDSan" data-a0="${i}">${an(c)}</button>`);
    $("hd-goi-y").innerHTML = san.join(""); $("hd-goi-y").hidden = true;
    const ds = document.createElement("div"); ds.className = "hd-san"; ds.innerHTML = san.slice(0, 6).join(""); $("hd-khung").append(ds);
  }
  setTimeout(() => $("hd-o").focus(), 50);
}
function dongHuongDan() { $("hd").hidden = true; }
function boDsSan() { document.querySelector(".hd-san")?.remove(); $("hd-goi-y").hidden = false; }
function hoiHDSan(i) { boDsSan(); const [c, tra] = (laEN ? HD_SAN_EN : HD_SAN)[i]; tinHD(c, false); tinHD(tra, true, HD_SAN[i][2]); }
$("hd-go").addEventListener("submit", async (ev) => {
  ev.preventDefault(); const cau = $("hd-o").value.trim(); if (!cau) return;
  $("hd-o").value = ""; boDsSan(); tinHD(cau, false);
  const i = (laEN ? HD_SAN_EN : HD_SAN).findIndex(([c]) => c.toLowerCase() === cau.toLowerCase());
  if (i >= 0) return tinHD((laEN ? HD_SAN_EN : HD_SAN)[i][1], true, HD_SAN[i][2]);
  const cho = document.createElement("div"); cho.className = "hd-tin bot hd-cho"; cho.textContent = laEN ? "Relic is looking it up…" : "Relic đang tìm cách làm…"; $("hd-khung").append(cho);
  try {
    const r = await fetch("/api/huong-dan", { method: "POST", headers: { "Content-Type": "application/json", ...(ma ? { "X-Khoa": ma } : {}) }, body: JSON.stringify({ cau, lich_su: lichSuHD.slice(0, -1) }) });
    const d = await r.json(); cho.remove();
    tinHD(d.tra_loi ?? d.loi ?? (laEN ? "Relic couldn't answer that, please try again." : "Relic chưa trả lời được, bạn thử lại nha."), true, d.mo);
  } catch { cho.remove(); tinHD(laEN ? "You're offline. The questions below still work." : "Mất mạng rồi. Các câu có sẵn bên dưới vẫn xem được.", true); }
});
addEventListener("keydown", (e) => { if (e.key === "Escape" && !$("hd").hidden) dongHuongDan(); });

$("chon-ngon-ngu").value = NGON_NGU;
if (laEN) for (const x of [$("ai-xung-ho"), document.querySelector('label[for="ai-xung-ho"]')]) if (x) x.hidden = true;
$("chon-ngon-ngu").addEventListener("change", (e) => { if ((e.target.value === "en") !== laEN) doiNgonNgu(); });
const ICON_TAB = { home: "trang_chu", ghi: "ban_ghi", noi: "tin_nhan", cai: "ho_so" };
function veIcon(goc = document) {
  if (!window.ICON_RELIC) return;
  goc.querySelectorAll?.("nav button[data-tab]:not([data-loai])").forEach((b) => { const ten = ICON_TAB[b.dataset.tab], svg = b.querySelector(":scope > svg"); if (ten && svg) svg.outerHTML = `<i class="icon-relic" data-icon="${ten}" aria-hidden="true">${ICON_RELIC(ten, 8)}</i>`; });
  goc.querySelectorAll?.("[data-icon]:empty").forEach((x) => { if (ICON_RELIC_TEN.includes(x.dataset.icon)) x.innerHTML = ICON_RELIC(x.dataset.icon, 8); });
}
veIcon();
new MutationObserver((ds) => { for (const d of ds) for (const n of d.addedNodes) if (n.nodeType === 1 && (n.matches?.("[data-icon]") || n.querySelector?.("[data-icon]"))) veIcon(n.parentElement ?? document); }).observe(document.body, { childList: true, subtree: true });

let hoSoCuoi = null;
async function layHoSo() { const d = await api("/api/tai-khoan"); hoSoCuoi = { ...(d.hoSo || {}), ten: d.taiKhoan?.ten || "", email: d.taiKhoan?.email || "", sdt: d.taiKhoan?.sdt || "", xac_nhan: d.taiKhoan?.xac_nhan }; return hoSoCuoi; }
async function veThongTin() {
  const h = await layHoSo(), o = $("tt-noi-dung"); if (!o) return;
  const dsDich = (ds) => ds.map((x) => dich(x)).join(", ");
  const dong = (nhan, gt) => `<div class="tt-dong"><span>${an(dich(nhan))}</span><b>${gt ? an(gt) : `<i>${an(dich("Chưa chọn"))}</i>`}</b></div>`;
  o.innerHTML = dong("Tên", h.ten) + dong("Email", h.email) + dong("Số điện thoại", h.sdt) + dong("Vai trò", dsDich(h.vai_tro ?? [])) + dong("Hay dùng khi", dsDich(h.noi_dung ?? []));
  if ($("the-xac-nhan")) $("the-xac-nhan").hidden = DEMO || h.xac_nhan !== 0 || !$("dai-xn").hidden;
}
async function hoiVaiTro() {
  if (!ma || DEMO || nho.lay("relic_da_hoi_vai_tro:" + ma)) return;
  try { const h = await layHoSo(); if (h.da_chon) return nho.dat("relic_da_hoi_vai_tro:" + ma, "1"); moChonVaiTro(true); } catch {}
}
async function moChonVaiTro(lanDau) {
  const h = hoSoCuoi || await layHoSo(), d = $("o-vai-tro"), lc = h.lua_chon || { vai_tro: [], noi_dung: [] };
  const chip = (ten, ds, da) => ds.map((x) => `<label class="chip-chon"><input type="checkbox" name="${ten}" value="${an(x)}" ${da.includes(x) ? "checked" : ""}><span>${an(dich(x))}</span></label>`).join("");
  $("vt-tieu").textContent = dich(lanDau ? "Chào bạn! Bạn dùng Relic cho việc gì?" : "Thông tin của bạn");
  $("vt-ten").value = h.ten || ""; $("vt-sdt").value = h.sdt || "";
  $("vt-vai-tro").innerHTML = chip("vai_tro", lc.vai_tro, h.vai_tro || []);
  $("vt-noi-dung").innerHTML = chip("noi_dung", lc.noi_dung, h.noi_dung || []);
  $("vt-de-sau").textContent = dich(lanDau ? "Để sau" : "Huỷ");
  d.showModal();
}
async function luuVaiTro(ev) {
  ev.preventDefault();
  const f = $("o-vai-tro").querySelector("form"), lay = (n) => [...f.querySelectorAll(`input[name=${n}]:checked`)].map((x) => x.value);
  try {
    await api("/api/ho-so", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ ten: $("vt-ten").value, sdt: $("vt-sdt").value, vai_tro: lay("vai_tro"), noi_dung: lay("noi_dung") }) });
    nho.dat("relic_da_hoi_vai_tro:" + ma, "1"); $("o-vai-tro").close(); veThongTin().catch(() => {});
  } catch (e) { alert(e.message); }
}
function boQuaVaiTro() { nho.dat("relic_da_hoi_vai_tro:" + ma, "1"); $("o-vai-tro").close(); }

document.querySelectorAll(".ben-nhom-mo").forEach((d) => { try { d.open = nho.lay("relic_ben_" + d.dataset.nho) === "1"; } catch {} d.addEventListener("toggle", () => nho.dat("relic_ben_" + d.dataset.nho, d.open ? "1" : "0")); });


async function doiNgonNgu() { const v = laEN ? "vi" : "en"; nho.dat("relic_ngon_ngu", v); if (ma && !DEMO) await api("/api/cai-dat-ai", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ ngon_ngu: v }) }).catch(() => {}); location.reload(); }
if ($("vao-ngon-ngu-chu")) $("vao-ngon-ngu-chu").textContent = laEN ? "Tiếng Việt" : "English";

function moKetNoiTuMenu() { if (!ma || DEMO) return window.open("/ket-noi-ai", "_blank", "noopener"); moChoNay("cai:ai"); }
function veGoiYVaAI(d) {
  const nut = [...document.querySelectorAll("#goi-y button")];
  if (!laEN && Array.isArray(d?.goiY)) d.goiY.forEach((c, i) => { if (nut[i]) nut[i].textContent = c; });
}
async function napKhoaRieng() {
  const d = await api("/api/khoa-rieng").catch(() => null);
  if (!d) return;
  khoaRiengCo = { claude: !!d.claude, gpt: !!d.gpt };
  for (const l of ["claude", "gpt"]) { const n = document.querySelector(`#ds-model [data-m="rieng-${l}"]`); if (n) n.hidden = !khoaRiengCo[l]; }
  if (!moCheDo(cheDoTraLoi)) cheDoTraLoi = "relic";
  veNutModel();
  const TEN = { claude: "Claude", gpt: "GPT" }, GOI_Y = { claude: "Key bắt đầu bằng sk-ant-, tạo ở console.anthropic.com", gpt: "Key bắt đầu bằng sk-, tạo ở platform.openai.com" };
  if ($("ds-khoa")) $("ds-khoa").innerHTML = !d.duoc_dung ? `<p class="mo">${dich("Dành cho gói Pro trở lên.")}</p>` : ["claude", "gpt"].map((l) => d[l]
    ? `<div class="ai-dong"><i class="cham" aria-hidden="true"></i><span class="ten"><b data-khong-dich>${TEN[l]}</b><small>Key …${an(d[l].cuoi)} · ${an(d[l].model)}</small></span><button class="nut phu nho" data-goi="xoaKhoaRieng" data-a0="${l}">${dich("Xoá")}</button></div>`
    : `<div class="ai-dong cho"><span class="ten"><b data-khong-dich>${TEN[l]}</b><small>${dich(GOI_Y[l])}</small></span><input type="password" id="khoa-${l}" placeholder="${dich("Dán key")}" autocomplete="off" spellcheck="false"><button class="nut nho" data-goi="luuKhoaRieng" data-a0="${l}">${dich("Lưu")}</button></div>`).join("");
}
async function luuKhoaRieng(l) {
  const o = $(`khoa-${l}`), khoa = o?.value.trim();
  if (!khoa) return o?.focus();
  try { await guiJSON("/api/khoa-rieng", { loai: l, khoa }); o.value = ""; khoaRiengCo = null; await napKhoaRieng(); chonModel(`rieng-${l}`); }
  catch (e) { alert(dich(e.message)); }
}
async function xoaKhoaRieng(l) {
  if (!await hoi(laEN ? "Remove this key? Relic will stop using it." : "Xoá key này? Relic sẽ không dùng key này nữa.")) return;
  await api(`/api/khoa-rieng?loai=${l}`, { method: "DELETE" }).catch(() => null);
  khoaRiengCo = null; await napKhoaRieng();
}


let thuTruoc = null;
function moThuTruoc(id) {
  thuTruoc = { id: Number(id), mucTieu: "", luot: [], ban: false };
  $("tt-buoc-1").hidden = false; $("tt-buoc-2").hidden = true; $("tt-muc-tieu").value = ""; $("tt-luot").innerHTML = ""; $("tt-nhan-xet").hidden = true;
  $("o-thu-truoc").showModal(); $("tt-muc-tieu").focus();
}
function dongThuTruoc() { speechSynthesis?.cancel(); $("o-thu-truoc").close(); }
function veLuotThuTruoc() {
  $("tt-luot").innerHTML = thuTruoc.luot.map((l) => l.ai === "ban" ? `<div class="tt-cau ban">${an(l.chu)}</div>` : `<div class="tt-cau doi"><small>${dich("Đối phương (mô phỏng)")}</small>${an(l.chu)}</div>`).join("") + (thuTruoc.ban ? `<div class="tt-cau doi"><span class="nghi-cham" aria-hidden="true"><i></i><i></i><i></i></span></div>` : "");
  $("tt-luot").scrollTop = $("tt-luot").scrollHeight;
}
async function goiThuTruoc(them = {}) {
  thuTruoc.ban = true; veLuotThuTruoc();
  try { return await guiJSON(`/api/ban-ghi/${thuTruoc.id}/thu-truoc`, { muc_tieu: thuTruoc.mucTieu, luot: thuTruoc.luot, ...them }); }
  finally { thuTruoc.ban = false; veLuotThuTruoc(); }
}
async function luotDoiPhuong() {
  try {
    const d = await goiThuTruoc();
    if (d.noi) { thuTruoc.luot.push({ ai: "doi_phuong", chu: d.noi }); veLuotThuTruoc(); if ($("tt-doc-to").checked && "speechSynthesis" in window) { const u = new SpeechSynthesisUtterance(d.noi); u.lang = laEN ? "en-US" : "vi-VN"; speechSynthesis.speak(u); } }
    else if (d.loi) alert(d.loi);
  } catch (e) { alert(e.message); }
  $("tt-tra-loi").focus();
}
async function batDauThuTruoc(ev) {
  ev.preventDefault();
  const m = $("tt-muc-tieu").value.trim(); if (m.length < 5) return $("tt-muc-tieu").focus();
  thuTruoc.mucTieu = m; thuTruoc.luot = []; $("tt-buoc-1").hidden = true; $("tt-buoc-2").hidden = false; $("tt-nhan-xet").hidden = true;
  await luotDoiPhuong();
}
async function traLoiThuTruoc(ev) {
  ev.preventDefault();
  const c = $("tt-tra-loi").value.trim(); if (!c || thuTruoc.ban) return;
  $("tt-tra-loi").value = ""; thuTruoc.luot.push({ ai: "ban", chu: c }); veLuotThuTruoc();
  await luotDoiPhuong();
}
async function nhanXetThuTruoc() {
  if (thuTruoc.ban) return;
  try {
    const d = await goiThuTruoc({ nhan_xet: true });
    if (!d.nhan_xet) return alert(d.loi || dich("Relic chưa nhận xét được, bạn thử lại nha."));
    const n = d.nhan_xet, o = $("tt-nhan-xet");
    o.innerHTML = (n.lam_tot.length ? `<h4>${dich("Bạn đã làm tốt")}</h4><ul>${n.lam_tot.map((x) => `<li>${an(x)}</li>`).join("")}</ul>` : "")
      + (n.con_thieu.length ? `<h4>${dich("Còn thiếu so với buổi trước")}</h4><ul>${n.con_thieu.map((x) => `<li>${an(x.y)}${x.trich ? `<blockquote>${dich("Trong bản ghi")}: “${an(x.trich)}”</blockquote>` : ""}</li>`).join("")}</ul>` : "")
      + (n.goi_y ? `<h4>${dich("Lần tập sau thử nói")}</h4><p>${an(n.goi_y)}</p>` : "");
    o.hidden = false; o.scrollIntoView({ block: "nearest" });
  } catch (e) { alert(e.message); }
}
function tapLaiThuTruoc() { speechSynthesis?.cancel(); thuTruoc.luot = []; $("tt-nhan-xet").hidden = true; $("tt-buoc-1").hidden = false; $("tt-buoc-2").hidden = true; $("tt-muc-tieu").value = thuTruoc.mucTieu; $("tt-muc-tieu").focus(); }

function baoTam(chu) {
  document.querySelector(".tb-ban-ghi")?.remove();
  const p = document.createElement("div"); p.className = "tb-ban-ghi"; p.setAttribute("role", "status");
  p.innerHTML = `<div><b>${an(chu)}</b></div>`; document.body.append(p);
  setTimeout(() => { p.classList.add("di"); setTimeout(() => p.remove(), 350); }, 5000);
}
async function baoAISai(id) {
  const c = await hoiNhap(dich("Relic hiểu sai chỗ nào? Ví dụ: việc giao nhầm người, sai số tiền, sai hạn."));
  if (!c?.trim()) return;
  try { await guiJSON("/api/gop-y", { loai: "ai_sai", noi_dung: `Bản ghi #${id}: ${c.trim()}` }); baoTam(dich("Cảm ơn bạn! Đội Relic đã nhận và sẽ xem lại bản ghi này.")); } catch (e) { baoTam(e.message); }
}

function veBatDau(d) {
  const o = $("bat-dau"); if (!o) return;
  const bd = d.bat_dau ?? {};
  if (d.taiKhoan && d.taiKhoan.co_mat_khau && d.taiKhoan.xac_nhan === 0 && $("dai-xn").hidden) daiXacNhan("chua");
  if (DEMO || bd.an) { o.hidden = true; return; }
  o.hidden = false;
  if (bd.xong) {
    o.innerHTML = `<h3>${dich("Xong. Relic đã nghe thấy.")}</h3><p class="mo">${dich("Việc vừa nói nằm trong Việc cần làm, kèm câu gốc.")}</p><button class="nut nho" data-goi="xemViecBatDau">${dich("Xem việc")}</button>`;
    return;
  }
  const mayNay = nho.lay("relic_noi_the") === "1";
  const b2 = mayNay, phu2 = bd.da_noi_the && !mayNay ? "Máy này chưa nối thẻ." : "Giữ nút nguồn 3 giây, Relic tự tìm thẻ qua Bluetooth hoặc dây cắm máy tính.";
  const khongNoi = laIOS() ? "ios" : !navigator.bluetooth ? (/Android/.test(navigator.userAgent) ? "android" : "khac") : null;
  const nut2 = b2 ? "" : khongNoi && !window.showDirectoryPicker ? `<br><small class="mo the-khong-noi-bd">${dich(CHU_KHONG_NOI[khongNoi])}</small><span class="hang-nut" style="margin:6px 0 0"><button class="nut phu nho" data-goi="guiLinkMayTinh">${dich("Gửi link cho máy tính")}</button></span>`
    : `<span class="hang-nut" style="margin:6px 0 0">${khongNoi ? "" : `<button class="nut phu nho" data-goi="ketNoiMay">${dich("Nối thẻ")}</button>`}${window.showDirectoryPicker ? `<button class="nut phu nho" data-goi="layQuaDay">${dich("Cắm dây vào máy tính")}</button>` : ""}</span>${khongNoi ? `<br><small class="mo">${dich(CHU_KHONG_NOI[khongNoi])}</small>` : ""}`;
  const dong = (ok, t, g) => `<li class="${ok ? "xong" : ""}"><i class="o">${ok ? "✓" : ""}</i><span>${dich(t)}${g ? `<br><small class="mo">${g}</small>` : ""}</span></li>`;
  o.innerHTML = `<h3>${dich("Bắt đầu với Relic")}<button data-goi="anBatDau">${dich("Ẩn")}</button></h3><ol>${dong(true, "Mở Relic")}${dong(b2, "Nối thẻ", b2 ? "" : dich(phu2) + nut2)}${dong(false, "Nói một việc", b2 ? `${dich("Bấm nút ghi, nói một việc dưới 20 giây, bấm lại.")}<br>${dich("Ví dụ: \"Thứ 6 gửi báo giá cho anh Tâm.\"")}` : "")}</ol>`;
}
function anBatDau() { $("bat-dau").hidden = true; guiJSON("/api/bat-dau", { an: true }).catch(() => {}); }
function xemViecBatDau() { anBatDau(); moTab("home"); }
function nhacThuBatDau() { moTab("noi"); $("o-go").value = dich("Mai 9h nhắc mình gọi khách"); $("o-go").focus(); }
function hoiThuBatDau() { moTab("noi"); $("o-go").value = dich("Buổi họp gần nhất chốt những gì?"); $("o-go").focus(); }
(() => {
  const vao = $("vao");
  if (!vao) return;
  const khoaNen = (bat) => { for (let el = vao; el && el !== document.body; el = el.parentElement) for (const s of el.parentElement.children) if (s !== el && !/^(SCRIPT|DIALOG|STYLE|LINK|TEMPLATE)$/.test(s.tagName)) s.inert = bat; };
  new MutationObserver(() => khoaNen(!vao.hidden)).observe(vao, { attributes: true, attributeFilter: ["hidden"] });
  khoaNen(!vao.hidden);
})();

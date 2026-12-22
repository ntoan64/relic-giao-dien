(function (g) {
  const mat = (x, y, r, k) => `<circle cx="${x - k / 2}" cy="${y}" r="${r}" stroke="#3B6BFF"/><path d="M${x - k / 2 + r + 2} ${y}h${k - 2 * r - 4}" stroke="#2BD46B"/><circle cx="${x + k / 2}" cy="${y}" r="${r}" stroke="#FF8A1F"/>`;
  const rang = Array.from({ length: 8 }, (_, i) => `<rect x="42" y="8" width="12" height="13" rx="3" transform="rotate(${i * 45} 48 48)"/>`).join("");
  const VE = {
    trang_chu: `<path d="M12 46 48 16l36 30"/><path d="M22 40v42h52V40"/>${mat(48, 58, 8, 26)}`,
    ban_ghi: `<path d="M12 40v16M24 30v36M72 30v36M84 40v16"/>${mat(48, 48, 9, 28)}`,
    tin_nhan: `<path d="M48 14c20 0 36 13 36 29S68 72 48 72c-4 0-8-.5-12-1.6L18 80l4-15c-7-6-10-13-10-22 0-16 16-29 36-29z"/>${mat(48, 43, 8, 26)}`,
    thong_bao: `<path d="M24 66V44a24 24 0 0 1 48 0v22l7 8H17z"/><path d="M40 80a8 8 0 0 0 16 0"/>${mat(48, 52, 8, 24)}`,
    ho_so: `<circle cx="48" cy="32" r="19"/>${mat(48, 32, 6, 18)}<path d="M16 84c0-18 14-30 32-30s32 12 32 30z"/>`,
    cai_dat: `${rang}<circle cx="48" cy="48" r="27"/>${mat(48, 48, 9, 28)}`,
    bao_mat: `<path d="M48 10 80 21v23c0 20-13 33-32 42C29 77 16 64 16 44V21z"/>${mat(48, 46, 8, 26)}`,
    thong_ke: `<path d="M12 84h72"/><path d="M22 84V66M38 84V56M56 84V64M74 84V44"/><path d="M26 52l10-9M42 41l10 7M60 46l10-14" stroke="#2BD46B"/><circle cx="22" cy="55" r="6" stroke="#3B6BFF"/><circle cx="38" cy="39" r="6" stroke="#FF8A1F"/><circle cx="56" cy="50" r="6" stroke="#3B6BFF"/><circle cx="74" cy="28" r="6" stroke="#FF8A1F"/>`,
    yeu_thich: `<path d="M22 10h52v76L48 70 22 86z"/><path d="m48 18 4.5 9.5 10.5 1-8 7 2.5 10.5-9.5-5.5-9.5 5.5 2.5-10.5-8-7 10.5-1z"/>${mat(48, 58, 7, 22)}`,
    mau_tom_tat: `<path d="M24 10h34l16 16v60H24z"/><path d="M58 10v16h16M34 74h28"/>${mat(48, 50, 7, 24)}`,
    the_relic: `<rect x="12" y="24" width="72" height="48" rx="14"/>${mat(48, 48, 8, 28)}`,
    lich: `<rect x="14" y="18" width="68" height="66" rx="10"/><path d="M14 38h68M32 10v16M64 10v16"/>${mat(48, 61, 7, 24)}`,
    ket_noi_ai: `<path d="M48 20v12M24 76l10-10M72 76 62 66"/><circle cx="48" cy="13" r="6"/><circle cx="19" cy="81" r="6"/><circle cx="77" cy="81" r="6"/>${mat(48, 50, 8, 26)}`,
    nhom: `<circle cx="32" cy="34" r="13" stroke="#3B6BFF"/><circle cx="64" cy="34" r="13" stroke="#FF8A1F"/><path d="M45 34h6" stroke="#2BD46B"/><path d="M8 82c0-14 10-24 24-24 9 0 16 4 20 10M44 68c4-6 11-10 20-10 14 0 24 10 24 24"/>`,
    thung_rac: `<path d="M14 24h68M36 24v-8h24v8"/><path d="M22 24l5 60h42l5-60"/>${mat(48, 52, 7, 24)}`,
    huong_dan: `<path d="M48 22c-9-7-22-9-36-8v62c14-1 27 1 36 8 9-7 22-9 36-8V14c-14-1-27 1-36 8z"/><path d="M48 22v62"/><circle cx="30" cy="46" r="7" stroke="#3B6BFF"/><circle cx="66" cy="46" r="7" stroke="#FF8A1F"/>`,
    nk_dang_nhap: `<path d="M52 14h22a6 6 0 0 1 6 6v56a6 6 0 0 1-6 6H52"/><path d="M12 48h34M34 36l12 12-12 12"/>${mat(66, 48, 4, 14)}`,
    nk_ai_doc: `<path d="M48 26c-9-7-22-9-36-8v58c14-1 27 1 36 8 9-7 22-9 36-8V18c-14-1-27 1-36 8z"/>${mat(48, 52, 7, 26)}`,
    nk_ai_ghi: `<rect x="18" y="12" width="60" height="72" rx="10"/><path d="M32 34l6 6 12-12" stroke="#2BD46B"/><path d="M58 34h8"/>${mat(48, 62, 6, 22)}`,
    nk_ai_noi: `<path d="M42 54l12-12" stroke="#2BD46B"/><path d="M36 44l-8 8a13 13 0 0 0 18 18l8-8" stroke="#3B6BFF"/><path d="M60 52l8-8a13 13 0 0 0-18-18l-8 8" stroke="#FF8A1F"/>`,
    nk_ai_ngat: `<path d="M36 44l-8 8a13 13 0 0 0 18 18l8-8" stroke="#3B6BFF"/><path d="M60 52l8-8a13 13 0 0 0-18-18l-8 8" stroke="#FF8A1F"/><path d="M20 20l10 10M76 76 66 66M48 14v8M82 48h-8"/>`,
    nk_kich_hoat: `<circle cx="48" cy="48" r="34"/><path d="M34 50l10 10 20-22" stroke="#2BD46B"/>`,
    nk_ghep_may: `<rect x="10" y="34" width="54" height="36" rx="11"/>${mat(37, 52, 6, 20)}<path d="M74 38a14 14 0 0 1 0 28M82 30a26 26 0 0 1 0 44"/>`,
    nk_chia_se: `<path d="M30 40H22v42h52V40h-8"/><path d="M48 58V12M34 26l14-14 14 14"/>${mat(48, 70, 4, 14)}`,
    nk_tat_link: `<rect x="14" y="24" width="68" height="48" rx="12"/>${mat(48, 48, 7, 24)}<path d="M18 82 78 14"/>`,
    nk_doi_mk: `<circle cx="34" cy="48" r="20"/>${mat(34, 48, 4, 13)}<path d="M54 48h30M74 48v12M84 48v8"/>`,
    nk_dang_xuat_het: `<rect x="10" y="18" width="52" height="38" rx="6"/><path d="M26 70h20M36 56v14"/><rect x="58" y="36" width="28" height="46" rx="6"/>${mat(72, 59, 3, 11)}`,
  };
  g.ICON_RELIC = (ten, net = 7) => `<svg viewBox="0 0 96 96" fill="none" stroke="currentColor" stroke-width="${net}" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${VE[ten] ?? ""}</svg>`;
  g.ICON_RELIC_TEN = Object.keys(VE);
  if (typeof module === "object" && module.exports) module.exports = { ICON_RELIC: g.ICON_RELIC, ICON_RELIC_TEN: g.ICON_RELIC_TEN };
})(typeof window === "object" ? window : globalThis);

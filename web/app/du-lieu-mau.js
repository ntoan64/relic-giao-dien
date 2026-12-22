const DU_LIEU_GOC = {"tien":{"MUC_TIEU":30000000,"HAN":"2027-02-05","THU_NHAP_THANG":5000000,"TIET_KIEM_THANG":4000000,"tietKiem":0,"conThieu":30000000,"conThang":5,"canDeDanhThang":6000000,"chiThang":0,"thuThang":0,"deDanhThang":0,"nganSachThang":1000000,"chiHomNay":0,"nganSachNgay":200000},"nhom":"Ăn uống: 185.000đ\nĐi lại: 60.000đ","lich":"","mau":"hop","ai":{"ten_goi":"Bạn","xung_ho":"relic_ban","giong":"than_thien","do_dai":"vua","ngon_ngu":"vi","huong_dan":"","tien_ich":{"tai_chinh":false,"suc_khoe":false,"thi_truong":false},"tu_dong":{"loi_hua":true,"nhac_viec":true}},"lua_chon":{"xung_ho":["relic_ban","minh_ban","em_anh","em_chi","toi_ban"],"giong":["than_thien","chuyen_nghiep","ngan_gon","vui_ve"],"do_dai":["ngan","vua","chi_tiet"],"ngon_ngu":["vi","en","theo_nguoi_dung"]},"su_dung":{"goi":"mien_phi","ten_goi":"Chủ thẻ","ai":{"da":6,"toi_da":50,"ky":"tuan"},"ghi_am_phut":{"da":48,"toi_da":300,"ky":"thang"},"tts":{"da":0,"toi_da":5,"ky":"ngay"},"bang_goi":{"mien_phi":{"ten":"Chủ thẻ","ai":50,"ghi_am_phut":300,"tts":5,"ghi_toi_da_phut":60},"pro":{"ten":"Pro","ai":50,"ghi_am_phut":1200,"tts":50,"ghi_toi_da_phut":120},"ultra":{"ten":"Ultra","ai":100,"ghi_am_phut":2500,"tts":200,"ghi_toi_da_phut":300}}},"ghi_am_ket_qua":null,"thungRac":[],"tuDien":[{"sai":"re lích","dung":"Relic"}],"kenhNhac":{"day":true,"email":false,"co_email":false,"vapid":null},"taiKhoan":null,"giaoDich":[],"lichDs":[],"taiChinh":{}};

function taoDuLieuMau() {
  const vn = (phut) => new Date(Date.now() + 7 * 3600e3 + phut * 60e3).toISOString().slice(0, 16).replace("T", " ");
  const homQua = vn(-26 * 60), sang = vn(-180);
  return {
    ...DU_LIEU_GOC,
    banGhi: [
      { id: 1, luc: sang + ":00", tieu_de: "Họp kế hoạch ra mắt tháng 11", loai: "hop", thoi_luong: 2460, thu_muc: "Dự án Relic", nguon: "may", co_am: 0 },
      { id: 2, luc: homQua + ":00", tieu_de: "Gặp khách mở quán cà phê", loai: "gap_khach", thoi_luong: 1510, thu_muc: "Khách hàng", nguon: "dien-thoai", co_am: 0 },
      { id: 3, luc: vn(-3 * 1440) + ":00", tieu_de: "Kinh tế vi mô, buổi 7", loai: "bai_giang", thoi_luong: 5400, thu_muc: null, nguon: "tai-len", co_am: 0 },
    ],
    thongKe: { so: 3, giay: 9370, ngay: 3 },
    hua: [
      { id: 11, ai_hua: "Bạn", cho_ai: "khách", noi_dung: "Gửi báo giá 2 máy cho quán", han: vn(120), nguon: "bản ghi #2", cau_goc: "Mai em gửi chị báo giá 2 máy nha", trang_thai: "mo" },
      { id: 12, ai_hua: "Bạn", cho_ai: "", noi_dung: "Nhắc nhà cung cấp gửi báo giá thiết bị", han: vn(-90), nguon: "bản ghi #1", cau_goc: "Relic, ghi việc nhắc nhà cung cấp gửi báo giá thứ Sáu.", trang_thai: "mo" },
    ],
    deXuat: [],
    nhac: [], nhacDs: [
      { id: 21, luc: vn(45), viec: "Gọi lại khách" },
      { id: 22, luc: vn(1440 + 60), viec: "Họp team 9h" },
    ],
    nhacToiGio: [],
    tien: { ...DU_LIEU_GOC.tien, chiHomNay: 85000, chiThang: 2350000, tietKiem: 12000000, conThieu: 18000000, canDeDanhThang: 1500000 },
    giaoDich: [
      { id: 31, luc: vn(-150), loai: "chi", so_tien: 45000, mo_ta: "Trưa ăn bún", nhom: "ăn uống" },
      { id: 32, luc: vn(-400), loai: "chi", so_tien: 40000, mo_ta: "Cà phê sáng", nhom: "cà phê" },
      { id: 33, luc: vn(-1500), loai: "thu", so_tien: 8000000, mo_ta: "Lương tháng", nhom: "lương" },
    ],
    lichDs: [
      { id: 1, thu: 1, gio: 8, phut: 0, viec: "Họp giao ban" },
      { id: 2, thu: 4, gio: 19, phut: 30, viec: "Học tiếng Anh" },
    ],
  };
}
const BAN_GHI_MAU = {
  1: { tom_tat: "Nhóm chốt ra mắt bản thử ngày 15/11. Ngân sách quảng cáo giữ nguyên. Nhóm nội dung phụ trách nội dung, nhà cung cấp lo báo giá thiết bị.", y_chinh: ["Ra mắt bản thử 15/11", "Ngân sách quảng cáo giữ nguyên", "Nhóm nội dung lo nội dung", "Mới bàn: ngày giao thiết bị: anh Hùng muốn thứ Sáu 13/11, chị Lan muốn thứ Hai 16/11"], viec: [{ viec: "Gửi báo giá thiết bị", nguoi: "nhà cung cấp", han: "" }, { viec: "Duyệt bài đăng ra mắt", nguoi: "nhóm nội dung", han: "" }], dan_y: "- Ra mắt\n  - Bản thử 15/11\n- Ngân sách\n- Phân công", chep_loi: "[Người 1] Mình chốt ra mắt bản thử ngày 15 tháng 11 nha. Anh ơi, báo giá thiết bị sao rồi anh?\n[Người 2] Thứ 6 anh gửi báo giá thiết bị cho em.\n[Người 1] Dạ. Relic, ghi việc nhắc nhà cung cấp gửi báo giá thứ Sáu.\n[Người 3] Chị duyệt bài trước thứ 5 nha.", nguoi_tham_gia: [
    { nhan: "Người 1", ten: "Bạn", vai_tro: "chủ trì", y_kien: "Chốt lịch ra mắt", bang_chung: { loai: "lenh_relic", trich: "Relic, ghi việc nhắc nhà cung cấp gửi báo giá thứ Sáu.", giay: 21 } },
    { nhan: "Người 2", ten: "Nhà cung cấp", cach_goi: "anh", vai_tro: "nhà cung cấp", y_kien: "Hứa gửi báo giá thứ 6", bang_chung: { loai: "duoc_goi", trich: "Anh ơi, báo giá thiết bị sao rồi anh?", giay: 6 } },
    { nhan: "Người 3", ten: "Người 3", vai_tro: "nhóm nội dung", y_kien: "Duyệt bài trước thứ 5" }] },
  2: { tom_tat: "Khách cần 2 máy cho quán, muốn xuất hoá đơn công ty và hỏi giảm giá khi mua từ 5 máy.", y_chinh: ["Cần 2 máy", "Cần hoá đơn công ty", "Hỏi giá khi mua 5 máy"], viec: [{ viec: "Gửi báo giá 2 máy cho quán", nguoi: "Bạn", han: "" }], dan_y: "- Nhu cầu\n- Hoá đơn\n- Giá sỉ", chep_loi: "[Người 1] Mai em gửi chị báo giá 2 máy nha.\n[Người 2] Ok em, nhớ xuất hoá đơn công ty giúp chị.", nguoi_tham_gia: [] },
  3: { tom_tat: "Độ co giãn của cầu theo giá, ví dụ giá xăng. Thầy dặn bài thi có 1 câu tính độ co giãn.", y_chinh: ["Độ co giãn của cầu", "Bài thi có câu tính co giãn"], viec: [{ viec: "Nộp bài tập chương 4", nguoi: "Bạn", han: "" }], dan_y: "- Co giãn\n  - Theo giá\n  - Ví dụ xăng", chep_loi: "Hôm nay mình học độ co giãn của cầu theo giá...", nguoi_tham_gia: [] },
};
const MAU_EN = {
  "Trưa ăn bún": "Noodle lunch", "ăn uống": "food", "Cà phê sáng": "Morning coffee", "cà phê": "coffee", "Lương tháng": "Monthly salary", "lương": "salary", "Họp giao ban": "Weekly sync", "Học tiếng Anh": "English class",
  "Ăn uống: 185.000đ\nĐi lại: 60.000đ": "Food: 185,000₫\nTransport: 60,000₫",
  "Bạn": "You", "Họp kế hoạch ra mắt tháng 11": "November launch planning meeting", "Dự án Relic": "Relic project",
  "Gặp khách mở quán cà phê": "Meeting a client opening a café", "Khách hàng": "Clients", "Kinh tế vi mô, buổi 7": "Microeconomics, lecture 7",
  "khách": "client", "Gửi báo giá 2 máy cho quán": "Send the café a quote for 2 devices", "Mai em gửi chị báo giá 2 máy nha": "I'll send you the quote for 2 devices tomorrow",
  "nhà cung cấp": "supplier", "Gửi báo giá thiết bị": "Send the equipment quote", "Nhắc nhà cung cấp gửi báo giá thiết bị": "Remind the supplier to send the equipment quote", "Thứ 6 anh gửi báo giá thiết bị cho em": "I'll send you the equipment quote on Friday",
  "nhóm nội dung": "content team", "Duyệt bài đăng ra mắt": "Approve the launch post", "Chị duyệt bài trước thứ 5 nha": "I'll approve the post before Thursday",
  "Gọi lại khách": "Call the client back", "Họp team 9h": "Team meeting at 9",
  "Nhóm chốt ra mắt bản thử ngày 15/11. Ngân sách quảng cáo giữ nguyên. Nhóm nội dung phụ trách nội dung, nhà cung cấp lo báo giá thiết bị.": "The team set the pilot launch for Nov 15. The ad budget stays the same. The content team handles content; the supplier handles the equipment quote.",
  "Ra mắt bản thử 15/11": "Pilot launch on Nov 15", "Mới bàn: ngày giao thiết bị: anh Hùng muốn thứ Sáu 13/11, chị Lan muốn thứ Hai 16/11": "Open: equipment delivery: Hung wants Fri Nov 13, Lan wants Mon Nov 16", "Ngân sách quảng cáo giữ nguyên": "Ad budget unchanged", "Nhóm nội dung lo nội dung": "Content team owns the content",
  "- Ra mắt\n  - Bản thử 15/11\n- Ngân sách\n- Phân công": "- Launch\n  - Pilot on Nov 15\n- Budget\n- Owners",
  "[Người 1] Mình chốt ra mắt bản thử ngày 15 tháng 11 nha. Anh ơi, báo giá thiết bị sao rồi anh?\n[Người 2] Thứ 6 anh gửi báo giá thiết bị cho em.\n[Người 1] Dạ. Relic, ghi việc nhắc nhà cung cấp gửi báo giá thứ Sáu.\n[Người 3] Chị duyệt bài trước thứ 5 nha.":
    "[Speaker 1] Let's lock the pilot launch for November 15. How's the equipment quote coming along?\n[Speaker 2] I'll send you the equipment quote on Friday.\n[Speaker 1] Great. Relic, remind the supplier to send the quote on Friday.\n[Speaker 3] I'll approve the post before Thursday.",
  "Người 1": "Speaker 1", "Người 2": "Speaker 2", "Người 3": "Speaker 3", "chủ trì": "host", "Chốt lịch ra mắt": "Set the launch date",
  "Relic, ghi việc nhắc nhà cung cấp gửi báo giá thứ Sáu.": "Relic, remind the supplier to send the quote on Friday.",
  "Nhà cung cấp": "Supplier", "Hứa gửi báo giá thứ 6": "Promised to send the quote on Friday", "Anh ơi, báo giá thiết bị sao rồi anh?": "How's the equipment quote coming along?",
  "Duyệt bài trước thứ 5": "Approves the post before Thursday",
  "Khách cần 2 máy cho quán, muốn xuất hoá đơn công ty và hỏi giảm giá khi mua từ 5 máy.": "The client needs 2 devices for the café, wants a company invoice and asked about a discount for 5 or more.",
  "Cần 2 máy": "Needs 2 devices", "Cần hoá đơn công ty": "Needs a company invoice", "Hỏi giá khi mua 5 máy": "Asked for a price on 5 devices",
  "- Nhu cầu\n- Hoá đơn\n- Giá sỉ": "- Needs\n- Invoice\n- Bulk price",
  "[Người 1] Mai em gửi chị báo giá 2 máy nha.\n[Người 2] Ok em, nhớ xuất hoá đơn công ty giúp chị.": "[Speaker 1] I'll send you the quote for 2 devices tomorrow.\n[Speaker 2] OK, please remember the company invoice.",
  "Độ co giãn của cầu theo giá, ví dụ giá xăng. Thầy dặn bài thi có 1 câu tính độ co giãn.": "Price elasticity of demand, with petrol prices as the example. The exam will have one elasticity calculation.",
  "Độ co giãn của cầu": "Elasticity of demand", "Bài thi có câu tính co giãn": "Exam includes an elasticity question", "Nộp bài tập chương 4": "Hand in chapter 4 homework",
  "- Co giãn\n  - Theo giá\n  - Ví dụ xăng": "- Elasticity\n  - Price\n  - Petrol example", "Hôm nay mình học độ co giãn của cầu theo giá...": "Today we covered price elasticity of demand...",
};
const dichMau = (x) => typeof x === "string" ? (MAU_EN[x] ?? x) : Array.isArray(x) ? x.map(dichMau) : x && typeof x === "object" ? Object.fromEntries(Object.entries(x).map(([k, v]) => [k, dichMau(v)])) : x;
if (typeof laEN !== "undefined" && laEN) {
  const goc = taoDuLieuMau;
  taoDuLieuMau = () => dichMau(goc());
  for (const k of Object.keys(BAN_GHI_MAU)) BAN_GHI_MAU[k] = dichMau(BAN_GHI_MAU[k]);
}

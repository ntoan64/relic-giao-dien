(function (g) {
  const loi = () => Promise.reject(new Error(document.documentElement.lang === "en" ? "This is the interface demo. It does not connect to a card." : "Đây là bản giới thiệu giao diện, không kết nối thẻ."));
  g.TheBle = { coDuoc: () => false, ketNoi: loi, ketNoiLai: loi };
})(typeof window !== "undefined" ? window : globalThis);

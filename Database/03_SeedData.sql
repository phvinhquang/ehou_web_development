/* ==================================================================
   DE 10 - WEBSITE THONG TIN DIEN TU CHO MOT CONG TY
   Tep 03: du lieu mau

   CHAY SAU 02_StoredProcedures.sql - tep nay GOI cac thu tuc do.

   DON HANG duoc dat bang chinh sp_DonHang_DatHang chu khong INSERT
   tay. Ly do: thu tuc do tru ton kho, sinh ma tra cuu va ghi nhat ky
   don. INSERT tay se cho ra du lieu mau khong nhat quan voi chinh
   nghiep vu cua he thong - ton kho khong tru, nhat ky trong.

   TEP NAY PHAI LUU UTF-8 KEM BOM.
   ================================================================== */

USE WebCongTyDB;
GO

SET QUOTED_IDENTIFIER ON;
GO


/* ============================================================
   1. TAI KHOAN

   Chuoi bam = SHA256(salt + mat khau), 64 ky tu hex thuong, dung
   thuat toan cua SecurityHelper.HashPassword. Muon doi mat khau mau
   thi phai tinh lai chuoi bam, khong sua tay chuoi nay duoc.
   ============================================================ */
INSERT INTO tblUser (Username, PasswordHash, PasswordSalt, FullName,
                     Email, DienThoai, DiaChi, Role)
VALUES
 (N'admin', N'a5367e6fb92fd4458c2f7cfb1557e56f3130fca1010ed4247ad660f65f465fbc',
  N'AxYbZtNtWMgkS8iEW3mf0A==',
  N'Phạm Hoàng Vinh Quang', N'admin@webcongty.vn',
  N'0335109989', N'Tầng 4, số 12 Lê Thánh Tông, Hà Nội',
  N'Admin'),
 (N'nv01', N'135e7050ccbbcbdf8433d14e4bd9ea6f59539f35e4dc016b56926826fe2e5805',
  N'h8F2TieYzim+HSGBBtjGMQ==',
  N'Đào Duy Tân', N'nv01@webcongty.vn',
  N'0332980328', N'Hà Nội',
  N'NhanVien'),
 (N'nv02', N'b698b463a7d08efc5ebe89f1e8ecbce3ed4098b4c068da497fa29d8d5c5434da',
  N'wFMTTUMLQ7hE2JBE9aI0Tw==',
  N'Trần Ngọc Tân', N'nv02@webcongty.vn',
  N'0906983338', N'Hà Nội',
  N'NhanVien'),
 (N'kh01', N'42e62f8826d8a8ce026f5a766de5a887af775da0410015387b20abd3632a2463',
  N'zmKHyfG9qYAZq26FyUXFDQ==',
  N'Phạm Xuân Thái', N'thai1230ktv@gmail.com',
  N'0913377676', N'Số 45 phố Huệ, Hai Bà Trưng, Hà Nội',
  N'KhachHang'),
 (N'kh02', N'4f2b8cecc0c4f3e8e73037ce5f95d3e64e83f4b2f7d33a2ff1953917b22a9c41',
  N'2/YmNRQCEOjMFIVmuuNDdA==',
  N'Nguyễn Đình Thắng', N'thangws@gmail.com',
  N'0397475866', N'Số 8 Nguyễn Trãi, Thanh Xuân, Hà Nội',
  N'KhachHang');
GO

PRINT N'  - Da them tai khoan: admin / nv01 / nv02 / kh01 / kh02';
GO


/* ============================================================
   2. LINH VUC HOAT DONG
   ============================================================ */
INSERT INTO tblLinhVuc (TenLinhVuc, DuongDan, MoTaNgan, NoiDung, ThuTu)
VALUES
 (N'Sản xuất thiết bị điện công nghiệp',
  N'san-xuat-thiet-bi-dien',
  N'Tủ điện phân phối, máy biến áp và khí cụ điện đạt tiêu chuẩn IEC, sản xuất tại nhà máy Hưng Yên.',
  N'<p>Nhà máy của công ty đặt tại Khu công nghiệp Yên Mỹ, Hưng Yên, với dây chuyền gia công tôn và sơn tĩnh điện đồng bộ.</p><h2>Năng lực sản xuất</h2><ul><li>Tủ điện phân phối tới cấp 4000 A</li><li>Máy biến áp khô và ngâm dầu tới 2500 kVA</li><li>Sản lượng khoảng 1.200 tủ mỗi năm</li></ul><p>Toàn bộ sản phẩm được thử nghiệm điện áp chịu đựng trước khi xuất xưởng.</p>',
  1),
 (N'Tự động hóa và điều khiển',
  N'tu-dong-hoa-va-dieu-khien',
  N'Thiết kế và tích hợp hệ thống điều khiển PLC, SCADA cho nhà máy sản xuất và trạm xử lý nước.',
  N'<p>Đội kỹ thuật tự động hóa của công ty đã triển khai hơn 80 hệ thống điều khiển cho các nhà máy trong nước.</p><h2>Phạm vi công việc</h2><ul><li>Lập trình PLC và màn hình HMI</li><li>Xây dựng hệ SCADA giám sát tập trung</li><li>Hiệu chỉnh biến tần và hệ truyền động</li></ul>',
  2),
 (N'Dịch vụ bảo trì và sửa chữa',
  N'dich-vu-bao-tri-sua-chua',
  N'Bảo trì định kỳ, sửa chữa sự cố và thay thế vật tư cho hệ thống điện – tự động hóa.',
  N'<p>Công ty nhận hợp đồng bảo trì theo năm, có cam kết thời gian có mặt tại hiện trường.</p><h2>Cam kết</h2><ul><li>Trong nội thành Hà Nội: có mặt trong 4 giờ</li><li>Các tỉnh phía Bắc: có mặt trong 24 giờ</li></ul>',
  3),
 (N'Tư vấn và đào tạo kỹ thuật',
  N'tu-van-va-dao-tao-ky-thuat',
  N'Tư vấn phương án đầu tư thiết bị và đào tạo vận hành cho đội kỹ thuật của khách hàng.',
  N'<p>Các khóa đào tạo được tổ chức tại xưởng thực hành của công ty hoặc trực tiếp tại nhà máy của khách hàng.</p>',
  4);
GO


/* ============================================================
   3. TRANG GIOI THIEU TINH
   ============================================================ */
INSERT INTO tblTrangTinh (TieuDe, DuongDan, NoiDung, ThuTu, HienMenu)
VALUES
 (N'Giới thiệu công ty',
  N'gioi-thieu',
  N'<p><strong>Công ty Cổ phần Thiết bị Công nghiệp Tân Phát</strong> được thành lập năm 2008, hoạt động trong lĩnh vực sản xuất thiết bị điện và tích hợp hệ thống tự động hóa cho nhà máy.</p><h2>Định hướng</h2><p>Công ty tập trung vào nhóm khách hàng là nhà máy sản xuất vừa và nhỏ, nơi mà một nhà cung cấp làm được cả phần thiết bị lẫn phần điều khiển sẽ tiết kiệm được nhiều chi phí phối hợp.</p><h2>Một vài con số</h2><ul><li>Hơn 180 nhân sự, trong đó 45 kỹ sư</li><li>Nhà máy 12.000 m² tại Hưng Yên</li><li>Đã phục vụ hơn 600 khách hàng doanh nghiệp</li></ul>',
  1, 1),
 (N'Lịch sử phát triển',
  N'lich-su-phat-trien',
  N'<h2>2008 – 2012</h2><p>Khởi đầu là một xưởng lắp ráp tủ điện tại Hà Nội với 12 nhân sự.</p><h2>2013 – 2018</h2><p>Đầu tư nhà máy tại Hưng Yên, bắt đầu sản xuất máy biến áp khô.</p><h2>2019 đến nay</h2><p>Mở rộng sang tích hợp hệ thống tự động hóa và dịch vụ bảo trì theo hợp đồng năm.</p>',
  2, 1),
 (N'Chính sách bảo hành',
  N'chinh-sach-bao-hanh',
  N'<h2>Thời hạn bảo hành</h2><table><thead><tr><th>Nhóm sản phẩm</th><th>Thời hạn</th></tr></thead><tbody><tr><td>Tủ điện phân phối</td><td>18 tháng</td></tr><tr><td>Máy biến áp</td><td>24 tháng</td></tr><tr><td>Thiết bị điều khiển</td><td>12 tháng</td></tr></tbody></table><h2>Không thuộc phạm vi bảo hành</h2><ul><li>Hỏng hóc do đấu nối sai điện áp</li><li>Thiết bị bị tháo niêm phong bởi đơn vị thứ ba</li></ul>',
  3, 1),
 (N'Điều khoản sử dụng website',
  N'dieu-khoan-su-dung',
  N'<p>Thông tin sản phẩm và giá niêm yết trên website mang tính tham khảo. Giá chính thức được xác nhận trong báo giá gửi cho khách hàng.</p><h2>Đặt hàng trực tuyến</h2><p>Đơn hàng đặt qua website được xem là đề nghị mua hàng. Đơn chỉ có hiệu lực sau khi nhân viên công ty xác nhận.</p>',
  4, 0);
GO


/* ============================================================
   4. LOAI SAN PHAM - CAY HAI CAP

   Chen loai goc truoc roi moi chen loai con, vi loai con phai tro
   duoc sang ma cua loai cha.
   ============================================================ */
INSERT INTO tblLoaiSanPham (MaLoaiCha, TenLoai, DuongDan, ThuTu)
VALUES
 (NULL, N'Thiết bị điện', N'thiet-bi-dien', 1),
 (NULL, N'Tự động hóa', N'tu-dong-hoa', 2),
 (NULL, N'Dịch vụ kỹ thuật', N'dich-vu-ky-thuat', 3);
GO

DECLARE @L_TBD INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'thiet-bi-dien');
DECLARE @L_TDH INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'tu-dong-hoa');
DECLARE @L_DV INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'dich-vu-ky-thuat');

INSERT INTO tblLoaiSanPham (MaLoaiCha, TenLoai, DuongDan, ThuTu)
VALUES
 (@L_TBD, N'Tủ điện phân phối', N'tu-dien-phan-phoi', 1),
 (@L_TBD, N'Máy biến áp', N'may-bien-ap', 2),
 (@L_TBD, N'Khí cụ điện', N'khi-cu-dien', 3),
 (@L_TDH, N'Bộ điều khiển PLC', N'bo-dieu-khien-plc', 1),
 (@L_TDH, N'Biến tần', N'bien-tan', 2),
 (@L_TDH, N'Cảm biến công nghiệp', N'cam-bien-cong-nghiep', 3),
 (@L_DV, N'Bảo trì định kỳ', N'bao-tri-dinh-ky', 1),
 (@L_DV, N'Đào tạo vận hành', N'dao-tao-van-hanh', 2);
GO


/* ============================================================
   5. SAN PHAM VA DICH VU

   Hai dong cuoi la DICH VU: cot TonKho de NULL theo rang buoc
   CK_tblSanPham_KhoDV, va thu tuc dat hang bo qua buoc tru kho voi
   nhung dong nay.
   ============================================================ */
DECLARE @L_TBD INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'thiet-bi-dien');
DECLARE @L_TU INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'tu-dien-phan-phoi');
DECLARE @L_BA INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'may-bien-ap');
DECLARE @L_KC INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'khi-cu-dien');
DECLARE @L_TDH INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'tu-dong-hoa');
DECLARE @L_PLC INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'bo-dieu-khien-plc');
DECLARE @L_BT INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'bien-tan');
DECLARE @L_CB INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'cam-bien-cong-nghiep');
DECLARE @L_DV INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'dich-vu-ky-thuat');
DECLARE @L_BTR INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'bao-tri-dinh-ky');
DECLARE @L_DT INT = (SELECT MaLoai FROM tblLoaiSanPham WHERE DuongDan = N'dao-tao-van-hanh');

DECLARE @LV1 INT = (SELECT MaLinhVuc FROM tblLinhVuc WHERE DuongDan = N'san-xuat-thiet-bi-dien');
DECLARE @LV2 INT = (SELECT MaLinhVuc FROM tblLinhVuc WHERE DuongDan = N'tu-dong-hoa-va-dieu-khien');
DECLARE @LV3 INT = (SELECT MaLinhVuc FROM tblLinhVuc WHERE DuongDan = N'dich-vu-bao-tri-sua-chua');
DECLARE @LV4 INT = (SELECT MaLinhVuc FROM tblLinhVuc WHERE DuongDan = N'tu-van-va-dao-tao-ky-thuat');

INSERT INTO tblSanPham (MaLoai, MaLinhVuc, TenSanPham, DuongDan, MaSKU,
                        MoTaNgan, NoiDung, DonGia, GiaKhuyenMai,
                        TonKho, LaDichVu, NoiBat, TrangThai)
VALUES
 (@L_TU, @LV1, N'Tủ điện phân phối MSB 1600A',
  N'tu-dien-phan-phoi-msb-1600a', N'TP-MSB-1600',
  N'Tủ phân phối tổng dùng cho nhà máy công suất trung bình, thanh cái đồng 1600 A.',
  N'<p>Vỏ tủ tôn dày 2,0 mm sơn tĩnh điện, cấp bảo vệ IP54.</p><h2>Thông số chính</h2><ul><li>Dòng định mức: 1600 A</li><li>Điện áp: 380/415 V</li><li>Cấp bảo vệ: IP54</li><li>Thanh cái: đồng nguyên chất</li></ul><p>Tủ được thử nghiệm điện áp chịu đựng 2,5 kV trong 1 phút trước khi xuất xưởng.</p>',
  185000000, NULL, 6, 0, 1, 2),
 (@L_TU, @LV1, N'Tủ điện phân phối MSB 800A',
  N'tu-dien-phan-phoi-msb-800a', N'TP-MSB-0800',
  N'Tủ phân phối cho xưởng sản xuất quy mô nhỏ, thanh cái đồng 800 A.',
  N'<p>Cấu hình gọn, phù hợp xưởng có công suất đặt dưới 500 kVA.</p><ul><li>Dòng định mức: 800 A</li><li>Cấp bảo vệ: IP54</li></ul>',
  96000000, 89000000, 11, 0, 1, 2),
 (@L_BA, @LV1, N'Máy biến áp khô 1000 kVA',
  N'may-bien-ap-kho-1000-kva', N'TP-TRF-1000D',
  N'Máy biến áp khô kiểu đúc epoxy, tổn hao thấp, dùng trong nhà.',
  N'<p>Máy biến áp khô không dùng dầu nên đặt được trong nhà mà không cần hố thu dầu và hệ chống cháy riêng.</p><h2>Thông số</h2><ul><li>Công suất: 1000 kVA</li><li>Điện áp: 22/0,4 kV</li><li>Tổ nối dây: Dyn11</li></ul>',
  420000000, NULL, 3, 0, 1, 2),
 (@L_BA, @LV1, N'Máy biến áp ngâm dầu 400 kVA',
  N'may-bien-ap-ngam-dau-400-kva', N'TP-TRF-0400O',
  N'Máy biến áp ngâm dầu kiểu kín, dùng cho trạm ngoài trời.',
  N'<p>Thùng cánh sóng, không cần bảo dưỡng dầu định kỳ.</p><ul><li>Công suất: 400 kVA</li><li>Điện áp: 22/0,4 kV</li></ul>',
  168000000, NULL, 5, 0, 0, 2),
 (@L_KC, @LV1, N'Aptomat khối MCCB 250A 3P',
  N'aptomat-khoi-mccb-250a-3p', N'TP-MCCB-250',
  N'Aptomat khối ba pha, dòng cắt 36 kA, dùng trong tủ phân phối.',
  N'<p>Dùng làm thiết bị bảo vệ nhánh trong tủ phân phối tổng.</p><ul><li>Dòng định mức: 250 A</li><li>Dòng cắt: 36 kA</li></ul>',
  4850000, 4390000, 84, 0, 0, 2),
 (@L_KC, @LV1, N'Khởi động từ 65A cuộn hút 220V',
  N'khoi-dong-tu-65a-220v', N'TP-CTT-065',
  N'Khởi động từ dùng cho động cơ tới 30 kW, cuộn hút 220 V AC.',
  N'<p>Tiếp điểm bạc, tuổi thọ cơ khí 10 triệu lần đóng cắt.</p>',
  1180000, NULL, 156, 0, 0, 2),
 (@L_PLC, @LV2, N'Bộ điều khiển PLC 32 I/O',
  N'bo-dieu-khien-plc-32-io', N'TP-PLC-032',
  N'PLC compact 32 đầu vào ra, có cổng Ethernet, phù hợp dây chuyền nhỏ.',
  N'<p>Hỗ trợ Modbus TCP và Modbus RTU, lập trình bằng phần mềm miễn phí của nhà sản xuất.</p><h2>Cấu hình</h2><ul><li>16 đầu vào số, 16 đầu ra relay</li><li>1 cổng Ethernet, 1 cổng RS-485</li><li>Bộ nhớ chương trình 128 kB</li></ul>',
  12400000, NULL, 24, 0, 1, 2),
 (@L_PLC, @LV2, N'Màn hình HMI 10 inch',
  N'man-hinh-hmi-10-inch', N'TP-HMI-100',
  N'Màn hình cảm ứng 10 inch, độ phân giải 1024×600, dùng cùng PLC.',
  N'<p>Vỏ nhựa chống dầu, mặt trước đạt IP65 nên lắp được trên cánh tủ ngoài xưởng.</p>',
  9800000, 8900000, 18, 0, 0, 2),
 (@L_BT, @LV2, N'Biến tần 22 kW ba pha',
  N'bien-tan-22-kw-ba-pha', N'TP-VFD-022',
  N'Biến tần điều khiển vector, dùng cho bơm và quạt công suất 22 kW.',
  N'<p>Có sẵn chức năng PID để điều khiển áp lực đường ống mà không cần thêm bộ điều khiển ngoài.</p><ul><li>Công suất: 22 kW</li><li>Điện áp: 380 V ba pha</li><li>Truyền thông: Modbus RTU</li></ul>',
  28500000, NULL, 9, 0, 1, 2),
 (@L_BT, @LV2, N'Biến tần 5,5 kW ba pha',
  N'bien-tan-5-5-kw-ba-pha', N'TP-VFD-055',
  N'Biến tần cỡ nhỏ cho băng tải và máy công cụ.',
  N'<p>Kích thước gọn, gắn thanh DIN hoặc bắt vít trực tiếp vào tủ.</p>',
  8600000, NULL, 31, 0, 0, 2),
 (@L_CB, @LV2, N'Cảm biến áp suất 0–10 bar',
  N'cam-bien-ap-suat-0-10-bar', N'TP-SEN-P010',
  N'Cảm biến áp suất đầu ra 4–20 mA, ren G1/4, dùng cho hệ bơm nước.',
  N'<p>Thân thép không gỉ 316L, chịu được môi trường ẩm.</p>',
  2450000, NULL, 62, 0, 0, 2),
 (@L_CB, @LV2, N'Cảm biến nhiệt độ PT100',
  N'cam-bien-nhiet-do-pt100', N'TP-SEN-T100',
  N'Đầu dò nhiệt PT100 ba dây, que dò 200 mm, dải đo −50 đến 400 °C.',
  N'<p>Dùng cho lò sấy và đường ống hơi.</p>',
  1350000, NULL, 0, 0, 0, 2),
 (@L_BTR, @LV3, N'Hợp đồng bảo trì hệ thống điện – 1 năm',
  N'hop-dong-bao-tri-he-thong-dien-1-nam', N'TP-SRV-MA01',
  N'Bảo trì định kỳ bốn lần một năm cho hệ thống điện của một nhà máy.',
  N'<p>Gói dịch vụ gồm bốn lần kiểm tra định kỳ và hỗ trợ sự cố không giới hạn số lần trong thời hạn hợp đồng.</p><h2>Nội dung mỗi lần bảo trì</h2><ul><li>Đo nhiệt bằng camera nhiệt toàn bộ điểm nối</li><li>Siết lại tiếp điểm, vệ sinh tủ</li><li>Kiểm tra thông số bảo vệ của aptomat</li><li>Báo cáo tình trạng kèm ảnh</li></ul><p>Giá trên áp dụng cho nhà máy có một trạm biến áp và dưới 10 tủ phân phối.</p>',
  72000000, 66000000, NULL, 1, 1, 2),
 (@L_DT, @LV4, N'Khóa đào tạo vận hành biến tần – 3 ngày',
  N'khoa-dao-tao-van-hanh-bien-tan-3-ngay', N'TP-SRV-TR01',
  N'Khóa ba ngày cho tối đa 10 học viên, học tại xưởng thực hành.',
  N'<p>Học viên tự cài đặt và chạy thử biến tần trên mô hình bơm nước.</p><h2>Nội dung</h2><ul><li>Ngày 1: nguyên lý và đấu nối</li><li>Ngày 2: cài tham số, chạy thử</li><li>Ngày 3: chẩn đoán lỗi thường gặp</li></ul>',
  24000000, NULL, NULL, 1, 0, 2),
 (@L_KC, @LV1, N'Rơ le nhiệt 40–63A',
  N'ro-le-nhiet-40-63a', N'TP-THR-063',
  N'Rơ le nhiệt bảo vệ quá tải, dải đặt 40–63 A.',
  N'<p>Dùng kèm khởi động từ cùng dải dòng.</p>',
  680000, NULL, 40, 0, 0, 1),
 (@L_KC, @LV1, N'Công tắc tơ 25A cuộn hút 220V',
  N'cong-tac-to-25a-cuon-hut-220v', N'TP-CTT-025',
  N'Công tắc tơ ba cực 25 A, cuộn hút 220 VAC, gắn thanh DIN.',
  N'<p>Dùng đóng cắt động cơ ba pha công suất nhỏ và tải điện trở.</p>',
  420000, NULL, 120, 0, 0, 2),
 (@L_KC, @LV1, N'Aptomat MCB 2P 16A',
  N'aptomat-mcb-2p-16a', N'TP-MCB-216',
  N'Aptomat hai cực 16 A, dòng cắt 6 kA, đặc tính C.',
  N'<p>Bảo vệ quá tải và ngắn mạch cho mạch chiếu sáng và ổ cắm.</p>',
  165000, 149000, 300, 0, 0, 2),
 (@L_KC, @LV1, N'Nút nhấn dừng khẩn cấp Ø40',
  N'nut-nhan-dung-khan-cap-d40', N'TP-EST-040',
  N'Nút dừng khẩn cấp đầu nấm đỏ, tự giữ, một tiếp điểm thường đóng.',
  N'<p>Lắp trên tủ điều khiển máy để cắt nguồn ngay khi có sự cố.</p>',
  95000, NULL, 200, 0, 0, 2),
 (@L_CB, @LV2, N'Cảm biến tiệm cận điện cảm M18',
  N'cam-bien-tiem-can-dien-cam-m18', N'TP-SEN-M18',
  N'Cảm biến tiệm cận M18, khoảng cách phát hiện 8 mm, ngõ ra PNP.',
  N'<p>Phát hiện vật kim loại trên băng tải mà không cần tiếp xúc.</p>',
  390000, NULL, 85, 0, 0, 2),
 (@L_CB, @LV2, N'Cảm biến tiệm cận điện dung M30',
  N'cam-bien-tiem-can-dien-dung-m30', N'TP-SEN-M30',
  N'Cảm biến điện dung M30, phát hiện cả vật liệu phi kim, ngõ ra NPN.',
  N'<p>Dùng phát hiện mức bột, hạt hoặc chất lỏng trong thùng chứa.</p>',
  640000, NULL, 40, 0, 0, 2),
 (@L_CB, @LV2, N'Cảm biến quang thu phát chung',
  N'cam-bien-quang-thu-phat-chung', N'TP-SEN-OPT',
  N'Cảm biến quang phản xạ khuếch tán, khoảng cách 300 mm, có giá đỡ.',
  N'<p>Đếm sản phẩm và phát hiện vật thể trên dây chuyền đóng gói.</p>',
  520000, 490000, 60, 0, 0, 2),
 (@L_KC, @LV3, N'Đồng hồ vạn năng số cầm tay',
  N'dong-ho-van-nang-so-cam-tay', N'TP-DMM-001',
  N'Đo điện áp, dòng điện, điện trở, thông mạch; màn hình LCD.',
  N'<p>Dụng cụ cơ bản cho kỹ thuật viên bảo trì và sửa chữa điện.</p>',
  280000, NULL, 75, 0, 0, 2),
 (@L_BA, @LV1, N'Máy biến áp một pha treo cột 25 kVA',
  N'may-bien-ap-mot-pha-treo-cot-25kva', N'TP-TRF-025P',
  N'Máy biến áp phân phối một pha ngâm dầu, 22/0,23 kV, công suất 25 kVA.',
  N'<p>Cấp điện cho cụm dân cư nhỏ và trạm bơm.</p>',
  32000000, NULL, 6, 0, 0, 2),
 (@L_TU, @LV2, N'Bảng điều khiển công tắc chuyển mạch',
  N'bang-dieu-khien-cong-tac-chuyen-mach', N'TP-CTL-004',
  N'Bảng điều khiển bốn công tắc xoay chọn chế độ tay hoặc tự động.',
  N'<p>Lắp ở mặt tủ để chọn chế độ vận hành bơm và quạt.</p>',
  2400000, NULL, 12, 0, 0, 2);
GO


/* ============================================================
   6. CHUYEN MUC TIN TUC
   ============================================================ */
INSERT INTO tblChuyenMucTin (TenChuyenMuc, DuongDan, ThuTu)
VALUES
 (N'Tin công ty', N'tin-cong-ty', 1),
 (N'Tin ngành', N'tin-nganh', 2),
 (N'Tuyển dụng', N'tuyen-dung', 3);
GO


/* ============================================================
   7. TIN TUC

   Bay tin da dang va mot ban nhap. Ban nhap de kiem tra rang tin
   chua dang KHONG doc duoc tu phia cong khai.
   ============================================================ */
DECLARE @CM_CT INT = (SELECT MaChuyenMuc FROM tblChuyenMucTin WHERE DuongDan = N'tin-cong-ty');
DECLARE @CM_NG INT = (SELECT MaChuyenMuc FROM tblChuyenMucTin WHERE DuongDan = N'tin-nganh');
DECLARE @CM_TD INT = (SELECT MaChuyenMuc FROM tblChuyenMucTin WHERE DuongDan = N'tuyen-dung');

DECLARE @U_admin INT = (SELECT UserID FROM tblUser WHERE Username = N'admin');
DECLARE @U_nv01 INT = (SELECT UserID FROM tblUser WHERE Username = N'nv01');
DECLARE @U_nv02 INT = (SELECT UserID FROM tblUser WHERE Username = N'nv02');
DECLARE @U_kh01 INT = (SELECT UserID FROM tblUser WHERE Username = N'kh01');
DECLARE @U_kh02 INT = (SELECT UserID FROM tblUser WHERE Username = N'kh02');

INSERT INTO tblTin (MaChuyenMuc, TieuDe, DuongDan, TomTat, NoiDung,
                    NoiBat, TrangThai, TacGia, NgayTao, NgayDang)
VALUES
 (@CM_CT, N'Tân Phát khánh thành dây chuyền sơn tĩnh điện mới tại Hưng Yên',
  N'khanh-thanh-day-chuyen-son-tinh-dien-moi',
  N'Dây chuyền mới nâng công suất sơn vỏ tủ lên 60 tủ một ngày, giảm thời gian giao hàng khoảng hai tuần.',
  N'<p>Sáng nay, công ty đã khánh thành dây chuyền sơn tĩnh điện tự động tại nhà máy Yên Mỹ, Hưng Yên.</p><h2>Năng lực sau đầu tư</h2><p>Dây chuyền nâng công suất xử lý vỏ tủ từ 25 lên <strong>60 tủ mỗi ngày</strong>, đồng thời ổn định độ dày lớp sơn nhờ buồng phun kín.</p><ul><li>Buồng phun tự động 8 súng</li><li>Lò sấy hầm dài 24 m</li><li>Hệ thu hồi bột sơn, giảm thất thoát còn dưới 3%</li></ul><p>Theo đại diện công ty, thời gian giao tủ điện cho khách hàng sẽ giảm khoảng hai tuần so với trước.</p>',
  1, 2, @U_admin, DATEADD(DAY, -24, GETDATE()), DATEADD(DAY, -24, GETDATE())),
 (@CM_CT, N'Tân Phát hoàn thành hệ thống SCADA cho nhà máy nước Sông Đà',
  N'hoan-thanh-he-thong-scada-nha-may-nuoc',
  N'Hệ thống giám sát tập trung 3 trạm bơm, thay thế cách ghi chép thủ công trước đây.',
  N'<p>Công ty vừa bàn giao hệ thống SCADA giám sát ba trạm bơm cho một nhà máy nước tại Hòa Bình.</p><h2>Phạm vi</h2><ul><li>Lập trình 3 tủ PLC tại trạm bơm</li><li>Truyền dữ liệu về phòng điều khiển trung tâm</li><li>Lưu lịch sử vận hành 2 năm</li></ul><p>Sau khi đưa vào chạy, vận hành viên theo dõi được lưu lượng và áp lực của cả ba trạm trên một màn hình.</p>',
  1, 2, @U_nv01, DATEADD(DAY, -21, GETDATE()), DATEADD(DAY, -21, GETDATE())),
 (@CM_NG, N'Tiêu chuẩn hiệu suất tối thiểu cho máy biến áp phân phối',
  N'tieu-chuan-hieu-suat-may-bien-ap-phan-phoi',
  N'Quy định mới nâng mức tổn hao cho phép, ảnh hưởng tới lựa chọn máy biến áp trong các dự án từ năm sau.',
  N'<p>Mức tổn hao không tải cho phép của máy biến áp phân phối sẽ được siết lại theo lộ trình.</p><p>Với dải công suất 1000 kVA, mức tổn hao không tải phải giảm khoảng 10% so với quy định hiện hành.</p><blockquote><p>Chủ đầu tư nên tính cả chi phí tổn hao trong 20 năm vận hành, không chỉ giá mua ban đầu.</p></blockquote>',
  0, 2, @U_nv01, DATEADD(DAY, -18, GETDATE()), DATEADD(DAY, -18, GETDATE())),
 (@CM_NG, N'Giá đồng tăng ảnh hưởng tới chi phí sản xuất tủ điện',
  N'gia-dong-tang-anh-huong-chi-phi-tu-dien',
  N'Đồng chiếm tỉ trọng lớn trong giá thành thanh cái và cuộn dây, mức tăng gần đây khiến báo giá phải rút ngắn thời hạn hiệu lực.',
  N'<p>Giá đồng trên thị trường thế giới tăng liên tục ba tháng qua.</p><p>Do đồng chiếm phần đáng kể trong giá thành thanh cái và cuộn dây máy biến áp, nhiều nhà sản xuất đã rút thời hạn hiệu lực báo giá từ 30 ngày xuống 15 ngày.</p>',
  0, 2, @U_admin, DATEADD(DAY, -15, GETDATE()), DATEADD(DAY, -15, GETDATE())),
 (@CM_CT, N'Chương trình bảo hành mở rộng cho tủ điện xuất xưởng năm nay',
  N'chuong-trinh-bao-hanh-mo-rong-tu-dien',
  N'Khách hàng ký hợp đồng bảo trì năm được cộng thêm 6 tháng bảo hành cho tủ điện.',
  N'<p>Từ quý này, tủ điện xuất xưởng được cộng thêm 6 tháng bảo hành nếu khách hàng đồng thời ký hợp đồng bảo trì định kỳ.</p><p>Chương trình áp dụng cho cả tủ phân phối tổng và tủ điều khiển.</p>',
  0, 2, @U_nv02, DATEADD(DAY, -12, GETDATE()), DATEADD(DAY, -12, GETDATE())),
 (@CM_TD, N'Tuyển 05 kỹ sư tự động hóa làm việc tại Hà Nội',
  N'tuyen-05-ky-su-tu-dong-hoa',
  N'Yêu cầu kinh nghiệm lập trình PLC từ một năm, chấp nhận sinh viên mới tốt nghiệp có đồ án liên quan.',
  N'<p>Công ty cần tuyển 05 kỹ sư cho bộ phận tự động hóa.</p><h2>Yêu cầu</h2><ul><li>Tốt nghiệp ngành Điện, Tự động hóa hoặc Cơ điện tử</li><li>Đọc được sơ đồ điện và tài liệu kỹ thuật tiếng Anh</li><li>Sẵn sàng đi công trường tại các tỉnh phía Bắc</li></ul><h2>Quyền lợi</h2><ul><li>Lương thỏa thuận theo năng lực</li><li>Được đào tạo tại xưởng thực hành của công ty</li></ul>',
  0, 2, @U_admin, DATEADD(DAY, -9, GETDATE()), DATEADD(DAY, -9, GETDATE())),
 (@CM_TD, N'Tuyển 02 nhân viên kinh doanh thiết bị điện',
  N'tuyen-02-nhan-vien-kinh-doanh-thiet-bi-dien',
  N'Phụ trách nhóm khách hàng nhà máy sản xuất tại khu vực Hà Nội và các tỉnh lân cận.',
  N'<p>Công việc gồm tìm kiếm khách hàng mới, lập báo giá và theo dõi đơn hàng tới khi giao xong.</p><ul><li>Ưu tiên người có kiến thức cơ bản về thiết bị điện</li><li>Có phương tiện đi lại</li></ul>',
  0, 2, @U_nv02, DATEADD(DAY, -6, GETDATE()), DATEADD(DAY, -6, GETDATE())),
 (@CM_CT, N'Ghi chép nội bộ về kế hoạch mở rộng kho vật tư',
  N'ghi-chep-ke-hoach-mo-rong-kho-vat-tu',
  N'Bản nháp, chưa đăng.',
  N'<p>Nội dung đang soạn, chưa hoàn chỉnh.</p>',
  0, 1, @U_admin, DATEADD(DAY, -3, GETDATE()), NULL);
GO


/* ============================================================
   8. DON HANG

   Dat bang chinh sp_DonHang_DatHang, roi day trang thai bang
   sp_DonHang_DoiTrangThai. Nho vay du lieu mau di dung qua nghiep vu
   that: ton kho duoc tru, ma tra cuu duoc sinh, nhat ky don co dong.
   ============================================================ */
DECLARE @U_kh01 INT = (SELECT UserID FROM tblUser WHERE Username = N'kh01');
DECLARE @U_kh02 INT = (SELECT UserID FROM tblUser WHERE Username = N'kh02');
DECLARE @U_nv01 INT = (SELECT UserID FROM tblUser WHERE Username = N'nv01');
DECLARE @U_admin INT = (SELECT UserID FROM tblUser WHERE Username = N'admin');

DECLARE @SP_MSB800 INT = (SELECT MaSanPham FROM tblSanPham WHERE MaSKU = N'TP-MSB-0800');
DECLARE @SP_MCCB   INT = (SELECT MaSanPham FROM tblSanPham WHERE MaSKU = N'TP-MCCB-250');
DECLARE @SP_VFD22  INT = (SELECT MaSanPham FROM tblSanPham WHERE MaSKU = N'TP-VFD-022');
DECLARE @SP_PLC32  INT = (SELECT MaSanPham FROM tblSanPham WHERE MaSKU = N'TP-PLC-032');
DECLARE @SP_BAOTRI INT = (SELECT MaSanPham FROM tblSanPham WHERE MaSKU = N'TP-SRV-MA01');
DECLARE @SP_CTT65  INT = (SELECT MaSanPham FROM tblSanPham WHERE MaSKU = N'TP-CTT-065');

DECLARE @Ma NVARCHAR(20), @TB NVARCHAR(300), @Don INT, @ok INT;
DECLARE @Ket TABLE (KetQua INT);

/* ---- Don 1: Don da giao xong - dung de tinh doanh thu trong bao cao ---- */
DECLARE @Gio1 XML = CAST(N'<gio><mh sp="' + CAST(@SP_MSB800 AS NVARCHAR(10)) + '" sl="1"/><mh sp="' + CAST(@SP_MCCB AS NVARCHAR(10)) + '" sl="4"/></gio>' AS XML);
DELETE FROM @Ket;
INSERT INTO @Ket (KetQua)
EXEC sp_DonHang_DatHang
     @MaKhachHang = @U_kh01,
     @HoTen = N'Phạm Xuân Thái',
     @DienThoai = N'0913377676',
     @Email = N'thai1230ktv@gmail.com',
     @DiaChiGiao = N'Số 45 phố Huệ, Hai Bà Trưng, Hà Nội',
     @GhiChu = N'Giao trong giờ hành chính, gọi trước 30 phút.',
     @GioHang = @Gio1,
     @MaDonHienThi = @Ma OUTPUT,
     @ThongBao = @TB OUTPUT;
SET @Don = (SELECT TOP 1 KetQua FROM @Ket);
PRINT N'  - Don 1: ' + ISNULL(@Ma, N'(loi)') + N' - ' + @TB;

DELETE FROM @Ket;
INSERT INTO @Ket (KetQua)
EXEC sp_DonHang_DoiTrangThai @MaDonHang = @Don,
     @TrangThaiMoi = 2, @NguoiThucHien = @U_nv01,
     @LyDo = NULL, @ThongBao = @TB OUTPUT;
SET @ok = (SELECT TOP 1 KetQua FROM @Ket);
IF @ok <> 1 PRINT N'    *** doi trang thai 2 that bai: ' + @TB;
DELETE FROM @Ket;
INSERT INTO @Ket (KetQua)
EXEC sp_DonHang_DoiTrangThai @MaDonHang = @Don,
     @TrangThaiMoi = 3, @NguoiThucHien = @U_nv01,
     @LyDo = NULL, @ThongBao = @TB OUTPUT;
SET @ok = (SELECT TOP 1 KetQua FROM @Ket);
IF @ok <> 1 PRINT N'    *** doi trang thai 3 that bai: ' + @TB;
DELETE FROM @Ket;
INSERT INTO @Ket (KetQua)
EXEC sp_DonHang_DoiTrangThai @MaDonHang = @Don,
     @TrangThaiMoi = 4, @NguoiThucHien = @U_nv01,
     @LyDo = NULL, @ThongBao = @TB OUTPUT;
SET @ok = (SELECT TOP 1 KetQua FROM @Ket);
IF @ok <> 1 PRINT N'    *** doi trang thai 4 that bai: ' + @TB;

/* ---- Don 2: Don da xac nhan, dang cho giao ---- */
DECLARE @Gio2 XML = CAST(N'<gio><mh sp="' + CAST(@SP_VFD22 AS NVARCHAR(10)) + '" sl="2"/><mh sp="' + CAST(@SP_PLC32 AS NVARCHAR(10)) + '" sl="1"/></gio>' AS XML);
DELETE FROM @Ket;
INSERT INTO @Ket (KetQua)
EXEC sp_DonHang_DatHang
     @MaKhachHang = @U_kh02,
     @HoTen = N'Nguyễn Đình Thắng',
     @DienThoai = N'0397475866',
     @Email = N'thangws@gmail.com',
     @DiaChiGiao = N'Số 8 Nguyễn Trãi, Thanh Xuân, Hà Nội',
     @GhiChu = NULL,
     @GioHang = @Gio2,
     @MaDonHienThi = @Ma OUTPUT,
     @ThongBao = @TB OUTPUT;
SET @Don = (SELECT TOP 1 KetQua FROM @Ket);
PRINT N'  - Don 2: ' + ISNULL(@Ma, N'(loi)') + N' - ' + @TB;

DELETE FROM @Ket;
INSERT INTO @Ket (KetQua)
EXEC sp_DonHang_DoiTrangThai @MaDonHang = @Don,
     @TrangThaiMoi = 2, @NguoiThucHien = @U_nv01,
     @LyDo = NULL, @ThongBao = @TB OUTPUT;
SET @ok = (SELECT TOP 1 KetQua FROM @Ket);
IF @ok <> 1 PRINT N'    *** doi trang thai 2 that bai: ' + @TB;

/* ---- Don 3: Don moi, con cho xac nhan - va la don cua KHACH KHONG DANG NHAP ---- */
DECLARE @Gio3 XML = CAST(N'<gio><mh sp="' + CAST(@SP_CTT65 AS NVARCHAR(10)) + '" sl="10"/></gio>' AS XML);
DELETE FROM @Ket;
INSERT INTO @Ket (KetQua)
EXEC sp_DonHang_DatHang
     @MaKhachHang = NULL,
     @HoTen = N'Trần Quốc Dũng',
     @DienThoai = N'0903111222',
     @Email = N'dungtq@xuongco.com',
     @DiaChiGiao = N'Lô 7 KCN Quang Minh, Mê Linh, Hà Nội',
     @GhiChu = N'Khách đặt không đăng nhập, tra cứu đơn bằng mã.',
     @GioHang = @Gio3,
     @MaDonHienThi = @Ma OUTPUT,
     @ThongBao = @TB OUTPUT;
SET @Don = (SELECT TOP 1 KetQua FROM @Ket);
PRINT N'  - Don 3: ' + ISNULL(@Ma, N'(loi)') + N' - ' + @TB;


/* ---- Don 4: Don bi huy - kiem tra viec TRA LAI TON KHO (day la dich vu nen khong tru kho) ---- */
DECLARE @Gio4 XML = CAST(N'<gio><mh sp="' + CAST(@SP_BAOTRI AS NVARCHAR(10)) + '" sl="1"/></gio>' AS XML);
DELETE FROM @Ket;
INSERT INTO @Ket (KetQua)
EXEC sp_DonHang_DatHang
     @MaKhachHang = @U_kh01,
     @HoTen = N'Phạm Xuân Thái',
     @DienThoai = N'0913377676',
     @Email = N'thai1230ktv@gmail.com',
     @DiaChiGiao = N'Số 45 phố Huệ, Hai Bà Trưng, Hà Nội',
     @GhiChu = NULL,
     @GioHang = @Gio4,
     @MaDonHienThi = @Ma OUTPUT,
     @ThongBao = @TB OUTPUT;
SET @Don = (SELECT TOP 1 KetQua FROM @Ket);
PRINT N'  - Don 4: ' + ISNULL(@Ma, N'(loi)') + N' - ' + @TB;

DELETE FROM @Ket;
INSERT INTO @Ket (KetQua)
EXEC sp_DonHang_DoiTrangThai @MaDonHang = @Don,
     @TrangThaiMoi = 5, @NguoiThucHien = @U_admin,
     @LyDo = N'Khách đổi kế hoạch đầu tư, xin hủy hợp đồng bảo trì năm nay.', @ThongBao = @TB OUTPUT;
SET @ok = (SELECT TOP 1 KetQua FROM @Ket);
IF @ok <> 1 PRINT N'    *** doi trang thai 5 that bai: ' + @TB;

GO


/* ============================================================
   8b. ANH DAI DIEN

   Gan theo MaSKU va DuongDan - cac cot co rang buoc UNIQUE - thay vi
   sua cac cau INSERT o tren. Sua INSERT thi phai chen dung gia tri vao
   dung vi tri o tung dong VALUES, lech mot dong la sai anh ca ban ghi
   ma khong bao loi gi.

   Moi san pham deu co anh (TP-HMI-100, TP-THR-063 va 9 san pham bo sung sau cung deu co).

   Nguon va giay phep tung anh ghi day du trong
   Static/images/NGUON_ANH.md.
   ============================================================ */

/* ---- San pham ---- */
DECLARE @AnhSanPham TABLE (Khoa NVARCHAR(280) PRIMARY KEY, Tep NVARCHAR(250));

INSERT INTO @AnhSanPham (Khoa, Tep) VALUES
 (N'TP-MSB-1600', N'tu-dien-phan-phoi.jpg'),
 (N'TP-MSB-0800', N'tu-dien-msb.jpg'),
 (N'TP-TRF-1000D', N'may-bien-ap-kho.jpg'),
 (N'TP-TRF-0400O', N'may-bien-ap-dau.jpg'),
 (N'TP-MCCB-250', N'aptomat-mccb.jpg'),
 (N'TP-CTT-065', N'khoi-dong-tu.jpg'),
 (N'TP-PLC-032', N'bo-dieu-khien-plc.jpg'),
 (N'TP-VFD-022', N'bien-tan.jpg'),
 (N'TP-VFD-055', N'bien-tan.jpg'),
 (N'TP-SEN-P010', N'cam-bien-ap-suat.jpg'),
 (N'TP-SEN-T100', N'cam-bien-ap-suat.jpg'),
 (N'TP-SRV-MA01', N'dich-vu-bao-tri.jpg'),
 (N'TP-SRV-TR01', N'dao-tao-ky-thuat.jpg'),
 (N'TP-HMI-100', N'man-hinh-hmi.jpg'),
 (N'TP-THR-063', N'ro-le-nhiet.jpg'),
 (N'TP-CTT-025', N'cong-tac-to-25a.jpg'),
 (N'TP-MCB-216', N'mcb-2p-16a.jpg'),
 (N'TP-EST-040', N'nut-dung-khan-cap.jpg'),
 (N'TP-SEN-M18', N'cam-bien-tiem-can-m18.jpg'),
 (N'TP-SEN-M30', N'cam-bien-tiem-can-m30.jpg'),
 (N'TP-SEN-OPT', N'cam-bien-quang.jpg'),
 (N'TP-DMM-001', N'dong-ho-van-nang.jpg'),
 (N'TP-TRF-025P', N'may-bien-ap-tren-cot.jpg'),
 (N'TP-CTL-004', N'bang-dieu-khien-chuyen-mach.jpg');

UPDATE t
SET    t.AnhDaiDien = N'Static/images/' + a.Tep
FROM   tblSanPham t INNER JOIN @AnhSanPham a ON a.Khoa = t.MaSKU;

/* ---- Linh vuc ---- */
DECLARE @AnhLinhVuc TABLE (Khoa NVARCHAR(280) PRIMARY KEY, Tep NVARCHAR(250));

INSERT INTO @AnhLinhVuc (Khoa, Tep) VALUES
 (N'san-xuat-thiet-bi-dien', N'linh-vuc-san-xuat.jpg'),
 (N'tu-dong-hoa-va-dieu-khien', N'linh-vuc-tu-dong-hoa.jpg'),
 (N'dich-vu-bao-tri-sua-chua', N'linh-vuc-bao-tri.jpg'),
 (N'tu-van-va-dao-tao-ky-thuat', N'dao-tao-ky-thuat.jpg');

UPDATE t
SET    t.AnhDaiDien = N'Static/images/' + a.Tep
FROM   tblLinhVuc t INNER JOIN @AnhLinhVuc a ON a.Khoa = t.DuongDan;

/* ---- Tin tuc ---- */
DECLARE @AnhTin TABLE (Khoa NVARCHAR(280) PRIMARY KEY, Tep NVARCHAR(250));

INSERT INTO @AnhTin (Khoa, Tep) VALUES
 (N'khanh-thanh-day-chuyen-son-tinh-dien-moi', N'linh-vuc-san-xuat.jpg'),
 (N'hoan-thanh-he-thong-scada-nha-may-nuoc', N'linh-vuc-tu-dong-hoa.jpg'),
 (N'tieu-chuan-hieu-suat-may-bien-ap-phan-phoi', N'may-bien-ap-kho.jpg'),
 (N'gia-dong-tang-anh-huong-chi-phi-tu-dien', N'tu-dien-phan-phoi.jpg'),
 (N'chuong-trinh-bao-hanh-mo-rong-tu-dien', N'dich-vu-bao-tri.jpg'),
 (N'tuyen-05-ky-su-tu-dong-hoa', N'tin-tuyen-dung.jpg'),
 (N'tuyen-02-nhan-vien-kinh-doanh-thiet-bi-dien', N'tin-tuyen-dung.jpg');

UPDATE t
SET    t.AnhDaiDien = N'Static/images/' + a.Tep
FROM   tblTin t INNER JOIN @AnhTin a ON a.Khoa = t.DuongDan;

GO

/* ============================================================
   9. LIEN HE - PHAN HOI KHACH HANG
   ============================================================ */
DECLARE @U_nv01 INT = (SELECT UserID FROM tblUser WHERE Username = N'nv01');
DECLARE @U_nv02 INT = (SELECT UserID FROM tblUser WHERE Username = N'nv02');

INSERT INTO tblLienHe (HoTen, Email, DienThoai, ChuDe, NoiDung,
                       TrangThai, PhanHoi, NguoiXuLy, DiaChiIP,
                       NgayGui, NgayTraLoi)
VALUES
 (N'Nguyễn Văn Bình', N'binhnv@nhamaythucpham.vn', N'0912345678',
  N'Xin báo giá tủ phân phối 1600A',
  N'Chúng tôi cần một tủ phân phối tổng 1600 A cho nhà máy tại Bắc Ninh. Xin công ty gửi báo giá và thời gian giao hàng.',
  1, NULL, NULL, N'203.0.113.10',
  DATEADD(DAY, -8, GETDATE()), NULL),
 (N'Lê Thị Hoa', N'hoalt@congtynuoc.vn', N'0987654321',
  N'Hỏi về hợp đồng bảo trì năm',
  N'Nhà máy chúng tôi có một trạm biến áp 1000 kVA và 8 tủ phân phối. Gói bảo trì một năm có phù hợp không?',
  2, N'Cảm ơn anh chị đã liên hệ. Cấu hình nhà máy như mô tả nằm trong phạm vi gói bảo trì một năm. Chúng tôi sẽ gọi lại trong hôm nay để hẹn lịch khảo sát.', @U_nv01, N'203.0.113.11',
  DATEADD(DAY, -6, GETDATE()), DATEADD(DAY, -6, GETDATE())),
 (N'Trần Quốc Dũng', N'dungtq@xuongco.com', N'0903111222',
  N'Biến tần 22 kW còn hàng không',
  N'Tôi cần 3 bộ biến tần 22 kW giao trong tuần này. Xin xác nhận tồn kho.',
  1, NULL, NULL, N'203.0.113.12',
  DATEADD(DAY, -4, GETDATE()), NULL),
 (N'Phạm Thu Hà', N'haptt@truongnghe.edu.vn', NULL,
  N'Đề nghị hợp tác đào tạo',
  N'Trường chúng tôi muốn phối hợp mở khóa đào tạo vận hành biến tần cho sinh viên năm cuối. Mong được trao đổi thêm.',
  3, N'Đã chuyển nội dung sang bộ phận đào tạo. Sẽ có người liên hệ lại.', @U_nv02, N'203.0.113.13',
  DATEADD(DAY, -2, GETDATE()), DATEADD(DAY, -2, GETDATE()));
GO


/* ============================================================
   10. DEM LAI DE DOI CHIEU
   ============================================================ */
SELECT N'Nguoi dung' AS Bang, COUNT(1) AS SoDong FROM tblUser
UNION ALL SELECT N'Linh vuc',         COUNT(1) FROM tblLinhVuc
UNION ALL SELECT N'Trang tinh',       COUNT(1) FROM tblTrangTinh
UNION ALL SELECT N'Loai san pham',    COUNT(1) FROM tblLoaiSanPham
UNION ALL SELECT N'San pham',         COUNT(1) FROM tblSanPham
UNION ALL SELECT N'Don hang',         COUNT(1) FROM tblDonHang
UNION ALL SELECT N'Chi tiet don',     COUNT(1) FROM tblChiTietDonHang
UNION ALL SELECT N'Nhat ky don',      COUNT(1) FROM tblLichSuDon
UNION ALL SELECT N'Chuyen muc tin',   COUNT(1) FROM tblChuyenMucTin
UNION ALL SELECT N'Tin tuc',          COUNT(1) FROM tblTin
UNION ALL SELECT N'Lien he',          COUNT(1) FROM tblLienHe
;
GO

/* Ton kho sau khi dat cac don mau - de doi chieu voi so ban dau */
SELECT TenSanPham, MaSKU, TonKho, LaDichVu
FROM   tblSanPham
WHERE  MaSKU IN (N'TP-MSB-0800', N'TP-MCCB-250', N'TP-VFD-022',
                 N'TP-PLC-032', N'TP-CTT-065', N'TP-SRV-MA01')
ORDER BY MaSKU;
GO

PRINT N'03_SeedData.sql - HOAN TAT';
GO

/* ==================================================================
   DE 10 - WEBSITE THONG TIN DIEN TU CHO MOT CONG TY
   Tep 01: tao CSDL, bang, rang buoc, chi muc, function, view, trigger

   CHAY TEP NAY TRUOC TIEN, roi 02_StoredProcedures.sql, roi 03_SeedData.sql.

   THU TU TAO DOI TUONG trong tep nay la FUNCTION -> VIEW -> TRIGGER.
   Khong phai chuyen tuy y: vw_LoaiSanPhamCay goi fn_DemSanPhamTheoLoai, ma
   SQL Server bo qua BANG chua ton tai khi tao view nhung KHONG bo qua
   FUNCTION chua ton tai.

   TEP NAY PHAI LUU UTF-8 KEM BOM. Thieu BOM thi sqlcmd doc theo bang ma ANSI
   va moi chuoi tieng Viet vao CSDL thanh ky tu rac - ma luc chay khong bao
   loi gi ca.
   ================================================================== */

SET NOCOUNT ON;
GO

USE master;
GO

IF DB_ID(N'WebCongTyDB') IS NOT NULL
BEGIN
    ALTER DATABASE WebCongTyDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE WebCongTyDB;
END
GO

/* Khong ghi cung duong dan .mdf - de SQL Server tu dat vao thu muc mac dinh
   cua thuc the, nho vay script chay duoc tren may khac. */
CREATE DATABASE WebCongTyDB;
GO

USE WebCongTyDB;
GO

/* QUOTED_IDENTIFIER phai ON: sqlcmd mac dinh OFF, ma truy van de quy va
   chi muc co dieu kien deu doi thiet lap nay. */
SET QUOTED_IDENTIFIER ON;
GO


/* ============================================================
   1. TAI KHOAN

   Ba vai tro:
     Admin     - quan tri toan bo
     NhanVien  - XU LY DON HANG va tra loi lien he
     KhachHang - dat hang, tra cuu don cua chinh minh
   ============================================================ */
CREATE TABLE tblUser (
    UserID       INT IDENTITY(1,1) NOT NULL,
    Username     NVARCHAR(50)      NOT NULL,
    PasswordHash NVARCHAR(64)      NOT NULL,
    PasswordSalt NVARCHAR(32)      NOT NULL,
    FullName     NVARCHAR(100)     NULL,
    Email        NVARCHAR(100)     NULL,
    DienThoai    NVARCHAR(20)      NULL,
    DiaChi       NVARCHAR(250)     NULL,
    Role         NVARCHAR(20)      NOT NULL CONSTRAINT DF_tblUser_Role   DEFAULT N'KhachHang',
    IsActive     BIT               NOT NULL CONSTRAINT DF_tblUser_Active DEFAULT 1,
    CreatedAt    DATETIME          NOT NULL CONSTRAINT DF_tblUser_Date   DEFAULT GETDATE(),

    CONSTRAINT PK_tblUser        PRIMARY KEY (UserID),
    CONSTRAINT UQ_tblUser_Uname  UNIQUE (Username),
    CONSTRAINT CK_tblUser_Role   CHECK (Role IN (N'Admin', N'NhanVien', N'KhachHang'))
);
GO
CREATE INDEX IX_tblUser_Username ON tblUser(Username);
CREATE INDEX IX_tblUser_Role     ON tblUser(Role);
GO


/* ============================================================
   2. LINH VUC HOAT DONG

   Yeu cau de bai: "gioi thieu ve cac linh vuc hoat dong cua cong ty".
   Cot NoiDung giu HTML DA QUA BO LOC danh sach trang.
   ============================================================ */
CREATE TABLE tblLinhVuc (
    MaLinhVuc  INT IDENTITY(1,1) NOT NULL,
    TenLinhVuc NVARCHAR(150)     NOT NULL,
    DuongDan   NVARCHAR(180)     NOT NULL,
    MoTaNgan   NVARCHAR(400)     NULL,
    NoiDung    NVARCHAR(MAX)     NULL,       -- HTML da loc
    AnhDaiDien NVARCHAR(250)     NULL,
    ThuTu      INT               NOT NULL CONSTRAINT DF_tblLinhVuc_TT  DEFAULT 0,
    KichHoat   BIT               NOT NULL CONSTRAINT DF_tblLinhVuc_KH  DEFAULT 1,
    NgayTao    DATETIME          NOT NULL CONSTRAINT DF_tblLinhVuc_Ngay DEFAULT GETDATE(),

    CONSTRAINT PK_tblLinhVuc        PRIMARY KEY (MaLinhVuc),
    CONSTRAINT UQ_tblLinhVuc_DD     UNIQUE (DuongDan)
);
GO
CREATE INDEX IX_tblLinhVuc_KichHoat ON tblLinhVuc(KichHoat, ThuTu);
GO


/* ============================================================
   3. TRANG GIOI THIEU TINH

   De bai yeu cau trang gioi thieu cong ty phai QUAN TRI DUOC, nen noi dung
   nam trong CSDL chu khong go cung vao tep .aspx. Nho vay admin sua duoc
   noi dung ma khong can bien dich lai du an.
   ============================================================ */
CREATE TABLE tblTrangTinh (
    MaTrang  INT IDENTITY(1,1) NOT NULL,
    TieuDe   NVARCHAR(200)     NOT NULL,
    DuongDan NVARCHAR(180)     NOT NULL,
    NoiDung  NVARCHAR(MAX)     NOT NULL,      -- HTML da loc
    ThuTu    INT               NOT NULL CONSTRAINT DF_tblTrangTinh_TT DEFAULT 0,
    HienMenu BIT               NOT NULL CONSTRAINT DF_tblTrangTinh_HM DEFAULT 1,
    KichHoat BIT               NOT NULL CONSTRAINT DF_tblTrangTinh_KH DEFAULT 1,
    NgayCapNhat DATETIME       NOT NULL CONSTRAINT DF_tblTrangTinh_Ngay DEFAULT GETDATE(),

    CONSTRAINT PK_tblTrangTinh    PRIMARY KEY (MaTrang),
    CONSTRAINT UQ_tblTrangTinh_DD UNIQUE (DuongDan)
);
GO


/* ============================================================
   4. LOAI SAN PHAM - CAY CHA CON

   De bai noi san pham "co nhieu chung loai", nen bang nay TU THAM CHIEU:
   MaLoaiCha tro ve chinh bang. NULL nghia la loai goc.

   Cach nay gon hon hai bang rieng cho loai cha va loai con: khong gioi han
   so cap va khong phai viet hai bo thu tuc gan nhu y het nhau.
   ============================================================ */
CREATE TABLE tblLoaiSanPham (
    MaLoai    INT IDENTITY(1,1) NOT NULL,
    MaLoaiCha INT               NULL,
    TenLoai   NVARCHAR(150)     NOT NULL,
    DuongDan  NVARCHAR(180)     NOT NULL,
    MoTa      NVARCHAR(400)     NULL,
    ThuTu     INT               NOT NULL CONSTRAINT DF_tblLoaiSP_TT DEFAULT 0,
    KichHoat  BIT               NOT NULL CONSTRAINT DF_tblLoaiSP_KH DEFAULT 1,

    CONSTRAINT PK_tblLoaiSanPham     PRIMARY KEY (MaLoai),
    CONSTRAINT UQ_tblLoaiSanPham_DD  UNIQUE (DuongDan),
    CONSTRAINT FK_tblLoaiSanPham_Cha FOREIGN KEY (MaLoaiCha)
        REFERENCES tblLoaiSanPham(MaLoai)
);
GO
CREATE INDEX IX_tblLoaiSanPham_Cha ON tblLoaiSanPham(MaLoaiCha);
GO


/* ============================================================
   5. SAN PHAM / DICH VU

   Mot bang cho ca hai, phan biet bang cot LaDichVu. Ly do: de bai xep
   "hang hoa, san pham, dich vu" cung mot cho, va gan het thuoc tinh trung
   nhau. Tach hai bang thi phai nhan doi bo thu tuc va nhan doi trang quan
   ly ma khong duoc gi.

   Khac biet duy nhat co y nghia: DICH VU khong tru ton kho. Cot TonKho cua
   dich vu de NULL, va thu tuc dat hang bo qua buoc tru kho khi LaDichVu = 1.
   ============================================================ */
CREATE TABLE tblSanPham (
    MaSanPham    INT IDENTITY(1,1) NOT NULL,
    MaLoai       INT               NOT NULL,
    MaLinhVuc    INT               NULL,
    TenSanPham   NVARCHAR(200)     NOT NULL,
    DuongDan     NVARCHAR(230)     NOT NULL,
    MaSKU        NVARCHAR(40)      NOT NULL,
    MoTaNgan     NVARCHAR(500)     NULL,
    NoiDung      NVARCHAR(MAX)     NULL,      -- HTML da loc
    AnhDaiDien   NVARCHAR(250)     NULL,
    DonGia       DECIMAL(18,0)     NOT NULL,
    GiaKhuyenMai DECIMAL(18,0)     NULL,
    TonKho       INT               NULL,      -- NULL voi dich vu
    LaDichVu     BIT               NOT NULL CONSTRAINT DF_tblSanPham_DV   DEFAULT 0,
    NoiBat       BIT               NOT NULL CONSTRAINT DF_tblSanPham_NB   DEFAULT 0,
    TrangThai    TINYINT           NOT NULL CONSTRAINT DF_tblSanPham_TT   DEFAULT 1,
    LuotXem      INT               NOT NULL CONSTRAINT DF_tblSanPham_Xem  DEFAULT 0,
    NgayTao      DATETIME          NOT NULL CONSTRAINT DF_tblSanPham_Ngay DEFAULT GETDATE(),

    CONSTRAINT PK_tblSanPham       PRIMARY KEY (MaSanPham),
    CONSTRAINT UQ_tblSanPham_DD    UNIQUE (DuongDan),
    CONSTRAINT UQ_tblSanPham_SKU   UNIQUE (MaSKU),

    /* 1 = An, 2 = Dang ban, 3 = Ngung ban */
    CONSTRAINT CK_tblSanPham_TT    CHECK (TrangThai IN (1, 2, 3)),
    CONSTRAINT CK_tblSanPham_Gia   CHECK (DonGia >= 0),
    CONSTRAINT CK_tblSanPham_KM    CHECK (GiaKhuyenMai IS NULL
                                          OR (GiaKhuyenMai >= 0 AND GiaKhuyenMai <= DonGia)),

    /* LOP CHAN CUOI CUNG chong ban vuot ton kho.
       Thu tuc dat hang da khoa dong va kiem ton kho truoc khi tru, nhung
       rang buoc nay la thu duy nhat khong the bo qua: du lenh UPDATE den tu
       thu tuc, tu mot cau lenh chay tay trong SSMS, hay tu mot loi lap trinh
       sau nay, ton kho cung khong bao gio xuong duoi 0. */
    CONSTRAINT CK_tblSanPham_TonKho CHECK (TonKho IS NULL OR TonKho >= 0),

    /* Dich vu thi khong quan ly ton kho, hang hoa thi bat buoc phai co */
    CONSTRAINT CK_tblSanPham_KhoDV CHECK ((LaDichVu = 1 AND TonKho IS NULL)
                                          OR (LaDichVu = 0 AND TonKho IS NOT NULL)),

    CONSTRAINT FK_tblSanPham_Loai    FOREIGN KEY (MaLoai)
        REFERENCES tblLoaiSanPham(MaLoai),
    CONSTRAINT FK_tblSanPham_LinhVuc FOREIGN KEY (MaLinhVuc)
        REFERENCES tblLinhVuc(MaLinhVuc)
);
GO
CREATE INDEX IX_tblSanPham_Loai      ON tblSanPham(MaLoai);
CREATE INDEX IX_tblSanPham_TrangThai ON tblSanPham(TrangThai);
GO

/* Chi muc co dieu kien cho trang ban hang: chi san pham DANG BAN moi can
   sap theo ngay. Loc san trong chi muc thi truy van danh muc khong phai doc
   qua ca nhung san pham an va ngung ban. */
CREATE INDEX IX_tblSanPham_DangBan
    ON tblSanPham(NgayTao DESC, MaLoai)
    WHERE TrangThai = 2;
GO


/* ============================================================
   6. DON HANG

   MaDonHienThi la ma tra cuu CONG KHAI. Khach khong dang nhap van dat hang
   duoc, va tra cuu lai don bang ma nay - nen khong duoc dung MaDonHang
   (so tu tang) lam ma tra cuu: doan so ke tiep la xem duoc don nguoi khac.

   Sau cot HoTen / DienThoai / Email / DiaChiGiao duoc luu RIENG chu khong
   chi tro sang tblUser. Ly do: khach co the dat ho nguoi khac, va thong tin
   giao hang tai thoi diem dat phai giu nguyen ngay ca khi ho doi dia chi
   trong tai khoan sau do.
   ============================================================ */
CREATE TABLE tblDonHang (
    MaDonHang     INT IDENTITY(1,1) NOT NULL,
    MaDonHienThi  NVARCHAR(20)      NOT NULL,
    MaKhachHang   INT               NULL,     -- NULL = khach khong dang nhap
    HoTen         NVARCHAR(100)     NOT NULL,
    DienThoai     NVARCHAR(20)      NOT NULL,
    Email         NVARCHAR(100)     NULL,
    DiaChiGiao    NVARCHAR(250)     NOT NULL,
    GhiChu        NVARCHAR(500)     NULL,
    TongTien      DECIMAL(18,0)     NOT NULL CONSTRAINT DF_tblDonHang_Tien DEFAULT 0,
    TrangThai     TINYINT           NOT NULL CONSTRAINT DF_tblDonHang_TT   DEFAULT 1,
    LyDoHuy       NVARCHAR(500)     NULL,
    NguoiXuLy     INT               NULL,
    NgayDat       DATETIME          NOT NULL CONSTRAINT DF_tblDonHang_Ngay DEFAULT GETDATE(),
    NgayCapNhat   DATETIME          NULL,
    NguoiCapNhat  INT               NULL,     -- trigger doc cot nay de ghi nhat ky

    CONSTRAINT PK_tblDonHang       PRIMARY KEY (MaDonHang),
    CONSTRAINT UQ_tblDonHang_Ma    UNIQUE (MaDonHienThi),

    /* 1 Cho xac nhan, 2 Da xac nhan, 3 Dang giao, 4 Da giao, 5 Da huy */
    CONSTRAINT CK_tblDonHang_TT    CHECK (TrangThai IN (1, 2, 3, 4, 5)),
    CONSTRAINT CK_tblDonHang_Tien  CHECK (TongTien >= 0),

    CONSTRAINT FK_tblDonHang_Khach FOREIGN KEY (MaKhachHang)
        REFERENCES tblUser(UserID),
    CONSTRAINT FK_tblDonHang_XuLy  FOREIGN KEY (NguoiXuLy)
        REFERENCES tblUser(UserID)
);
GO
CREATE INDEX IX_tblDonHang_TrangThai ON tblDonHang(TrangThai, NgayDat DESC);
CREATE INDEX IX_tblDonHang_Khach     ON tblDonHang(MaKhachHang);
GO


/* ============================================================
   7. CHI TIET DON HANG

   TenSanPham va DonGia duoc COP LAI vao day chu khong chi tro sang
   tblSanPham. Day khong phai du lieu trung lap can chuan hoa - do la anh
   chup tai thoi diem dat hang.

   Neu chi tro sang tblSanPham thi hom sau admin doi gia hoac doi ten san
   pham la moi don cu deu doi theo, tong tien khong con khop voi so khach da
   dong, va hoa don in lai ra so khac.
   ============================================================ */
CREATE TABLE tblChiTietDonHang (
    MaChiTiet  INT IDENTITY(1,1) NOT NULL,
    MaDonHang  INT               NOT NULL,
    MaSanPham  INT               NOT NULL,
    TenSanPham NVARCHAR(200)     NOT NULL,   -- anh chup luc dat
    MaSKU      NVARCHAR(40)      NOT NULL,   -- anh chup luc dat
    DonGia     DECIMAL(18,0)     NOT NULL,   -- anh chup luc dat
    SoLuong    INT               NOT NULL,

    CONSTRAINT PK_tblChiTietDonHang   PRIMARY KEY (MaChiTiet),
    CONSTRAINT UQ_tblChiTiet_DonSP    UNIQUE (MaDonHang, MaSanPham),
    CONSTRAINT CK_tblChiTiet_SoLuong  CHECK (SoLuong > 0),
    CONSTRAINT CK_tblChiTiet_DonGia   CHECK (DonGia >= 0),
    CONSTRAINT FK_tblChiTiet_Don      FOREIGN KEY (MaDonHang)
        REFERENCES tblDonHang(MaDonHang) ON DELETE CASCADE,
    CONSTRAINT FK_tblChiTiet_SanPham  FOREIGN KEY (MaSanPham)
        REFERENCES tblSanPham(MaSanPham)
);
GO
CREATE INDEX IX_tblChiTiet_SanPham ON tblChiTietDonHang(MaSanPham);
GO


/* ============================================================
   8. NHAT KY TRANG THAI DON

   Do trigger tu ghi, khong do ma ung dung ghi. Ly do: chi can mot cho nao
   do doi trang thai ma quen ghi nhat ky la nhat ky mat tinh tin cay. Dat o
   trigger thi moi duong doi trang thai deu de lai vet.
   ============================================================ */
CREATE TABLE tblLichSuDon (
    MaLichSu     INT IDENTITY(1,1) NOT NULL,
    MaDonHang    INT               NOT NULL,
    TrangThaiCu  TINYINT           NULL,
    TrangThaiMoi TINYINT           NOT NULL,
    NguoiThucHien INT              NULL,
    ThoiGian     DATETIME          NOT NULL CONSTRAINT DF_tblLichSuDon_TG DEFAULT GETDATE(),

    CONSTRAINT PK_tblLichSuDon    PRIMARY KEY (MaLichSu),
    CONSTRAINT FK_tblLichSuDon_Don FOREIGN KEY (MaDonHang)
        REFERENCES tblDonHang(MaDonHang) ON DELETE CASCADE
);
GO
CREATE INDEX IX_tblLichSuDon_Don ON tblLichSuDon(MaDonHang);
GO


/* ============================================================
   9. CHUYEN MUC TIN TUC
   ============================================================ */
CREATE TABLE tblChuyenMucTin (
    MaChuyenMuc  INT IDENTITY(1,1) NOT NULL,
    TenChuyenMuc NVARCHAR(150)     NOT NULL,
    DuongDan     NVARCHAR(180)     NOT NULL,
    ThuTu        INT               NOT NULL CONSTRAINT DF_tblCMTin_TT DEFAULT 0,
    KichHoat     BIT               NOT NULL CONSTRAINT DF_tblCMTin_KH DEFAULT 1,

    CONSTRAINT PK_tblChuyenMucTin    PRIMARY KEY (MaChuyenMuc),
    CONSTRAINT UQ_tblChuyenMucTin_DD UNIQUE (DuongDan)
);
GO


/* ============================================================
   10. TIN TUC

   De bai: "dang tai tin tuc lien quan den hoat dong cua cong ty".
   TrangThai: 1 = Ban nhap, 2 = Da dang.
   ============================================================ */
CREATE TABLE tblTin (
    MaTin       INT IDENTITY(1,1) NOT NULL,
    MaChuyenMuc INT               NOT NULL,
    TieuDe      NVARCHAR(250)     NOT NULL,
    DuongDan    NVARCHAR(280)     NOT NULL,
    TomTat      NVARCHAR(500)     NULL,
    NoiDung     NVARCHAR(MAX)     NOT NULL,   -- HTML da loc
    AnhDaiDien  NVARCHAR(250)     NULL,
    NoiBat      BIT               NOT NULL CONSTRAINT DF_tblTin_NB   DEFAULT 0,
    LuotXem     INT               NOT NULL CONSTRAINT DF_tblTin_Xem  DEFAULT 0,
    TrangThai   TINYINT           NOT NULL CONSTRAINT DF_tblTin_TT   DEFAULT 1,
    TacGia      INT               NOT NULL,
    NgayTao     DATETIME          NOT NULL CONSTRAINT DF_tblTin_Ngay DEFAULT GETDATE(),
    NgayDang    DATETIME          NULL,

    CONSTRAINT PK_tblTin        PRIMARY KEY (MaTin),
    CONSTRAINT UQ_tblTin_DD     UNIQUE (DuongDan),
    CONSTRAINT CK_tblTin_TT     CHECK (TrangThai IN (1, 2)),
    CONSTRAINT CK_tblTin_Xem    CHECK (LuotXem >= 0),
    CONSTRAINT FK_tblTin_CM     FOREIGN KEY (MaChuyenMuc)
        REFERENCES tblChuyenMucTin(MaChuyenMuc),
    CONSTRAINT FK_tblTin_TacGia FOREIGN KEY (TacGia) REFERENCES tblUser(UserID)
);
GO
CREATE INDEX IX_tblTin_ChuyenMuc ON tblTin(MaChuyenMuc);
CREATE INDEX IX_tblTin_DaDang
    ON tblTin(NgayDang DESC, MaChuyenMuc)
    WHERE TrangThai = 2;
GO


/* ============================================================
   11. LIEN HE - PHAN HOI KHACH HANG

   TrangThai: 1 = Moi gui, 2 = Da tra loi, 3 = Da dong
   ============================================================ */
CREATE TABLE tblLienHe (
    MaLienHe   INT IDENTITY(1,1) NOT NULL,
    HoTen      NVARCHAR(100)     NOT NULL,
    Email      NVARCHAR(100)     NOT NULL,
    DienThoai  NVARCHAR(20)      NULL,
    ChuDe      NVARCHAR(200)     NOT NULL,
    NoiDung    NVARCHAR(2000)    NOT NULL,
    TrangThai  TINYINT           NOT NULL CONSTRAINT DF_tblLienHe_TT DEFAULT 1,
    PhanHoi    NVARCHAR(2000)    NULL,
    NguoiXuLy  INT               NULL,
    DiaChiIP   NVARCHAR(45)      NULL,
    NgayGui    DATETIME          NOT NULL CONSTRAINT DF_tblLienHe_Ngay DEFAULT GETDATE(),
    NgayTraLoi DATETIME          NULL,

    CONSTRAINT PK_tblLienHe      PRIMARY KEY (MaLienHe),
    CONSTRAINT CK_tblLienHe_TT   CHECK (TrangThai IN (1, 2, 3)),
    CONSTRAINT FK_tblLienHe_XuLy FOREIGN KEY (NguoiXuLy) REFERENCES tblUser(UserID)
);
GO
CREATE INDEX IX_tblLienHe_TrangThai ON tblLienHe(TrangThai, NgayGui DESC);
CREATE INDEX IX_tblLienHe_IP        ON tblLienHe(DiaChiIP, NgayGui);
GO


/* ============================================================
   12. FUNCTION
   ============================================================ */

/* Dem san pham cua mot loai, TINH CA cac loai con o moi cap.

   Cai gia phai tra cho bang tu tham chieu la cau hoi "loai nay co bao nhieu
   san pham?" tro nen kho. Giai bang mot bieu thuc bang chung de quy: phan
   truoc UNION ALL lay chinh loai duoc hoi, phan sau tu noi nguoc vao ket qua
   dang co de lay tiep loai con, con cua con, cho den khi khong con dong moi. */
CREATE FUNCTION fn_DemSanPhamTheoLoai (@MaLoai INT)
RETURNS INT
AS
BEGIN
    DECLARE @n INT;

    ;WITH Cay AS (
        SELECT MaLoai FROM tblLoaiSanPham WHERE MaLoai = @MaLoai
        UNION ALL
        SELECT l.MaLoai
        FROM   tblLoaiSanPham l
               INNER JOIN Cay ON Cay.MaLoai = l.MaLoaiCha
    )
    SELECT @n = COUNT(1)
    FROM   tblSanPham s INNER JOIN Cay ON Cay.MaLoai = s.MaLoai
    WHERE  s.TrangThai = 2;

    RETURN ISNULL(@n, 0);
END
GO


/* Tinh lai tong tien cua mot don tu bang chi tiet.

   Dung de DOI CHIEU voi cot tblDonHang.TongTien: hai so lech nhau la dau
   hieu don bi sua tay hoac mot loi trong thu tuc dat hang. */
CREATE FUNCTION fn_TinhTienDon (@MaDonHang INT)
RETURNS DECIMAL(18,0)
AS
BEGIN
    DECLARE @t DECIMAL(18,0);

    SELECT @t = SUM(DonGia * SoLuong)
    FROM   tblChiTietDonHang
    WHERE  MaDonHang = @MaDonHang;

    RETURN ISNULL(@t, 0);
END
GO


/* ============================================================
   13. VIEW
   ============================================================ */

/* Gop san pham voi ten loai va ten linh vuc, tranh lap phep noi bang o
   nhieu thu tuc. */
CREATE VIEW vw_SanPhamChiTiet
AS
SELECT s.MaSanPham, s.MaLoai, s.MaLinhVuc,
       s.TenSanPham, s.DuongDan, s.MaSKU,
       s.MoTaNgan, s.NoiDung, s.AnhDaiDien,
       s.DonGia, s.GiaKhuyenMai,
       /* Gia ban thuc te: co khuyen mai thi lay gia khuyen mai */
       ISNULL(s.GiaKhuyenMai, s.DonGia) AS GiaBan,
       s.TonKho, s.LaDichVu, s.NoiBat, s.TrangThai, s.LuotXem,
       s.NgayTao,
       l.TenLoai, l.DuongDan AS DuongDanLoai,
       lv.TenLinhVuc
FROM   tblSanPham s
       INNER JOIN tblLoaiSanPham l ON l.MaLoai = s.MaLoai
       LEFT  JOIN tblLinhVuc lv    ON lv.MaLinhVuc = s.MaLinhVuc;
GO


/* Don hang kem so mat hang, tong tien tinh lai va ten nguoi xu ly. */
CREATE VIEW vw_DonHangTongHop
AS
SELECT d.MaDonHang, d.MaDonHienThi, d.MaKhachHang,
       d.HoTen, d.DienThoai, d.Email, d.DiaChiGiao, d.GhiChu,
       d.TongTien, d.TrangThai, d.LyDoHuy,
       d.NgayDat, d.NgayCapNhat,
       (SELECT COUNT(1) FROM tblChiTietDonHang c
         WHERE c.MaDonHang = d.MaDonHang)              AS SoMatHang,
       (SELECT ISNULL(SUM(c.SoLuong), 0) FROM tblChiTietDonHang c
         WHERE c.MaDonHang = d.MaDonHang)              AS TongSoLuong,
       dbo.fn_TinhTienDon(d.MaDonHang)                 AS TienTinhLai,
       ISNULL(u.FullName, u.Username)                  AS TenNguoiXuLy
FROM   tblDonHang d
       LEFT JOIN tblUser u ON u.UserID = d.NguoiXuLy;
GO


/* Loai san pham kem ten loai cha va so san pham tinh de quy. */
CREATE VIEW vw_LoaiSanPhamCay
AS
SELECT l.MaLoai, l.MaLoaiCha, l.TenLoai, l.DuongDan, l.MoTa,
       l.ThuTu, l.KichHoat,
       cha.TenLoai                          AS TenLoaiCha,
       dbo.fn_DemSanPhamTheoLoai(l.MaLoai)  AS SoSanPham
FROM   tblLoaiSanPham l
       LEFT JOIN tblLoaiSanPham cha ON cha.MaLoai = l.MaLoaiCha;
GO


/* ============================================================
   14. TRIGGER
   ============================================================ */

/* Tu ghi nhat ky moi lan trang thai don thay doi.

   Trigger nhin thay dong cu va dong moi nhung KHONG nhin thay ai dang dang
   nhap tren website - vi vay ma nguoi thuc hien phai duoc ghi vao cot
   tblDonHang.NguoiCapNhat truoc, roi trigger doc lai tu do. */
CREATE TRIGGER trg_DonHang_AfterUpdate
ON tblDonHang
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(TrangThai) RETURN;

    INSERT INTO tblLichSuDon (MaDonHang, TrangThaiCu, TrangThaiMoi,
                              NguoiThucHien, ThoiGian)
    SELECT i.MaDonHang, d.TrangThai, i.TrangThai, i.NguoiCapNhat, GETDATE()
    FROM   inserted i INNER JOIN deleted d ON d.MaDonHang = i.MaDonHang
    WHERE  i.TrangThai <> d.TrangThai;
END
GO


/* Chan xoa loai san pham con san pham hoac con loai con.

   Dat o trigger chu khong chi o ma ung dung: lenh xoa den tu dau cung bi
   chan, ke ca mot cau DELETE chay tay trong SSMS. */
CREATE TRIGGER trg_LoaiSanPham_BeforeDelete
ON tblLoaiSanPham
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM tblSanPham s
                INNER JOIN deleted d ON d.MaLoai = s.MaLoai)
    BEGIN
        RAISERROR (N'Khong the xoa loai con san pham. Hay chuyen san pham sang loai khac truoc.', 16, 1);
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblLoaiSanPham l
                INNER JOIN deleted d ON d.MaLoai = l.MaLoaiCha)
    BEGIN
        RAISERROR (N'Khong the xoa loai con chua loai con khac.', 16, 1);
        RETURN;
    END

    DELETE FROM tblLoaiSanPham
    WHERE MaLoai IN (SELECT MaLoai FROM deleted);
END
GO


PRINT N'01_CreateDatabase.sql - HOAN TAT';
GO

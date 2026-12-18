/* ==================================================================
   DE 10 - WEBSITE THONG TIN DIEN TU CHO MOT CONG TY
   Tep 02: toan bo stored procedure

   CHAY SAU 01_CreateDatabase.sql.

   Moi truy cap du lieu cua ung dung deu di qua cac thu tuc trong tep nay.
   Khong mot cau SQL nao duoc noi chuoi trong ma C# - day vua la yeu cau cua
   mon hoc, vua la lop phong thu dau tien truoc SQL injection.

   TEP NAY PHAI LUU UTF-8 KEM BOM.
   ================================================================== */

USE WebCongTyDB;
GO

SET QUOTED_IDENTIFIER ON;
GO


/* ============================================================
   1. TAI KHOAN
   ============================================================ */

CREATE PROCEDURE sp_User_GetByUsername
    @Username NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserID, Username, PasswordHash, PasswordSalt, FullName, Email,
           DienThoai, DiaChi, Role, IsActive, CreatedAt
    FROM   tblUser
    WHERE  Username = @Username;
END
GO

CREATE PROCEDURE sp_User_GetById
    @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserID, Username, PasswordHash, PasswordSalt, FullName, Email,
           DienThoai, DiaChi, Role, IsActive, CreatedAt
    FROM   tblUser
    WHERE  UserID = @UserID;
END
GO

CREATE PROCEDURE sp_User_ExistsUsername
    @Username NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CASE WHEN EXISTS (SELECT 1 FROM tblUser WHERE Username = @Username)
                THEN 1 ELSE 0 END;
END
GO

CREATE PROCEDURE sp_User_Insert
    @Username     NVARCHAR(50),
    @PasswordHash NVARCHAR(64),
    @PasswordSalt NVARCHAR(32),
    @FullName     NVARCHAR(100),
    @Email        NVARCHAR(100),
    @DienThoai    NVARCHAR(20),
    @DiaChi       NVARCHAR(250),
    @Role         NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    INSERT INTO tblUser (Username, PasswordHash, PasswordSalt, FullName,
                         Email, DienThoai, DiaChi, Role)
    VALUES (@Username, @PasswordHash, @PasswordSalt, @FullName,
            @Email, @DienThoai, @DiaChi, @Role);

    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE PROCEDURE sp_User_Update
    @UserID    INT,
    @FullName  NVARCHAR(100),
    @Email     NVARCHAR(100),
    @DienThoai NVARCHAR(20),
    @DiaChi    NVARCHAR(250)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE tblUser
    SET    FullName = @FullName, Email = @Email,
           DienThoai = @DienThoai, DiaChi = @DiaChi
    WHERE  UserID = @UserID;
    SELECT @@ROWCOUNT;
END
GO

CREATE PROCEDURE sp_User_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UserID, u.Username, u.FullName, u.Email, u.DienThoai,
           u.Role, u.IsActive, u.CreatedAt,
           (SELECT COUNT(1) FROM tblDonHang d WHERE d.MaKhachHang = u.UserID) AS SoDon
    FROM   tblUser u
    ORDER BY u.UserID;
END
GO

CREATE PROCEDURE sp_User_SetRole
    @UserID INT,
    @Role   NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE tblUser SET Role = @Role WHERE UserID = @UserID;
    SELECT @@ROWCOUNT;
END
GO

CREATE PROCEDURE sp_User_SetActive
    @UserID   INT,
    @IsActive BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE tblUser SET IsActive = @IsActive WHERE UserID = @UserID;
    SELECT @@ROWCOUNT;
END
GO


/* ============================================================
   2. LINH VUC HOAT DONG
   ============================================================ */

CREATE PROCEDURE sp_LinhVuc_GetAll
    @ChiKichHoat BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaLinhVuc, TenLinhVuc, DuongDan, MoTaNgan, NoiDung, AnhDaiDien,
           ThuTu, KichHoat, NgayTao,
           (SELECT COUNT(1) FROM tblSanPham s
             WHERE s.MaLinhVuc = lv.MaLinhVuc AND s.TrangThai = 2) AS SoSanPham
    FROM   tblLinhVuc lv
    WHERE  (@ChiKichHoat = 0 OR KichHoat = 1)
    ORDER BY ThuTu, TenLinhVuc;
END
GO

CREATE PROCEDURE sp_LinhVuc_GetById
    @MaLinhVuc INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaLinhVuc, TenLinhVuc, DuongDan, MoTaNgan, NoiDung, AnhDaiDien,
           ThuTu, KichHoat, NgayTao
    FROM   tblLinhVuc
    WHERE  MaLinhVuc = @MaLinhVuc;
END
GO

/* Chi tra ve linh vuc DANG KICH HOAT - dung cho trang cong khai */
CREATE PROCEDURE sp_LinhVuc_GetByDuongDan
    @DuongDan NVARCHAR(180)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaLinhVuc, TenLinhVuc, DuongDan, MoTaNgan, NoiDung, AnhDaiDien,
           ThuTu, KichHoat, NgayTao
    FROM   tblLinhVuc
    WHERE  DuongDan = @DuongDan AND KichHoat = 1;
END
GO

CREATE PROCEDURE sp_LinhVuc_Insert
    @TenLinhVuc NVARCHAR(150),
    @DuongDan   NVARCHAR(180),
    @MoTaNgan   NVARCHAR(400),
    @NoiDung    NVARCHAR(MAX),
    @AnhDaiDien NVARCHAR(250),
    @ThuTu      INT,
    @KichHoat   BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    INSERT INTO tblLinhVuc (TenLinhVuc, DuongDan, MoTaNgan, NoiDung,
                            AnhDaiDien, ThuTu, KichHoat)
    VALUES (@TenLinhVuc, @DuongDan, @MoTaNgan, @NoiDung,
            @AnhDaiDien, @ThuTu, @KichHoat);

    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE PROCEDURE sp_LinhVuc_Update
    @MaLinhVuc  INT,
    @TenLinhVuc NVARCHAR(150),
    @DuongDan   NVARCHAR(180),
    @MoTaNgan   NVARCHAR(400),
    @NoiDung    NVARCHAR(MAX),
    @AnhDaiDien NVARCHAR(250),
    @ThuTu      INT,
    @KichHoat   BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    UPDATE tblLinhVuc
    SET    TenLinhVuc = @TenLinhVuc, DuongDan = @DuongDan,
           MoTaNgan = @MoTaNgan, NoiDung = @NoiDung,
           AnhDaiDien = @AnhDaiDien, ThuTu = @ThuTu, KichHoat = @KichHoat
    WHERE  MaLinhVuc = @MaLinhVuc;

    SELECT @@ROWCOUNT;
END
GO

/* Linh vuc con san pham thi chi TAT KICH HOAT, khong xoa han.
   Xoa han se lam mat lien ket cua nhung san pham dang tro toi. */
CREATE PROCEDURE sp_LinhVuc_Delete
    @MaLinhVuc INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF EXISTS (SELECT 1 FROM tblSanPham WHERE MaLinhVuc = @MaLinhVuc)
    BEGIN
        UPDATE tblLinhVuc SET KichHoat = 0 WHERE MaLinhVuc = @MaLinhVuc;
        SELECT 0;          -- 0 = chi tat kich hoat
        RETURN;
    END

    DELETE FROM tblLinhVuc WHERE MaLinhVuc = @MaLinhVuc;
    SELECT 1;              -- 1 = da xoa han
END
GO


/* ============================================================
   3. TRANG GIOI THIEU TINH
   ============================================================ */

CREATE PROCEDURE sp_TrangTinh_GetAll
    @ChiKichHoat BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaTrang, TieuDe, DuongDan, NoiDung, ThuTu, HienMenu,
           KichHoat, NgayCapNhat
    FROM   tblTrangTinh
    WHERE  (@ChiKichHoat = 0 OR KichHoat = 1)
    ORDER BY ThuTu, TieuDe;
END
GO

CREATE PROCEDURE sp_TrangTinh_GetMenu
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaTrang, TieuDe, DuongDan
    FROM   tblTrangTinh
    WHERE  KichHoat = 1 AND HienMenu = 1
    ORDER BY ThuTu, TieuDe;
END
GO

CREATE PROCEDURE sp_TrangTinh_GetById
    @MaTrang INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaTrang, TieuDe, DuongDan, NoiDung, ThuTu, HienMenu,
           KichHoat, NgayCapNhat
    FROM   tblTrangTinh
    WHERE  MaTrang = @MaTrang;
END
GO

CREATE PROCEDURE sp_TrangTinh_GetByDuongDan
    @DuongDan NVARCHAR(180)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaTrang, TieuDe, DuongDan, NoiDung, ThuTu, HienMenu,
           KichHoat, NgayCapNhat
    FROM   tblTrangTinh
    WHERE  DuongDan = @DuongDan AND KichHoat = 1;
END
GO

CREATE PROCEDURE sp_TrangTinh_Insert
    @TieuDe   NVARCHAR(200),
    @DuongDan NVARCHAR(180),
    @NoiDung  NVARCHAR(MAX),
    @ThuTu    INT,
    @HienMenu BIT,
    @KichHoat BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    INSERT INTO tblTrangTinh (TieuDe, DuongDan, NoiDung, ThuTu,
                              HienMenu, KichHoat)
    VALUES (@TieuDe, @DuongDan, @NoiDung, @ThuTu, @HienMenu, @KichHoat);

    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE PROCEDURE sp_TrangTinh_Update
    @MaTrang  INT,
    @TieuDe   NVARCHAR(200),
    @DuongDan NVARCHAR(180),
    @NoiDung  NVARCHAR(MAX),
    @ThuTu    INT,
    @HienMenu BIT,
    @KichHoat BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    UPDATE tblTrangTinh
    SET    TieuDe = @TieuDe, DuongDan = @DuongDan, NoiDung = @NoiDung,
           ThuTu = @ThuTu, HienMenu = @HienMenu, KichHoat = @KichHoat,
           NgayCapNhat = GETDATE()
    WHERE  MaTrang = @MaTrang;

    SELECT @@ROWCOUNT;
END
GO

CREATE PROCEDURE sp_TrangTinh_Delete
    @MaTrang INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM tblTrangTinh WHERE MaTrang = @MaTrang;
    SELECT @@ROWCOUNT;
END
GO


/* ============================================================
   4. LOAI SAN PHAM - CAY CHA CON
   ============================================================ */

CREATE PROCEDURE sp_LoaiSanPham_GetAll
    @ChiKichHoat BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    /* Sap theo nhanh: loai cha dung ngay truoc cac loai con cua no, nho vay
       luoi quan tri va o chon loai deu hien dung hinh cay. */
    SELECT MaLoai, MaLoaiCha, TenLoai, DuongDan, MoTa, ThuTu, KichHoat,
           TenLoaiCha, SoSanPham,
           CASE WHEN MaLoaiCha IS NULL THEN 0 ELSE 1 END AS Cap
    FROM   vw_LoaiSanPhamCay
    WHERE  (@ChiKichHoat = 0 OR KichHoat = 1)
    ORDER BY ISNULL(MaLoaiCha, MaLoai), MaLoaiCha, ThuTu, TenLoai;
END
GO

CREATE PROCEDURE sp_LoaiSanPham_ThongKe
AS
BEGIN
    SET NOCOUNT ON;
    SELECT lsp.MaLoai,
           lsp.TenLoai,
           COUNT(sp.MaSanPham)                                AS SoLuong,
           SUM(CASE WHEN sp.TrangThai = 2 THEN 1 ELSE 0 END)  AS DangBan,
           ISNULL(SUM(sp.TonKho), 0)                          AS TonKho
    FROM   tblLoaiSanPham AS lsp
           LEFT JOIN tblSanPham AS sp ON lsp.MaLoai = sp.MaLoai
    GROUP BY lsp.MaLoai, lsp.TenLoai;
END
GO

CREATE PROCEDURE sp_LoaiSanPham_GetById
    @MaLoai INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaLoai, MaLoaiCha, TenLoai, DuongDan, MoTa, ThuTu, KichHoat,
           TenLoaiCha, SoSanPham
    FROM   vw_LoaiSanPhamCay
    WHERE  MaLoai = @MaLoai;
END
GO

CREATE PROCEDURE sp_LoaiSanPham_GetByDuongDan
    @DuongDan NVARCHAR(180)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaLoai, MaLoaiCha, TenLoai, DuongDan, MoTa, ThuTu, KichHoat,
           TenLoaiCha, SoSanPham
    FROM   vw_LoaiSanPhamCay
    WHERE  DuongDan = @DuongDan AND KichHoat = 1;
END
GO

CREATE PROCEDURE sp_LoaiSanPham_Insert
    @MaLoaiCha INT,
    @TenLoai   NVARCHAR(150),
    @DuongDan  NVARCHAR(180),
    @MoTa      NVARCHAR(400),
    @ThuTu     INT,
    @KichHoat  BIT,
    @ThongBao  NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @ThongBao = N'';

    /* Chi cho hai cap: loai cha phai la loai GOC.
       Khong phai gioi han cua cau truc du lieu - bang tu tham chieu chua duoc
       bao nhieu cap cung duoc - ma la gioi han cua GIAO DIEN: thanh danh muc
       va o chon loai chi dung cho hai cap. */
    IF @MaLoaiCha IS NOT NULL
       AND EXISTS (SELECT 1 FROM tblLoaiSanPham
                    WHERE MaLoai = @MaLoaiCha AND MaLoaiCha IS NOT NULL)
    BEGIN
        SET @ThongBao = N'Chỉ cho phép hai cấp: loại cha phải là loại gốc.';
        SELECT 0; RETURN;
    END

    INSERT INTO tblLoaiSanPham (MaLoaiCha, TenLoai, DuongDan, MoTa,
                                ThuTu, KichHoat)
    VALUES (@MaLoaiCha, @TenLoai, @DuongDan, @MoTa, @ThuTu, @KichHoat);

    SET @ThongBao = N'Đã thêm loại sản phẩm.';
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE PROCEDURE sp_LoaiSanPham_Update
    @MaLoai    INT,
    @MaLoaiCha INT,
    @TenLoai   NVARCHAR(150),
    @DuongDan  NVARCHAR(180),
    @MoTa      NVARCHAR(400),
    @ThuTu     INT,
    @KichHoat  BIT,
    @ThongBao  NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @ThongBao = N'';

    /* Mot loai khong the la cha cua chinh no: cay se co vong va truy van
       de quy fn_DemSanPhamTheoLoai se chay khong bao gio dung. */
    IF @MaLoaiCha = @MaLoai
    BEGIN
        SET @ThongBao = N'Một loại không thể là loại cha của chính nó.';
        SELECT 0; RETURN;
    END

    /* Loai dang co loai con thi khong duoc bien thanh loai con cua nguoi
       khac - lam vay la thanh cay ba cap. */
    IF @MaLoaiCha IS NOT NULL
       AND EXISTS (SELECT 1 FROM tblLoaiSanPham WHERE MaLoaiCha = @MaLoai)
    BEGIN
        SET @ThongBao = N'Loại này đang có loại con nên không thể chuyển thành loại con.';
        SELECT 0; RETURN;
    END

    IF @MaLoaiCha IS NOT NULL
       AND EXISTS (SELECT 1 FROM tblLoaiSanPham
                    WHERE MaLoai = @MaLoaiCha AND MaLoaiCha IS NOT NULL)
    BEGIN
        SET @ThongBao = N'Chỉ cho phép hai cấp: loại cha phải là loại gốc.';
        SELECT 0; RETURN;
    END

    UPDATE tblLoaiSanPham
    SET    MaLoaiCha = @MaLoaiCha, TenLoai = @TenLoai, DuongDan = @DuongDan,
           MoTa = @MoTa, ThuTu = @ThuTu, KichHoat = @KichHoat
    WHERE  MaLoai = @MaLoai;

    SET @ThongBao = N'Đã cập nhật loại sản phẩm.';
    SELECT @@ROWCOUNT;
END
GO

/* Trigger trg_LoaiSanPham_BeforeDelete con chan them mot lan nua ben duoi. */
CREATE PROCEDURE sp_LoaiSanPham_Delete
    @MaLoai   INT,
    @ThongBao NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @ThongBao = N'';

    IF EXISTS (SELECT 1 FROM tblSanPham WHERE MaLoai = @MaLoai)
    BEGIN
        SET @ThongBao = N'Không thể xóa loại còn sản phẩm. Hãy chuyển sản phẩm sang loại khác trước.';
        SELECT 0; RETURN;
    END

    IF EXISTS (SELECT 1 FROM tblLoaiSanPham WHERE MaLoaiCha = @MaLoai)
    BEGIN
        SET @ThongBao = N'Không thể xóa loại còn chứa loại con.';
        SELECT 0; RETURN;
    END

    DELETE FROM tblLoaiSanPham WHERE MaLoai = @MaLoai;
    SET @ThongBao = N'Đã xóa loại sản phẩm.';
    SELECT 1;
END
GO


/* ============================================================
   5. CHUYEN MUC TIN TUC
   ============================================================ */

CREATE PROCEDURE sp_ChuyenMucTin_GetAll
    @ChiKichHoat BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.MaChuyenMuc, c.TenChuyenMuc, c.DuongDan, c.ThuTu, c.KichHoat,
           (SELECT COUNT(1) FROM tblTin t
             WHERE t.MaChuyenMuc = c.MaChuyenMuc AND t.TrangThai = 2) AS SoTin
    FROM   tblChuyenMucTin c
    WHERE  (@ChiKichHoat = 0 OR c.KichHoat = 1)
    ORDER BY c.ThuTu, c.TenChuyenMuc;
END
GO

CREATE PROCEDURE sp_ChuyenMucTin_GetById
    @MaChuyenMuc INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaChuyenMuc, TenChuyenMuc, DuongDan, ThuTu, KichHoat
    FROM   tblChuyenMucTin
    WHERE  MaChuyenMuc = @MaChuyenMuc;
END
GO

CREATE PROCEDURE sp_ChuyenMucTin_GetByDuongDan
    @DuongDan NVARCHAR(180)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaChuyenMuc, TenChuyenMuc, DuongDan, ThuTu, KichHoat
    FROM   tblChuyenMucTin
    WHERE  DuongDan = @DuongDan AND KichHoat = 1;
END
GO

CREATE PROCEDURE sp_ChuyenMucTin_Insert
    @TenChuyenMuc NVARCHAR(150),
    @DuongDan     NVARCHAR(180),
    @ThuTu        INT,
    @KichHoat     BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    INSERT INTO tblChuyenMucTin (TenChuyenMuc, DuongDan, ThuTu, KichHoat)
    VALUES (@TenChuyenMuc, @DuongDan, @ThuTu, @KichHoat);

    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE PROCEDURE sp_ChuyenMucTin_Update
    @MaChuyenMuc  INT,
    @TenChuyenMuc NVARCHAR(150),
    @DuongDan     NVARCHAR(180),
    @ThuTu        INT,
    @KichHoat     BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    UPDATE tblChuyenMucTin
    SET    TenChuyenMuc = @TenChuyenMuc, DuongDan = @DuongDan,
           ThuTu = @ThuTu, KichHoat = @KichHoat
    WHERE  MaChuyenMuc = @MaChuyenMuc;

    SELECT @@ROWCOUNT;
END
GO

CREATE PROCEDURE sp_ChuyenMucTin_Delete
    @MaChuyenMuc INT,
    @ThongBao    NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ThongBao = N'';

    IF EXISTS (SELECT 1 FROM tblTin WHERE MaChuyenMuc = @MaChuyenMuc)
    BEGIN
        SET @ThongBao = N'Không thể xóa chuyên mục còn bài viết.';
        SELECT 0; RETURN;
    END

    DELETE FROM tblChuyenMucTin WHERE MaChuyenMuc = @MaChuyenMuc;
    SET @ThongBao = N'Đã xóa chuyên mục.';
    SELECT 1;
END
GO


/* ============================================================
   6. SAN PHAM / DICH VU
   ============================================================ */

/* Danh sach cho khu quan tri: khong loc trang thai, co phan trang va loc.
   Phan trang lam O PHIA CSDL bang OFFSET - FETCH chu khong tai het roi cat
   trong bo nho. */
CREATE PROCEDURE sp_SanPham_GetPaged
    @MaLoai    INT = NULL,
    @TrangThai TINYINT = NULL,
    @LaDichVu  BIT = NULL,
    @TuKhoa    NVARCHAR(200) = NULL,
    @SapTheo   NVARCHAR(30) = N'NgayTao',
    @TangDan   BIT = 0,
    @Trang     INT = 1,
    @CoTrang   INT = 20,
    @TongSo    INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Trang < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 20;

    DECLARE @Loc TABLE (MaSanPham INT PRIMARY KEY);

    INSERT INTO @Loc (MaSanPham)
    SELECT MaSanPham
    FROM   vw_SanPhamChiTiet
    WHERE  (@MaLoai    IS NULL OR MaLoai = @MaLoai)
      AND  (@TrangThai IS NULL OR TrangThai = @TrangThai)
      AND  (@LaDichVu  IS NULL OR LaDichVu = @LaDichVu)
      AND  (@TuKhoa    IS NULL OR @TuKhoa = N''
            OR TenSanPham LIKE N'%' + @TuKhoa + N'%'
            OR MaSKU      LIKE N'%' + @TuKhoa + N'%');

    SELECT @TongSo = COUNT(1) FROM @Loc;

    SELECT s.MaSanPham, s.MaLoai, s.MaLinhVuc, s.TenSanPham, s.DuongDan,
           s.MaSKU, s.MoTaNgan, s.AnhDaiDien, s.DonGia, s.GiaKhuyenMai,
           s.GiaBan, s.TonKho, s.LaDichVu, s.NoiBat, s.TrangThai,
           s.LuotXem, s.NgayTao, s.TenLoai, s.TenLinhVuc
    FROM   vw_SanPhamChiTiet s
           INNER JOIN @Loc f ON f.MaSanPham = s.MaSanPham
    ORDER BY
        /* Ten cot sap xep da duoc doi chieu voi danh sach trang o tang nghiep
           vu truoc khi xuong day, nen khong co duong nao chen chuoi la vao. */
        CASE WHEN @TangDan = 1 THEN
            CASE @SapTheo WHEN N'TenSanPham' THEN s.TenSanPham
                          WHEN N'MaSKU'      THEN s.MaSKU
                          WHEN N'TenLoai'    THEN s.TenLoai END END ASC,
        CASE WHEN @TangDan = 0 THEN
            CASE @SapTheo WHEN N'TenSanPham' THEN s.TenSanPham
                          WHEN N'MaSKU'      THEN s.MaSKU
                          WHEN N'TenLoai'    THEN s.TenLoai END END DESC,
        CASE WHEN @TangDan = 1 THEN
            CASE @SapTheo WHEN N'DonGia'  THEN s.GiaBan
                          WHEN N'TonKho'  THEN CAST(ISNULL(s.TonKho, -1) AS DECIMAL(18,0))
                          WHEN N'LuotXem' THEN CAST(s.LuotXem AS DECIMAL(18,0)) END END ASC,
        CASE WHEN @TangDan = 0 THEN
            CASE @SapTheo WHEN N'DonGia'  THEN s.GiaBan
                          WHEN N'TonKho'  THEN CAST(ISNULL(s.TonKho, -1) AS DECIMAL(18,0))
                          WHEN N'LuotXem' THEN CAST(s.LuotXem AS DECIMAL(18,0)) END END DESC,
        CASE WHEN @TangDan = 1 THEN s.NgayTao END ASC,
        s.NgayTao DESC, s.MaSanPham DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

CREATE PROCEDURE sp_SanPham_GetById
    @MaSanPham INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaSanPham, MaLoai, MaLinhVuc, TenSanPham, DuongDan, MaSKU,
           MoTaNgan, NoiDung, AnhDaiDien, DonGia, GiaKhuyenMai, GiaBan,
           TonKho, LaDichVu, NoiBat, TrangThai, LuotXem, NgayTao,
           TenLoai, DuongDanLoai, TenLinhVuc
    FROM   vw_SanPhamChiTiet
    WHERE  MaSanPham = @MaSanPham;
END
GO

/* Danh sach cong khai: CHI san pham dang ban.
   Dieu kien TrangThai = 2 nam trong chinh cau truy van, nen khach sua so
   tren duong dan cung khong xem duoc san pham dang an. */
CREATE PROCEDURE sp_SanPham_GetDangBan
    @MaLoai   INT = NULL,
    @LaDichVu BIT = NULL,
    @TuKhoa   NVARCHAR(200) = NULL,
    @GiaTu    DECIMAL(18,0) = NULL,
    @GiaDen   DECIMAL(18,0) = NULL,
    @SapTheo  NVARCHAR(20) = N'Moi',
    @Trang    INT = 1,
    @CoTrang  INT = 12,
    @TongSo   INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Trang < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 12;

    /* Mo loai CHA thi hien luon san pham cua cac loai con - dung nhu cach
       mot trang ban hang that hoat dong. Lay tap loai bang truy van de quy. */
    DECLARE @Loai TABLE (MaLoai INT PRIMARY KEY);

    IF @MaLoai IS NULL
    BEGIN
        INSERT INTO @Loai (MaLoai) SELECT MaLoai FROM tblLoaiSanPham;
    END
    ELSE
    BEGIN
        ;WITH Cay AS (
            SELECT MaLoai FROM tblLoaiSanPham WHERE MaLoai = @MaLoai
            UNION ALL
            SELECT l.MaLoai
            FROM   tblLoaiSanPham l INNER JOIN Cay ON Cay.MaLoai = l.MaLoaiCha
        )
        INSERT INTO @Loai (MaLoai) SELECT MaLoai FROM Cay;
    END

    DECLARE @Loc TABLE (MaSanPham INT PRIMARY KEY, GiaBan DECIMAL(18,0),
                        TenSanPham NVARCHAR(200), NgayTao DATETIME);

    INSERT INTO @Loc (MaSanPham, GiaBan, TenSanPham, NgayTao)
    SELECT s.MaSanPham, s.GiaBan, s.TenSanPham, s.NgayTao
    FROM   vw_SanPhamChiTiet s
           INNER JOIN @Loai l ON l.MaLoai = s.MaLoai
    WHERE  s.TrangThai = 2
      AND  (@LaDichVu IS NULL OR s.LaDichVu = @LaDichVu)
      AND  (@GiaTu    IS NULL OR s.GiaBan >= @GiaTu)
      AND  (@GiaDen   IS NULL OR s.GiaBan <= @GiaDen)
      AND  (@TuKhoa   IS NULL OR @TuKhoa = N''
            OR s.TenSanPham LIKE N'%' + @TuKhoa + N'%'
            OR s.MoTaNgan   LIKE N'%' + @TuKhoa + N'%');

    SELECT @TongSo = COUNT(1) FROM @Loc;

    SELECT s.MaSanPham, s.MaLoai, s.TenSanPham, s.DuongDan, s.MaSKU,
           s.MoTaNgan, s.AnhDaiDien, s.DonGia, s.GiaKhuyenMai, s.GiaBan,
           s.TonKho, s.LaDichVu, s.NoiBat, s.LuotXem, s.NgayTao,
           s.TenLoai, s.DuongDanLoai, s.TenLinhVuc
    FROM   vw_SanPhamChiTiet s
           INNER JOIN @Loc f ON f.MaSanPham = s.MaSanPham
    ORDER BY
        CASE @SapTheo WHEN N'GiaTang'  THEN s.GiaBan END ASC,
        CASE @SapTheo WHEN N'GiaGiam'  THEN s.GiaBan END DESC,
        CASE @SapTheo WHEN N'TenAZ'    THEN s.TenSanPham END ASC,
        CASE @SapTheo WHEN N'XemNhieu' THEN s.LuotXem END DESC,
        s.NgayTao DESC, s.MaSanPham DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

CREATE PROCEDURE sp_SanPham_GetByDuongDan
    @DuongDan NVARCHAR(230)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaSanPham, MaLoai, MaLinhVuc, TenSanPham, DuongDan, MaSKU,
           MoTaNgan, NoiDung, AnhDaiDien, DonGia, GiaKhuyenMai, GiaBan,
           TonKho, LaDichVu, NoiBat, TrangThai, LuotXem, NgayTao,
           TenLoai, DuongDanLoai, TenLinhVuc
    FROM   vw_SanPhamChiTiet
    WHERE  DuongDan = @DuongDan AND TrangThai = 2;
END
GO

CREATE PROCEDURE sp_SanPham_GetNoiBat
    @SoLuong INT = 8
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@SoLuong)
           MaSanPham, MaLoai, TenSanPham, DuongDan, MaSKU, MoTaNgan,
           AnhDaiDien, DonGia, GiaKhuyenMai, GiaBan, TonKho, LaDichVu,
           NoiBat, LuotXem, NgayTao, TenLoai, TenLinhVuc
    FROM   vw_SanPhamChiTiet
    WHERE  TrangThai = 2 AND NoiBat = 1
    ORDER BY NgayTao DESC;
END
GO

CREATE PROCEDURE sp_SanPham_Insert
    @MaLoai       INT,
    @MaLinhVuc    INT,
    @TenSanPham   NVARCHAR(200),
    @DuongDan     NVARCHAR(230),
    @MaSKU        NVARCHAR(40),
    @MoTaNgan     NVARCHAR(500),
    @NoiDung      NVARCHAR(MAX),
    @AnhDaiDien   NVARCHAR(250),
    @DonGia       DECIMAL(18,0),
    @GiaKhuyenMai DECIMAL(18,0),
    @TonKho       INT,
    @LaDichVu     BIT,
    @NoiBat       BIT,
    @TrangThai    TINYINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    /* Dich vu khong quan ly ton kho - rang buoc CK_tblSanPham_KhoDV bat buoc
       cot TonKho phai NULL khi LaDichVu = 1. */
    IF @LaDichVu = 1 SET @TonKho = NULL;
    ELSE IF @TonKho IS NULL SET @TonKho = 0;

    INSERT INTO tblSanPham (MaLoai, MaLinhVuc, TenSanPham, DuongDan, MaSKU,
                            MoTaNgan, NoiDung, AnhDaiDien, DonGia,
                            GiaKhuyenMai, TonKho, LaDichVu, NoiBat, TrangThai)
    VALUES (@MaLoai, @MaLinhVuc, @TenSanPham, @DuongDan, @MaSKU,
            @MoTaNgan, @NoiDung, @AnhDaiDien, @DonGia,
            @GiaKhuyenMai, @TonKho, @LaDichVu, @NoiBat, @TrangThai);

    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE PROCEDURE sp_SanPham_Update
    @MaSanPham    INT,
    @MaLoai       INT,
    @MaLinhVuc    INT,
    @TenSanPham   NVARCHAR(200),
    @DuongDan     NVARCHAR(230),
    @MaSKU        NVARCHAR(40),
    @MoTaNgan     NVARCHAR(500),
    @NoiDung      NVARCHAR(MAX),
    @AnhDaiDien   NVARCHAR(250),
    @DonGia       DECIMAL(18,0),
    @GiaKhuyenMai DECIMAL(18,0),
    @TonKho       INT,
    @LaDichVu     BIT,
    @NoiBat       BIT,
    @TrangThai    TINYINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @LaDichVu = 1 SET @TonKho = NULL;
    ELSE IF @TonKho IS NULL SET @TonKho = 0;

    UPDATE tblSanPham
    SET    MaLoai = @MaLoai, MaLinhVuc = @MaLinhVuc,
           TenSanPham = @TenSanPham, DuongDan = @DuongDan, MaSKU = @MaSKU,
           MoTaNgan = @MoTaNgan, NoiDung = @NoiDung, AnhDaiDien = @AnhDaiDien,
           DonGia = @DonGia, GiaKhuyenMai = @GiaKhuyenMai,
           TonKho = @TonKho, LaDichVu = @LaDichVu,
           NoiBat = @NoiBat, TrangThai = @TrangThai
    WHERE  MaSanPham = @MaSanPham;

    SELECT @@ROWCOUNT;
END
GO

/* San pham da nam trong don hang thi KHONG xoa han, chi chuyen sang ngung
   ban. Xoa han se lam vo lich su don - chi tiet don tro sang san pham nay
   bang khoa ngoai. */
CREATE PROCEDURE sp_SanPham_Delete
    @MaSanPham INT,
    @ThongBao  NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @ThongBao = N'';

    IF EXISTS (SELECT 1 FROM tblChiTietDonHang WHERE MaSanPham = @MaSanPham)
    BEGIN
        UPDATE tblSanPham SET TrangThai = 3 WHERE MaSanPham = @MaSanPham;
        SET @ThongBao = N'Sản phẩm đã có trong đơn hàng nên chỉ được chuyển sang Ngừng bán, không xóa hẳn.';
        SELECT 0; RETURN;
    END

    DELETE FROM tblSanPham WHERE MaSanPham = @MaSanPham;
    SET @ThongBao = N'Đã xóa sản phẩm.';
    SELECT 1;
END
GO

CREATE PROCEDURE sp_SanPham_TangLuotXem
    @MaSanPham INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE tblSanPham SET LuotXem = LuotXem + 1 WHERE MaSanPham = @MaSanPham;
    SELECT @@ROWCOUNT;
END
GO

CREATE PROCEDURE sp_SanPham_SetNoiBat
    @DanhSachMa NVARCHAR(MAX),
    @NoiBat     BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Ma TABLE (MaSanPham INT PRIMARY KEY);

    /* TRY_CAST chu khong CAST: mot phan tu khong phai so thi bi bo qua thay
       vi lam ca cau lenh that bai. */
    INSERT INTO @Ma (MaSanPham)
    SELECT DISTINCT TRY_CAST(LTRIM(RTRIM(value)) AS INT)
    FROM   STRING_SPLIT(ISNULL(@DanhSachMa, N''), ',')
    WHERE  TRY_CAST(LTRIM(RTRIM(value)) AS INT) IS NOT NULL;

    UPDATE s SET s.NoiBat = @NoiBat
    FROM   tblSanPham s INNER JOIN @Ma m ON m.MaSanPham = s.MaSanPham;

    SELECT @@ROWCOUNT;
END
GO


/* ==================================================================
   7. DON HANG

   sp_DonHang_DatHang la THU TUC TRONG TAM cua de tai.

   BAI TOAN: hai khach cung mua mot san pham chi con 1 cai, cach nhau mot
   phan nghin giay. Doan ma "doc ton kho, neu con thi ghi don roi tru kho"
   trong hoan toan hop ly va chay dung khi thu mot minh - nhung giua luc doc
   va luc ghi luon co mot khe thoi gian, va trong khe do nguoi kia co the da
   tru xong. Ket qua la ban 2 cai khi chi con 1.

   BA LOP BAO VE:

     Lop 1 - Giao dien: trang chi tiet san pham va gio hang khong cho nhap
             so luong lon hon ton kho. Chi la tien loi cho nguoi dung, KHONG
             phai bien phap an toan: gia tri gui len co the sua.

     Lop 2 - Thu tuc nay: doc ton kho bang WITH (UPDLOCK, HOLDLOCK) trong
             mot transaction. UPDLOCK giu khoa cap nhat tu luc DOC, nen khach
             thu hai phai cho; HOLDLOCK giu khoa den het transaction, nen
             khong ai chen duoc dong moi vao giua.

     Lop 3 - Rang buoc CK_tblSanPham_TonKho CHECK (TonKho >= 0) o tang CSDL.
             Day la luoi cuoi: du lenh UPDATE den tu dau di nua thi ton kho
             cung khong bao gio am.

   Lop 2 lam viec chinh. Lop 3 ton tai vi mot ngay nao do co the co nguoi
   viet mot duong ghi khac ma quen khoa - luc do rang buoc van chan.
   ================================================================== */
CREATE PROCEDURE sp_DonHang_DatHang
    @MaKhachHang  INT = NULL,
    @HoTen        NVARCHAR(100),
    @DienThoai    NVARCHAR(20),
    @Email        NVARCHAR(100) = NULL,
    @DiaChiGiao   NVARCHAR(250),
    @GhiChu       NVARCHAR(500) = NULL,
    @GioHang      XML,
    @MaDonHienThi NVARCHAR(20) OUTPUT,
    @ThongBao     NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @ThongBao = N'';
    SET @MaDonHienThi = N'';

    /* ---- Doc gio hang tu XML.
       Dung XML chu khong noi chuoi: XElement o tang ung dung tu thoat ky tu
       dac biet, nen khong co duong nao chen du lieu la vao cau lenh. */
    DECLARE @MH TABLE (MaSanPham INT PRIMARY KEY, SoLuong INT);

    INSERT INTO @MH (MaSanPham, SoLuong)
    SELECT x.value('@sp', 'INT'), x.value('@sl', 'INT')
    FROM   @GioHang.nodes('/gio/mh') AS t(x)
    WHERE  x.value('@sp', 'INT') IS NOT NULL
      AND  x.value('@sl', 'INT') > 0;

    IF NOT EXISTS (SELECT 1 FROM @MH)
    BEGIN
        SET @ThongBao = N'Giỏ hàng đang trống.';
        SELECT 0; RETURN;
    END

    BEGIN TRAN;

        /* ---- Lop 2: KHOA va doc ton kho trong cung mot cau lenh.
           Doc truoc roi khoa sau la vo nghia - khe thoi gian nam dung o giua
           hai buoc do. */
        DECLARE @SP TABLE (MaSanPham INT PRIMARY KEY, TenSanPham NVARCHAR(200),
                           MaSKU NVARCHAR(40), GiaBan DECIMAL(18,0),
                           TonKho INT, LaDichVu BIT, TrangThai TINYINT,
                           SoLuong INT);

        INSERT INTO @SP (MaSanPham, TenSanPham, MaSKU, GiaBan, TonKho,
                         LaDichVu, TrangThai, SoLuong)
        SELECT s.MaSanPham, s.TenSanPham, s.MaSKU,
               ISNULL(s.GiaKhuyenMai, s.DonGia),
               s.TonKho, s.LaDichVu, s.TrangThai, m.SoLuong
        FROM   tblSanPham s WITH (UPDLOCK, HOLDLOCK)
               INNER JOIN @MH m ON m.MaSanPham = s.MaSanPham;

        /* ---- Co ma san pham khong ton tai */
        IF (SELECT COUNT(1) FROM @SP) <> (SELECT COUNT(1) FROM @MH)
        BEGIN
            ROLLBACK;
            SET @ThongBao = N'Giỏ hàng có sản phẩm không còn tồn tại. Vui lòng tải lại trang.';
            SELECT 0; RETURN;
        END

        /* ---- Co san pham khong con ban */
        DECLARE @TenNgungBan NVARCHAR(200) =
            (SELECT TOP 1 TenSanPham FROM @SP WHERE TrangThai <> 2);

        IF @TenNgungBan IS NOT NULL
        BEGIN
            ROLLBACK;
            SET @ThongBao = N'Sản phẩm "' + @TenNgungBan + N'" hiện không còn được bán.';
            SELECT 0; RETURN;
        END

        /* ---- Kiem ton kho. Dich vu (LaDichVu = 1) khong tru kho nen bo qua.
           Bao ro TEN san pham va so luong CON LAI - de khach biet phai sua
           gi, thay vi nhan mot cau chung chung. */
        DECLARE @TenThieu NVARCHAR(200), @ConLai INT;

        SELECT TOP 1 @TenThieu = TenSanPham, @ConLai = TonKho
        FROM   @SP
        WHERE  LaDichVu = 0 AND TonKho < SoLuong;

        IF @TenThieu IS NOT NULL
        BEGIN
            ROLLBACK;
            SET @ThongBao = N'Sản phẩm "' + @TenThieu + N'" chỉ còn '
                          + CAST(@ConLai AS NVARCHAR(20)) + N' sản phẩm.';
            SELECT 0; RETURN;
        END

        /* ---- Sinh ma tra cuu cong khai.
           KHONG dung MaDonHang (so tu tang) lam ma tra cuu: doan so ke tiep
           la xem duoc don cua nguoi khac. Ma nay gom ngay dat va 8 ky tu
           ngau nhien, vong lap chi de xu ly truong hop trung hiem gap. */
        DECLARE @Lan INT = 0;
        WHILE @Lan < 5
        BEGIN
            SET @MaDonHienThi = N'DH' + FORMAT(GETDATE(), 'yyMMdd')
                + UPPER(LEFT(REPLACE(CAST(NEWID() AS NVARCHAR(40)), N'-', N''), 8));

            IF NOT EXISTS (SELECT 1 FROM tblDonHang
                            WHERE MaDonHienThi = @MaDonHienThi) BREAK;
            SET @Lan = @Lan + 1;
        END

        DECLARE @Tong DECIMAL(18,0) =
            (SELECT SUM(GiaBan * SoLuong) FROM @SP);

        INSERT INTO tblDonHang (MaDonHienThi, MaKhachHang, HoTen, DienThoai,
                                Email, DiaChiGiao, GhiChu, TongTien,
                                TrangThai, NguoiCapNhat)
        VALUES (@MaDonHienThi, @MaKhachHang, @HoTen, @DienThoai,
                @Email, @DiaChiGiao, @GhiChu, @Tong, 1, @MaKhachHang);

        DECLARE @MaDon INT = CAST(SCOPE_IDENTITY() AS INT);

        /* ---- Chi tiet don: COP LAI ten, ma SKU va gia.
           Khong tro sang tblSanPham de lay gia luc in hoa don: hom sau admin
           doi gia la moi don cu doi theo, tong tien khong con khop voi so
           khach da dong. */
        INSERT INTO tblChiTietDonHang (MaDonHang, MaSanPham, TenSanPham,
                                       MaSKU, DonGia, SoLuong)
        SELECT @MaDon, MaSanPham, TenSanPham, MaSKU, GiaBan, SoLuong
        FROM   @SP;

        /* ---- Tru kho. Chi tru hang hoa, khong tru dich vu. */
        UPDATE s
        SET    s.TonKho = s.TonKho - p.SoLuong
        FROM   tblSanPham s
               INNER JOIN @SP p ON p.MaSanPham = s.MaSanPham
        WHERE  s.LaDichVu = 0;

        /* Trigger trg_DonHang_AfterUpdate chi ghi nhat ky khi UPDATE, nen
           dong dau tien cua don phai ghi tay o day. */
        INSERT INTO tblLichSuDon (MaDonHang, TrangThaiCu, TrangThaiMoi,
                                  NguoiThucHien)
        VALUES (@MaDon, NULL, 1, @MaKhachHang);

    COMMIT;

    SET @ThongBao = N'Đã đặt hàng thành công.';
    SELECT @MaDon;
END
GO


/* Doi trang thai don - dieu khien QUY TRINH XU LY DON của de bai.

   Bang @ChoPhep liet ke TUNG buoc chuyen hop le. Viet ro ra nhu vay dai hon
   mot chuoi cau IF, nhung doc lai la thay ngay quy trinh, va khong the "nhay
   coc" tu Cho xac nhan thang sang Da giao.

   HUY DON thi TRA LAI TON KHO. Neu quen buoc nay thi moi don bi huy la mot
   lan hang bien mat khoi kho tren giay to. */
CREATE PROCEDURE sp_DonHang_DoiTrangThai
    @MaDonHang     INT,
    @TrangThaiMoi  TINYINT,
    @NguoiThucHien INT,
    @LyDo          NVARCHAR(500) = NULL,
    @ThongBao      NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @ThongBao = N'';

    DECLARE @Cu TINYINT = (SELECT TrangThai FROM tblDonHang
                            WHERE MaDonHang = @MaDonHang);

    IF @Cu IS NULL
    BEGIN
        SET @ThongBao = N'Không tìm thấy đơn hàng.';
        SELECT 0; RETURN;
    END

    IF @Cu = @TrangThaiMoi
    BEGIN
        SET @ThongBao = N'Đơn hàng đang ở đúng trạng thái này rồi.';
        SELECT 0; RETURN;
    END

    DECLARE @ChoPhep TABLE (Cu TINYINT, Moi TINYINT);
    INSERT INTO @ChoPhep (Cu, Moi) VALUES
        (1, 2), (1, 5),   -- cho xac nhan -> xac nhan / huy
        (2, 3), (2, 5),   -- da xac nhan  -> dang giao / huy
        (3, 4), (3, 5);   -- dang giao    -> da giao / huy

    IF NOT EXISTS (SELECT 1 FROM @ChoPhep
                    WHERE Cu = @Cu AND Moi = @TrangThaiMoi)
    BEGIN
        SET @ThongBao = N'Không thể chuyển đơn hàng từ trạng thái hiện tại sang trạng thái này.';
        SELECT 0; RETURN;
    END

    /* Huy don thi BAT BUOC co ly do - khach phai biet vi sao don bi huy */
    IF @TrangThaiMoi = 5 AND (@LyDo IS NULL OR LTRIM(RTRIM(@LyDo)) = N'')
    BEGIN
        SET @ThongBao = N'Phải ghi lý do khi hủy đơn hàng.';
        SELECT 0; RETURN;
    END

    BEGIN TRAN;

        /* DOC LAI trang thai TRONG transaction, co khoa dong don.
           @Cu o tren duoc doc truoc BEGIN TRAN nen chi la ban doc "lac quan":
           hai nguoi cung bam Huy se cung thay @Cu = 1, cung qua kiem tra,
           roi cung cong kho - hang tu dung xuat hien them. UPDLOCK + HOLDLOCK
           buoc nguoi den sau phai cho nguoi den truoc xong, roi doc lai thay
           trang thai da doi va bi tu choi o day. */
        DECLARE @CuTrongTran TINYINT =
            (SELECT TrangThai FROM tblDonHang WITH (UPDLOCK, HOLDLOCK)
              WHERE MaDonHang = @MaDonHang);

        IF @CuTrongTran IS NULL OR @CuTrongTran <> @Cu
        BEGIN
            ROLLBACK;
            SET @ThongBao = N'Đơn hàng vừa được người khác cập nhật. Vui lòng tải lại trang.';
            SELECT 0; RETURN;
        END

        /* Tra lai ton kho khi huy don. Lam TRUOC khi doi trang thai, va chi
           lam mot lan: trang thai da duoc kiem lai trong transaction o tren
           (co khoa), nen khong the tra kho hai lan cho cung mot don. */
        IF @TrangThaiMoi = 5
        BEGIN
            UPDATE s
            SET    s.TonKho = s.TonKho + c.SoLuong
            FROM   tblSanPham s WITH (UPDLOCK)
                   INNER JOIN tblChiTietDonHang c ON c.MaSanPham = s.MaSanPham
            WHERE  c.MaDonHang = @MaDonHang AND s.LaDichVu = 0;
        END

        UPDATE tblDonHang
        SET    TrangThai    = @TrangThaiMoi,
               LyDoHuy      = CASE WHEN @TrangThaiMoi = 5 THEN @LyDo ELSE LyDoHuy END,
               NguoiXuLy    = @NguoiThucHien,
               NgayCapNhat  = GETDATE(),
               NguoiCapNhat = @NguoiThucHien
        WHERE  MaDonHang = @MaDonHang;

    COMMIT;

    SET @ThongBao = N'Đã cập nhật trạng thái đơn hàng.';
    SELECT 1;
END
GO

CREATE PROCEDURE sp_DonHang_GetPaged
    @TrangThai INT = NULL,
    @TuKhoa    NVARCHAR(100) = NULL,
    @TuNgay    DATETIME = NULL,
    @DenNgay   DATETIME = NULL,
    @Trang     INT = 1,
    @CoTrang   INT = 20,
    @TongSo    INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Trang < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 20;

    DECLARE @Loc TABLE (MaDonHang INT PRIMARY KEY);

    INSERT INTO @Loc (MaDonHang)
    SELECT MaDonHang
    FROM   vw_DonHangTongHop
    WHERE  (@TrangThai IS NULL OR TrangThai = @TrangThai)
      AND  (@TuNgay    IS NULL OR NgayDat >= @TuNgay)
      AND  (@DenNgay   IS NULL OR NgayDat < DATEADD(DAY, 1, @DenNgay))
      AND  (@TuKhoa    IS NULL OR @TuKhoa = N''
            OR MaDonHienThi LIKE N'%' + @TuKhoa + N'%'
            OR HoTen        LIKE N'%' + @TuKhoa + N'%'
            OR DienThoai    LIKE N'%' + @TuKhoa + N'%');

    SELECT @TongSo = COUNT(1) FROM @Loc;

    SELECT d.MaDonHang, d.MaDonHienThi, d.MaKhachHang, d.HoTen, d.DienThoai,
           d.Email, d.DiaChiGiao, d.GhiChu, d.TongTien, d.TrangThai,
           d.LyDoHuy, d.NgayDat, d.NgayCapNhat, d.SoMatHang, d.TongSoLuong,
           d.TienTinhLai, d.TenNguoiXuLy
    FROM   vw_DonHangTongHop d
           INNER JOIN @Loc f ON f.MaDonHang = d.MaDonHang
    ORDER BY d.NgayDat DESC, d.MaDonHang DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

CREATE PROCEDURE sp_DonHang_GetById
    @MaDonHang INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaDonHang, MaDonHienThi, MaKhachHang, HoTen, DienThoai, Email,
           DiaChiGiao, GhiChu, TongTien, TrangThai, LyDoHuy, NgayDat,
           NgayCapNhat, SoMatHang, TongSoLuong, TienTinhLai, TenNguoiXuLy
    FROM   vw_DonHangTongHop
    WHERE  MaDonHang = @MaDonHang;
END
GO

/* Tra cuu cong khai bang ma don. Khong tra ve email va ghi chu day du -
   ai co ma don cung xem duoc, nen chi hien vua du de doi chieu. */
CREATE PROCEDURE sp_DonHang_GetByMaHienThi
    @MaDonHienThi NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaDonHang, MaDonHienThi, MaKhachHang, HoTen, DienThoai,
           DiaChiGiao, TongTien, TrangThai, LyDoHuy, NgayDat, NgayCapNhat,
           SoMatHang, TongSoLuong
    FROM   vw_DonHangTongHop
    WHERE  MaDonHienThi = @MaDonHienThi;
END
GO

CREATE PROCEDURE sp_DonHang_GetByKhachHang
    @MaKhachHang INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaDonHang, MaKhachHang, MaDonHienThi, HoTen, DienThoai, DiaChiGiao,
           TongTien, TrangThai, LyDoHuy, NgayDat, NgayCapNhat,
           SoMatHang, TongSoLuong
    FROM   vw_DonHangTongHop
    WHERE  MaKhachHang = @MaKhachHang
    ORDER BY NgayDat DESC;
END
GO

CREATE PROCEDURE sp_DonHang_GetChiTiet
    @MaDonHang INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.MaChiTiet, c.MaSanPham, c.TenSanPham, c.MaSKU, c.DonGia,
           c.SoLuong, (c.DonGia * c.SoLuong) AS ThanhTien,
           s.DuongDan, s.AnhDaiDien
    FROM   tblChiTietDonHang c
           LEFT JOIN tblSanPham s ON s.MaSanPham = c.MaSanPham
    WHERE  c.MaDonHang = @MaDonHang
    ORDER BY c.MaChiTiet;
END
GO

CREATE PROCEDURE sp_DonHang_GetLichSu
    @MaDonHang INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT l.MaLichSu, l.TrangThaiCu, l.TrangThaiMoi, l.ThoiGian,
           ISNULL(u.FullName, u.Username) AS TenNguoiThucHien
    FROM   tblLichSuDon l
           LEFT JOIN tblUser u ON u.UserID = l.NguoiThucHien
    WHERE  l.MaDonHang = @MaDonHang
    ORDER BY l.MaLichSu;
END
GO


/* ============================================================
   8. TIN TUC
   ============================================================ */

CREATE PROCEDURE sp_Tin_GetPaged
    @MaChuyenMuc INT = NULL,
    @TrangThai   INT = NULL,
    @TuKhoa      NVARCHAR(200) = NULL,
    @Trang       INT = 1,
    @CoTrang     INT = 20,
    @TongSo      INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Trang < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 20;

    DECLARE @Loc TABLE (MaTin INT PRIMARY KEY);

    INSERT INTO @Loc (MaTin)
    SELECT t.MaTin
    FROM   tblTin t
    WHERE  (@MaChuyenMuc IS NULL OR t.MaChuyenMuc = @MaChuyenMuc)
      AND  (@TrangThai   IS NULL OR t.TrangThai = @TrangThai)
      AND  (@TuKhoa      IS NULL OR @TuKhoa = N''
            OR t.TieuDe LIKE N'%' + @TuKhoa + N'%'
            OR t.TomTat LIKE N'%' + @TuKhoa + N'%');

    SELECT @TongSo = COUNT(1) FROM @Loc;

    SELECT t.MaTin, t.MaChuyenMuc, t.TieuDe, t.DuongDan, t.TomTat,
           t.AnhDaiDien, t.NoiBat, t.LuotXem, t.TrangThai, t.TacGia,
           t.NgayTao, t.NgayDang,
           c.TenChuyenMuc, ISNULL(u.FullName, u.Username) AS TenTacGia
    FROM   tblTin t
           INNER JOIN @Loc f            ON f.MaTin = t.MaTin
           INNER JOIN tblChuyenMucTin c ON c.MaChuyenMuc = t.MaChuyenMuc
           INNER JOIN tblUser u         ON u.UserID = t.TacGia
    ORDER BY t.NgayTao DESC, t.MaTin DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

CREATE PROCEDURE sp_Tin_GetById
    @MaTin INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.MaTin, t.MaChuyenMuc, t.TieuDe, t.DuongDan, t.TomTat, t.NoiDung,
           t.AnhDaiDien, t.NoiBat, t.LuotXem, t.TrangThai, t.TacGia,
           t.NgayTao, t.NgayDang,
           c.TenChuyenMuc, c.DuongDan AS DuongDanChuyenMuc,
           ISNULL(u.FullName, u.Username) AS TenTacGia
    FROM   tblTin t
           INNER JOIN tblChuyenMucTin c ON c.MaChuyenMuc = t.MaChuyenMuc
           INNER JOIN tblUser u         ON u.UserID = t.TacGia
    WHERE  t.MaTin = @MaTin;
END
GO

/* Danh sach cong khai: CHI tin DA DANG. */
CREATE PROCEDURE sp_Tin_GetDaDang
    @MaChuyenMuc INT = NULL,
    @TuKhoa      NVARCHAR(200) = NULL,
    @Trang       INT = 1,
    @CoTrang     INT = 9,
    @TongSo      INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Trang < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 9;

    DECLARE @Loc TABLE (MaTin INT PRIMARY KEY);

    INSERT INTO @Loc (MaTin)
    SELECT MaTin
    FROM   tblTin
    WHERE  TrangThai = 2
      AND  (@MaChuyenMuc IS NULL OR MaChuyenMuc = @MaChuyenMuc)
      AND  (@TuKhoa      IS NULL OR @TuKhoa = N''
            OR TieuDe LIKE N'%' + @TuKhoa + N'%'
            OR TomTat LIKE N'%' + @TuKhoa + N'%');

    SELECT @TongSo = COUNT(1) FROM @Loc;

    SELECT t.MaTin, t.MaChuyenMuc, t.TieuDe, t.DuongDan, t.TomTat,
           t.AnhDaiDien, t.NoiBat, t.LuotXem, t.NgayDang,
           c.TenChuyenMuc, ISNULL(u.FullName, u.Username) AS TenTacGia
    FROM   tblTin t
           INNER JOIN @Loc f            ON f.MaTin = t.MaTin
           INNER JOIN tblChuyenMucTin c ON c.MaChuyenMuc = t.MaChuyenMuc
           INNER JOIN tblUser u         ON u.UserID = t.TacGia
    ORDER BY t.NgayDang DESC, t.MaTin DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

CREATE PROCEDURE sp_Tin_GetByDuongDan
    @DuongDan NVARCHAR(280)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.MaTin, t.MaChuyenMuc, t.TieuDe, t.DuongDan, t.TomTat, t.NoiDung,
           t.AnhDaiDien, t.NoiBat, t.LuotXem, t.TrangThai, t.TacGia,
           t.NgayTao, t.NgayDang,
           c.TenChuyenMuc, c.DuongDan AS DuongDanChuyenMuc,
           ISNULL(u.FullName, u.Username) AS TenTacGia
    FROM   tblTin t
           INNER JOIN tblChuyenMucTin c ON c.MaChuyenMuc = t.MaChuyenMuc
           INNER JOIN tblUser u         ON u.UserID = t.TacGia
    WHERE  t.DuongDan = @DuongDan AND t.TrangThai = 2;
END
GO

CREATE PROCEDURE sp_Tin_GetNoiBat
    @SoLuong INT = 4
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@SoLuong)
           t.MaTin, t.MaChuyenMuc, t.TieuDe, t.DuongDan, t.TomTat,
           t.AnhDaiDien, t.LuotXem, t.NgayDang, c.TenChuyenMuc
    FROM   tblTin t
           INNER JOIN tblChuyenMucTin c ON c.MaChuyenMuc = t.MaChuyenMuc
    WHERE  t.TrangThai = 2
    ORDER BY t.NoiBat DESC, t.NgayDang DESC;
END
GO

CREATE PROCEDURE sp_Tin_Insert
    @MaChuyenMuc INT,
    @TieuDe      NVARCHAR(250),
    @DuongDan    NVARCHAR(280),
    @TomTat      NVARCHAR(500),
    @NoiDung     NVARCHAR(MAX),
    @AnhDaiDien  NVARCHAR(250),
    @NoiBat      BIT,
    @TrangThai   TINYINT,
    @TacGia      INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    INSERT INTO tblTin (MaChuyenMuc, TieuDe, DuongDan, TomTat, NoiDung,
                        AnhDaiDien, NoiBat, TrangThai, TacGia, NgayDang)
    VALUES (@MaChuyenMuc, @TieuDe, @DuongDan, @TomTat, @NoiDung,
            @AnhDaiDien, @NoiBat, @TrangThai, @TacGia,
            CASE WHEN @TrangThai = 2 THEN GETDATE() ELSE NULL END);

    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

/* Khong dung @TacGia: tac gia cua bai khong doi khi sua noi dung. */
CREATE PROCEDURE sp_Tin_Update
    @MaTin       INT,
    @MaChuyenMuc INT,
    @TieuDe      NVARCHAR(250),
    @DuongDan    NVARCHAR(280),
    @TomTat      NVARCHAR(500),
    @NoiDung     NVARCHAR(MAX),
    @AnhDaiDien  NVARCHAR(250),
    @NoiBat      BIT,
    @TrangThai   TINYINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    UPDATE tblTin
    SET    MaChuyenMuc = @MaChuyenMuc, TieuDe = @TieuDe, DuongDan = @DuongDan,
           TomTat = @TomTat, NoiDung = @NoiDung, AnhDaiDien = @AnhDaiDien,
           NoiBat = @NoiBat, TrangThai = @TrangThai,
           /* Lan dau chuyen sang Da dang thi moi dat ngay dang */
           NgayDang = CASE WHEN @TrangThai = 2 AND NgayDang IS NULL
                           THEN GETDATE()
                           WHEN @TrangThai = 1 THEN NULL
                           ELSE NgayDang END
    WHERE  MaTin = @MaTin;

    SELECT @@ROWCOUNT;
END
GO

CREATE PROCEDURE sp_Tin_Delete
    @MaTin INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM tblTin WHERE MaTin = @MaTin;
    SELECT @@ROWCOUNT;
END
GO

CREATE PROCEDURE sp_Tin_TangLuotXem
    @MaTin INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE tblTin SET LuotXem = LuotXem + 1 WHERE MaTin = @MaTin;
    SELECT @@ROWCOUNT;
END
GO


/* ============================================================
   9. LIEN HE - PHAN HOI KHACH HANG
   ============================================================ */

CREATE PROCEDURE sp_LienHe_Gui
    @HoTen     NVARCHAR(100),
    @Email     NVARCHAR(100),
    @DienThoai NVARCHAR(20),
    @ChuDe     NVARCHAR(200),
    @NoiDung   NVARCHAR(2000),
    @DiaChiIP  NVARCHAR(45),
    @ThongBao  NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @ThongBao = N'';

    /* Chan gui hang loat tu cung mot dia chi: toi da 5 lien he trong mot gio.
       Kiem o day chu khong chi o giao dien - gui thang yeu cau POST thi khong
       qua giao dien. */
    DECLARE @Gan INT =
        (SELECT COUNT(1) FROM tblLienHe
          WHERE DiaChiIP = @DiaChiIP
            AND NgayGui >= DATEADD(HOUR, -1, GETDATE()));

    IF @Gan >= 5
    BEGIN
        SET @ThongBao = N'Bạn đã gửi quá nhiều liên hệ trong một giờ. Vui lòng thử lại sau.';
        SELECT 0; RETURN;
    END

    INSERT INTO tblLienHe (HoTen, Email, DienThoai, ChuDe, NoiDung, DiaChiIP)
    VALUES (@HoTen, @Email, @DienThoai, @ChuDe, @NoiDung, @DiaChiIP);

    SET @ThongBao = N'Đã gửi liên hệ. Chúng tôi sẽ phản hồi sớm.';
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END
GO

CREATE PROCEDURE sp_LienHe_GetPaged
    @TrangThai INT = NULL,
    @TuKhoa    NVARCHAR(200) = NULL,
    @Trang     INT = 1,
    @CoTrang   INT = 20,
    @TongSo    INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Trang < 1 SET @Trang = 1;
    IF @CoTrang < 1 SET @CoTrang = 20;

    DECLARE @Loc TABLE (MaLienHe INT PRIMARY KEY);

    INSERT INTO @Loc (MaLienHe)
    SELECT MaLienHe
    FROM   tblLienHe
    WHERE  (@TrangThai IS NULL OR TrangThai = @TrangThai)
      AND  (@TuKhoa    IS NULL OR @TuKhoa = N''
            OR HoTen LIKE N'%' + @TuKhoa + N'%'
            OR Email LIKE N'%' + @TuKhoa + N'%'
            OR ChuDe LIKE N'%' + @TuKhoa + N'%');

    SELECT @TongSo = COUNT(1) FROM @Loc;

    SELECT l.MaLienHe, l.HoTen, l.Email, l.DienThoai, l.ChuDe, l.NoiDung,
           l.TrangThai, l.PhanHoi, l.NgayGui, l.NgayTraLoi,
           ISNULL(u.FullName, u.Username) AS TenNguoiXuLy
    FROM   tblLienHe l
           INNER JOIN @Loc f  ON f.MaLienHe = l.MaLienHe
           LEFT  JOIN tblUser u ON u.UserID = l.NguoiXuLy
    ORDER BY l.NgayGui DESC, l.MaLienHe DESC
    OFFSET (@Trang - 1) * @CoTrang ROWS FETCH NEXT @CoTrang ROWS ONLY;
END
GO

CREATE PROCEDURE sp_LienHe_GetById
    @MaLienHe INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT l.MaLienHe, l.HoTen, l.Email, l.DienThoai, l.ChuDe, l.NoiDung,
           l.TrangThai, l.PhanHoi, l.NgayGui, l.NgayTraLoi,
           ISNULL(u.FullName, u.Username) AS TenNguoiXuLy
    FROM   tblLienHe l
           LEFT JOIN tblUser u ON u.UserID = l.NguoiXuLy
    WHERE  l.MaLienHe = @MaLienHe;
END
GO

CREATE PROCEDURE sp_LienHe_TraLoi
    @MaLienHe  INT,
    @PhanHoi   NVARCHAR(2000),
    @NguoiXuLy INT,
    @ThongBao  NVARCHAR(300) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @ThongBao = N'';

    IF @PhanHoi IS NULL OR LTRIM(RTRIM(@PhanHoi)) = N''
    BEGIN
        SET @ThongBao = N'Phải nhập nội dung phản hồi.';
        SELECT 0; RETURN;
    END

    UPDATE tblLienHe
    SET    PhanHoi = @PhanHoi, TrangThai = 2,
           NguoiXuLy = @NguoiXuLy, NgayTraLoi = GETDATE()
    WHERE  MaLienHe = @MaLienHe;

    SET @ThongBao = N'Đã lưu phản hồi.';
    SELECT @@ROWCOUNT;
END
GO

CREATE PROCEDURE sp_LienHe_DoiTrangThai
    @MaLienHe  INT,
    @TrangThai TINYINT,
    @NguoiXuLy INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE tblLienHe
    SET    TrangThai = @TrangThai, NguoiXuLy = @NguoiXuLy
    WHERE  MaLienHe = @MaLienHe;
    SELECT @@ROWCOUNT;
END
GO


/* ============================================================
   10. BAO CAO BAN HANG
   ============================================================ */

/* Doanh thu tinh tren don DA GIAO (trang thai 4). Don da huy va don chua
   giao khong duoc tinh la doanh thu. */
CREATE PROCEDURE sp_BaoCao_DoanhThuTheoThang
    @TuNgay  DATETIME = NULL,
    @DenNgay DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT YEAR(d.NgayDat)  AS Nam,
           MONTH(d.NgayDat) AS Thang,
           COUNT(1)         AS SoDon,
           SUM(d.TongTien)  AS DoanhThu,
           (SELECT ISNULL(SUM(c.SoLuong), 0)
              FROM tblChiTietDonHang c
                   INNER JOIN tblDonHang dd ON dd.MaDonHang = c.MaDonHang
             WHERE dd.TrangThai = 4
               AND YEAR(dd.NgayDat) = YEAR(d.NgayDat)
               AND MONTH(dd.NgayDat) = MONTH(d.NgayDat)) AS SoSanPhamBan
    FROM   tblDonHang d
    WHERE  d.TrangThai = 4
      AND  (@TuNgay  IS NULL OR d.NgayDat >= @TuNgay)
      AND  (@DenNgay IS NULL OR d.NgayDat < DATEADD(DAY, 1, @DenNgay))
    GROUP BY YEAR(d.NgayDat), MONTH(d.NgayDat)
    ORDER BY Nam DESC, Thang DESC;
END
GO

CREATE PROCEDURE sp_BaoCao_TopSanPham
    @TuNgay  DATETIME = NULL,
    @DenNgay DATETIME = NULL,
    @SoLuong INT = 10
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (@SoLuong)
           c.MaSanPham, c.TenSanPham, c.MaSKU,
           SUM(c.SoLuong)              AS SoLuongBan,
           SUM(c.DonGia * c.SoLuong)   AS DoanhThu,
           COUNT(DISTINCT c.MaDonHang) AS SoDon,
           l.TenLoai
    FROM   tblChiTietDonHang c
           INNER JOIN tblDonHang d      ON d.MaDonHang = c.MaDonHang
           LEFT  JOIN tblSanPham s      ON s.MaSanPham = c.MaSanPham
           LEFT  JOIN tblLoaiSanPham l  ON l.MaLoai = s.MaLoai
    WHERE  d.TrangThai = 4
      AND  (@TuNgay  IS NULL OR d.NgayDat >= @TuNgay)
      AND  (@DenNgay IS NULL OR d.NgayDat < DATEADD(DAY, 1, @DenNgay))
    GROUP BY c.MaSanPham, c.TenSanPham, c.MaSKU, l.TenLoai
    ORDER BY SoLuongBan DESC;
END
GO

CREATE PROCEDURE sp_BaoCao_TongQuan
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        (SELECT COUNT(1) FROM tblSanPham WHERE TrangThai = 2)      AS SanPhamDangBan,
        (SELECT COUNT(1) FROM tblSanPham
          WHERE TrangThai = 2 AND LaDichVu = 0 AND TonKho = 0)     AS SanPhamHetHang,
        (SELECT COUNT(1) FROM tblDonHang WHERE TrangThai = 1)      AS DonChoXacNhan,
        (SELECT COUNT(1) FROM tblDonHang WHERE TrangThai = 4)      AS DonDaGiao,
        (SELECT COUNT(1) FROM tblDonHang WHERE TrangThai = 5)      AS DonDaHuy,
        (SELECT ISNULL(SUM(TongTien), 0) FROM tblDonHang
          WHERE TrangThai = 4)                                     AS TongDoanhThu,
        (SELECT COUNT(1) FROM tblLienHe WHERE TrangThai = 1)       AS LienHeChuaXuLy,
        (SELECT COUNT(1) FROM tblTin WHERE TrangThai = 2)          AS TinDaDang;
END
GO


/* ------------------------------------------------------------
   sp_User_DoiMatKhau - ghi hash + salt moi cho mot tai khoan.
   Trang DoiMatKhau.aspx goi qua UserBLL.DoiMatKhau, noi da kiem mat khau
   hien tai va do manh mat khau moi truoc khi sinh salt moi roi bam lai.
   Tra ve so dong da cap nhat (0 = khong co tai khoan).
   ------------------------------------------------------------ */
CREATE PROCEDURE sp_User_DoiMatKhau
    @UserID       INT,
    @PasswordHash NVARCHAR(64),
    @PasswordSalt NVARCHAR(32)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE tblUser
    SET    PasswordHash = @PasswordHash, PasswordSalt = @PasswordSalt
    WHERE  UserID = @UserID;
    SELECT @@ROWCOUNT;
END
GO

PRINT N'02_StoredProcedures.sql - HOAN TAT';
GO

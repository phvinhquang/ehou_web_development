/* Chong bam kep cho cac nut GHI du lieu (danh dau bang thuoc tinh data-mot-lan).
   - Chi ap cho input[type=submit] va button (khong ap cho LinkButton).
   - Khong disable neu click bi chan (confirm bi Huy, validation client chan).
   - Disable bang setTimeout(0) de trinh duyet kip thu du lieu form (ten nut van duoc gui).
   - Mo lai nut neu trang khong roi di (sau 8 giay) hoac khi UpdatePanel endRequest. */
(function () {
    "use strict";

    var CHO_MO_LAI = 8000;
    var dangXuLy = [];

    function layChu(o) {
        return o.tagName === "BUTTON" ? o.innerHTML : o.value;
    }
    function datChu(o, chu) {
        if (o.tagName === "BUTTON") o.innerHTML = chu; else o.value = chu;
    }
    function moLai(o) {
        if (!o.__motLan) return;
        var t = o.__motLan;
        o.__motLan = null;
        window.clearTimeout(t.timer);
        o.disabled = false;
        datChu(o, t.chu);
        for (var i = dangXuLy.length - 1; i >= 0; i--) {
            if (dangXuLy[i] === o) dangXuLy.splice(i, 1);
        }
    }

    function ganChanBamKep() {
        var ds = document.querySelectorAll("[data-mot-lan]");
        for (var i = 0; i < ds.length; i++) {
            var nut = ds[i];
            var loai = (nut.getAttribute("type") || "").toLowerCase();
            if (nut.tagName === "INPUT" ? loai !== "submit" : nut.tagName !== "BUTTON") continue;

            nut.addEventListener("click", function (e) {
                var o = this;
                if (e.defaultPrevented || o.disabled || o.__motLan) return; // confirm bi Huy, v.v.

                window.setTimeout(function () {
                    // Validation client (Page_IsValid) co the chay sau click, nen kiem o day.
                    if (typeof window.Page_IsValid !== "undefined" && window.Page_IsValid === false) return;
                    if (e.defaultPrevented) return;

                    var t = { chu: layChu(o), timer: 0 };
                    o.__motLan = t;
                    dangXuLy.push(o);
                    o.disabled = true;
                    datChu(o, "Đang xử lý...");
                    t.timer = window.setTimeout(function () { moLai(o); }, CHO_MO_LAI);
                }, 0);
            });
        }

        // UpdatePanel: trang khong roi di, mo lai nut khi ket thuc request.
        if (window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager) {
            var prm = Sys.WebForms.PageRequestManager.getInstance();
            if (prm && prm.add_endRequest) {
                prm.add_endRequest(function () {
                    var ds2 = dangXuLy.slice();
                    for (var k = 0; k < ds2.length; k++) moLai(ds2[k]);
                });
            }
        }
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", ganChanBamKep);
    } else {
        ganChanBamKep();
    }

    // Quay lai bang nut Back (bfcache): trang duoc khoi phuc nguyen trang thai, mo lai cac nut dang khoa.
    window.addEventListener("pageshow", function (e) {
        if (!e.persisted) return;
        var ds = dangXuLy.slice();
        for (var k = 0; k < ds.length; k++) moLai(ds[k]);
    });
})();

/* Nut hien/an mat khau (Login/Register/DoiMatKhau). Web Forms dung
   <input type="password">, doi thuoc tinh type la du - khong dung tao o
   thu hai vi se lam hong postback va lo mat khau trong ViewState. CSS
   (site.css) lo het viec an/hien icon Eye/EyeOff qua [aria-pressed]. */
(function () {
    "use strict";
    function ganHienAnMatKhau() {
        var ds = document.querySelectorAll('[data-hien-matkhau]');
        for (var i = 0; i < ds.length; i++) {
            (function (nut) {
                nut.addEventListener('click', function () {
                    var o = document.getElementById(nut.getAttribute('data-hien-matkhau'));
                    if (!o) return;
                    var dangAn = o.type === 'password';
                    o.type = dangAn ? 'text' : 'password';
                    nut.setAttribute('aria-pressed', dangAn ? 'true' : 'false');
                    nut.setAttribute('aria-label', dangAn ? 'Ẩn mật khẩu' : 'Hiện mật khẩu');
                    o.focus();
                });
            })(ds[i]);
        }
    }
    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", ganHienAnMatKhau);
    } else {
        ganHienAnMatKhau();
    }
})();

/* Gan class "active-nhom" cho muc dang mo trong sidebar quan tri, so sanh
   theo URL hien tai - khong can them ham code-behind rieng. */
(function () {
    "use strict";
    function ganActiveSidebar() {
        var ds = document.querySelectorAll('.admin-nav-item');
        if (!ds.length) return;
        var hienTai = location.pathname.split('/').pop().toLowerCase();
        for (var i = 0; i < ds.length; i++) {
            var href = (ds[i].getAttribute('href') || '').split('/').pop().toLowerCase();
            if (href && href === hienTai) ds[i].className += ' active-nhom';
        }
    }
    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", ganActiveSidebar);
    } else {
        ganActiveSidebar();
    }
})();

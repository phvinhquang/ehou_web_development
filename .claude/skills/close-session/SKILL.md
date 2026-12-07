---
name: close-session
description: Đóng phiên làm việc - ghi nhật ký ngắn gọn các việc đã làm trong session vào docs/NHAT_KY_PHIEN.md để phiên sau đọc và làm tiếp, rồi commit và push lên GitHub. Dùng khi người dùng nói "Đóng phiên", "Kết thúc phiên", "Kết thúc session", "Đóng session", "Hết phiên", "Tạm dừng ở đây", "close session", "/close-session".
---

# Đóng phiên (close-session)

Mục tiêu: phiên sau (có thể ở **máy khác** — xem `CLAUDE.md`, mục "ĐẦU MỖI SESSION") chỉ cần đọc
`docs/NHAT_KY_PHIEN.md` là biết lần trước đã làm gì, đang dở gì, việc tiếp theo là gì.

Người dùng gọi skill này = đã đồng ý commit và push. Không hỏi lại, trừ khi gặp một trong các tình huống
dừng ở bước 3.

## Bước 1 — Ghi nhật ký phiên

Thêm **một mục mới lên ĐẦU** danh sách trong `docs/NHAT_KY_PHIEN.md` (mới nhất ở trên; tạo file nếu chưa có).
Ngắn gọn, gạch đầu dòng, tiếng Việt; chỉ ghi điều **phiên sau cần biết** — không kể lể quá trình.

```markdown
## YYYY-MM-DD — Máy A | Máy B — <tóm tắt một dòng>

**Đã làm**
- <việc> (`file` chính bị ảnh hưởng)

**Phát hiện / quyết định của người dùng**
- <lỗi tìm ra, điều người dùng đã chốt, điều đã kiểm chứng>

**Còn dở / việc tiếp theo**
- [ ] <việc chưa xong, đủ cụ thể để làm tiếp ngay>
```

- Ngày tuyệt đối (không ghi "hôm nay", "hôm qua"). Ghi rõ máy A hay B (đã hỏi ở đầu phiên).
- Phiên chỉ hỏi đáp, không đổi file → vẫn ghi một mục ngắn (chủ đề đã học/hỏi), để biết tiến độ học.
- Mục "Còn dở" của phiên trước đã xong → đánh `[x]` ở mục cũ, không chép lại.
- Giữ file gọn: quá ~15 mục thì gộp các mục cũ nhất thành một đoạn "Tóm tắt các phiên trước".
- Kiến thức **lâu dài** (kiến trúc, quy tắc, môi trường) không để ở đây mà cập nhật vào `CLAUDE.md` / `docs/`
  theo quy tắc "Khi kiến thức trong docs sai lệch với code" của `CLAUDE.md`.

## Bước 2 — Kiểm tra trước khi commit

```powershell
git status --short
git diff --stat
```

1. **`Web.config` – `Data Source`**: bản trong repo luôn là `Data Source=.` (yêu cầu nộp bài), còn bản trên
   đĩa có thể là `.\SQLEXPRESS` (Máy B). **Không sửa file trên đĩa** (người dùng đang chạy bằng nó); chỉ đưa
   vào index phiên bản đã đổi về `.`:
   ```bash
   sed -b 's/connectionString="Data Source=[^;]*;/connectionString="Data Source=.;/' Web.config > "$TMPDIR/Web.config.repo"
   git update-index --add --cacheinfo 100644,$(git hash-object -w "$TMPDIR/Web.config.repo"),Web.config
   git diff Web.config      # kiểm tra: chỉ được khác đúng 1 dòng Data Source
   ```
   (`$TMPDIR`: dùng thư mục tạm / scratchpad của phiên.)
   - **Bắt buộc `-b`**: thiếu nó, `sed` của Git Bash đổi CRLF → LF, cả file bị coi là thay đổi.
   - Pattern `[^;]*` cố ý không dùng `\\` — shell của agent có thể nuốt mất một dấu `\`, khiến `sed` không thay gì
     mà không báo lỗi. Luôn chạy `git diff Web.config` để chắc chắn.
   - Nếu thay đổi duy nhất của `Web.config` là dòng `Data Source` thì `git diff --cached Web.config` sẽ rỗng.
   Sau đó **không** chạy `git add Web.config` / `git add -A` nữa (sẽ ghi đè lại `.\SQLEXPRESS`).
2. **Không commit**: `bin/`, `obj/`, `.vs/`, `*.user`, `App_Data/Logs/`, file `.log` (đã có trong `.gitignore`),
   file chứa mật khẩu/khoá thật, file tạm.
3. **Dừng và hỏi người dùng** nếu: có file lạ không rõ nguồn gốc; có xung đột (conflict) chưa giải quyết;
   file XML (`.csproj`, `Web.config`) bị lặp BOM `EF BB BF EF BB BF` (sẽ làm VS không mở được project).

## Bước 3 — Commit

Stage các file còn lại theo tên/thư mục (trừ `Web.config` đã xử lý ở bước 2), ví dụ:

```bash
git add -A -- . ':!Web.config'
git status --short        # xem lại lần cuối
```

Thông điệp commit tiếng Việt không dấu hoặc có dấu đều được, dòng đầu ≤ 72 ký tự, tóm tắt việc chính
của phiên; thân liệt kê ngắn các thay đổi. Kết thúc bằng dòng attribution mà hệ thống yêu cầu (nếu có).

```bash
git commit -F - <<'EOF'
<Tom tat phien: viec chinh>

- <thay doi 1>
- <thay doi 2>
EOF
```

## Bước 4 — Push

```bash
git push origin main
```

Repo cá nhân, một nhánh `main`, dùng để đồng bộ giữa 2 máy → push thẳng `main` (người dùng đã yêu cầu).
Bị từ chối vì remote có commit mới (thường do đã làm ở máy kia): `git pull --rebase origin main` rồi push lại;
có xung đột thì dừng và báo người dùng, **không** `--force`.

## Bước 5 — Báo lại người dùng

Ngắn gọn: mục nhật ký vừa ghi (tóm tắt), mã commit, đã push hay chưa, và việc còn dở cho phiên sau.
Nhắc nếu `Web.config` trên đĩa vẫn đang là `.\SQLEXPRESS` (bình thường với Máy B, chỉ cần đổi lại khi nộp bài).

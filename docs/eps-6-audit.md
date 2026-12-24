# EPS-6 – Báo cáo kiểm tra P1 tuần 1

**Ngày kiểm tra:** 2026-12-24  
**Repository được kiểm tra:** https://github.com/LamTuan0101/epay-payroll-system  
**Nhánh làm việc:** `feature/p1-protocol` (tạo từ `develop`)

## 1. Kết quả kiểm tra repository

Remote GitHub hiện trả về repository public, default branch `main`. Commit đầu nhánh main tại thời điểm kiểm tra:

- `main`: `6d4d0656823a22621212cc6687de5891c067635a`
- Đã tạo `develop` từ commit trên.
- Đã tạo `feature/p1-protocol` từ `develop`.

Cấu trúc file trên main khi kiểm tra:

- `.gitignore`
- `CODEX.md`
- `README.md`
- `docs/git-workflow.md`
- `scripts/bitbucket-diagnose.ps1`
- `scripts/bitbucket-setup.ps1`
- `scripts/check-epay.ps1`

Không tìm thấy `EPay.sln`, các project `.csproj`, thư mục `src/`, `tests/`, `bitbucket-pipelines.yml` hoặc đặc tả giao thức trên remote tại thời điểm kiểm tra.

## 2. Build, test và SHA

| Hạng mục | Kết quả | Lý do |
|---|---|---|
| Kiểm tra danh sách 7 project | BLOCKED | `EPay.sln` không có trên remote |
| Release Build | NOT RUN | Không có solution để build |
| Unit/Integration Tests | NOT RUN | Không có test project trên remote |
| So sánh SHA source local và remote | BLOCKED | Không có bản source local trong phiên thao tác này; remote không chứa source |
| README chạy từ clone | PARTIAL | README có lệnh kiểm tra, nhưng yêu cầu chỉ tới thư mục giữ `EPay.sln` bên ngoài repo |

Không sử dụng kết quả build/test được ghi nhận ở máy local trong những lần làm việc trước để thay thế cho một lần chạy có thể tái lập từ commit remote hiện tại.

## 3. Git và secrets

- `.gitignore` hiện đã loại trừ `bin/`, `obj/`, `.vs/`, file user-specific, `.env*`, chứng chỉ/khóa, log và `TestResults/`.
- Đã giữ nguyên `origin` GitHub; chưa thêm remote Bitbucket và chưa đẩy mã nguồn ứng dụng lên GitHub.
- Branch API cho biết `main`, `develop` và `feature/p1-protocol` đều đang `protected: false` ở thời điểm kiểm tra. Chưa thể áp dụng branch protection bằng kết nối GitHub hiện có.
- Không có phiên xác thực Bitbucket tương tác trong phiên này. Không chạy script yêu cầu nhập token và không thu thập token qua chat.

## 4. Bitbucket 404

Repository đã có script chẩn đoán read-only: `scripts/bitbucket-diagnose.ps1`. Script yêu cầu người dùng nhập email và API token trực tiếp tại terminal, liệt kê workspace/project/repository và cảnh báo rằng 404 không chứng minh repository không tồn tại.

Trạng thái Bitbucket chưa được xác minh mới trong phiên này. Do đó không kết luận repository đã bị xóa, không lặp thao tác POST tạo project/repository và không tuyên bố đã thiết lập Bitbucket branch protection.

## 5. Thay đổi đưa vào Pull Request

- Bổ sung bản Draft đặc tả `docs/protocol-spec-epay-1.0.md`.
- Bổ sung `bitbucket-pipelines.yml` cho .NET 9 Release build/test. Pipeline cố ý fail rõ ràng nếu `EPay.sln` chưa được đưa lên repo, tránh báo xanh giả.
- Chuẩn hóa phân công nhánh từ TV1–TV5 sang P1–P5 trong `docs/git-workflow.md`.
- Ghi nhận bốn nhóm nghiệp vụ đang mô tả ở task EPS-8: Office, Sales, Warehouse, Shipper; mã enum đề xuất cần P4/P3 xác nhận.

## 6. Việc còn chặn để hoàn thành EPS-6

1. Đưa đúng source `EPay.sln`, 7 project và tests lên một remote đã được nhóm thống nhất; không đưa dữ liệu nhân viên/lương hoặc secrets.
2. Chạy `scripts/check-epay.ps1 -Source <source-folder>` trên máy Windows có .NET SDK 9, lưu log kết quả thật và đối chiếu SHA.
3. Người có quyền Bitbucket chạy script chẩn đoán tại terminal, xác minh quyền, workspace, project và repo trước khi tạo hoặc cấu hình.
4. Quản trị viên bật branch protection cho `main`/`develop`: PR bắt buộc, ít nhất một approval, CI xanh, không force-push và không xóa branch.
5. P2/P3/P4/P5 review và approve đặc tả; P5 đính kèm Packet Sender test evidence.

**Kết luận:** P1 đã chuẩn bị cấu trúc tài liệu và pipeline trên nhánh feature. EPS-6 chưa đủ điều kiện Done vì thiếu source trên remote, chưa có kết quả build/test từ commit remote, chưa xác minh Bitbucket trong phiên hiện tại và chưa có đủ năm approvals.

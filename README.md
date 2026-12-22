# EPay Payroll System

Bộ công cụ cho Windows và PowerShell 7. Bản khởi tạo GitHub chỉ có README. Mã nguồn .NET 9 cần lấy từ máy đang giữ EPay.sln.

## Kiểm tra lỗi 404

Tại thư mục gốc của bản clone, chạy trong Terminal VS Code.

```powershell
pwsh -NoProfile -File .\scripts\bitbucket-diagnose.ps1
```

Nhập email Atlassian và API token tại lời nhắc trong Terminal. Không dán token vào chat. Script mặc định chỉ đọc workspace epay-team-2026, quyền tài khoản, project, danh sách kho và epay-payroll-system. Cần các scope read:workspace:bitbucket, read:project:bitbucket và read:repository:bitbucket.

Nếu thấy 404 và danh sách rỗng, kiểm tra quyền với quản trị viên. Không suy ra rằng kho đã bị xóa. Khi báo trùng tên nhưng GET lỗi, giữ mã HTTP và thời gian để gửi Atlassian Support. Không lặp lại thao tác tạo.

## Tạo kho riêng tư khi đã xác minh kho chưa tồn tại

Cần quyền tạo kho thực tế và scope admin:repository:bitbucket. Dùng lệnh dưới nếu đã có project EPay Payroll Management.

```powershell
pwsh -NoProfile -File .\scripts\bitbucket-setup.ps1
```

Chỉ thêm cờ `-CreateProject` nếu cần tạo cả project EPAY và có quyền tương ứng. Script không push code hay thay đổi GitHub.

## Kiểm tra ứng dụng

Với .NET SDK 9 trên Windows, thay đường dẫn bằng thư mục mã nguồn thật. Bộ test có thể sinh báo cáo tại thư mục nguồn.

```powershell
pwsh -NoProfile -File .\scripts\check-epay.ps1 -Source "D:\DuAn\epay-payroll-system"
```

Trong Codex VS Code, nhập “Đọc CODEX.md và thực hiện các bước trong đó”. Xem [phân công nhóm](docs/git-workflow.md).

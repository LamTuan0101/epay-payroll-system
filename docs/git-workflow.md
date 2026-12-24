# Quy trình Git và phân công EPay

## 1. Nhánh theo thành viên

| Thành viên | Nhánh từ develop | Phạm vi |
|---|---|---|
| P1 | `feature/p1-protocol` | Kiến trúc, EPAY/1.0, framing contract và CI |
| P2 | `feature/p2-network-server` | TCP Server, định tuyến lệnh, UDP và concurrency |
| P3 | `feature/p3-security-data` | TLS, xác thực, RBAC, dữ liệu và AuditLog |
| P4 | `feature/p4-payroll-client` | Payroll Engine, Desktop Client và unit tests |
| P5 | `feature/p5-testing-docs` | Packet Sender, integration tests, bằng chứng và báo cáo |

## 2. Quy tắc commit và Pull Request

- Dùng mã Jira thực tế ở đầu commit/PR, ví dụ: `EPS-6: docs(protocol): draft EPAY 1.0 specification`.
- Mỗi thành viên làm trên nhánh riêng, mở PR vào `develop`; không push trực tiếp vào `develop` hoặc `main`.
- PR phải nêu Input, Expected Output, Actual Output, Bug (nếu có) và bằng chứng đã che dữ liệu riêng tư.
- Yêu cầu tối thiểu một người review; thay đổi hợp đồng EPAY/1.0 phải được P1, P2, P4 và P5 xem xét. P3 review phần bảo mật.
- Sau khi tích hợp và kiểm thử, mở PR từ `develop` vào `main`.

## 3. Branch protection mục tiêu

Khi quản trị viên có quyền trên remote đã chọn, cấu hình cho cả `main` và `develop`:

1. Bắt buộc Pull Request; cấm push trực tiếp.
2. Ít nhất một approval trước khi merge.
3. Bắt buộc pipeline/build thành công.
4. Yêu cầu giải quyết review conversations.
5. Chặn force-push và xóa nhánh.

> Đây là chính sách cần cấu hình trên Bitbucket/GitHub của nhóm; tài liệu này không tự bật branch protection. Hãy kiểm tra trạng thái thực tế trên remote sau khi quản trị viên áp dụng.

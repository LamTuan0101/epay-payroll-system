# Đặc tả giao thức EPAY/1.0

> **Trạng thái:** Draft for team review – chưa phải bản được phê duyệt cuối cùng.  
> **Phụ trách:** P1 – Kiến trúc và giao thức.  
> **Phạm vi:** Hợp đồng trao đổi dữ liệu giữa EPay Desktop Client, EPay Server và dịch vụ thông báo.

## 1. Mục tiêu và nguyên tắc

EPAY/1.0 là giao thức tầng ứng dụng do nhóm EPay định nghĩa. Giao thức quy định cách hai đầu đóng gói, truyền, phân tích và phản hồi thông điệp. Giao thức không thay thế TCP, TLS hoặc UDP.

Các nguyên tắc bắt buộc:

- Nội dung body là JSON được mã hóa UTF-8, không có BOM.
- Độ dài nội dung được tính theo **số byte UTF-8**, không phải số ký tự.
- Một thông điệp TCP phải được phân tách độc lập với ranh giới packet của TCP.
- Client và Server phải xử lý được trường hợp header/body đến thành nhiều lần đọc.
- Không ghi mật khẩu, token, khóa HMAC, dữ liệu nhân viên hoặc dữ liệu lương nhạy cảm vào log.
- Tên trường JSON dùng camelCase; tên lệnh và mã trạng thái thống nhất giữa Client và Server.

## 2. Phạm vi truyền tải

| Kênh | Cổng theo kế hoạch dự án | Mục đích | Giao thức |
|---|---:|---|---|
| TCP | 5050 | Request/response giữa Client và Server | EPAY/1.0 |
| TLS trên TCP | 5051 | Request/response được bảo vệ bằng TLS | EPAY/1.0 bên trong kênh TLS |
| UDP | 5052 | Thông báo một chiều | EPAYUDP/1.0 |

Cổng và cách triển khai thực tế phải được đối chiếu với cấu hình Server trước khi phát hành. EPAYUDP/1.0 là kênh thông báo riêng, không được hiểu là TCP framing chạy trên UDP.

## 3. Cấu trúc frame TCP – đề xuất để nhóm xác nhận

Mỗi frame gồm header ASCII, một dòng trống phân cách và body JSON UTF-8:

```text
EPAY/1.0\r\n
Content-Length: <decimal-byte-count>\r\n
CRC32: <8-hex-digits>\r\n
\r\n
<JSON body bytes>
```

Quy tắc:

1. Các dòng header kết thúc bằng CRLF (\r\n).
2. Dòng đầu phải đúng phiên bản `EPAY/1.0`.
3. `Content-Length` là số nguyên không âm, tính trên byte của body UTF-8.
4. `CRC32` là CRC-32 theo IEEE 802.3, biểu diễn 8 ký tự hexadecimal viết hoa; giá trị được tính trên **body bytes**.
5. Sau header separator, bên nhận đọc chính xác số byte đã khai báo. Không dựa vào một lần `Read` của TCP để xác định ranh giới thông điệp.
6. Thiếu header bắt buộc, độ dài không hợp lệ, phiên bản không hỗ trợ hoặc CRC không khớp phải được xử lý như frame lỗi; không được chuyển body chưa xác thực tính toàn vẹn cho bộ định tuyến lệnh.
7. Giới hạn kích thước header/body phải được cấu hình hữu hạn ở hai đầu. Giá trị giới hạn cụ thể cần P1/P2/P4 thống nhất cùng implementation trước khi đóng spec.

> **Điểm cần đối chiếu:** Repository hiện chưa có `EPay.sln` và `EPayFraming.cs`, vì vậy định dạng frame ở mục này là đề xuất để review, chưa thể khẳng định trùng khớp byte-for-byte với implementation đang lưu trên máy thành viên.

## 4. Cấu trúc body request/response

### 4.1 Request

```json
{
  "requestId": "4c9b9b67-5e8d-4a20-a0f8-29d5f0dca8d1",
  "command": "PING",
  "payload": {}
}
```

- `requestId`: mã tương quan duy nhất cho request; khuyến nghị UUID.
- `command`: tên lệnh do nhóm thống nhất; phân biệt chữ hoa/chữ thường.
- `payload`: object chứa dữ liệu đầu vào của lệnh. Không gửi trường không thuộc hợp đồng lệnh.

### 4.2 Response thành công

```json
{
  "requestId": "4c9b9b67-5e8d-4a20-a0f8-29d5f0dca8d1",
  "status": {
    "code": "OK",
    "message": "Success"
  },
  "payload": {}
}
```

### 4.3 Response lỗi

```json
{
  "requestId": "4c9b9b67-5e8d-4a20-a0f8-29d5f0dca8d1",
  "status": {
    "code": "BAD_REQUEST",
    "message": "Invalid request"
  },
  "payload": null
}
```

Server phải giữ nguyên `requestId` khi phản hồi một request hợp lệ về mặt framing. Lỗi framing trước khi đọc được body có thể không có `requestId`; khi đó Server ghi log kỹ thuật an toàn và đóng kết nối hoặc xử lý theo chính sách lỗi đã được nhóm thống nhất.

## 5. Mã trạng thái – danh mục đề xuất

| Code | Ý nghĩa |
|---|---|
| `OK` | Xử lý thành công |
| `BAD_REQUEST` | Cấu trúc request không hợp lệ |
| `UNAUTHENTICATED` | Chưa đăng nhập hoặc thông tin xác thực không hợp lệ |
| `FORBIDDEN` | Đã xác thực nhưng không đủ quyền |
| `NOT_FOUND` | Không tìm thấy tài nguyên |
| `CONFLICT` | Xung đột trạng thái hoặc dữ liệu |
| `VALIDATION_ERROR` | Dữ liệu không đạt validation nghiệp vụ |
| `UNSUPPORTED_VERSION` | Phiên bản giao thức không được hỗ trợ |
| `INTERNAL_ERROR` | Lỗi nội bộ không dự kiến |

Đây là danh mục chuẩn hóa ban đầu. P1/P2/P4 cần ánh xạ các mã này với `StatusCodes` thực tế; không tự tạo thêm mã trùng nghĩa.

## 6. Quy tắc xử lý TCP

- TCP là luồng byte; bên nhận phải có vòng lặp đọc đủ header, parse `Content-Length`, rồi đọc đủ body.
- Cho phép một frame bị chia thành nhiều lần đọc hoặc nhiều frame đến gần nhau trong cùng luồng.
- Mỗi response phải tương ứng với `requestId` của request.
- Khi đóng kết nối giữa chừng, frame chưa hoàn tất không được xử lý như request đầy đủ.
- Chính sách số request đồng thời trên một kết nối và timeout phải thống nhất với `CommandRouter`/server implementation; không tự suy diễn từ thứ tự packet.

## 7. UDP notification

Mỗi datagram UDP mang đúng một thông báo hoàn chỉnh theo định dạng EPAYUDP/1.0 mà nhóm chốt trong `UdpProtocol`. Body là JSON UTF-8 và tối thiểu nên có:

```json
{
  "notificationId": "d6dffbd0-0207-4ce9-9381-7d0c793cf7b0",
  "eventType": "PAYROLL_UPDATED",
  "occurredAtUtc": "2026-12-24T00:00:00Z",
  "payload": {}
}
```

UDP không đảm bảo giao hàng, thứ tự hoặc chống lặp. Client không được coi việc gửi UDP là bằng chứng người nhận đã xử lý thông báo. Thông báo nên mang dữ liệu tối thiểu và định danh để Client tải dữ liệu chi tiết qua TCP/TLS khi cần.

## 8. Bảo mật và tính toàn vẹn

- CRC32 chỉ hỗ trợ phát hiện lỗi dữ liệu ngoài ý muốn; **không** cung cấp xác thực hoặc chống giả mạo.
- Kênh TLS (cổng theo kế hoạch 5051) dùng cùng hợp đồng EPAY/1.0 ở bên trong kết nối đã mã hóa.
- HMAC, Timestamp và Nonce thuộc phần bảo mật cần được đối chiếu với task bảo mật của P3/P1; thuật toán, canonicalization, thứ tự trường và quy tắc chống replay phải được chốt riêng trước khi bật bắt buộc.
- Không đưa khóa thật, chứng chỉ riêng hoặc token vào đặc tả, ví dụ, repository hay log.

## 9. Nhóm nghiệp vụ lương cần thống nhất

Task tuần 1 yêu cầu chốt bốn nhóm. Đối chiếu với task tính lương EPS-8, các nhóm nghiệp vụ đang được mô tả là:

| Nhãn nghiệp vụ | Mã đề xuất |
|---|---|
| Office | `OFFICE` |
| Sales | `SALES` |
| Warehouse | `WAREHOUSE` |
| Shipper | `SHIPPER` |

Các mã trên là đề xuất chuẩn hóa để P3/P4 xác nhận; chưa tự ý coi chúng là enum đã tồn tại trong mã nguồn hoặc payload production.

## 10. Danh mục lệnh

Các lệnh cụ thể phải được đối chiếu với `CommandRouter` và DTO thực tế. Tối thiểu cần có ví dụ hợp đồng cho PING, đăng nhập, tra cứu/thao tác nhân viên và nghiệp vụ lương. Task EPS-15 tiếp tục chuẩn hóa danh sách lệnh và mã phản hồi; P1 không tự ý đóng băng tên lệnh trước khi P2/P4 xác nhận.

## 11. Checklist review trước khi phê duyệt

- [ ] P1 xác nhận frame format, encoding, Content-Length và CRC32.
- [ ] P2 xác nhận framing/reader-writer khớp với TCP Server và xử lý partial read.
- [ ] P3 xác nhận phần TLS, xác thực và ranh giới trách nhiệm bảo mật.
- [ ] P4 xác nhận DTO và payload phù hợp Desktop Client/Payroll.
- [ ] P5 tạo mẫu Packet Sender và test dương/âm cho frame, CRC, độ dài và phiên bản.
- [ ] Đối chiếu toàn bộ nội dung với source code thật sau khi `EPay.sln` được đưa lên repository.

**Chỉ chuyển tài liệu sang Approved khi các thành viên đã review trên Pull Request và đặc tả khớp implementation.**

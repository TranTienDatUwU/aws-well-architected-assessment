# Ghi chú 6 trụ cột AWS Well-Architected Framework

Nhóm: Security & Compliance. Hệ thống đánh giá: ALB + ASG (EC2) + RDS MySQL, ứng dụng Flask ghi chú.

## Tổng quan

| # | Trụ cột | Câu hỏi cốt lõi | Dịch vụ liên quan trong đồ án |
|---|---------|-----------------|-------------------------------|
| 1 | Operational Excellence | Vận hành, giám sát, cải tiến liên tục thế nào? | CloudWatch, SNS, CloudFormation, tag |
| 2 | Security | Bảo vệ dữ liệu, hệ thống, quyền truy cập thế nào? | Security Group, IAM LabRole, RDS encryption, Secrets Manager, S3 |
| 3 | Reliability | Hệ thống phục hồi và chịu lỗi ra sao? | Multi-AZ, ASG, ALB health check, RDS backup |
| 4 | Performance Efficiency | Dùng tài nguyên đúng loại, đúng cỡ chưa? | ASG scaling policy, chọn instance type, gp3 |
| 5 | Cost Optimization | Có lãng phí không? | Right-sizing, tắt NAT/RDS khi không dùng, tag chi phí |
| 6 | Sustainability | Giảm tác động môi trường của workload | Tận dụng tối đa tài nguyên, scale in khi rảnh |

## Trụ cột Security (trọng tâm của nhóm)

### 7 nguyên tắc thiết kế
1. Xây nền tảng định danh vững (least privilege, không dùng quyền thừa).
2. Bật khả năng truy vết (log, giám sát, cảnh báo).
3. Bảo mật ở mọi lớp (mạng, instance, ứng dụng, dữ liệu).
4. Tự động hóa các thực hành bảo mật tốt nhất (IaC).
5. Bảo vệ dữ liệu khi lưu trữ và khi truyền.
6. Giữ con người tránh xa dữ liệu (hạn chế truy cập thủ công).
7. Chuẩn bị cho sự cố bảo mật.

### Các nhóm câu hỏi Security trong Well-Architected Tool
| Nhóm | Nội dung chính | Liên hệ đồ án |
|------|----------------|---------------|
| Security foundations | Quản lý tài khoản, quy tắc vận hành an toàn | Dùng LabRole, gắn tag Project/Owner |
| Identity and access management | Quyền tối thiểu, quản lý thông tin xác thực | Mật khẩu DB không để trong userdata, dùng Secrets Manager / SSM Parameter Store |
| Detection | Ghi log, phát hiện bất thường | ALB access logs vào S3, CloudWatch alarms |
| Infrastructure protection | Bảo vệ mạng và tài nguyên tính toán | Subnet private cho EC2 và RDS, SG chuỗi ALB, app, DB |
| Data protection | Mã hóa, phân loại dữ liệu | RDS encrypted at rest, S3 SSE-S3, Block public access |
| Incident response | Chuẩn bị xử lý sự cố | Backup RDS, quy trình khôi phục, cảnh báo qua SNS |
| Application security | Bảo mật vòng đời phần mềm | Truy vấn tham số hóa, giới hạn đầu vào, không hardcode bí mật |

### Compliance (khía cạnh tuân thủ)
- Có bằng chứng log và cấu hình để chứng minh kiểm soát.
- Mã hóa dữ liệu lưu trữ và truyền tải.
- Tag đầy đủ để truy vết chủ sở hữu, môi trường.
- Dùng IaC để cấu hình lặp lại được và kiểm toán được.

## Công cụ đánh giá

- **Well-Architected Tool:** tạo workload, trả lời câu hỏi theo từng trụ cột, nhận danh sách rủi ro High/Medium, lưu milestone Before/After.
- **Trusted Advisor:** kiểm tra tự động về bảo mật, chi phí, hiệu năng, khả năng chịu lỗi (Learner Lab chỉ có các check cơ bản).
- **CloudWatch:** metrics, logs, alarms để chứng minh Operational Excellence và Reliability.

## Kế hoạch cải tiến dự kiến (tuần 3)

| # | Cải tiến | Trụ cột | Bằng chứng before / after |
|---|----------|---------|---------------------------|
| 1 | Siết Security Group (EC2 chỉ nhận từ ALB, RDS chỉ nhận từ EC2) | Security | Ảnh quy tắc SG |
| 2 | Mã hóa RDS at rest + bật automated backup | Security, Reliability | Ảnh cấu hình RDS |
| 3 | Chuyển mật khẩu DB sang Secrets Manager / SSM Parameter Store | Security | Ảnh secret, userdata không còn mật khẩu |
| 4 | RDS Multi-AZ | Reliability | Ảnh RDS Multi-AZ, kết quả test failover |
| 5 | CloudWatch alarms + SNS, bật ALB access logs | Operational Excellence, Security | Ảnh alarm, log trong S3 |
| 6 | ASG target tracking scaling | Performance Efficiency | Ảnh policy, ảnh scale khi tải tăng |
| 7 | Right-sizing instance, EBS gp3 | Cost Optimization | Ảnh cấu hình, so sánh chi phí |

## Điểm yếu cố ý ở bản Before

- Mật khẩu DB nằm trong userdata và biến môi trường trên EC2.
- RDS single-AZ, không mã hóa, backup mặc định tối thiểu.
- Security Group mở rộng hơn mức cần thiết.
- Chưa có CloudWatch alarm, chưa có scaling policy.
- Chưa bật ALB access logs.

## Câu hỏi cần làm rõ với GVHD

- Well-Architected Tool và Trusted Advisor trong Learner Lab hỗ trợ đến mức nào.
- Có chấp nhận ghi nhận rủi ro "không dùng HTTPS" do không có domain/ACM hay không.

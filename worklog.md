# Worklog

| Tuần | Ngày   | Thành viên   | Công việc | Số giờ | Dùng AI |
|------|--------|--------------|-----------|--------|---------|
| 1 | 10/12/2026 | Trần Tiến Đạt | Nghiên cứu yêu cầu đề tài, lập kế hoạch 4 tuần | 1 | Có: AI hỗ trợ tóm tắt yêu cầu và gợi ý kế hoạch |
| 1 | 10/12/2026 | Trần Tiến Đạt | Tạo GitHub repo, cấu trúc thư mục, cấu hình git | 1 | Không: tự làm |
| 1 | 10/12/2026 | Trần Tiến Đạt | Chốt app mẫu Flask + MySQL, thêm vào repo (app, userdata, schema) | 1 | Có: AI sinh code app, em đọc hiểu và kiểm tra |
| 1 | 10/12/2026 | Trần Tiến Đạt | Soạn quy chuẩn đặt tên và tag (docs/naming-convention.md) | 0.5 | Có: AI soạn bản nháp, em chỉnh theo nhóm |
| 1 | 10/12/2026 | Trần Tiến Đạt | Tạo S3 bucket wa-assessment-tiendat-130305 (versioning, SSE-S3, block public access, tag), chụp bằng chứng | 1 | Không: tự làm trên Console|
| 1 | 10/12/2026 | Trần Tiến Đạt | Tìm hiểu 6 trụ cột Well-Architected, tập trung Security (docs/pillars-notes.md) | 1.5 | Có: AI chỉ soạn tóm tắt|
| 1 | 10/12/2026 | Võ Văn Duy | Nghiên cứu các dịch vụ mạng AWS (VPC, Subnet, IGW, Route Table, SG), rà soát giới hạn AWS Learner Lab và xác minh phân quyền LabRole / LabInstanceProfile trên IAM Console | 3 | Có: AI giải thích lý thuyết cơ bản và giới hạn Learner Lab, tự kiểm tra trên Console |
| 1 | 10/12/2026 | Võ Văn Duy | Quy hoạch dải IP CIDR 3 tầng Multi-AZ (10.0.0.0/16) và thiết kế, vẽ 2 sơ đồ kiến trúc Baseline (before) và Target (after) trên draw.io | 2.5 | Có: AI gợi ý các thành phần cốt lõi cần thể hiện, tự thiết kế và vẽ trên draw.io |
| 1 | 11/12/2026 | Võ Văn Duy | Triển khai VPC wa-vpc-main, 6 Subnets (public/app/db trên 2 AZ), IGW wa-igw-main, 3 Route Tables (wa-rt-public/app/db), gắn tag chuẩn, kiểm tra VPC Resource Map & CloudShell CLI, đẩy bằng chứng lên GitHub | 3 | Không: tự triển khai trên Console và kiểm tra bằng CLI |
| 2 | 17/12/2026 | Võ Văn Duy | Tạo 3 Security Groups (wa-sg-alb, wa-sg-app, wa-sg-db), DB Subnet Group wa-dbsubnet-main và khởi tạo RDS MySQL wa-rds-main (db.t3.micro, Single-AZ, Private, tắt Enhanced Monitoring, chưa mã hóa KMS) | 2 | Không: tự cấu hình trên AWS Console |
| 2 | 17/12/2026 | Võ Văn Duy | Dựng EC2 tạm tại wa-subnet-public-1a, đưa thư mục app/ lên bằng scp, chạy setup_ami.sh khởi tạo DB và service Flask/Gunicorn, đóng gói Custom AMI wa-ami-app-v1 rồi xóa EC2 tạm | 1.5 | Có: AI hỗ trợ xử lý lỗi cú pháp scp và kiểm tra quy trình đóng gói AMI, tự thao tác trên máy |
| 2 | 17/12/2026 | Võ Văn Duy | Tạo Target Group wa-tg-app (/health), Launch Template wa-lt-app, Application Load Balancer wa-alb-main và Auto Scaling Group wa-asg-app (Min=1, Desired=2, Max=3) trên 2 AZ | 1.5 | Không: tự triển khai trên AWS Console |
| 2 | 17/12/2026 | Võ Văn Duy | Kiểm thử thành phần (2 Targets Healthy, Terminate EC2 test ASG tự phục hồi, test chặn kết nối trực tiếp RDS cổng 3306 bằng PowerShell) | 1.5 | Không: tự kiểm thử và chụp bằng chứng |
| 2 | 16-17/12/2026 | Trần Tiến Đạt | Hoàn thiện mã nguồn web Flask (trang chủ, đọc/ghi MySQL, /health, /health/db) và viết schema.sql | 2 | Có: AI hỗ trợ, em đọc hiểu và kiểm thử |
| 2 | 17/12/2026 | Trần Tiến Đạt | Viết setup_ami.sh (cài thư viện, cấu hình kết nối RDS, service systemd + gunicorn tự khởi chạy), sửa lỗi cấu trúc thư mục templates do Duy phát hiện, push GitHub | 1 | Có: AI sinh bản nháp script, em kiểm tra và chỉnh theo kiến trúc nhóm |
| 2 | 17/12/2026 | Trần Tiến Đạt | Phối hợp với Duy chạy script trên EC2 tạm, tạo Custom AMI và dựng ASG/ALB (trên tài khoản của Duy) | 2 | Có: AI hướng dẫn để chắc chắn từng bước , còn lại tự làm |
| 2 | 17/12/2026 | Trần Tiến Đạt | Kiểm thử web qua DNS wa-alb-main: ALB chia tải 2 EC2 ở 2 AZ, thêm ghi chú vào RDS, /health và /health/db; lưu ảnh 17-20 | 1.5 | Không: tự thao tác |
| 2 | 17-18/12/2026 | Trần Tiến Đạt | Cùng Duy kiểm thử ASG: scale-out 2 lên 3, scale-in về 2, terminate 1 EC2 để kiểm tra tự phục hồi; lưu ảnh 21-24 | 1.5 | Không: chỉ có nhờ AI xem có đúng không, còn lại tự thao tác |
| 2 | 18/12/2026 | Trần Tiến Đạt | Tổng hợp bằng chứng, commit/push GitHub, viết báo cáo tiến độ tuần 2 | 2 |Có : AI làm bản nháp, còn lại tự tổng hợp |
| 3 | 24/12/2026 | Võ Văn Duy | Hoàn tất đánh giá Baseline (Before): xác minh AWS Trusted Advisor bị chặn quyền trên Learner Lab (400 AccessDeniedException), kiểm toán hạ tầng Before qua AWS CloudShell CLI (RDS, EBS, Security Groups) | 1 | Có: AI hỗ trợ chẩn đoán lỗi phân quyền Trusted Advisor và sinh bộ lệnh AWS CloudShell CLI kiểm toán, tự thao tác trên Console/CLI và kiểm tra kết quả |

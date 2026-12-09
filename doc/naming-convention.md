# Quy chuẩn đặt tên và Tag

## Tag bắt buộc cho mọi tài nguyên

| Key | Value |
|-----|-------|
| Project | WA-Assessment |
| Owner | TenSV |
| Environment | before / after |

Tag `Environment` dùng để phân biệt bản trước và sau cải tiến khi chụp bằng chứng.

## Quy tắc đặt tên

Dạng: `wa-<loại>-<mô tả>`, chữ thường, nối bằng dấu gạch ngang.

| Tài nguyên | Tên |
|------------|-----|
| VPC | wa-vpc-main |
| Subnet public | wa-subnet-public-1a, wa-subnet-public-1b |
| Subnet app | wa-subnet-app-1a, wa-subnet-app-1b |
| Subnet DB | wa-subnet-db-1a, wa-subnet-db-1b |
| Internet Gateway | wa-igw-main |
| NAT Gateway | wa-nat-1a |
| Route table | wa-rt-public, wa-rt-app, wa-rt-db |
| Security Group ALB | wa-sg-alb |
| Security Group App | wa-sg-app |
| Security Group DB | wa-sg-db |
| Launch Template | wa-lt-app |
| Auto Scaling Group | wa-asg-app |
| Load Balancer | wa-alb-main |
| Target Group | wa-tg-app |
| RDS | wa-rds-main |
| DB Subnet Group | wa-dbsubnet-main |
| S3 bucket | wa-assessment-TenSV-SOngauNhien |
| CloudWatch alarm | wa-alarm-<chỉ số> |
| SNS topic | wa-sns-alerts |

## Quy tắc chung

- Region: us-east-1.
- Dùng LabRole / LabInstanceProfile, không tạo IAM user hoặc role.
- Instance EC2: nano đến large, tối đa 9 instance và 32 vCPU cùng lúc, EBS tối đa 100 GB (gp2/gp3).
- Không commit file .pem, access key, mật khẩu DB lên Git.
- Cuối mỗi buổi: stop/delete tài nguyên không dùng, đặc biệt NAT Gateway và RDS.
- Ảnh bằng chứng phải thấy Account ID, Region và thời gian.

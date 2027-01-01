# aws-well-architected-assessment
# Architecture Assessment with the AWS Well-Architected Framework

> **Nhóm chủ đề:** Security & Compliance  
> **Học phần:** Cloud Computing (Đợt 2 — HK1 2026–2027)  
> **GVHD:** Huỳnh Xuân Phụng  
> **Repository:** https://github.com/TranTienDatUwU/aws-well-architected-assessment

---

## 1. Thành viên & Phân công

| Thành viên | MSSV | Vai trò | AWS Account (`us-east-1`) | Tag `Owner` |
|---|---|---|---|---|
| **Võ Văn Duy** | `24110185` | Thành viên A — Hạ tầng 3 tầng Multi-AZ, Bảo mật (SG/SSM/KMS/WAF/CloudTrail), CloudFormation IaC, Chi phí & Cleanup | `9054-1845-2566` (Hạ tầng chính) | `VanDuy` |
| **Trần Tiến Đạt** | `24110199` | Thành viên B — Ứng dụng Flask/MySQL, Secrets Manager (code), Kiểm thử WAF/E2E, Hướng dẫn & kiểm duyệt Cải tiến 5, Đánh giá AWS Well-Architected Tool, Biên tập Video & Tổng hợp Báo cáo | `0298-8235-4272` (WA Tool & S3 Tuần 1) | `TienDat` |

*(Tuân thủ quy định AWS Academy: không chia sẻ tài khoản/đăng nhập, chỉ dùng `LabRole`/`LabInstanceProfile`, không tạo IAM User/Role tùy chỉnh.)*

---

## 2. Kiến trúc hệ thống (Before vs. After)

### Baseline (Before — `v0.1-before`)
![Kiến trúc Baseline](diagrams/architecture-baseline.png)

### Target (After — `v0.2-after`)
![Kiến trúc Target](diagrams/architecture-target.png)

---

## 3. Tóm tắt 6 cải tiến đã triển khai

| # | Cải tiến | Tài nguyên AWS thực tế | Bằng chứng chính (`evidence/after/`) |
|---|---|---|---|
| **1** | **Loại bỏ SSH 22 & dùng SSM Session Manager (Zero-SSH)** | Xóa hoàn toàn SSH `22` trên `wa-sg-app`; tạo `wa-sg-vpce` & 4 VPC Interface Endpoints (`ssm`, `ssmmessages`, `ec2messages`, `secretsmanager`) | `01-sg-after-no-ssh22.jpg`, `02-vpc-endpoints-private.jpg`, `03-ssm-session-manager-connect.jpg`, `23-after-audit-sg.jpg` |
| **2** | **Loại bỏ mật khẩu DB plaintext bằng AWS Secrets Manager** | Secret `wa/rds/credentials`; `app/app.py` đọc động qua `boto3` & `DB_SECRET_NAME`; Custom AMI `wa-ami-app-v2` | `04-secrets-manager-rds.jpg`, `04b-secrets-manager-tags.jpg`, `05-ami-v2-and-lt-after.jpg`, `06-app-secrets-manager-verify.png` |
| **3** | **Bảo vệ tầng ứng dụng bằng AWS WAF trên ALB** | Web ACL `wa-waf-alb` (Regional) gắn `wa-alb-main` với `AWSManagedRulesCommonRuleSet` & `AWSManagedRulesSQLiRuleSet` (`Block`) | `07-waf-webacl-rules.jpg`, `08-waf-block-sqli-403.png`, `09-waf-sampled-requests.jpg` |
| **4** | **Mã hóa KMS (EBS/RDS) & Ghi nhật ký AWS CloudTrail** | KMS trên EBS (`/dev/xvda`) & RDS `wa-rds-main-enc`; Trail `wa-trail-main` ghi Management events vào S3 `wa-cloudtrail-logs-vanduy-905418452566` (SSE-S3, Block Public Access) | `10-kms-ebs-encrypted.jpg`, `11-kms-rds-encrypted.jpg`, `12-s3-block-public-access-after.jpg`, `13-cloudtrail-s3-logs.jpg`, `22-after-audit-rds-ebs.jpg` |
| **5** | **Giám sát CloudWatch, Cảnh báo SNS & Auto Scaling** | SNS `wa-sns-alerts` (`Confirmed`), Dashboard `wa-dashboard-main` (4 biểu đồ), 2 Alarms (`wa-alarm-ec2-cpu-high` Period 5p, `wa-alarm-alb-unhealthy`), Target Tracking `wa-policy-cpu-50` (`50%`) | `14`–`18c` (`sns`, `alarms`, `dashboard`, `policy`, `In alarm`, email Gmail, ASG scale-in/out) |
| **6** | **CloudFormation IaC & Automated Backups 7 ngày** | `iac/wa-architecture.yaml` (prefix `wa-cfn`, `Engine: mysql`, `LabInstanceProfile`); test stack `wa-cfn-test` (`CREATE_COMPLETE` → `DELETE_COMPLETE`); RDS backup 7 ngày | `19-cfn-stack-create-complete.jpg`, `20-cfn-stack-deleted.jpg`, `21-rds-automated-backups.jpg` |

---

## 4. Kết quả đánh giá Before vs. After

### AWS Well-Architected Tool (`0298-8235-4272` — Workload `wa-assessment-baseline`)

| Milestone | Câu hỏi | High risks | Medium risks | Báo cáo / Ảnh |
|---|---|---:|---:|---|
| **`Before-Baseline`** | 57/57 | **18** | **29** | [`evidence/before/wa-report-before.pdf`](evidence/before/wa-report-before.pdf), [`25-wa-before-risk-summary.png`](evidence/before/25-wa-before-risk-summary.png) |
| **`After-Improved-v2`** | 57/57 | **17** | **30** | [`evidence/after/wa-report-after.pdf`](evidence/after/wa-report-after.pdf), [`24-wa-after-risk-summary.png`](evidence/after/24-wa-after-risk-summary.png), [`25-wa-before-after-comparison.png`](evidence/after/25-wa-before-after-comparison.png) |

> **Lưu ý về AWS Trusted Advisor & giới hạn Learner Lab:**  
> AWS Academy Learner Lab chặn quyền Trusted Advisor (`400 AccessDeniedException`, xem [`26-trusted-advisor-access-denied.jpg`](evidence/before/26-trusted-advisor-access-denied.jpg)). Nhóm thay thế bằng **CloudShell CLI Audit** ở cả hai mốc Before (`27`, `28`) và After (`22`, `23`). Các rủi ro còn lại như HTTPS/ACM (thiếu tên miền), KMS CMK rotation, X-Ray, GuardDuty/Macie, CI/CD, RDS Multi-AZ và Billing tools được ghi chú minh bạch là ngoài phạm vi/giới hạn Learner Lab.

### Đối chiếu CloudShell CLI Audit (Before → After)

| Hạng mục kiểm tra | Before (`27`, `28`) | After (`22`, `23`) |
|---|---|---|
| RDS `Encrypted` | `False` | **`True`** (`wa-rds-main-enc`) |
| RDS `BackupRetentionPeriod` | `0` ngày | **`7` ngày** |
| RDS `PubliclyAccessible` | `False` | `False` |
| EBS Volumes `Encrypted` | `False` | **`True`** (2 × 8 GB `gp3`) |
| `wa-sg-app` Inbound SSH `22` | Mở `0.0.0.0/0` | **Đã xóa hoàn toàn** (chỉ mở TCP `8080` từ `wa-sg-alb`) |

---

## 5. Cấu trúc thư mục Repository

```text
aws-well-architected-assessment/
├── app/                     # Mã nguồn Flask + Gunicorn, schema.sql, setup_ami.sh, templates/
├── diagrams/                # Sơ đồ kiến trúc Baseline & Target (*.png)
├── doc/                     # Kế hoạch các tuần, naming-convention.md, pillars-notes.md, báo cáo & slide
├── evidence/
│   ├── before/              # Bằng chứng mốc Before (01–28, wa-report-before.pdf)
│   └── after/               # Bằng chứng mốc After (01–33, wa-report-after.pdf)
├── iac/
│   └── wa-architecture.yaml # Template CloudFormation 3 tầng chuẩn Learner Lab (prefix wa-cfn)
├── tests/
│   └── waf_test.ps1         # Script PowerShell kiểm thử WAF (200/403)
├── README.md
└── worklog.md               # Nhật ký làm việc 4 tuần (6 cột, khai báo AI minh bạch)
```

---

## 6. Hướng dẫn triển khai & Kiểm thử nhanh

### Đóng gói Custom AMI (trên EC2 tạm có kết nối Internet)
```bash
bash app/setup_ami.sh wa/rds/credentials us-east-1
```

### Kiểm thử AWS WAF trên ALB (PowerShell)
```powershell
powershell -ExecutionPolicy Bypass -File .\tests\waf_test.ps1 -Dns "wa-alb-main-822189172.us-east-1.elb.amazonaws.com"
```
Kỳ vọng: `Normal = 200`, `Health = 200`, `SQLi = 403`, `XSS = 403`.

### Triển khai thử nghiệm CloudFormation IaC
- Sử dụng file [`iac/wa-architecture.yaml`](iac/wa-architecture.yaml) với prefix riêng `wa-cfn` (`VpcCidr=10.10.0.0/16`, `Engine: mysql`, truyền `LabInstanceProfile` qua Parameter).
- **Quan trọng:** Xóa ngay stack thử nghiệm (`DELETE_COMPLETE`) sau khi kiểm tra để giữ quota và ngân sách Learner Lab.

---

## 7. Link sản phẩm cuối khóa

- **Báo cáo tổng kết (PDF):** `Trong github`
- **Slide thuyết trình (PDF):** `Trong github`
- **Video Demo (≤ 10 phút,do 2 bạn nên 20 phút):** https://drive.google.com/file/d/1ZF2POR9Yu_he6CgMkyx9xQS_axFrGuEU/view?usp=sharing
- **Worklog chi tiết 4 tuần:** [`worklog.md`](worklog.md)

---

## 8. Minh bạch sử dụng AI & An toàn tài khoản

Mọi hỗ trợ từ AI được khai báo rõ theo từng thành viên trong cột Dùng AI của worklog.md và trong Báo cáo tổng kết:
Võ Văn Duy (24110185): Gemini 4 Neon
Trần Tiến Đạt (24110199): Claude Sonnet 5.5, Antigravity (Gemini Helium (High))
Toàn bộ tài nguyên AWS, kiểm thử E2E/WAF, CloudShell CLI Audit, Milestone Well-Architected Tool và ảnh bằng chứng đều do 2 thành viên trực tiếp thực hiện và kiểm chứng trên AWS Academy Learner Lab.
Cuối mỗi phiên và sau Cleanup chỉ bấm End Lab (không bấm Reset).

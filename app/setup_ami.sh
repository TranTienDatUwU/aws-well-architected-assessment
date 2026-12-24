#!/bin/bash
set -e
if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
  echo "Usage: bash setup_ami.sh <SECRET_NAME> [AWS_REGION]"
  exit 1
fi
SECRET_NAME="$1"
AWS_REGION="${2:-us-east-1}"
SRC="$(cd "$(dirname "$0")" && pwd)"

sudo dnf install -y python3-pip mariadb105

sudo mkdir -p /opt/app
sudo cp -r "$SRC/app.py" "$SRC/templates" "$SRC/requirements.txt" /opt/app/
sudo pip3 install -r /opt/app/requirements.txt

SECRET_JSON=$(aws secretsmanager get-secret-value --secret-id "$SECRET_NAME" --region "$AWS_REGION" --query SecretString --output text)
DB_HOST=$(echo "$SECRET_JSON" | python3 -c "import sys,json; print(json.load(sys.stdin)['host'])")
DB_USER=$(echo "$SECRET_JSON" | python3 -c "import sys,json; print(json.load(sys.stdin)['username'])")
DB_PASSWORD=$(echo "$SECRET_JSON" | python3 -c "import sys,json; print(json.load(sys.stdin)['password'])")

sudo tee /etc/notesapp.env > /dev/null << ENV
DB_SECRET_NAME=$SECRET_NAME
AWS_REGION=$AWS_REGION
ENV
sudo chmod 600 /etc/notesapp.env

sudo tee /usr/local/bin/notesapp-prestart.sh > /dev/null << 'PRE'
#!/bin/bash
TOKEN=$(curl -s -m 3 -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
IID=$(curl -s -m 3 -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
echo "INSTANCE_ID=${IID:-unknown}" > /run/notesapp-instance.env
PRE
sudo chmod +x /usr/local/bin/notesapp-prestart.sh

sudo tee /etc/systemd/system/notesapp.service > /dev/null << 'UNIT'
[Unit]
Description=Notes web app (gunicorn)
After=network-online.target
Wants=network-online.target

[Service]
WorkingDirectory=/opt/app
EnvironmentFile=/etc/notesapp.env
EnvironmentFile=-/run/notesapp-instance.env
ExecStartPre=/usr/local/bin/notesapp-prestart.sh
ExecStart=/usr/bin/python3 -m gunicorn -w 2 -b 0.0.0.0:8080 app:app
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
UNIT

rpm -q amazon-ssm-agent > /dev/null 2>&1 || sudo dnf install -y amazon-ssm-agent
sudo systemctl enable --now amazon-ssm-agent

sudo systemctl daemon-reload
sudo systemctl enable notesapp
sudo systemctl restart notesapp

MYSQL_PWD="$DB_PASSWORD" mysql -h "$DB_HOST" -u "$DB_USER" < "$SRC/schema.sql"

sleep 3
echo "----- KET QUA -----"
echo "health:         $(curl -s -o /dev/null -w '%{http_code}' http://localhost:8080/health)"
echo "health/db:      $(curl -s http://localhost:8080/health/db)"
echo "notesapp:       $(systemctl is-enabled notesapp) / $(systemctl is-active notesapp)"
echo "amazon-ssm-agent: $(systemctl is-active amazon-ssm-agent)"
echo "----- /etc/notesapp.env -----"
sudo cat /etc/notesapp.env
echo "So dong chua 'password': $(sudo grep -ci password /etc/notesapp.env || true)"
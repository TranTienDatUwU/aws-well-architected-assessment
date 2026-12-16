#!/bin/bash
set -e
if [ "$#" -ne 2 ]; then
  echo "Usage: bash setup_ami.sh <RDS_ENDPOINT> <DB_PASSWORD>"
  exit 1
fi
RDS_ENDPOINT="$1"
DB_PASSWORD="$2"
SRC="$(cd "$(dirname "$0")" && pwd)"

sudo dnf install -y python3-pip mariadb105

sudo mkdir -p /opt/app
sudo cp -r "$SRC/app.py" "$SRC/templates" "$SRC/requirements.txt" /opt/app/
sudo pip3 install -r /opt/app/requirements.txt

sudo tee /etc/notesapp.env > /dev/null << ENV
DB_HOST=$RDS_ENDPOINT
DB_USER=admin
DB_PASSWORD=$DB_PASSWORD
DB_NAME=notesdb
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

sudo systemctl daemon-reload
sudo systemctl enable --now notesapp

MYSQL_PWD="$DB_PASSWORD" mysql -h "$RDS_ENDPOINT" -u admin < "$SRC/schema.sql"

sleep 3
echo "health:    $(curl -s -o /dev/null -w '%{http_code}' http://localhost:8080/health)"
echo "health/db: $(curl -s -o /dev/null -w '%{http_code}' http://localhost:8080/health/db)"
systemctl is-enabled notesapp
systemctl is-active notesapp

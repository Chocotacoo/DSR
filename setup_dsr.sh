#!/bin/bash

echo "===================================="
echo "    DSR Mail Sender Setup Script"
echo "===================================="

FOLDER="/home/jerico/DSR Mail Sender"
CSV_FILE="$FOLDER/dsr_tasks.csv"
PY_FILE="$FOLDER/send_dsr.py"

echo "[1/8] Creating folder structure..."
mkdir -p "$FOLDER"

echo "[2/8] Creating CSV file..."
cat << 'EOF' > "$CSV_FILE"
task,time
The login credentials for the newly created KFON-DC user in the BSS have been created.,1hr
The corporate location has been shifted from the old LNP to the new LNP and updated successfully.,1hr
Created a query to update the ticket category from "Complete Registration" to "Request.",2hr
Created queries to update the user's mobile numbers in BSS.,2hr
Monitored the SLAs,2hr
EOF

echo "[3/8] Creating Python script..."
cat << 'EOF' > "$PY_FILE"
import pandas as pd
import smtplib
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText
import os

CSV_FILE = "/home/jerico/DSR Mail Sender/dsr_tasks.csv"

df = pd.read_csv(CSV_FILE)

table_html = "<table border='1' cellspacing='0' cellpadding='5'><tr><th>S.NO</th><th>Description</th><th>Status</th><th>Timing</th></tr>"
for i, row in df.iterrows():
    table_html += f"<tr><td>{i+1}</td><td>{row['task']}</td><td>Completed</td><td>{row['time']}</td></tr>"
table_html += "</table>"

html_content = f"""
Hi Team,<br><br>
Today I worked on the following Points:<br><br>
{table_html}<br><br>
Regards,<br>
Jerico
"""

FROM = "admin@renaissance-it.com"
TO = "jerico.m@renaissance-it.com"

msg = MIMEMultipart("alternative")
msg["Subject"] = "Daily Status Report"
msg["From"] = FROM
msg["To"] = TO
msg.attach(MIMEText(html_content, "html"))

MAIL_PASS = os.getenv("MAIL_PASS")

server = smtplib.SMTP("mail.renaissance-it.com", 587)
server.starttls()
server.login(FROM, MAIL_PASS)
server.sendmail(FROM, TO, msg.as_string())
server.quit()

print("DSR Mail Sent Successfully!")
EOF

echo "[4/8] Installing required packages..."
sudo apt update -y
sudo apt install python3 python3-pip -y
pip3 install pandas

echo "[5/8] Saving email password to environment variable..."
echo 'export MAIL_PASS="JericoMani@123"' >> ~/.bashrc

echo "[6/8] Adding senddsr trigger to .bashrc..."
cat << 'EOF' >> ~/.bashrc

# Auto-run DSR mail when command 'senddsr' is executed
function run_dsr_if_trigger() {
    lastcmd=$(history 1 | sed 's/^[ ]*[0-9]*[ ]*//')

    if [[ "$lastcmd" == "senddsr" ]]; then
        echo "Sending DSR mail..."
        python3 "/home/jerico/DSR Mail Sender/send_dsr.py"
    fi
}

PROMPT_COMMAND=run_dsr_if_trigger
EOF

echo "[7/8] Applying changes..."
source ~/.bashrc

echo "[8/8] Setup completed successfully!"
echo "==============================================="
echo "   Type 'senddsr' to send your DSR email."
echo "==============================================="

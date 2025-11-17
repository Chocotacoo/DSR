import pandas as pd
import smtplib
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText
import os
from datetime import datetime

# CSV file path
CSV_FILE = "/home/jerico/DSR Mail Sender/dsr_tasks.csv"

# Load CSV
df = pd.read_csv(CSV_FILE)

# Convert status short-form
def convert_status(code):
    if str(code).lower() == "c":
        return "Completed"
    elif str(code).lower() == "p":
        return "In-Progress"
    else:
        return "Unknown"

# Format tasks into HTML table
table_html = """
<table border='1' cellspacing='0' cellpadding='5'>
<tr>
<th>S.NO</th><th>Description</th><th>Status</th><th>Timing</th>
</tr>
"""

for i, row in df.iterrows():
    table_html += f"""
    <tr>
        <td>{i+1}</td>
        <td>{row['Task']}</td>
        <td>{convert_status(row['Status'])}</td>
        <td>{row['Time']}</td>
    </tr>
    """

table_html += "</table>"

# Email body
html_content = f"""
Hi Team,<br><br>
Today I worked on the following Points:<br><br>
{table_html}<br><br>
Regards,<br>
Jerico
"""

# Today's date for subject
today_date = datetime.now().strftime("%d-%m-%Y")
subject_text = f"DSR({today_date})"

FROM = "jerico.m@renaissance-it.com"
TO = "rahim@renaissance-it.com"

# Create email object
msg = MIMEMultipart("alternative")
msg["Subject"] = subject_text
msg["From"] = FROM
msg["To"] = TO
msg.attach(MIMEText(html_content, "html"))

# Password stored in environment variable
MAIL_PASS = os.getenv("MAIL_PASS")

# Send email
server = smtplib.SMTP("mail.renaissance-it.com", 587)
server.starttls()
server.login(FROM, MAIL_PASS)
server.sendmail(FROM, TO, msg.as_string())
server.quit()

print("DSR Mail Sent Successfully!")


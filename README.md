# Initial brainstorm Oracle Repo
  - Create AWS free-tier resources:
    - EC2 (t2.micro, low storage)
      * Light-weight AMI, Ubuntu, Alpine?, Docker
        * Needs Dockerfile
        * User Data during setup (Runbook?)
        * Python vs Docker compose?
        * Host Firewall ufw
        * Logs - Direct to Docker logs with pythonunbuffered?
    - Security Group
      * Egress 0.0.0.0/0       All
      * Ingress VIEWER_IP      Port 8080
      * Ingress SSH My_pub_IP  Port 22
    - Create files
    - Create container
        
# Implementation
## In User Data:

```bash
#!/usr/bin/env bash
ufw default deny incoming
ufw default allow outgoing 
ufw allow from 136.58.39.82 to any port 22 proto tcp
ufw allow from VIEWER_IP to any port 8080 proto tcp
ufw --force enable

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
sudo apt-get install -y docker.io
```
For evaluation:
```
ufw allow from VIEWER_IP to any port 8080 proto tcp
```
## Python Script
```
from http.server import BaseHTTPRequestHandler, HTTPServer

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/":
            self.send_response(200)
            self.end_headers()
            self.wfile.write(b"Hello, World!\n")
        elif self.path == "/health":
            self.send_response(200)
            self.end_headers()

HTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
```
## Dockerfile
```
FROM python:3.15.2

ENV PYTHONUNBUFFERED=1
WORKDIR /app
COPY app.py .

EXPOSE 8080
CMD ["python", "app.py"]
```
## Commands
  - Check ufw status
    ```
    sudo ufw status
    ```
  - Show / and /health
    * ```/``` Expected output of ```200 Hello, world!```
    * ```/health``` Expected output of ```200 OK```
  - Kill application process with out stopping the container
  - verify automatic recovery
  - Reboot VM and verify service startup (Show captured reboot evidence)

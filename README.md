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
      * Ingress SSH MY_IP      Port 22
    - Create files
      * app.py and Dockerfile
    - Create container
      * oracle_app
    - Ensure recovery and correct outputs

  ## Improvements: 
  1. A robust script could be created and placed in User Data to remove manual steps.
  2. EC2 + Auto Scaling + Two or more Availability Zones + Application Load Balancer for failover.
  3. Utilizing AWS Web Access Firewall instead of ufw.
  4. AWS Cloudwatch for healthchecks and notifications.
  5. Use HTTPS.
  
# Implementation
## In User Data:
```bash
#!/usr/bin/env bash
ufw default deny incoming
ufw default allow outgoing 
ufw allow from <MY_IP> to any port 22 proto tcp
ufw --force enable
```

For evaluation:
```
ufw allow from VIEWER_IP to any port 8080 proto tcp
```

## Docker Setup
```
sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update

docker build -t oracle_app:v2.1 .

docker run -d --name hello-web --restart always -p 8080:8080 oracle_app:v2.1
```

## Files
### app.py
```
from http.server import BaseHTTPRequestHandler, HTTPServer

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/":
            self.send_response(200)
            self.end_headers()
            self.wfile.write(b"This IS the employee you are looking for!  - Obi-Wan Kenobi\n")
        elif self.path == "/health":
            self.send_response(200)
            self.end_headers()

HTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
```
### Dockerfile
```
FROM python:3.15.2

ENV PYTHONUNBUFFERED=1
WORKDIR /app
COPY app.py .

EXPOSE 8080
CMD ["python", "app.py"]
```
## Commands
  - Check Docker Status
    ```sudo systemctl status docker```
    
  - Check ufw status
    ```sudo ufw status```
    
  - Show / and /health
    * On the VM:
    ```
    curl -i http://localhost:8080/
    curl -i http://localhost:8080/health
    ```
    * Remote:
    ```
    curl -i http://54.147.134.135:8080/
    curl -i http://54.147.134.135:8080/health
    ```
    * ```/``` Expected output of ```200 OK <...> This IS the employee you are looking for!  - Obi-Wan Kenobi```
    * ```/health``` Expected output of ```200 OK```
      
  - Kill application process with out stopping the container
    * ```docker kill --signal=SIGHUP oracle_app```
      
  - Verify automatic recovery
    * ```sudo systemctl status docker```
    
  - Reboot VM and verify service startup (Show captured reboot evidence)
    * ```journalctl --list-boots```
  - Docker Logs
    * ```docker logs oracle_app```
  - Deployed Image Tag
    * ```docker inspect --format='Tag: {{.Config.Image}} | Digest: {{.Image}}' oracle_app```
___________________________________________________________________________________________________________________________________

# Verification of Reboot and Logs
![Pic1](Screenshot1.png)
![Pic2](Screenshot2.png)

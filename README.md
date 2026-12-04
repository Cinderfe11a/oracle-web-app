# web-app-repo

# Initial brainstorm
  ## Create AWS free-tier resources:
    ### EC2 (t2.micro, low storage)
      Light-weight AMI, Ubuntu, Alpine?, Docker
        Needs Dockerfile
        User Data during setup
        Python vs Docker compose?
        Host Firewall ufw
        Logs - Direct to Docker logs?
    ### Security Group
      Egress 0.0.0.0/0   All
      Ingress VIEWER_IP  Port 8080
      Ingress SSH My_IP  Port 22
    

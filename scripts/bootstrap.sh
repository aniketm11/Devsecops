
#!/usr/bin/env bash

set -Eeuo pipefail

# Save all installation output for troubleshooting.
exec > >(tee -a /var/log/devsecops-bootstrap.log) 2>&1

export DEBIAN_FRONTEND=noninteractive

log() {
    echo "[$(date -Is)] $*"
}

log "Starting DevSecOps EC2 bootstrap"

# --------------------------------------------------
# 1. Update Ubuntu and install dependencies
# --------------------------------------------------

apt-get update

apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    git \
    unzip \
    jq \
    fontconfig \
    openjdk-21-jre \
    docker.io

systemctl enable --now docker

# --------------------------------------------------
# 2. Install Jenkins
# --------------------------------------------------

install -d -m 0755 /etc/apt/keyrings

curl -fsSL \
    https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key \
    -o /etc/apt/keyrings/jenkins-keyring.asc

chmod 0644 /etc/apt/keyrings/jenkins-keyring.asc

echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable 
binary/" \
    > /etc/apt/sources.list.d/jenkins.list

apt-get update

apt-get install -y jenkins

# --------------------------------------------------
# 3. Install Trivy
# --------------------------------------------------

install -d -m 0755 /usr/share/keyrings

curl -fsSL \
    https://aquasecurity.github.io/trivy-repo/deb/public.key \
    | gpg --dearmor \
    -o /usr/share/keyrings/trivy.gpg

chmod 0644 /usr/share/keyrings/trivy.gpg

echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb 
generic main" \
    > /etc/apt/sources.list.d/trivy.list

apt-get update

apt-get install -y trivy

# --------------------------------------------------
# 4. Install Gitleaks
# --------------------------------------------------

GITLEAKS_VERSION="8.30.1"

curl -fsSL \
    
"https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VERSION}/gitleaks_${GITLEAKS_VERSION}_linux_x64.tar.gz" 
\
    -o /tmp/gitleaks.tar.gz

tar -xzf /tmp/gitleaks.tar.gz -C /tmp gitleaks

install -m 0755 /tmp/gitleaks /usr/local/bin/gitleaks

rm -f /tmp/gitleaks.tar.gz /tmp/gitleaks

# --------------------------------------------------
# 5. Start local Docker registry
# --------------------------------------------------

docker run -d \
    --restart unless-stopped \
    --name registry \
    -p 127.0.0.1:5000:5000 \
    registry:2 \
    || docker start registry

# --------------------------------------------------
# 6. Configure local registry for k3s
# --------------------------------------------------

install -d -m 0755 /etc/rancher/k3s

cat > /etc/rancher/k3s/registries.yaml <<'REGISTRY'
mirrors:
  "localhost:5000":
    endpoint:
      - "http://127.0.0.1:5000"
REGISTRY

# --------------------------------------------------
# 7. Install Kubernetes using k3s
# --------------------------------------------------

curl -sfL https://get.k3s.io \
    | INSTALL_K3S_EXEC="server --write-kubeconfig-mode 640" sh -

# --------------------------------------------------
# 8. Configure Jenkins Docker permissions
# --------------------------------------------------

usermod -aG docker jenkins

# --------------------------------------------------
# 9. Configure Jenkins Kubernetes access
# --------------------------------------------------

install -d \
    -o jenkins \
    -g jenkins \
    -m 0700 \
    /var/lib/jenkins/.kube

install \
    -o jenkins \
    -g jenkins \
    -m 0600 \
    /etc/rancher/k3s/k3s.yaml \
    /var/lib/jenkins/.kube/config

# Set Kubernetes configuration for Jenkins
cat > /etc/profile.d/devsecops-tools.sh <<'PROFILE'
export KUBECONFIG=/var/lib/jenkins/.kube/config
PROFILE

# --------------------------------------------------
# 10. Enable and restart Jenkins
# --------------------------------------------------

systemctl enable jenkins
systemctl restart jenkins

# --------------------------------------------------
# 11. Print completion message
# --------------------------------------------------

log "DevSecOps bootstrap completed"

log "Check installation log:"
log "/var/log/devsecops-bootstrap.log"

log "Jenkins initial admin password:"
log "sudo cat /var/lib/jenkins/secrets/initialAdminPassword"


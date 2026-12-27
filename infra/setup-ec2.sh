#!/usr/bin/env bash
# Installs Docker, Node.js 22, Jenkins and Ansible on an Ubuntu 24.04 EC2 instance.
# Usage: sudo bash setup-ec2.sh
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

# Small instances run out of memory with Jenkins, so give them swap.
if [ "$(awk '/MemTotal/ {print $2}' /proc/meminfo)" -lt 3000000 ] && [ ! -f /swapfile ]; then
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

apt-get update
apt-get install -y ca-certificates curl git gnupg fontconfig openjdk-21-jre-headless docker.io ansible-core

curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt-get install -y nodejs

install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key -o /etc/apt/keyrings/jenkins-keyring.asc
echo 'deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/' \
  > /etc/apt/sources.list.d/jenkins.list
apt-get update
apt-get install -y jenkins

# Lets the pipeline build images and run containers.
usermod -aG docker jenkins
systemctl enable --now docker
systemctl enable jenkins
systemctl restart jenkins

docker --version
node --version
ansible --version | head -n 1
systemctl is-active docker jenkins

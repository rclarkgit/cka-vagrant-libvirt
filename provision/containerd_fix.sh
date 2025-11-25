#!/bin/bash
set -e

echo "[containerd_fix] Configurando containerd"

# 1. Instalar yum-utils para poder gestionar repositorios
dnf install -y yum-utils

# 2. Añadir el repositorio oficial de Docker (funciona para AlmaLinux/CentOS/RHEL)
yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo

# 3. Instalar containerd.io (NO containerd a secas)
dnf install -y containerd.io

mkdir -p /etc/containerd
containerd config default > /etc/containerd/config.toml

# 4. Usar SystemdCgroup=true (Crucial para K8s 1.24+ en RHEL 9)
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml

systemctl enable --now containerd

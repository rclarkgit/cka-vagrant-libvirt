#!/bin/bash
set -e

echo "==============================="
echo "[containerd_fix] Iniciando"
echo "==============================="

# -----------------------
# 1. REPOS NECESARIOS
# -----------------------
echo "[containerd_fix] Instalando dnf plugins"
sudo dnf install -y dnf-plugins-core

echo "[containerd_fix] Agregando repo oficial Docker"
sudo dnf config-manager --add-repo \
  https://download.docker.com/linux/centos/docker-ce.repo

# -----------------------
# 2. INSTALAR CONTAINERD
# -----------------------
echo "[containerd_fix] Instalando containerd.io"
sudo dnf install -y containerd.io

# -----------------------
# 3. GENERAR CONFIG
# -----------------------
echo "[containerd_fix] Generando config default"
sudo mkdir -p /etc/containerd
sudo containerd config default | sudo tee /etc/containerd/config.toml >/dev/null

echo "[containerd_fix] Ajustando SystemdCgroup=true"
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml

# -----------------------
# 4. HABILITAR SERVICIO
# -----------------------
echo "[containerd_fix] Habilitando containerd"
sudo systemctl enable containerd
sudo systemctl restart containerd

# -----------------------
# 5. MODULOS NÚCLEO & sysctl
# -----------------------
echo "[containerd_fix] Configurando módulos del kernel para Kubernetes"

sudo tee /etc/modules-load.d/k8s.conf <<EOF
overlay
br_netfilter
EOF

sudo modprobe overlay
sudo modprobe br_netfilter

echo "[containerd_fix] Ajustando parámetros de red"
sudo tee /etc/sysctl.d/k8s.conf <<EOF
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF

sudo sysctl --system

# -----------------------
# 6. CONFIRMACION FINAL
# -----------------------
echo "==============================="
echo "[containerd_fix] COMPLETADO OK"
echo "==============================="

sudo systemctl status containerd --no-pager


#!/bin/bash
set -e

echo "[worker] Uniendo nodo $(hostname)"

# --- LIMPIEZA EXTREMA (PARA SOLUCIONAR FALLOS PERSISTENTES DEL KUBELET) ---
echo "[worker] Ejecutando limpieza profunda..."
sudo systemctl stop kubelet 2>/dev/null || true
sudo systemctl disable kubelet 2>/dev/null || true
sudo kubeadm reset -f 2>/dev/null || true

# Limpieza de directorios relevantes (incluido CNI)
sudo rm -rf /var/lib/kubelet/*
sudo rm -rf /etc/cni/net.d/*
sudo systemctl start containerd # Reiniciar containerd es necesario
echo "[worker] Limpieza completada. Reintentando..."
# -------------------------------------------------------------------------

# Desactivar Swap (debe hacerse antes del join)
swapoff -a
sed -i '/swap/d' /etc/fstab

# --- Configuración Estática para el Join ---
MASTER_IP="192.168.121.177"
TOKEN="abcdef.0123456789abcdef"

# El worker se une en una sola línea, ignorando los errores de timeout.
echo "[worker] Ejecutando kubeadm join en una sola línea (ignorando timeout)..."
kubeadm join "${MASTER_IP}:6443" --token "${TOKEN}" --discovery-token-unsafe-skip-ca-verification \
             --ignore-preflight-errors=DirAvailable--var-lib-kubelet,IsPrivilegedUser,Timeout

# Re-habilitar Kubelet para asegurar que arranca en caso de reinicio de la VM
echo "[worker] Re-habilitando Kubelet para persistencia."
sudo systemctl enable kubelet

echo "[worker] COMPLETADO ✔"

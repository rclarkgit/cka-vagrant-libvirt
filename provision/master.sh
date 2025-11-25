$ cat provision/master.sh
#!/bin/bash
set -e

echo "[master] Inicializando cluster en cp1"

# --- CONFIGURACIÓN PREVIA ---
# La desactivación de swap (swapoff -a y editar fstab) debe estar aquí o en k8s_install.sh
# Asumimos que la desactivación de swap ya está hecha.

# --- LIMPIEZA EXTREMA (PARA SOLUCIONAR ERRORES DE PREFLIGHT PERSISTENTES) ---
echo "[master] Ejecutando limpieza profunda..."
# Añadimos la deshabilitación del servicio para evitar que se reinicie
sudo systemctl stop kubelet 2>/dev/null || true
sudo systemctl disable kubelet 2>/dev/null || true
sudo kubeadm reset -f 2>/dev/null || true
sudo rm -rf /etc/kubernetes/*
sudo rm -rf /var/lib/etcd/*
sudo rm -rf /var/lib/kubelet/*
sudo rm -rf /etc/cni/net.d/*
sudo systemctl start containerd # Reiniciar containerd es necesario
echo "[master] Limpieza completada. Reintentando..."
# -------------------------------------------------------------------------

# 1. Definir Token y Master IP
# Usamos la IP estática que forzamos en el Vagrantfile
IP_ADDR="192.168.121.177"
TOKEN="abcdef.0123456789abcdef"

# 2. Inicializar K8s (Solo una llamada, con todas las opciones)
echo "[master] Ejecutando kubeadm init..."
kubeadm init --pod-network-cidr=192.168.0.0/16 \
             --apiserver-advertise-address=$IP_ADDR \
             --token=$TOKEN \
             --token-ttl=0 \
             --ignore-preflight-errors=NumCPU

# 3. Configurar kubectl para el usuario vagrant
echo "[master] Configurando kubectl..."
mkdir -p /home/vagrant/.kube
cp /etc/kubernetes/admin.conf /home/vagrant/.kube/config
chown -R vagrant:vagrant /home/vagrant/.kube

# 4. Aplicar CNI (Calico)
echo "[master] Aplicando Calico"
sudo -u vagrant kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.27.2/manifests/calico.yaml

# 5. Omitimos la generación de join.sh y el token dinámico, ya que usamos el token estático en worker.sh

# --- AÑADIR ESTAS DOS LÍNEAS PARA ELIMINAR LA ADVERTENCIA DE KUBEADM ---
echo "[master] Re-habilitando Kubelet para persistencia."
sudo systemctl enable kubelet
# ------------------------------------------------------------------------

echo "[master] COMPLETADO ✔"

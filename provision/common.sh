cat >/etc/sysctl.d/99-kubernetes-cri.conf <<'EOF'
net.bridge.bridge-nf-call-iptables = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward = 1
EOF
sysctl --system

# Instalar requisitos
apt update && apt install -y apt-transport-https ca-certificates curl

# Instalar containerd
if ! command -v containerd >/dev/null 2>&1; then
  curl -sSL https://github.com/containerd/containerd/releases/download/v1.6.21/containerd-1.6.21-linux-amd64.tar.gz | tar -C /usr/local/bin --strip-components=1 -xzv
fi

# Crear configuración de containerd si falta
mkdir -p /etc/containerd
if [ ! -f /etc/containerd/config.toml ]; then
  containerd config default > /etc/containerd/config.toml || true
fi
systemctl daemon-reload || true
systemctl enable --now containerd || true

echo "[common] finished on $(hostname)"


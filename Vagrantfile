Vagrant.configure("2") do |config|
  config.vm.box = "almalinux/9"

  # Nodo master (control-plane)
  config.vm.define "cp1", primary: true do |node|
    node.vm.hostname = "cp1"

    node.vm.provider :libvirt do |lv|
      lv.memory = 3072
      lv.cpus   = 2
    end

# En la sección de cp1
node.vm.network "private_network", 
  ip: "192.168.121.177", 
  libvirt__network_name: "vagrant-libvirt" # Asume que esta es la red Libvirt que da la IP 192.168.121.x

#    node.vm.network "private_network", type: "dhcp"

    # --- CAMBIO DE ORDEN AQUÍ ---
    # 1. Primero instalamos el Container Runtime (containerd)
    node.vm.provision "shell", path: "provision/containerd_fix.sh"
    # 2. Luego instalamos Kubelet, Kubeadm, Kubectl
    node.vm.provision "shell", path: "provision/k8s_install.sh"
    # 3. Finalmente inicializamos el nodo
    node.vm.provision "shell", path: "provision/master.sh"
  end

  # Worker nodes
  ["worker1", "worker2"].each do |w|
    config.vm.define w do |node|
      node.vm.hostname = w

      node.vm.provider :libvirt do |lv|
        lv.memory = 1536
        lv.cpus   = 1
      end

      node.vm.network "private_network", type: "dhcp"

      # --- CAMBIO DE ORDEN AQUÍ ---
      # 1. Primero Containerd
      node.vm.provision "shell", path: "provision/containerd_fix.sh"
      # 2. Luego Kubernetes tools
      node.vm.provision "shell", path: "provision/k8s_install.sh"
      # 3. Finalmente unir el nodo
      node.vm.provision "shell", path: "provision/worker.sh"
    end
  end
end

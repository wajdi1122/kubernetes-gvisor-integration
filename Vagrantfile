Vagrant.configure("2") do |config|

  config.vm.box = "ubuntu/jammy64"

  config.vm.define "gvisor-cp" do |cp|
    cp.vm.hostname = "gvisor-cp"
    cp.vm.network "private_network", ip: "192.168.56.10"
    cp.vm.synced_folder "C:/Users/Best Lab/Desktop/travaille/gVisor", "/workspace"

    cp.vm.provider "virtualbox" do |vb|
      vb.name = "gvisor-cp"
      vb.memory = 3072
      vb.cpus = 3
    end
  end

  config.vm.define "gvisor-worker" do |worker|
    worker.vm.hostname = "gvisor-worker"
    worker.vm.network "private_network", ip: "192.168.56.11"
    worker.vm.synced_folder "C:/Users/Best Lab/Desktop/travaille/gVisor", "/workspace"

    worker.vm.provider "virtualbox" do |vb|
      vb.name = "gvisor-worker"
      vb.memory = 2048
      vb.cpus = 2
    end
  end

end
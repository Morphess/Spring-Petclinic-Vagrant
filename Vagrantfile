Vagrant.configure("2") do |config|
  config.vm.box = "generic/ubuntu2204"

  DB_USER = ENV['DB_USER'] || 'petclinic'
  DB_PASS = ENV['DB_PASS'] || 'petclinicpass'
  DB_NAME = ENV['DB_NAME'] || 'petclinic'

  # DB VM
  config.vm.define "db_vm" do |db|
    db.vm.box = "generic/ubuntu2204"
    db.vm.hostname = "db-vm"
    db.vm.network "private_network", ip: "192.168.56.11"

    db.vm.provider :libvirt do |lv|
      lv.memory = 2048
      lv.cpus = 2
      lv.graphics_type = "none"
      lv.qemu_use_session = false
      lv.uri = "qemu:///system"
    end

    db.vm.provision "shell", path: "db_provision.sh", env: {
      "DB_USER" => DB_USER,
      "DB_PASS" => DB_PASS,
      "DB_NAME" => DB_NAME,
      "DB_HOST_IP" => "192.168.56.11"
    }
  end

  # APP VM
  config.vm.define "app_vm" do |app|
    app.vm.box = "generic/ubuntu2204"
    app.vm.hostname = "app-vm"
    app.vm.network "private_network", ip: "192.168.56.10"
    app.vm.network "forwarded_port", guest: 8080, host: 8080

    app.vm.provider :libvirt do |lv|
      lv.memory = 4096
      lv.cpus = 2
      lv.graphics_type = "none"
      lv.qemu_use_session = false     
      lv.uri = "qemu:///system"
    end

    app.vm.provision "shell", path: "app_provision.sh", env: {
      "DB_HOST" => "192.168.56.11",
      "DB_PORT" => "3306",
      "DB_USER" => DB_USER,
      "DB_PASS" => DB_PASS,
      "DB_NAME" => DB_NAME,
      "APP_USER" => "petapp",
      "PROJECT_DIR" => "/opt/spring-petclinic",
      "APP_DIR" => "/home/petapp/app"
    }
  end
end

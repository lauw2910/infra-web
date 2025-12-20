resource "proxmox_vm_qemu" "k8s_nodes" {
  count       = var.nombre
  name        = count.index == 0 ? "k8s-master" : "k8s-worker-${count.index}"
  vmid        = 400 + count.index
  target_node = var.node
  
  # REMPLACE PAR LE NOM QUE TU VOIS DANS PROXMOX
  clone       = "debian-12-template" 
  
  full_clone  = true
  scsihw      = "virtio-scsi-single"
  
  # ... (le reste de la configuration CPU, RAM, Network est identique) ...
  
  memory = 4096
  cpu {
    cores = 2
    type  = "host"
  }

  agent = 1
  boot  = "order=scsi0"

  serial {
    id   = 0
    type = "socket"
  }
  vga {
    type = "serial0"
  }

  disks {
    scsi {
      scsi0 {
        disk {
          size    = "20G"
          storage = var.storage
        }
      }
      scsi1 {
        cloudinit {
          storage = var.storage
        }
      }
    }
  }

  network {
    id     = 0
    model  = "virtio"
    bridge = "vmbr0"
  }

  os_type   = "cloud-init"
  ciuser  = var.ssh_user
  sshkeys = var.ssh_public_key
  ipconfig0 = "ip=192.168.1.${50 + count.index}/24,gw=192.168.1.254"
}

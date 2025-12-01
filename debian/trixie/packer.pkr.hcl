# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2025 nip
packer {
  required_plugins {
    qemu = { source = "github.com/hashicorp/qemu", version = ">=1.1.0" }
  }
}

variable "ssh_pubkey" {
  type        = string
  description = "Pub SSH key for user \"debian\""
}

locals {
  iso_url      = "https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/debian-13.1.0-amd64-netinst.iso"
  iso_checksum = "sha512:873e9aa09a913660b4780e29c02419f8fb91012c8092e49dcfe90ea802e60c82dcd6d7d2beeb92ebca0570c49244eee57a37170f178a27fe1f64a334ee357332" # https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/SHA512SUMS
}

source "qemu" "base" {
  iso_url           = local.iso_url
  iso_checksum      = local.iso_checksum
  output_directory  = "build/qemu"
  headless          = true
  accelerator       = "kvm"
  cpus              = 2
  memory            = 2048
  disk_size         = "8192"
  format            = "qcow2"
  http_directory    = "http"
  ssh_username      = "deb"
  ssh_password      = "d3b1@n"
  ssh_timeout       = "15m"
  boot_wait         = "3s"
  boot_command      = [
    "<esc><wait>",
    "auto url=http://{{ .HTTPIP }}:{{ .HTTPPort }}/preseed.sh",
    "<enter>"
  ]
}

build {
  name    = "debian13-gcp"
  sources = ["source.qemu.base"]

  provisioner "shell" {
    inline = [
      "export DEBIAN_FRONTEND=noninteractive",
      "sudo apt update",
      "sudo apt install -y qemu-guest-agent cloud-init",
      "install -d -m 700 -o deb -g deb ~deb/.ssh",
      "echo \"${var.ssh_pubkey}\" | sudo -u deb tee ~deb/.ssh/authorized_keys >/dev/null",
      "chmod 600 ~deb/.ssh/authorized_keys",
      "echo \"PasswordAuthentication no\" | sudo tee -a /etc/ssh/sshd_config.d/10-hardening.conf",
      "echo \"ChallengeResponseAuthentication no\" | sudo tee -a /etc/ssh/sshd_config.d/10-hardening.conf",
      "echo \"PermitRootLogin no\" | sudo tee -a /etc/ssh/sshd_config.d/10-hardening.conf",
      "sudo passwd -l deb || true",
      "sudo systemctl restart ssh || sudo systemctl restart sshd",

      "sudo apt install -y curl",
      "sudo curl https://packages.cloud.google.com/apt/doc/apt-key.gpg -o /etc/apt/keyrings/google-keyring.gpg",
      "eval $(grep VERSION_CODENAME /etc/os-release)",
      "echo \"deb [signed-by=/etc/apt/keyrings/google-keyring.gpg] http://packages.cloud.google.com/apt google-compute-engine-$${VERSION_CODENAME}-stable main\" | sudo tee /etc/apt/sources.list.d/google-cloud.list",
      "sudo apt update",
      "sudo apt install -y google-compute-engine google-osconfig-agent",
      "sudo systemctl enable --now google-guest-agent || true",
      "sudo systemctl enable --now google-osconfig-agent || true"
    ]
  }

  post-processor "shell-local" {
    inline = [
      "mkdir -p dist",
      "cp build/qemu/packer-base dist/debian13-gcp.qcow2",
      "rm -rf build",
    ]
  }
}

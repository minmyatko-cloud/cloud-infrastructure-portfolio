source "amazon-ebs" "ubuntu-image" {
  ami_name      = "${var.owner}-customer-profile-${formatdate("YYYYMMDD-hhmm", timestamp())}"
  region        = var.aws_region
  instance_type = var.aws_instance_type

  tags = {
    Name  = "${var.owner}-customer-profile"
    Owner = var.owner
  }

  source_ami_filter {
    filters = {
      virtualization-type = "hvm"
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
    architecture         = "x86_64"
    state               = "available"
    }
    owners      = ["099720109477"]
    most_recent = true
  }

  communicator = "ssh"
  ssh_username = "ubuntu"
}

build {
  sources = [
    "source.amazon-ebs.ubuntu-image"
  ]

  # Install Docker and pull Fake Service image
  provisioner "shell" {
    inline = [
      "sudo apt-get update",
      "sudo apt-get install -y docker.io",
      "sudo systemctl enable docker",
      "sudo systemctl start docker",
      "sudo docker pull nicholasjackson/fake-service:vm-v0.26.2"
    ]
  }

  # Copy systemd service and environment configuration
  provisioner "file" {
    source      = "files/customer-profile.service"
    destination = "/tmp/customer-profile.service"
  }

  provisioner "file" {
    source      = "files/customer-profile.env"
    destination = "/tmp/customer-profile.env"
  }

  # Configure Customer Profile Service to start automatically
  provisioner "shell" {
    inline = [
      "sudo mkdir -p /etc/customer-profile",
      "sudo cp /tmp/customer-profile.env /etc/customer-profile/customer-profile.env",
      "sudo chmod 600 /etc/customer-profile/customer-profile.env",
      "sudo cp /tmp/customer-profile.service /etc/systemd/system/customer-profile.service",
      "sudo systemctl daemon-reload",
      "sudo systemctl enable customer-profile",
    ]
  }
}
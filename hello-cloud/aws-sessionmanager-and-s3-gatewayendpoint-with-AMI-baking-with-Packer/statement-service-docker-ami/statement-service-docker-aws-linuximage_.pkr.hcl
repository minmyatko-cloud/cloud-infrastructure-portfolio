source "amazon-ebs" "ubuntu-image" {
  ami_name      = "${var.owner}-statement-${formatdate("YYYYMMDD-hhmm", timestamp())}"
  region        = var.aws_region
  instance_type = var.aws_instance_type

  tags = {
    Name  = "${var.owner}-statement"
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
      "sudo docker pull nicholasjackson/fake-service:vm-v0.26.2",
      "sudo snap remove amazon-ssm-agent"
    ]
  }

  # Copy systemd service and environment configuration
  provisioner "file" {
    source      = "files/statement.service"
    destination = "/tmp/statement.service"
  }

  provisioner "file" {
    source      = "files/statement.env"
    destination = "/tmp/statement.env"
  }

  # Configure Statement Service to start automatically
  provisioner "shell" {
    inline = [
      "sudo mkdir -p /etc/statement",
      "sudo cp /tmp/statement.env /etc/statement/statement.env",
      "sudo chmod 600 /etc/statement/statement.env",
      "sudo cp /tmp/statement.service /etc/systemd/system/statement.service",
      "sudo systemctl daemon-reload",
      "sudo systemctl enable statement",
    ]
  }
}

data "aws_ami" "fe_public_instance1_ami" {
  # most_recent = true
  owners = ["080432670278"] # Owned by min myat ko

  filter {
    name   = "image-id" # name / image-id
    values = ["ami-0983b484ef60b4268"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}


#############################################################
# Frontend Public Instance 01 (Customer Profile Service)
#############################################################

resource "aws_instance" "frontend_public_instance01" {
  ami                         = data.aws_ami.fe_public_instance1_ami.id
  instance_type               = var.fe_instance_type
  subnet_id                   = aws_subnet.frontend_public_subnet01.id
  iam_instance_profile        = aws_iam_instance_profile.session_manager_profile.name
  vpc_security_group_ids      = [aws_security_group.session_manager_sg.id, aws_security_group.customer_profile_sg.id]
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/userdata-customer-profile.sh.tftpl", {
  upstream_uri = "http://${aws_instance.frontend_private_instance01.private_ip}:9091"
  })
}

# #############################################################
# # Frontend Private Instance 01 (account service)
# #############################################################

data "aws_ami" "fe_private_instance1_ami" {
  most_recent = true
  owners      = ["080432670278"] # Owned by min myat ko

  filter {
    name   = "image-id" # name / image-id
    values = ["ami-0cc7d3e6585b7d38b"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

resource "aws_instance" "frontend_private_instance01" {
  ami                    = data.aws_ami.fe_private_instance1_ami.id
  instance_type          = var.fe_instance_type
  subnet_id              = aws_subnet.frontend_private_subnet01.id
  iam_instance_profile   = aws_iam_instance_profile.session_manager_profile.name
  vpc_security_group_ids = [aws_security_group.session_manager_sg.id, aws_security_group.account_sg.id]

  user_data = templatefile("${path.module}/userdata-account.sh.tftpl", {
    upstream_uri = "http://${aws_instance.frontend_private_instance02.private_ip}:9092"
  })

  depends_on = [
    aws_iam_role_policy_attachment.session_manager_policy
  ]

  tags = {
    Name        = "${var.frontend_prefix}-private-instance01"
    environment = "${var.frontend_environment}"
  }
}

############################################################
#Frontend Private Instance 02 (statement service)
############################################################
data "aws_ami" "fe_private_instance2_ami" {

  most_recent = true
  owners      = ["080432670278"] # Owned by min myat ko

  filter {
    name   = "image-id" # name / image-id
    values = ["ami-054b03dc639237d67"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}


resource "aws_instance" "frontend_private_instance02" {
  ami                    = data.aws_ami.fe_private_instance2_ami.id
  instance_type          = var.fe_instance_type
  subnet_id              = aws_subnet.frontend_private_subnet02.id
  iam_instance_profile   = aws_iam_instance_profile.session_manager_profile.name
  vpc_security_group_ids = [aws_security_group.session_manager_sg.id, aws_security_group.statement_sg.id]

 user_data = templatefile(
  "${path.module}/userdata-statement.sh.tftpl",
  {}
)

  depends_on = [
    aws_iam_role_policy_attachment.session_manager_policy
  ]
  tags = {
    Name        = "${var.frontend_prefix}-private-instance02"
    environment = "${var.frontend_environment}"
  }
}

#############################################################
# Security Group for Customer Profile Service
#############################################################

resource "aws_security_group" "customer_profile_sg" {
  name        = "${var.frontend_prefix}-customer-profile-sg"
  description = "Security group for Customer Profile service"
  vpc_id      = aws_vpc.frontend_vpc.id

  tags = {
    Name        = "${var.frontend_prefix}-customer-profile-sg"
    environment = var.frontend_environment
  }
}

# Egress rule for HTTP traffic to Account Service
resource "aws_vpc_security_group_egress_rule" "customer_profile_http_egress" {
  security_group_id = aws_security_group.customer_profile_sg.id
  # The recommended practice is least privilege: restrict outbound traffic to only the necessary destination IPs or endpoint security group for SSM connectivity.
  referenced_security_group_id = aws_security_group.account_sg.id
  from_port                    = 9091
  to_port                      = 9091
  ip_protocol                  = "tcp"
  description                  = "HTTP outbound for customer profile to account service"

  tags = {
    Name        = "${var.frontend_prefix}-customer-profile-http-egress"
    environment = var.frontend_environment
  }
}


# Ingress rule for HTTPS traffic to customer-profile 
resource "aws_vpc_security_group_ingress_rule" "customer_profile_http_ingress" {
  security_group_id = aws_security_group.customer_profile_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 9090
  to_port           = 9090
  ip_protocol       = "tcp"
  description       = "HTTP inbound for profile customer service"

  tags = {
    Name        = "${var.frontend_prefix}-customer-profile-http-ingress"
    environment = var.frontend_environment
  }
}

#############################################################
# Security Group for Account Service
#############################################################

resource "aws_security_group" "account_sg" {
  name        = "${var.backend_prefix}-account-sg"
  description = "Security group for Account service"
  vpc_id      = aws_vpc.frontend_vpc.id

  tags = {
    Name        = "${var.backend_prefix}-account-sg"
    environment = var.backend_environment
  }
}

# Egress rule for HTTP traffic to Account Service
resource "aws_vpc_security_group_egress_rule" "account_egress" {
  security_group_id = aws_security_group.account_sg.id
  # The recommended practice is least privilege: restrict outbound traffic to only the necessary destination IPs or endpoint security group for SSM connectivity.
  referenced_security_group_id = aws_security_group.statement_sg.id
  from_port                    = 9092
  to_port                      = 9092
  ip_protocol                  = "tcp"
  description                  = "HTTP outbound for customer profile to account service"

  tags = {
    Name        = "${var.backend_prefix}-account-http-egress"
    environment = var.backend_environment
  }
}


# Ingress rule for HTTPS traffic to account
resource "aws_vpc_security_group_ingress_rule" "account_http_ingress" {
  security_group_id            = aws_security_group.account_sg.id
  referenced_security_group_id = aws_security_group.customer_profile_sg.id
  from_port                    = 9091
  to_port                      = 9091
  ip_protocol                  = "tcp"
  description                  = "HTTP inbound for accountservice from customer-profile"

  tags = {
    Name        = "${var.frontend_prefix}-account-http-ingress"
    environment = var.frontend_environment
  }
}

#############################################################
# Security Group for Statement Service
#############################################################

resource "aws_security_group" "statement_sg" {
  name        = "${var.backend_prefix}-statement-sg"
  description = "Security group for Statement service"
  vpc_id      = aws_vpc.frontend_vpc.id

  tags = {
    Name        = "${var.backend_prefix}-statement-sg"
    environment = var.backend_environment
  }
}

# Ingress rule for HTTP traffic to statement 
resource "aws_vpc_security_group_ingress_rule" "statement_http_ingress" {
  security_group_id            = aws_security_group.statement_sg.id
  referenced_security_group_id = aws_security_group.account_sg.id
  from_port                    = 9092
  to_port                      = 9092
  ip_protocol                  = "tcp"
  description                  = "HTTP inbound for statement service"

  tags = {
    Name        = "${var.frontend_prefix}-statement-http-ingress"
    environment = var.frontend_environment
  }
}
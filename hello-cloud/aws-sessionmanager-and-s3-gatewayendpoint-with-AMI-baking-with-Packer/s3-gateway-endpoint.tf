#############################################################
# S3 Gateway Endpoint for SSM Agent Installation
#############################################################

# S3 Gateway Endpoint to allow private instances to access S3 for SSM Agent download
resource "aws_vpc_endpoint" "s3_gateway" {
  vpc_id            = aws_vpc.frontend_vpc.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"

  # Associate with all private route tables
  route_table_ids = [
    aws_route_table.frontend_private_rtb01.id,
    aws_route_table.frontend_private_rtb02.id,
    # aws_route_table.frontend_private_rtb03.id
  ]

  tags = {
    Name        = "${var.frontend_prefix}-s3-gateway-endpoint"
    environment = var.frontend_environment
  }
}
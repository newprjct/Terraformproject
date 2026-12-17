# Enable private SSM access even when dev has no NAT/internet route.
resource "aws_security_group" "ssm_endpoints" {
  count = var.enable_ssm_endpoints ? 1 : 0
  name_prefix = "${local.name}-vpce-"
  description = "SSM interface endpoint HTTPS from VPC"
  vpc_id = aws_vpc.this.id
  ingress {
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = local.tags
  lifecycle { create_before_destroy = true }
}
resource "aws_vpc_endpoint" "ssm" {
  for_each = var.enable_ssm_endpoints ? toset(["ssm", "ssmmessages", "ec2messages"]) : toset([])
  vpc_id = aws_vpc.this.id
  service_name = "com.amazonaws.${data.aws_region.current.name}.${each.key}"
  vpc_endpoint_type = "Interface"
  subnet_ids = aws_subnet.private[*].id
  private_dns_enabled = true
  security_group_ids = [aws_security_group.ssm_endpoints[0].id]
  tags = merge(local.tags, { Name = "${local.name}-${each.key}-vpce" })
}

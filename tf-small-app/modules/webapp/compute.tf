data "aws_ami" "al2023" {
  most_recent = true
  owners = ["amazon"]
  filter {
    name = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
  filter {
    name = "architecture"
    values = ["x86_64"]
  }
  filter {
    name = "virtualization-type"
    values = ["hvm"]
  }
}
resource "aws_security_group" "app" {
  name_prefix = "${local.name}-app-"
  description = "HTTP inside VPC only, no inbound SSH"
  vpc_id = aws_vpc.this.id
  ingress {
    description = "HTTP VPC only"
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.tags, { Name = "${local.name}-app-sg" })
  lifecycle { create_before_destroy = true }
}
resource "aws_iam_role" "ec2" {
  name = "${local.name}-ssm-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{ Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
  tags = local.tags
}
resource "aws_iam_role_policy_attachment" "ssm" {
  role = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
resource "aws_iam_instance_profile" "ec2" {
  name = "${local.name}-instance-profile"
  role = aws_iam_role.ec2.name
  tags = local.tags
}
resource "aws_instance" "app" {
  count = var.instance_count
  ami = data.aws_ami.al2023.id
  instance_type = var.instance_type
  subnet_id = aws_subnet.private[count.index % 2].id
  vpc_security_group_ids = [aws_security_group.app.id]
  iam_instance_profile = aws_iam_instance_profile.ec2.name
  associate_public_ip_address = false
  metadata_options {
    http_tokens = "required"
    http_endpoint = "enabled"
  }
  root_block_device {
    volume_type = "gp3"
    volume_size = 10
    encrypted = true
  }
  user_data = <<-USERDATA
    #!/bin/bash
    set -euxo pipefail
    mkdir -p /opt/smallapp
    cat >/opt/smallapp/index.html <<'HTML'
    <!doctype html><html><head><title>Small App</title></head><body><h1>Synergy Terraform Small App</h1><p>Environment: ${var.environment}</p></body></html>
    HTML
    cat >/etc/systemd/system/smallapp.service <<'SERVICE'
    [Unit]
    Description=Small app demo HTTP service
    After=network.target
    [Service]
    Type=simple
    ExecStart=/usr/bin/python3 -m http.server 80 --directory /opt/smallapp
    Restart=always
    RestartSec=3
    [Install]
    WantedBy=multi-user.target
    SERVICE
    systemctl daemon-reload
    systemctl enable --now smallapp
  USERDATA
  tags = merge(local.tags, { Name = "${local.name}-ec2-${count.index + 1}" })
}

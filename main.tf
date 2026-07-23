### 1. Look up the EXISTING VPC and Subnet (we are NOT creating new ones) ###

data "aws_vpc" "selected" {
  id = var.vpc_id
}

data "aws_subnet" "selected" {
  id = var.subnet_id
}

### 2. Find the latest Amazon Linux 2023 AMI automatically ###

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

### 3. Generate a brand-new SSH key pair with Terraform ###

resource "tls_private_key" "this" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Save the private key locally so you can use it to SSH in
resource "local_file" "private_key" {
  content         = tls_private_key.this.private_key_pem
  filename        = "${path.module}/${var.key_name}.pem"
  file_permission = "0400"
}

# Register the public key with AWS so it can be attached to instances
resource "aws_key_pair" "this" {
  key_name   = var.key_name
  public_key = tls_private_key.this.public_key_openssh
}

### 4. Security Group: allow SSH (22) and HTTP (80) inbound ###

resource "aws_security_group" "this" {
  name        = "${var.project_name}-sg"
  description = "Allow SSH and HTTP inbound"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg"
  }
}

### 5. Two Linux VMs using count, associated with the Security Group ###

resource "aws_instance" "this" {
  count = var.instance_count

  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  key_name               = aws_key_pair.this.key_name
  vpc_security_group_ids = [aws_security_group.this.id]

  # Installs and starts a simple web server so you can actually test
  # the HTTP (port 80) rule after apply.
  user_data = <<-EOF
              #!/bin/bash
              dnf install -y httpd
              systemctl enable httpd
              systemctl start httpd
              echo "Hello from ${var.project_name}-vm-${count.index + 1}" > /var/www/html/index.html
              EOF

  tags = {
    Name = "${var.project_name}-vm-${count.index + 1}"
  }
}

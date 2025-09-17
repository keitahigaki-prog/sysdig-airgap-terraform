# VPC
resource "aws_vpc" "sysdig" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = { Name = "sysdig-airgap-vpc" }
}

# Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.sysdig.id
  tags   = { Name = "sysdig-airgap-igw" }
}

# Public Subnet (Bastion 用)
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.sysdig.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = "${var.region}a"
  map_public_ip_on_launch = true
  tags = { Name = "sysdig-airgap-public-subnet" }
}

# Private Subnet (Target 用)
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.sysdig.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = "${var.region}a"
  tags              = { Name = "sysdig-airgap-private-subnet" }
}

# Route Table (Public)
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.sysdig.id
  tags   = { Name = "sysdig-airgap-public-rt" }
}

resource "aws_route" "public_internet_access" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Security Group for Bastion
resource "aws_security_group" "bastion_sg" {
  name        = "sysdig-bastion-sg"
  description = "Allow SSH from internet"
  vpc_id      = aws_vpc.sysdig.id

  ingress {
    description = "SSH from internet"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "sysdig-bastion-sg" }
}

# Security Group for Target (Airgap + Sysdig SaaS us2 のみ許可)
resource "aws_security_group" "target_sg" {
  name        = "sysdig-target-sg"
  description = "Allow SSH from Bastion and outbound only to Sysdig SaaS"
  vpc_id      = aws_vpc.sysdig.id

  # Ingress: Bastion からの SSH
  ingress {
    description     = "SSH from Bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion_sg.id]
  }

  # Egress: Sysdig SaaS Collector (6443)
  egress {
    from_port   = 6443
    to_port     = 6443
    protocol    = "tcp"
    cidr_blocks = ["18.214.168.193/32", "3.210.216.124/32", "44.196.252.240/32"]
  }

  # Egress: Sysdig SaaS Collector-Alt & Secure (443)
  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["18.214.168.193/32", "3.210.216.124/32", "44.196.252.240/32"]
  }

  tags = { Name = "sysdig-target-sg" }
}

# Bastion EC2
resource "aws_instance" "bastion" {
  ami                    = var.centos7_ami
  instance_type          = var.instance_type   # m5.xlarge
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.bastion_sg.id]
  key_name               = var.key_name

  tags = { Name = "sysdig-bastion" }
}

# Target EC2 (Airgap)
resource "aws_instance" "target" {
  ami                    = var.centos7_ami
  instance_type          = var.instance_type   # m5.xlarge
  subnet_id              = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.target_sg.id]
  key_name               = var.key_name
  associate_public_ip_address = false

  tags = { Name = "sysdig-airgap-target" }
}

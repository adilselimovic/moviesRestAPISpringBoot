provider "aws" {
  region = "us-east-1"
}

# SSH Key Pair
resource "aws_key_pair" "ec2_key" {
  key_name   = "free-tier-key"
  public_key = file("~/.ssh/id_ed25519.pub")
}

# 1. VPC
resource "aws_vpc" "free_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = { Name = "FreeTierVPC" }
}

# 2. Public Subnet
resource "aws_subnet" "free_subnet" {
  vpc_id                  = aws_vpc.free_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  tags = { Name = "FreeTierSubnet" }
}

# 3. Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.free_vpc.id
  tags   = { Name = "FreeTierIGW" }
}

# 4. Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.free_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = { Name = "FreeTierPublicRT" }
}

# 5. Associate Route Table
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.free_subnet.id
  route_table_id = aws_route_table.public.id
}

# 6. Security Group
resource "aws_security_group" "sg" {
  name        = "FreeTierSG"
  description = "Allow SSH and app port"
  vpc_id      = aws_vpc.free_vpc.id

  # App port (Dockerized Java app)
  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH port
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # your IP
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Lifecycle block to prevent destroying SG while in use
  lifecycle {
    prevent_destroy = false
  }
}

# 7. EC2 Instance (Free Tier t2.micro)
resource "aws_instance" "free_ec2" {
  ami                    = "ami-0c02fb55956c7d316" # Amazon Linux 2
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.free_subnet.id
  vpc_security_group_ids = [aws_security_group.sg.id]
  key_name               = aws_key_pair.ec2_key.key_name
  tags                   = { Name = "FreeTierEC2" }

  # Ensure Terraform destroys EC2 before SG
  depends_on = [aws_security_group.sg]

  user_data = <<-EOF
              #!/bin/bash
              # Update OS
              yum update -y

              # Install Docker
              amazon-linux-extras install docker -y
              systemctl start docker
              systemctl enable docker

              # Pull and run Spring Boot container
              docker pull aselimo/my-springboot-app:latest
              docker run -d -p 8080:8080 aselimo/my-springboot-app:latest
              EOF
}

# 8. Output EC2 Public IP
output "ec2_public_ip" {
  description = "Public IP of EC2 instance"
  value       = aws_instance.free_ec2.public_ip
}

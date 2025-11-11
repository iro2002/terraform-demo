#---------------------------------------
# PROVIDER
#---------------------------------------
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
#---------------------------------------
# KEY PAIR
#---------------------------------------
resource "aws_key_pair" "my_key" {
  key_name   = "my-key"
  public_key = ""
}

#---------------------------------------
# SECURITY GROUP
#---------------------------------------
resource "aws_security_group" "node_sg" {
  name        = "nodejs-sg"
  description = "Allow SSH and HTTP"
  
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

#---------------------------------------
# EC2 INSTANCE
#---------------------------------------
resource "aws_instance" "node_ec2" {
  ami                    = "ami-0ecb62995f68bb549" # Ubuntu 22.04 LTS (us-east-1)
  instance_type          = "t2.micro"
  key_name               = aws_key_pair.my_key.key_name
  vpc_security_group_ids = [aws_security_group.node_sg.id]

  # Install Node.js
  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install -y curl
              curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
              apt install -y nodejs
              node -v
              npm -v
              EOF

  tags = {
    Name = "Terraform-EC2"
  }
}

#---------------------------------------
# OUTPUT PUBLIC IP
#---------------------------------------
output "ec2_public_ip" {
  value = aws_instance.node_ec2.public_ip
}

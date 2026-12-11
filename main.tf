
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket       = "jenkins-terraform-state-2026"
    key          = "terraform/jenkins-web/terraform.tfstate"
    region       = "YOUR-REGION"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.aws_region
}

# Website HTML content
locals {
  website_content = <<-EOF
    <!DOCTYPE html>
    <html>
    <head>
        <title>Jenkins Terraform Website</title>
    </head>
    <body>
       <h1>My First Automatic Jenkins Deployment!</h1>
        <h2>Deployed Automatically Using Jenkins and Terraform</h2>
        <p>Website updated through GitHub Webhooks.</p>
    </body>
    </html>
  EOF
}

# Security Group
resource "aws_security_group" "web_sg" {
  name        = "jenkins-terraform-web-sg"
  description = "Allow SSH and HTTP traffic"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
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

  tags = {
    Name = "Jenkins-Terraform-Web-SG"
  }
}

# EC2 Instance
resource "aws_instance" "web" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file(var.private_key_path)
    host        = self.public_ip
    timeout     = "5m"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update -y",
      "sudo apt-get install -y nginx",
      "sudo systemctl enable nginx",
      "sudo systemctl start nginx"
    ]
  }

  tags = {
    Name = "Jenkins-Terraform-Web"
  }
}

# Update website whenever HTML content changes
resource "terraform_data" "website" {
  triggers_replace = [
    sha256(local.website_content)
  ]

  depends_on = [aws_instance.web]

  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file(var.private_key_path)
    host        = aws_instance.web.public_ip
    timeout     = "5m"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo tee /var/www/html/index.html > /dev/null <<'EOF'\n${local.website_content}\nEOF",
      "sudo chmod 644 /var/www/html/index.html"
    ]
  }
}

# Outputs
output "website_url" {
  description = "Public URL of the Nginx website"
  value       = "http://${aws_instance.web.public_ip}"
}

output "public_ip" {
  description = "Public IP of EC2 instance"
  value       = aws_instance.web.public_ip
}

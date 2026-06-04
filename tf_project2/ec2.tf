
resource "aws_default_vpc" "default" {
}

resource "aws_default_subnet" "default_subnet" {
  availability_zone = "us-east-1a"
}

resource "aws_security_group" "web_sg" {
  name   = "web-sg"
  vpc_id = aws_default_vpc.default.id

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

resource "aws_instance" "web1" {
  ami           = "ami-00e801948462f718a"
  count        = 2
    instance_type = "t3.micro"
  subnet_id = aws_default_subnet.default_subnet.id

  key_name = "demov2"

  associate_public_ip_address = true

  vpc_security_group_ids = [aws_security_group.web_sg.id]

  ebs_block_device {
    device_name = "/dev/sda1"
    volume_size = 10
  }

  tags = {
        Name        = upper("dev-${count.index+1}")
    Environment = "loop"
  }
}
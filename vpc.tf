#1.vpc
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "${var.client_name}-vpc"
    ManagedBy = "${var.managed_by}"
  }
}

#2.igw
resource "aws_internet_gateway" "igw1" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.client_name}-igw1"
    ManagedBy = "${var.managed_by}"
  }
}


#3.public subnet
resource "aws_subnet" "pub_subnet1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "${var.client_name}-pub_subnet1"
    ManagedBy = "${var.managed_by}"
  }
}

#4.private subnet
resource "aws_subnet" "pri_subnet1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.2.0/24"

  tags = {
    Name      = "${var.client_name}-pri_subnet1"
    ManagedBy = "${var.managed_by}"
  }
}
#5.Public RT1
resource "aws_route_table" "pub_rt1" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw1.id
  }
  tags = {
    Name      = "${var.client_name}-pub_rt1"
    ManagedBy = "${var.managed_by}"
  }
}
#6.Private RT1
resource "aws_route_table" "pri_rt1" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat1.id
  }

  tags = {
    Name      = "${var.client_name}-pri_rt1"
    ManagedBy = "${var.managed_by}"
  }
}
#7.Public Subnet1 association
resource "aws_route_table_association" "pubsub1_rt1" {
  subnet_id      = aws_subnet.pub_subnet1.id
  route_table_id = aws_route_table.pub_rt1.id
  }

#8.Private Subnet1 association
resource "aws_route_table_association" "prisub1_rt1" {
  subnet_id      = aws_subnet.pri_subnet1.id
  route_table_id = aws_route_table.pri_rt1.id
  }
  #9.security group
resource "aws_security_group" "sg1" {
  name        = "${var.client_name}-sg1"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["103.187.194.226/32",aws_vpc.main.cidr_block]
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
    Name      = "${var.client_name}-sg1"
    ManagedBy = "${var.managed_by}"
  }
}

#10.EC2-web1:
resource "aws_instance" "web1" {
  ami = "ami-00e801948462f718a"
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.pub_subnet1.id
  key_name      = "demov1"
  associate_public_ip_address = "true"
  vpc_security_group_ids = [aws_security_group.sg1.id]


 user_data = join("\n", [
  "#!/bin/bash",
  "yum update -y",
  "yum install -y httpd",
  "systemctl start httpd",
  "systemctl enable httpd",
  "echo '<h1>Apache is Working on Web1</h1>' > /var/www/html/index.html"
])

  tags = {
    Name      = "${var.client_name}-web1"
    ManagedBy = "${var.managed_by}"
  }
}



#11.EC2-DB1:
resource "aws_instance" "db1" {
  ami = "ami-00e801948462f718a"
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.pri_subnet1.id
  key_name      = "demov1"
  vpc_security_group_ids = [aws_security_group.sg1.id]

  tags = {
    Name      = "${var.client_name}-db1"
    ManagedBy = "${var.managed_by}"
  }
}


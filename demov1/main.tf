resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name       = "coke-vpc"
    managed_by = "terraform"
  }
}

resource "aws_internet_gateway" "igw1" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name       = "coke-igw1"
    managed_by = "terraform"
  }
}
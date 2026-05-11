provider "aws" {
  region = "eu-west-2"
}

resource "aws_vpc" "cobrix" {
  cidr_block = "10.81.0.0/16"
}

resource "aws_security_group" "settlement_api" {
  name   = "cobrix-settlement-api"
  vpc_id = aws_vpc.cobrix.id

  ingress {
    from_port   = 8443
    to_port     = 8443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

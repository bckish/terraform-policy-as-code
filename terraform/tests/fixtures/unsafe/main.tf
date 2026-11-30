terraform {
  required_providers {
    aws = { source = "hashicorp/aws" }
  }
}

# Intentionally invalid synthetic policy fixture. Use only with the mock provider.
resource "aws_subnet" "unsafe" {
  vpc_id                  = "vpc-00000000000000001"
  cidr_block              = "10.99.1.0/24"
  availability_zone       = "eu-central-1a"
  map_public_ip_on_launch = true
  tags                    = { owner = " " }
}

resource "aws_vpc" "this" {
  cidr_block = var.vpc_cidr
  enable_dns_support = true
  enable_dns_hostnames = true

  tags = merge(
    var.tags,
    {
      "Name"        = "${var.environment}-vpc"
    },
  )
}   
resource "aws_subnet" "public" {
  for_each = {
    for idx, cidr in var.public_subnet_cidrs : idx => cidr
  }


  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
    availability_zone = var.availability_zones[each.key]
  map_public_ip_on_launch = true

  tags = merge(
    var.tags,
    {
      "Name"        = "${var.environment}-public-subnet-${each.key + 1}"
      "Environment" = var.environment
      "Tier"        = "public"
    },
  )
}
resource "aws_subnet" "private" {
  for_each = {
    for idx, cidr in var.private_subnet_cidrs : idx => cidr
  }


  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
  availability_zone = var.availability_zones[each.key]

  tags = merge(
    var.tags,
    {
      "Name"        = "${var.environment}-private-subnet-${each.key + 1}"
      "Environment" = var.environment
      "Tier"        = "private"
    },
  )
}

resource "aws_route_table" "p" {
  

    vpc_id = aws_vpc.this.id
    
    tags = merge(
        var.tags,
        {
        "Name"        = "${var.environment}-public-rt"
        "Environment" = var.environment
        "Tier"        = "public"
        },
    )
    }
resource "aws_route_table_association" "public" {
  for_each = {
    for idx, subnet in aws_subnet.public : idx => subnet
  }


  subnet_id      = each.value.id
  route_table_id = aws_route_table.p.id
}          
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(
    var.tags,
    {
      "Name"        = "${var.environment}-igw"
      "Environment" = var.environment
    },
  )
}
resource "aws_route" "igw_route" {
    route_table_id         = aws_route_table.p.id
    destination_cidr_block = "0.0.0.0/0"
    gateway_id             = aws_internet_gateway.this.id
}

# NAT Gateway with EIP
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = merge(
    var.tags,
    {
      "Name"        = "${var.environment}-nat-eip"
      "Environment" = var.environment
    },
  )

  depends_on = [aws_internet_gateway.this]
}

resource "aws_nat_gateway" "this" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id

  tags = merge(
    var.tags,
    {
      "Name"        = "${var.environment}-nat-gw"
      "Environment" = var.environment
    },
  )

  depends_on = [aws_internet_gateway.this]
}

# Private Route Table
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  tags = merge(
    var.tags,
    {
      "Name"        = "${var.environment}-private-rt"
      "Environment" = var.environment
      "Tier"        = "private"
    },
  )
}

# Route to NAT Gateway for private subnets
resource "aws_route" "nat_route" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this.id
}

# Associate private subnets with private route table
resource "aws_route_table_association" "private" {
  for_each = {
    for idx, subnet in aws_subnet.private : idx => subnet
  }

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}

resource "aws_security_group" "alb" {
  name        = "alb-sg"
  description = "Security group for ALB"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTP from internet"
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTPS from internet"
  }

  tags = merge(var.tags, { Name = "alb-sg" })
}

resource "aws_security_group" "app" {
  name        = "app-sg"
  description = "Security group for Application servers"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "app-sg" })
}
resource "aws_security_group" "db" {
  name        = "db-sg"
  description = "Security group for Database servers"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "db-sg" })
}
resource "aws_security_group_rule" "alb_to_app" {
  type                     = "egress"
  from_port                = 80
  to_port                  = 80
  protocol                 = "tcp"
  security_group_id         = aws_security_group.alb.id
  source_security_group_id  = aws_security_group.app.id
}
resource "aws_security_group_rule" "app_from_alb" {
  type                     = "ingress"
  from_port                = 80
  to_port                  = 80
  protocol                 = "tcp"
  security_group_id         = aws_security_group.app.id
  source_security_group_id  = aws_security_group.alb.id
}
resource "aws_security_group_rule" "db_from_app" {
  type                     = "ingress"
  from_port                = 5432
  to_port                  = 5432
  protocol                 = "tcp"
  security_group_id         = aws_security_group.db.id
  source_security_group_id  = aws_security_group.app.id
}

# Egress rules for App SG - allow all outbound for updates, SSM, etc.
resource "aws_security_group_rule" "app_egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.app.id
}

# Egress rule for DB SG - allow responses back to app
resource "aws_security_group_rule" "db_egress_to_app" {
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id         = aws_security_group.db.id
  source_security_group_id  = aws_security_group.app.id
}

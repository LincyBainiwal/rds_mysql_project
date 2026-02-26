resource "aws_security_group" "rds_sg" {
  name        = "ecommerce-rds-sg"
  description = "Allow MySQL access inside VPC"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]  # adjust to your VPC CIDR
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "ecommerce-db-subnet-group"
  subnet_ids = var.private_subnets

  tags = {
    Name = "Ecommerce DB Subnet Group"
  }
}

# DB Parameter Group for cluster instances
resource "aws_db_parameter_group" "mysql_params" {
  name   = "ecommerce-mysql-params"
  family = "aurora-mysql8.0"

  parameter {
    name  = "max_connections"
    value = "100"
  }
  
  tags = {
    Name    = "Ecommerce MySQL Parameter Group"
    Project = "Ecommerce"
  }
}

# Cluster Parameter Group
resource "aws_rds_cluster_parameter_group" "mysql_cluster_params" {
  name   = "ecommerce-mysql-cluster-params"
  family = "aurora-mysql8.0"

  parameter {
    name  = "max_connections"
    value = "100"
  }
  
  tags = {
    Name    = "Ecommerce MySQL Cluster Parameter Group"
    Project = "Ecommerce"
  }
}

# RDS Aurora MySQL Cluster
resource "aws_rds_cluster" "mysql_cluster" {
  cluster_identifier      = "ecommerce-mysql-cluster"
  engine                  = "aurora-mysql"
  engine_version          = "8.0.mysql_aurora.3.04.0"
  database_name           = "ecommerce_db"
  master_username         = var.db_username
  master_password         = var.db_password
  
  db_subnet_group_name            = aws_db_subnet_group.rds_subnet_group.name
  vpc_security_group_ids          = [aws_security_group.rds_sg.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.mysql_cluster_params.name
  
  backup_retention_period = 7
  preferred_backup_window = "03:00-04:00"
  skip_final_snapshot     = true
  
  enabled_cloudwatch_logs_exports = ["audit", "error", "general", "slowquery"]
  
  tags = {
    Name    = "Ecommerce MySQL Cluster"
    Project = "Ecommerce"
    Env     = "Demo"
  }
}

# RDS Cluster Instance 1 (Primary)
resource "aws_rds_cluster_instance" "mysql_instance_1" {
  identifier              = "ecommerce-mysql-instance-1"
  cluster_identifier      = aws_rds_cluster.mysql_cluster.id
  instance_class          = "db.t3.medium"
  engine                  = aws_rds_cluster.mysql_cluster.engine
  engine_version          = aws_rds_cluster.mysql_cluster.engine_version
  publicly_accessible     = false
  db_parameter_group_name = aws_db_parameter_group.mysql_params.name
  
  tags = {
    Name    = "Ecommerce MySQL Instance 1"
    Project = "Ecommerce"
    Env     = "Demo"
  }
}

# RDS Cluster Instance 2 (Replica)
resource "aws_rds_cluster_instance" "mysql_instance_2" {
  identifier              = "ecommerce-mysql-instance-2"
  cluster_identifier      = aws_rds_cluster.mysql_cluster.id
  instance_class          = "db.t3.medium"
  engine                  = aws_rds_cluster.mysql_cluster.engine
  engine_version          = aws_rds_cluster.mysql_cluster.engine_version
  publicly_accessible     = false
  db_parameter_group_name = aws_db_parameter_group.mysql_params.name
  
  tags = {
    Name    = "Ecommerce MySQL Instance 2"
    Project = "Ecommerce"
    Env     = "Demo"
  }
}
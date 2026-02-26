output "cluster_endpoint" {
  description = "RDS Aurora MySQL Cluster Writer Endpoint"
  value       = aws_rds_cluster.mysql_cluster.endpoint
}

output "cluster_reader_endpoint" {
  description = "RDS Aurora MySQL Cluster Reader Endpoint"
  value       = aws_rds_cluster.mysql_cluster.reader_endpoint
}

output "cluster_id" {
  description = "RDS Aurora MySQL Cluster ID"
  value       = aws_rds_cluster.mysql_cluster.id
}

output "database_name" {
  description = "Database name"
  value       = aws_rds_cluster.mysql_cluster.database_name
}

output "cluster_port" {
  description = "Database port"
  value       = aws_rds_cluster.mysql_cluster.port
}

output "instance_1_endpoint" {
  description = "Instance 1 endpoint"
  value       = aws_rds_cluster_instance.mysql_instance_1.endpoint
}

output "instance_2_endpoint" {
  description = "Instance 2 endpoint"
  value       = aws_rds_cluster_instance.mysql_instance_2.endpoint
}
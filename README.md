# RDS MySQL E-Commerce Database Infrastructure

This Terraform configuration provisions a highly available MySQL database cluster for a transactional e-commerce application using Amazon RDS Aurora MySQL.

## Architecture Overview

This infrastructure creates:
- **RDS Aurora MySQL Cluster** with 2 instances for high availability
- **Private subnet deployment** for enhanced security
- **Custom parameter groups** with optimized settings for e-commerce workloads
- **Security groups** restricting access to VPC internal traffic only
- **Automated backups** with 7-day retention

## Requirements

### Specifications
- **Engine**: Aurora MySQL 8.0
- **Instance Class**: db.t3.small (Aurora minimum for production)
- **Storage**: Aurora automatically manages storage (starts at 10GB, scales up to 128TB)
- **Custom Parameter**: max_connections=100
- **Accessibility**: Private (not publicly accessible)
- **Cluster**: 2 instances (1 writer, 1 reader)

### Prerequisites
- AWS Account with appropriate permissions
- Terraform >= 1.0
- Existing VPC with at least 2 private subnets in different availability zones
- VPC CIDR block (default configuration assumes 10.0.0.0/16)

## File Structure

```
.
├── provider.tf           # AWS provider configuration
├── main.tf              # Main infrastructure resources
├── variables.tf         # Input variable definitions
├── outputs.tf           # Output values
├── terraform.tfvars     # Variable values (customize this)
└── README.md           # This file
```

## Configuration

### 1. Update terraform.tfvars

Before deploying, update `terraform.tfvars` with your actual values:

```hcl
# Database credentials
db_username = "admin"
db_password = "YourSecurePassword123!"

# Network configuration
vpc_id = "vpc-0123456789abcdef0"
private_subnets = [
  "subnet-0123456789abcdef0",  # Private subnet in AZ 1
  "subnet-0123456789abcdef1"   # Private subnet in AZ 2
]
```

### 2. Customize Variables (Optional)

You can modify `variables.tf` to add more customization options or adjust defaults.

## Deployment

### Initialize Terraform
```bash
terraform init
```

### Review the Plan
```bash
terraform plan
```

### Apply the Configuration
```bash
terraform apply
```

### Destroy Resources (when needed)
```bash
terraform destroy
```

## Resources Created

### 1. Security Group (`aws_security_group.rds_sg`)
- Allows MySQL traffic (port 3306) from within the VPC
- Restricts access to VPC CIDR block (10.0.0.0/16)

### 2. DB Subnet Group (`aws_db_subnet_group.rds_subnet_group`)
- Groups private subnets for RDS deployment
- Ensures multi-AZ capability

### 3. DB Parameter Group (`aws_db_parameter_group.mysql_params`)
- Instance-level parameters
- Sets max_connections to 100

### 4. Cluster Parameter Group (`aws_rds_cluster_parameter_group.mysql_cluster_params`)
- Cluster-level parameters
- Sets max_connections to 100

### 5. RDS Aurora Cluster (`aws_rds_cluster.mysql_cluster`)
- Aurora MySQL 8.0 engine
- Database name: ecommerce_db
- 7-day backup retention
- CloudWatch logs enabled (audit, error, general, slowquery)

### 6. RDS Cluster Instances
- **Instance 1** (`aws_rds_cluster_instance.mysql_instance_1`): Primary writer
- **Instance 2** (`aws_rds_cluster_instance.mysql_instance_2`): Read replica

## Outputs

After successful deployment, Terraform will output:

- `cluster_endpoint`: Writer endpoint for write operations
- `cluster_reader_endpoint`: Reader endpoint for read operations (load balanced)
- `cluster_id`: Cluster identifier
- `database_name`: Database name (ecommerce_db)
- `cluster_port`: Database port (3306)
- `instance_1_endpoint`: Direct endpoint for instance 1
- `instance_2_endpoint`: Direct endpoint for instance 2

## Connection Examples

### Connect to Writer (for writes)
```bash
mysql -h <cluster_endpoint> -u admin -p ecommerce_db
```

### Connect to Reader (for reads)
```bash
mysql -h <cluster_reader_endpoint> -u admin -p ecommerce_db
```

## High Availability Features

1. **Multi-AZ Deployment**: Instances deployed across different availability zones
2. **Automatic Failover**: Aurora automatically fails over to replica in case of primary failure
3. **Read Scaling**: Reader endpoint distributes read traffic across available replicas
4. **Automated Backups**: Daily backups with 7-day retention
5. **Point-in-Time Recovery**: Restore to any point within backup retention period

## Security Best Practices

✅ **Implemented:**
- Private subnet deployment (not publicly accessible)
- VPC security group restricting access to internal traffic
- Sensitive password marked as sensitive in variables
- Deletion protection can be enabled (currently disabled for demo)

⚠️ **Recommendations:**
- Store passwords in AWS Secrets Manager or Parameter Store
- Enable deletion protection for production environments
- Implement encryption at rest (Aurora encrypts by default)
- Enable IAM database authentication
- Use AWS KMS for encryption key management
- Implement VPC Flow Logs for network monitoring

## Cost Considerations

**Estimated Monthly Cost** (ap-south-1 region):
- 2x db.t3.small instances: ~$60-70/month
- Storage: Pay for actual usage (starts minimal)
- Backup storage: First backup free, additional charged
- Data transfer: Varies based on usage

**Cost Optimization Tips:**
- Use Aurora Serverless v2 for variable workloads
- Enable Aurora Auto Scaling for read replicas
- Schedule non-production environments to stop during off-hours
- Monitor and optimize query performance to reduce compute needs

## Monitoring

Aurora provides built-in monitoring through:
- **CloudWatch Metrics**: CPU, memory, connections, IOPS
- **Enhanced Monitoring**: OS-level metrics
- **Performance Insights**: Query performance analysis
- **CloudWatch Logs**: Audit, error, general, and slow query logs

## Maintenance

- **Backup Window**: 03:00-04:00 UTC
- **Maintenance Window**: Managed by AWS (can be customized)
- **Engine Updates**: Minor version updates automatic, major versions require manual upgrade

## Troubleshooting

### Connection Issues
1. Verify security group allows traffic from your source
2. Check subnet routing and network ACLs
3. Ensure VPC DNS resolution is enabled
4. Verify credentials are correct

### Performance Issues
1. Check CloudWatch metrics for resource utilization
2. Review slow query logs
3. Analyze queries using Performance Insights
4. Consider scaling instance class or adding read replicas

## Support

For issues or questions:
- AWS RDS Documentation: https://docs.aws.amazon.com/rds/
- Aurora MySQL Documentation: https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/
- Terraform AWS Provider: https://registry.terraform.io/providers/hashicorp/aws/latest/docs

## License

This configuration is provided as-is for educational and demonstration purposes.
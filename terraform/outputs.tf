output "vpc_id" {
  value = aws_vpc.main.id
}

output "alb_dns_name" {
  description = "Public ALB DNS name"
  value       = aws_lb.app.dns_name
}

output "alb_url" {
  value = "http://${aws_lb.app.dns_name}"
}

output "rds_endpoint" {
  description = "RDS PostgreSQL endpoint"
  value       = aws_db_instance.main.address
}

output "rds_port" {
  value = aws_db_instance.main.port
}

output "assets_bucket_name" {
  description = "S3 bucket for static assets"
  value       = aws_s3_bucket.assets.bucket
}

output "asg_name" {
  value = aws_autoscaling_group.app.name
}

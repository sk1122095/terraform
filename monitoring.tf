resource "aws_cloudwatch_metric_alarm" "web_server_1_cpu_high" {
  alarm_name          = "my-app-web-server-1-cpu-high"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "EC2 web_server_1 CPU utilization is high"

  dimensions = {
    InstanceId = aws_instance.web_server_1.id
  }

  tags = {
    Name = "my-app-web-server-1-cpu-high"
  }
}

resource "aws_cloudwatch_metric_alarm" "web_server_2_cpu_high" {
  alarm_name          = "my-app-web-server-2-cpu-high"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "EC2 web_server_2 CPU utilization is high"

  dimensions = {
    InstanceId = aws_instance.web_server_2.id
  }

  tags = {
    Name = "my-app-web-server-2-cpu-high"
  }
}
